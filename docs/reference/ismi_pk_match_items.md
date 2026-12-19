# Match the commodities of two baskets by name

Proposes a mapping between the commodity lists of two CPI bases (for
example PBS 2007-08 and 2015-16) by normalized names: exact matches
first, then the closest name by generalized Levenshtein distance
relative to the name length. The result is meant to be checked and
edited before it is used with
[`ismi_splice`](https://myaseen208.com/ismi/reference/ismi_splice.md).

## Usage

``` r
ismi_pk_match_items(old, new, max_dist = 0.25)
```

## Arguments

- old, new:

  data frames with `code` and `item`, or panels
  ([`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md):
  their `items` with `id` and `label` are used).

- max_dist:

  the largest relative distance accepted (default 0.25).

## Value

A `data.table`: `new_code`, `new_item`, `old_code`, `old_item`,
`distance`, `exact`.

## Examples

``` r
ismi_pk_match_items(
    old      = data.frame(code = 1:3, item = c("Wheat", "Wheat Flour", "Rice Basmati")),
    new      = data.frame(code = 1:3, item = c("Wheat flour", "Wheat", "Rice")),
    max_dist = 0.5
  )
#>    new_code    new_item old_code    old_item distance  exact
#>       <int>      <char>    <int>      <char>    <num> <lgcl>
#> 1:        1 Wheat flour        2 Wheat Flour    0.000   TRUE
#> 2:        2       Wheat        1       Wheat    0.000   TRUE
#> 3:        3        Rice       NA        <NA>    0.667  FALSE
```
