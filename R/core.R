#' Category inflation rates
#'
#' @description
#' Inflation of every category from its price index,
#' \deqn{\pi_{i,t} = s \,\{\log P_{i,t} - \log P_{i,t-1}\}}{pi[i, t] = s (log P[i, t] - log P[i, t - 1])}
#' (\code{method = "log"}, the default), or \eqn{s\,(P_{i,t}/P_{i,t-1} - 1)}{s (P[i, t] / P[i, t - 1] - 1)}
#' (\code{method = "simple"}). With \eqn{s = 100\,m}{s = 100 m}, where \eqn{m}{m} is the number of periods per year
#' (1200 for monthly data, 400 for quarterly data), inflation is in annualized percent. The scale does not change the
#' sign of a benchmark residual, so it does not change the index.
#' @param prices a \eqn{T \times N}{T x N} matrix (or data frame) of price indices, one row per period.
#' @param scale the multiplier \eqn{s}{s} (default 1200).
#' @param method \code{"log"} or \code{"simple"}.
#' @return A \eqn{T \times N}{T x N} matrix; the first row is \code{NA}.
#' @examples
#' P <- cbind(a = c(100, 101, 103), b = c(100, 99, 99))
#' ismi_inflation(
#'     prices = P
#'   , scale  = 1200
#'   , method = c("log", "simple")[1]
#'   )
#' @export
ismi_inflation <- function(prices, scale = 1200, method = c("log", "simple")) {
  method <- match.arg(method)
  P <- as.matrix(prices)
  if (!is.numeric(P)) .ismi_stop("ismi_inflation", "`prices` must be numeric.")
  if (any(P <= 0, na.rm = TRUE)) .ismi_stop("ismi_inflation", "price indices must be positive.")
  out <- if (method == "log") {
    scale * rbind(NA, diff(log(P)))
  } else {
    scale * rbind(NA, P[-1, , drop = FALSE] / P[-nrow(P), , drop = FALSE] - 1)
  }
  dimnames(out) <- dimnames(P)
  out
}

#' Category weights dated \eqn{t - \ell}{t - l}
#'
#' @description
#' The weight of category \eqn{i}{i} in period \eqn{t}{t} is its share in period \eqn{t - \ell}{t - l} (\eqn{\ell = 1}{l
#' = 1} in the paper):
#' \deqn{\omega_{i,t} = \frac{E_{i,t-\ell}}{\sum_{j=1}^N E_{j,t-\ell}}.}{omega[i, t] = E[i, t - l] / sum_j E[j, t - l].}
#' The amounts \eqn{E_{i,t}}{E[i, t]} depend on \code{type}:
#' \itemize{
#'   \item \code{"expenditure"}: nominal expenditures (or shares), one per period, as in the US PCE data. "Less:"
#'     categories carry negative expenditures, so the shares still add up to the total.
#'   \item \code{"basket"}: a fixed-basket (Laspeyres) index such as most consumer price indices. With basket weights
#'     \eqn{w_i}{w_i} (base period \eqn{b}{b}, indices equal to \code{base} there), the index implies
#'     \eqn{E_{i,t} \propto w_i P_{i,t} / P_{i,b}}{E[i, t] proportional to w_i P[i, t] / P[i, b]}, the effective weight
#'     of each item in period \eqn{t}{t}: the monthly change of the index is the average of the item changes with these
#'     weights.
#'   \item \code{"equal"}: \eqn{E_{i,t} = 1}{E[i, t] = 1} for every category with a price.
#'   \item \code{"custom"}: a \eqn{T \times N}{T x N} matrix of weights used as given.
#' }
#' Missing values get weight zero; every row is normalized to sum to one.
#' @param weights a \eqn{T \times N}{T x N} matrix (\code{"expenditure"}, \code{"custom"}), a length-\eqn{N}{N} vector
#'   of basket weights (\code{"basket"}), or \code{NULL} (\code{"equal"}).
#' @param prices the \eqn{T \times N}{T x N} price indices (for \code{"basket"} and \code{"equal"}).
#' @param type \code{"expenditure"}, \code{"basket"}, \code{"equal"} or \code{"custom"}.
#' @param base the value of the indices in the base period (default 100).
#' @param lag the delay \eqn{\ell}{l} in periods (default 1).
#' @return A \eqn{T \times N}{T x N} matrix of weights; the first \code{lag} rows are \code{NA}.
#' @examples
#' P <- cbind(c(100, 200, 200), c(100, 100, 100))
#' ismi_weights(
#'     weights = c(0.5, 0.5)
#'   , prices  = P
#'   , type    = c("expenditure", "basket", "equal", "custom")[2]
#'   , base    = 100
#'   , lag     = 1
#'   )
#' @export
ismi_weights <- function(weights, prices = NULL, type = c("expenditure", "basket", "equal", "custom"), base = 100,
                         lag = 1L) {
  fn <- "ismi_weights"
  type <- match.arg(type)
  .ismi_check_count(lag, "lag", fn, min = 0L)
  E <- switch(type,
              expenditure = ,
              custom = as.matrix(weights),
              basket = {
                if (is.null(prices)) .ismi_stop(fn, "basket weights need the price indices.")
                P <- as.matrix(prices)
                if (length(weights) != ncol(P)) .ismi_stop(fn, "give one basket weight per category (", ncol(P), ").")
                sweep(P / base, 2L, as.numeric(weights), `*`)
              },
              equal = {
                if (is.null(prices)) .ismi_stop(fn, "equal weights need the price indices.")
                P <- as.matrix(prices)
                ifelse(is.na(P), NA_real_, 1)
              })
  if (!is.null(prices) && !all(dim(E) == dim(as.matrix(prices)))) .ismi_stop(fn, "the weights must have the shape of `prices`.")
  E[is.na(E)] <- 0
  tot <- rowSums(E)
  W <- E / ifelse(tot == 0, NA_real_, tot)
  out <- if (lag > 0L) rbind(matrix(NA_real_, lag, ncol(W)), W[seq_len(nrow(W) - lag), , drop = FALSE]) else W
  colnames(out) <- colnames(if (is.null(prices)) E else as.matrix(prices))
  out
}

