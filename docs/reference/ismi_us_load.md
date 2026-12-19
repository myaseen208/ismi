# Load US data downloaded earlier

Loads the US categories and controls from a folder of earlier downloads,
without going online when the files are there. The folder may hold the
processed files `categories.rds` and `macro.rds` (as written by the
replication scripts, directly or under `processed/`), or the raw
downloads (`bea_U20404.rds`, `bea_U20405.rds`, `fred_<id>.csv` and
optionally `ie_data.xls`, directly or under `raw/`), from which they are
built with
[`ismi_us_categories`](https://myaseen208.com/ismi/reference/ismi_us_categories.md)
and
[`ismi_us_controls`](https://myaseen208.com/ismi/reference/ismi_us_controls.md).
Raw files that are missing are downloaded into the raw folder (the BEA
tables need a key).

## Usage

``` r
ismi_us_load(
  dir,
  grid = ismi_months("1959-01-01", "2026-09-01"),
  override = NULL
)
```

## Arguments

- dir:

  the folder (for example the `data` folder of the replication project).

- grid:

  the months (default January 1959 to September 2026, the sample of the
  paper).

- override:

  optional data frame with `line` and `selected` (see
  [`ismi_us_categories`](https://myaseen208.com/ismi/reference/ismi_us_categories.md)).

## Value

A list: `panel` (an
[`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md)) and
`macro` (a `data.table`).

## Examples

``` r
# \donttest{
d <- file.path("ismi_replication", "data")
if (dir.exists(d)) {
  us <-
    ismi_us_load(
        dir      = d
      , grid     = ismi_months("1959-01-01", "2026-09-01")
      , override = NULL
      )
}
# }
```
