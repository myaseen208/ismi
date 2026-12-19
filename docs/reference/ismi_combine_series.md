# Combine two sources of the same series

Uses `primary` where it is available and `fallback` elsewhere, for
example FRED's daily S&P 500 averaged by month (recent years) with
Shiller's monthly series (long history). The median ratio over the
overlap is reported; it should be close to 1 when the two measure the
same thing.

## Usage

``` r
ismi_combine_series(primary, fallback, name = "series")
```

## Arguments

- primary, fallback:

  numeric vectors on the same grid.

- name:

  a label for the message.

## Value

A numeric vector.

## Examples

``` r
ismi_combine_series(
    primary  = c(NA, NA, 102, 103)
  , fallback = c(100, 101, 102, NA)
  , name     = "index"
  )
#> index: primary / fallback ratio over 1 common periods: 1.0000
#> [1] 100 101 102 103
```
