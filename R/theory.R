#' Probability of a run of same-signed shocks (Appendix B)
#'
#' @description
#' For a stationary Gaussian AR(1) shock \eqn{\varepsilon_t = \alpha\varepsilon_{t-1} + u_t}{e[t] = alpha e[t - 1] +
#' u[t]}, \eqn{|\alpha| < 1}{|alpha| < 1}, the probability that \eqn{k}{k} consecutive shocks are positive is the
#' centred Gaussian orthant probability
#' \deqn{q_k(\alpha) = \Pr(\varepsilon_t > 0, \dots, \varepsilon_{t+k-1} > 0) = \Phi_k\bigl(0; R_k(\alpha)\bigr),
#' \qquad [R_k(\alpha)]_{ij} = \alpha^{|i-j|},}{q_k(alpha) = Phi_k(0; R_k(alpha)), R_k(alpha)[i, j] = alpha^|i - j|,}
#' (equation 19). Closed forms: \eqn{q_1 = 1/2}{q_1 = 1/2}, Sheppard's formula \eqn{q_2 = 1/4 + \arcsin(\alpha)/(2\pi)}{q_2 =
#' 1/4 + asin(alpha) / (2 pi)} (16), and \eqn{q_3 = 1/8 + \{2\arcsin\alpha + \arcsin\alpha^2\}/(4\pi)}{q_3 = 1/8 + (2
#' asin(alpha) + asin(alpha^2)) / (4 pi)} (18); for \eqn{k \ge 4}{k >= 4} the probability is computed from the Markov property of
#' the shock values (not of their signs): with \eqn{s = \sqrt{1 - \alpha^2}}{s = sqrt(1 - alpha^2)},
#' \deqn{f_1(x) = \phi(x), \qquad f_{j+1}(y) = \int_0^\infty f_j(x)\,\frac{1}{s}\phi\Bigl(\frac{y - \alpha x}{s}\Bigr)dx,
#' \qquad q_k = \int_0^\infty f_k(y)\,dy,}{f_1(x) = phi(x), f_(j+1)(y) = integral over x > 0 of f_j(x) phi((y - alpha
#' x) / s) / s, q_k = integral over y > 0 of f_k(y),}
#' evaluated by Gauss-Legendre quadrature with 150 nodes on \eqn{[0, 9]}{[0, 9]} (accurate to about
#' \eqn{10^{-12}}{1e-12} for \eqn{|\alpha| \le 0.97}{|alpha| <= 0.97}, and deterministic). The probability of a run of either sign is \eqn{2q_k}{2 q_k}. For \eqn{0 \le \alpha < 1}{0 <= alpha <
#' 1}, \eqn{q_k}{q_k} increases in \eqn{\alpha}{alpha} (Slepian's inequality).
#'
#' \code{ismi_run_probability_markov()} gives the two-state Markov approximation
#' \eqn{\tfrac12 p^{k-1}}{p^(k - 1) / 2} with \eqn{p = \tfrac12 + \arcsin(\alpha)/\pi}{p = 1/2 + asin(alpha) / pi}
#' (equation 17), which is exact for \eqn{k \le 2}{k <= 2} only: the sign process of a Gaussian AR(1) is not Markov.
#' @param alpha shock persistence, in \eqn{(-1, 1)}{(-1, 1)} (a vector).
#' @param k the run length.
#' @param sign \code{"positive"} (or negative, the same) or \code{"either"}.
#' @return A numeric vector, one probability per \code{alpha}.
#' @examples
#' ismi_run_probability(
#'     alpha = c(0, 0.3, 0.6)
#'   , k     = 3
#'   , sign  = c("positive", "either")[1]
#'   )
#' ismi_run_probability_markov(
#'     alpha = c(0, 0.3, 0.6)
#'   , k     = 3
#'   )
#' @export
ismi_run_probability <- function(alpha, k, sign = c("positive", "either")) {
  fn <- "ismi_run_probability"
  sign <- match.arg(sign)
  .ismi_check_count(k, "k", fn)
  if (any(!is.finite(alpha) | abs(alpha) >= 1)) .ismi_stop(fn, "`alpha` must lie in (-1, 1).")
  q <- vapply(alpha, function(a) {
    if (k == 1) return(0.5)
    if (k == 2) return(1 / 4 + asin(a) / (2 * pi))
    if (k == 3) return(1 / 8 + (2 * asin(a) + asin(a^2)) / (4 * pi))
    .ismi_orthant_ar1(a, k)
  }, 0)
  if (sign == "either") 2 * q else q
}

.ismi_gl <- local({
  cache <- NULL
  function(n = 150L) {
    if (!is.null(cache) && length(cache$x) == n) return(cache)
    i <- seq_len(n - 1L)
    b <- i / sqrt(4 * i^2 - 1)
    J <- matrix(0, n, n)
    J[cbind(i, i + 1L)] <- b
    J[cbind(i + 1L, i)] <- b
    e <- eigen(J, symmetric = TRUE)
    cache <<- list(x = e$values, w = 2 * e$vectors[1L, ]^2)
    cache
  }
})

