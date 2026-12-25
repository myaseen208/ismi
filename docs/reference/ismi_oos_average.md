# Average RMSFE change across lag orders with delta-method tests (Table A7)

Table A7 of Lansing and Shapiro (2026) summarises the out-of-sample
gains of small ridge models (a constant, 12-month inflation and its
lags, and the index with the same lags; Panel B adds core inflation)
over lag orders. For each horizon, with \\K\\ lag orders and mean
squared forecast errors \\m\_{1k}\\ of the model and \\m\_{0k}\\ of its
comparison, \$\$A =
\frac{100}{K}\sum\_{k=1}^{K}\Bigl(\sqrt{m\_{1k}/m\_{0k}} - 1\Bigr),\$\$
the average percentage change in RMSFE. All lag orders are evaluated on
the same forecast dates. Its standard error comes from the delta method:
the \\2K\\ squared-error series have a Bartlett long-run covariance
\\\hat\Omega\\ with \\h - 1\\ lags, and \\\mathrm{se}(A) =
\sqrt{g^\top\hat\Omega g/n}\\ with gradient \\\partial A/\partial
m\_{1k} = \frac{50}{K}(m\_{1k}m\_{0k})^{-1/2}\\ and \\\partial
A/\partial m\_{0k} = -\frac{50}{K}m\_{1k}^{1/2}m\_{0k}^{-3/2}\\. The
test of \\A = 0\\ is two-sided and normal.

The three columns of the table are `what = "vs_without"` (adding the
index), `"without_vs_rw"` (the model without the index against the
random walk) and `"vs_rw"` (the model with the index against the random
walk). The paper's settings are ridge, lag orders 1 to 3, a 15-year
initial window, estimation from January 1970 and horizons of 12 to 36
months. `method = "alasso"` uses the adaptive lasso extension
([`ismi_alasso_paths`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md)).

## Usage

``` r
ismi_oos_average(
  data,
  target = "pi12",
  base_vars,
  add_var = "ISMI",
  horizons = 12,
  lags = 1:3,
  n_init = 180,
  start = NULL,
  method = c("ridge", "ols", "alasso"),
  what = c("vs_without", "without_vs_rw", "vs_rw"),
  grid = 10^seq(-4, 4, length.out = 25),
  n_val = 60L,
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

  the lag orders averaged.

- n_init:

  one initial estimation window.

- start:

  the first estimation date (default the first complete row).

- method:

  `"ridge"`, `"ols"` or `"alasso"`.

- what:

  `"vs_without"` (with against without the index), `"vs_rw"` (with the
  index against the random walk) or `"without_vs_rw"` (without the index
  against the random walk); several give one row each.

- grid, n_val:

  see
  [`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md).

- alasso:

  settings of
  [`ismi_alasso_paths`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md):
  a list with any of `n_lambda`, `lambda_min_ratio`, `gamma`,
  `ridge_first`.

## Value

A `data.table`, one row per horizon and comparison: `method`, `what`,
`n_init`, `h`, `lags`, `n` (common forecast dates), `avg` (percent),
`se`, `z`, `p`, and `change_k` for each lag order \\k\\.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
ismi_oos_average(
    data      = D
  , target    = "pi12"
  , base_vars = c("pi12", "unrate")
  , add_var   = "ISMI"
  , horizons  = c(12, 24)
  , lags      = 1:3
  , n_init    = 120
  , start     = "1969-01-01"
  , method    = c("ridge", "ols", "alasso")[2]
  , what      = c("vs_without", "without_vs_rw", "vs_rw")
  )
#>    method          what n_init     h   lags     n       avg         se        z
#>    <char>        <char>  <int> <int> <char> <int>     <num>      <num>    <num>
#> 1:    ols    vs_without    120    12    1-3    97  1.863635  3.3910049 0.549582
#> 2:    ols without_vs_rw    120    12    1-3    97 15.637469 13.4903949 1.159156
#> 3:    ols         vs_rw    120    12    1-3    97 17.803548 16.3942147 1.085965
#> 4:    ols    vs_without    120    24    1-3    73  1.894636  0.6834524 2.772154
#> 5:    ols without_vs_rw    120    24    1-3    73 52.928537 14.5668678 3.633488
#> 6:    ols         vs_rw    120    24    1-3    73 55.823160 14.2758812 3.910313
#>               p   change_1  change_2  change_3
#>           <num>      <num>     <num>     <num>
#> 1: 0.5826060951 -0.5855342  1.963754  4.212686
#> 2: 0.2463926886 14.9253586 15.687044 16.300005
#> 3: 0.2774943519 14.2524314 17.958853 21.199359
#> 4: 0.0055686653  0.6969586  1.874661  3.112287
#> 5: 0.0002796156 53.3376377 52.812610 52.635364
#> 6: 0.0000921767 54.4063376 55.677328 57.385815
```
