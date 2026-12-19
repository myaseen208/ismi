# Read the commodity annexes of a PBS monthly review

Extracts the commodity tables of a PBS *Monthly Review on Price Indices*
(PDF through pdftools, Word through xml2): for each area, every
commodity row "code, item, weight, index of the current month, of the
previous month and of the same month a year earlier" (the percentage
changes that follow are not needed). Group rows (no commodity code) are
kept with `code = NA`. An item name broken over two lines is joined. The
three months are the review month \\t\\, \\t - 1\\ and \\t - 12\\; the
review month is read from the file name (`pbs_review_YYYY_MM`) or given.

## Usage

``` r
ismi_pk_parse_review(file, month = NULL, areas = c("urban", "rural"))
```

## Arguments

- file:

  a review (`.pdf` or `.docx`), or the text of one (a character vector
  of lines, for testing).

- month:

  the review month (default from the file name).

- areas:

  the annexes to read: `"urban"` (Annexure A) and/or `"rural"` (Annexure
  B).

## Value

A long `data.table`: `review`, `area`, `code`, `item`, `weight`, `date`,
`role` (`"current"`, `"previous"`, `"year_ago"`), `index`.

## Examples

``` r
txt <- c(
    "Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities (2015-16=100)"
  , " General 100.0000 126.77 124.95 114.58 + 1.46 + 10.64"
  , " Food and non-alcoholic Bevera 30.4215 123.19 118.77 109.39 + 3.72 + 12.62"
  , "01 Wheat 0.6120 108.06 108.38 99.37 - 0.30 + 8.75"
  , "02 Wheat flour 3.0075 109.66 108.26 100.47 + 1.29 + 9.15"
  , "Annexure B:CPI (Rural) Index Numbers by Commodity Groups & Commodities (2015-16=100)"
  , "01 Wheat 0.9000 107.00 106.00 99.00 + 0.94 + 8.08"
  )
ismi_pk_parse_review(
    file  = txt
  , month = "2019-08"
  , areas = c("urban", "rural")
  )
#>         review   area  code                          item   weight       date
#>         <Date> <char> <int>                        <char>    <num>     <Date>
#>  1: 2019-08-01  urban    NA                       General 100.0000 2019-08-01
#>  2: 2019-08-01  urban    NA Food and non-alcoholic Bevera  30.4215 2019-08-01
#>  3: 2019-08-01  urban     1                         Wheat   0.6120 2019-08-01
#>  4: 2019-08-01  urban     2                   Wheat flour   3.0075 2019-08-01
#>  5: 2019-08-01  urban    NA                       General 100.0000 2019-07-01
#>  6: 2019-08-01  urban    NA Food and non-alcoholic Bevera  30.4215 2019-07-01
#>  7: 2019-08-01  urban     1                         Wheat   0.6120 2019-07-01
#>  8: 2019-08-01  urban     2                   Wheat flour   3.0075 2019-07-01
#>  9: 2019-08-01  urban    NA                       General 100.0000 2018-08-01
#> 10: 2019-08-01  urban    NA Food and non-alcoholic Bevera  30.4215 2018-08-01
#> 11: 2019-08-01  urban     1                         Wheat   0.6120 2018-08-01
#> 12: 2019-08-01  urban     2                   Wheat flour   3.0075 2018-08-01
#> 13: 2019-08-01  rural     1                         Wheat   0.9000 2019-08-01
#> 14: 2019-08-01  rural     1                         Wheat   0.9000 2019-07-01
#> 15: 2019-08-01  rural     1                         Wheat   0.9000 2018-08-01
#>         role  index
#>       <char>  <num>
#>  1:  current 126.77
#>  2:  current 123.19
#>  3:  current 108.06
#>  4:  current 109.66
#>  5: previous 124.95
#>  6: previous 118.77
#>  7: previous 108.38
#>  8: previous 108.26
#>  9: year_ago 114.58
#> 10: year_ago 109.39
#> 11: year_ago  99.37
#> 12: year_ago 100.47
#> 13:  current 107.00
#> 14: previous 106.00
#> 15: year_ago  99.00
```
