# Least squares with heteroskedasticity- and autocorrelation-consistent standard errors

`ismi_ols()` fits \\y = X\beta + e\\ by least squares (QR) and returns
the coefficients with one of three covariance estimators, computed
directly (no extra package):

- `"nw"`: Newey-West with Bartlett weights and \\L\\ lags, no
  prewhitening and no small-sample adjustment, \\\hat V = (X^\top
  X)^{-1}\hat S(X^\top X)^{-1}\\, \$\$\hat S = \hat\Gamma_0 +
  \sum\_{l=1}^{L}\Bigl(1 - \frac{l}{L + 1}\Bigr)(\hat\Gamma_l +
  \hat\Gamma_l^\top), \qquad \hat\Gamma_l = \sum\_{t=l+1}^{n} x_t\hat
  e_t\\\hat e\_{t-l}x\_{t-l}^\top;\$\$ the forecast regressions of the
  paper use \\L = h - 1\\ (overlapping \\h\\-month outcomes).

- `"hc1"`: White's estimator times \\n/(n - k)\\ (the local projections
  of Figure 2).

- `"iid"`: the classical \\\hat\sigma^2(X^\top X)^{-1}\\.

The p values are two-sided normal. Rows with a missing value are
dropped. Collinear regressors (for example a real rate next to the
nominal rate and inflation) are dropped with a warning; their
coefficients are `NA`.

## Usage

``` r
ismi_ols(data, y, x, se = c("nw", "hc1", "iid"), lag = 0L)

# S3 method for class 'ismi_ols'
print(x, ...)
```

## Arguments

- data:

  a data frame.

- y:

  the response column.

- x:

  the regressor columns (a constant is added).

- se:

  `"nw"`, `"hc1"` or `"iid"`.

- lag:

  the Newey-West lag \\L\\.

- ...:

  ignored.

## Value

A list of class `"ismi_ols"`: `coef` (a `data.table`: `term`,
`estimate`, `se`, `z`, `p`), `b`, `V`, `residuals`, `n`, `k`, `r2`,
`ar2`, `se_type`, `lag`, `rows` (the rows used), `dropped` (collinear
regressors left out).

## Examples

``` r
set.seed(1)
d <- data.frame(y = cumsum(stats::rnorm(200)), x = stats::rnorm(200))
ismi_ols(
    data = d
  , y    = "y"
  , x    = "x"
  , se   = c("nw", "hc1", "iid")[1]
  , lag  = 4
  )
#> Least squares, n = 200, R2 = 0.004, adjusted R2 = -0.002, NW standard errors (4 lags)
#>           term estimate     se       z         p
#>         <char>    <num>  <num>   <num>     <num>
#> 1: (Intercept)   7.0779 0.6369 11.1125 1.090e-28
#> 2:           x   0.2449 0.2838  0.8628 3.883e-01
```
