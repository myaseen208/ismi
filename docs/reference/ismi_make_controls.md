# Build control variables from a recipe

A recipe is a named list of one-sided formulas over raw series. Each
formula is evaluated with the raw series as variables and these helpers,
all aware of the frequency (\\m\\ periods per year):

- `yoy(x)`: the change over one year, \\100(x_t/x\_{t-m} - 1)\\;

- `growth(x, n = 1)`: \\100(x_t/x\_{t-n} - 1)\\;

- `ann(x, n)`: the annualized change over \\n\\ periods,
  \\100\\(x_t/x\_{t-n})^{m/n} - 1\\\\;

- `dlog(x)`: \\100\\m\\\Delta\log x_t\\;

- `lagged(x, n = 1)`: \\x\_{t-n}\\;

- `use_before(x, y, date0)`: `y` before `date0` or where `x` is missing,
  `x` otherwise;

- `coalesce(x, y)`: `x`, with `y` where `x` is missing;

- `optional("name")`: the series if `raw` has it, else `NA` (so a
  fallback can take over);

- `date`: the periods.

Formulas that use a series missing from `raw` are skipped with a
message, so one recipe works with whatever series are available.

## Usage

``` r
ismi_make_controls(raw, recipe, freq = c("month", "quarter"), keep_raw = FALSE)
```

## Arguments

- raw:

  a data frame with `date` and the raw series (for example from
  [`ismi_align_series`](https://myaseen208.com/ismi/reference/ismi_align_series.md)).

- recipe:

  a named list of formulas, for example from
  [`ismi_control_recipe`](https://myaseen208.com/ismi/reference/ismi_control_recipe.md).

- freq:

  `"month"` or `"quarter"`.

- keep_raw:

  also return the raw series.

## Value

A `data.table`: `date` and one column per recipe entry.

## Examples

``` r
raw <-
  data.frame(
      date = ismi_months("2000-01-01", "2003-12-01")
    , CPI  = 100 * 1.003^(0:47)
    , RATE = 5
    )
ismi_make_controls(
    raw      = raw
  , recipe   = list(infl = ~ yoy(CPI), real_rate = ~ RATE - yoy(CPI))
  , freq     = "month"
  , keep_raw = FALSE
  )[13:15]
#>          date     infl real_rate
#>        <Date>    <num>     <num>
#> 1: 2001-01-01 3.659998  1.340002
#> 2: 2001-02-01 3.659998  1.340002
#> 3: 2001-03-01 3.659998  1.340002
```
