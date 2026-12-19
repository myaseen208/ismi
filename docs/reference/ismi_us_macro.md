# US predictors (FRED and Shiller), January 1959 to September 2026

The controls of the paper on the monthly grid of
[`ismi_us_pce`](https://myaseen208.com/ismi/reference/ismi_us_pce.md),
built by
[`ismi_us_controls`](https://myaseen208.com/ismi/reference/ismi_us_controls.md)
(see there for the definitions). The S&P 500 is Shiller's monthly
average of daily closes, extended after September 2023 with FRED's daily
`SP500` averaged by month.

## Usage

``` r
ismi_us_macro
```

## Format

A `data.table` with 813 rows: `date`, `p_pce`, `pi1`, `pi12`, `pi3`,
`infexp`, `unrate`, `oil`, `sp500`, `inc_growth`, `spread`, `tcu`,
`tcu_growth`, `ip_growth`, `rec`, `core12`, `trim12`.

## Source

Federal Reserve Bank of St. Louis, FRED (<https://fred.stlouisfed.org>):
PCEPI, PCEPILFE, PCETRIM12M159SFRBDAL, MICH, UNRATE, WTISPLC, GS10,
FEDFUNDS, TCU, INDPRO, USREC, DSPI, PCTR; R. J. Shiller, *ie_data.xls*
(<https://shillerdata.com>).

## Examples

``` r
summary(ismi_us_macro$pi12)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>  -1.466   1.663   2.591   3.286   4.172  11.595      12 
```
