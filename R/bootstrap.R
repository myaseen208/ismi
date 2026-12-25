#' Average RMSFE change across lag orders with delta-method tests (Table A7)
#'
#' @description
#' Table A7 of Lansing and Shapiro (2026) summarises the out-of-sample gains of small ridge models (a constant,
#' 12-month inflation and its lags, and the index with the same lags; Panel B adds core inflation) over lag orders.
#' For each horizon, with \eqn{K}{K} lag orders and mean squared forecast errors \eqn{m_{1k}}{m1[k]} of the model
#' and \eqn{m_{0k}}{m0[k]} of its comparison,
#' \deqn{A = \frac{100}{K}\sum_{k=1}^{K}\Bigl(\sqrt{m_{1k}/m_{0k}} - 1\Bigr),}{A = (100 / K) sum_k (sqrt(m1[k] /
#' m0[k]) - 1),}
#' the average percentage change in RMSFE. All lag orders are evaluated on the same forecast dates. Its standard error
#' comes from the delta method: the \eqn{2K}{2K} squared-error series have a Bartlett long-run covariance
#' \eqn{\hat\Omega}{Omega} with \eqn{h - 1}{h - 1} lags, and \eqn{\mathrm{se}(A) = \sqrt{g^\top\hat\Omega g/n}}{se(A)
#' = sqrt(g' Omega g / n)} with gradient \eqn{\partial A/\partial m_{1k} = \frac{50}{K}(m_{1k}m_{0k})^{-1/2}}{dA /
#' dm1[k] = (50 / K) / sqrt(m1[k] m0[k])} and \eqn{\partial A/\partial m_{0k} = -\frac{50}{K}m_{1k}^{1/2}m_{0k}^{-3/2}}{dA
#' / dm0[k] = -(50 / K) sqrt(m1[k]) / m0[k]^1.5}. The test of \eqn{A = 0}{A = 0} is two-sided and normal.
#'
#' The three columns of the table are \code{what = "vs_without"} (adding the index), \code{"without_vs_rw"} (the
#' model without the index against the random walk) and \code{"vs_rw"} (the model with the index against the random
#' walk). The paper's settings are ridge, lag orders 1 to 3, a 15-year initial window, estimation from January 1970
#' and horizons of 12 to 36 months. \code{method = "alasso"} uses the adaptive lasso extension (\code{\link{ismi_alasso_paths}}).
#' @inheritParams ismi_oos_compare
#' @param lags the lag orders averaged.
#' @param n_init one initial estimation window.
#' @param method \code{"ridge"}, \code{"ols"} or \code{"alasso"}.
#' @param what \code{"vs_without"} (with against without the index), \code{"vs_rw"} (with the index against the
#'   random walk) or \code{"without_vs_rw"} (without the index against the random walk); several give one row each.
#' @param alasso settings of \code{\link{ismi_alasso_paths}}: a list with any of \code{n_lambda},
#'   \code{lambda_min_ratio}, \code{gamma}, \code{ridge_first}.
#' @return A \code{data.table}, one row per horizon and comparison: \code{method}, \code{what}, \code{n_init},
#'   \code{h}, \code{lags}, \code{n}
#'   (common forecast dates), \code{avg} (percent), \code{se}, \code{z}, \code{p}, and \code{change_k} for each lag
#'   order \eqn{k}{k}.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' ismi_oos_average(
#'     data      = D
#'   , target    = "pi12"
#'   , base_vars = c("pi12", "unrate")
#'   , add_var   = "ISMI"
#'   , horizons  = c(12, 24)
#'   , lags      = 1:3
#'   , n_init    = 120
#'   , start     = "1969-01-01"
#'   , method    = c("ridge", "ols", "alasso")[2]
#'   , what      = c("vs_without", "without_vs_rw", "vs_rw")
#'   )
#' @export
ismi_oos_average <- function(data, target = "pi12", base_vars, add_var = "ISMI", horizons = 12, lags = 1:3,
                             n_init = 180, start = NULL, method = c("ridge", "ols", "alasso"),
                             what = c("vs_without", "without_vs_rw", "vs_rw"), grid = 10^seq(-4, 4, length.out = 25), n_val = 60L,
                             alasso = list()) {
  fn <- "ismi_oos_average"
  method <- match.arg(method)
  what <- match.arg(what, several.ok = TRUE)
  if (length(n_init) != 1L) .ismi_stop(fn, "give one initial window `n_init`.")
  st <- .ismi_oos_setup(data, target, base_vars, add_var, start, fn)
  D <- st$D
  rows <- list()
  for (h in horizons) {
    E <- lapply(lags, function(L) .ismi_oos_errors(D, base_vars, add_var, L, h, st$s0, st$t_last, n_init, method,
                                                   target, grid, n_val, alasso))
    for (wh in what) {
      row <- data.table::data.table(method = method, what = wh, n_init = as.integer(n_init), h = as.integer(h),
                                    lags = paste(range(lags), collapse = "-"), n = NA_integer_, avg = NA_real_,
                                    se = NA_real_, z = NA_real_, p = NA_real_)
      if (!any(vapply(E, is.null, logical(1)))) {
        P <- lapply(E, function(e) {
          out <- switch(wh,
            vs_without = data.table::data.table(date = e$date, e1 = e$e1, e0 = e$e0),
            vs_rw = data.table::data.table(date = e$date, e1 = e$e1, e0 = e$erw),
            without_vs_rw = data.table::data.table(date = e$date, e1 = e$e0, e0 = e$erw))
          out[stats::complete.cases(out)]
        })
        common <- Reduce(intersect, lapply(P, function(e) as.numeric(e$date)))
        if (length(common) > 3L) {
          K <- length(lags)
          L1 <- matrix(sapply(P, function(e) e$e1[match(common, as.numeric(e$date))]^2), ncol = K)
          L0 <- matrix(sapply(P, function(e) e$e0[match(common, as.numeric(e$date))]^2), ncol = K)
          m1 <- colMeans(L1)
          m0 <- colMeans(L0)
          chg <- 100 * (sqrt(m1 / m0) - 1)
          g <- c((50 / K) / sqrt(m1 * m0), -(50 / K) * sqrt(m1) / m0^1.5)
          Om <- .ismi_lrv(cbind(L1, L0), h - 1L)
          se_a <- sqrt(max(as.numeric(crossprod(g, Om %*% g)), 0) / length(common))
          row[, n := length(common)]
          row[, avg := mean(chg)]
          row[, se := se_a]
          row[, z := avg / se]
          row[, p := 2 * stats::pnorm(-abs(z))]
          for (k in seq_len(K)) data.table::set(row, j = paste0("change_", lags[k]), value = chg[k])
        }
      }
      rows[[length(rows) + 1L]] <- row
    }
  }
  data.table::rbindlist(rows, fill = TRUE)
}

