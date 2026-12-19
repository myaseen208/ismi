# Expanding-window least-squares forecasts (Table 2)

At each forecast month \\u\\ the model \\\pi\_{s+h} = c + \beta^\top
Z_s + e\\ is estimated on the pairs \\(Z_s, \pi\_{s+h})\\, \\s = s_0,
\dots, u - h\\, so every outcome used is observed at \\u\\, and the
forecast is \\\hat\pi\_{u+h\|u} = \hat c + \hat\beta^\top Z_u\\. The
estimation window expands one month at a time; the cross products are
updated by one row per month instead of refitting, so the whole path
costs about one fit. Rows with a missing value are skipped. While the
window has fewer than twice as many pairs as coefficients (where the
normal equations are poorly conditioned), or when it is rank deficient,
the fit uses pivoted QR, with dropped coefficients set to zero.

## Usage

``` r
ismi_oos_ols(data, Z, h, s0, n_min, t_last = nrow(data), target = "pi12")

ismi_oos_design(data, vars, L)
```

## Arguments

- data:

  a monthly data frame (one row per month, consecutive).

- Z:

  the predictor matrix, aligned with `data` (see `ismi_oos_design`).

- h:

  the horizon.

- s0:

  the row of the first estimation month.

- n_min:

  the smallest estimation sample (in pairs) for a forecast.

- t_last:

  the last row with data (forecasts are made up to `t_last - h`).

- target:

  the variable forecast.

- vars:

  the predictor columns.

- L:

  the number of lags (0 = current values only).

## Value

A `data.table`: `u` (forecast row), `date`, `N` (estimation pairs), `f`
(forecast), `y` (outcome).

`ismi_oos_design()`: the predictor matrix with columns `var_L0`, ...,
`var_L{L}`.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
Z <- ismi_oos_design(D, c("pi12", "ISMI"), 0)
f <-
  ismi_oos_ols(
      data   = D
    , Z      = Z
    , h      = 12
    , s0     = 121
    , n_min  = 60
    , t_last = nrow(D)
    , target = "pi12"
    )
ismi_rmsfe(f$y - f$f)
#> [1] 1.107142
```
