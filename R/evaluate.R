#' Out-of-sample comparison with and without a predictor (Tables 2 and 3)
#'
#' @description
#' Expanding-window forecasts of \code{target} \eqn{h}{h} periods ahead from the baseline predictors \code{base_vars}
#' (current values and \code{L} lags), with and without \code{add_var} (and its lags), for every horizon in
#' \code{horizons}, lag order in \code{lags} and initial window in \code{n_init}:
#' \itemize{
#'   \item \code{"ols"} (Table 2): the ratio \eqn{\mathrm{RMSFE}_{\mathrm{with}}/\mathrm{RMSFE}_{\mathrm{without}}}{RMSFE
#'     with / RMSFE without} (\code{\link{ismi_oos_ols}});
#'   \item \code{"ridge"} (Table 3): the percentage change \eqn{100(\mathrm{RMSFE}_{\mathrm{with}} /
#'     \mathrm{RMSFE}_{\mathrm{without}} - 1)}{100 (RMSFE with / RMSFE without - 1)} of ridge forecasts with a
#'     recursively chosen penalty (\code{\link{ismi_ridge_paths}}), and the same against the random walk (Panel B);
#'   \item \code{"alasso"} (an extension, not in the paper): the same percentage changes for adaptive lasso forecasts
#'     (\code{\link{ismi_alasso_paths}}), with \code{sel}, the share of forecast dates at which the chosen model keeps
#'     the index.
#' }
#' Each comparison has a Diebold-Mariano p value (\code{\link{ismi_dm_test}}), as in the paper, and a
#' Giacomini-White p value (\code{\link{ismi_gw_test}}; an extension). For one horizon and lag order, the
#' forecasts of all initial windows come from one pass (the windows differ only in the first forecast date), so the
#' comparisons of a column use the same forecasts. A specification with at least as many parameters as the initial
#' window is skipped.
#' @param data a data frame with \code{date}, \code{target}, \code{base_vars} and \code{add_var}, in time order.
#' @param target the variable forecast (for example 12-month inflation).
#' @param base_vars the baseline predictors (usually including \code{target}).
#' @param add_var the predictor tested (default \code{"ISMI"}).
#' @param horizons the forecast horizons in periods.
#' @param lags the lag orders of all predictors.
#' @param n_init the initial estimation windows in periods.
#' @param start the first estimation date (default the first complete row).
#' @param method any of \code{"ols"}, \code{"ridge"} and \code{"alasso"}.
#' @param grid,n_val see \code{\link{ismi_ridge_paths}}.
#' @param gw the Giacomini-White test: \code{"conditional"} or \code{"unconditional"}.
#' @param alasso settings of \code{\link{ismi_alasso_paths}}: a list with any of \code{n_lambda},
#'   \code{lambda_min_ratio}, \code{gamma}, \code{ridge_first}.
#' @return A \code{data.table}: \code{method}, \code{n_init}, \code{lags}, \code{h}, \code{first} (first forecast
#'   date), \code{n} (forecasts), \code{stat} (OLS ratio or ridge and adaptive lasso percentage change), \code{p}
#'   (Diebold-Mariano), \code{p_gw} (Giacomini-White), for ridge and adaptive lasso \code{stat_rw}, \code{p_rw},
#'   \code{p_gw_rw} (against the random walk), and for adaptive lasso \code{sel}.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' o <-
#'   ismi_oos_compare(
#'       data      = D
#'     , target    = "pi12"
#'     , base_vars = c("pi12", "unrate")
#'     , add_var   = "ISMI"
#'     , horizons  = c(12, 24)
#'     , lags      = 0
#'     , n_init    = c(60, 120)
#'     , start     = "1969-01-01"
#'     , method    = c("ols", "ridge", "alasso")
#'     , grid      = 10^seq(-4, 4, length.out = 25)
#'     , n_val     = 60
#'     , gw        = c("conditional", "unconditional")[1]
#'     , alasso    = list(n_lambda = 25, gamma = 1)
#'     )
#' o
#' @export
ismi_oos_compare <- function(data, target = "pi12", base_vars, add_var = "ISMI", horizons = 12, lags = 0,
                             n_init = 120, start = NULL, method = c("ols", "ridge"),
                             grid = 10^seq(-4, 4, length.out = 25), n_val = 60L,
                             gw = c("conditional", "unconditional"), alasso = list()) {
  fn <- "ismi_oos_compare"
  method <- match.arg(method, c("ols", "ridge", "alasso"), several.ok = TRUE)
  gw <- match.arg(gw)
  st <- .ismi_oos_setup(data, target, base_vars, add_var, start, fn)
  D <- st$D
  s0 <- st$s0
  t_last <- st$t_last
  blank <- function(m, N0, L, h) data.table::data.table(method = m, n_init = as.integer(N0), lags = as.integer(L),
                                                         h = as.integer(h), first = as.Date(NA), n = NA_integer_,
                                                         stat = NA_real_, p = NA_real_, p_gw = NA_real_,
                                                         stat_rw = NA_real_, p_rw = NA_real_, p_gw_rw = NA_real_,
                                                         sel = NA_real_)
  dm_p <- function(e1, e0, h) tryCatch(ismi_dm_test(e1, e0, h)[["p"]], error = function(e) NA_real_)
  gw_p <- function(e1, e0, h) tryCatch(ismi_gw_test(e1, e0, h, gw)[["p"]], error = function(e) NA_real_)
  shrink_row <- function(m, N0, L, h, g1, g0) {
    row <- blank(m, N0, L, h)
    e1 <- g1$y - g1$f
    e0 <- g0$y - g0$f
    erw <- g1$y - g1$rw
    row[, first := g1$date[1L]]
    row[, n := length(e1)]
    row[, stat := 100 * (ismi_rmsfe(e1) / ismi_rmsfe(e0) - 1)]
    row[, p := dm_p(e1, e0, h)]
    row[, p_gw := gw_p(e1, e0, h)]
    row[, stat_rw := 100 * (ismi_rmsfe(e1) / ismi_rmsfe(erw) - 1)]
    row[, p_rw := dm_p(e1, erw, h)]
    row[, p_gw_rw := gw_p(e1, erw, h)]
    if (!is.null(g1$selected)) row[, sel := mean(g1$selected)]
    row
  }
  rows <- list()
  for (L in lags) {
    Z0 <- ismi_oos_design(D, base_vars, L)
    Z1 <- cbind(Z0, ismi_oos_design(D, add_var, L))
    for (h in horizons) {
      f0 <- f1 <- r0 <- r1 <- a0 <- a1 <- NULL
      if ("ols" %in% method && t_last - h - (s0 + h - 1L + min(n_init)) >= 0L) {
        f0 <- ismi_oos_ols(D, Z0, h, s0, min(n_init), t_last, target)
        f1 <- ismi_oos_ols(D, Z1, h, s0, min(n_init), t_last, target)
      }
      if ("ridge" %in% method && t_last - h - (s0 + h - 1L + n_val) >= 0L) {
        r0 <- ismi_ridge_paths(D, Z0, h, s0, t_last, grid, n_val, target)
        r1 <- ismi_ridge_paths(D, Z1, h, s0, t_last, grid, n_val, target)
      }
      if ("alasso" %in% method && t_last - h - (s0 + h - 1L + n_val) >= 0L) {
        a0 <- .ismi_alasso_call(D, Z0, h, s0, t_last, n_val, target, alasso, character(0))
        a1 <- .ismi_alasso_call(D, Z1, h, s0, t_last, n_val, target, alasso, paste0(add_var, "_L", 0:L))
      }
      for (N0 in n_init) {
        skip <- ncol(Z1) + 1L >= N0
        if ("ols" %in% method) {
          row <- blank("ols", N0, L, h)
          if (!skip && !is.null(f1) && any(f1$N >= N0)) {
            k <- f1$N >= N0
            e1 <- f1$y[k] - f1$f[k]
            e0 <- f0$y[k] - f0$f[k]
            row[, first := f1$date[k][1L]]
            row[, n := sum(k)]
            row[, stat := ismi_rmsfe(e1) / ismi_rmsfe(e0)]
            row[, p := dm_p(e1, e0, h)]
            row[, p_gw := gw_p(e1, e0, h)]
          }
          rows[[length(rows) + 1L]] <- row
        }
        if ("ridge" %in% method) {
          row <- blank("ridge", N0, L, h)
          if (!skip && !is.null(r1) && any(r1$N >= N0)) {
            row <- shrink_row("ridge", N0, L, h, ismi_ridge_select(r1, N0), ismi_ridge_select(r0, N0))
          }
          rows[[length(rows) + 1L]] <- row
        }
        if ("alasso" %in% method) {
          row <- blank("alasso", N0, L, h)
          if (!skip && !is.null(a1) && any(a1$N >= N0)) {
            row <- shrink_row("alasso", N0, L, h, ismi_alasso_select(a1, N0), ismi_alasso_select(a0, N0))
          }
          rows[[length(rows) + 1L]] <- row
        }
      }
    }
  }
  data.table::rbindlist(rows)
}