.ismi_orthant_ar1 <- function(a, k, upper = 9) {
  gl <- .ismi_gl()
  x <- (gl$x + 1) * upper / 2
  w <- gl$w * upper / 2
  s <- sqrt(1 - a^2)
  K <- stats::dnorm(outer(x, a * x, "-") / s) / s
  f <- stats::dnorm(x)
  for (j in seq_len(k - 1L)) f <- as.vector(K %*% (w * f))
  sum(w * f)
}

#' @rdname ismi_run_probability
#' @export
ismi_run_probability_markov <- function(alpha, k) {
  p <- 1 / 2 + asin(alpha) / pi
  0.5 * p^(k - 1)
}

#' Inflation inertia and shock persistence
#'
#' @description
#' Under the model of equations 1-2 of the paper, \eqn{\pi_t = \mu + \rho\pi_{t-1} + \varepsilon_t}{pi[t] = mu + rho
#' pi[t - 1] + e[t]} and \eqn{\varepsilon_t = \alpha\varepsilon_{t-1} + u_t}{e[t] = alpha e[t - 1] + u[t]}, inflation is
#' the restricted AR(2)
#' \deqn{\pi_t = \mu(1 - \alpha) + (\rho + \alpha)\pi_{t-1} - \rho\alpha\,\pi_{t-2} + u_t}{pi[t] = mu (1 - alpha) + (rho
#' + alpha) pi[t - 1] - rho alpha pi[t - 2] + u[t]}
#' (footnote 5), which identifies \eqn{\rho + \alpha}{rho + alpha} and \eqn{\rho\alpha}{rho alpha} but not which root is
#' which. \code{ismi_ar2()} returns the AR(2) coefficients; \code{ismi_ar2_roots()} recovers the unordered pair
#' \eqn{\{\rho, \alpha\}}{{rho, alpha}} from them. \code{ismi_momentum_corr()} gives the time-series momentum
#' (footnote 4)
#' \deqn{\mathrm{Corr}(\Delta\pi_t, \Delta\pi_{t-1}) = \frac{\rho + \alpha + \rho\alpha - 1}{2},}{Corr(diff pi[t], diff
#' pi[t - 1]) = (rho + alpha + rho alpha - 1) / 2,}
#' which increases in both \eqn{\rho}{rho} and \eqn{\alpha}{alpha}.
#' @param rho,alpha inflation inertia and shock persistence (vectors), each in \eqn{(-1, 1)}{(-1, 1)}.
#' @param phi1,phi2 the AR(2) coefficients.
#' @return \code{ismi_ar2()}: a matrix with columns \code{phi1}, \code{phi2}. \code{ismi_ar2_roots()}: a matrix with the
#'   two roots (larger first). \code{ismi_momentum_corr()}: a numeric vector.
#' @examples
#' ismi_ar2(
#'     rho   = 0.5
#'   , alpha = 0.3
#'   )
#' ismi_ar2_roots(
#'     phi1 = 0.8
#'   , phi2 = -0.15
#'   )
#' ismi_momentum_corr(
#'     rho   = c(0.2, 0.5)
#'   , alpha = c(0.3, 0.3)
#'   )
#' @export
ismi_ar2 <- function(rho, alpha) cbind(phi1 = rho + alpha, phi2 = -rho * alpha)

#' @rdname ismi_ar2
#' @export
ismi_ar2_roots <- function(phi1, phi2) {
  disc <- phi1^2 + 4 * phi2
  if (any(disc < 0)) .ismi_stop("ismi_ar2_roots", "complex roots: (rho, alpha) are not real for these coefficients.")
  cbind(root1 = (phi1 + sqrt(disc)) / 2, root2 = (phi1 - sqrt(disc)) / 2)
}

#' @rdname ismi_ar2
#' @export
ismi_momentum_corr <- function(rho, alpha) (rho + alpha + rho * alpha - 1) / 2

