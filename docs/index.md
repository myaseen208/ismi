# ismi: Inflation Shock Momentum Index

Builds the Inflation Shock Momentum Index (ISMI) of Lansing and Shapiro
(2026, Federal Reserve Bank of San Francisco Working Paper 2026-10) from
any panel of category prices and weights, and reproduces the paper’s
analysis.

Website: <https://myaseen208.com/ismi/> (reference, vignettes, and every
vignette as PDF).

\\ \mathrm{ISMI}\_t = \sum_i \omega\_{i,t} M^+\_{i,t} - \sum_i
\omega\_{i,t} M^-\_{i,t}, \\

where \\M^\pm\_{i,t} = 1\\ when the last three residuals of category
\\i\\ from a rolling 10-year AR(1) are all positive (negative), and
\\\omega\_{i,t}\\ is its spending share in month \\t-1\\.

## Installation

``` r

install.packages("ismi_0.1.0.tar.gz", repos = NULL, type = "source")
```

The rolling fits are compiled (Rcpp, with OpenMP where available), so a
source install needs a compiler (Rtools on Windows, Xcode command line
tools on macOS).

## Example

``` r

library(ismi)
x <-
  ismi(
      prices = ismi_us_pce
    , start  = "1969-01-01"
    )
x
ismi_interpret(
    x = x
  )
ismi_plot(
    x         = x
  , inflation = ismi_us_macro[, c("date", "pi12")]
  , panel     = "both"
  )
ev <-
  ismi_evaluate(
      x        = x
    , data     = ismi_us_macro
    , price    = "p_pce"
    , controls = c("pi3", "unrate", "oil", "spread")
    , target   = "pi12"
    , parts    = c("insample", "lp", "ols")
    )
ev
ismi_app()
```

## What is included