#' Bootstrap p values for the out-of-sample OLS gains (footnote 20)
#'
#' @description
#' The Diebold-Mariano test is conservative for nested models: under the null the larger model carries estimation
#' noise, so its RMSFE ratio sits above one. Lansing and Shapiro (2026, footnote 20) therefore also simulate data
#' under the model without the index and repeat the expanding-window comparisons. This function does that with a
#' fixed-regressor bootstrap in the spirit of Clark and McCracken (2012):
#' \enumerate{
#'   \item fit the model without the index, \eqn{\pi_{s+h} = c + \beta^\top Z_{0,s} + e_s}{pi[s + h] = c + beta'
#'     Z0[s] + e[s]}, by least squares on the whole sample;
#'   \item draw new outcomes \eqn{\pi^*_{s+h} = \hat c + \hat\beta^\top Z_{0,s} + e^*_s}{pi*[s + h] = c-hat + beta-hat'
#'     Z0[s] + e*[s]}, the residuals \eqn{e^*}{e*} resampled in moving blocks (of length \code{block}, at least
#'     \eqn{h}{h}, so the overlap of \eqn{h}{h}-step errors is kept), predictors held fixed;
#'   \item recompute the expanding-window forecasts with and without the index (\code{\link{ismi_oos_ols}}) and their
#'     RMSFE ratio, for every initial window. All draws share the predictors, so the compiled routine fits them in one
#'     pass per model (one factorization per date for all \eqn{B}{B} outcome series).
#' }
#' The p value is the share of bootstrap ratios at or below the observed one, \eqn{(1 + \#\{r^* \le r\})/(B +
#' 1)}{(1 + #(r* <= r)) / (B + 1)}: one-sided, against the index improving the forecasts.
#' @inheritParams ismi_oos_compare
#' @param B the number of bootstrap samples.
#' @param block the block length (default \eqn{\max(h, 12)}{max(h, 12)}).
#' @param seed an optional random seed.
#' @return A \code{data.table}: \code{n_init}, \code{lags}, \code{h}, \code{n}, \code{stat} (RMSFE ratio),
#'   \code{p_dm}, \code{p_boot}, \code{B}, \code{block}.
#' @references Clark, T. E. and McCracken, M. W. (2012). Reality checks and comparisons of nested predictive models.
#'   \emph{Journal of Business and Economic Statistics}, 30(1), 53-66.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' ismi_oos_bootstrap(
#'     data      = D
#'   , target    = "pi12"
#'   , base_vars = c("pi12", "unrate")
#'   , add_var   = "ISMI"
#'   , horizons  = 12
#'   , lags      = 0
#'   , n_init    = 120
#'   , start     = "1969-01-01"
#'   , B         = 19
#'   , block     = NULL
#'   , seed      = 1
#'   )
#' @export
ismi_oos_bootstrap <- function(data, target = "pi12", base_vars, add_var = "ISMI", horizons = 12, lags = 0,
                               n_init = 120, start = NULL, B = 499L, block = NULL, seed = NULL) {
  fn <- "ismi_oos_bootstrap"
  if (!is.null(seed)) set.seed(seed)
  st <- .ismi_oos_setup(data, target, base_vars, add_var, start, fn)
  D <- st$D
  s0 <- st$s0
  t_last <- st$t_last
  ratio <- function(f1, f0, N0) {
    k <- f1$N >= N0
    ismi_rmsfe(f1$y[k] - f1$f[k]) / ismi_rmsfe(f0$y[k] - f0$f[k])
  }
  rows <- list()
  for (L in lags) {
    Z0 <- ismi_oos_design(D, base_vars, L)
    Z1 <- cbind(Z0, ismi_oos_design(D, add_var, L))
    for (h in horizons) {
      N0s <- n_init[ncol(Z1) + 1L < n_init]
      if (!length(N0s) || t_last - h - (s0 + h - 1L + min(N0s)) < 0L) next
      f0 <- ismi_oos_ols(D, Z0, h, s0, min(N0s), t_last, target)
      f1 <- ismi_oos_ols(D, Z1, h, s0, min(N0s), t_last, target)
      obs <- vapply(N0s, function(N0) ratio(f1, f0, N0), numeric(1))
      pdm <- vapply(N0s, function(N0) {
        k <- f1$N >= N0
        tryCatch(ismi_dm_test(f1$y[k] - f1$f[k], f0$y[k] - f0$f[k], h)[["p"]], error = function(e) NA_real_)
      }, numeric(1))
      y <- ismi_shift(D[[target]], -h)
      rws <- s0:(t_last - h)
      rws <- rws[stats::complete.cases(Z0[rws, , drop = FALSE], y[rws])]
      X <- cbind(1, Z0[rws, , drop = FALSE])
      cf <- qr.coef(qr(X), y[rws])
      cf[is.na(cf)] <- 0
      fit <- as.vector(X %*% cf)
      res <- y[rws] - fit
      nr <- length(rws)
      bl <- min(block %or% max(h, 12L), nr)
      Ys <- matrix(NA_real_, nrow(D), B)
      for (b in seq_len(B)) {
        starts <- sample.int(nr - bl + 1L, ceiling(nr / bl), replace = TRUE)
        idx <- as.vector(outer(0:(bl - 1L), starts, "+"))[seq_len(nr)]
        Ys[rws, b] <- fit + res[idx]
      }
      us <- f1$u
      ok0 <- stats::complete.cases(Z0) & !is.na(Ys[, 1L])
      ok1 <- stats::complete.cases(Z1) & !is.na(Ys[, 1L])
      ok0[seq_len(s0 - 1L)] <- FALSE
      ok1[seq_len(s0 - 1L)] <- FALSE
      E0 <- Ys[us, , drop = FALSE] - .ismi_oos_ols_fit(Z0, Ys, ok0, s0, us, h)
      E1 <- Ys[us, , drop = FALSE] - .ismi_oos_ols_fit(Z1, Ys, ok1, s0, us, h)
      draws <- vapply(N0s, function(N0) {
        k <- f1$N >= N0
        sqrt(colMeans(E1[k, , drop = FALSE]^2, na.rm = TRUE) / colMeans(E0[k, , drop = FALSE]^2, na.rm = TRUE))
      }, numeric(B))
      draws <- matrix(draws, nrow = B)
      for (j in seq_along(N0s)) {
        rows[[length(rows) + 1L]] <-
          data.table::data.table(n_init = as.integer(N0s[j]), lags = as.integer(L), h = as.integer(h),
                                 n = sum(f1$N >= N0s[j]), stat = obs[j], p_dm = pdm[j],
                                 p_boot = (1 + sum(draws[, j] <= obs[j], na.rm = TRUE)) / (B + 1),
                                 B = as.integer(B), block = as.integer(bl))
      }
    }
  }
  data.table::rbindlist(rows)
}

