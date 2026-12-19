# US PCE categories from the BEA (prices and expenditures)

The source adapter for the United States. Downloads the BEA Underlying
Detail tables 2.4.4U (price indices) and 2.4.5U (nominal expenditures),
infers the hierarchy of the table from the additivity of the
expenditures
([`ismi_infer_hierarchy`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md))
and keeps the categories at the fourth level of disaggregation plus the
leaves that stop earlier
([`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md);
the paper's level of detail). "Less:" lines enter with negative
expenditures, so the shares add up to total PCE. An `override` table
(columns `line`, `selected`) replaces the automatic selection. For other
countries use
[`ismi_read_panel`](https://myaseen208.com/ismi/reference/ismi_read_panel.md).

## Usage

``` r
ismi_us_categories(
  grid,
  key = Sys.getenv("BEA_API_KEY"),
  cache_dir = tempdir(),
  depth = 4L,
  transparent = "^Household consumption expenditures",
  override = NULL
)
```

## Arguments

- grid:

  the months.

- key:

  the BEA API key.

- cache_dir:

  the folder of the downloads.

- depth, transparent:

  passed to
  [`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md)
  (as `level` and `transparent`).

- override:

  optional data frame with `line` and `selected`.

## Value

An [`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md)
with expenditure weights; `items` has `id` (`"L"` and the BEA line
number), `label`, `line`, `sign` and `group` (goods or services), and
`hierarchy` the whole table with the selection.

## Examples

``` r
# \donttest{
if (nzchar(Sys.getenv("BEA_API_KEY"))) {
  us <-
    ismi_us_categories(
        grid        = ismi_months("1959-01-01", "2026-09-01")
      , key         = Sys.getenv("BEA_API_KEY")
      , cache_dir   = tempdir()
      , depth       = 4
      , transparent = "^Household consumption expenditures"
      , override    = NULL
      )
}
# }
```
