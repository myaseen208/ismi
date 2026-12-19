# Several FRED series in one table

Reads FRED series
([`ismi_fred`](https://myaseen208.com/ismi/reference/ismi_fred.md),
cached, no API key) and merges them by date at their native frequency;
put them on a grid with
[`ismi_align_series`](https://myaseen208.com/ismi/reference/ismi_align_series.md).

## Usage

``` r
ismi_fetch_fred(ids, cache_dir = tempdir())
```

## Arguments

- ids:

  FRED series identifiers.

- cache_dir:

  the folder of the cached files.

## Value

A `data.table`: `date` and one column per series.

## Examples

``` r
# \donttest{
if (curl::has_internet()) {
  f <-
    tryCatch(
        ismi_fetch_fred(
            ids       = c("PCEPI", "UNRATE")
          , cache_dir = tempdir()
          )
      , error = function(e) message(conditionMessage(e))
      )
}
#> ismi_fred(): could not download the FRED series PCEPI (URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI': status was 'Stream error in the HTTP/2 framing layer'). Check the internet connection, or download https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI by hand and pass its folder as cache_dir.
# }
```
