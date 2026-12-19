# US PCE categories (BEA), January 1959 to September 2026

Monthly price indices and nominal expenditures of the 120 personal
consumption expenditure categories that
[`ismi_us_categories`](https://myaseen208.com/ismi/reference/ismi_us_categories.md)
selects from the BEA Underlying Detail tables 2.4.4U and 2.4.5U (the
fourth level of disaggregation, plus leaves that stop earlier; the
paper's hand selection has 130). Downloaded in December 2026; revised
data dated by reference month. "Less:" lines enter with negative
expenditures (`sign = -1`). Prices are rounded to 3 decimals and
expenditures to 0.1 million dollars, which leaves the index unchanged.

## Usage

``` r
ismi_us_pce
```

## Format

An [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md)
with expenditure weights:

- prices:

  an \\813 \times 120\\ matrix of chain-type price indices (2017 = 100);
  columns named `L<line>` by BEA line number.

- dates:

  the 813 months (`Date`).

- weights:

  the matching matrix of signed nominal expenditures (millions of
  dollars, annual rate; `NA` before a series starts).

- items:

  a data frame: `id`, `label` (the BEA description), `line`, `sign` and
  `group` (`"Goods"` or `"Services"`).

- hierarchy:

  the inferred hierarchy of table 2.4.5U with the depth and the
  selection of every line.

## Source

U.S. Bureau of Economic Analysis, National Income and Product Accounts,
Underlying Detail tables 2.4.4U and 2.4.5U,
<https://apps.bea.gov/iTable/>. The build script is `data-raw/us_data.R`
of the package source.

## Examples

``` r
ismi_us_pce
#> ismi_panel: 120 categories, 813 months (Jan 1959 to Sep 2026), expenditure weights
#>   5 categories start after the first period
head(ismi_us_pce$items)
#>    id                                             label line sign group
#> 1  L5                           New motor vehicles (55)    5    1 Goods
#> 2 L12         Net purchases of used motor vehicles (56)   12    1 Goods
#> 3 L20          Motor vehicle parts and accessories (58)   20    1 Goods
#> 4 L24    Furniture and furnishings (parts of 31 and 32)   24    1 Goods
#> 5 L29                 Household appliances (part of 33)   29    1 Goods
#> 6 L32 Glassware, tableware, and household utensils (34)   32    1 Goods
table(ismi_us_pce$items$group)
#> 
#>    Goods Services 
#>       32       88 
```
