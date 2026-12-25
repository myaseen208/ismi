#' Giacomini-White test of equal predictive ability (extension)
#'
#' @description
#' Not part of Lansing and Shapiro (2026), whose out-of-sample tables use the Diebold-Mariano test
#' (\code{\link{ismi_dm_test}}). The Giacomini and White (2006) test asks whether two forecasting methods have equal
#' expected squared-error loss, either on average (\code{"unconditional"}) or given what was known when the forecast
#' was made (\code{"conditional"}). With loss differences \eqn{d_t = e_{1,t}^2 - e_{0,t}^2}{d[t] = e1[t]^2 - e0[t]^2}
#' and a test function \eqn{g_t}{g[t]} known at the forecast date,
#' \deqn{\mathrm{GW} = n\,\bar Z^\top \hat\Omega^{-1} \bar Z \sim \chi^2_q, \qquad Z_t = g_t d_t,}{GW = n Zbar'
#' Omega^-1 Zbar ~ chi-squared(q), Z[t] = g[t] d[t],}
#' where \eqn{\hat\Omega}{Omega} is a Bartlett long-run variance with \eqn{h - 1}{h - 1} lags. The unconditional test
#' uses \eqn{g_t = 1}{g[t] = 1} (it is then the square of a Diebold-Mariano statistic). The conditional test uses
#' \eqn{g_t = (1, d_{t-h})^\top}{g[t] = (1, d[t - h])}: the loss difference of the forecast made \eqn{h}{h} periods
#' earlier, the latest one observed when the forecast is made; it rejects when one method wins predictably at some
#' times, even if the average gap is small.
#'
#' Giacomini and White derive the test for forecasts from rolling (bounded) estimation windows, which is what lets
#' it compare nested models. The expanding windows of \code{\link{ismi_oos_compare}} fall outside that theory, so read
#' its p values as a robustness check next to the Diebold-Mariano ones, not as exact.
#' @param e1,e0 forecast errors of the model and of the benchmark, in time order.
#' @param h the forecast horizon.
#' @param type \code{"conditional"} or \code{"unconditional"}.
#' @return A named vector: \code{stat}, \code{p}, \code{df} (\eqn{q}{q}), \code{n} (terms used) and \code{dbar} (mean
#'   loss difference; negative favours the first forecast). Identical forecasts give a statistic of 0 and p = 1.
#' @references Giacomini, R. and White, H. (2006). Tests of conditional predictive ability. \emph{Econometrica},
#'   74(6), 1545-1578.
#' @seealso \code{\link{ismi_dm_test}}, \code{\link{ismi_oos_compare}} (columns \code{p_gw}, \code{p_gw_rw}).
#' @examples
#' set.seed(1)
#' e0 <- stats::rnorm(300)
#' e1 <- 0.9 * e0 + stats::rnorm(300, 0, 0.2)
#' ismi_gw_test(
#'     e1   = e1
#'   , e0   = e0
#'   , h    = 12
#'   , type = c("conditional", "unconditional")[1]
#'   )
#' @export
ismi_gw_test <- function(e1, e0, h, type = c("conditional", "unconditional")) {
  fn <- "ismi_gw_test"
  type <- match.arg(type)
  if (length(e1) != length(e0)) .ismi_stop(fn, "`e1` and `e0` must have the same length.")
  d <- e1^2 - e0^2
  h <- max(as.integer(h), 1L)
  if (type == "unconditional") {
    G <- matrix(1, length(d), 1L)
  } else {
    G <- cbind(1, ismi_shift(d, h))
  }
  ok <- stats::complete.cases(G, d)
  Zt <- G[ok, , drop = FALSE] * d[ok]
  n <- nrow(Zt)
  q <- ncol(Zt)
  if (n < q + 3L) .ismi_stop(fn, "too few forecast errors.")
  if (all(Zt == 0)) return(c(stat = 0, p = 1, df = q, n = n, dbar = 0))
  zb <- colMeans(Zt)
  Om <- .ismi_lrv(Zt, h - 1L)
  stat <- tryCatch(n * as.numeric(crossprod(zb, solve(Om, zb))), error = function(e) NA_real_)
  c(stat = stat, p = stats::pchisq(stat, q, lower.tail = FALSE), df = q, n = n, dbar = mean(d[ok]))
}

