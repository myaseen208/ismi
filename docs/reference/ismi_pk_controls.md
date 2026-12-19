# Pakistan predictors

Reads a monthly file of Pakistan predictors (template:
`system.file("templates", "pk_controls_template.csv", package = "ismi")`)
with `date` and `cpi` (the headline index of the same area as the
commodity panel) and, when present, `policy_rate` (SBP), `infexp`
(SBP-IBA survey), `pib10y` (10-year PIB yield), `pkr_usd`, `kse100`,
`lsm`, `oil`, `m2`, `remit`, and builds the analogues of the paper's
controls with
[`ismi_make_controls`](https://myaseen208.com/ismi/reference/ismi_make_controls.md)
and `ismi_control_recipe("pk")`: `pi1` \\= 1200\\\Delta\log
\mathrm{cpi}\\, `pi3`, `pi12` from `cpi`; `infexp` (last month's `pi12`
where the survey is missing); `real_rate` (`policy_rate` minus `pi12`);
`spread` (`pib10y` minus `policy_rate`); and the 12-month changes
`pkr_dep`, `kse_ret`, `lsm_growth`, `oil_growth`, `m2_growth`,
`remit_growth`. Series that are missing are skipped.

## Usage

``` r
ismi_pk_controls(file)
```

## Arguments

- file:

  a CSV file, or a data frame with the same columns.

## Value

A `data.table`: the raw columns and the controls.

## Examples

``` r
f <- system.file("templates", "pk_controls_template.csv", package = "ismi")
ismi_pk_controls(
    file = f
  )
#>          date   cpi policy_rate infexp pkr_usd kse100   lsm   oil    m2
#>        <Date> <num>       <num>  <num>   <num>  <int> <num> <num> <int>
#> 1: 2016-07-01 100.0        5.75     NA   104.7  38000 100.0  44.9 12500
#> 2: 2016-08-01 100.3        5.75     NA   104.8  39800 101.2  45.6 12550
#>         pi1  pi12   pi3 real_rate pkr_dep kse_ret lsm_growth oil_growth
#>       <num> <num> <num>     <num>   <num>   <num>      <num>      <num>
#> 1:       NA    NA    NA        NA      NA      NA         NA         NA
#> 2: 3.594611    NA    NA        NA      NA      NA         NA         NA
#>    m2_growth
#>        <num>
#> 1:        NA
#> 2:        NA
```