#' Out-of-sample results as a table
#'
#' @description
#' Arranges the results of \code{\link{ismi_oos_compare}} as in Tables 2 and 3 of the paper: initial window and lag
#' order in the rows, horizons in the columns, with \code{**} for p < 0.05 and \code{*} for p < 0.10.
#' @param oos the result of \code{\link{ismi_oos_compare}} (or the \code{oos} element of \code{\link{ismi_evaluate}}).
#' @param method \code{"ols"}, \code{"ridge"} or \code{"alasso"} (the adaptive lasso extension).
#' @param what for ridge and adaptive lasso: \code{"vs_without"} (Panel A) or \code{"vs_rw"} (Panel B, against the
#'   random walk).
#' @param test the p values behind the stars: \code{"dm"} (Diebold-Mariano, as in the paper) or \code{"gw"}
#'   (Giacomini-White).
#' @return A \code{data.table}.
#' @examples
#' oos <-
#'   data.frame(
#'       method  = "ols"
#'     , n_init  = 120
#'     , lags    = 0
#'     , h       = c(12, 24)
#'     , first   = as.Date(NA)
#'     , n       = 100
#'     , stat    = c(0.95, 0.9)
#'     , p       = c(0.2, 0.04)
#'     , p_gw    = c(0.3, 0.02)
#'     , stat_rw = NA
#'     , p_rw    = NA
#'     )
#' ismi_oos_table(
#'     oos    = oos
#'   , method = c("ols", "ridge", "alasso")[1]
#'   , what   = c("vs_without", "vs_rw")[1]
#'   , test   = c("dm", "gw")[1]
#'   )
#' @export
ismi_oos_table <- function(oos, method = c("ols", "ridge", "alasso"), what = c("vs_without", "vs_rw"),
                           test = c("dm", "gw")) {
  method <- match.arg(method)
  what <- match.arg(what)
  test <- match.arg(test)
  o <- data.table::as.data.table(oos)
  keep <- o$method == method
  o <- o[keep]
  v <- if (what == "vs_rw") o$stat_rw else o$stat
  pcol <- paste0(if (test == "gw") "p_gw" else "p", if (what == "vs_rw") "_rw" else "")
  if (!pcol %in% names(o)) .ismi_stop("ismi_oos_table", "`oos` has no column `", pcol, "`.")
  pv <- o[[pcol]]
  o$cell <- ifelse(is.na(v), "-", paste0(sprintf(if (method == "ols") "%.3f" else "%+.1f", v), .ismi_stars(pv)))
  w <- data.table::dcast(o, n_init + lags ~ h, value.var = "cell")
  data.table::setnames(w, setdiff(names(w), c("n_init", "lags")), paste0("h = ", setdiff(names(w), c("n_init", "lags"))))
  w[]
}

