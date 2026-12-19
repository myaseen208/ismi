# Read a category price panel from a file or data frame

A reader for any statistics office's data, in long form (one row per
category and period) or wide form (categories in rows, periods in
columns, as many offices publish). Dates are read with
[`ismi_parse_month`](https://myaseen208.com/ismi/reference/ismi_dates.md)
(for example `"2016-07"`, `"2016M07"`, `"2016Q3"`, `"Jul 2016"`) and
floored to the period.

## Usage

``` r
ismi_read_panel(
  x,
  format = c("long", "wide"),
  date = "date",
  item = "item",
  price = "index",
  weight = "weight",
  label = NULL,
  weight_type = c("basket", "expenditure", "equal", "custom"),
  freq = c("month", "quarter"),
  keep = NULL,
  sheet = 1L,
  skip = 0L
)
```

## Arguments

- x:

  a file (`.csv`, `.xlsx`, `.xls`) or a data frame.

- format:

  `"long"` or `"wide"`.

- date, item, price, weight, label:

  column names. In wide form `date` and `price` name the columns that
  are created: every column that is not `item`, `label`, `weight` or in
  `keep` is a period.

- weight_type:

  see
  [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md).
  With `"basket"` the first weight of each item is used (a warning is
  given if it changes); with `"expenditure"` or `"custom"` weights vary
  by period.

- freq:

  `"month"` or `"quarter"`.

- keep:

  extra descriptive columns carried into `$items` (a group, a code, a
  parent id).

- sheet, skip:

  passed to
  [`readxl::read_excel()`](https://readxl.tidyverse.org/reference/read_excel.html)
  for Excel files (`skip` also for CSV files).

## Value

An `"ismi_panel"`.

## Examples

``` r
f <- system.file("templates", "panel_template.csv", package = "ismi")
ismi_read_panel(
    x           = f
  , format      = c("long", "wide")[1]
  , date        = "date"
  , item        = "item"
  , price       = "index"
  , weight      = "weight"
  , label       = "label"
  , weight_type = c("basket", "expenditure", "equal", "custom")[1]
  , freq        = c("month", "quarter")[1]
  , keep        = NULL
  , sheet       = 1
  , skip        = 0
  )
#> ismi_panel: 2 categories, 3 months (Jul 2016 to Sep 2016), basket weights
#>   basket weights add up to 3.7
```
