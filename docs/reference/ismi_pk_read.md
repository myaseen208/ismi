# Pakistan CPI commodity indices from a long file

Reads PBS consumer price indices by commodity in long form, one row per
commodity and month, with the columns `date` (`"2016-07"`, `"2016M07"`,
`"Jul-16"` or a date), `code` (the commodity number of the PBS annex),
`item` (its name), `weight` (basket weight, percent, base 2015-16) and
`index` (base 2015-16 = 100), and optionally `area` (`"urban"`,
`"rural"`). A template is
`system.file("templates", "pk_cpi_template.csv", package = "ismi")`. The
file written by
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) of a
panel (columns `item` for the code and `label` for the name) is read
too.
[`ismi_pk_panel`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md)
builds the same panel from the PBS monthly reviews;
[`ismi_read_panel`](https://myaseen208.com/ismi/reference/ismi_read_panel.md)
reads other layouts (wide files, quarterly data).

## Usage

``` r
ismi_pk_read(file, sheet = 1L, area = NULL)
```

## Arguments

- file:

  a CSV or Excel file, or a data frame.

- sheet:

  the Excel sheet.

- area:

  keep only this area when the file has an `area` column.

## Value

An [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md)
with basket weights; `items` has `id` (the code), `label` (the name),
`code` and `weight`; the element `area` holds the area.

## Examples

``` r
f <- system.file("templates", "pk_cpi_template.csv", package = "ismi")
pk <-
  ismi_pk_read(
      file  = f
    , sheet = 1
    , area  = NULL
    )
pk
#> ismi_panel: 2 categories, 2 months (Jul 2016 to Aug 2016), basket weights
#>   basket weights add up to 3.7
head(as.data.frame(pk))
#>      date item                               label weight index code
#> 1 2016-07    1 Commodity A (replace with PBS data)    2.5 100.0    1
#> 2 2016-08    1 Commodity A (replace with PBS data)    2.5 100.4    1
#> 3 2016-07    2 Commodity B (replace with PBS data)    1.2 100.0    2
#> 4 2016-08    2 Commodity B (replace with PBS data)    1.2  99.8    2
```
