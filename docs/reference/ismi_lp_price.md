# Local projections

`ismi_lp_price()` estimates the cumulative price response to a momentum
measure (equation 9 of the paper): for each horizon \\h\\, \$\$100\\\log
p\_{t+h} - \log p\_{t-1}\\ = c + \beta^h_0 m_t +
\sum\_{i=1}^{L}\beta^h_i m\_{t-i} + \sum\_{i=0}^{L}A^h_i X\_{t-i} +
e\_{t+h},\$\$ and reports \\\beta^h_0\\ scaled to a
one-standard-deviation change in \\m_t\\, with HC1 standard errors
(Jorda, 2005). Because current and lagged controls enter, \\\beta^h_0\\
is the response to the part of \\m_t\\ orthogonal to them (the ISMI
surprise).

`ismi_lp_shock()` estimates the response of a variable to an external
shock (equation 11): \$\$y\_{t+h} - y\_{t-1} = c + \beta^h s_t +
\sum\_{i=1}^{L}\gamma^h_i y\_{t-i} + \sum\_{i=1}^{L}\delta^h_i
z\_{t-i} + e\_{t+h},\$\$ with Newey-West standard errors using \\h + 1\\
lags (the paper does not name its estimator).

## Usage

``` r
ismi_lp_price(
  data,
  var,
  price,
  controls,
  horizons = 0:60,
  L = 12L,
  start = NULL,
  end = NULL,
  scale = c("sd", "unit")
)

ismi_lp_shock(
  data,
  y,
  shock,
  controls = character(0),
  horizons = 0:36,
  L = 12L,
  start = NULL,
  end = NULL
)
```

## Arguments

- data:

  a monthly data frame with a `date` column.

- var:

  the momentum measure (`"ISMI"`, `"S_pos"`, `"S_neg"`).

- price:

  the price-level column.

- controls:

  the control columns (lags \\0, \dots, L\\ for `ismi_lp_price()`, \\1,
  \dots, L\\ for `ismi_lp_shock()`).

- horizons:

  the horizons.

- L:

  the number of lags.

- start, end:

  the sample (months \\t\\).

- scale:

  `"sd"` (one standard deviation of `var`, the default) or `"unit"`.

- y:

  the response column (`ismi_lp_shock()`).

- shock:

  the shock series, aligned with `data`.

## Value

A `data.table`: `var`, `h`, `b`, `se`, `n`.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
irf <-
  ismi_lp_price(
      data     = D
    , var      = "ISMI"
    , price    = "p"
    , controls = c("pi12", "unrate")
    , horizons = 0:24
    , L        = 6
    , start    = NULL
    , end      = NULL
    , scale    = c("sd", "unit")[1]
    )
head(irf)
#>       var     h          b          se     n
#>    <char> <int>      <num>       <num> <int>
#> 1:   ISMI     0 0.05260492 0.007241387   234
#> 2:   ISMI     1 0.07433107 0.017130830   233
#> 3:   ISMI     2 0.09275018 0.027961613   232
#> 4:   ISMI     3 0.10540986 0.039107571   231
#> 5:   ISMI     4 0.12120525 0.049851765   230
#> 6:   ISMI     5 0.12686817 0.061478056   229
```
