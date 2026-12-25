# Adaptive lasso forecasts with a recursively chosen penalty (extension)

Not part of Lansing and Shapiro (2026), which uses ridge
([`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)).
The adaptive lasso (Zou, 2006) keeps the paper's set-up (the target is
the change \\\pi\_{s+h} - \pi_s\\, the predictors are standardized on
each estimation sample, the intercept is penalized and the limit of a
large penalty is the random walk) but replaces the ridge penalty with a
weighted \\\ell_1\\ penalty, \$\$\hat\theta_u(\lambda) =
\arg\min\_\theta \frac{1}{2N_u}\sum\_{s\in E_u}\bigl(\pi\_{s+h} -
\pi_s - w\_{s\|u}^\top\theta\bigr)^2 + \lambda\sum_j
\omega_j\lvert\theta_j\rvert, \qquad \omega_j =
\lvert\tilde\theta_j\rvert^{-\gamma},\$\$ with first-stage estimates
\\\tilde\theta\\ from a light ridge fit (`ridge_first`) on the same
sample. So, unlike ridge, it can set the ISMI coefficients exactly to
zero, and the share of dates at which it keeps them is a direct measure
of how often the data want the index.

At each date the path runs over `n_lambda` penalties from
\\\lambda\_{\max}\\ (the smallest penalty with all coefficients zero)
down to `lambda_min_ratio` times it, solved by coordinate descent on the
Gram matrix (in C++). From the second date on, each penalty is
warm-started from its own solution of the previous date. The moments are
updated by one row per month, as for ridge. The penalty is then chosen
recursively exactly as for ridge (equation 24 of the paper, ties to
larger penalties): `ismi_alasso_select()` calls
[`ismi_ridge_select`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md);
the penalties are stored relative to \\\lambda\_{\max}\\ of each date.

## Usage

``` r
ismi_alasso_paths(
  data,
  Z,
  h,
  s0,
  t_last = nrow(data),
  n_lambda = 25L,
  lambda_min_ratio = 1e-04,
  gamma = 1,
  ridge_first = 0.01,
  n_val = 60L,
  target = "pi12",
  track = NULL
)

ismi_alasso_select(ap, n0)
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

- n_lambda:

  the number of penalties on the path.

- lambda_min_ratio:

  the smallest penalty relative to \\\lambda\_{\max}\\.

- gamma:

  the exponent of the adaptive weights (1 by default).

- ridge_first:

  the ridge penalty of the first-stage estimates.

- n_val:

  the smallest estimation sample of a validation forecast (60).

- target:

  the variable forecast.

- track:

  columns of `Z` whose selection is recorded (by default those starting
  with `"ISMI_"`).

- ap:

  the result of `ismi_alasso_paths()`.

- n0:

  the initial estimation window, in pairs, of the reported forecasts
  (120, 180 or 240 in the paper).

## Value

`ismi_alasso_paths()`: the list of
[`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)
(`grid` holds the relative penalties, increasing, then `Inf` for the
random walk) plus `nz`, a logical matrix: at least one tracked
coefficient is non-zero, per date and penalty. `ismi_alasso_select()`:
the `data.table` of
[`ismi_ridge_select`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)
plus `selected`.

## References

Zou, H. (2006). The adaptive lasso and its oracle properties. *Journal
of the American Statistical Association*, 101(476), 1418-1429.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
Z <- ismi_oos_design(D, c("pi12", "ISMI"), 1)
ap <-
  ismi_alasso_paths(
      data             = D
    , Z                = Z
    , h                = 12
    , s0               = 122
    , t_last           = nrow(D)
    , n_lambda         = 25
    , lambda_min_ratio = 1e-4
    , gamma            = 1
    , ridge_first      = 0.01
    , n_val            = 60
    , target           = "pi12"
    )
a <-
  ismi_alasso_select(
      ap = ap
    , n0 = 120
    )
c(alasso = ismi_rmsfe(a$y - a$f), random_walk = ismi_rmsfe(a$y - a$rw), ismi_kept = mean(a$selected))
#>      alasso random_walk   ismi_kept 
#>    1.250025    1.222433    0.781250 
```
