#' Least squares with heteroskedasticity- and autocorrelation-consistent standard errors
#'
#' @description
#' \code{ismi_ols()} fits \eqn{y = X\beta + e}{y = X beta + e} by least squares (QR) and returns the coefficients with
#' one of three covariance estimators, computed directly (no extra package):
#' \itemize{
#'   \item \code{"nw"}: Newey-West with Bartlett weights and \eqn{L}{L} lags, no prewhitening and no small-sample
#'     adjustment, \eqn{\hat V = (X^\top X)^{-1}\hat S(X^\top X)^{-1}}{V = (X'X)^-1 S (X'X)^-1},
#'     \deqn{\hat S = \hat\Gamma_0 + \sum_{l=1}^{L}\Bigl(1 - \frac{l}{L + 1}\Bigr)(\hat\Gamma_l + \hat\Gamma_l^\top),
#'     \qquad \hat\Gamma_l = \sum_{t=l+1}^{n} x_t\hat e_t\,\hat e_{t-l}x_{t-l}^\top;}{S = Gamma_0 + sum_l (1 - l / (L +
#'     1)) (Gamma_l + Gamma_l'), Gamma_l = sum_t x_t e_t e_(t - l) x_(t - l)';}
#'     the forecast regressions of the paper use \eqn{L = h - 1}{L = h - 1} (overlapping \eqn{h}{h}-month outcomes).
#'   \item \code{"hc1"}: White's estimator times \eqn{n/(n - k)}{n / (n - k)} (the local projections of Figure 2).
#'   \item \code{"iid"}: the classical \eqn{\hat\sigma^2(X^\top X)^{-1}}{sigma-hat^2 (X'X)^-1}.
#' }
#' The p values are two-sided normal. Rows with a missing value are dropped. Collinear regressors (for example a real
#' rate next to the nominal rate and inflation) are dropped with a warning; their coefficients are \code{NA}.
#' @param data a data frame.
#' @param y the response column.
#' @param x the regressor columns (a constant is added).
#' @param se \code{"nw"}, \code{"hc1"} or \code{"iid"}.
#' @param lag the Newey-West lag \eqn{L}{L}.
#' @return A list of class \code{"ismi_ols"}: \code{coef} (a \code{data.table}: \code{term}, \code{estimate},
#'   \code{se}, \code{z}, \code{p}), \code{b}, \code{V}, \code{residuals}, \code{n}, \code{k}, \code{r2}, \code{ar2},
#'   \code{se_type}, \code{lag}, \code{rows} (the rows used), \code{dropped} (collinear regressors left out).
#' @examples
#' set.seed(1)
#' d <- data.frame(y = cumsum(stats::rnorm(200)), x = stats::rnorm(200))
#' ismi_ols(
#'     data = d
#'   , y    = "y"
#'   , x    = "x"
#'   , se   = c("nw", "hc1", "iid")[1]
#'   , lag  = 4
#'   )
#' @export
ismi_ols <- function(data, y, x, se = c("nw", "hc1", "iid"), lag = 0L) {
  fn <- "ismi_ols"
  se <- match.arg(se)
  miss <- setdiff(c(y, x), names(data))
  if (length(miss)) .ismi_stop(fn, "column(s) not found: ", paste(miss, collapse = ", "), ".")
  X <- cbind(`(Intercept)` = 1, as.matrix(as.data.frame(data)[, x, drop = FALSE]))
  yy <- as.numeric(data[[y]])
  ok <- stats::complete.cases(X, yy)
  X <- X[ok, , drop = FALSE]
  yy <- yy[ok]
  n <- nrow(X)
  if (n <= ncol(X)) .ismi_stop(fn, "too few complete rows (", n, ") for ", ncol(X), " coefficients.")
  qx <- qr(X)
  all_names <- colnames(X)
  dropped <- character(0)
  if (qx$rank < ncol(X)) {
    dropped <- colnames(X)[qx$pivot[-seq_len(qx$rank)]]
    warning(fn, "(): the regressors are collinear; dropped ", paste(dropped, collapse = ", "), ".", call. = FALSE)
    X <- X[, setdiff(colnames(X), dropped), drop = FALSE]
    qx <- qr(X)
  }
  b <- qr.coef(qx, yy)
  e <- as.numeric(yy - X %*% b)
  XtXi <- chol2inv(qr.R(qx))[order(qx$pivot), order(qx$pivot)]
  k <- ncol(X)
  V <- switch(se,
              iid = XtXi * sum(e^2) / (n - k),
              hc1 = n / (n - k) * XtXi %*% crossprod(X * e) %*% XtXi,
              nw = XtXi %*% .ismi_nw_meat(X * e, lag) %*% XtXi)
  dimnames(V) <- list(colnames(X), colnames(X))
  s <- sqrt(pmax(diag(V), 0))
  z <- b / s
  tss <- sum((yy - mean(yy))^2)
  r2 <- 1 - sum(e^2) / tss
  full <- function(v) stats::setNames(unname(v)[match(all_names, colnames(X))], all_names)
  bf <- full(b)
  sf <- full(s)
  zf <- full(z)
  structure(list(coef = data.table::data.table(term = all_names, estimate = unname(bf), se = unname(sf), z = unname(zf),
                                               p = unname(2 * stats::pnorm(-abs(zf)))),
                 b = bf, V = V, residuals = e, n = n, k = k, r2 = r2,
                 ar2 = 1 - (1 - r2) * (n - 1) / (n - k), se_type = se, lag = lag, rows = which(ok),
                 dropped = dropped),
            class = "ismi_ols")
}

