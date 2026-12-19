# A regression table

Coefficients with stars (`**` \\p \< 0.05\\, `*` \\p \< 0.10\\) and
standard errors in parentheses below, then \\N\\, \\R^2\\ and adjusted
\\R^2\\, as in the tables of the paper.

## Usage

``` r
ismi_reg_table(res, rows, labels = rows, extra = list())
```

## Arguments

- res:

  a list of
  [`ismi_ols`](https://myaseen208.com/ismi/reference/ismi_ols.md)
  results (the columns).

- rows:

  the coefficient names shown.

- labels:

  their row labels.

- extra:

  a named list of extra rows (character vectors, one entry per column).

## Value

A character matrix.

## Examples

``` r
set.seed(1)
d <- data.frame(y = stats::rnorm(100), x = stats::rnorm(100), z = stats::rnorm(100))
r <- list(ismi_ols(d, "y", "x", "iid"), ismi_ols(d, "y", c("x", "z"), "iid"))
ismi_reg_table(
    res    = r
  , rows   = c("x", "z")
  , labels = c("X", "Z")
  , extra  = list(Controls = c("No", "Yes"))
  )
#>                    (1)       (2)      
#> [1,] "X"           "-0.001"  "-0.000" 
#> [2,] ""            "(0.095)" "(0.095)"
#> [3,] "Z"           ""        "0.016"  
#> [4,] ""            ""        "(0.088)"
#> [5,] "N"           "100"     "100"    
#> [6,] "R2"          "0.000"   "0.000"  
#> [7,] "Adjusted R2" "-0.010"  "-0.020" 
#> [8,] "Controls"    "No"      "Yes"    
```
