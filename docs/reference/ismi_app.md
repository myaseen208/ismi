# The Inflation Shock Momentum Index in a web browser

`ismi_app()` starts the application of ismi. On the *Data* page, choose
the US PCE categories shipped with the package
([`ismi_us_pce`](https://myaseen208.com/ismi/reference/ismi_us_pce.md)),
a Pakistan-shaped simulated CPI, a simulated panel, or upload a CSV or
Excel file of category price indices and weights (long or wide; monthly
or quarterly). On the *Index* page, set every design choice of the
method (rolling or expanding window, benchmark, run rule, size
threshold, weight delay) and read the interpretation, the plots (index,
momentum shares, run shares, groups), the tables and the R code that
repeats the analysis. On the *Evaluate* page, run the tests of the paper
(in-sample regressions, local projections, out-of-sample OLS and ridge)
with the controls shipped for the US, the simulated controls, or an
uploaded file of predictors.

Every page opens with a short guide ("How to use this page": what the
page does, the steps, how to read the result, a tip), and every input
has an information icon that explains it. A *Guide* page gathers the
help of all pages, explains the export formats and lists the terms of
the method.

## Usage

``` r
ismi_app(launch.browser = interactive(), ...)

ismi_app_object()
```

## Arguments

- launch.browser:

  passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html): `TRUE`
  (default in an interactive session) opens the application in the web
  browser.

- ...:

  further arguments to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html), such
  as `port`.

## Value

`ismi_app()` is called for its side effect and returns the value of
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html) when the
application is closed; `ismi_app_object()` returns the application
object (for
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html),
[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)
or deployment on a server).

## Details

The application needs the suggested packages shiny, bslib (0.6.0 or
later) and DT (and readxl for Excel files, patchwork for the stacked
plot). Tables can be copied or saved as CSV or Excel, or as LaTeX code
with booktabs rules
([`ismi_table`](https://myaseen208.com/ismi/reference/ismi_table.md)).
Plots can be saved as a vector PDF (cairo), a PNG and, when tikzDevice
and a LaTeX engine are installed, as TikZ code for `\input{}` in LaTeX
([`ismi_save`](https://myaseen208.com/ismi/reference/ismi_save.md)). The
R code tab of every page repeats the analysis and ends with the lines
that export the figure and the table. The ridge comparisons take about
half a minute for the full US grid; leave them out for a quick look.

## References

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock
momentum. Federal Reserve Bank of San Francisco Working Paper 2026-10.
[doi:10.24148/wp2026-10](https://doi.org/10.24148/wp2026-10)

## See also

[`ismi`](https://myaseen208.com/ismi/reference/ismi.md),
[`ismi_evaluate`](https://myaseen208.com/ismi/reference/ismi_evaluate.md),
[`ismi_interpret`](https://myaseen208.com/ismi/reference/ismi_interpret.md),
[`ismi_save`](https://myaseen208.com/ismi/reference/ismi_save.md),
[`ismi_table`](https://myaseen208.com/ismi/reference/ismi_table.md)

## Examples

``` r
if (interactive()) {
  ismi_app(
      launch.browser = TRUE
    )
}
```