#' Rolling or expanding autoregressive benchmarks (equation 3)
#'
#' @description
#' For every category \eqn{i}{i} and every window end \eqn{t}{t}, fits by least squares
#' \deqn{\pi_{i,s} = \mu_i + \sum_{l=1}^{p}\rho_{i,l}\,\pi_{i,s-l} + \gamma_i^\top x_s + \varepsilon_{i,s}, \qquad
#' s \in \mathcal{W}_t,}{pi[i, s] = mu_i + sum_l rho[i, l] pi[i, s - l] + gamma_i' x_s + e[i, s],  s in W_t,}
#' on the outcomes
#' \deqn{\mathcal{W}_t = \{t - W + 1 + p, \dots, t\}\ \text{(rolling)}, \qquad \mathcal{W}_t = \{f_i + p, \dots, t\}\
#' \text{(expanding, once } t - f_i + 1 \ge W_0),}{W_t = {t - W + 1 + p, ..., t} (rolling), W_t = {f_i + p, ..., t}
#' (expanding, once t - f_i + 1 >= W_0),}
#' where \eqn{W}{W} is the window counted in price levels (\eqn{W = 120}{W = 120}: ten years of months; the first
#' window of the paper uses outcomes from March 1959 to January 1969), \eqn{f_i}{f_i} is the first inflation
#' observation of category \eqn{i}{i}, \eqn{W_0}{W_0} the minimum expanding window, and \eqn{x_s}{x_s} optional common
#' regressors (for example lagged aggregate inflation, footnote 9 of the paper). With \eqn{p = 0}{p = 0} the benchmark is
#' the window mean. Only data up to \eqn{t}{t} enter, so there is no look-ahead.
#'
#' Kept for every \eqn{(t, i)}{(t, i)}: the last \eqn{K}{K} residuals \eqn{\hat\varepsilon_{i,t-j|t}}{e-hat[i, t - j |
#' t]}, \eqn{j = 0, \dots, K - 1}{j = 0..K - 1}; the persistence \eqn{\hat\rho_{i,t} = \sum_l \hat\rho_{i,l}}{rho-hat[i,
#' t] = sum of the AR coefficients}; the residual persistence \eqn{\hat\alpha_{i,t}}{alpha-hat[i, t]} (the slope of an
#' AR(1) with a constant fitted to the window's residuals, the two-step estimate of footnote 5); the residual standard
#' deviation \eqn{\hat\sigma_{i,t}}{sigma-hat[i, t]} (denominator \eqn{n - 1}{n - 1}); and the number of outcomes
#' \eqn{n}{n}. Windows with a missing value are skipped. The fits solve the centred normal equations by a Cholesky
#' factor in compiled code, in parallel over categories.
#' @param pi a \eqn{T \times N}{T x N} matrix of inflation (see \code{\link{ismi_inflation}}).
#' @param p the autoregressive order (1 in the baseline; 3 and 12 in the robustness checks; 0 for the window mean).
#' @param window the rolling window \eqn{W}{W} in periods (default 120).
#' @param t_idx the rows of the window ends (default all rows).
#' @param K the number of trailing residuals kept (at least the run length; default 5).
#' @param xreg optional \eqn{T \times q}{T x q} matrix of common regressors.
#' @param threads number of threads (default \code{getOption("ismi.threads", 2)}).
#' @param window_type \code{"rolling"} or \code{"expanding"}.
#' @param min_window the minimum expanding window \eqn{W_0}{W_0} (default 36).
#' @return A list of class \code{"ismi_roll"}: \code{tail} (a \eqn{T \times N \times K}{T x N x K} array,
#'   \code{tail[t, i, j]} the residual for period \eqn{t - j + 1}{t - j + 1} of the window ending in \eqn{t}{t}),
#'   \code{rho}, \code{alpha}, \code{sd}, \code{n}, \code{order} (\eqn{T \times N}{T x N}), and the settings.
#' @examples
#' set.seed(1)
#' pi <- matrix(stats::rnorm(300 * 3), 300, 3)
#' r <-
#'   ismi_rolling(
#'       pi          = pi
#'     , p           = 1
#'     , window      = 120
#'     , t_idx       = 121:300
#'     , K           = 5
#'     , xreg        = NULL
#'     , threads     = 1
#'     , window_type = c("rolling", "expanding")[1]
#'     , min_window  = 36
#'     )
#' dim(r$tail)
#' @export
ismi_rolling <- function(pi, p = 1L, window = 120L, t_idx = seq_len(nrow(pi)), K = 5L, xreg = NULL,
                         threads = getOption("ismi.threads", 2L), window_type = c("rolling", "expanding"),
                         min_window = 36L) {
  fn <- "ismi_rolling"
  window_type <- match.arg(window_type)
  pi <- as.matrix(pi)
  storage.mode(pi) <- "double"
  .ismi_check_count(p, "p", fn, min = 0L)
  .ismi_check_count(window, "window", fn)
  .ismi_check_count(min_window, "min_window", fn)
  .ismi_check_count(K, "K", fn)
  X <- if (is.null(xreg)) matrix(0, nrow(pi), 0L) else as.matrix(xreg)
  if (nrow(X) != nrow(pi)) .ismi_stop(fn, "`xreg` must have one row per period.")
  storage.mode(X) <- "double"
  need <- p + ncol(X) + 3L
  w_eff <- if (window_type == "rolling") window else min_window
  if (w_eff - p < need) .ismi_stop(fn, "the window is too short for an AR(", p, ") benchmark.")
  t_idx <- as.integer(t_idx)
  if (any(t_idx < 1L | t_idx > nrow(pi))) .ismi_stop(fn, "`t_idx` must index rows of `pi`.")
  first <- apply(pi, 2L, function(v) {
    w <- which(is.finite(v))
    if (length(w)) w[1L] - 1L else -1L
  })
  r <- .ismi_rolling_cpp(pi, as.integer(p), as.integer(window), t_idx, as.integer(K), X, as.integer(threads),
                         as.integer(window_type == "expanding"), as.integer(first), as.integer(min_window),
                         .ismi_obs_weights(nrow(pi)))
  r$order <- ifelse(is.na(r$rho), NA_integer_, as.integer(p))
  r$order <- matrix(r$order, nrow(pi))
  dimnames(r$rho) <- dimnames(r$alpha) <- dimnames(r$sd) <- dimnames(r$n) <- dimnames(r$order) <- list(NULL, colnames(pi))
  structure(c(r, list(p = as.integer(p), window = as.integer(window), window_type = window_type,
                      min_window = as.integer(min_window), benchmark = "ar", xreg = !is.null(xreg))),
            class = "ismi_roll")
}

