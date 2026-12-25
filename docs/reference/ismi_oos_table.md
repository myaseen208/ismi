# Out-of-sample results as a table

Arranges the results of
[`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)
as in Tables 2 and 3 of the paper: initial window and lag order in the
rows, horizons in the columns, with `**` for p \< 0.05 and `*` for p \<
0.10.

## Usage

``` r
ismi_oos_table(
  oos,
  method = c("ols", "ridge", "alasso"),
  what = c("vs_without", "vs_rw"),
  test = c("dm", "gw")
)
```

## Arguments

- oos:

  the result of
  [`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)
  (or the `oos` element of
  [`ismi_evaluate`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)).

- method:

  `"ols"`, `"ridge"` or `"alasso"` (the adaptive lasso extension).

- what:

  for ridge and adaptive lasso: `"vs_without"` (Panel A) or `"vs_rw"`
  (Panel B, against the random walk).

- test:

  the p values behind the stars: `"dm"` (Diebold-Mariano, as in the
  paper) or `"gw"` (Giacomini-White).

## Value

A `data.table`.

## Examples

``` r
oos <-
  data.frame(
      method  = "ols"
    , n_init  = 120
    , lags    = 0
    , h       = c(12, 24)
    , first   = as.Date(NA)
    , n       = 100
    , stat    = c(0.95, 0.9)
    , p       = c(0.2, 0.04)
    , p_gw    = c(0.3, 0.02)
    , stat_rw = NA
    , p_rw    = NA
    )
ismi_oos_table(
    oos    = oos
  , method = c("ols", "ridge", "alasso")[1]
  , what   = c("vs_without", "vs_rw")[1]
  , test   = c("dm", "gw")[1]
  )
#> Key: <n_init, lags>
#>    n_init  lags h = 12  h = 24
#>     <num> <num> <char>  <char>
#> 1:    120     0  0.950 0.900**
```