# Bartlett-weighted long-run covariance of the score rows U (n x k)
.ismi_nw_meat <- function(U, lag) {
  S <- crossprod(U)
  n <- nrow(U)
  if (lag > 0) for (l in seq_len(min(lag, n - 1L))) {
    G <- crossprod(U[(l + 1L):n, , drop = FALSE], U[seq_len(n - l), , drop = FALSE])
    S <- S + (1 - l / (lag + 1)) * (G + t(G))
  }
  S
}

#' @rdname ismi_ols
#' @param ... ignored.
#' @export
print.ismi_ols <- function(x, ...) {
  cat(sprintf("Least squares, n = %d, R2 = %.3f, adjusted R2 = %.3f, %s standard errors%s\n", x$n, x$r2, x$ar2,
              toupper(x$se_type), if (x$se_type == "nw") sprintf(" (%d lags)", x$lag) else ""))
  print(x$coef, digits = 4)
  invisible(x)
}

#' In-sample forecast regressions (Table 1)
#'
#' @description
#' For each specification \eqn{X}{X}, regresses the target \eqn{h}{h} months ahead on current predictors,
#' \deqn{\pi_{t+h} = c + \beta^\top X_t + e_{t+h},}{pi[t + h] = c + beta' X[t] + e[t + h],}
#' with Newey-West standard errors using \eqn{h - 1}{h - 1} lags (the overlap of \eqn{h}{h}-month changes). All
#' specifications share one sample: the months where the target and every variable in \code{sample_vars} are observed,
#' so the fit comparisons use identical observations.
#' @param data a monthly data frame with a \code{date} column.
#' @param h the horizon in months.
#' @param specs a list of character vectors of regressors (one per column of the table).
#' @param target the variable forecast (12-month inflation, \code{"pi12"}, in the paper).
#' @param sample_vars the variables that define the common sample.
#' @param start,end the first and last predictor months.
#' @return A list of \code{\link{ismi_ols}} results, one per specification.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' res <-
#'   ismi_insample(
#'       data        = D
#'     , h           = 12
#'     , specs       = list("pi12", c("pi12", "ISMI"))
#'     , target      = "pi12"
#'     , sample_vars = c("pi12", "ISMI")
#'     , start       = NULL
#'     , end         = NULL
#'     )
#' res[[2]]
#' @export
ismi_insample <- function(data, h, specs, target = "pi12", sample_vars = unique(unlist(specs)), start = NULL, end = NULL) {
  D <- as.data.frame(data)
  D$y_lead <- ismi_shift(D[[target]], -h)
  if (is.null(start)) start <- min(D$date)
  if (is.null(end)) end <- max(D$date)
  ok <- D$date >= ismi_parse_month(start) & D$date <= ismi_parse_month(end) &
    stats::complete.cases(D[, c("y_lead", sample_vars), drop = FALSE])
  D <- D[ok, , drop = FALSE]
  lapply(specs, function(v) ismi_ols(D, "y_lead", v, "nw", max(h - 1L, 0L)))
}

