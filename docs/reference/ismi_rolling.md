# Rolling or expanding autoregressive benchmarks (equation 3)

For every category \\i\\ and every window end \\t\\, fits by least
squares \$\$\pi\_{i,s} = \mu_i +
\sum\_{l=1}^{p}\rho\_{i,l}\\\pi\_{i,s-l} + \gamma_i^\top x_s +
\varepsilon\_{i,s}, \qquad s \in \mathcal{W}\_t,\$\$ on the outcomes
\$\$\mathcal{W}\_t = \\t - W + 1 + p, \dots, t\\\\ \text{(rolling)},
\qquad \mathcal{W}\_t = \\f_i + p, \dots, t\\\\ \text{(expanding, once }
t - f_i + 1 \ge W_0),\$\$ where \\W\\ is the window counted in price
levels (\\W = 120\\: ten years of months; the first window of the paper
uses outcomes from March 1959 to January 1969), \\f_i\\ is the first
inflation observation of category \\i\\, \\W_0\\ the minimum expanding
window, and \\x_s\\ optional common regressors (for example lagged
aggregate inflation, footnote 9 of the paper). With \\p = 0\\ the
benchmark is the window mean. Only data up to \\t\\ enter, so there is
no look-ahead.

Kept for every \\(t, i)\\: the last \\K\\ residuals
\\\hat\varepsilon\_{i,t-j\|t}\\, \\j = 0, \dots, K - 1\\; the
persistence \\\hat\rho\_{i,t} = \sum_l \hat\rho\_{i,l}\\; the residual
persistence \\\hat\alpha\_{i,t}\\ (the slope of an AR(1) with a constant
fitted to the window's residuals, the two-step estimate of footnote 5);
the residual standard deviation \\\hat\sigma\_{i,t}\\ (denominator \\n -
1\\); and the number of outcomes \\n\\. Windows with a missing value are
skipped. The fits solve the centred normal equations by a Cholesky
factor in compiled code, in parallel over categories.

## Usage

``` r
ismi_rolling(
  pi,
  p = 1L,
  window = 120L,
  t_idx = seq_len(nrow(pi)),
  K = 5L,
  xreg = NULL,
  threads = getOption("ismi.threads", 2L),
  window_type = c("rolling", "expanding"),
  min_window = 36L
)
```

## Arguments

- pi:

  a \\T \times N\\ matrix of inflation (see
  [`ismi_inflation`](https://myaseen208.com/ismi/reference/ismi_inflation.md)).

- p:

  the autoregressive order (1 in the baseline; 3 and 12 in the
  robustness checks; 0 for the window mean).

- window:

  the rolling window \\W\\ in periods (default 120).

- t_idx:

  the rows of the window ends (default all rows).

- K:

  the number of trailing residuals kept (at least the run length;
  default 5).

- xreg:

  optional \\T \times q\\ matrix of common regressors.

- threads:

  number of threads (default `getOption("ismi.threads", 2)`).

- window_type:

  `"rolling"` or `"expanding"`.

- min_window:

  the minimum expanding window \\W_0\\ (default 36).

## Value

A list of class `"ismi_roll"`: `tail` (a \\T \times N \times K\\ array,
`tail[t, i, j]` the residual for period \\t - j + 1\\ of the window
ending in \\t\\), `rho`, `alpha`, `sd`, `n`, `order` (\\T \times N\\),
and the settings.

## Examples

``` r
set.seed(1)
pi <- matrix(stats::rnorm(300 * 3), 300, 3)
r <-
  ismi_rolling(
      pi          = pi
    , p           = 1
    , window      = 120
    , t_idx       = 121:300
    , K           = 5
    , xreg        = NULL
    , threads     = 1
    , window_type = c("rolling", "expanding")[1]
    , min_window  = 36
    )
dim(r$tail)
#> [1] 300   3   5
```
