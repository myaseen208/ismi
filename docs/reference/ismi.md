# The Inflation Shock Momentum Index

Builds the index of Lansing and Shapiro (2026) from a panel of category
price indices and weights, for any country, monthly or quarterly:
\$\$\mathrm{ISMI}\_t = \sum\_{i=1}^N \omega\_{i,t}\\\bigl(M^{+}\_{i,t} -
M^{-}\_{i,t}\bigr).\$\$ The steps are category inflation
([`ismi_inflation`](https://myaseen208.com/ismi/reference/ismi_inflation.md)),
the benchmark residuals
([`ismi_benchmarks`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md),
equation 3), the momentum indicators
([`ismi_momentum`](https://myaseen208.com/ismi/reference/ismi_momentum.md),
equations 4-5), the lagged weights
([`ismi_weights`](https://myaseen208.com/ismi/reference/ismi_weights.md))
and the shares
([`ismi_shares`](https://myaseen208.com/ismi/reference/ismi_shares.md),
equations 6-8). Every design choice is an argument; the defaults
reproduce the paper: an AR(1) benchmark on a ten-year rolling window,
runs of three same-signed residuals, weights dated \\t - 1\\.

The residuals of every window are kept (`K` of them), so
[`ismi_variant`](https://myaseen208.com/ismi/reference/ismi_variant.md)
recomputes the index for another run rule or weighting without
refitting, and
[`ismi_by_group`](https://myaseen208.com/ismi/reference/ismi_by_group.md)
gives it for groups of categories.

## Usage

``` r
ismi(
  prices,
  dates = NULL,
  weights = NULL,
  weight_type = c("expenditure", "basket", "equal", "custom"),
  freq = NULL,
  window = NULL,
  window_type = c("rolling", "expanding"),
  min_window = NULL,
  benchmark = c("ar", "ar_bic", "mean", "trend", "user"),
  p = 1L,
  p_max = 4L,
  expected = NULL,
  rule = c("consecutive", "k_of_m"),
  k = 3L,
  m = k,
  min_size = 0,
  weight_lag = 1L,
  start = NULL,
  K = NULL,
  xreg = NULL,
  threads = getOption("ismi.threads", 2L)
)

# S3 method for class 'ismi'
print(x, ...)

# S3 method for class 'ismi'
summary(object, ...)

# S3 method for class 'ismi'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- prices:

  an
  [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md),
  or a \\T \times N\\ matrix (or data frame) of category price indices
  on a regular monthly or quarterly grid.

- dates:

  the \\T\\ periods (`Date`, first day of the period); taken from the
  panel if `prices` is one.

- weights:

  expenditures or custom weights (\\T \times N\\), basket weights
  (length \\N\\), or `NULL` for equal weights; see
  [`ismi_weights`](https://myaseen208.com/ismi/reference/ismi_weights.md).
  Taken from the panel if `prices` is one.

- weight_type:

  `"expenditure"`, `"basket"`, `"equal"` or `"custom"`.

- freq:

  `"month"` or `"quarter"` (default: from the panel, or inferred from
  `dates`).

- window:

  the rolling window in periods (default ten years: 120 months or 40
  quarters).

- window_type:

  `"rolling"` or `"expanding"`.

- min_window:

  the minimum expanding window (default three years).

- benchmark, p, p_max, expected:

  the benchmark model; see
  [`ismi_benchmarks`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md).

- rule, k, m, min_size:

  the run rule; see
  [`ismi_momentum`](https://myaseen208.com/ismi/reference/ismi_momentum.md).

- weight_lag:

  the delay of the weights in periods (default 1).

- start:

  the first period of the index (default the first period with a full
  window).

- K:

  the number of trailing residuals kept (default `max(5, k, m)`).

- xreg:

  optional common regressors of the benchmark (a \\T \times q\\ matrix).

- threads:

  number of threads.

- x:

  an `"ismi"` object.

- ...:

  ignored.

- object:

  an `"ismi"` object.

- row.names, optional:

  ignored.

## Value

An object of class `"ismi"`: a list with `data` (a `data.table`: `date`,
`S_pos`, `S_neg`, `ISMI`), `roll`, `mom`, `w_lag`, `pi` (category
inflation), `dates`, `categories`, `panel` and `settings`.

## References

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock
momentum. Federal Reserve Bank of San Francisco Working Paper 2026-10.
[doi:10.24148/wp2026-10](https://doi.org/10.24148/wp2026-10)

## See also

[`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md),
[`ismi_evaluate`](https://myaseen208.com/ismi/reference/ismi_evaluate.md),
[`ismi_plot`](https://myaseen208.com/ismi/reference/ismi_plot.md),
[`ismi_app`](https://myaseen208.com/ismi/reference/ismi_app.md)

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <-
  ismi(
      prices      = sim$prices
    , dates       = sim$dates
    , weights     = sim$expenditures
    , weight_type = c("expenditure", "basket", "equal", "custom")[1]
    , freq        = "month"
    , window      = 120
    , window_type = c("rolling", "expanding")[1]
    , min_window  = 36
    , benchmark   = c("ar", "ar_bic", "mean", "trend", "user")[1]
    , p           = 1
    , p_max       = 4
    , expected    = NULL
    , rule        = c("consecutive", "k_of_m")[1]
    , k           = 3
    , m           = 3
    , min_size    = 0
    , weight_lag  = 1
    , start       = NULL
    , K           = 5
    , xreg        = NULL
    , threads     = 1
    )
x
#> Inflation Shock Momentum Index
#>   20 categories, AR(1) benchmark, 120-month rolling window, runs of k = 3, expenditure weights
#>   Jan 1969 to Dec 1983 (180 months)
#>   Share of category-months in positive / negative runs: 0.107 / 0.142
#>   Latest (Dec 1983): S+ = 0.130, S- = 0.090, ISMI = 0.040
```