#' Benchmark models for the category inflation rates
#'
#' @description
#' The benchmark defines a "shock": the residual of category inflation from what the benchmark expected. Every model
#' is estimated on the rolling or expanding window of \code{\link{ismi_rolling}}, with data up to \eqn{t}{t} only:
#' \itemize{
#'   \item \code{"ar"}: an AR(\eqn{p}{p}) with a constant (the paper: \eqn{p = 1}{p = 1}).
#'   \item \code{"ar_bic"}: an AR(\eqn{q}{q}) with \eqn{q \in \{0, \dots, p_{\max}\}}{q in 0..p_max} chosen in every
#'     window by the Bayesian information criterion on a common sample of outcomes (the last \eqn{W - p_{\max}}{W -
#'     p_max}),
#'     \deqn{\mathrm{BIC}(q) = n \log(\mathrm{RSS}_q / n) + (q + 1 + d)\log n,}{BIC(q) = n log(RSS_q / n) + (q + 1 + d) log
#'     n,}
#'     with \eqn{d}{d} common regressors.
#'   \item \code{"mean"}: the window mean (\eqn{p = 0}{p = 0}).
#'   \item \code{"trend"}: a constant and a linear time trend.
#'   \item \code{"user"}: your own forecasts \eqn{E_{t-1}\pi_{i,t}}{E[t-1] pi[i, t]} (from a survey or another model),
#'     residuals \eqn{\hat\varepsilon_{i,t} = \pi_{i,t} - E_{t-1}\pi_{i,t}}{e[i, t] = pi[i, t] - E[t-1] pi[i, t]}; the
#'     window then only sets the sample for \eqn{\hat\alpha}{alpha-hat} and \eqn{\hat\sigma}{sigma-hat}.
#' }
#' @inheritParams ismi_rolling
#' @param benchmark \code{"ar"}, \code{"ar_bic"}, \code{"mean"}, \code{"trend"} or \code{"user"}.
#' @param p_max the largest order for \code{"ar_bic"} (default 4).
#' @param expected for \code{"user"}: a \eqn{T \times N}{T x N} matrix, \code{expected[t, i]} the forecast of
#'   \code{pi[t, i]} made with data up to \eqn{t - 1}{t - 1}.
#' @return An \code{"ismi_roll"} list as from \code{\link{ismi_rolling}}; \code{order} holds the AR order used.
#' @examples
#' set.seed(2)
#' pi <- apply(matrix(stats::rnorm(240 * 3), 240, 3), 2, stats::filter, 0.5, "recursive")
#' r <-
#'   ismi_benchmarks(
#'       pi          = pi
#'     , t_idx       = 121:240
#'     , window      = 120
#'     , window_type = c("rolling", "expanding")[1]
#'     , min_window  = 36
#'     , benchmark   = c("ar", "ar_bic", "mean", "trend", "user")[2]
#'     , p           = 1
#'     , p_max       = 4
#'     , expected    = NULL
#'     , K           = 5
#'     , xreg        = NULL
#'     , threads     = 1
#'     )
#' table(r$order[121:240, ])
#' @export
ismi_benchmarks <- function(pi, t_idx = seq_len(nrow(pi)), window = 120L, window_type = c("rolling", "expanding"),
                            min_window = 36L, benchmark = c("ar", "ar_bic", "mean", "trend", "user"), p = 1L,
                            p_max = 4L, expected = NULL, K = 5L, xreg = NULL,
                            threads = getOption("ismi.threads", 2L)) {
  fn <- "ismi_benchmarks"
  window_type <- match.arg(window_type)
  benchmark <- match.arg(benchmark)
  pi <- as.matrix(pi)
  set <- function(r) {
    r$benchmark <- benchmark
    r$p_max <- as.integer(p_max)
    r
  }
  if (benchmark == "ar") return(set(ismi_rolling(pi, p, window, t_idx, K, xreg, threads, window_type, min_window)))
  if (benchmark == "mean") return(set(ismi_rolling(pi, 0L, window, t_idx, K, xreg, threads, window_type, min_window)))
  if (benchmark == "trend") {
    X <- cbind(trend = seq_len(nrow(pi)), if (!is.null(xreg)) as.matrix(xreg))
    return(set(ismi_rolling(pi, 0L, window, t_idx, K, X, threads, window_type, min_window)))
  }
  if (benchmark == "user") return(set(.ismi_user_benchmark(pi, expected, t_idx, window, window_type, min_window, K)))
  .ismi_check_count(p_max, "p_max", fn, min = 0L)
  d <- if (is.null(xreg)) 0L else ncol(as.matrix(xreg))
  fits <- lapply(0:p_max, function(q) {
    w <- if (window_type == "rolling") window - p_max + q else window
    if (window_type == "rolling") {
      ismi_rolling(pi, q, w, t_idx, K, xreg, threads, window_type, min_window)
    } else {
      .ismi_rolling_shift(pi, q, p_max - q, t_idx, K, xreg, threads, min_window)
    }
  })
  bic <- lapply(seq_along(fits), function(j) {
    f <- fits[[j]]
    rss <- f$sd^2 * (f$n - 1)
    f$n * log(rss / f$n) + (j + d) * log(f$n)
  })
  B <- simplify2array(bic)
  B[!is.finite(B)] <- Inf
  best <- apply(B, c(1L, 2L), function(v) if (all(!is.finite(v))) NA_integer_ else which.min(v))
  out <- fits[[1L]]
  for (nm in c("rho", "alpha", "sd", "n")) out[[nm]][] <- NA
  out$tail[] <- NA_real_
  out$order[] <- NA_integer_
  for (j in seq_along(fits)) {
    sel <- which(best == j)
    if (!length(sel)) next
    f <- fits[[j]]
    for (nm in c("rho", "alpha", "sd", "n")) out[[nm]][sel] <- f[[nm]][sel]
    out$order[sel] <- j - 1L
    TN <- length(best)
    for (kk in seq_len(K)) out$tail[sel + (kk - 1L) * TN] <- f$tail[sel + (kk - 1L) * TN]
  }
  out$p <- NA_integer_
  out$window <- as.integer(window)
  set(out)
}

# expanding-window AR(q) whose outcomes start `shift` rows later than usual, for a common BIC sample
.ismi_rolling_shift <- function(pi, q, shift, t_idx, K, xreg, threads, min_window) {
  X <- if (is.null(xreg)) matrix(0, nrow(pi), 0L) else as.matrix(xreg)
  storage.mode(X) <- "double"
  storage.mode(pi) <- "double"
  first <- apply(pi, 2L, function(v) {
    w <- which(is.finite(v))
    if (length(w)) w[1L] - 1L + shift else -1L
  })
  r <- .ismi_rolling_cpp(pi, as.integer(q), 1L, as.integer(t_idx), as.integer(K), X, as.integer(threads), 1L,
                         as.integer(first), as.integer(min_window - shift), .ismi_obs_weights(nrow(pi)))
  r$order <- matrix(ifelse(is.na(r$rho), NA_integer_, as.integer(q)), nrow(pi))
  dimnames(r$rho) <- dimnames(r$alpha) <- dimnames(r$sd) <- dimnames(r$n) <- dimnames(r$order) <- list(NULL, colnames(pi))
  structure(c(r, list(p = as.integer(q), window = NA_integer_, window_type = "expanding",
                      min_window = as.integer(min_window), benchmark = "ar", xreg = !is.null(xreg))),
            class = "ismi_roll")
}