#' Simulated category panels
#'
#' @description
#' A panel of category prices with the structure of the paper's data, for examples, tests and the vignettes. Category
#' inflation follows equations 1-2 of the paper with a common persistent force \eqn{g_t}{g[t]}:
#' \deqn{\pi_{i,t} = \mu_i(1 - \rho_i) + \rho_i\pi_{i,t-1} + \lambda_i g_t + \varepsilon_{i,t}, \qquad
#' \varepsilon_{i,t} = \alpha_i\varepsilon_{i,t-1} + u_{i,t}, \qquad g_t = \phi g_{t-1} + \eta_t,}{pi[i, t] = mu_i (1 -
#' rho_i) + rho_i pi[i, t - 1] + lambda_i g[t] + e[i, t], e[i, t] = alpha_i e[i, t - 1] + u[i, t], g[t] = phi g[t - 1] +
#' eta[t],}
#' so a run of positive \eqn{g_t}{g[t]} gives runs of positive benchmark residuals in many categories at once, the
#' situation the index is built to detect. Expenditures follow random walks with drift (or, with \code{basket = TRUE},
#' fixed basket weights and indices equal to 100 on average in \code{base_period}). The aggregate is the
#' expenditure-weighted mean of category inflation, with controls in the shape of the paper's (unemployment, oil, an
#' equity index, a term spread, inflation expectations, a recession indicator).
#' @param n_months,n_categories the size of the panel.
#' @param start the first month.
#' @param phi,sd_g persistence and innovation s.d. of the common force.
#' @param basket \code{TRUE} for fixed basket weights (a Laspeyres CPI, as in Pakistan).
#' @param base_period two months: the base period of the indices when \code{basket = TRUE}.
#' @param seed random seed.
#' @return A list: \code{dates}, \code{prices} (\eqn{T \times N}{T x N}), \code{expenditures} (\eqn{T \times N}{T x N})
#'   or \code{weights} (length \eqn{N}{N}, for \code{basket = TRUE}), \code{groups}, \code{params} (per category:
#'   \code{mu}, \code{rho}, \code{alpha}, \code{lambda}), \code{common} (\eqn{g_t}{g[t]}), and \code{macro} (a
#'   \code{data.table} with the price level \code{p}, inflation \code{pi1}, \code{pi3}, \code{pi12} and the controls).
#' @examples
#' sim <-
#'   ismi_simulate(
#'       n_months     = 240
#'     , n_categories = 10
#'     , start        = "2000-01-01"
#'     , phi          = 0.985
#'     , sd_g         = 0.25
#'     , basket       = FALSE
#'     , base_period  = NULL
#'     , seed         = 1
#'     )
#' dim(sim$prices)
#' @export
ismi_simulate <- function(n_months = 600L, n_categories = 60L, start = "1959-01-01", phi = 0.985, sd_g = 0.25,
                          basket = FALSE, base_period = NULL, seed = 1L) {
  set.seed(seed)
  Tn <- n_months
  N <- n_categories
  dates <- ismi_months(start, n = Tn)
  g <- as.numeric(stats::filter(stats::rnorm(Tn, 0, sd_g), phi, method = "recursive"))
  mu <- stats::runif(N, 1, 4)
  rho <- stats::runif(N, 0, 0.5)
  alpha <- stats::runif(N, -0.1, 0.3)
  lambda <- stats::runif(N, 0.3, 1.5)
  sdu <- stats::runif(N, 2, 8)
  PI <- matrix(0, Tn, N)
  for (i in seq_len(N)) {
    e <- as.numeric(stats::filter(stats::rnorm(Tn, 0, sdu[i]), alpha[i], method = "recursive"))
    x <- numeric(Tn)
    x[1L] <- mu[i]
    for (t in 2:Tn) x[t] <- mu[i] * (1 - rho[i]) + rho[i] * x[t - 1L] + lambda[i] * g[t] + e[t]
    PI[, i] <- x
  }
  P <- exp(apply(rbind(0, PI[-1L, , drop = FALSE] / 1200), 2L, cumsum)) * 100
  colnames(P) <- sprintf("c%03d", seq_len(N))
  groups <- rep(c("goods", "services"), length.out = N)
  out <- list(dates = dates, groups = groups, params = data.table::data.table(category = colnames(P), mu = mu, rho = rho,
                                                                             alpha = alpha, lambda = lambda),
              common = g)
  if (basket) {
    if (is.null(base_period)) base_period <- dates[c(1L, min(12L, Tn))]
    b <- dates >= ismi_floor_month(base_period[1L]) & dates <= ismi_floor_month(base_period[2L])
    P <- sweep(P, 2L, colMeans(P[b, , drop = FALSE]), "/") * 100
    w <- stats::rgamma(N, 1.2)
    w <- 100 * w / sum(w)
    out$weights <- w
    wl <- ismi_weights(w, P, "basket")
  } else {
    E <- sapply(seq_len(N), function(i) stats::runif(1, 50, 500) * exp(cumsum(stats::rnorm(Tn, 0.004, 0.01)))) * P / 100
    colnames(E) <- colnames(P)
    out$expenditures <- E
    wl <- ismi_weights(E, type = "expenditure")
  }
  out$prices <- P
  pi1 <- c(NA, rowSums(wl[-1L, , drop = FALSE] * PI[-1L, , drop = FALSE]))
  p <- 100 * exp(cumsum(c(0, pi1[-1L] / 1200)))
  ar1 <- function(r, s, m = 0) m + as.numeric(stats::arima.sim(list(ar = r), Tn, sd = s))
  macro <- data.table::data.table(date = dates, p = p, pi1 = pi1)
  macro[, pi12 := 100 * (p / ismi_shift(p, 12L) - 1)]
  macro[, pi3 := 100 * ((p / ismi_shift(p, 3L))^4 - 1)]
  macro[, infexp := 0.6 * ismi_shift(pi12, 1L) + 1.2 + stats::rnorm(Tn, 0, 0.4)]
  macro[, unrate := ar1(0.98, 0.2, 6)]
  macro[, oil := 30 * exp(cumsum(stats::rnorm(Tn, 0.003, 0.06)))]
  macro[, sp500 := 100 * exp(cumsum(stats::rnorm(Tn, 0.006, 0.04)))]
  macro[, spread := ar1(0.95, 0.3, 1)]
  macro[, rec := as.numeric(ar1(0.9, 1) > 1.5)]
  out$macro <- macro
  out
}
