# Long BEA table to a lines x months matrix

Long BEA table to a lines x months matrix

## Usage

``` r
ismi_bea_matrix(d, grid)
```

## Arguments

- d:

  Output of
  [`ismi_bea_table`](https://myaseen208.com/ismi/reference/ismi_bea_table.md).

- grid:

  Monthly `Date` vector; months outside it are dropped.

## Value

List with `M` (lines x months), `lines`, `desc`.

## Examples

``` r
d <-
  data.table::data.table(
      line  = c(1L, 1L, 2L)
    , desc  = c("PCE", "PCE", "Goods")
    , date  = as.Date(c("2024-01-01", "2024-02-01", "2024-01-01"))
    , value = c(10, 11, 4)
    )
ismi_bea_matrix(
    d    = d
  , grid = ismi_months("2024-01-01", n = 2)
  )
#> $M
#>      [,1] [,2]
#> [1,]   10   11
#> [2,]    4   NA
#> 
#> $lines
#> [1] 1 2
#> 
#> $desc
#> [1] "PCE"   "Goods"
#> 
```