# residuals from user forecasts; alpha and sd on the window, by running sums
.ismi_user_benchmark <- function(pi, expected, t_idx, window, window_type, min_window, K) {
  fn <- "ismi_benchmarks"
  if (is.null(expected) || !all(dim(as.matrix(expected)) == dim(pi)))
    .ismi_stop(fn, "benchmark = \"user\" needs `expected`, a matrix with the shape of `pi`.")
  E <- pi - as.matrix(expected)
  Tn <- nrow(E)
  N <- ncol(E)
  ok <- is.finite(E)
  E0 <- ifelse(ok, E, 0)
  cs <- function(M) rbind(0, apply(M, 2L, cumsum))
  cN <- cs(!ok)
  c1 <- cs(E0)
  c2 <- cs(E0^2)
  L0 <- rbind(0, E0[-Tn, , drop = FALSE])
  cL <- cs(L0)
  cLL <- cs(L0^2)
  cXL <- cs(E0 * L0)
  first <- apply(ok, 2L, function(v) if (any(v)) which(v)[1L] else NA_integer_)
  tail <- array(NA_real_, c(Tn, N, K))
  rho <- alpha <- sdr <- matrix(NA_real_, Tn, N)
  nn <- matrix(NA_integer_, Tn, N)
  for (t in as.integer(t_idx)) {
    s <- if (window_type == "rolling") rep(t - window + 1L, N) else first
    good <- !is.na(s) & s >= 1L & (if (window_type == "expanding") t - s + 1L >= min_window else TRUE)
    if (!any(good)) next
    j <- which(good)
    sj <- s[j]
    nmiss <- cN[cbind(t + 1L, j)] - cN[cbind(sj, j)]
    j <- j[nmiss == 0]
    sj <- s[j]
    if (!length(j)) next
    n <- t - sj + 1L
    S1 <- c1[cbind(t + 1L, j)] - c1[cbind(sj, j)]
    S2 <- c2[cbind(t + 1L, j)] - c2[cbind(sj, j)]
    sdr[t, j] <- sqrt(pmax(S2 - S1^2 / n, 0) / (n - 1))
    # pairs (e_r, e_{r-1}) for r = s + 1..t
    m <- n - 1L
    Sy <- S1 - E0[cbind(sj, j)]
    Sx <- cL[cbind(t + 1L, j)] - cL[cbind(sj + 1L, j)]
    Sxx <- cLL[cbind(t + 1L, j)] - cLL[cbind(sj + 1L, j)]
    Sxy <- cXL[cbind(t + 1L, j)] - cXL[cbind(sj + 1L, j)]
    vx <- Sxx - Sx^2 / m
    alpha[t, j] <- ifelse(vx > 0, (Sxy - Sx * Sy / m) / vx, NA_real_)
    rho[t, j] <- 0
    nn[t, j] <- n
    for (kk in seq_len(min(K, min(n)))) tail[t, j, kk] <- E[t - kk + 1L, j]
  }
  dimnames(rho) <- dimnames(alpha) <- dimnames(sdr) <- dimnames(nn) <- list(NULL, colnames(pi))
  structure(list(tail = tail, rho = rho, alpha = alpha, sd = sdr, n = nn,
                 order = matrix(ifelse(is.na(rho), NA_integer_, 0L), Tn), p = 0L, window = as.integer(window),
                 window_type = window_type, min_window = as.integer(min_window), benchmark = "user", xreg = FALSE),
            class = "ismi_roll")
}

#' Inflation shock momentum indicators (equations 4-5, and generalizations)
#'
#' @description
#' Marks the categories whose recent benchmark residuals from the window ending in \eqn{t}{t} point the same way.
#' \itemize{
#'   \item \code{rule = "consecutive"} (the paper, \eqn{k = 3}{k = 3}): the last \eqn{k}{k} residuals all exceed the
#'     threshold,
#'     \deqn{M^{+}_{i,t} = \prod_{j=0}^{k-1}\mathbf 1\{z_{i,t-j|t} > c\}, \qquad
#'     M^{-}_{i,t} = \prod_{j=0}^{k-1}\mathbf 1\{z_{i,t-j|t} < -c\};}{M+[i, t] = prod_j 1{z[i, t - j | t] > c},
#'     M-[i, t] = prod_j 1{z[i, t - j | t] < -c};}
#'   \item \code{rule = "k_of_m"}: at least \eqn{k}{k} of the last \eqn{m}{m} residuals do,
#'     \deqn{M^{+}_{i,t} = \mathbf 1\Bigl\{\sum_{j=0}^{m-1}\mathbf 1\{z_{i,t-j|t} > c\} \ge k\Bigr\},}{M+[i, t] = 1{sum_j
#'     1{z[i, t - j | t] > c} >= k},}
#'     with \eqn{m/2 < k \le m}{m / 2 < k <= m} so that a category cannot be in both runs.
#' }
#' Here \eqn{z = \hat\varepsilon}{z = e-hat} and \eqn{c = 0}{c = 0} by default; with \code{min_size} \eqn{> 0}{> 0},
#' \eqn{z = \hat\varepsilon / \hat\sigma}{z = e-hat / sigma-hat} and \eqn{c}{c} = \code{min_size}, so only surprises
#' larger than \code{min_size} residual standard deviations count.
#' @param roll the result of \code{\link{ismi_rolling}} or \code{\link{ismi_benchmarks}}.
#' @param k the run length.
#' @param rule \code{"consecutive"} or \code{"k_of_m"}.
#' @param m the look-back for \code{"k_of_m"} (default \code{k}).
#' @param min_size the threshold \eqn{c}{c} in residual standard deviations (default 0).
#' @return A list with \code{pos}, \code{neg} (0/1 matrices) and \code{avail} (logical: the window was fitted).
#' @examples
#' set.seed(1)
#' r <- ismi_rolling(matrix(stats::rnorm(400), 200, 2), window = 60, t_idx = 61:200, threads = 1)
#' m <-
#'   ismi_momentum(
#'       roll     = r
#'     , k        = 3
#'     , rule     = c("consecutive", "k_of_m")[1]
#'     , m        = 3
#'     , min_size = 0
#'     )
#' colMeans(m$pos[61:200, ])
#' @export
ismi_momentum <- function(roll, k = 3L, rule = c("consecutive", "k_of_m"), m = k, min_size = 0) {
  fn <- "ismi_momentum"
  rule <- match.arg(rule)
  .ismi_check_count(k, "k", fn)
  .ismi_check_count(m, "m", fn)
  if (!is.numeric(min_size) || length(min_size) != 1L || is.na(min_size) || min_size < 0)
    .ismi_stop(fn, "`min_size` must be one number >= 0.")
  K <- dim(roll$tail)[3L]
  look <- if (rule == "consecutive") k else m
  if (look > K) .ismi_stop(fn, "the look-back (", look, ") exceeds the stored residuals K = ", K, ".")
  if (rule == "k_of_m" && (k > m || k <= m / 2)) .ismi_stop(fn, "\"k_of_m\" needs m / 2 < k <= m.")
  dn <- dimnames(roll$rho)
  if (rule == "consecutive" && min_size == 0) {
    out <- .ismi_momentum_cpp(roll$tail, as.integer(k))
  } else {
    Tn <- dim(roll$tail)[1L]
    N <- dim(roll$tail)[2L]
    z <- function(j) {
      e <- matrix(roll$tail[, , j], Tn, N)
      if (min_size > 0) e / roll$sd else e
    }
    P <- lapply(seq_len(look), function(j) z(j) > min_size)
    Q <- lapply(seq_len(look), function(j) z(j) < -min_size)
    if (rule == "consecutive") {
      pos <- Reduce(`&`, P)
      neg <- Reduce(`&`, Q)
    } else {
      cnt <- function(L) Reduce(`+`, lapply(L, function(v) ifelse(is.na(v), 0, v)))
      pos <- cnt(P) >= k
      neg <- cnt(Q) >= k
    }
    avail <- !is.na(matrix(roll$tail[, , 1L], Tn, N))
    pos[is.na(pos) | !avail] <- FALSE
    neg[is.na(neg) | !avail] <- FALSE
    out <- list(pos = matrix(as.numeric(pos), Tn, N), neg = matrix(as.numeric(neg), Tn, N), avail = avail)
  }
  dimnames(out$pos) <- dimnames(out$neg) <- dimnames(out$avail) <- dn
  out
}

