sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")

test_that("unit time weights reproduce the unweighted index", {
  .ismi_state$obs_w <- rep(1, length(x$dates))
  on.exit(.ismi_state$obs_w <- NULL)
  x1 <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
  expect_equal(x1$data, x$data)
})

test_that("the unconditional GW statistic is the squared DM statistic", {
  set.seed(2)
  e0 <- stats::rnorm(200)
  e1 <- 0.9 * e0 + stats::rnorm(200, 0, 0.3)
  gw <- ismi_gw_test(e1, e0, 12, "unconditional")
  dm <- ismi_dm_test(e1, e0, 12)
  expect_equal(gw[["stat"]], dm[["stat"]]^2)
  gc <- ismi_gw_test(e1, e0, 12, "conditional")
  expect_equal(gc[["df"]], 2)
  expect_true(gc[["p"]] >= 0 && gc[["p"]] <= 1)
})

test_that("adaptive lasso coordinate descent matches a soft-thresholded orthogonal case", {
  G <- diag(3)
  cc <- c(2, -0.5, 1)
  w <- c(1, 1, 2)
  B <- .ismi_alasso_cd(G, cc, w, c(0.8, 0), matrix(0, 0, 0), 1e-10, 100L)
  expect_equal(B[, 1], c(1.2, 0, 0))
  expect_equal(B[, 2], cc)
  B2 <- .ismi_alasso_cd(G, cc, w, c(0.8, 0), B, 1e-10, 100L)
  expect_equal(B2, B)
})

test_that("adaptive lasso paths end at the random walk and select penalties", {
  Z <- ismi_oos_design(D, c("pi12", "ISMI"), 0)
  ap <- ismi_alasso_paths(D, Z, 12, 122, nrow(D), n_val = 60)
  expect_equal(ncol(ap$F), 26L)
  expect_equal(ap$F[, 26], ap$pi)
  expect_true(all(diff(ap$grid[1:25]) > 0))
  a <- ismi_alasso_select(ap, 120)
  expect_true(all(c("f", "lambda", "selected") %in% names(a)))
  expect_type(a$selected, "logical")
})

test_that("ismi_oos_compare adds adaptive lasso and GW columns", {
  o <- ismi_oos_compare(D, "pi12", c("pi12", "unrate"), "ISMI", 12, 0, 120, "1969-01-01", c("ols", "alasso"))
  expect_true(all(c("p_gw", "p_gw_rw", "sel") %in% names(o)))
  expect_setequal(o$method, c("ols", "alasso"))
  expect_false(is.na(o$sel[o$method == "alasso"]))
  tb <- ismi_oos_table(o, "alasso", "vs_rw", "gw")
  expect_equal(nrow(tb), 1L)
})

test_that("Table A7 averages match the per-lag changes and have a delta-method SE", {
  a <- ismi_oos_average(D, "pi12", c("pi12", "unrate"), horizons = 12, lags = 1:3, n_init = 120,
                        start = "1969-01-01", method = "ols", what = "vs_without")
  expect_equal(a$avg, mean(c(a$change_1, a$change_2, a$change_3)))
  expect_true(a$se > 0)
  expect_equal(a$p, 2 * stats::pnorm(-abs(a$avg / a$se)))
})

test_that("the null-model bootstrap gives valid p values", {
  b <- ismi_oos_bootstrap(D, "pi12", c("pi12", "unrate"), horizons = 12, lags = 0, n_init = 120,
                          start = "1969-01-01", B = 9, seed = 1)
  expect_equal(nrow(b), 1L)
  expect_true(b$p_boot > 0 && b$p_boot <= 1)
  expect_equal(b$block, 12L)
})

test_that("the block-weighted bootstrap refits the index and reports intervals", {
  bb <- ismi_block_bootstrap(x, sim$macro, "pi12", "unrate", 12, block = 60, B = 5, seed = 1)
  expect_s3_class(bb, "ismi_boot")
  expect_equal(dim(bb$draws), c(5L, 1L))
  expect_true(bb$table$pct_lo <= bb$table$pct_hi)
  expect_null(.ismi_state$obs_w)
  expect_s3_class(ismi_table(bb, format = "pipe"), "knitr_kable")
})
