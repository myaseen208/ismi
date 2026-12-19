# Download a FRED series

Reads a series from FRED's public CSV interface (no API key) and caches
it. Missing values coded `"."` become `NA`.

## Usage

``` r
ismi_fred(id, cache_dir = tempdir(), refresh = FALSE)
```

## Arguments

- id:

  the FRED series identifier, for example `"PCEPI"`.

- cache_dir:

  the folder of the cached file (default a temporary folder).

- refresh:

  download again even when a cached copy exists.

## Value

A `data.table` with `date` and `value`.

## Examples

``` r
# \donttest{
if (curl::has_internet()) {
  pce <-
    ismi_fred(
        id        = "PCEPI"
      , cache_dir = tempdir()
      , refresh   = FALSE
      )
}
#> Warning: cannot open URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI': HTTP status was '403 Forbidden'
#> Error in utils::download.file(sprintf("https://fred.stlouisfed.org/graph/fredgraph.csv?id=%s",     id), f, quiet = TRUE, mode = "wb"): cannot open URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI'
# }
```