#' Alternative weighting factors (equation 14)
#'
#' @description
#' Factors \eqn{\phi_{i,t}}{phi[i, t]} that multiply the weights (Table A4 of the paper):
#' \deqn{\phi_{i,t} = \begin{cases}
#' \left|\sum_{j=0}^{k-1}\hat\varepsilon_{i,t-j|t}\right| / \hat\sigma_{i,t}, & \text{shock size},\\
#' \{1 - \min(\hat\rho_{i,t}, c)\}^{-1}, & \text{inflation persistence},\\
#' 1 - \min(\hat\alpha_{i,t}, c), & \text{residual persistence},
#' \end{cases}}{phi[i, t] = |sum of the last k residuals| / sd (shock size), 1 / (1 - min(rho-hat, c)) (inflation
#' persistence), 1 - min(alpha-hat, c) (residual persistence),}
#' with the cap \eqn{c = 0.9}{c = 0.9}. The first weights large shocks more, the second categories with persistent
#' inflation, the third categories in which a run is unlikely and therefore more informative.
#' @param roll the result of \code{\link{ismi_rolling}} or \code{\link{ismi_benchmarks}}.
#' @param scheme \code{"shock_size"}, \code{"rho"} or \code{"alpha"}.
#' @param k residuals summed for \code{"shock_size"} (default 3).
#' @param cap the cap \eqn{c}{c} (default 0.9).
#' @return A \eqn{T \times N}{T x N} matrix.
#' @examples
#' set.seed(1)
#' r <- ismi_rolling(matrix(stats::rnorm(400), 200, 2), window = 60, t_idx = 61:200, threads = 1)
#' f <-
#'   ismi_weight_factor(
#'       roll   = r
#'     , scheme = c("shock_size", "rho", "alpha")[1]
#'     , k      = 3
#'     , cap    = 0.9
#'     )
#' summary(f[61:200, 1])
#' @export
ismi_weight_factor <- function(roll, scheme = c("shock_size", "rho", "alpha"), k = 3L, cap = 0.9) {
  scheme <- match.arg(scheme)
  switch(scheme,
         shock_size = {
           s <- 0
           for (j in seq_len(min(k, dim(roll$tail)[3L]))) s <- s + roll$tail[, , j]
           abs(matrix(s, nrow(roll$sd))) / roll$sd
         },
         rho = 1 / (1 - pmin(roll$rho, cap)),
         alpha = 1 - pmin(roll$alpha, cap))
}

#' Momentum shares and the index (equations 6-8, 12-13)
#'
#' @description
#' With weights \eqn{\omega_{i,t}}{omega[i, t]} dated \eqn{t - 1}{t - 1} (optionally multiplied by factors
#' \eqn{\phi_{i,t}}{phi[i, t]} and renormalized over all categories, equation 12),
#' \deqn{S^{+}_t = \sum_{i=1}^N \tilde\omega_{i,t} M^{+}_{i,t}, \qquad S^{-}_t = \sum_{i=1}^N \tilde\omega_{i,t}
#' M^{-}_{i,t}, \qquad \mathrm{ISMI}_t = S^{+}_t - S^{-}_t.}{S+[t] = sum_i w[i, t] M+[i, t], S-[t] = sum_i w[i, t]
#' M-[i, t], ISMI[t] = S+[t] - S-[t].}
#' The shares are parts of the basket, so \eqn{0 \le S^\pm_t}{0 <= S+-[t]} and \eqn{S^+_t + S^-_t \le 1}{S+ + S- <= 1};
#' the index lies in \eqn{[-1, 1]}{[-1, 1]}. A period in which no category has a fitted window gets \code{NA}.
#' @param mom the result of \code{\link{ismi_momentum}}.
#' @param w_lag lagged weights (\code{\link{ismi_weights}}).
#' @param phi optional factors (\code{\link{ismi_weight_factor}}).
#' @return A \code{data.table} with \code{S_pos}, \code{S_neg}, \code{ISMI}.
#' @examples
#' mom <-
#'   list(
#'       pos   = cbind(c(1, 0), c(0, 0))
#'     , neg   = cbind(c(0, 0), c(1, 1))
#'     , avail = matrix(TRUE, 2, 2)
#'     )
#' ismi_shares(
#'     mom   = mom
#'   , w_lag = rbind(c(0.5, 0.5), c(0.25, 0.75))
#'   , phi   = NULL
#'   )
#' @export
ismi_shares <- function(mom, w_lag, phi = NULL) {
  W <- w_lag
  if (!is.null(phi)) W <- W * phi
  W[is.na(W)] <- 0
  tot <- rowSums(W)
  W <- W / ifelse(tot == 0, NA_real_, tot)
  Sp <- rowSums(W * mom$pos)
  Sn <- rowSums(W * mom$neg)
  keep <- rowSums(mom$avail) > 0 & is.finite(Sp)
  Sp[!keep] <- NA_real_
  Sn[!keep] <- NA_real_
  data.table::data.table(S_pos = Sp, S_neg = Sn, ISMI = Sp - Sn)
}

