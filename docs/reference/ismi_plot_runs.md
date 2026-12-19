# Plots of run shares and of group indices

`ismi_plot_runs()` draws the shares of category-periods in positive and
negative runs of each length against \\2^{-k}\\, the share expected with
independent shocks (Figure A2 of the paper). `ismi_plot_groups()` draws
the index of each group of categories (Figure A4), one panel per group
on a common scale.

## Usage

``` r
ismi_plot_runs(x, kmax = x$settings$K, base_size = 10, base_family = "")

ismi_plot_groups(g, ncol = 1L, base_size = 10, base_family = "")
```

## Arguments

- x:

  an `"ismi"` object.

- kmax:

  the longest run.

- base_size, base_family:

  passed to
  [`theme_ismi`](https://myaseen208.com/ismi/reference/theme_ismi.md).

- g:

  the result of
  [`ismi_by_group`](https://myaseen208.com/ismi/reference/ismi_by_group.md).

- ncol:

  number of columns of panels.

## Value

A ggplot.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
ismi_plot_runs(
    x           = x
  , kmax        = 5
  , base_size   = 10
  , base_family = ""
  )

ismi_plot_groups(
    g           = ismi_by_group(x, sim$groups)
  , ncol        = 1
  , base_size   = 10
  , base_family = ""
  )
```