# Bartlett long-run covariance of the columns of U (demeaned here) with L lags, weights 1 - j / (L + 1).
.ismi_lrv <- function(U, L) {
  U <- as.matrix(U)
  U <- sweep(U, 2L, colMeans(U))
  n <- nrow(U)
  S <- crossprod(U) / n
  if (L > 0) {
    for (j in seq_len(min(L, n - 1L))) {
      G <- crossprod(U[(j + 1L):n, , drop = FALSE], U[seq_len(n - j), , drop = FALSE]) / n
      S <- S + (1 - j / (L + 1)) * (G + t(G))
    }
  }
  S
}

#' Adaptive lasso forecasts with a recursively chosen penalty (extension)
#'
#' @description
#' Not part of Lansing and Shapiro (2026), which uses ridge (\code{\link{ismi_ridge_paths}}). The adaptive lasso
#' (Zou, 2006) keeps the paper's set-up (the target is the change \eqn{\pi_{s+h} - \pi_s}{pi[s + h] - pi[s]}, the
#' predictors are standardized on each estimation sample, the intercept is penalized and the limit of a large penalty
#' is the random walk) but replaces the ridge penalty with a weighted \eqn{\ell_1}{L1} penalty,
#' \deqn{\hat\theta_u(\lambda) = \arg\min_\theta \frac{1}{2N_u}\sum_{s\in E_u}\bigl(\pi_{s+h} - \pi_s -
#' w_{s|u}^\top\theta\bigr)^2 + \lambda\sum_j \omega_j\lvert\theta_j\rvert, \qquad \omega_j =
#' \lvert\tilde\theta_j\rvert^{-\gamma},}{theta-hat(lambda) = argmin (1 / 2N) sum (pi[s + h] - pi[s] - w' theta)^2 +
#' lambda sum_j omega_j |theta_j|, omega_j = |theta-tilde_j|^-gamma,}
#' with first-stage estimates \eqn{\tilde\theta}{theta-tilde} from a light ridge fit (\code{ridge_first}) on the same
#' sample. So, unlike ridge, it can set the ISMI coefficients exactly to zero, and the share of dates at which it keeps
#' them is a direct measure of how often the data want the index.
#'
#' At each date the path runs over \code{n_lambda} penalties from \eqn{\lambda_{\max}}{lambda_max} (the smallest
#' penalty with all coefficients zero) down to \code{lambda_min_ratio} times it, solved by coordinate descent on the
#' Gram matrix (in C++). From the second date on, each penalty is warm-started from its own solution of the previous
#' date. The moments are updated by one row per month, as for ridge. The penalty is then
#' chosen recursively exactly as for ridge (equation 24 of the paper, ties to larger penalties):
#' \code{ismi_alasso_select()} calls \code{\link{ismi_ridge_select}}; the penalties are stored relative to
#' \eqn{\lambda_{\max}}{lambda_max} of each date.
#' @inheritParams ismi_ridge_paths
#' @param n_lambda the number of penalties on the path.
#' @param lambda_min_ratio the smallest penalty relative to \eqn{\lambda_{\max}}{lambda_max}.
#' @param gamma the exponent of the adaptive weights (1 by default).
#' @param ridge_first the ridge penalty of the first-stage estimates.
#' @param track columns of \code{Z} whose selection is recorded (by default those starting with \code{"ISMI_"}).
#' @param ap the result of \code{ismi_alasso_paths()}.
#' @return \code{ismi_alasso_paths()}: the list of \code{\link{ismi_ridge_paths}} (\code{grid} holds the relative
#'   penalties, increasing, then \code{Inf} for the random walk) plus \code{nz}, a logical matrix: at least one tracked
#'   coefficient is non-zero, per date and penalty. \code{ismi_alasso_select()}: the \code{data.table} of
#'   \code{\link{ismi_ridge_select}} plus \code{selected}.
#' @references Zou, H. (2006). The adaptive lasso and its oracle properties. \emph{Journal of the American
#'   Statistical Association}, 101(476), 1418-1429.
#' @examples
#' sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' D <- merge(sim$macro, x$data, by = "date")
#' Z <- ismi_oos_design(D, c("pi12", "ISMI"), 1)
#' ap <-
#'   ismi_alasso_paths(
#'       data             = D
#'     , Z                = Z
#'     , h                = 12
#'     , s0               = 122
#'     , t_last           = nrow(D)
#'     , n_lambda         = 25
#'     , lambda_min_ratio = 1e-4
#'     , gamma            = 1
#'     , ridge_first      = 0.01
#'     , n_val            = 60
#'     , target           = "pi12"
#'     )
#' a <-
#'   ismi_alasso_select(
#'       ap = ap
#'     , n0 = 120
#'     )
#' c(alasso = ismi_rmsfe(a$y - a$f), random_walk = ismi_rmsfe(a$y - a$rw), ismi_kept = mean(a$selected))
#' @export
ismi_alasso_paths <- function(data, Z, h, s0, t_last = nrow(data), n_lambda = 25L, lambda_min_ratio = 1e-4,
                              gamma = 1, ridge_first = 0.01, n_val = 60L, target = "pi12", track = NULL) {
  fn <- "ismi_alasso_paths"
  D <- as.data.frame(data)
  Z <- as.matrix(Z)
  if (is.null(track)) track <- grep("^ISMI_", colnames(Z))
  if (is.character(track)) track <- match(track, colnames(Z))
  pi <- D[[target]]
  yd <- ismi_shift(pi, -h) - pi
  us <- (s0 + h - 1L + n_val):(t_last - h)
  if (us[1L] > t_last - h) .ismi_stop(fn, "no forecast dates: the sample is too short for n_val = ", n_val, ".")
  p <- ncol(Z)
  k <- p + 1L
  okrow <- stats::complete.cases(Z, yd)
  n <- 0
  sz <- numeric(p)
  szz <- matrix(0, p, p)
  sy <- 0
  szy <- numeric(p)
  added <- s0 - 1L
  rel <- 10^seq(0, log10(lambda_min_ratio), length.out = n_lambda)
  F <- matrix(NA_real_, length(us), n_lambda + 1L)
  NZ <- matrix(FALSE, length(us), n_lambda + 1L)
  B0 <- matrix(0, 0L, 0L)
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
    G <- matrix(0, k, k)
    G[1L, 1L] <- 1
    G[-1L, -1L] <- C / tcrossprod(sdv) / n
    cc <- c(sy / n, (szy - mu * sy) / sdv / n)
    wu <- c(1, (Z[u, ] - mu) / sdv)
    th0 <- tryCatch(solve(G + diag(ridge_first, k), cc), error = function(e) rep(NA_real_, k))
    om <- abs(th0)^(-gamma)
    om[!is.finite(om)] <- Inf
    lmax <- max(abs(cc) / om, na.rm = TRUE)
    if (!is.finite(lmax) || lmax <= 0) lmax <- 1
    Bm <- .ismi_alasso_cd(G, cc, om, lmax * rel, B0, 1e-7, 100L)
    B0 <- Bm
    fc <- pi[u] + as.vector(crossprod(Bm, wu))
    F[m, seq_len(n_lambda)] <- rev(fc)
    F[m, n_lambda + 1L] <- pi[u]
    if (length(track)) NZ[m, seq_len(n_lambda)] <- rev(colSums(abs(Bm[track + 1L, , drop = FALSE]) > 0) > 0)
  }
  list(u = us, N = us - h - s0 + 1L, F = F, y = ismi_shift(pi, -h)[us], pi = pi[us], grid = c(rev(rel), Inf), h = h,
       dates = D$date[us], nz = NZ)
}

#' @rdname ismi_alasso_paths
#' @export
ismi_alasso_select <- function(ap, n0) {
  r <- ismi_ridge_select(ap, n0)
  j <- match(r$lambda, ap$grid)
  i <- match(r$u, ap$u)
  r[, selected := ap$nz[cbind(i, j)]]
  r[]
}