| Area | Functions |
|----|----|
| Panels | [`ismi_panel()`](https://myaseen208.com/ismi/reference/ismi_panel.md), [`ismi_read_panel()`](https://myaseen208.com/ismi/reference/ismi_read_panel.md), [`ismi_panel_subset()`](https://myaseen208.com/ismi/reference/ismi_panel_subset.md), [`ismi_infer_hierarchy()`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md), [`ismi_select_level()`](https://myaseen208.com/ismi/reference/ismi_select_level.md) |
| Index | [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md), [`ismi_variant()`](https://myaseen208.com/ismi/reference/ismi_variant.md), [`ismi_by_group()`](https://myaseen208.com/ismi/reference/ismi_by_group.md), [`ismi_aggregate()`](https://myaseen208.com/ismi/reference/ismi_aggregate.md), [`ismi_run_shares()`](https://myaseen208.com/ismi/reference/ismi_run_shares.md) |
| Building blocks | [`ismi_inflation()`](https://myaseen208.com/ismi/reference/ismi_inflation.md), [`ismi_weights()`](https://myaseen208.com/ismi/reference/ismi_weights.md), [`ismi_benchmarks()`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md), [`ismi_rolling()`](https://myaseen208.com/ismi/reference/ismi_rolling.md), [`ismi_momentum()`](https://myaseen208.com/ismi/reference/ismi_momentum.md), [`ismi_weight_factor()`](https://myaseen208.com/ismi/reference/ismi_weight_factor.md), [`ismi_shares()`](https://myaseen208.com/ismi/reference/ismi_shares.md) |
| Evaluation | [`ismi_evaluate()`](https://myaseen208.com/ismi/reference/ismi_evaluate.md), [`ismi_interpret()`](https://myaseen208.com/ismi/reference/ismi_interpret.md), [`ismi_insample()`](https://myaseen208.com/ismi/reference/ismi_insample.md), [`ismi_ols()`](https://myaseen208.com/ismi/reference/ismi_ols.md), [`ismi_reg_table()`](https://myaseen208.com/ismi/reference/ismi_reg_table.md), [`ismi_lp_price()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md), [`ismi_lp_shock()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md), [`ismi_oos_ols()`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md), [`ismi_ridge_paths()`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md), [`ismi_ridge_select()`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md), [`ismi_oos_compare()`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md), [`ismi_oos_table()`](https://myaseen208.com/ismi/reference/ismi_oos_table.md), [`ismi_dm_test()`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md) |
| Robustness checks of the paper | [`ismi_block_bootstrap()`](https://myaseen208.com/ismi/reference/ismi_block_bootstrap.md) (footnote 16), [`ismi_oos_bootstrap()`](https://myaseen208.com/ismi/reference/ismi_oos_bootstrap.md) (footnote 20), [`ismi_oos_average()`](https://myaseen208.com/ismi/reference/ismi_oos_average.md) (Table A7) |
| Extensions (not in the paper) | [`ismi_alasso_paths()`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md), [`ismi_alasso_select()`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md) (adaptive lasso), [`ismi_gw_test()`](https://myaseen208.com/ismi/reference/ismi_gw_test.md) (Giacomini-White) |
| Predictors | [`ismi_read_series()`](https://myaseen208.com/ismi/reference/ismi_read_series.md), [`ismi_fetch_fred()`](https://myaseen208.com/ismi/reference/ismi_fetch_fred.md), [`ismi_align_series()`](https://myaseen208.com/ismi/reference/ismi_align_series.md), [`ismi_combine_series()`](https://myaseen208.com/ismi/reference/ismi_combine_series.md), [`ismi_make_controls()`](https://myaseen208.com/ismi/reference/ismi_make_controls.md), [`ismi_control_recipe()`](https://myaseen208.com/ismi/reference/ismi_control_recipe.md) |
| Theory | [`ismi_run_probability()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md), [`ismi_run_probability_markov()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md), [`ismi_ar2()`](https://myaseen208.com/ismi/reference/ismi_ar2.md), [`ismi_momentum_corr()`](https://myaseen208.com/ismi/reference/ismi_ar2.md), [`ismi_simulate()`](https://myaseen208.com/ismi/reference/ismi_simulate.md) |
| US data | `ismi_us_pce`, `ismi_us_macro`, [`ismi_us_load()`](https://myaseen208.com/ismi/reference/ismi_us_load.md), [`ismi_us_categories()`](https://myaseen208.com/ismi/reference/ismi_us_categories.md), [`ismi_us_controls()`](https://myaseen208.com/ismi/reference/ismi_us_controls.md), [`ismi_fred()`](https://myaseen208.com/ismi/reference/ismi_fred.md), [`ismi_bea_table()`](https://myaseen208.com/ismi/reference/ismi_bea_table.md), [`ismi_bea_matrix()`](https://myaseen208.com/ismi/reference/ismi_bea_matrix.md) |
| Pakistan | [`ismi_pk_download()`](https://myaseen208.com/ismi/reference/ismi_pk_download.md), [`ismi_pk_parse_review()`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md), [`ismi_pk_panel()`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md), [`ismi_pk_read()`](https://myaseen208.com/ismi/reference/ismi_pk_read.md), [`ismi_pk_controls()`](https://myaseen208.com/ismi/reference/ismi_pk_controls.md), [`ismi_pk_match_items()`](https://myaseen208.com/ismi/reference/ismi_pk_match_items.md), [`ismi_splice()`](https://myaseen208.com/ismi/reference/ismi_splice.md), [`ismi_pk_simulate()`](https://myaseen208.com/ismi/reference/ismi_pk_simulate.md) |
| Plots and tables | [`ismi_plot()`](https://myaseen208.com/ismi/reference/ismi_plot.md), [`ismi_plot_irf()`](https://myaseen208.com/ismi/reference/ismi_plot.md), [`ismi_plot_runs()`](https://myaseen208.com/ismi/reference/ismi_plot_runs.md), [`ismi_plot_groups()`](https://myaseen208.com/ismi/reference/ismi_plot_runs.md), [`theme_ismi()`](https://myaseen208.com/ismi/reference/theme_ismi.md), [`ismi_palette()`](https://myaseen208.com/ismi/reference/theme_ismi.md), [`ismi_save()`](https://myaseen208.com/ismi/reference/ismi_save.md) (PDF, TikZ, PNG), [`ismi_table()`](https://myaseen208.com/ismi/reference/ismi_table.md) (booktabs LaTeX, HTML, Markdown) |
| Application | [`ismi_app()`](https://myaseen208.com/ismi/reference/ismi_app.md), [`ismi_app_object()`](https://myaseen208.com/ismi/reference/ismi_app.md) |

## Figures and tables for papers

Every graph uses
[`theme_ismi()`](https://myaseen208.com/ismi/reference/theme_ismi.md): a
framed panel, inward ticks, no grid, and series that differ by line type
as well as colour.
[`ismi_save()`](https://myaseen208.com/ismi/reference/ismi_save.md)
picks the format from the file name: `.tex` gives TikZ code (LaTeX sets
the labels in the font of your paper, with \\S^{+}\_{t}\\ and
\\S^{-}\_{t}\\ in TeX), `.pdf` a vector PDF through `cairo_pdf`, `.png`
a bitmap.
[`ismi_table()`](https://myaseen208.com/ismi/reference/ismi_table.md)
writes any result, regression table or data frame as a LaTeX table with
booktabs rules.

``` r

ismi_save(
    plot   = ismi_plot(x = x, panel = "index")
  , file   = "ismi.tex"
  , width  = 6.5
  , height = 4
  )
ismi_table(
    x         = ev
  , component = "insample"
  , format    = "latex"
  )
```

## The application

[`ismi_app()`](https://myaseen208.com/ismi/reference/ismi_app.md) opens
the whole workflow in a web browser: load data, build the index,
evaluate it. Every page starts with a short guide, every input explains
itself, and each result comes with an interpretation, a plot (PDF, PNG
or TikZ), a table (CSV, Excel or booktabs LaTeX) and the R code that
repeats it. A Guide page brings the help of all pages together.

## Vignettes

Each vignette is installed as HTML and as PDF
(`browseVignettes("ismi")`).

1.  Getting started
2.  Theory of the index (every formula, with proofs and numerical
    checks)
3.  The index for the United States (the paper’s tables and figures on
    the shipped data)
4.  The index for Pakistan
5.  Speed and accuracy
6.  The index for any country (panels from files, quarterly data,
    classifications, method options, predictors)
7.  The ismi application

## Reference

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock
momentum. Federal Reserve Bank of San Francisco Working Paper 2026-10.
<https://doi.org/10.24148/wp2026-10>
