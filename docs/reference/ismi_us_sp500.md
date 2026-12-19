# The S&P 500 monthly average: Shiller's data extended with FRED

Shiller's `ie_data.xls` gives the monthly average of daily closes back
to 1871; FRED's daily `SP500`, averaged by month, covers the recent
years (the Yale copy ends in 2023). FRED is used for every month it
covers in full and Shiller's series elsewhere; the median ratio of the
two over their overlap is reported (it should be close to 1).

## Usage

``` r
ismi_us_sp500(shiller_file, grid, cache_dir = tempdir())
```

## Arguments

- shiller_file:

  the path of `ie_data.xls`.

- grid:

  the months.

- cache_dir:

  the folder of the FRED download.

## Value

A numeric vector aligned with `grid`.

## Examples

``` r
# \donttest{
f <- "ie_data.xls"
if (file.exists(f)) {
  sp <-
    ismi_us_sp500(
        shiller_file = f
      , grid         = ismi_months("1959-01-01", "2026-09-01")
      , cache_dir    = tempdir()
      )
}
# }
```
