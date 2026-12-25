# Plain-language reading of an index or an evaluation

Turns the numbers into sentences: a headline, findings, cautions and a
short guide to reading them. Used by
[`ismi_app`](https://myaseen208.com/ismi/reference/ismi_app.md) and
useful in reports.

- For an `"ismi"` object: the latest value and its percentile in the
  history of the index, the change over the last year, the latest shares
  \\S^+\\ and \\S^-\\, the share of category-periods in runs against the
  \\2^{-k}\\ expected from independent shocks (consecutive rule without
  a threshold), and the length of the sample.

- For an `"ismi_eval"` object: the in-sample coefficient of the index
  with controls at each horizon and its significance, the peak price
  response in the local projections, and the share of out-of-sample
  comparisons that the index wins.

The sentences describe the estimates; they are not forecasts.

## Usage

``` r
ismi_interpret(x, ...)

# S3 method for class 'ismi'
ismi_interpret(x, ...)

# S3 method for class 'ismi_eval'
ismi_interpret(x, ...)

# S3 method for class 'ismi_interpretation'
format(x, width = getOption("width", 80L), ...)

# S3 method for class 'ismi_interpretation'
print(x, ...)
```

## Arguments

- x:

  an `"ismi"` or `"ismi_eval"` object.

- ...:

  ignored.

- width:

  the line width for wrapping (default: the console width,
  `getOption("width")`).

## Value

A list of class `"ismi_interpretation"`: `headline`, `findings`,
`cautions`, `guide`. [`format()`](https://rdrr.io/r/base/format.html)
gives the text lines; [`print()`](https://rdrr.io/r/base/print.html)
shows them.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
ismi_interpret(
    x = x
  )
#> In Dec 1983 the index is 0.04: no clear momentum in category inflation
#> (percentile 65 of its history).
#> 
#> Findings:
#>   13% of the basket is in a run of positive shocks and 9% in a run of negative
#>   shocks.
#>   A year earlier the index was -0.22, so it has risen by 0.26.
#>   Over Jan 1969 to Dec 1983 it averaged -0.04 and ranged from -0.49 to 0.28.
#>   Category-months in runs: 0.107 positive and 0.142 negative, against 0.125
#>   each with independent shocks.
#> 
#> Cautions:
#>   With 20 categories the index moves in steps; each category weighs a lot.
#> 
#> The index is the share of the basket whose inflation has come in above its own
#> benchmark in each of the last k periods, minus the share that has come in
#> below. It runs from -1 to 1; values near zero mean no common direction. It
#> measures how widespread persistent surprises are, not how large they are.
```
