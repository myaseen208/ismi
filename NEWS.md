# ismi 0.1.0

First release.

* `ismi()` builds the Inflation Shock Momentum Index of Lansing and Shapiro (2026) for any country from a panel of
  category prices and weights (`ismi_panel()`, `ismi_read_panel()`), monthly or quarterly. Every design choice is an
  option: rolling or expanding windows; AR(p), BIC-selected, window-mean, trend or user-supplied benchmarks
  (`ismi_benchmarks()`); consecutive or k-of-m runs with an optional shock-size threshold (`ismi_momentum()`);
  expenditure, basket, equal or custom weights with a chosen delay (`ismi_weights()`). The defaults reproduce the
  paper.
* The benchmarks are fitted in compiled code (Rcpp), in parallel over categories (OpenMP;
  `options(ismi.threads = )`). Rolling and expanding windows are updated by adding the new month and dropping the
  oldest, so a step costs the same whatever the window length; the US panel of the paper takes under a tenth of a
  second.
* The out-of-sample least-squares forecasts run in C++, and the bootstrap of footnote 20 fits all its draws in one
  pass per model (one factorization per date for every draw).
* The residuals of every window are kept, so `ismi_variant()`, `ismi_by_group()` and `ismi_run_shares()` change the
  run rule, weighting or grouping without refitting; `ismi_aggregate()` applies the method to one series.
* `ismi_evaluate()` runs the tests of the paper in one call: in-sample forecast regressions with Newey-West standard
  errors (`ismi_insample()`, `ismi_ols()`), local projections (`ismi_lp_price()`, `ismi_lp_shock()`), and
  expanding-window least-squares and ridge forecasts with a recursively chosen penalty and Diebold-Mariano tests
  (`ismi_oos_compare()`, `ismi_oos_table()`). `ismi_interpret()` puts an index or an evaluation in sentences.
* The robustness checks of the paper: `ismi_block_bootstrap()` re-estimates every category model with random block
  weights, rebuilds the index and gives basic and percentile intervals for its in-sample coefficient (footnote 16;
  the benchmark fits accept time weights in the compiled code for this); `ismi_oos_bootstrap()` gives bootstrap p
  values for the out-of-sample least-squares gains from data simulated under the model without the index
  (footnote 20); `ismi_oos_average()` averages the RMSFE changes over lag orders with delta-method tests (Table A7).
* Two extensions that are not in the paper, labelled as such everywhere: adaptive lasso forecasts with a recursively
  chosen penalty and the share of dates at which the index is kept (`ismi_alasso_paths()`, `ismi_alasso_select()`,
  `method = "alasso"` in `ismi_oos_compare()`, `ismi_oos_average()` and `ismi_evaluate()`; coordinate descent in C++),
  and the Giacomini-White test of conditional predictive ability (`ismi_gw_test()`; columns `p_gw` and `p_gw_rw` of
  `ismi_oos_compare()`, `test = "gw"` in `ismi_oos_table()`).
* Theory: exact probabilities of runs of same-signed Gaussian AR(1) shocks for any run length
  (`ismi_run_probability()`), the restricted AR(2) (`ismi_ar2()`), simulated panels (`ismi_simulate()`).
* Data tools: hierarchy inference and level selection (`ismi_infer_hierarchy()`, `ismi_select_level()`); predictors
  from raw series with formula recipes (`ismi_read_series()`, `ismi_fetch_fred()`, `ismi_align_series()`,
  `ismi_combine_series()`, `ismi_make_controls()`, `ismi_control_recipe()`); the United States (`ismi_us_categories()`,
  `ismi_us_controls()`, `ismi_us_load()`, the BEA functions) with the data of the paper included (`ismi_us_pce`,
  `ismi_us_macro`); Pakistan (`ismi_pk_download()`, `ismi_pk_parse_review()`, `ismi_pk_panel()`, `ismi_pk_read()`,
  `ismi_pk_controls()`, `ismi_pk_match_items()`, `ismi_splice()`).
* Graphics for publication: every plot uses `theme_ismi()` (framed panel, inward ticks, no grid, plain left-aligned
  titles) and `ismi_palette()` (colour or grey; series also differ by line type). `ismi_plot()` stacks the index,
  12-month inflation and the momentum shares in separate panels (a second axis is optional) and can shade periods.
  `ismi_save()` writes a PDF (Cairo), TikZ code for LaTeX (via tikzDevice, with $S^{+}_{t}$ and $S^{-}_{t}$ set in
  TeX) or a PNG.
* `ismi_table()`: any result, regression table or data frame as a LaTeX table with booktabs rules (no vertical
  lines), or as an HTML or Markdown table; in a document it follows the output format. Headings can hold LaTeX
  maths, plain text is escaped, numbers keep their trailing zeros.
* `ismi_app()`: the workflow in a web browser. Every page opens with a short guide (what it does, the steps, how to
  read the result, a tip), every input has an information icon that explains it, and a Guide page gathers the help
  of all pages, the export formats and the terms of the method. Each result card has the tabs Interpretation, Plot,
  Table, Output and R code: plots download as a vector PDF (cairo), PNG or TikZ code, tables as CSV, Excel or
  booktabs LaTeX, and the R code ends with the lines that export the figure and the table. Inputs that do not apply
  are hidden; pages say what to do before the first run.
* Seven vignettes, each installed as HTML and as PDF: getting started, theory, the United States, Pakistan, any
  country, the application, and speed and accuracy. The PDF versions are built once with `tools/render-pdf.R` and
  shipped, so `R CMD build` and the website do not render them.
* Website with pkgdown and Bootstrap 5 (`_pkgdown.yml`), with a PDF page for the vignettes; a GitHub Actions check
  on Linux, Windows and macOS.
