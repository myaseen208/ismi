# A panel of category prices and weights

The common input of
[`ismi`](https://myaseen208.com/ismi/reference/ismi.md): price indices
of \\N\\ categories over \\T\\ regular periods (months or quarters),
with their weights. Any country and any source: the US PCE categories of
the BEA
([`ismi_us_pce`](https://myaseen208.com/ismi/reference/ismi_us_pce.md),
[`ismi_us_categories`](https://myaseen208.com/ismi/reference/ismi_us_categories.md)),
a statistics office's CPI file
([`ismi_read_panel`](https://myaseen208.com/ismi/reference/ismi_read_panel.md)),
or the PBS monthly reviews
([`ismi_pk_panel`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md)).

The weights depend on `weight_type` (see
[`ismi_weights`](https://myaseen208.com/ismi/reference/ismi_weights.md)):

- `"expenditure"`: a \\T \times N\\ matrix of nominal spending or
  shares;

- `"basket"`: \\N\\ fixed basket weights of a Laspeyres index, with
  prices equal to 100 in the base period;

- `"equal"`: no weights (every category with a price counts the same);

- `"custom"`: a \\T \times N\\ matrix used as given.

## Usage

``` r
ismi_panel(
  prices,
  dates,
  weights = NULL,
  weight_type = c("expenditure", "basket", "equal", "custom"),
  items = NULL,
  freq = NULL,
  hierarchy = NULL
)

# S3 method for class 'ismi_panel'
print(x, ...)

# S3 method for class 'ismi_panel'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- prices:

  a \\T \times N\\ matrix of price indices (columns: categories).

- dates:

  the \\T\\ periods (first day of each month or quarter), without gaps.

- weights:

  the weights, see above.

- weight_type:

  `"expenditure"`, `"basket"`, `"equal"` or `"custom"`.

- items:

  optional data frame describing the columns (`id`, `label`, and any
  other columns such as a group or a code).

- freq:

  `"month"` or `"quarter"` (default: inferred from `dates`).

- hierarchy:

  optional hierarchy of the items (see
  [`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md)).

- x:

  an `"ismi_panel"`.

- ...:

  ignored.

- row.names, optional:

  ignored.

## Value

An object of class `"ismi_panel"`: a list with `prices`, `dates`,
`weights`, `weight_type`, `items`, `freq`, `hierarchy`.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
it in long form (`date`, `item`, `label`, `weight`, `index`), which
[`ismi_read_panel`](https://myaseen208.com/ismi/reference/ismi_read_panel.md)
reads back.

## Examples

``` r
P <- cbind(bread = c(100, 101, 103, 104), fuel = c(100, 98, 99, 105))
pn <-
  ismi_panel(
      prices      = P
    , dates       = ismi_months("2020-01-01", n = 4)
    , weights     = c(60, 40)
    , weight_type = c("expenditure", "basket", "equal", "custom")[2]
    , items       = NULL
    , freq        = "month"
    , hierarchy   = NULL
    )
pn
#> ismi_panel: 2 categories, 4 months (Jan 2020 to Apr 2020), basket weights
#>   basket weights add up to 100
as.data.frame(pn)
#>      date  item label weight index
#> 1 2020-01 bread bread     60   100
#> 2 2020-02 bread bread     60   101
#> 3 2020-03 bread bread     60   103
#> 4 2020-04 bread bread     60   104
#> 5 2020-01  fuel  fuel     40   100
#> 6 2020-02  fuel  fuel     40    98
#> 7 2020-03  fuel  fuel     40    99
#> 8 2020-04  fuel  fuel     40   105
```
