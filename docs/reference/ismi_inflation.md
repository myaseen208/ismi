# Category inflation rates

Inflation of every category from its price index, \$\$\pi\_{i,t} = s
\\\\\log P\_{i,t} - \log P\_{i,t-1}\\\$\$ (`method = "log"`, the
default), or \\s\\(P\_{i,t}/P\_{i,t-1} - 1)\\ (`method = "simple"`).
With \\s = 100\\m\\, where \\m\\ is the number of periods per year (1200
for monthly data, 400 for quarterly data), inflation is in annualized
percent. The scale does not change the sign of a benchmark residual, so
it does not change the index.

## Usage

``` r
ismi_inflation(prices, scale = 1200, method = c("log", "simple"))
```

## Arguments

- prices:

  a \\T \times N\\ matrix (or data frame) of price indices, one row per
  period.

- scale:

  the multiplier \\s\\ (default 1200).

- method:

  `"log"` or `"simple"`.

## Value

A \\T \times N\\ matrix; the first row is `NA`.

## Examples

``` r
P <- cbind(a = c(100, 101, 103), b = c(100, 99, 99))
ismi_inflation(
    prices = P
  , scale  = 1200
  , method = c("log", "simple")[1]
  )
#>             a        b
#> [1,]       NA       NA
#> [2,] 11.94040 -12.0604
#> [3,] 23.53017   0.0000
```
