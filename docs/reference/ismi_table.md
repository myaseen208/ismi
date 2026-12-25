# Publication table of a result (booktabs)

Formats a result of ismi, or any data frame or matrix, as a table for a
report: with `format = "latex"` a `tabular` with the rules of the LaTeX
package booktabs (`\toprule`, `\midrule`, `\bottomrule`, no vertical
lines), with `format = "html"` an HTML table, and with `format = "pipe"`
a Markdown table. In R Markdown and Quarto documents the table follows
the output format when `format = NULL`. The document must load the LaTeX
package booktabs (R Markdown and Quarto do so for PDF output).

Which table of a result is used:

- an index from [`ismi`](https://myaseen208.com/ismi/reference/ismi.md):
  `component = "index"` (default; date, \\S^+\_t\\, \\S^-\_t\\ and the
  index), `"summary"` or `"runs"`
  ([`ismi_run_shares`](https://myaseen208.com/ismi/reference/ismi_run_shares.md));

- an evaluation from
  [`ismi_evaluate`](https://myaseen208.com/ismi/reference/ismi_evaluate.md):
  `"insample"` (default; the regression table), `"ols"`, `"ridge"`,
  `"ridge_rw"`, `"alasso"`, `"alasso_rw"`
  ([`ismi_oos_table`](https://myaseen208.com/ismi/reference/ismi_oos_table.md))
  or `"lp"`;

- a bootstrap from
  [`ismi_block_bootstrap`](https://myaseen208.com/ismi/reference/ismi_block_bootstrap.md):
  its table of intervals;

- a regression table from
  [`ismi_reg_table`](https://myaseen208.com/ismi/reference/ismi_reg_table.md),
  a data frame, a `data.table` or a matrix: itself.

## Usage

``` r
ismi_table(
  x,
  columns = NULL,
  digits = 3L,
  caption = NULL,
  col_names = NULL,
  format = NULL,
  component = NULL,
  ...
)
```

## Arguments

- x:

  a result of ismi, a data frame or a matrix.

- columns:

  the columns to keep, in this order: names or positions (default
  `NULL`: all).

- digits:

  number of decimal places; one value for all numeric columns or one per
  column (default 3). Trailing zeros are kept, and columns of whole
  numbers are shown without decimals.

- caption:

  table caption (default `NULL`: none).

- col_names:

  column headings (default `NULL`: the column names). In LaTeX they are
  not escaped, so maths such as `"$S^{+}_{t}$"` can be used.

- format:

  `"latex"`, `"html"`, `"pipe"` or `NULL` (default: chosen by knitr from
  the output format of the document, `"pipe"` outside a document).

- component:

  for a result, the table to format (see Description); `NULL` for the
  default.

- ...:

  passed to
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html), for
  example `align` or `label`.

## Value

A `knitr_kable` object; printing it gives the table.

## See also

[`ismi_save`](https://myaseen208.com/ismi/reference/ismi_save.md) for
figures,
[`ismi_reg_table`](https://myaseen208.com/ismi/reference/ismi_reg_table.md),
[`ismi_oos_table`](https://myaseen208.com/ismi/reference/ismi_oos_table.md)

## Examples

``` r
if (requireNamespace("knitr", quietly = TRUE)) {
  sim <-
    ismi_simulate(
        n_months     = 300
      , n_categories = 20
      , seed         = 1
      )
  x <-
    ismi(
        prices  = sim$prices
      , dates   = sim$dates
      , weights = sim$expenditures
      , threads = 1
      )
  ismi_table(
      x         = x
    , component = "summary"
    , digits    = 3
    , col_names = c("Statistic", "$S^{+}_{t}$", "$S^{-}_{t}$", "ISMI")
    , format    = "latex"
    )
  ismi_table(
      x       = x
    , columns = c("date", "ISMI")
    , format  = "pipe"
    )
}
#> 
#> 
#> |date    |   ISMI|
#> |:-------|------:|
#> |1969-01 |  0.000|
#> |1969-02 | -0.038|
#> |1969-03 |  0.104|
#> |1969-04 | -0.009|
#> |1969-05 | -0.003|
#> |1969-06 |  0.006|
#> |1969-07 |  0.160|
#> |1969-08 |  0.073|
#> |1969-09 |  0.234|
#> |1969-10 |  0.277|
#> |1969-11 |  0.148|
#> |1969-12 |  0.079|
#> |1970-01 |  0.049|
#> |1970-02 |  0.013|
#> |1970-03 |  0.096|
#> |1970-04 |  0.061|
#> |1970-05 | -0.256|
#> |1970-06 | -0.233|
#> |1970-07 | -0.114|
#> |1970-08 |  0.058|
#> |1970-09 |  0.013|
#> |1970-10 | -0.115|
#> |1970-11 | -0.117|
#> |1970-12 |  0.132|
#> |1971-01 | -0.011|
#> |1971-02 | -0.052|
#> |1971-03 | -0.148|
#> |1971-04 | -0.243|
#> |1971-05 | -0.088|
#> |1971-06 | -0.437|
#> |1971-07 | -0.292|
#> |1971-08 | -0.373|
#> |1971-09 | -0.305|
#> |1971-10 | -0.209|
#> |1971-11 | -0.236|
#> |1971-12 | -0.220|
#> |1972-01 | -0.258|
#> |1972-02 | -0.196|
#> |1972-03 | -0.222|
#> |1972-04 | -0.489|
#> |1972-05 | -0.351|
#> |1972-06 | -0.456|
#> |1972-07 | -0.199|
#> |1972-08 | -0.046|
#> |1972-09 | -0.036|
#> |1972-10 | -0.068|
#> |1972-11 | -0.064|
#> |1972-12 |  0.071|
#> |1973-01 | -0.138|
#> |1973-02 |  0.005|
#> |1973-03 | -0.109|
#> |1973-04 |  0.120|
#> |1973-05 |  0.074|
#> |1973-06 |  0.026|
#> |1973-07 |  0.099|
#> |1973-08 |  0.081|
#> |1973-09 |  0.005|
#> |1973-10 | -0.150|
#> |1973-11 |  0.000|
#> |1973-12 |  0.145|
#> |1974-01 |  0.107|
#> |1974-02 | -0.095|
#> |1974-03 |  0.059|
#> |1974-04 |  0.200|
#> |1974-05 |  0.211|
#> |1974-06 |  0.078|
#> |1974-07 |  0.269|
#> |1974-08 |  0.213|
#> |1974-09 |  0.182|
#> |1974-10 |  0.077|
#> |1974-11 |  0.032|
#> |1974-12 |  0.227|
#> |1975-01 |  0.076|
#> |1975-02 |  0.202|
#> |1975-03 | -0.035|
#> |1975-04 | -0.006|
#> |1975-05 |  0.016|
#> |1975-06 | -0.160|
#> |1975-07 |  0.069|
#> |1975-08 | -0.053|
#> |1975-09 |  0.135|
#> |1975-10 |  0.022|
#> |1975-11 | -0.080|
#> |1975-12 | -0.067|
#> |1976-01 |  0.104|
#> |1976-02 |  0.001|
#> |1976-03 | -0.078|
#> |1976-04 |  0.182|
#> |1976-05 |  0.007|
#> |1976-06 |  0.076|
#> |1976-07 | -0.078|
#> |1976-08 |  0.076|
#> |1976-09 |  0.108|
#> |1976-10 | -0.223|
#> |1976-11 | -0.121|
#> |1976-12 |  0.059|
#> |1977-01 |  0.220|
#> |1977-02 |  0.280|
#> |1977-03 | -0.009|
#> |1977-04 | -0.111|
#> |1977-05 | -0.378|
#> |1977-06 | -0.307|
#> |1977-07 | -0.182|
#> |1977-08 | -0.104|
#> |1977-09 | -0.087|
#> |1977-10 | -0.095|
#> |1977-11 | -0.192|
#> |1977-12 |  0.042|
#> |1978-01 |  0.095|
#> |1978-02 | -0.006|
#> |1978-03 | -0.224|
#> |1978-04 | -0.260|
#> |1978-05 | -0.024|
#> |1978-06 | -0.067|
#> |1978-07 | -0.045|
#> |1978-08 |  0.037|
#> |1978-09 |  0.064|
#> |1978-10 | -0.056|
#> |1978-11 | -0.221|
#> |1978-12 | -0.346|
#> |1979-01 | -0.145|
#> |1979-02 | -0.150|
#> |1979-03 |  0.002|
#> |1979-04 | -0.090|
#> |1979-05 | -0.049|
#> |1979-06 | -0.055|
#> |1979-07 |  0.040|
#> |1979-08 | -0.129|
#> |1979-09 | -0.026|
#> |1979-10 | -0.058|
#> |1979-11 | -0.023|
#> |1979-12 |  0.088|
#> |1980-01 |  0.091|
#> |1980-02 |  0.136|
#> |1980-03 | -0.127|
#> |1980-04 |  0.049|
#> |1980-05 |  0.010|
#> |1980-06 |  0.069|
#> |1980-07 |  0.199|
#> |1980-08 | -0.037|
#> |1980-09 |  0.117|
#> |1980-10 |  0.184|
#> |1980-11 |  0.062|
#> |1980-12 |  0.081|
#> |1981-01 |  0.105|
#> |1981-02 |  0.124|
#> |1981-03 |  0.066|
#> |1981-04 | -0.021|
#> |1981-05 | -0.205|
#> |1981-06 | -0.053|
#> |1981-07 | -0.107|
#> |1981-08 | -0.041|
#> |1981-09 |  0.076|
#> |1981-10 |  0.095|
#> |1981-11 |  0.205|
#> |1981-12 |  0.033|
#> |1982-01 | -0.002|
#> |1982-02 | -0.093|
#> |1982-03 | -0.175|
#> |1982-04 | -0.271|
#> |1982-05 | -0.301|
#> |1982-06 | -0.351|
#> |1982-07 | -0.266|
#> |1982-08 | -0.128|
#> |1982-09 | -0.055|
#> |1982-10 | -0.235|
#> |1982-11 | -0.153|
#> |1982-12 | -0.223|
#> |1983-01 | -0.207|
#> |1983-02 | -0.140|
#> |1983-03 | -0.077|
#> |1983-04 | -0.053|
#> |1983-05 | -0.041|
#> |1983-06 | -0.035|
#> |1983-07 |  0.093|
#> |1983-08 | -0.011|
#> |1983-09 |  0.094|
#> |1983-10 |  0.138|
#> |1983-11 | -0.037|
#> |1983-12 |  0.040|
```
