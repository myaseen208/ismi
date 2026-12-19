sim_panel <- function(Tn = 200, N = 6, seed = 1) {
  set.seed(seed)
  infl <- matrix(rnorm(Tn * N, 0.2, 1), Tn, N)
  list(P = 100 * exp(apply(infl / 100, 2, cumsum)), dates = seq(as.Date("2000-01-01"), by = "month", length.out = Tn))
}

test_that("the first window uses the outcomes t - window + 1 + p .. t (March 1959 to January 1969)", {
  dates <- seq(as.Date("1959-01-01"), as.Date("1969-01-01"), by = "month")
  set.seed(4)
  pi <- ismi_inflation(matrix(100 * exp(cumsum(rnorm(length(dates), 0, .01)))))
  t <- length(dates)
  r <- ismi_rolling(pi, p = 1, window = 120, t_idx = t, K = 3, threads = 1)
  x <- pi[, 1]
  rows <- 3:t
  expect_equal(format(dates[rows[1]], "%Y-%m"), "1959-03")
  e <- resid(lm(x[rows] ~ x[rows - 1]))
  expect_equal(unname(r$tail[t, 1, ]), unname(rev(tail(e, 3))))
  ea <- unname(e)
  expect_equal(r$alpha[t, 1], unname(coef(lm(ea[-1] ~ ea[-length(ea)]))[2]))
  expect_equal(r$sd[t, 1], sd(ea))
})

test_that("rolling AR(p) with common regressors agrees with lm", {
  set.seed(5)
  pi <- matrix(rnorm(300 * 3), 300, 3)
  xr <- cbind(rnorm(300))
  r <- ismi_rolling(pi, p = 3, window = 100, t_idx = c(150, 300), K = 4, xreg = xr, threads = 2)
  for (i in 1:3) for (t in c(150, 300)) {
    rows <- (t - 100 + 1 + 3):t
    y <- pi[rows, i]
    X <- cbind(pi[rows - 1, i], pi[rows - 2, i], pi[rows - 3, i], xr[rows, 1])
    f <- lm(y ~ X)
    expect_equal(unname(r$tail[t, i, ]), unname(rev(tail(resid(f), 4))), tolerance = 1e-10)
    expect_equal(r$rho[t, i], sum(coef(f)[2:4]), tolerance = 1e-10)
  }
})

test_that("a window with a missing value is skipped", {
  pi <- matrix(rnorm(200), 200, 1)
  pi[150, 1] <- NA
  r <- ismi_rolling(pi, 1, 60, 140:220 - 20, 3, threads = 1)
  expect_true(is.na(r$tail[160, 1, 1]))
  expect_false(is.na(r$tail[140, 1, 1]))
})

test_that("momentum flags k consecutive same-signed residuals", {
  tl <- array(NA_real_, c(2, 2, 3))
  tl[1, 1, ] <- c(1, 2, 3)
  tl[1, 2, ] <- c(1, -1, 2)
  tl[2, 1, ] <- c(-1, -2, -3)
  tl[2, 2, ] <- NA
  m <- ismi_momentum(list(tail = tl, rho = matrix(0, 2, 2)), k = 3)
  expect_equal(unname(m$pos), matrix(c(1, 0, 0, 0), 2))
  expect_equal(unname(m$neg), matrix(c(0, 1, 0, 0), 2))
  expect_equal(unname(m$avail), matrix(c(TRUE, TRUE, TRUE, FALSE), 2))
  expect_error(ismi_momentum(list(tail = tl, rho = matrix(0, 2, 2)), k = 4), "exceeds")
})

test_that("ISMI equals S+ minus S-, shares lie in [0, 1], and the methods work", {
  s <- sim_panel()
  x <- ismi(s$P, s$dates, rep(1, 6), "basket", window = 60, threads = 1)
  d <- x$data[!is.na(x$data$ISMI)]
  expect_equal(d$ISMI, d$S_pos - d$S_neg)
  expect_true(all(d$S_pos >= 0 & d$S_pos <= 1 & d$S_neg >= 0 & d$S_neg <= 1 & d$S_pos + d$S_neg <= 1 + 1e-12))
  expect_equal(min(d$date), s$dates[61])
  expect_s3_class(x, "ismi")
  expect_output(print(x), "Inflation Shock Momentum Index")
  expect_equal(nrow(summary(x)), 7L)
  expect_s3_class(as.data.frame(x), "data.frame")
  expect_s3_class(ismi_plot(x), "ggplot")
  expect_error(ismi(s$P, s$dates[-1], rep(1, 6), "basket"), "one period per row")
})

