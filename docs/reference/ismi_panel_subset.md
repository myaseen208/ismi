# Keep a subset of categories

Keeps some categories of a panel, for example the items selected at one
level of a hierarchy
([`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md)),
or all items except administered prices.

## Usage

``` r
ismi_panel_subset(panel, items)
```

## Arguments

- panel:

  an `"ismi_panel"`.

- items:

  column ids, or a logical or integer index.

## Value

An `"ismi_panel"`.

## Examples

``` r
pn <- ismi_pk_simulate(start = "2016-07-01", end = "2018-06-01", n_items = 6, seed = 1)$cpi
ismi_panel_subset(
    panel = pn
  , items = 1:3
  )
#> ismi_panel: 3 categories, 24 months (Jul 2016 to Jun 2018), basket weights
#>   3 categories start after the first period
#>   basket weights add up to 52.37
```
