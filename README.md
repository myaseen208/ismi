# ismi: Inflation Shock Momentum Index

Builds the Inflation Shock Momentum Index (ISMI) of Lansing and Shapiro (2026, Federal Reserve Bank of San Francisco
Working Paper 2026-10) from any panel of category prices and weights, and reproduces the paper's analysis.

Website: <https://myaseen208.com/ismi/> (reference, vignettes, and every vignette as PDF).

$$
\mathrm{ISMI}_t = \sum_i \omega_{i,t} M^+_{i,t} - \sum_i \omega_{i,t} M^-_{i,t},
$$

where $M^\pm_{i,t} = 1$ when the last three residuals of category $i$ from a rolling 10-year AR(1) are all positive
(negative), and $\omega_{i,t}$ is its spending share in month $t-1$.

## Installation

```r
install.packages("ismi_0.1.0.tar.gz", repos = NULL, type = "source")
```

The rolling fits are compiled (Rcpp, with OpenMP where available), so a source install needs a compiler
(Rtools on Windows, Xcode command line tools on macOS).

## Example

```r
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
|---|---|
| Panels | `ismi_panel()`, `ismi_read_panel()`, `ismi_panel_subset()`, `ismi_infer_hierarchy()`, `ismi_select_level()` |
| Index | `ismi()`, `ismi_variant()`, `ismi_by_group()`, `ismi_aggregate()`, `ismi_run_shares()` |
| Building blocks | `ismi_inflation()`, `ismi_weights()`, `ismi_benchmarks()`, `ismi_rolling()`, `ismi_momentum()`, `ismi_weight_factor()`, `ismi_shares()` |
| Evaluation | `ismi_evaluate()`, `ismi_interpret()`, `ismi_insample()`, `ismi_ols()`, `ismi_reg_table()`, `ismi_lp_price()`, `ismi_lp_shock()`, `ismi_oos_ols()`, `ismi_ridge_paths()`, `ismi_ridge_select()`, `ismi_oos_compare()`, `ismi_oos_table()`, `ismi_dm_test()` |
| Robustness checks of the paper | `ismi_block_bootstrap()` (footnote 16), `ismi_oos_bootstrap()` (footnote 20), `ismi_oos_average()` (Table A7) |
| Extensions (not in the paper) | `ismi_alasso_paths()`, `ismi_alasso_select()` (adaptive lasso), `ismi_gw_test()` (Giacomini-White) |
| Predictors | `ismi_read_series()`, `ismi_fetch_fred()`, `ismi_align_series()`, `ismi_combine_series()`, `ismi_make_controls()`, `ismi_control_recipe()` |
| Theory | `ismi_run_probability()`, `ismi_run_probability_markov()`, `ismi_ar2()`, `ismi_momentum_corr()`, `ismi_simulate()` |
| US data | `ismi_us_pce`, `ismi_us_macro`, `ismi_us_load()`, `ismi_us_categories()`, `ismi_us_controls()`, `ismi_fred()`, `ismi_bea_table()`, `ismi_bea_matrix()` |
| Pakistan | `ismi_pk_download()`, `ismi_pk_parse_review()`, `ismi_pk_panel()`, `ismi_pk_read()`, `ismi_pk_controls()`, `ismi_pk_match_items()`, `ismi_splice()`, `ismi_pk_simulate()` |
| Plots and tables | `ismi_plot()`, `ismi_plot_irf()`, `ismi_plot_runs()`, `ismi_plot_groups()`, `theme_ismi()`, `ismi_palette()`, `ismi_save()` (PDF, TikZ, PNG), `ismi_table()` (booktabs LaTeX, HTML, Markdown) |
| Application | `ismi_app()`, `ismi_app_object()` |

## Figures and tables for papers

Every graph uses `theme_ismi()`: a framed panel, inward ticks, no grid, and series that differ by line type as well
as colour. `ismi_save()` picks the format from the file name: `.tex` gives TikZ code (LaTeX sets the labels in the
font of your paper, with $S^{+}_{t}$ and $S^{-}_{t}$ in TeX), `.pdf` a vector PDF through `cairo_pdf`, `.png` a
bitmap. `ismi_table()` writes any result, regression table or data frame as a LaTeX table with booktabs rules.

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

`ismi_app()` opens the whole workflow in a web browser: load data, build the index, evaluate it. Every page starts
with a short guide, every input explains itself, and each result comes with an interpretation, a plot (PDF, PNG or
TikZ), a table (CSV, Excel or booktabs LaTeX) and the R code that repeats it. A Guide page brings the help of all
pages together.

## Vignettes

Each vignette is installed as HTML and as PDF (`browseVignettes("ismi")`).

1. Getting started
2. Theory of the index (every formula, with proofs and numerical checks)
3. The index for the United States (the paper's tables and figures on the shipped data)
4. The index for Pakistan
5. Speed and accuracy
6. The index for any country (panels from files, quarterly data, classifications, method options, predictors)
7. The ismi application

## Reference

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock momentum. Federal Reserve Bank of San Francisco
Working Paper 2026-10. <https://doi.org/10.24148/wp2026-10>
