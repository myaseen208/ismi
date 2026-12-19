sim <- function(Tn = 240, N = 10, seed = 3, freq = "month") {
  set.seed(seed)
  dates <- ismi_periods("2000-01-01", seq(as.Date("2000-01-01"), by = freq, length.out = Tn)[Tn], freq = freq)
  P <- 100 * exp(apply(matrix(rnorm(Tn * N, 0.5, 2), Tn, N) / 100, 2, cumsum))
  colnames(P) <- paste0("c", 1:N)
  list(P = P, dates = dates, w = runif(N))
}

test_that("expanding window starts after min_window and uses all history", {
  s <- sim()
  x <- ismi(s$P, s$dates, s$w, "basket", window_type = "expanding", min_window = 36)
  expect_equal(min(x$data$date[!is.na(x$data$ISMI)]), s$dates[37])
  # at the last date, the expanding fit equals an AR(1) on all inflation obs
  pi <- ismi_inflation(s$P)
  t <- nrow(pi)
  xx <- pi[, 1]
  e <- resid(lm(xx[3:t] ~ xx[2:(t - 1)]))
  expect_equal(unname(x$roll$tail[t, 1, 1]), unname(tail(e, 1)))
})

test_that("rolling window with late-starting category", {
  s <- sim()
  s$P[1:100, 2] <- NA
  x <- ismi(s$P, s$dates, s$w, "basket", window = 60)
  expect_true(all(is.na(x$roll$tail[1:160, 2, 1])))
  expect_false(is.na(x$roll$tail[161, 2, 1]))
})

test_that("benchmarks: mean, trend, BIC order, user forecasts", {
  s <- sim()
  pi <- ismi_inflation(s$P)
  t <- 200
  r <- ismi_benchmarks(pi, t, 60, benchmark = "mean", threads = 1)
  w <- pi[(t - 59):t, 1]
  expect_equal(r$tail[t, 1, 1], unname(w[60] - mean(w)))
  r <- ismi_benchmarks(pi, t, 60, benchmark = "trend", threads = 1)
  expect_equal(r$tail[t, 1, 1], unname(tail(resid(lm(w ~ seq_along(w))), 1)))
  r <- ismi_benchmarks(pi, t, 60, benchmark = "ar_bic", p_max = 3, threads = 1)
  expect_true(all(r$order[t, ] %in% 0:3))
  ex <- pi
  ex[] <- 0.5 * 12
  r <- ismi_benchmarks(pi, t, 60, benchmark = "user", expected = ex)
  expect_equal(r$tail[t, 1, 1:2], pi[t:(t - 1), 1] - 6)
})

test_that("k-of-m and size thresholds", {
  tl <- array(NA_real_, c(1, 2, 4))
  tl[1, 1, ] <- c(1, -1, 2, 3)       # 3 of 4 positive, not 3 consecutive
  tl[1, 2, ] <- c(0.1, 0.2, 0.3, 5)  # 3 consecutive but small
  r <- list(tail = tl, sd = matrix(1, 1, 2), rho = matrix(0, 1, 2))
  r$tail <- tl
  expect_equal(unname(ismi_momentum(r, 3)$pos[1, ]), c(0, 1))
  expect_equal(unname(ismi_momentum(r, 3, "k_of_m", m = 4)$pos[1, ]), c(1, 1))
  expect_equal(unname(ismi_momentum(r, 3, min_size = 0.5)$pos[1, ]), c(0, 0))
  expect_error(ismi_momentum(r, 2, "k_of_m", m = 4), "m / 2")
})

test_that("weights: equal, custom, lag 0", {
  P <- matrix(c(100, 101, NA, 100, 100, 100), 3, 2)
  expect_equal(unname(ismi_weights(NULL, P, "equal", lag = 0)[3, ]), c(0, 1))
  W <- matrix(c(1, 1, 1, 3, 3, 3), 3, 2)
  expect_equal(unname(ismi_weights(W, P, "custom", lag = 1)[2, ]), c(.25, .75))
})

test_that("quarterly data", {
  s <- sim(Tn = 120, freq = "quarter")
  pn <- ismi_panel(s$P, s$dates, s$w, "basket", freq = "quarter")
  x <- ismi(pn)
  expect_equal(x$settings$window, 40)
  expect_equal(min(x$data$date[!is.na(x$data$ISMI)]), s$dates[41])
  expect_output(print(x), "40-quarter rolling window")
})

test_that("panel checks and reader (long and wide)", {
  s <- sim(Tn = 24, N = 3)
  expect_error(ismi_panel(s$P[1:23, ], s$dates[c(1:10, 12:24)], s$w), "regular")
  long <- data.frame(date = rep(format(s$dates, "%Y-%m"), 3), item = rep(colnames(s$P), each = 24),
                     weight = rep(s$w[1:3], each = 24), index = as.vector(s$P[, 1:3]))
  p1 <- ismi_read_panel(long)
  expect_equal(unname(p1$prices), unname(s$P[, 1:3]))
  wide <- data.frame(item = colnames(s$P)[1:3], weight = s$w[1:3], t(s$P[, 1:3]), check.names = FALSE)
  names(wide)[-(1:2)] <- format(s$dates, "%YM%m")
  p2 <- ismi_read_panel(wide, format = "wide")
  expect_equal(unname(p2$prices), unname(p1$prices))
  expect_equal(unname(p2$weights), unname(p1$weights))
  sub <- ismi_panel_subset(p1, c("c1", "c3"))
  expect_equal(colnames(sub$prices), c("c1", "c3"))
})

