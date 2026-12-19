# Simulated Pakistan-shaped data

A stand-in with the shape of the PBS urban CPI (94 commodities with
basket weights, indices with base 2015-16 = 100) and of the Pakistan
predictors, built by
[`ismi_simulate`](https://myaseen208.com/ismi/reference/ismi_simulate.md)
with a fixed basket. It is used by the examples and by the Pakistan
vignette when the real files are not available; its numbers say nothing
about Pakistan.

## Usage

``` r
ismi_pk_simulate(
  start = "2008-07-01",
  end = "2026-11-01",
  n_items = 94L,
  seed = 42L
)
```

## Arguments

- start, end:

  the first and last month.

- n_items:

  the number of commodities.

- seed:

  random seed.

## Value

A list: `cpi` (an
[`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md) with
basket weights) and `controls` (a `data.table` as from
[`ismi_pk_controls`](https://myaseen208.com/ismi/reference/ismi_pk_controls.md)).

## Examples

``` r
s <-
  ismi_pk_simulate(
      start   = "2008-07-01"
    , end     = "2026-11-01"
    , n_items = 94
    , seed    = 42
    )
s$cpi
#> ismi_panel: 94 categories, 221 months (Jul 2008 to Nov 2026), basket weights
#>   basket weights add up to 100
```