#' The Inflation Shock Momentum Index
#'
#' @description
#' Builds the index of Lansing and Shapiro (2026) from a panel of category price indices and weights, for any country,
#' monthly or quarterly:
#' \deqn{\mathrm{ISMI}_t = \sum_{i=1}^N \omega_{i,t}\,\bigl(M^{+}_{i,t} - M^{-}_{i,t}\bigr).}{ISMI[t] = sum_i omega[i, t]
#' (M+[i, t] - M-[i, t]).}
#' The steps are category inflation (\code{\link{ismi_inflation}}), the benchmark residuals (\code{\link{ismi_benchmarks}},
#' equation 3), the momentum indicators (\code{\link{ismi_momentum}}, equations 4-5), the lagged weights
#' (\code{\link{ismi_weights}}) and the shares (\code{\link{ismi_shares}}, equations 6-8). Every design choice is an
#' argument; the defaults reproduce the paper: an AR(1) benchmark on a ten-year rolling window, runs of three
#' same-signed residuals, weights dated \eqn{t - 1}{t - 1}.
#'
#' The residuals of every window are kept (\code{K} of them), so \code{\link{ismi_variant}} recomputes the index for
#' another run rule or weighting without refitting, and \code{\link{ismi_by_group}} gives it for groups of categories.
#' @param prices an \code{\link{ismi_panel}}, or a \eqn{T \times N}{T x N} matrix (or data frame) of category price
#'   indices on a regular monthly or quarterly grid.
#' @param dates the \eqn{T}{T} periods (\code{Date}, first day of the period); taken from the panel if \code{prices} is
#'   one.
#' @param weights expenditures or custom weights (\eqn{T \times N}{T x N}), basket weights (length \eqn{N}{N}), or
#'   \code{NULL} for equal weights; see \code{\link{ismi_weights}}. Taken from the panel if \code{prices} is one.
#' @param weight_type \code{"expenditure"}, \code{"basket"}, \code{"equal"} or \code{"custom"}.
#' @param freq \code{"month"} or \code{"quarter"} (default: from the panel, or inferred from \code{dates}).
#' @param window the rolling window in periods (default ten years: 120 months or 40 quarters).
#' @param window_type \code{"rolling"} or \code{"expanding"}.
#' @param min_window the minimum expanding window (default three years).
#' @param benchmark,p,p_max,expected the benchmark model; see \code{\link{ismi_benchmarks}}.
#' @param rule,k,m,min_size the run rule; see \code{\link{ismi_momentum}}.
#' @param weight_lag the delay of the weights in periods (default 1).
#' @param start the first period of the index (default the first period with a full window).
#' @param K the number of trailing residuals kept (default \code{max(5, k, m)}).
#' @param xreg optional common regressors of the benchmark (a \eqn{T \times q}{T x q} matrix).
#' @param threads number of threads.
#' @return An object of class \code{"ismi"}: a list with \code{data} (a \code{data.table}: \code{date}, \code{S_pos},
#'   \code{S_neg}, \code{ISMI}), \code{roll}, \code{mom}, \code{w_lag}, \code{pi} (category inflation), \code{dates},
#'   \code{categories}, \code{panel} and \code{settings}.
#' @references
#' Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock momentum. Federal Reserve Bank of San Francisco
#' Working Paper 2026-10. \doi{10.24148/wp2026-10}
#' @seealso \code{\link{ismi_panel}}, \code{\link{ismi_evaluate}}, \code{\link{ismi_plot}}, \code{\link{ismi_app}}
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <-
#'   ismi(
#'       prices      = sim$prices
#'     , dates       = sim$dates
#'     , weights     = sim$expenditures
#'     , weight_type = c("expenditure", "basket", "equal", "custom")[1]
#'     , freq        = "month"
#'     , window      = 120
#'     , window_type = c("rolling", "expanding")[1]
#'     , min_window  = 36
#'     , benchmark   = c("ar", "ar_bic", "mean", "trend", "user")[1]
#'     , p           = 1
#'     , p_max       = 4
#'     , expected    = NULL
#'     , rule        = c("consecutive", "k_of_m")[1]
#'     , k           = 3
#'     , m           = 3
#'     , min_size    = 0
#'     , weight_lag  = 1
#'     , start       = NULL
#'     , K           = 5
#'     , xreg        = NULL
#'     , threads     = 1
#'     )
#' x
#' @export
ismi <- function(prices, dates = NULL, weights = NULL, weight_type = c("expenditure", "basket", "equal", "custom"),
                 freq = NULL, window = NULL, window_type = c("rolling", "expanding"), min_window = NULL,
                 benchmark = c("ar", "ar_bic", "mean", "trend", "user"), p = 1L, p_max = 4L, expected = NULL,
                 rule = c("consecutive", "k_of_m"), k = 3L, m = k, min_size = 0, weight_lag = 1L, start = NULL,
                 K = NULL, xreg = NULL, threads = getOption("ismi.threads", 2L)) {
  fn <- "ismi"
  window_type <- match.arg(window_type)
  benchmark <- match.arg(benchmark)
  rule <- match.arg(rule)
  if (inherits(prices, "ismi_panel")) {
    panel <- prices
  } else {
    weight_type <- match.arg(weight_type)
    if (is.null(dates)) .ismi_stop(fn, "give `dates` (or an ismi_panel).")
    if (weight_type != "equal" && is.null(weights)) .ismi_stop(fn, "give `weights` (or weight_type = \"equal\").")
    panel <- ismi_panel(prices, dates, weights, weight_type, freq = freq %or% ismi_frequency(ismi_parse_month(dates)))
  }
  freq <- panel$freq
  ppy <- ismi_periods_per_year(freq)
  window <- window %or% (10L * ppy)
  min_window <- min_window %or% (3L * ppy)
  K <- K %or% max(5L, k, m)
  if (K < max(k, if (rule == "k_of_m") m else k)) .ismi_stop(fn, "`K` must be at least the run look-back.")
  P <- panel$prices
  dates <- panel$dates
  pi <- ismi_inflation(P, 100 * ppy)
  if (is.null(start)) {
    n0 <- if (window_type == "rolling") window else min_window
    start <- dates[min(n0 + 1L, length(dates))]
  }
  start <- .ismi_as_month(start, fn)
  t_idx <- which(dates >= start)
  if (!length(t_idx)) .ismi_stop(fn, "`start` is after the last period.")
  roll <- ismi_benchmarks(pi, t_idx, window, window_type, min_window, benchmark, p, p_max, expected, K, xreg, threads)
  mom <- ismi_momentum(roll, k, rule, m, min_size)
  w_lag <- ismi_weights(panel$weights, P, panel$weight_type, lag = weight_lag)
  idx <- ismi_shares(mom, w_lag)
  idx[dates < start, c("S_pos", "S_neg", "ISMI") := NA_real_]
  structure(list(data = data.table::data.table(date = dates, idx), roll = roll, mom = mom, w_lag = w_lag, pi = pi,
                 dates = dates, categories = colnames(P), panel = panel,
                 settings = list(freq = freq, window = as.integer(window), window_type = window_type,
                                 min_window = as.integer(min_window), benchmark = benchmark, p = as.integer(p),
                                 p_max = as.integer(p_max), rule = rule, k = as.integer(k), m = as.integer(m),
                                 min_size = min_size, K = as.integer(K), weight_type = panel$weight_type,
                                 weight_lag = as.integer(weight_lag), start = start, xreg = !is.null(xreg)),
                 args = list(window = window, window_type = window_type, min_window = min_window,
                             benchmark = benchmark, p = p, p_max = p_max, expected = expected, rule = rule, k = k,
                             m = m, min_size = min_size, weight_lag = weight_lag, start = start, K = K, xreg = xreg,
                             threads = threads)),
            class = "ismi")
}

