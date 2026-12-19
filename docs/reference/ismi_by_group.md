# The index for groups of categories

The index of each group of categories with the weights renormalized
within the group, \\\mathrm{ISMI}^{(g)}\_t = \sum\_{i \in
g}\omega\_{i,t}(M^+\_{i,t} - M^-\_{i,t}) / \sum\_{i \in
g}\omega\_{i,t}\\ (Figure A4 of the paper: goods and services; for a
consumer price index, for example food and non-food, or market and
administered prices). Categories with group `NA` are left out.

## Usage

``` r
ismi_by_group(x, groups, k = x$settings$k)
```

## Arguments

- x:

  an `"ismi"` object.

- groups:

  the group of every category.

- k:

  the run length (default that of `x`; the other run settings are those
  of `x`).

## Value

A long `data.table`: `date`, `group`, `S_pos`, `S_neg`, `ISMI`.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
g <-
  ismi_by_group(
      x      = x
    , groups = rep(c("goods", "services"), each = 10)
    , k      = 3
    )
tapply(g$ISMI, g$group, mean, na.rm = TRUE)
#>       goods    services 
#> -0.03537822 -0.03483782 
```
