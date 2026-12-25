# Out-of-sample comparison with and without a predictor (Tables 2 and 3)

Expanding-window forecasts of `target` \\h\\ periods ahead from the
baseline predictors `base_vars` (current values and `L` lags), with and
without `add_var` (and its lags), for every horizon in `horizons`, lag
order in `lags` and initial window in `n_init`:

- `"ols"` (Table 2): the ratio
  \\\mathrm{RMSFE}\_{\mathrm{with}}/\mathrm{RMSFE}\_{\mathrm{without}}\\
  ([`ismi_oos_ols`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md));

- `"ridge"` (Table 3): the percentage change
  \\100(\mathrm{RMSFE}\_{\mathrm{with}} /
  \mathrm{RMSFE}\_{\mathrm{without}} - 1)\\ of ridge forecasts with a
  recursively chosen penalty
  ([`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)),
  and the same against the random walk (Panel B);

- `"alasso"` (an extension, not in the paper): the same percentage
  changes for adaptive lasso forecasts
  ([`ismi_alasso_paths`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md)),
  with `sel`, the share of forecast dates at which the chosen model
  keeps the index.

Each comparison has a Diebold-Mariano p value
([`ismi_dm_test`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md)),
as in the paper, and a Giacomini-White p value
([`ismi_gw_test`](https://myaseen208.com/ismi/reference/ismi_gw_test.md);
an extension). For one horizon and lag order, the forecasts of all
initial windows come from one pass (the windows differ only in the first
forecast date), so the comparisons of a column use the same forecasts. A
specification with at least as many parameters as the initial window is
skipped.

## Usage

``` r
ismi_oos_compare(
  data,
  target = "pi12",
  base_vars,
  add_var = "ISMI",
  horizons = 12,
  lags = 0,
  n_init = 120,
  start = NULL,
  method = c("ols", "ridge"),
  grid = 10^seq(-4, 4, length.out = 25),
  n_val = 60L,
  gw = c("conditional", "unconditional"),
  alasso = list()
)
```

## Arguments

- data:

  a data frame with `date`, `target`, `base_vars` and `add_var`, in time
  order.

- target:

  the variable forecast (for example 12-month inflation).

- base_vars:

  the baseline predictors (usually including `target`).

- add_var:

  the predictor tested (default `"ISMI"`).

- horizons:

  the forecast horizons in periods.

- lags:

  the lag orders of all predictors.

- n_init:

  the initial estimation windows in periods.

- start:

  the first estimation date (default the first complete row).

- method:

  any of `"ols"`, `"ridge"` and `"alasso"`.

- grid, n_val:

  see
  [`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md).

- gw:

  the Giacomini-White test: `"conditional"` or `"unconditional"`.

- alasso:

  settings of
  [`ismi_alasso_paths`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md):
  a list with any of `n_lambda`, `lambda_min_ratio`, `gamma`,
  `ridge_first`.

## Value

A `data.table`: `method`, `n_init`, `lags`, `h`, `first` (first forecast
date), `n` (forecasts), `stat` (OLS ratio or ridge and adaptive lasso
percentage change), `p` (Diebold-Mariano), `p_gw` (Giacomini-White), for
ridge and adaptive lasso `stat_rw`, `p_rw`, `p_gw_rw` (against the
random walk), and for adaptive lasso `sel`.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
o <-
  ismi_oos_compare(
      data      = D
    , target    = "pi12"
    , base_vars = c("pi12", "unrate")
    , add_var   = "ISMI"
    , horizons  = c(12, 24)
    , lags      = 0
    , n_init    = c(60, 120)
    , start     = "1969-01-01"
    , method    = c("ols", "ridge", "alasso")
    , grid      = 10^seq(-4, 4, length.out = 25)
    , n_val     = 60
    , gw        = c("conditional", "unconditional")[1]
    , alasso    = list(n_lambda = 25, gamma = 1)
    )
o
#>     method n_init  lags     h      first     n        stat          p
#>     <char>  <int> <int> <int>     <Date> <int>       <num>      <num>
#>  1:    ols     60     0    12 1974-12-01   157  0.93597769 0.04428052
#>  2:  ridge     60     0    12 1974-12-01   157  1.86710828 0.31226038
#>  3: alasso     60     0    12 1974-12-01   157 -0.12938356 0.93731771
#>  4:    ols    120     0    12 1979-12-01    97  0.95582376 0.28508810
#>  5:  ridge    120     0    12 1979-12-01    97  2.72950332 0.27095655
#>  6: alasso    120     0    12 1979-12-01    97  1.18423739 0.48257087
#>  7:    ols     60     0    24 1975-12-01   133  0.98479213 0.14907791
#>  8:  ridge     60     0    24 1975-12-01   133 -0.46698750 0.56090635
#>  9: alasso     60     0    24 1975-12-01   133 -0.67027983 0.34813420
#> 10:    ols    120     0    24 1980-12-01    73  0.98989136 0.37474031
#> 11:  ridge    120     0    24 1980-12-01    73  0.05591171 0.95005842
#> 12: alasso    120     0    24 1980-12-01    73  0.27116629 0.55120143
#>            p_gw    stat_rw       p_rw   p_gw_rw        sel
#>           <num>      <num>      <num>     <num>      <num>
#>  1: 0.006984113         NA         NA        NA         NA
#>  2: 0.582963206  9.6929482 0.23259356 0.4799228         NA
#>  3: 0.113265751 -1.4356138 0.78897106 0.9352938 0.03821656
#>  4: 0.066715427         NA         NA        NA         NA
#>  5: 0.524940393 15.1985601 0.18383501 0.4022388         NA
#>  6: 0.056206822  0.1343719 0.98616034 0.8526512 0.06185567
#>  7: 0.061998382         NA         NA        NA         NA
#>  8: 0.717792164 37.9243670 0.08903079 0.1884628         NA
#>  9: 0.387479331  1.8942829 0.76535071 0.3541528 0.31578947
#> 10: 0.002829434         NA         NA        NA         NA
#> 11: 0.828354528 49.0327910 0.05025497 0.1311447         NA
#> 12:          NA -2.4916034 0.75770405 0.2628374 0.13698630
```