#' The index for another run rule or weighting
#'
#' @description
#' Recomputes the shares from the stored residuals of an \code{\link{ismi}} fit, for another run rule (a look-back up
#' to the stored \code{K}) and an optional weighting scheme of \code{\link{ismi_weight_factor}}; no refitting.
#' @param x an \code{"ismi"} object.
#' @param k,rule,m,min_size the run rule (see \code{\link{ismi_momentum}}); by default those of \code{x}.
#' @param scheme \code{NULL} (the weights of \code{x}) or a scheme of \code{\link{ismi_weight_factor}}.
#' @return A \code{data.table}: \code{date}, \code{S_pos}, \code{S_neg}, \code{ISMI}.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' v <-
#'   ismi_variant(
#'       x        = x
#'     , k        = 2
#'     , scheme   = c("shock_size", "rho", "alpha")[1]
#'     , rule     = "consecutive"
#'     , m        = 2
#'     , min_size = 0
#'     )
#' stats::cor(v$ISMI, x$data$ISMI, use = "complete.obs")
#' @export
ismi_variant <- function(x, k = x$settings$k, scheme = NULL, rule = x$settings$rule,
                         m = if (rule == "k_of_m") x$settings$m else k, min_size = x$settings$min_size) {
  .ismi_check_class(x, "ismi", "ismi_variant")
  phi <- if (is.null(scheme)) NULL else ismi_weight_factor(x$roll, scheme, k = k)
  idx <- ismi_shares(ismi_momentum(x$roll, k, rule, m, min_size), x$w_lag, phi)
  idx[x$dates < x$settings$start, c("S_pos", "S_neg", "ISMI") := NA_real_]
  data.table::data.table(date = x$dates, idx)
}

#' The index for groups of categories
#'
#' @description
#' The index of each group of categories with the weights renormalized within the group,
#' \eqn{\mathrm{ISMI}^{(g)}_t = \sum_{i \in g}\omega_{i,t}(M^+_{i,t} - M^-_{i,t}) / \sum_{i \in g}\omega_{i,t}}{ISMI_g[t] =
#' sum over i in g of omega[i, t] (M+ - M-) / sum over i in g of omega[i, t]} (Figure A4 of the paper: goods and
#' services; for a consumer price index, for example food and non-food, or market and administered prices). Categories
#' with group \code{NA} are left out.
#' @param x an \code{"ismi"} object.
#' @param groups the group of every category.
#' @param k the run length (default that of \code{x}; the other run settings are those of \code{x}).
#' @return A long \code{data.table}: \code{date}, \code{group}, \code{S_pos}, \code{S_neg}, \code{ISMI}.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' g <-
#'   ismi_by_group(
#'       x      = x
#'     , groups = rep(c("goods", "services"), each = 10)
#'     , k      = 3
#'     )
#' tapply(g$ISMI, g$group, mean, na.rm = TRUE)
#' @export
ismi_by_group <- function(x, groups, k = x$settings$k) {
  .ismi_check_class(x, "ismi", "ismi_by_group")
  if (length(groups) != length(x$categories)) .ismi_stop("ismi_by_group", "give one group per category (", length(x$categories), ").")
  s <- x$settings
  mom <- ismi_momentum(x$roll, k, s$rule, if (s$rule == "k_of_m") s$m else k, s$min_size)
  out <- lapply(sort(unique(stats::na.omit(groups))), function(g) {
    j <- which(groups == g)
    sub <- list(pos = mom$pos[, j, drop = FALSE], neg = mom$neg[, j, drop = FALSE], avail = mom$avail[, j, drop = FALSE])
    sh <- ismi_shares(sub, x$w_lag[, j, drop = FALSE])
    sh[x$dates < s$start, c("S_pos", "S_neg", "ISMI") := NA_real_]
    data.table::data.table(date = x$dates, group = g, sh)
  })
  data.table::rbindlist(out)
}

#' Shares of category-periods in runs of each length
#'
#' @description
#' The share of fitted category-periods whose last \eqn{k}{k} residuals are all positive (all negative), for
#' \eqn{k = 1, \dots, K}{k = 1..K} (Figure A2 of the paper: about 0.13 and 0.17 at \eqn{k = 3}{k = 3} in US data).
#' Under a benchmark that leaves serially independent symmetric shocks each share is \eqn{2^{-k}}{2^-k}.
#' @param x an \code{"ismi"} object.
#' @param kmax the longest run (at most the stored \code{K}).
#' @return A \code{data.table}: \code{k}, \code{positive}, \code{negative}, \code{independent} (\eqn{2^{-k}}{2^-k}).
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' ismi_run_shares(
#'     x    = x
#'   , kmax = 5
#'   )
#' @export
ismi_run_shares <- function(x, kmax = x$settings$K) {
  .ismi_check_class(x, "ismi", "ismi_run_shares")
  if (kmax > x$settings$K) .ismi_stop("ismi_run_shares", "`kmax` exceeds the stored K = ", x$settings$K, ".")
  keep <- x$dates >= x$settings$start
  data.table::rbindlist(lapply(seq_len(kmax), function(k) {
    m <- ismi_momentum(x$roll, k)
    av <- m$avail[keep, , drop = FALSE]
    data.table::data.table(k = k, positive = mean(m$pos[keep, , drop = FALSE][av]),
                           negative = mean(m$neg[keep, , drop = FALSE][av]), independent = 2^-k)
  }))
}

