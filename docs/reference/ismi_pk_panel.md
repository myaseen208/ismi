# A commodity panel from PBS monthly reviews

Combines the rows read by
[`ismi_pk_parse_review`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md)
from many reviews into one panel. Each month appears in up to three
reviews (as the current month, the previous month of the next review and
the year-earlier month a year later). The value of the month's own
review is used when available, then the later reviews (which carry
revisions); the largest relative difference between the sources of a
month is reported per commodity, as a check of the extraction. Group
rows are dropped; commodities are identified by their code, and the
basket weight is the one most often printed.

## Usage

``` r
ismi_pk_panel(
  parsed,
  area = c("urban", "rural"),
  prefer = c("current", "latest")
)
```

## Arguments

- parsed:

  a `data.table` from
  [`ismi_pk_parse_review`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md)
  (several reviews stacked).

- area:

  `"urban"` or `"rural"`.

- prefer:

  `"current"` (the month's own review first, the default) or `"latest"`
  (the latest review that prints the month).

## Value

An [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md)
(as from
[`ismi_pk_read`](https://myaseen208.com/ismi/reference/ismi_pk_read.md))
with an extra element `check` (per commodity: the number of months, the
months with more than one source and the largest relative difference).

## Examples

``` r
txt <- function(cur, prev, ya) c("Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities",
                                 sprintf("01 Wheat 0.6120 %.2f %.2f %.2f + 0.10 + 1.00", cur, prev, ya))
p <- rbind(ismi_pk_parse_review(txt(101, 100, 95), "2020-02", "urban"),
           ismi_pk_parse_review(txt(102, 101, 96), "2020-03", "urban"))
pk <-
  ismi_pk_panel(
      parsed = p
    , area   = c("urban", "rural")[1]
    , prefer = c("current", "latest")[1]
    )
pk$prices
#>         1
#>  [1,]  95
#>  [2,]  96
#>  [3,]  NA
#>  [4,]  NA
#>  [5,]  NA
#>  [6,]  NA
#>  [7,]  NA
#>  [8,]  NA
#>  [9,]  NA
#> [10,]  NA
#> [11,]  NA
#> [12,] 100
#> [13,] 101
#> [14,] 102
pk$check
#>     code months months_multi max_rel_diff
#>    <int>  <int>        <int>        <num>
#> 1:     1      5            1            0
```
