# Momentum shares and the index (equations 6-8, 12-13)

With weights \\\omega\_{i,t}\\ dated \\t - 1\\ (optionally multiplied by
factors \\\phi\_{i,t}\\ and renormalized over all categories, equation
12), \$\$S^{+}\_t = \sum\_{i=1}^N \tilde\omega\_{i,t} M^{+}\_{i,t},
\qquad S^{-}\_t = \sum\_{i=1}^N \tilde\omega\_{i,t} M^{-}\_{i,t}, \qquad
\mathrm{ISMI}\_t = S^{+}\_t - S^{-}\_t.\$\$ The shares are parts of the
basket, so \\0 \le S^\pm_t\\ and \\S^+\_t + S^-\_t \le 1\\; the index
lies in \\\[-1, 1\]\\. A period in which no category has a fitted window
gets `NA`.

## Usage

``` r
ismi_shares(mom, w_lag, phi = NULL)
```

## Arguments

- mom:

  the result of
  [`ismi_momentum`](https://myaseen208.com/ismi/reference/ismi_momentum.md).

- w_lag:

  lagged weights
  ([`ismi_weights`](https://myaseen208.com/ismi/reference/ismi_weights.md)).

- phi:

  optional factors
  ([`ismi_weight_factor`](https://myaseen208.com/ismi/reference/ismi_weight_factor.md)).

## Value

A `data.table` with `S_pos`, `S_neg`, `ISMI`.

## Examples

``` r
mom <-
  list(
      pos   = cbind(c(1, 0), c(0, 0))
    , neg   = cbind(c(0, 0), c(1, 1))
    , avail = matrix(TRUE, 2, 2)
    )
ismi_shares(
    mom   = mom
  , w_lag = rbind(c(0.5, 0.5), c(0.25, 0.75))
  , phi   = NULL
  )
#>    S_pos S_neg  ISMI
#>    <num> <num> <num>
#> 1:   0.5  0.50  0.00
#> 2:   0.0  0.75 -0.75
```