#' The momentum indicator of one aggregate series
#'
#' @description
#' The same benchmark and run rule applied to one aggregate inflation series give
#' \eqn{M^+_t - M^-_t \in \{-1, 0, 1\}}{M+[t] - M-[t] in {-1, 0, 1}} (Figure A5 of the paper), together with the
#' persistence \eqn{\hat\rho_t}{rho-hat[t]} and residual persistence \eqn{\hat\alpha_t}{alpha-hat[t]} of the aggregate
#' (Figure A1, Table A5).
#' @param pi aggregate inflation (a vector, annualized percent).
#' @param dates the periods.
#' @param window,p,k,start,threads,freq,window_type,min_window,benchmark,p_max,rule,m,min_size see \code{\link{ismi}}.
#' @return A \code{data.table}: \code{date}, \code{ISMI_agg}, \code{rho}, \code{alpha}.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' a <-
#'   ismi_aggregate(
#'       pi          = sim$macro$pi1
#'     , dates       = sim$dates
#'     , window      = 120
#'     , p           = 1
#'     , k           = 3
#'     , start       = NULL
#'     , threads     = 1
#'     , freq        = "month"
#'     , window_type = "rolling"
#'     , min_window  = 36
#'     , benchmark   = "ar"
#'     , p_max       = 4
#'     , rule        = "consecutive"
#'     , m           = 3
#'     , min_size    = 0
#'     )
#' table(a$ISMI_agg)
#' @export
ismi_aggregate <- function(pi, dates, window = NULL, p = 1L, k = 3L, start = NULL, threads = 1L, freq = NULL,
                           window_type = c("rolling", "expanding"), min_window = NULL,
                           benchmark = c("ar", "ar_bic", "mean", "trend"), p_max = 4L,
                           rule = c("consecutive", "k_of_m"), m = k, min_size = 0) {
  fn <- "ismi_aggregate"
  window_type <- match.arg(window_type)
  benchmark <- match.arg(benchmark)
  rule <- match.arg(rule)
  dates <- .ismi_as_month(dates, fn)
  freq <- freq %or% ismi_frequency(dates)
  ppy <- ismi_periods_per_year(freq)
  window <- window %or% (10L * ppy)
  min_window <- min_window %or% (3L * ppy)
  if (is.null(start)) start <- dates[min((if (window_type == "rolling") window else min_window) + 1L, length(dates))]
  t_idx <- which(dates >= .ismi_as_month(start, fn))
  r <- ismi_benchmarks(matrix(as.numeric(pi)), t_idx, window, window_type, min_window, benchmark, p, p_max, NULL,
                       max(5L, k, m), NULL, threads)
  mm <- ismi_momentum(r, k, rule, m, min_size)
  data.table::data.table(date = dates, ISMI_agg = ifelse(mm$avail[, 1L], mm$pos[, 1L] - mm$neg[, 1L], NA_real_),
                         rho = r$rho[, 1L], alpha = r$alpha[, 1L])
}

.ismi_describe <- function(s) {
  bm <- switch(s$benchmark,
               ar = sprintf("AR(%d)", s$p),
               ar_bic = sprintf("AR(BIC, max %d)", s$p_max),
               mean = "window-mean",
               trend = "linear-trend",
               user = "user-forecast")
  win <- if (s$window_type == "rolling") {
    sprintf("%d-%s rolling window", s$window, s$freq)
  } else {
    sprintf("expanding window (at least %d %ss)", s$min_window, s$freq)
  }
  run <- if (s$rule == "consecutive") sprintf("runs of k = %d", s$k) else sprintf("%d of the last %d", s$k, s$m)
  if (s$min_size > 0) run <- paste0(run, sprintf(" beyond %.2g s.d.", s$min_size))
  list(benchmark = bm, window = win, run = run)
}

#' @rdname ismi
#' @param x an \code{"ismi"} object.
#' @param ... ignored.
#' @export
print.ismi <- function(x, ...) {
  d <- x$data[!is.na(x$data$ISMI)]
  s <- x$settings
  ds <- .ismi_describe(s)
  cat("Inflation Shock Momentum Index\n")
  cat(sprintf("  %d categories, %s benchmark, %s, %s, %s weights\n", length(x$categories), ds$benchmark, ds$window,
              ds$run, s$weight_type))
  if (nrow(d)) {
    cat(sprintf("  %s to %s (%d %ss)\n", .ismi_fmt(min(d$date), s$freq), .ismi_fmt(max(d$date), s$freq), nrow(d), s$freq))
    keep <- x$dates >= s$start
    av <- x$mom$avail[keep, , drop = FALSE]
    cat(sprintf("  Share of category-%ss in positive / negative runs: %.3f / %.3f\n", s$freq,
                mean(x$mom$pos[keep, , drop = FALSE][av]), mean(x$mom$neg[keep, , drop = FALSE][av])))
    l <- d[nrow(d)]
    cat(sprintf("  Latest (%s): S+ = %.3f, S- = %.3f, ISMI = %.3f\n", .ismi_fmt(l$date, s$freq), l$S_pos, l$S_neg, l$ISMI))
  }
  invisible(x)
}

#' @rdname ismi
#' @param object an \code{"ismi"} object.
#' @export
summary.ismi <- function(object, ...) {
  d <- object$data[!is.na(object$data$ISMI)]
  data.table::data.table(statistic = c("periods", "mean", "sd", "min", "max", "share > 0", "autocorrelation (1)"),
                         S_pos = c(nrow(d), mean(d$S_pos), stats::sd(d$S_pos), min(d$S_pos), max(d$S_pos), NA,
                                   .ismi_acf1(d$S_pos)),
                         S_neg = c(nrow(d), mean(d$S_neg), stats::sd(d$S_neg), min(d$S_neg), max(d$S_neg), NA,
                                   .ismi_acf1(d$S_neg)),
                         ISMI = c(nrow(d), mean(d$ISMI), stats::sd(d$ISMI), min(d$ISMI), max(d$ISMI), mean(d$ISMI > 0),
                                  .ismi_acf1(d$ISMI)))
}

.ismi_acf1 <- function(x) if (length(x) > 2L) stats::cor(x[-1L], x[-length(x)]) else NA_real_

#' @rdname ismi
#' @param row.names,optional ignored.
#' @export
as.data.frame.ismi <- function(x, row.names = NULL, optional = FALSE, ...) as.data.frame(x$data)
