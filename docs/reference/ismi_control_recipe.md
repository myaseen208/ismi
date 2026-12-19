# Ready-made control recipes

Recipes for
[`ismi_make_controls`](https://myaseen208.com/ismi/reference/ismi_make_controls.md);
they are plain lists, so entries can be added, dropped or edited.

- `"us"`: the controls of Lansing and Shapiro (2026) from the FRED
  series in `attr(, "fred")` plus an `SP500` column (see
  [`ismi_combine_series`](https://myaseen208.com/ismi/reference/ismi_combine_series.md)):
  `p_pce`, `pi1`, `pi12`, `pi3`, `infexp` (Michigan expectations; before
  1978 last month's 12-month inflation), `unrate`, `oil`, `sp500`,
  `inc_growth` (real disposable income less transfers), `spread`
  (10-year Treasury minus federal funds), `tcu`, `tcu_growth`,
  `ip_growth`, `rec`, `core12`, `trim12`.

- `"pk"`: Pakistan's analogues from the columns `cpi` and, when present,
  `policy_rate`, `infexp`, `pib10y`, `pkr_usd`, `kse100`, `lsm`, `oil`,
  `m2`, `remit`: inflation terms, the real policy rate, the term spread,
  and 12-month changes of the exchange rate, the KSE-100, large-scale
  manufacturing, oil, money and remittances.

- `"generic"`: inflation terms only, from a `cpi` column.

## Usage

``` r
ismi_control_recipe(which = c("us", "pk", "generic"))
```

## Arguments

- which:

  `"us"`, `"pk"` or `"generic"`.

## Value

A named list of formulas.

## Examples

``` r
r <-
  ismi_control_recipe(
      which = c("us", "pk", "generic")[2]
    )
names(r)
#>  [1] "cpi"          "pi1"          "pi12"         "pi3"          "infexp"      
#>  [6] "policy_rate"  "real_rate"    "spread"       "pkr_dep"      "kse_ret"     
#> [11] "lsm_growth"   "oil_growth"   "m2_growth"    "remit_growth"
```