#' Block-weighted bootstrap of the in-sample coefficients (footnote 16)
#'
#' @description
#' The ISMI is a generated regressor: it comes from rolling AR fits of every category, so the usual standard errors of
#' the predictive regression ignore that the index itself is estimated. Lansing and Shapiro (2026, footnote 16) check
#' the in-sample results with a block-weighted bootstrap that re-estimates all category models and reconstructs the
#' index in each draw. Here a draw
#' \enumerate{
#'   \item cuts the months into consecutive blocks of \code{block} months (with a random offset) and gives each block a
#'     random weight from an exponential distribution with mean one;
#'   \item refits every category's benchmark by weighted least squares with those weights and rebuilds the ISMI, with
#'     all other settings of \code{x};
#'   \item runs the weighted predictive regression of \eqn{\pi_{t+h}}{pi[t + h]} on current inflation, the index and
#'     the controls with the same weights.
#' }
#' From the \eqn{B}{B} draws of the index coefficient \eqn{\hat\theta^*}{theta*} the function reports the basic
#' \eqn{(2\hat\theta - q_{1-\alpha/2}, 2\hat\theta - q_{\alpha/2})}{(2 theta - q[1 - a / 2], 2 theta - q[a / 2])}
#' and percentile \eqn{(q_{\alpha/2}, q_{1-\alpha/2})}{(q[a / 2], q[1 - a / 2])} intervals. The paper uses 60-month
#' blocks (and 120 as a check) with controls. Each draw refits the whole index, so allow time for large panels.
#' @param x an \code{"ismi"} object.
#' @param data a data frame with \code{date}, \code{target} and the controls.
#' @param target the year-over-year inflation column.
#' @param controls the control columns (empty for none).
#' @param horizons the forecast horizons.
#' @param var the index column tested: \code{"ISMI"}, \code{"S_pos"} or \code{"S_neg"}.
#' @param block the block length in periods.
#' @param B the number of draws.
#' @param level the confidence level.
#' @param start,end the regression sample.
#' @param seed an optional random seed.
#' @return An object of class \code{"ismi_boot"}: \code{table} (a \code{data.table} with \code{h}, \code{n},
#'   \code{estimate}, \code{se_boot}, \code{basic_lo}, \code{basic_hi}, \code{pct_lo}, \code{pct_hi}), \code{draws}
#'   (one column per horizon) and \code{settings}.
#' @examples
#' \donttest{
#' sim <- ismi_simulate(n_months = 300, n_categories = 15, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' bb <-
#'   ismi_block_bootstrap(
#'       x        = x
#'     , data     = sim$macro
#'     , target   = "pi12"
#'     , controls = "unrate"
#'     , horizons = c(12, 24)
#'     , var      = "ISMI"
#'     , block    = 60
#'     , B        = 19
#'     , level    = 0.95
#'     , start    = NULL
#'     , end      = NULL
#'     , seed     = 1
#'     )
#' bb
#' }
#' @export
ismi_block_bootstrap <- function(x, data, target = "pi12", controls = character(0), horizons = c(12, 24, 36),
                                 var = "ISMI", block = 60L, B = 199L, level = 0.95, start = NULL, end = NULL,
                                 seed = NULL) {
  fn <- "ismi_block_bootstrap"
  if (!inherits(x, "ismi")) .ismi_stop(fn, "`x` must be an \"ismi\" object.")
  if (is.null(x$args)) .ismi_stop(fn, "`x` was made by an older version of ismi; refit it with ismi().")
  var <- match.arg(var, c("ISMI", "S_pos", "S_neg"))
  if (!is.null(seed)) set.seed(seed)
  data <- data.table::as.data.table(data)
  miss <- setdiff(c("date", target, controls), names(data))
  if (length(miss)) .ismi_stop(fn, "`data` has no column(s) ", paste(miss, collapse = ", "), ".")
  base <- data[, setdiff(names(data), c("S_pos", "S_neg", "ISMI")), with = FALSE]
  start <- if (is.null(start)) min(x$data$date[!is.na(x$data$ISMI)]) else ismi_parse_month(start)
  end <- if (is.null(end)) max(base$date) else ismi_parse_month(end)
  regs <- unique(c(target, var, controls))
  est <- function(idx, w_time) {
    D <- merge(base, idx[, c("date", var), with = FALSE], by = "date")
    data.table::setorderv(D, "date")
    vapply(horizons, function(h) {
      yl <- ismi_shift(D[[target]], -h)
      X <- cbind(1, as.matrix(D[, regs, with = FALSE]))
      ok <- D$date >= start & D$date <= end & stats::complete.cases(X, yl)
      wt <- if (is.null(w_time)) rep(1, sum(ok)) else w_time[match(D$date[ok], x$dates)]
      f <- stats::lm.wfit(X[ok, , drop = FALSE], yl[ok], wt)
      f$coefficients[[3L]]
    }, numeric(1))
  }
  nobs <- vapply(horizons, function(h) {
    D <- merge(base, x$data[, c("date", var), with = FALSE], by = "date")
    yl <- ismi_shift(D[[target]], -h)
    sum(D$date >= start & D$date <= end & stats::complete.cases(D[, regs, with = FALSE], yl))
  }, numeric(1))
  theta <- est(x$data, NULL)
  Tn <- length(x$dates)
  args <- x$args
  args$threads <- args$threads %or% getOption("ismi.threads", 2L)
  draws <- matrix(NA_real_, B, length(horizons))
  on.exit(.ismi_state$obs_w <- NULL, add = TRUE)
  for (b in seq_len(B)) {
    off <- sample.int(block, 1L) - 1L
    id <- (seq_len(Tn) - 1L + off) %/% block + 1L
    w <- stats::rexp(max(id))[id]
    .ismi_state$obs_w <- w
    xb <- do.call(ismi, c(list(prices = x$panel), args))
    .ismi_state$obs_w <- NULL
    draws[b, ] <- est(xb$data, w)
  }
  a <- (1 - level) / 2
  q <- apply(draws, 2L, stats::quantile, probs = c(a, 1 - a), na.rm = TRUE, names = FALSE)
  q <- matrix(q, nrow = 2L)
  tab <- data.table::data.table(h = as.integer(horizons), n = as.integer(nobs), estimate = theta,
                                se_boot = apply(draws, 2L, stats::sd, na.rm = TRUE),
                                basic_lo = 2 * theta - q[2L, ], basic_hi = 2 * theta - q[1L, ],
                                pct_lo = q[1L, ], pct_hi = q[2L, ])
  colnames(draws) <- paste0("h", horizons)
  structure(list(table = tab, draws = draws,
                 settings = list(var = var, target = target, controls = controls, block = as.integer(block),
                                 B = as.integer(B), level = level, start = start, end = end)),
            class = "ismi_boot")
}

