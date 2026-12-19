# Ridge forecasts with a recursively chosen penalty (Appendix C, Table 3)

The ridge model of the paper forecasts the change in the target,
shrinking towards the random walk \\\hat\pi\_{u+h\|u} = \pi_u\\. With
the predictors standardized on the estimation sample \\E_u = \\s_0,
\dots, u - h\\\\, \\w\_{s\|u} = (1, \tilde Z_s^\top)^\top\\,
\$\$\hat\theta_u(\lambda) = \arg\min\_\theta \frac{1}{2N_u}\sum\_{s\in
E_u}\bigl(\pi\_{s+h} - \pi_s - w\_{s\|u}^\top\theta\bigr)^2 +
\frac{\lambda}{2}\lVert\theta\rVert_2^2, \qquad
\hat\pi\_{u+h\|u}(\lambda) = \pi_u +
w\_{u\|u}^\top\hat\theta_u(\lambda),\$\$ with the intercept penalized
too (equations 21-22). Because the standardized columns are centred, the
intercept is \\\bar y/(1 + \lambda)\\ and the slopes come from one
eigendecomposition of the predictor correlation matrix, \\\hat\theta =
V\\\mathrm{diag}\\1/(d_j + N\lambda)\\V^\top\tilde Z^\top y\\, for every
penalty of the grid at once; the moments are updated by one row per
month. `ismi_ridge_paths()` returns the forecasts for the grid (25
penalties from \\10^{-4}\\ to \\10^4\\) and the random walk (\\\lambda =
\infty\\) for every date with at least `n_val` pairs.
`ismi_ridge_select()` chooses, at each reported date \\t\\, the penalty
with the smallest mean squared error over the completed earlier
forecasts \\V\_{t,h} = \\v : N_v \ge 60, v + h \le t\\\\ (equation 24;
ties favour larger penalties).

## Usage

``` r
ismi_ridge_paths(
  data,
  Z,
  h,
  s0,
  t_last = nrow(data),
  grid = 10^seq(-4, 4, length.out = 25),
  n_val = 60L,
  target = "pi12"
)

ismi_ridge_select(rp, n0)
```

## Arguments

- data:

  a monthly data frame (one row per month, consecutive).

- Z:

  the predictor matrix, aligned with `data` (see
  [`ismi_oos_design`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md)).

- h:

  the horizon.

- s0:

  the row of the first estimation month.

- t_last:

  the last row with data (forecasts are made up to `t_last - h`).

- grid:

  increasing positive penalties.

- n_val:

  the smallest estimation sample of a validation forecast (60).

- target:

  the variable forecast.

- rp:

  the result of `ismi_ridge_paths()`.

- n0:

  the initial estimation window, in pairs, of the reported forecasts
  (120, 180 or 240 in the paper).

## Value

`ismi_ridge_paths()`: a list with `u`, `N`, `F` (forecasts, one column
per penalty and a last column for the random walk), `y`, `pi`, `grid`,
`h`, `dates`. `ismi_ridge_select()`: a `data.table` with `u`, `date`,
`f`, `lambda`, `y`, `rw` (the random-walk forecast).

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
Z <- ismi_oos_design(D, c("pi12", "ISMI"), 1)
rp <-
  ismi_ridge_paths(
      data   = D
    , Z      = Z
    , h      = 12
    , s0     = 122
    , t_last = nrow(D)
    , grid   = 10^seq(-4, 4, length.out = 25)
    , n_val  = 60
    , target = "pi12"
    )
r <-
  ismi_ridge_select(
      rp = rp
    , n0 = 120
    )
c(ridge = ismi_rmsfe(r$y - r$f), random_walk = ismi_rmsfe(r$y - r$rw))
#>       ridge random_walk 
#>    1.263513    1.222433 
```