test_that("weights: a missing category gets zero, basket weights move with relative prices", {
  E <- matrix(1:6, 2, 3)
  E[1, 2] <- NA
  w <- ismi_weights(E, type = "expenditure")
  expect_equal(unname(w[2, ]), c(1, 0, 5) / 6)
  P <- cbind(c(100, 200), c(100, 100))
  w2 <- ismi_weights(c(0.5, 0.5), rbind(P, P[2, ]), "basket")
  expect_equal(unname(w2[3, ]), c(2, 1) / 3)
})

test_that("variants: the baseline is reproduced, other k and weighting schemes run, groups renormalize", {
  s <- sim_panel()
  x <- ismi(s$P, s$dates, rep(1, 6), "basket", window = 60, threads = 1)
  expect_equal(ismi_variant(x)$ISMI, x$data$ISMI)
  for (k in 2:4) expect_true(all(abs(ismi_variant(x, k = k)$ISMI) <= 1, na.rm = TRUE))
  for (sc in c("shock_size", "rho", "alpha")) expect_true(all(abs(ismi_variant(x, scheme = sc)$ISMI) <= 1 + 1e-12, na.rm = TRUE))
  g <- ismi_by_group(x, rep(c("a", "b"), 3))
  one <- ismi_by_group(x, rep("all", 6))
  expect_equal(one$ISMI, x$data$ISMI)
  expect_equal(sort(unique(g$group)), c("a", "b"))
  rs <- ismi_run_shares(x, 5)
  expect_true(all(diff(rs$positive) <= 0))
  a <- ismi_aggregate(rowMeans(x$pi), s$dates, window = 60)
  expect_true(all(a$ISMI_agg %in% c(-1, 0, 1, NA)))
})

test_that("run probabilities: closed forms, orthant probabilities, simulation and the Markov approximation", {
  expect_equal(ismi_run_probability(0, 3), 1 / 8)
  expect_equal(ismi_run_probability(0, 5), 1 / 32, tolerance = 1e-6)
  a <- c(-0.5, 0, 0.3, 0.8)
  expect_equal(ismi_run_probability(0, 5), 1 / 32, tolerance = 1e-12)
  expect_equal(vapply(a, function(al) ismi:::.ismi_orthant_ar1(al, 3), 0), ismi_run_probability(a, 3), tolerance = 1e-12)
  al <- seq(-0.9, 0.9, by = 0.05)
  expect_true(all(diff(ismi_run_probability(al, 5)) > 0))
  if (requireNamespace("mvtnorm", quietly = TRUE)) {
    R5 <- function(x) as.numeric(mvtnorm::pmvnorm(upper = rep(0, 5), corr = x^abs(outer(1:5, 1:5, "-")),
                                                  algorithm = mvtnorm::GenzBretz(abseps = 1e-6)))
    set.seed(1)
    expect_equal(ismi_run_probability(a, 5), vapply(a, R5, 0), tolerance = 1e-4)
  }
  expect_equal(ismi_run_probability(0.5, 2, "either"), 2 * (1 / 4 + asin(0.5) / (2 * pi)))
  expect_equal(ismi_run_probability_markov(a, 2), ismi_run_probability(a, 2))
  set.seed(1)
  e <- stats::arima.sim(list(ar = 0.5), 4e5)
  n <- length(e)
  emp <- mean(e[1:(n - 3)] > 0 & e[2:(n - 2)] > 0 & e[3:(n - 1)] > 0 & e[4:n] > 0)
  expect_equal(ismi_run_probability(0.5, 4), emp, tolerance = 0.02)
  expect_true(all(diff(ismi_run_probability(seq(0, 0.9, 0.1), 4)) > 0))
  expect_error(ismi_run_probability(1, 3), "\\(-1, 1\\)")
})

