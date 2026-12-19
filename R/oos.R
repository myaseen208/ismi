#' Forecast errors: RMSFE and the Diebold-Mariano test
#'
#' @description
#' \code{ismi_rmsfe()} is the root mean squared forecast error \eqn{\sqrt{n^{-1}\sum_t e_t^2}}{sqrt(mean(e^2))}.
#' \code{ismi_dm_test()} tests equal squared-error loss of two forecasts (Diebold and Mariano, 1995): with loss
#' differences \eqn{d_t = e_{1,t}^2 - e_{0,t}^2}{d[t] = e1[t]^2 - e0[t]^2},
#' \deqn{\mathrm{DM} = \frac{\bar d}{\sqrt{\hat\Omega/n}}, \qquad \hat\Omega = \hat\gamma_0 + 2\sum_{j=1}^{h-1}\Bigl(1 -
#' \frac{j}{h}\Bigr)\hat\gamma_j,}{DM = mean(d) / sqrt(Omega / n), Omega = gamma_0 + 2 sum_j (1 - j / h) gamma_j,}
#' a Bartlett long-run variance with \eqn{h - 1}{h - 1} lags (\eqn{h}{h}-step forecasts overlap), and a two-sided
#' normal p value. A negative statistic favours the first forecast.
#' @param e forecast errors.
#' @param e1,e0 forecast errors of the model and of the benchmark.
#' @param h the forecast horizon.
#' @return \code{ismi_rmsfe()}: a number. \code{ismi_dm_test()}: a named vector \code{stat}, \code{p}.
#' @examples
#' set.seed(1)
#' e0 <- stats::rnorm(200)
#' e1 <- 0.9 * e0 + stats::rnorm(200, 0, 0.2)
#' ismi_rmsfe(
#'     e = e1
#'   )
#' ismi_dm_test(
#'     e1 = e1
#'   , e0 = e0
#'   , h  = 12
#'   )
#' @export
ismi_rmsfe <- function(e) sqrt(mean(e^2, na.rm = TRUE))

#' @rdname ismi_rmsfe
#' @export
ismi_dm_test <- function(e1, e0, h) {
  d <- e1^2 - e0^2
  d <- d[!is.na(d)]
  n <- length(d)
  if (n < 3L) .ismi_stop("ismi_dm_test", "too few forecast errors.")
  u <- d - mean(d)
  L <- max(h - 1L, 0L)
  v <- sum(u^2) / n
  if (L > 0) for (j in seq_len(min(L, n - 1L))) v <- v + 2 * (1 - j / (L + 1)) * sum(u[(j + 1L):n] * u[seq_len(n - j)]) / n
  if (v <= 0) v <- sum(u^2) / n
  stat <- mean(d) / sqrt(v / n)
  c(stat = stat, p = 2 * stats::pnorm(-abs(stat)))
}

#' Expanding-window least-squares forecasts (Table 2)
#'
#' @description
#' At each forecast month \eqn{u}{u} the model \eqn{\pi_{s+h} = c + \beta^\top Z_s + e}{pi[s + h] = c + beta' Z[s] + e}
#' is estimated on the pairs \eqn{(Z_s, \pi_{s+h})}{(Z[s], pi[s + h])}, \eqn{s = s_0, \dots, u - h}{s = s0..u - h}, so
#' every outcome used is observed at \eqn{u}{u}, and the forecast is \eqn{\hat\pi_{u+h|u} = \hat c + \hat\beta^\top
#' Z_u}{pi-hat[u + h | u] = c-hat + beta-hat' Z[u]}. The estimation window expands one month at a time; the cross
#' products are updated by one row per month instead of refitting, so the whole path costs about one fit. Rows with
#' a missing value are skipped. While the window has fewer than twice as many pairs as coefficients (where the normal
#' equations are poorly conditioned), or when it is rank deficient, the fit uses pivoted QR, with dropped coefficients
#' set to zero.
#' @param data a monthly data frame (one row per month, consecutive).
#' @param Z the predictor matrix, aligned with \code{data} (see \code{\link{ismi_oos_design}}).
#' @param h the horizon.
#' @param s0 the row of the first estimation month.
#' @param n_min the smallest estimation sample (in pairs) for a forecast.
#' @param t_last the last row with data (forecasts are made up to \code{t_last - h}).
#' @param target the variable forecast.
#' @return A \code{data.table}: \code{u} (forecast row), \code{date}, \code{N} (estimation pairs), \code{f}
#'   (forecast), \code{y} (outcome).
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' Z <- ismi_oos_design(D, c("pi12", "ISMI"), 0)
#' f <-
#'   ismi_oos_ols(
#'       data   = D
#'     , Z      = Z
#'     , h      = 12
#'     , s0     = 121
#'     , n_min  = 60
#'     , t_last = nrow(D)
#'     , target = "pi12"
#'     )
#' ismi_rmsfe(f$y - f$f)
#' @export
ismi_oos_ols <- function(data, Z, h, s0, n_min, t_last = nrow(data), target = "pi12") {
  fn <- "ismi_oos_ols"
  D <- as.data.frame(data)
  Z <- as.matrix(Z)
  if (nrow(Z) != nrow(D)) .ismi_stop(fn, "`Z` must have one row per row of `data`.")
  y <- ismi_shift(D[[target]], -h)
  us <- (s0 + h - 1L + n_min):(t_last - h)
  if (us[1L] > t_last - h) .ismi_stop(fn, "no forecast dates: the sample is too short for n_min = ", n_min, ".")
  k <- ncol(Z) + 1L
  XtX <- matrix(0, k, k)
  Xty <- numeric(k)
  okrow <- stats::complete.cases(Z, y)
  added <- s0 - 1L
  out <- matrix(NA_real_, length(us), 4L)
  for (m in seq_along(us)) {
    u <- us[m]
    while (added < u - h) {
      added <- added + 1L
      if (okrow[added]) {
        xr <- c(1, Z[added, ])
        XtX <- XtX + tcrossprod(xr)
        Xty <- Xty + xr * y[added]
      }
    }
    n_now <- sum(okrow[s0:(u - h)])
    cf <- if (n_now >= 2L * k) tryCatch(solve(XtX, Xty), error = function(e) NULL) else NULL
    if (is.null(cf) || any(!is.finite(cf))) {
      rows <- s0:(u - h)
      rows <- rows[okrow[rows]]
      X <- cbind(1, Z[rows, , drop = FALSE])
      if (!nrow(X)) .ismi_stop(fn, "no complete estimation rows for forecast row ", u, ".")
      cf <- qr.coef(qr(X), y[rows])
      cf[is.na(cf)] <- 0
    }
    out[m, ] <- c(u, u - h - s0 + 1L, sum(c(1, Z[u, ]) * cf), y[u])
  }
  data.table::data.table(u = as.integer(out[, 1L]), date = D$date[out[, 1L]], N = as.integer(out[, 2L]), f = out[, 3L],
                         y = out[, 4L])
}

