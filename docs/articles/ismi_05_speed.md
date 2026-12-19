# Speed and accuracy of the computations

\\\newcommand{\E}{\operatorname{E}}
\newcommand{\Var}{\operatorname{Var}}
\newcommand{\Cov}{\operatorname{Cov}}
\newcommand{\Corr}{\operatorname{Corr}}
\newcommand{\ISMI}{\operatorname{ISMI}} \newcommand{\one}{\mathbf 1}
\newcommand{\RMSFE}{\operatorname{RMSFE}}
\newcommand{\diag}{\operatorname{diag}}
\newcommand{\epsh}{\hat\varepsilon} \newcommand{\R}{\mathbb R}\\

## 1 What is computed and how

| Step | Direct approach | In the package |
|----|----|----|
| Rolling or expanding benchmarks | [`lm()`](https://rdrr.io/r/stats/lm.html) for every category and period: \\N\\T\\ fits | compiled code: centred normal equations and a Cholesky solve per window, categories in parallel (OpenMP) |
| BIC-selected order | \\p\_{\max} + 1\\ fits per window | the same compiled fits on a common sample, compared by their residual sums of squares |
| Forecasts of your own | residuals and window statistics by loops | running sums over the window |
| Other run rules and weightings | refit | from the stored last \\K\\ residuals, no refit |
| Newey-West and HC1 errors | the sandwich package on an `lm` object | direct sums on the residuals |
| Expanding-window least squares | one fit per forecast date | cross products updated by one row per month |
| Ridge paths | one solve per date and penalty | one eigendecomposition per date for all 25 penalties, from running moments |

## 2 The rolling benchmarks

Compare the compiled rolling fits with
[`lm()`](https://rdrr.io/r/stats/lm.html) on a panel of 30 categories
over 300 months:

``` r
sim <-
  ismi_simulate(
      n_months     = 300
    , n_categories = 30
    , start        = "1959-01-01"
    , phi          = 0.985
    , sd_g         = 0.25
    , basket       = FALSE
    , base_period  = NULL
    , seed         = 1
    )
pi <- ismi_inflation(sim$prices)
t_idx <- 121:300
by_lm <- function(pi, t_idx, window = 120, p = 1) {
  out <- array(NA_real_, c(nrow(pi), ncol(pi), 3))
  for (t in t_idx) {
    rows <- (t - window + 1 + p):t
    for (i in seq_len(ncol(pi))) {
      y <- pi[rows, i]
      x <- pi[rows - 1, i]
      e <- stats::resid(stats::lm(y ~ x))
      out[t, i, ] <- rev(utils::tail(e, 3))
    }
  }
  out
}
t_lm <- system.time(a <- by_lm(pi, t_idx))[["elapsed"]]
t_cpp <- system.time(r <-
  ismi_rolling(
      pi      = pi
    , p       = 1
    , window  = 120
    , t_idx   = t_idx
    , K       = 3
    , xreg    = NULL
    , threads = 2
    ))[["elapsed"]]
c(lm_seconds = t_lm, package_seconds = t_cpp,
  max_abs_difference = max(abs(a[t_idx, , ] - r$tail[t_idx, , ])))
          lm_seconds    package_seconds max_abs_difference 
        1.865000e+00       6.000000e-03       1.509903e-14
```

The residuals agree to rounding error.

## 3 At the scale of the paper

The US panel of the paper: 813 months and 120 categories.

``` r
system.time(xb <-
  ismi(
      prices = ismi_us_pce
    , start  = "1969-01-01"
    ))
     user  system elapsed 
    0.181   0.010   0.129
system.time(
  ismi(
      prices    = ismi_us_pce
    , benchmark = "ar_bic"
    , p_max     = 4
    , start     = "1969-01-01"
    ))
     user  system elapsed 
    1.083   0.027   0.806
system.time(
  ismi(
      prices      = ismi_us_pce
    , window_type = "expanding"
    , start       = "1969-01-01"
    ))
     user  system elapsed 
    0.345   0.000   0.180
system.time(for (k in 2:5) ismi_variant(xb, k = k))
     user  system elapsed 
     0.03    0.00    0.03
```

For comparison, a direct implementation in R (one
[`.lm.fit()`](https://rdrr.io/r/stats/lmfit.html) per category and
window, the residuals and window statistics in R loops) took the
following on the machine used to build this vignette, with the same
results (the index identical; residuals, persistence and standard
deviations within \\10^{-13}\\; out-of-sample forecasts within
\\10^{-6}\\ of each other):

| Computation (US panel) | Direct R | Package | Speed-up |
|----|---:|---:|---:|
| [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md), AR(1), rolling window | 3.21 s | 0.06 s | about 50 times |
| [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md), AR order by BIC (up to 4) | 7.83 s | 0.55 s | about 14 times |
| [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md), expanding window | 6.12 s | 0.16 s | about 40 times |
| ridge paths, \\h = 36\\, \\L = 12\\ (157 predictors) | 14.2 s | 2.9 s | about 5 times |
| expanding-window OLS, same design | 2.2 s | 0.8 s | about 3 times |

The whole evaluation of the paper
([`ismi_evaluate()`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)
with in-sample regressions, local projections and the 70 OLS and 70
ridge comparisons) takes under a minute.

## 4 Standard errors

The package’s Newey-West errors (Bartlett weights, \\L\\ lags, no
prewhitening, no small-sample factor) match the sandwich package:

``` r
D <- merge(ismi_us_macro, xb$data, by = "date")
D[, y := ismi_shift(pi12, -12)]
f <-
  ismi_ols(
      data = D
    , y    = "y"
    , x    = c("pi12", "ISMI", "unrate")
    , se   = c("nw", "hc1", "iid")[1]
    , lag  = 11
    )
if (requireNamespace("sandwich", quietly = TRUE)) {
  m <- stats::lm(y ~ pi12 + ISMI + unrate, data = D)
  s <- sqrt(diag(sandwich::NeweyWest(m, lag = 11, prewhite = FALSE, adjust = FALSE)))
  print(cbind(package = f$coef$se, sandwich = unname(s)))
}
          package   sandwich
  [1,] 0.50158895 0.50158895
  [2,] 0.09610056 0.09610056
  [3,] 0.70769095 0.70769095
  [4,] 0.08823291 0.08823291
```

## 5 Ridge regression

The ridge forecasts from the eigendecomposition agree with a direct
solve of the penalized normal equations at every penalty, and the last
column (an infinite penalty) is the random walk. One date, checked by
hand:

``` r
Z <- ismi_oos_design(D, c("pi12", "unrate", "ISMI"), 0)
s0 <- which(D$date == as.Date("1969-01-01"))
rp <-
  ismi_ridge_paths(
      data   = D
    , Z      = Z
    , h      = 12
    , s0     = s0
    , t_last = nrow(D) - 12
    , grid   = 10^seq(-4, 4, length.out = 25)
    , n_val  = 60
    , target = "pi12"
    )
k <- 100
u <- rp$u[k]
est <- s0:(u - 12)
est <- est[stats::complete.cases(Z[est, ]) & !is.na(D$pi12[est + 12])]
yv <- D$pi12[est + 12] - D$pi12[est]
mu <- colMeans(Z[est, ])
sdv <- apply(Z[est, ], 2, stats::sd)
W <- cbind(1, sweep(sweep(Z[est, ], 2, mu), 2, sdv, "/"))
wu <- c(1, (Z[u, ] - mu) / sdv)
lam <- utils::head(rp$grid, -1)
direct <- vapply(lam, function(l)
  D$pi12[u] + sum(wu * solve(crossprod(W) + length(est) * l * diag(ncol(W)), crossprod(W, yv))), 0)
max(abs(direct - rp$F[k, seq_along(lam)]))
  [1] 1.44329e-13
rp$F[k, length(rp$grid)] == D$pi12[u]
  [1] TRUE
```