#' A regression table
#'
#' @description
#' Coefficients with stars (\code{**} \eqn{p < 0.05}{p < 0.05}, \code{*} \eqn{p < 0.10}{p < 0.10}) and standard errors in
#' parentheses below, then \eqn{N}{N}, \eqn{R^2}{R^2} and adjusted \eqn{R^2}{R^2}, as in the tables of the paper.
#' @param res a list of \code{\link{ismi_ols}} results (the columns).
#' @param rows the coefficient names shown.
#' @param labels their row labels.
#' @param extra a named list of extra rows (character vectors, one entry per column).
#' @return A character matrix.
#' @examples
#' set.seed(1)
#' d <- data.frame(y = stats::rnorm(100), x = stats::rnorm(100), z = stats::rnorm(100))
#' r <- list(ismi_ols(d, "y", "x", "iid"), ismi_ols(d, "y", c("x", "z"), "iid"))
#' ismi_reg_table(
#'     res    = r
#'   , rows   = c("x", "z")
#'   , labels = c("X", "Z")
#'   , extra  = list(Controls = c("No", "Yes"))
#'   )
#' @export
ismi_reg_table <- function(res, rows, labels = rows, extra = list()) {
  out <- list()
  for (r in rows) {
    has <- function(z) r %in% names(z$b) && !is.na(z$b[[r]])
    out[[length(out) + 1L]] <- vapply(res, function(z) if (has(z)) sprintf("%.3f%s", z$b[[r]],
                                      .ismi_stars(z$coef$p[z$coef$term == r])) else "", "")
    out[[length(out) + 1L]] <- vapply(res, function(z) if (has(z)) sprintf("(%.3f)", z$coef$se[z$coef$term == r]) else "", "")
  }
  M <- do.call(rbind, out)
  rn <- as.vector(rbind(labels, ""))
  M <- rbind(M, vapply(res, function(z) as.character(z$n), ""), vapply(res, function(z) sprintf("%.3f", z$r2), ""),
             vapply(res, function(z) sprintf("%.3f", z$ar2), ""))
  rn <- c(rn, "N", "R2", "Adjusted R2")
  for (nm in names(extra)) {
    M <- rbind(M, extra[[nm]])
    rn <- c(rn, nm)
  }
  M <- cbind(rn, M)
  colnames(M) <- c("", paste0("(", seq_along(res), ")"))
  M
}

#' Local projections
#'
#' @description
#' \code{ismi_lp_price()} estimates the cumulative price response to a momentum measure (equation 9 of the paper): for
#' each horizon \eqn{h}{h},
#' \deqn{100\{\log p_{t+h} - \log p_{t-1}\} = c + \beta^h_0 m_t + \sum_{i=1}^{L}\beta^h_i m_{t-i} + \sum_{i=0}^{L}A^h_i
#' X_{t-i} + e_{t+h},}{100 (log p[t + h] - log p[t - 1]) = c + beta_0^h m[t] + sum_i beta_i^h m[t - i] + sum_i A_i^h
#' X[t - i] + e[t + h],}
#' and reports \eqn{\beta^h_0}{beta_0^h} scaled to a one-standard-deviation change in \eqn{m_t}{m[t]}, with HC1 standard
#' errors (Jorda, 2005). Because current and lagged controls enter, \eqn{\beta^h_0}{beta_0^h} is the response to the part
#' of \eqn{m_t}{m[t]} orthogonal to them (the ISMI surprise).
#'
#' \code{ismi_lp_shock()} estimates the response of a variable to an external shock (equation 11):
#' \deqn{y_{t+h} - y_{t-1} = c + \beta^h s_t + \sum_{i=1}^{L}\gamma^h_i y_{t-i} + \sum_{i=1}^{L}\delta^h_i z_{t-i} +
#' e_{t+h},}{y[t + h] - y[t - 1] = c + beta^h s[t] + sum_i gamma_i^h y[t - i] + sum_i delta_i^h z[t - i] + e[t + h],}
#' with Newey-West standard errors using \eqn{h + 1}{h + 1} lags (the paper does not name its estimator).
#' @param data a monthly data frame with a \code{date} column.
#' @param var the momentum measure (\code{"ISMI"}, \code{"S_pos"}, \code{"S_neg"}).
#' @param price the price-level column.
#' @param controls the control columns (lags \eqn{0, \dots, L}{0..L} for \code{ismi_lp_price()}, \eqn{1, \dots,
#'   L}{1..L} for \code{ismi_lp_shock()}).
#' @param horizons the horizons.
#' @param L the number of lags.
#' @param start,end the sample (months \eqn{t}{t}).
#' @param scale \code{"sd"} (one standard deviation of \code{var}, the default) or \code{"unit"}.
#' @return A \code{data.table}: \code{var}, \code{h}, \code{b}, \code{se}, \code{n}.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' irf <-
#'   ismi_lp_price(
#'       data     = D
#'     , var      = "ISMI"
#'     , price    = "p"
#'     , controls = c("pi12", "unrate")
#'     , horizons = 0:24
#'     , L        = 6
#'     , start    = NULL
#'     , end      = NULL
#'     , scale    = c("sd", "unit")[1]
#'     )
#' head(irf)
#' @export
ismi_lp_price <- function(data, var, price, controls, horizons = 0:60, L = 12L, start = NULL, end = NULL,
                          scale = c("sd", "unit")) {
  scale <- match.arg(scale)
  D <- as.data.frame(data)
  lp <- 100 * log(D[[price]])
  base <- cbind(ismi_lags(D, var, L), if (length(controls)) ismi_lags(D, controls, L))
  base <- as.matrix(base)
  nm <- paste0(var, "_L0")
  inwin <- .ismi_window(D$date, start, end)
  data.table::rbindlist(lapply(horizons, function(h) {
    y <- ismi_shift(lp, -h) - ismi_shift(lp, 1L)
    ok <- inwin & stats::complete.cases(base, y)
    f <- .ismi_fit(cbind(1, base[ok, , drop = FALSE]), y[ok], "hc1", 0L)
    j <- 1L + match(nm, colnames(base))
    s <- if (scale == "sd") stats::sd(D[[var]][ok]) else 1
    data.table::data.table(var = var, h = h, b = f$b[j] * s, se = sqrt(f$V[j, j]) * s, n = sum(ok))
  }))
}

