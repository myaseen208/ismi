# Evaluate an inflation momentum index in one call

Runs the tests of the paper for any country, target and set of controls:

- in-sample forecast regressions (Table 1,
  [`ismi_insample`](https://myaseen208.com/ismi/reference/ismi_insample.md)):
  year-over-year inflation one, two and three years ahead on current
  inflation and the index (or its two shares), with and without the
  controls, Newey-West errors with \\h - 1\\ lags, each horizon on a
  common sample;

- local projections of the price level on index surprises (Figure 2,
  [`ismi_lp_price`](https://myaseen208.com/ismi/reference/ismi_lp_price.md));

- out-of-sample OLS and ridge comparisons (Tables 2-3,
  [`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)),
  and on request the adaptive lasso extension (`"alasso"`).

The bootstrap checks of the paper are separate functions, because they
take longer:
[`ismi_block_bootstrap`](https://myaseen208.com/ismi/reference/ismi_block_bootstrap.md)
(footnote 16),
[`ismi_oos_bootstrap`](https://myaseen208.com/ismi/reference/ismi_oos_bootstrap.md)
(footnote 20) and
[`ismi_oos_average`](https://myaseen208.com/ismi/reference/ismi_oos_average.md)
(Table A7). Defaults scale with the frequency (\\m\\ periods per year):
horizons \\m, 2m, 3m\\, local projections to five years with \\m\\ lags,
out-of-sample horizons from one to three years, initial windows of 10,
15 and 20 years, and ridge validation from five years.

## Usage

``` r
ismi_evaluate(
  x,
  data,
  price,
  controls,
  target = "infl_yoy",
  oos_controls = controls,
  horizons = NULL,
  lp_horizons = NULL,
  lp_lags = NULL,
  oos_horizons = NULL,
  oos_lags = NULL,
  oos_init = NULL,
  oos_start = NULL,
  ridge_n_val = NULL,
  parts = c("insample", "lp", "ols", "ridge", "alasso"),
  start = NULL,
  end = NULL
)

# S3 method for class 'ismi_eval'
print(x, ...)
```

## Arguments

- x:

  an `"ismi"` object, or a data frame with `date`, `S_pos`, `S_neg`,
  `ISMI`.

- data:

  a data frame with `date`, the price level `price` and the controls
  (for example from
  [`ismi_make_controls`](https://myaseen208.com/ismi/reference/ismi_make_controls.md)).

- price:

  the column of the aggregate price level.

- controls:

  the controls (current values; lags are added where a test needs them).

- target:

  the column of year-over-year inflation; created from `price` when
  `data` lacks it.

- oos_controls:

  the controls of the out-of-sample tests (the paper drops the recession
  indicator).

- horizons:

  the in-sample horizons.

- lp_horizons, lp_lags:

  the local projection horizons and lags.

- oos_horizons, oos_lags, oos_init, oos_start:

  the out-of-sample settings (see
  [`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)).

- ridge_n_val:

  the minimum estimation pairs for ridge validation forecasts (60 months
  in the paper; lower it for short samples).

- parts:

  the tests to run: any of `"insample"`, `"lp"`, `"ols"`, `"ridge"` and
  `"alasso"` (ridge and adaptive lasso are the slowest; adaptive lasso
  is not run by default).

- start, end:

  the sample of the in-sample tests.

- ...:

  ignored.

## Value

An object of class `"ismi_eval"`: `insample` (`fits` and `table`), `lp`,
`oos`, `data` and `settings`.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
ev <-
  ismi_evaluate(
      x            = x
    , data         = sim$macro
    , price        = "p"
    , controls     = c("unrate", "oil")
    , target       = "pi12"
    , oos_controls = c("unrate", "oil")
    , horizons     = c(12, 24)
    , lp_horizons  = 0:24
    , lp_lags      = 12
    , oos_horizons = 12
    , oos_lags     = 0
    , oos_init     = 60
    , oos_start    = NULL
    , ridge_n_val  = 60
    , parts        = c("insample", "lp", "ols")
    , start        = NULL
    , end          = NULL
    )
ev
#> Evaluation of the index: pi12 
#> 
#> In-sample regressions (Newey-West standard errors in parentheses; ** p < 0.05, * p < 0.10)
#>                      (1)      (2)     (3)     (4)      (5)     (6)     (7)
#>  Inflation (y/y) 0.448**   0.249*  0.249* 0.324**    0.083   0.083  -0.001
#>                  (0.127)  (0.133) (0.133) (0.165)  (0.165) (0.165) (0.166)
#>               S+          2.939**                  2.989**                
#>                           (1.268)                  (1.252)                
#>               S-         -2.636**                 -3.024**                
#>                           (1.092)                  (1.099)                
#>             ISMI                  2.783**                  3.007**        
#>                                   (1.005)                  (0.980)        
#>                N     228      228     228     228      228     228     216
#>               R2   0.217    0.298   0.297   0.246    0.338   0.338   0.000
#>      Adjusted R2   0.213    0.288   0.291   0.236    0.323   0.326  -0.005
#>         Controls      No       No      No     Yes      Yes     Yes      No
#>          Horizon     12m      12m     12m     12m      12m     12m     24m
#>      (8)     (9)    (10)     (11)    (12)
#>   -0.108  -0.097  -0.244  -0.407*  -0.380
#>  (0.215) (0.218) (0.199)  (0.225) (0.232)
#>   -0.435                   -0.414        
#>  (1.249)                  (1.235)        
#>  -3.081*                 -3.822**        
#>  (1.760)                  (1.766)        
#>            1.319                    1.668
#>          (1.186)                  (1.179)
#>      216     216     216      216     216
#>    0.041   0.019   0.123    0.184   0.152
#>    0.027   0.010   0.111    0.164   0.136
#>       No      No     Yes      Yes     Yes
#>      24m     24m     24m      24m     24m
#> 
#> Price-level response to a one-standard-deviation surprise (percent)
#> Key: <var>
#>       var   h = 0 h = 12 h = 24
#>    <char>   <num>  <num>  <num>
#> 1:   ISMI  0.0448  0.422  0.472
#> 2:  S_neg -0.0296 -0.138 -0.393
#> 3:  S_pos  0.0305  0.328  0.197
#> 
#> Out-of-sample OLS: the index lowers the RMSFE in 1 of 1 comparisons
```