test_that("select_level on a statistics-office classification", {
  h <- data.frame(id = c("T", "F", "E", "F1", "F2", "E1", "X"),
                  parent = c(NA, "T", "T", "F", "F", "E", "T"),
                  label = c("All", "Food", "Energy", "Bread", "Milk", "Fuel", "Other"))
  s <- ismi_select_level(h, 2)
  expect_equal(s$id[s$selected], c("F1", "F2", "E1", "X"))
  s1 <- ismi_select_level(h, 1, transparent = "Energy")
  expect_equal(s1$id[s1$selected], c("F", "E1", "X"))
})

test_that("control recipes", {
  raw <- data.frame(date = ismi_months("2000-01-01", "2002-12-01"), cpi = 100 * 1.01^(0:35),
                    policy_rate = 10)
  ctl <- ismi_make_controls(raw, ismi_control_recipe("pk"))
  expect_equal(ctl$pi12[13], 100 * (1.01^12 - 1))
  expect_equal(ctl$real_rate[13], 10 - 100 * (1.01^12 - 1))
  expect_false("kse_ret" %in% names(ctl))                    # missing series skipped
  expect_equal(ctl$infexp[14], ctl$pi12[13])                 # filled with last month's pi12
  q <- data.frame(date = ismi_periods("2000-01-01", "2003-10-01", freq = "quarter"), cpi = 100 * 1.02^(0:15))
  expect_equal(ismi_make_controls(q, list(y = ~ yoy(cpi)), "quarter")$y[5], 100 * (1.02^4 - 1))
  expect_equal(ismi_combine_series(c(NA, 2, 3), c(1, 2, 9)), c(1, 2, 3))
})

test_that("align_series aggregates daily data", {
  d <- data.frame(date = seq(as.Date("2020-01-01"), as.Date("2020-02-29"), by = "day"))
  d$v <- as.numeric(format(d$date, "%d"))
  a <- ismi_align_series(d, grid = ismi_months("2020-01-01", "2020-02-01"), agg = c(v = "last"))
  expect_equal(a$v, c(31, 29))
  expect_equal(ismi_align_series(d, grid = ismi_months("2020-01-01", "2020-01-01"))$v, 16)
})

test_that("ismi_evaluate runs end to end", {
  s <- sim(Tn = 300, N = 8)
  x <- ismi(s$P, s$dates, s$w, "basket", window = 60)
  cpi <- 100 * exp(cumsum(c(0, rowMeans(diff(log(s$P))))))
  set.seed(1)
  dat <- data.frame(date = s$dates, cpi = cpi, z = rnorm(300))
  ev <- ismi_evaluate(x, dat, "cpi", "z", horizons = 12, lp_horizons = 0:6,
                      oos_horizons = 12, oos_lags = 0, oos_init = 60, parts = c("insample", "lp", "ols"))
  expect_s3_class(ev, "ismi_eval")
  expect_equal(ncol(ev$insample$table), 7)
  expect_equal(nrow(ev$lp), 21)
  expect_true(ev$oos$stat > 0)
  expect_output(print(ev), "Evaluation of the index")
  expect_s3_class(ismi_interpret(ev), "ismi_interpretation")
  expect_output(print(ismi_interpret(x)), "Findings")
  expect_equal(dim(ismi_oos_table(ev$oos)), c(1, 3))
})

test_that("equivalence of the compiled expanding and BIC fits with direct fits", {
  s <- sim()
  pi <- ismi_inflation(s$P)
  t <- 150
  r <- ismi_benchmarks(pi, t, 120, "expanding", 36, "ar_bic", p_max = 2, threads = 1)
  x <- pi[, 1]
  rows <- 4:t
  fits <- lapply(0:2, function(q) {
    X <- if (q > 0) sapply(seq_len(q), function(l) x[rows - l]) else NULL
    if (is.null(X)) lm(x[rows] ~ 1) else lm(x[rows] ~ X)
  })
  bic <- sapply(fits, function(f) {
    n <- length(rows)
    n * log(sum(resid(f)^2) / n) + length(coef(f)) * log(n)
  })
  q <- which.min(bic) - 1
  expect_equal(unname(r$order[t, 1]), q)
  expect_equal(unname(r$tail[t, 1, 1]), unname(tail(resid(fits[[q + 1]]), 1)), tolerance = 1e-10)
})

test_that("plots, interpretation and the application", {
  s <- sim(Tn = 200, N = 6)
  x <- ismi(s$P, s$dates, s$w, "basket", window = 60, threads = 1)
  expect_s3_class(ismi_plot_runs(x, 4), "ggplot")
  expect_s3_class(ismi_plot_groups(ismi_by_group(x, rep(c("a", "b"), 3))), "ggplot")
  it <- ismi_interpret(x)
  expect_true(nzchar(it$headline))
  expect_true(length(format(it)) > 3)
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib")
  skip_if_not_installed("DT")
  shiny::testServer(ismi_app_object(), {
    session$setInputs(d_src = "sim", d_n = 240, d_N = 10, d_phi = 0.98, d_seed = 2, d_run = 1)
    expect_s3_class(dat()$panel, "ismi_panel")
    session$setInputs(i_wtype = "rolling", i_window = 10, i_minwin = 3, i_bench = "ar", i_p = 1, i_pmax = 4,
                      i_rule = "consecutive", i_k = 3, i_m = 4, i_size = 0, i_lag = 1, i_run = 1)
    expect_s3_class(fit(), "ismi")
    session$setInputs(e_src = "data", e_price = "p", e_ctrl = "unrate", e_octrl = "unrate", e_parts = "insample",
                      e_h = "12", e_init = "", e_run = 1)
    expect_s3_class(ev(), "ismi_eval")
  })
})