#' @rdname ismi_oos_ols
#' @param vars the predictor columns.
#' @param L the number of lags (0 = current values only).
#' @return \code{ismi_oos_design()}: the predictor matrix with columns \code{var_L0}, ..., \code{var_L{L}}.
#' @export
ismi_oos_design <- function(data, vars, L) as.matrix(ismi_lags(as.data.frame(data), vars, L))

#' Ridge forecasts with a recursively chosen penalty (Appendix C, Table 3)
#'
#' @description
#' The ridge model of the paper forecasts the change in the target, shrinking towards the random walk
#' \eqn{\hat\pi_{u+h|u} = \pi_u}{pi-hat[u + h | u] = pi[u]}. With the predictors standardized on the estimation sample
#' \eqn{E_u = \{s_0, \dots, u - h\}}{E_u = {s0, ..., u - h}}, \eqn{w_{s|u} = (1, \tilde Z_s^\top)^\top}{w = (1,
#' standardized Z)},
#' \deqn{\hat\theta_u(\lambda) = \arg\min_\theta \frac{1}{2N_u}\sum_{s\in E_u}\bigl(\pi_{s+h} - \pi_s -
#' w_{s|u}^\top\theta\bigr)^2 + \frac{\lambda}{2}\lVert\theta\rVert_2^2, \qquad \hat\pi_{u+h|u}(\lambda) = \pi_u +
#' w_{u|u}^\top\hat\theta_u(\lambda),}{theta-hat(lambda) = argmin (1 / 2N) sum (pi[s + h] - pi[s] - w' theta)^2 +
#' (lambda / 2) |theta|^2, forecast = pi[u] + w' theta-hat(lambda),}
#' with the intercept penalized too (equations 21-22). Because the standardized columns are centred, the intercept is
#' \eqn{\bar y/(1 + \lambda)}{ybar / (1 + lambda)} and the slopes come from one eigendecomposition of the predictor
#' correlation matrix, \eqn{\hat\theta = V\,\mathrm{diag}\{1/(d_j + N\lambda)\}V^\top\tilde Z^\top y}{theta = V
#' diag(1 / (d_j + N lambda)) V' Z' y}, for every penalty of the grid at once; the moments are updated by one row per
#' month. \code{ismi_ridge_paths()} returns the forecasts for the grid (25 penalties from \eqn{10^{-4}}{1e-4} to
#' \eqn{10^4}{1e4}) and the random walk (\eqn{\lambda = \infty}{lambda = Inf}) for every date with at least
#' \code{n_val} pairs. \code{ismi_ridge_select()} chooses, at each reported date \eqn{t}{t}, the penalty with the
#' smallest mean squared error over the completed earlier forecasts \eqn{V_{t,h} = \{v : N_v \ge 60, v + h \le
#' t\}}{V = {v : N_v >= 60, v + h <= t}} (equation 24; ties favour larger penalties).
#' @inheritParams ismi_oos_ols
#' @param grid increasing positive penalties.
#' @param n_val the smallest estimation sample of a validation forecast (60).
#' @param rp the result of \code{ismi_ridge_paths()}.
#' @param n0 the initial estimation window, in pairs, of the reported forecasts (120, 180 or 240 in the paper).
#' @return \code{ismi_ridge_paths()}: a list with \code{u}, \code{N}, \code{F} (forecasts, one column per penalty and a
#'   last column for the random walk), \code{y}, \code{pi}, \code{grid}, \code{h}, \code{dates}.
#'   \code{ismi_ridge_select()}: a \code{data.table} with \code{u}, \code{date}, \code{f}, \code{lambda}, \code{y},
#'   \code{rw} (the random-walk forecast).
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' Z <- ismi_oos_design(D, c("pi12", "ISMI"), 1)
#' rp <-
#'   ismi_ridge_paths(
#'       data   = D
#'     , Z      = Z
#'     , h      = 12
#'     , s0     = 122
#'     , t_last = nrow(D)
#'     , grid   = 10^seq(-4, 4, length.out = 25)
#'     , n_val  = 60
#'     , target = "pi12"
#'     )
#' r <-
#'   ismi_ridge_select(
#'       rp = rp
#'     , n0 = 120
#'     )
#' c(ridge = ismi_rmsfe(r$y - r$f), random_walk = ismi_rmsfe(r$y - r$rw))
#' @export
ismi_ridge_paths <- function(data, Z, h, s0, t_last = nrow(data), grid = 10^seq(-4, 4, length.out = 25), n_val = 60L,
                             target = "pi12") {
  fn <- "ismi_ridge_paths"
  D <- as.data.frame(data)
  Z <- as.matrix(Z)
  pi <- D[[target]]
  yd <- ismi_shift(pi, -h) - pi
  us <- (s0 + h - 1L + n_val):(t_last - h)
  if (us[1L] > t_last - h) .ismi_stop(fn, "no forecast dates: the sample is too short for n_val = ", n_val, ".")
  p <- ncol(Z)
  okrow <- stats::complete.cases(Z, yd)
  n <- 0
  sz <- numeric(p)
  szz <- matrix(0, p, p)
  sy <- 0
  szy <- numeric(p)
  added <- s0 - 1L
  F <- matrix(NA_real_, length(us), length(grid) + 1L)
  for (m in seq_along(us)) {
    u <- us[m]
    while (added < u - h) {
      added <- added + 1L
      if (okrow[added]) {
        z <- Z[added, ]
        n <- n + 1
        sz <- sz + z
        szz <- szz + tcrossprod(z)
        sy <- sy + yd[added]
        szy <- szy + z * yd[added]
      }
    }
    if (n < 2) .ismi_stop(fn, "no complete estimation rows for forecast row ", u, ".")
    mu <- sz / n
    C <- szz - n * tcrossprod(mu)
    sdv <- sqrt(pmax(diag(C), 0) / (n - 1))
    sdv[!is.finite(sdv) | sdv == 0] <- 1
    R <- C / tcrossprod(sdv)
    Wy <- (szy - mu * sy) / sdv
    wu <- (Z[u, ] - mu) / sdv
    ev <- eigen(R, symmetric = TRUE)
    a <- as.vector(crossprod(ev$vectors, Wy))
    bvec <- as.vector(crossprod(ev$vectors, wu))
    d <- pmax(ev$values, 0)
    slope <- colSums((a * bvec) / outer(d, n * grid, "+"))
    F[m, seq_along(grid)] <- pi[u] + sy / (n * (1 + grid)) + slope
    F[m, length(grid) + 1L] <- pi[u]
  }
  list(u = us, N = us - h - s0 + 1L, F = F, y = ismi_shift(pi, -h)[us], pi = pi[us], grid = c(grid, Inf), h = h,
       dates = D$date[us])
}

#' @rdname ismi_ridge_paths
#' @export
ismi_ridge_select <- function(rp, n0) {
  h <- rp$h
  E2 <- (rp$y - rp$F)^2
  cs <- apply(E2, 2L, cumsum)
  cs <- matrix(cs, ncol = ncol(rp$F))
  rep_idx <- which(rp$N >= n0)
  if (!length(rep_idx)) .ismi_stop("ismi_ridge_select", "no reported forecasts: n0 = ", n0, " exceeds the sample.")
  sel <- t(vapply(rep_idx, function(k) {
    t <- rp$u[k]
    last_v <- max(c(0L, which(rp$u + h <= t)))
    if (last_v == 0L) return(c(rp$F[k, ncol(rp$F)], Inf))
    mse <- cs[last_v, ] / last_v
    j <- max(which(mse <= min(mse) * (1 + 1e-12)))
    c(rp$F[k, j], rp$grid[j])
  }, numeric(2)))
  data.table::data.table(u = rp$u[rep_idx], date = rp$dates[rep_idx], f = sel[, 1L], lambda = sel[, 2L], y = rp$y[rep_idx],
                         rw = rp$pi[rep_idx])
}
