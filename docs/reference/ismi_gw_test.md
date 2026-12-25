# Giacomini-White test of equal predictive ability (extension)

Not part of Lansing and Shapiro (2026), whose out-of-sample tables use
the Diebold-Mariano test
([`ismi_dm_test`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md)).
The Giacomini and White (2006) test asks whether two forecasting methods
have equal expected squared-error loss, either on average
(`"unconditional"`) or given what was known when the forecast was made
(`"conditional"`). With loss differences \\d_t = e\_{1,t}^2 -
e\_{0,t}^2\\ and a test function \\g_t\\ known at the forecast date,
\$\$\mathrm{GW} = n\\\bar Z^\top \hat\Omega^{-1} \bar Z \sim \chi^2_q,
\qquad Z_t = g_t d_t,\$\$ where \\\hat\Omega\\ is a Bartlett long-run
variance with \\h - 1\\ lags. The unconditional test uses \\g_t = 1\\
(it is then the square of a Diebold-Mariano statistic). The conditional
test uses \\g_t = (1, d\_{t-h})^\top\\: the loss difference of the
forecast made \\h\\ periods earlier, the latest one observed when the
forecast is made; it rejects when one method wins predictably at some
times, even if the average gap is small.

Giacomini and White derive the test for forecasts from rolling (bounded)
estimation windows, which is what lets it compare nested models. The
expanding windows of
[`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)
fall outside that theory, so read its p values as a robustness check
next to the Diebold-Mariano ones, not as exact.

## Usage

``` r
ismi_gw_test(e1, e0, h, type = c("conditional", "unconditional"))
```

## Arguments

- e1, e0:

  forecast errors of the model and of the benchmark, in time order.

- h:

  the forecast horizon.

- type:

  `"conditional"` or `"unconditional"`.

## Value

A named vector: `stat`, `p`, `df` (\\q\\), `n` (terms used) and `dbar`
(mean loss difference; negative favours the first forecast). Identical
forecasts give a statistic of 0 and p = 1.

## References

Giacomini, R. and White, H. (2006). Tests of conditional predictive
ability. *Econometrica*, 74(6), 1545-1578.

## See also

[`ismi_dm_test`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md),
[`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)
(columns `p_gw`, `p_gw_rw`).

## Examples

``` r
set.seed(1)
e0 <- stats::rnorm(300)
e1 <- 0.9 * e0 + stats::rnorm(300, 0, 0.2)
ismi_gw_test(
    e1   = e1
  , e0   = e0
  , h    = 12
  , type = c("conditional", "unconditional")[1]
  )
#>          stat             p            df             n          dbar 
#>  2.375294e+01  6.952071e-06  2.000000e+00  2.880000e+02 -1.230736e-01 
```