#' Evaluate an inflation momentum index in one call
#'
#' @description
#' Runs the tests of the paper for any country, target and set of controls:
#' \itemize{
#'   \item in-sample forecast regressions (Table 1, \code{\link{ismi_insample}}): year-over-year inflation one, two and
#'     three years ahead on current inflation and the index (or its two shares), with and without the controls,
#'     Newey-West errors with \eqn{h - 1}{h - 1} lags, each horizon on a common sample;
#'   \item local projections of the price level on index surprises (Figure 2, \code{\link{ismi_lp_price}});
#'   \item out-of-sample OLS and ridge comparisons (Tables 2-3, \code{\link{ismi_oos_compare}}), and on request the
#'     adaptive lasso extension (\code{"alasso"}).
#' }
#' The bootstrap checks of the paper are separate functions, because they take longer:
#' \code{\link{ismi_block_bootstrap}} (footnote 16), \code{\link{ismi_oos_bootstrap}} (footnote 20) and
#' \code{\link{ismi_oos_average}} (Table A7).
#' Defaults scale with the frequency (\eqn{m}{m} periods per year): horizons \eqn{m, 2m, 3m}{m, 2m, 3m}, local
#' projections to five years with \eqn{m}{m} lags, out-of-sample horizons from one to three years, initial windows of
#' 10, 15 and 20 years, and ridge validation from five years.
#' @param x an \code{"ismi"} object, or a data frame with \code{date}, \code{S_pos}, \code{S_neg}, \code{ISMI}.
#' @param data a data frame with \code{date}, the price level \code{price} and the controls (for example from
#'   \code{\link{ismi_make_controls}}).
#' @param price the column of the aggregate price level.
#' @param controls the controls (current values; lags are added where a test needs them).
#' @param target the column of year-over-year inflation; created from \code{price} when \code{data} lacks it.
#' @param oos_controls the controls of the out-of-sample tests (the paper drops the recession indicator).
#' @param horizons the in-sample horizons.
#' @param lp_horizons,lp_lags the local projection horizons and lags.
#' @param oos_horizons,oos_lags,oos_init,oos_start the out-of-sample settings (see \code{\link{ismi_oos_compare}}).
#' @param ridge_n_val the minimum estimation pairs for ridge validation forecasts (60 months in the paper; lower it for
#'   short samples).
#' @param parts the tests to run: any of \code{"insample"}, \code{"lp"}, \code{"ols"}, \code{"ridge"} and
#'   \code{"alasso"} (ridge and adaptive lasso are the slowest; adaptive lasso is not run by default).
#' @param start,end the sample of the in-sample tests.
#' @return An object of class \code{"ismi_eval"}: \code{insample} (\code{fits} and \code{table}), \code{lp},
#'   \code{oos}, \code{data} and \code{settings}.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' ev <-
#'   ismi_evaluate(
#'       x            = x
#'     , data         = sim$macro
#'     , price        = "p"
#'     , controls     = c("unrate", "oil")
#'     , target       = "pi12"
#'     , oos_controls = c("unrate", "oil")
#'     , horizons     = c(12, 24)
#'     , lp_horizons  = 0:24
#'     , lp_lags      = 12
#'     , oos_horizons = 12
#'     , oos_lags     = 0
#'     , oos_init     = 60
#'     , oos_start    = NULL
#'     , ridge_n_val  = 60
#'     , parts        = c("insample", "lp", "ols")
#'     , start        = NULL
#'     , end          = NULL
#'     )
#' ev
#' @export
ismi_evaluate <- function(x, data, price, controls, target = "infl_yoy", oos_controls = controls, horizons = NULL,
                          lp_horizons = NULL, lp_lags = NULL, oos_horizons = NULL, oos_lags = NULL, oos_init = NULL,
                          oos_start = NULL, ridge_n_val = NULL,
                          parts = c("insample", "lp", "ols", "ridge", "alasso"),
                          start = NULL, end = NULL) {
  fn <- "ismi_evaluate"
  if (missing(parts)) parts <- c("insample", "lp", "ols", "ridge")
  parts <- match.arg(parts, several.ok = TRUE)
  idx <- data.table::as.data.table(if (inherits(x, "ismi")) x$data else x)
  freq <- if (inherits(x, "ismi")) x$settings$freq else ismi_frequency(idx$date)
  ppy <- ismi_periods_per_year(freq)
  horizons <- horizons %or% (c(1L, 2L, 3L) * ppy)
  lp_horizons <- lp_horizons %or% 0:(5L * ppy)
  lp_lags <- lp_lags %or% ppy
  oos_horizons <- oos_horizons %or% unique(round(c(1, 1.5, 2, 2.5, 3) * ppy))
  oos_lags <- oos_lags %or% unique(round(c(0, 1, 3, 6, 12) * ppy / 12))
  oos_init <- oos_init %or% (c(10L, 15L, 20L) * ppy)
  data <- data.table::as.data.table(data)
  if (!price %in% names(data)) .ismi_stop(fn, "`data` has no column `", price, "`.")
  D <- merge(data[, setdiff(names(data), c("S_pos", "S_neg", "ISMI")), with = FALSE],
             idx[, c("date", "S_pos", "S_neg", "ISMI"), with = FALSE], by = "date")
  data.table::setorderv(D, "date")
  if (!target %in% names(D)) data.table::set(D, j = target, value = 100 * (D[[price]] / ismi_shift(D[[price]], ppy) - 1))
  controls <- setdiff(controls, target)
  oos_controls <- setdiff(oos_controls, target)
  miss <- setdiff(c(controls, oos_controls), names(D))
  if (length(miss)) .ismi_stop(fn, "`data` has no column(s) ", paste(miss, collapse = ", "), ".")
  start <- start %or% min(D$date[!is.na(D$ISMI)])
  end <- end %or% max(D$date)
  out <- list(data = D, settings = list(freq = freq, target = target, price = price, controls = controls,
                                        oos_controls = oos_controls, horizons = horizons, lp_horizons = lp_horizons,
                                        lp_lags = lp_lags, oos_horizons = oos_horizons, oos_lags = oos_lags,
                                        oos_init = oos_init))
  if ("insample" %in% parts) {
    specs <- list(target, c(target, "S_pos", "S_neg"), c(target, "ISMI"))
    if (length(controls)) specs <- c(specs, list(c(target, controls), c(target, "S_pos", "S_neg", controls),
                                                 c(target, "ISMI", controls)))
    fits <- unlist(lapply(horizons, function(h)
      ismi_insample(D, h, specs, target, unique(c(target, controls, "S_pos", "S_neg", "ISMI")), start, end)),
      recursive = FALSE)
    nsp <- length(specs)
    tab <- ismi_reg_table(fits, c(target, "S_pos", "S_neg", "ISMI"), c("Inflation (y/y)", "S+", "S-", "ISMI"),
                          extra = list(Controls = rep(rep(c("No", "Yes"), each = 3L)[seq_len(nsp)], length(horizons)),
                                       Horizon = rep(paste0(horizons, substr(freq, 1L, 1L)), each = nsp)))
    out$insample <- list(fits = fits, table = tab)
  }
  if ("lp" %in% parts) {
    out$lp <- data.table::rbindlist(lapply(c("ISMI", "S_pos", "S_neg"), function(v)
      ismi_lp_price(D, v, price, unique(c(target, controls)), lp_horizons, lp_lags, start, end)))
  }
  meth <- intersect(c("ols", "ridge", "alasso"), parts)
  if (length(meth)) {
    out$oos <- ismi_oos_compare(D, target, unique(c(target, oos_controls)), "ISMI", oos_horizons, oos_lags, oos_init,
                                oos_start, meth, n_val = ridge_n_val %or% (5L * ppy))
  }
  structure(out, class = "ismi_eval")
}

