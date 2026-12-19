# Link an older index series to a newer base

Splices an index on an older base (for example PBS base 2007-08) to a
newer one (base 2015-16) by the ratio of their means over the overlap:
\\\tilde P^{\mathrm{old}}\_t = P^{\mathrm{old}}\_t \cdot \bar
P^{\mathrm{new}}\_O / \bar P^{\mathrm{old}}\_O\\, used before the first
month of the new series. Column by column for matrices whose columns are
matched (see
[`ismi_pk_match_items`](https://myaseen208.com/ismi/reference/ismi_pk_match_items.md)
for matching the commodities of two baskets). Monthly inflation of the
linked series is that of the old series before the link and of the new
series after it.

## Usage

``` r
ismi_splice(new, old, overlap)
```

## Arguments

- new, old:

  vectors or matrices on the same monthly grid.

- overlap:

  the linking months (logical or integer index).

## Value

The spliced series, with the shape of `new`.

## Examples

``` r
new <- c(NA, NA, 100, 102, 104)
old <- c(180, 185, 190, 194, NA)
ismi_splice(
    new     = new
  , old     = old
  , overlap = 3:4
  )
#> [1]  94.68750  97.31771 100.00000 102.00000 104.00000
```