test_that("time-series momentum and the restricted AR(2)", {
  acf_dpi <- function(r, a) {
    p1 <- r + a
    p2 <- -r * a
    r1 <- p1 / (1 - p2)
    r2 <- p1 * r1 + p2
    (2 * r1 - 1 - r2) / (2 * (1 - r1))
  }
  for (v in list(c(0.5, 0.3), c(0.2, 0.6), c(0.9, 0.1))) expect_equal(ismi_momentum_corr(v[1], v[2]), acf_dpi(v[1], v[2]))
  co <- ismi_ar2(0.5, 0.3)
  expect_equal(sort(unname(ismi_ar2_roots(co[1, 1], co[1, 2])[1, ])), c(0.3, 0.5))
})

test_that("least squares: Newey-West and HC1 agree with sandwich; the in-sample table is built", {
  skip_if_not_installed("sandwich")
  set.seed(2)
  d <- data.frame(y = cumsum(rnorm(150)), x1 = rnorm(150), x2 = arima.sim(list(ar = 0.6), 150))
  f <- lm(y ~ x1 + x2, d)
  for (L in c(0, 3, 11)) {
    o <- ismi_ols(d, "y", c("x1", "x2"), "nw", L)
    expect_equal(o$coef$se, unname(sqrt(diag(sandwich::NeweyWest(f, lag = L, prewhite = FALSE, adjust = FALSE)))), tolerance = 1e-10)
  }
  o <- ismi_ols(d, "y", c("x1", "x2"), "hc1")
  expect_equal(o$coef$se, unname(sqrt(diag(sandwich::vcovHC(f, type = "HC1")))), tolerance = 1e-10)
  expect_equal(o$ar2, summary(f)$adj.r.squared)
  expect_output(print(o), "Least squares")
  tab <- ismi_reg_table(list(o, o), c("x1", "x2"), extra = list(Controls = c("No", "Yes")))
  expect_equal(dim(tab), c(8L, 3L))
  expect_warning(ismi_ols(cbind(d, x3 = d$x1), "y", c("x1", "x3")), "collinear")
  oc <- suppressWarnings(ismi_ols(cbind(d, x3 = d$x1), "y", c("x1", "x3")))
  expect_true(is.na(oc$b[["x3"]]))
  expect_equal(oc$b[["x1"]], unname(coef(lm(y ~ x1, d))[2]), tolerance = 1e-10)
})

test_that("the forecasting pipeline runs on simulated data and the DM test behaves", {
  sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
  x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
  D <- merge(sim$macro, x$data, by = "date")
  r <- ismi_insample(D, 12, list("pi12", c("pi12", "ISMI")))
  expect_equal(r[[1]]$n, r[[2]]$n)
  irf <- ismi_lp_price(D, "ISMI", "p", "pi12", 0:6, L = 2)
  expect_equal(nrow(irf), 7L)
  sh <- ismi_lp_shock(D, "ISMI", rnorm(nrow(D)), "rec", 0:3, L = 2)
  expect_equal(nrow(sh), 4L)
  expect_s3_class(ismi_plot_irf(irf), "ggplot")
  cmp <- ismi_oos_compare(D, "pi12", c("pi12", "unrate"), "ISMI", 12, 0, 120)
  expect_true(all(c("method", "stat", "p", "stat_rw", "p_rw") %in% names(cmp)))
  expect_equal(sort(cmp$method), c("ols", "ridge"))
  expect_equal(nrow(ismi_oos_table(cmp, "ridge", "vs_rw")), 1L)
  e <- rnorm(50)
  expect_true(is.nan(unname(ismi_dm_test(e, e + 0, 1)["stat"])))
  expect_lt(ismi_dm_test(e * 0.5, e, 12)["stat"], 0)
})

