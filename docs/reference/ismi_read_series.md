# Read dated series from a file

Reads any CSV or Excel file with a date column and one or more value
columns: downloads from a statistics office or a central bank, Shiller's
`ie_data.xls`, and so on. Dates in the formats of
[`ismi_parse_month`](https://myaseen208.com/ismi/reference/ismi_dates.md)
are recognized (dates, `"2016-07"`, `"2016M07"`, `"2016Q3"`, `2016.07`,
Excel serial numbers).

## Usage

``` r
ismi_read_series(
  x,
  date = 1L,
  values = NULL,
  names = NULL,
  sheet = 1L,
  skip = 0L
)
```

## Arguments

- x:

  a file or a data frame.

- date:

  the name or position of the date column.

- values:

  names or positions of the value columns (default all others).

- names:

  optional new names for the value columns.

- sheet, skip:

  for Excel files (`skip` also for CSV files).

## Value

A `data.table`: `date` and the value columns; rows whose date cannot be
read are dropped.

## Examples

``` r
ismi_read_series(
    x      = data.frame(month = c("2020M01", "2020M02", "note"), cpi = c(100, 101, NA))
  , date   = "month"
  , values = "cpi"
  , names  = "cpi"
  , sheet  = 1
  , skip   = 0
  )
#>          date   cpi
#>        <Date> <num>
#> 1: 2020-01-01   100
#> 2: 2020-02-01   101
```
