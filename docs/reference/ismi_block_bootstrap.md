# Block-weighted bootstrap of the in-sample coefficients (footnote 16)

The ISMI is a generated regressor: it comes from rolling AR fits of
every category, so the usual standard errors of the predictive
regression ignore that the index itself is estimated. Lansing and
Shapiro (2026, footnote 16) check the in-sample results with a
block-weighted bootstrap that re-estimates all category models and
reconstructs the index in each draw. Here a draw

1.  cuts the months into consecutive blocks of `block` months (with a
    random offset) and gives each block a random weight from an
    exponential distribution with mean one;

2.  refits every category's benchmark by weighted least squares with
    those weights and rebuilds the ISMI, with all other settings of `x`;

3.  runs the weighted predictive regression of \\\pi\_{t+h}\\ on current
    inflation, the index and the controls with the same weights.

From the \\B\\ draws of the index coefficient \\\hat\theta^\*\\ the
function reports the basic \\(2\hat\theta - q\_{1-\alpha/2},
2\hat\theta - q\_{\alpha/2})\\ and percentile \\(q\_{\alpha/2},
q\_{1-\alpha/2})\\ intervals. The paper uses 60-month blocks (and 120 as
a check) with controls. Each draw refits the whole index, so allow time
for large panels.

## Usage

``` r
ismi_block_bootstrap(
  x,
  data,
  target = "pi12",
  controls = character(0),
  horizons = c(12, 24, 36),
  var = "ISMI",
  block = 60L,
  B = 199L,
  level = 0.95,
  start = NULL,
  end = NULL,
  seed = NULL
)

# S3 method for class 'ismi_boot'
print(x, ...)
```

## Arguments

- x:

  an `"ismi"` object.

- data:

  a data frame with `date`, `target` and the controls.

- target:

  the year-over-year inflation column.

- controls:

  the control columns (empty for none).

- horizons:

  the forecast horizons.

- var:

  the index column tested: `"ISMI"`, `"S_pos"` or `"S_neg"`.

- block:

  the block length in periods.

- B:

  the number of draws.

- level:

  the confidence level.

- start, end:

  the regression sample.

- seed:

  an optional random seed.

- ...:

  ignored.

## Value

An object of class `"ismi_boot"`: `table` (a `data.table` with `h`, `n`,
`estimate`, `se_boot`, `basic_lo`, `basic_hi`, `pct_lo`, `pct_hi`),
`draws` (one column per horizon) and `settings`.

## Examples

``` r
# \donttest{
sim <- ismi_simulate(n_months = 300, n_categories = 15, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
bb <-
  ismi_block_bootstrap(
      x        = x
    , data     = sim$macro
    , target   = "pi12"
    , controls = "unrate"
    , horizons = c(12, 24)
    , var      = "ISMI"
    , block    = 60
    , B        = 19
    , level    = 0.95
    , start    = NULL
    , end      = NULL
    , seed     = 1
    )
bb
#> Block-weighted bootstrap of the ISMI coefficient (19 draws, 60-period blocks, with controls)
#> 95% basic and percentile intervals
#> 
#>        h     n estimate se_boot basic_lo basic_hi pct_lo pct_hi
#>    <int> <int>    <num>   <num>    <num>    <num>  <num>  <num>
#> 1:    12   168     1.35   0.802   0.0942    2.828 -0.125   2.61
#> 2:    24   156    -0.21   0.494  -1.4098    0.339 -0.759   0.99
# }
```
