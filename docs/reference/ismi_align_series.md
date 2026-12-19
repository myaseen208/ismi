# Put several series on one regular grid

Aggregates each series to the periods of `grid`
([`ismi_to_grid`](https://myaseen208.com/ismi/reference/ismi_dates.md)):
the period average by default, the end-of-period value (`"last"`, for
example for a policy rate) or the sum.

## Usage

``` r
ismi_align_series(..., grid, freq = c("month", "quarter"), agg = "mean")
```

## Arguments

- ...:

  data frames with a `date` column and value columns (from
  [`ismi_fetch_fred`](https://myaseen208.com/ismi/reference/ismi_fetch_fred.md),
  [`ismi_read_series`](https://myaseen208.com/ismi/reference/ismi_read_series.md),
  ...).

- grid:

  the periods
  ([`ismi_periods`](https://myaseen208.com/ismi/reference/ismi_dates.md)).

- freq:

  `"month"` or `"quarter"`.

- agg:

  `"mean"`, `"last"` or `"sum"`; a named vector sets it per series, for
  example `c(policy_rate = "last")`, and unnamed series use `"mean"`.

## Value

A `data.table`: `date` (the grid) and one column per series.

## Examples

``` r
a <- data.frame(date = as.Date(c("2020-01-05", "2020-01-25", "2020-02-10")), rate = c(5, 6, 7))
b <- data.frame(date = as.Date(c("2020-01-01", "2020-02-01")), cpi = c(100, 101))
ismi_align_series(
    a
  , b
  , grid = ismi_months("2020-01-01", n = 2)
  , freq = "month"
  , agg  = c(rate = "last")
  )
#>          date  rate   cpi
#>        <Date> <num> <num>
#> 1: 2020-01-01     6   100
#> 2: 2020-02-01     7   101
```