#' @rdname ismi_block_bootstrap
#' @param ... ignored.
#' @export
print.ismi_boot <- function(x, ...) {
  s <- x$settings
  cat(sprintf("Block-weighted bootstrap of the %s coefficient (%d draws, %d-period blocks, %s controls)\n", s$var, s$B,
              s$block, if (length(s$controls)) "with" else "without"))
  cat(sprintf("%g%% basic and percentile intervals\n\n", 100 * s$level))
  print(x$table, digits = 3)
  invisible(x)
}

# Shared set-up of the out-of-sample functions: checks, first estimation row and last target row.
.ismi_oos_setup <- function(data, target, base_vars, add_var, start, fn) {
  D <- as.data.frame(data)
  miss <- setdiff(c("date", target, base_vars, add_var), names(D))
  if (length(miss)) .ismi_stop(fn, "missing column(s): ", paste(miss, collapse = ", "), ".")
  s0 <- if (is.null(start)) {
    which(stats::complete.cases(D[, unique(c(base_vars, add_var)), drop = FALSE]))[1L]
  } else {
    which(D$date >= .ismi_as_month(start, fn))[1L]
  }
  if (is.na(s0)) .ismi_stop(fn, "no complete rows after `start`.")
  list(D = D, s0 = s0, t_last = max(which(!is.na(D[[target]]))))
}

