# US predictors (defined below equation 9 of the paper)

Downloads the FRED series and builds the controls of the paper on a
monthly grid:

- `p_pce` (PCE price index), `pi1` \\= 1200\\\Delta\log p_t\\, `pi3` \\=
  100\\(p_t/p\_{t-3})^4 - 1\\\\, `pi12` \\= 100(p_t/p\_{t-12} - 1)\\;

- `infexp` (Michigan median one-year expectation; before 1978 the
  previous month's `pi12`);

- `unrate`, `oil` (WTI, level), `sp500` (level,
  [`ismi_us_sp500`](https://myaseen208.com/ismi/reference/ismi_us_sp500.md)),
  `inc_growth` (12-month growth of real disposable income excluding
  transfers, \\(\mathrm{DSPI} - \mathrm{PCTR})/\mathrm{PCEPI}\\),
  `spread` (10-year Treasury minus federal funds), `tcu`, `tcu_growth`
  (monthly), `ip_growth` (12-month), `rec` (NBER);

- `core12` (core PCE) and `trim12` (Dallas Fed trimmed mean), for the
  robustness checks.

## Usage

``` r
ismi_us_controls(grid, shiller_file = NULL, cache_dir = tempdir())
```

## Arguments

- grid:

  the months.

- shiller_file:

  the path of Shiller's `ie_data.xls` (`NULL`: FRED's S&P 500 only).

- cache_dir:

  the folder of the downloads.

## Value

A `data.table` on `grid`.

## Examples

``` r
# \donttest{
if (curl::has_internet()) {
  ctrl <-
    ismi_us_controls(
        grid         = ismi_months("2015-01-01", "2024-12-01")
      , shiller_file = NULL
      , cache_dir    = tempdir()
      )
}
#> Warning: cannot open URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI': HTTP status was '403 Forbidden'
#> Error in utils::download.file(sprintf("https://fred.stlouisfed.org/graph/fredgraph.csv?id=%s",     id), f, quiet = TRUE, mode = "wb"): cannot open URL 'https://fred.stlouisfed.org/graph/fredgraph.csv?id=PCEPI'
# }
```