#' @rdname ismi_lp_price
#' @param y the response column (\code{ismi_lp_shock()}).
#' @param shock the shock series, aligned with \code{data}.
#' @export
ismi_lp_shock <- function(data, y, shock, controls = character(0), horizons = 0:36, L = 12L, start = NULL, end = NULL) {
  D <- as.data.frame(data)
  if (length(shock) != nrow(D)) .ismi_stop("ismi_lp_shock", "`shock` must have one value per row of `data`.")
  X <- cbind(shock = shock, as.matrix(ismi_lags(D, y, L))[, -1L, drop = FALSE])
  for (v in controls) X <- cbind(X, as.matrix(ismi_lags(D, v, L))[, -1L, drop = FALSE])
  inwin <- .ismi_window(D$date, start, end)
  data.table::rbindlist(lapply(horizons, function(h) {
    yy <- ismi_shift(D[[y]], -h) - ismi_shift(D[[y]], 1L)
    ok <- inwin & stats::complete.cases(X, yy)
    f <- .ismi_fit(cbind(1, X[ok, , drop = FALSE]), yy[ok], "nw", h + 1L)
    data.table::data.table(var = y, h = h, b = f$b[2L], se = sqrt(f$V[2L, 2L]), n = sum(ok))
  }))
}

.ismi_window <- function(dates, start, end) {
  ok <- rep(TRUE, length(dates))
  if (!is.null(start)) ok <- ok & dates >= ismi_parse_month(start)
  if (!is.null(end)) ok <- ok & dates <= ismi_parse_month(end)
  ok
}

# least squares on a design matrix with the chosen covariance (no input checks; used in loops)
.ismi_fit <- function(X, y, se, lag) {
  qx <- qr(X)
  b <- qr.coef(qx, y)
  b[is.na(b)] <- 0
  e <- as.numeric(y - X %*% b)
  r <- qx$rank
  piv <- qx$pivot
  XtXi <- matrix(0, ncol(X), ncol(X))
  XtXi[piv[seq_len(r)], piv[seq_len(r)]] <- chol2inv(qr.R(qx)[seq_len(r), seq_len(r), drop = FALSE])
  n <- nrow(X)
  V <- switch(se,
              hc1 = n / (n - r) * XtXi %*% crossprod(X * e) %*% XtXi,
              nw = XtXi %*% .ismi_nw_meat(X * e, lag) %*% XtXi)
  list(b = b, V = V, e = e)
}
