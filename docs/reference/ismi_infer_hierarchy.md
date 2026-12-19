# Infer a table's hierarchy from the additivity of nominal values

Statistical tables are often published as an ordered list of lines
without their indentation (the BEA API, for example). This function
recovers the tree: the children of a line are the consecutive subtrees
right below it whose values add up to it, \$\$V\_{\mathrm{parent},t}
\approx \sum\_{c \in \mathrm{children}} s_c V\_{c,t},\$\$ with \\s_c =
-1\\ for lines whose label starts with "Less" and \\+1\\ otherwise.
Published values are rounded to `round_unit`, so a correct sum of \\k\\
children may miss its parent by about \\0.5(k + 1)\\ units; a set of
children matches when the sums agree, within \\0.6\\u\\(k + 1) + \tau
\|V\_{\mathrm{parent},t}\|\\, in at least `min_frac` of either all
periods in which the parent is reported (unreported children count as
zero: discontinued series) or the periods in which the parent and every
child are reported (detail that starts later than its parent). A match
of the second kind is accepted only if no match of the first kind
appears within three more siblings (a discontinued series followed by
its replacement). Negative components without a "Less" label are
allowed. Line 1 must be the grand total.

## Usage

``` r
ismi_infer_hierarchy(
  V,
  desc,
  tol_rel = 1e-05,
  round_unit = 1,
  min_frac = 0.9,
  n_months = 360,
  diag_file = NULL
)
```

## Arguments

- V:

  a lines \\\times\\ periods matrix of nominal values, in table order.

- desc:

  the line labels.

- tol_rel:

  the relative tolerance \\\tau\\ on top of rounding error.

- round_unit:

  the rounding unit \\u\\ of the published values (BEA: \$1 million).

- min_frac:

  the share of periods that must match.

- n_months:

  the number of most recent periods (in which line 1 is reported) used.

- diag_file:

  optional CSV file for a diagnostic table when the inference fails.

## Value

A `data.table`: `id` (the row), `label`, `sign`, `parent`, `n_kids`,
`in_tree`; ready for
[`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md).

## Examples

``` r
set.seed(1)
a <- 100 * exp(cumsum(stats::rnorm(60, 0, 0.01)))
b <- 50 * exp(cumsum(stats::rnorm(60, 0, 0.01)))
V <- round(rbind(a + b, a, b))
tr <-
  ismi_infer_hierarchy(
      V          = V
    , desc       = c("Total", "Goods", "Services")
    , tol_rel    = 1e-5
    , round_unit = 1
    , min_frac   = 0.9
    , n_months   = 360
    , diag_file  = NULL
    )
tr
#>       id    label  sign parent n_kids in_tree
#>    <int>   <char> <num>  <int>  <int>  <lgcl>
#> 1:     1    Total     1     NA      2    TRUE
#> 2:     2    Goods     1      1      0    TRUE
#> 3:     3 Services     1      1      0    TRUE
```
