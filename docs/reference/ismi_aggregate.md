# The momentum indicator of one aggregate series

The same benchmark and run rule applied to one aggregate inflation
series give \\M^+\_t - M^-\_t \in \\-1, 0, 1\\\\ (Figure A5 of the
paper), together with the persistence \\\hat\rho_t\\ and residual
persistence \\\hat\alpha_t\\ of the aggregate (Figure A1, Table A5).

## Usage

``` r
ismi_aggregate(
  pi,
  dates,
  window = NULL,
  p = 1L,
  k = 3L,
  start = NULL,
  threads = 1L,
  freq = NULL,
  window_type = c("rolling", "expanding"),
  min_window = NULL,
  benchmark = c("ar", "ar_bic", "mean", "trend"),
  p_max = 4L,
  rule = c("consecutive", "k_of_m"),
  m = k,
  min_size = 0
)
```

## Arguments

- pi:

  aggregate inflation (a vector, annualized percent).

- dates:

  the periods.

- window, p, k, start, threads, freq, window_type, min_window,
  benchmark, p_max, rule, m, min_size:

  see [`ismi`](https://myaseen208.com/ismi/reference/ismi.md).

## Value

A `data.table`: `date`, `ISMI_agg`, `rho`, `alpha`.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
a <-
  ismi_aggregate(
      pi          = sim$macro$pi1
    , dates       = sim$dates
    , window      = 120
    , p           = 1
    , k           = 3
    , start       = NULL
    , threads     = 1
    , freq        = "month"
    , window_type = "rolling"
    , min_window  = 36
    , benchmark   = "ar"
    , p_max       = 4
    , rule        = "consecutive"
    , m           = 3
    , min_size    = 0
    )
table(a$ISMI_agg)
#> 
#>  -1   0   1 
#>  27 138  15 
```
