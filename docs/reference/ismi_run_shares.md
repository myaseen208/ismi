# Shares of category-periods in runs of each length

The share of fitted category-periods whose last \\k\\ residuals are all
positive (all negative), for \\k = 1, \dots, K\\ (Figure A2 of the
paper: about 0.13 and 0.17 at \\k = 3\\ in US data). Under a benchmark
that leaves serially independent symmetric shocks each share is
\\2^{-k}\\.

## Usage

``` r
ismi_run_shares(x, kmax = x$settings$K)
```

## Arguments

- x:

  an `"ismi"` object.

- kmax:

  the longest run (at most the stored `K`).

## Value

A `data.table`: `k`, `positive`, `negative`, `independent` (\\2^{-k}\\).

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
ismi_run_shares(
    x    = x
  , kmax = 5
  )
#>        k   positive   negative independent
#>    <int>      <num>      <num>       <num>
#> 1:     1 0.47472222 0.52527778     0.50000
#> 2:     2 0.22611111 0.27500000     0.25000
#> 3:     3 0.10722222 0.14222222     0.12500
#> 4:     4 0.05083333 0.07555556     0.06250
#> 5:     5 0.02416667 0.03916667     0.03125
```
