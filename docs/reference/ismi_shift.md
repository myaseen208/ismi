# Lags and leads of a series

`ismi_shift()` moves a series by \\k\\ months: \\y_t = x\_{t-k}\\ (a lag
for \\k \> 0\\, a lead for \\k \< 0\\), padded with `NA`. `ismi_lags()`
returns the current values and lags \\0, \dots, L\\ of several columns,
named `var_L0`, ..., `var_L{L}`.

## Usage

``` r
ismi_shift(x, k)

ismi_lags(data, vars, L)
```

## Arguments

- x:

  a vector.

- k:

  the shift.

- data:

  a data frame.

- vars:

  column names.

- L:

  the number of lags.

## Value

`ismi_shift()`: a vector of the same length. `ismi_lags()`: a
`data.table`.

## Examples

``` r
ismi_shift(
    x = 1:6
  , k = 2
  )
#> [1] NA NA  1  2  3  4
ismi_lags(
    data = data.frame(a = 1:5, b = 11:15)
  , vars = c("a", "b")
  , L    = 1
  )
#>     a_L0  a_L1  b_L0  b_L1
#>    <int> <int> <int> <int>
#> 1:     1    NA    11    NA
#> 2:     2     1    12    11
#> 3:     3     2    13    12
#> 4:     4     3    14    13
#> 5:     5     4    15    14
```
