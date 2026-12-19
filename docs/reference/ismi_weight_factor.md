# Alternative weighting factors (equation 14)

Factors \\\phi\_{i,t}\\ that multiply the weights (Table A4 of the
paper): \$\$\phi\_{i,t} = \begin{cases}
\left\|\sum\_{j=0}^{k-1}\hat\varepsilon\_{i,t-j\|t}\right\| /
\hat\sigma\_{i,t}, & \text{shock size},\\ \\1 - \min(\hat\rho\_{i,t},
c)\\^{-1}, & \text{inflation persistence},\\ 1 - \min(\hat\alpha\_{i,t},
c), & \text{residual persistence}, \end{cases}\$\$ with the cap \\c =
0.9\\. The first weights large shocks more, the second categories with
persistent inflation, the third categories in which a run is unlikely
and therefore more informative.

## Usage

``` r
ismi_weight_factor(
  roll,
  scheme = c("shock_size", "rho", "alpha"),
  k = 3L,
  cap = 0.9
)
```

## Arguments

- roll:

  the result of
  [`ismi_rolling`](https://myaseen208.com/ismi/reference/ismi_rolling.md)
  or
  [`ismi_benchmarks`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md).

- scheme:

  `"shock_size"`, `"rho"` or `"alpha"`.

- k:

  residuals summed for `"shock_size"` (default 3).

- cap:

  the cap \\c\\ (default 0.9).

## Value

A \\T \times N\\ matrix.

## Examples

``` r
set.seed(1)
r <- ismi_rolling(matrix(stats::rnorm(400), 200, 2), window = 60, t_idx = 61:200, threads = 1)
f <-
  ismi_weight_factor(
      roll   = r
    , scheme = c("shock_size", "rho", "alpha")[1]
    , k      = 3
    , cap    = 0.9
    )
summary(f[61:200, 1])
#>     Min.  1st Qu.   Median     Mean  3rd Qu.     Max. 
#> 0.003141 0.585169 1.209079 1.464505 2.144470 4.239818 
```