# Forecast errors with (e1) and without (e0) the added predictor and of the random walk (erw), for one lag order,
# horizon, initial window and method; NULL when the sample is too short.
.ismi_oos_errors <- function(D, base_vars, add_var, L, h, s0, t_last, N0, method, target, grid, n_val, alasso) {
  Z0 <- ismi_oos_design(D, base_vars, L)
  Z1 <- cbind(Z0, ismi_oos_design(D, add_var, L))
  if (ncol(Z1) + 1L >= N0) return(NULL)
  if (method == "ols") {
    if (t_last - h - (s0 + h - 1L + N0) < 0L) return(NULL)
    f0 <- ismi_oos_ols(D, Z0, h, s0, N0, t_last, target)
    f1 <- ismi_oos_ols(D, Z1, h, s0, N0, t_last, target)
    return(data.table::data.table(date = f1$date, e1 = f1$y - f1$f, e0 = f0$y - f0$f,
                                  erw = f1$y - D[[target]][f1$u]))
  }
  if (t_last - h - (s0 + h - 1L + n_val) < 0L) return(NULL)
  if (method == "ridge") {
    r0 <- ismi_ridge_paths(D, Z0, h, s0, t_last, grid, n_val, target)
    r1 <- ismi_ridge_paths(D, Z1, h, s0, t_last, grid, n_val, target)
    if (!any(r1$N >= N0)) return(NULL)
    g0 <- ismi_ridge_select(r0, N0)
    g1 <- ismi_ridge_select(r1, N0)
  } else {
    a0 <- .ismi_alasso_call(D, Z0, h, s0, t_last, n_val, target, alasso, character(0))
    a1 <- .ismi_alasso_call(D, Z1, h, s0, t_last, n_val, target, alasso, paste0(add_var, "_L", 0:L))
    if (!any(a1$N >= N0)) return(NULL)
    g0 <- ismi_alasso_select(a0, N0)
    g1 <- ismi_alasso_select(a1, N0)
  }
  out <- data.table::data.table(date = g1$date, e1 = g1$y - g1$f, e0 = g0$y - g0$f, erw = g1$y - g1$rw)
  if (!is.null(g1$selected)) out[, selected := g1$selected]
  out[]
}

.ismi_alasso_call <- function(D, Z, h, s0, t_last, n_val, target, alasso, track) {
  a <- utils::modifyList(list(n_lambda = 25L, lambda_min_ratio = 1e-4, gamma = 1, ridge_first = 0.01), alasso)
  ismi_alasso_paths(D, Z, h, s0, t_last, a$n_lambda, a$lambda_min_ratio, a$gamma, a$ridge_first, n_val, target,
                    track = match(track, colnames(Z)))
}