#' @rdname ismi_evaluate
#' @param ... ignored.
#' @export
print.ismi_eval <- function(x, ...) {
  cat("Evaluation of the index:", x$settings$target, "\n")
  if (!is.null(x$insample)) {
    cat("\nIn-sample regressions (Newey-West standard errors in parentheses; ** p < 0.05, * p < 0.10)\n")
    tb <- x$insample$table
    rownames(tb) <- rep("", nrow(tb))
    print(noquote(tb), right = TRUE)
  }
  if (!is.null(x$lp)) {
    hs <- unique(c(min(x$lp$h), stats::median(x$lp$h), max(x$lp$h)))
    l <- x$lp[x$lp$h %in% hs]
    cat("\nPrice-level response to a one-standard-deviation surprise (percent)\n")
    w <- data.table::dcast(l, var ~ h, value.var = "b")
    data.table::setnames(w, setdiff(names(w), "var"), paste0("h = ", setdiff(names(w), "var")))
    print(w, digits = 3)
  }
  if (!is.null(x$oos)) {
    o <- x$oos[!is.na(x$oos$stat)]
    for (mth in unique(o$method)) {
      keep <- o$method == mth
      oo <- o[keep]
      if (mth == "ols") {
        cat(sprintf("\nOut-of-sample OLS: the index lowers the RMSFE in %d of %d comparisons\n", sum(oo$stat < 1),
                    nrow(oo)))
      } else if (mth == "ridge") {
        cat(sprintf("\nOut-of-sample ridge: mean change in RMSFE from adding the index %+.1f%%; against the random walk %+.1f%%\n",
                    mean(oo$stat), mean(oo$stat_rw)))
      } else {
        cat(sprintf("\nOut-of-sample adaptive lasso (extension): mean change in RMSFE %+.1f%%; against the random walk %+.1f%%; index kept at %.0f%% of dates\n",
                    mean(oo$stat), mean(oo$stat_rw), 100 * mean(oo$sel, na.rm = TRUE)))
      }
    }
  }
  invisible(x)
}
