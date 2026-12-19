# Date helpers for monthly and quarterly data

The index works on a regular grid of months or quarters, each dated by
its first day.

- `ismi_months()` and `ismi_periods()` build such grids;
  `ismi_floor_month()` and `ismi_floor_period()` map dates to the first
  day of their month or quarter.

- `ismi_parse_month()` reads the common formats: `"1975M01"`,
  `"1975-01"`, `"1975Q2"`, `"1975 Q2"`, `"Jan 1975"`, `"Jan-75"`,
  Shiller's `1975.01`, Excel serial numbers and dates (a quarter is
  dated by its first month).

- `ismi_periods_per_year()` gives \\m = 12\\ or \\4\\, which sets the
  defaults: inflation \\100\\m\\\Delta\log P\\ in annualized percent, a
  ten-year window of \\10m\\ periods, and year-over-year changes over
  \\m\\ periods.

- `ismi_frequency()` infers the frequency of a grid from the spacing of
  its dates.

- `ismi_to_grid()` puts a dated series on a grid, aggregating within
  each period by the mean (period average), the last value (end of
  period) or the sum.

## Usage

``` r
ismi_months(start, end = NULL, n = NULL)

ismi_periods(start, end = NULL, n = NULL, freq = c("month", "quarter"))

ismi_floor_month(x)

ismi_floor_period(x, freq = c("month", "quarter"))

ismi_periods_per_year(freq = c("month", "quarter"))

ismi_frequency(x)

ismi_parse_month(x)

ismi_to_grid(
  d,
  grid,
  freq = c("month", "quarter"),
  agg = c("mean", "last", "sum")
)
```

## Arguments

- start, end:

  the first and last period.

- n:

  the number of periods (instead of `end`).

- freq:

  `"month"` or `"quarter"`.

- x:

  dates or values.

- d:

  a data frame with columns `date` and `value`.

- grid:

  the periods.

- agg:

  `"mean"`, `"last"` or `"sum"`.

## Value

Dates; `ismi_periods_per_year()`: 12 or 4; `ismi_frequency()`: `"month"`
or `"quarter"`; `ismi_to_grid()`: a numeric vector aligned with `grid`.

## Examples

``` r
ismi_months(
    start = "2020-01-01"
  , end   = NULL
  , n     = 4
  )
#> [1] "2020-01-01" "2020-02-01" "2020-03-01" "2020-04-01"
ismi_periods(
    start = "2020-02-15"
  , end   = "2021-01-01"
  , n     = NULL
  , freq  = c("month", "quarter")[2]
  )
#> [1] "2020-01-01" "2020-04-01" "2020-07-01" "2020-10-01" "2021-01-01"
ismi_parse_month(
    x = c("1975M01", "1975-02", "Mar 1975", "Apr-75", "1975Q3")
  )
#> [1] "1975-01-01" "1975-02-01" "1975-03-01" "1975-04-01" "1975-07-01"
ismi_to_grid(
    d    = data.frame(
               date  = as.Date(c("2020-01-10", "2020-01-20", "2020-02-05"))
             , value = c(1, 3, 5)
             )
  , grid = ismi_months("2020-01-01", n = 2)
  , freq = "month"
  , agg  = c("mean", "last", "sum")[1]
  )
#> [1] 2 5
```
