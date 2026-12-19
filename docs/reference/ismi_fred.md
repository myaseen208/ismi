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
    tryCatch(
        ismi_fred(
            id        = "PCEPI"
          , cache_dir = tempdir()
          , refresh   = FALSE
          )
      , error = function(e) message(conditionMessage(e))
      )
}
#> ismi_fred(): could not download the FRED series PCEPI (URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI': status was 'Stream error in the HTTP/2 framing layer'). Check the internet connection, or download https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI by hand and pass its folder as cache_dir.
# }
```
