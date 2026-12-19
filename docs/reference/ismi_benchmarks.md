# Benchmark models for the category inflation rates

The benchmark defines a "shock": the residual of category inflation from
what the benchmark expected. Every model is estimated on the rolling or
expanding window of
[`ismi_rolling`](https://myaseen208.com/ismi/reference/ismi_rolling.md),
with data up to \\t\\ only:

- `"ar"`: an AR(\\p\\) with a constant (the paper: \\p = 1\\).

- `"ar_bic"`: an AR(\\q\\) with \\q \in \\0, \dots, p\_{\max}\\\\ chosen
  in every window by the Bayesian information criterion on a common
  sample of outcomes (the last \\W - p\_{\max}\\), \$\$\mathrm{BIC}(q) =
  n \log(\mathrm{RSS}\_q / n) + (q + 1 + d)\log n,\$\$ with \\d\\ common
  regressors.

- `"mean"`: the window mean (\\p = 0\\).

- `"trend"`: a constant and a linear time trend.

- `"user"`: your own forecasts \\E\_{t-1}\pi\_{i,t}\\ (from a survey or
  another model), residuals \\\hat\varepsilon\_{i,t} = \pi\_{i,t} -
  E\_{t-1}\pi\_{i,t}\\; the window then only sets the sample for
  \\\hat\alpha\\ and \\\hat\sigma\\.

## Usage

``` r
ismi_benchmarks(
  pi,
  t_idx = seq_len(nrow(pi)),
  window = 120L,
  window_type = c("rolling", "expanding"),
  min_window = 36L,
  benchmark = c("ar", "ar_bic", "mean", "trend", "user"),
  p = 1L,
  p_max = 4L,
  expected = NULL,
  K = 5L,
  xreg = NULL,
  threads = getOption("ismi.threads", 2L)
)
```

## Arguments

- pi:

  a \\T \times N\\ matrix of inflation (see
  [`ismi_inflation`](https://myaseen208.com/ismi/reference/ismi_inflation.md)).

- t_idx:

  the rows of the window ends (default all rows).

- window:

  the rolling window \\W\\ in periods (default 120).

- window_type:

  `"rolling"` or `"expanding"`.

- min_window:

  the minimum expanding window \\W_0\\ (default 36).

- benchmark:

  `"ar"`, `"ar_bic"`, `"mean"`, `"trend"` or `"user"`.

- p:

  the autoregressive order (1 in the baseline; 3 and 12 in the
  robustness checks; 0 for the window mean).

- p_max:

  the largest order for `"ar_bic"` (default 4).

- expected:

  for `"user"`: a \\T \times N\\ matrix, `expected[t, i]` the forecast
  of `pi[t, i]` made with data up to \\t - 1\\.

- K:

  the number of trailing residuals kept (at least the run length;
  default 5).

- xreg:

  optional \\T \times q\\ matrix of common regressors.

- threads:

  number of threads (default `getOption("ismi.threads", 2)`).

## Value

An `"ismi_roll"` list as from
[`ismi_rolling`](https://myaseen208.com/ismi/reference/ismi_rolling.md);
`order` holds the AR order used.

## Examples

``` r
set.seed(2)
pi <- apply(matrix(stats::rnorm(240 * 3), 240, 3), 2, stats::filter, 0.5, "recursive")
r <-
  ismi_benchmarks(
      pi          = pi
    , t_idx       = 121:240
    , window      = 120
    , window_type = c("rolling", "expanding")[1]
    , min_window  = 36
    , benchmark   = c("ar", "ar_bic", "mean", "trend", "user")[2]
    , p           = 1
    , p_max       = 4
    , expected    = NULL
    , K           = 5
    , xreg        = NULL
    , threads     = 1
    )
table(r$order[121:240, ])
#> 
#>   1 
#> 360 
```
