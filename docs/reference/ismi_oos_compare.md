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
  and the same against the random walk (Panel B).

Each comparison has a Diebold-Mariano p value
([`ismi_dm_test`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md)).
For one horizon and lag order, the forecasts of all initial windows come
from one pass (the windows differ only in the first forecast date), so
the comparisons of a column use the same forecasts. A specification with
at least as many parameters as the initial window is skipped.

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
  n_val = 60L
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

  `"ols"`, `"ridge"` or both.

- grid, n_val:

  see
  [`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md).

## Value

A `data.table`: `method`, `n_init`, `lags`, `h`, `first` (first forecast
date), `n` (forecasts), `stat` (OLS ratio or ridge percentage change),
`p`, and for ridge `stat_rw`, `p_rw` (against the random walk).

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
    , method    = c("ols", "ridge")
    , grid      = 10^seq(-4, 4, length.out = 25)
    , n_val     = 60
    )
o
#>    method n_init  lags     h      first     n        stat          p   stat_rw
#>    <char>  <int> <int> <int>     <Date> <int>       <num>      <num>     <num>
#> 1:    ols     60     0    12 1974-12-01   157  0.93597769 0.04428052        NA
#> 2:  ridge     60     0    12 1974-12-01   157  1.86710828 0.31226038  9.692948
#> 3:    ols    120     0    12 1979-12-01    97  0.95582376 0.28508810        NA
#> 4:  ridge    120     0    12 1979-12-01    97  2.72950332 0.27095655 15.198560
#> 5:    ols     60     0    24 1975-12-01   133  0.98479213 0.14907791        NA
#> 6:  ridge     60     0    24 1975-12-01   133 -0.46698750 0.56090635 37.924367
#> 7:    ols    120     0    24 1980-12-01    73  0.98989136 0.37474031        NA
#> 8:  ridge    120     0    24 1980-12-01    73  0.05591171 0.95005842 49.032791
#>          p_rw
#>         <num>
#> 1:         NA
#> 2: 0.23259356
#> 3:         NA
#> 4: 0.18383501
#> 5:         NA
#> 6: 0.08903079
#> 7:         NA
#> 8: 0.05025497
```
