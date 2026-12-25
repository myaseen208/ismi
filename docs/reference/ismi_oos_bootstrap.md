# Bootstrap p values for the out-of-sample OLS gains (footnote 20)

The Diebold-Mariano test is conservative for nested models: under the
null the larger model carries estimation noise, so its RMSFE ratio sits
above one. Lansing and Shapiro (2026, footnote 20) therefore also
simulate data under the model without the index and repeat the
expanding-window comparisons. This function does that with a
fixed-regressor bootstrap in the spirit of Clark and McCracken (2012):

1.  fit the model without the index, \\\pi\_{s+h} = c + \beta^\top
    Z\_{0,s} + e_s\\, by least squares on the whole sample;

2.  draw new outcomes \\\pi^\*\_{s+h} = \hat c + \hat\beta^\top
    Z\_{0,s} + e^\*\_s\\, the residuals \\e^\*\\ resampled in moving
    blocks (of length `block`, at least \\h\\, so the overlap of
    \\h\\-step errors is kept), predictors held fixed;

3.  recompute the expanding-window forecasts with and without the index
    ([`ismi_oos_ols`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md))
    and their RMSFE ratio, for every initial window. All draws share the
    predictors, so the compiled routine fits them in one pass per model
    (one factorization per date for all \\B\\ outcome series).

The p value is the share of bootstrap ratios at or below the observed
one, \\(1 + \\\\r^\* \le r\\)/(B + 1)\\: one-sided, against the index
improving the forecasts.

## Usage

``` r
ismi_oos_bootstrap(
  data,
  target = "pi12",
  base_vars,
  add_var = "ISMI",
  horizons = 12,
  lags = 0,
  n_init = 120,
  start = NULL,
  B = 499L,
  block = NULL,
  seed = NULL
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

- B:

  the number of bootstrap samples.

- block:

  the block length (default \\\max(h, 12)\\).

- seed:

  an optional random seed.

## Value

A `data.table`: `n_init`, `lags`, `h`, `n`, `stat` (RMSFE ratio),
`p_dm`, `p_boot`, `B`, `block`.

## References

Clark, T. E. and McCracken, M. W. (2012). Reality checks and comparisons
of nested predictive models. *Journal of Business and Economic
Statistics*, 30(1), 53-66.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
ismi_oos_bootstrap(
    data      = D
  , target    = "pi12"
  , base_vars = c("pi12", "unrate")
  , add_var   = "ISMI"
  , horizons  = 12
  , lags      = 0
  , n_init    = 120
  , start     = "1969-01-01"
  , B         = 19
  , block     = NULL
  , seed      = 1
  )
#>    n_init  lags     h     n      stat      p_dm p_boot     B block
#>     <int> <int> <int> <int>     <num>     <num>  <num> <int> <int>
#> 1:    120     0    12    97 0.9558238 0.2850881    0.1    19    12
```