test_that("expanding-window OLS and ridge agree with direct fits", {
  set.seed(3)
  n <- 200
  D <- data.frame(date = seq(as.Date("2000-01-01"), by = "month", length.out = n), pi12 = cumsum(rnorm(n)) / 5, z = rnorm(n))
  Z <- as.matrix(D[, c("pi12", "z")])
  o <- ismi_oos_ols(D, Z, 6, 1, 50)
  u <- o$u[10]
  rows <- 1:(u - 6)
  f <- lm(ismi_shift(D$pi12, -6)[rows] ~ Z[rows, ])
  expect_equal(o$f[10], sum(c(1, Z[u, ]) * coef(f)), tolerance = 1e-10)
  rp <- ismi_ridge_paths(D, Z, 6, 1, grid = c(0.1, 1), n_val = 50)
  k <- 5
  u <- rp$u[k]
  rows <- 1:(u - 6)
  yd <- (ismi_shift(D$pi12, -6) - D$pi12)[rows]
  Zr <- Z[rows, ]
  mu <- colMeans(Zr)
  sdv <- apply(Zr, 2, sd)
  W <- cbind(1, sweep(sweep(Zr, 2, mu), 2, sdv, "/"))
  N <- nrow(W)
  th <- solve(crossprod(W) + N * 1 * diag(3), crossprod(W, yd))
  expect_equal(rp$F[k, 2], D$pi12[u] + sum(c(1, (Z[u, ] - mu) / sdv) * th), tolerance = 1e-10)
  expect_equal(rp$F[k, 3], D$pi12[u])
  sel <- ismi_ridge_select(rp, 80)
  expect_true(all(sel$lambda %in% c(0.1, 1, Inf)))
})

test_that("month helpers and shifts", {
  expect_equal(ismi_parse_month(c("1975M01", "1975-02", "Mar 1975", "Apr-75", "1975.05")),
               as.Date(c("1975-01-01", "1975-02-01", "1975-03-01", "1975-04-01", "1975-05-01")))
  expect_equal(ismi_parse_month(1975.12), as.Date("1975-12-01"))
  expect_equal(ismi_shift(1:5, 2), c(NA, NA, 1, 2, 3))
  expect_equal(ismi_shift(1:5, -2), c(3, 4, 5, NA, NA))
  expect_equal(names(ismi_lags(data.frame(a = 1:3), "a", 1)), c("a_L0", "a_L1"))
  expect_equal(ismi_to_grid(data.frame(date = as.Date(c("2020-01-05", "2020-01-20")), value = c(1, 3)),
                            as.Date("2020-01-01")), 2)
})

test_that("month parsing accepts full dates and empty strings", {
  expect_equal(ismi_parse_month(c("1969-01-01", "1969-02-15")), as.Date(c("1969-01-01", "1969-02-01")))
  expect_true(is.na(ismi_parse_month("")))
})

test_that("shipped US data and loading earlier downloads", {
  expect_s3_class(ismi_us_pce, "ismi_panel")
  expect_equal(dim(ismi_us_pce$prices), c(813L, 120L))
  expect_equal(dim(ismi_us_pce$weights), dim(ismi_us_pce$prices))
  expect_equal(nrow(ismi_us_macro), 813L)
  expect_true(all(ismi_us_macro$date == ismi_us_pce$dates))
  old <- list(dates = ismi_us_pce$dates, P = ismi_us_pce$prices, E = ismi_us_pce$weights,
              info = data.frame(line = ismi_us_pce$items$line, desc = ismi_us_pce$items$label, sign = ismi_us_pce$items$sign))
  d <- file.path(tempdir(), "us_load_test")
  dir.create(file.path(d, "processed"), recursive = TRUE, showWarnings = FALSE)
  saveRDS(old, file.path(d, "processed", "categories.rds"))
  saveRDS(as.data.frame(ismi_us_macro), file.path(d, "processed", "macro.rds"))
  us <- ismi_us_load(d)
  expect_equal(us$panel$prices, ismi_us_pce$prices)
  expect_s3_class(us$panel, "ismi_panel")
  expect_s3_class(us$macro, "data.table")
  expect_error(ismi_us_load(file.path(d, "none")), "folder not found")
})

test_that("the US index reproduces the published run shares closely", {
  x <- ismi(ismi_us_pce, start = "1969-01-01", threads = 1)
  rs <- ismi_run_shares(x, 3)
  expect_equal(rs$positive[3], 0.13, tolerance = 0.1)
  expect_equal(rs$negative[3], 0.17, tolerance = 0.2)
})
