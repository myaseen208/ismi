# Select the items at one level of a hierarchy

Keeps the nodes at depth `level` plus the leaves that stop above it, so
the selection covers the whole basket exactly once. The root has depth
0; a node's depth is its parent's plus one, except below *transparent*
nodes, which are skipped when counting levels (their children take their
place). For the US PCE table, level 4 with "Household consumption
expenditures (for services)" transparent gives the paper's level of
detail. Any classification works: a statistics office's item, subgroup,
group and total.

## Usage

``` r
ismi_select_level(hierarchy, level, transparent = NULL)
```

## Arguments

- hierarchy:

  a data frame with `id` and `parent` (`NA` for the root), and
  optionally `label` and `in_tree`; for example the result of
  [`ismi_infer_hierarchy`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md).

- level:

  the target depth.

- transparent:

  nodes skipped when counting levels: regular expressions matched
  against `label`, or ids.

## Value

The hierarchy as a `data.table` with the columns `n_kids`,
`transparent`, `depth` and `selected`.

## Examples

``` r
h <- data.frame(id = 1:6, parent = c(NA, 1, 1, 2, 2, 3),
                label = c("All items", "Food", "Energy", "Bread", "Milk", "Fuel"))
ismi_select_level(
    hierarchy   = h
  , level       = 2
  , transparent = NULL
  )
#>       id parent     label in_tree n_kids transparent depth selected
#>    <int>  <num>    <char>  <lgcl>  <int>      <lgcl> <int>   <lgcl>
#> 1:     1     NA All items    TRUE      2       FALSE     0    FALSE
#> 2:     2      1      Food    TRUE      2       FALSE     1    FALSE
#> 3:     3      1    Energy    TRUE      1       FALSE     1    FALSE
#> 4:     4      2     Bread    TRUE      0       FALSE     2     TRUE
#> 5:     5      2      Milk    TRUE      0       FALSE     2     TRUE
#> 6:     6      3      Fuel    TRUE      0       FALSE     2     TRUE
```
