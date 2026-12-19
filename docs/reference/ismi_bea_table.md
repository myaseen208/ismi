# Download a BEA NIPA Underlying Detail table (monthly)

Requests the table through the BEA API in chunks of years (to stay under
response-size limits) and caches the result as an `.rds` file.

## Usage

``` r
ismi_bea_table(
  table,
  key = Sys.getenv("BEA_API_KEY"),
  years,
  cache_dir,
  chunk = 8
)
```

## Arguments

- table:

  Table name, e.g. `"U20404"` (PCE prices) or `"U20405"` (PCE).

- key:

  BEA API key (free at <https://apps.bea.gov/API/signup/>).

- years:

  Integer vector of years.

- cache_dir:

  Folder for the cached download.

- chunk:

  Years per request.

## Value

Long `data.table`: line, desc, series, date, value.

## Examples

``` r
# \donttest{
if (nzchar(Sys.getenv("BEA_API_KEY"))) {
  d <-
    ismi_bea_table(
        table     = c("U20404", "U20405")[1]
      , key       = Sys.getenv("BEA_API_KEY")
      , years     = 2024:2025
      , cache_dir = tempdir()
      , chunk     = 8
      )
}
# }
```
