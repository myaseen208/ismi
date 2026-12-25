# Forecast errors: RMSFE and the Diebold-Mariano test

`ismi_rmsfe()` is the root mean squared forecast error
\\\sqrt{n^{-1}\sum_t e_t^2}\\. `ismi_dm_test()` tests equal
squared-error loss of two forecasts (Diebold and Mariano, 1995): with
loss differences \\d_t = e\_{1,t}^2 - e\_{0,t}^2\\, \$\$\mathrm{DM} =
\frac{\bar d}{\sqrt{\hat\Omega/n}}, \qquad \hat\Omega = \hat\gamma_0 +
2\sum\_{j=1}^{h-1}\Bigl(1 - \frac{j}{h}\Bigr)\hat\gamma_j,\$\$ a
Bartlett long-run variance with \\h - 1\\ lags (\\h\\-step forecasts
overlap), and a two-sided normal p value. A negative statistic favours
the first forecast; identical forecasts give a statistic of 0 and p = 1.

## Usage

``` r
ismi_rmsfe(e)

ismi_dm_test(e1, e0, h)
```

## Arguments

- e:

  forecast errors.

- e1, e0:

  forecast errors of the model and of the benchmark.

- h:

  the forecast horizon.

## Value

`ismi_rmsfe()`: a number. `ismi_dm_test()`: a named vector `stat`, `p`.

## Examples

``` r
set.seed(1)
e0 <- stats::rnorm(200)
e1 <- 0.9 * e0 + stats::rnorm(200, 0, 0.2)
ismi_rmsfe(
    e = e1
  )
#> [1] 0.8548938
ismi_dm_test(
    e1 = e1
  , e0 = e0
  , h  = 12
  )
#>          stat             p 
#> -4.897026e+00  9.729788e-07 
```
