# Category weights dated \\t - \ell\\

The weight of category \\i\\ in period \\t\\ is its share in period
\\t - \ell\\ (\\\ell = 1\\ in the paper): \$\$\omega\_{i,t} =
\frac{E\_{i,t-\ell}}{\sum\_{j=1}^N E\_{j,t-\ell}}.\$\$ The amounts
\\E\_{i,t}\\ depend on `type`:

- `"expenditure"`: nominal expenditures (or shares), one per period, as
  in the US PCE data. "Less:" categories carry negative expenditures, so
  the shares still add up to the total.

- `"basket"`: a fixed-basket (Laspeyres) index such as most consumer
  price indices. With basket weights \\w_i\\ (base period \\b\\, indices
  equal to `base` there), the index implies \\E\_{i,t} \propto w_i
  P\_{i,t} / P\_{i,b}\\, the effective weight of each item in period
  \\t\\: the monthly change of the index is the average of the item
  changes with these weights.

- `"equal"`: \\E\_{i,t} = 1\\ for every category with a price.

- `"custom"`: a \\T \times N\\ matrix of weights used as given.

Missing values get weight zero; every row is normalized to sum to one.

## Usage

``` r
ismi_weights(
  weights,
  prices = NULL,
  type = c("expenditure", "basket", "equal", "custom"),
  base = 100,
  lag = 1L
)
```

## Arguments

- weights:

  a \\T \times N\\ matrix (`"expenditure"`, `"custom"`), a length-\\N\\
  vector of basket weights (`"basket"`), or `NULL` (`"equal"`).

- prices:

  the \\T \times N\\ price indices (for `"basket"` and `"equal"`).

- type:

  `"expenditure"`, `"basket"`, `"equal"` or `"custom"`.

- base:

  the value of the indices in the base period (default 100).

- lag:

  the delay \\\ell\\ in periods (default 1).

## Value

A \\T \times N\\ matrix of weights; the first `lag` rows are `NA`.

## Examples

``` r
P <- cbind(c(100, 200, 200), c(100, 100, 100))
ismi_weights(
    weights = c(0.5, 0.5)
  , prices  = P
  , type    = c("expenditure", "basket", "equal", "custom")[2]
  , base    = 100
  , lag     = 1
  )
#>           [,1]      [,2]
#> [1,]        NA        NA
#> [2,] 0.5000000 0.5000000
#> [3,] 0.6666667 0.3333333
```
