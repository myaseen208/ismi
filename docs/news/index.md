# Changelog

## ismi 0.1.0

First release.

- [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md) builds the
  Inflation Shock Momentum Index of Lansing and Shapiro (2026) for any
  country from a panel of category prices and weights
  ([`ismi_panel()`](https://myaseen208.com/ismi/reference/ismi_panel.md),
  [`ismi_read_panel()`](https://myaseen208.com/ismi/reference/ismi_read_panel.md)),
  monthly or quarterly. Every design choice is an option: rolling or
  expanding windows; AR(p), BIC-selected, window-mean, trend or
  user-supplied benchmarks
  ([`ismi_benchmarks()`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md));
  consecutive or k-of-m runs with an optional shock-size threshold
  ([`ismi_momentum()`](https://myaseen208.com/ismi/reference/ismi_momentum.md));
  expenditure, basket, equal or custom weights with a chosen delay
  ([`ismi_weights()`](https://myaseen208.com/ismi/reference/ismi_weights.md)).
  The defaults reproduce the paper.
- The benchmarks are fitted in compiled code (Rcpp), in parallel over
  categories (OpenMP; `options(ismi.threads = )`); the US panel of the
  paper takes a fraction of a second.
- The residuals of every window are kept, so
  [`ismi_variant()`](https://myaseen208.com/ismi/reference/ismi_variant.md),
  [`ismi_by_group()`](https://myaseen208.com/ismi/reference/ismi_by_group.md)
  and
  [`ismi_run_shares()`](https://myaseen208.com/ismi/reference/ismi_run_shares.md)
  change the run rule, weighting or grouping without refitting;
  [`ismi_aggregate()`](https://myaseen208.com/ismi/reference/ismi_aggregate.md)
  applies the method to one series.
- [`ismi_evaluate()`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)
  runs the tests of the paper in one call: in-sample forecast
  regressions with Newey-West standard errors
  ([`ismi_insample()`](https://myaseen208.com/ismi/reference/ismi_insample.md),
  [`ismi_ols()`](https://myaseen208.com/ismi/reference/ismi_ols.md)),
  local projections
  ([`ismi_lp_price()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md),
  [`ismi_lp_shock()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md)),
  and expanding-window least-squares and ridge forecasts with a
  recursively chosen penalty and Diebold-Mariano tests
  ([`ismi_oos_compare()`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md),
  [`ismi_oos_table()`](https://myaseen208.com/ismi/reference/ismi_oos_table.md)).
  [`ismi_interpret()`](https://myaseen208.com/ismi/reference/ismi_interpret.md)
  puts an index or an evaluation in sentences.
- Theory: exact probabilities of runs of same-signed Gaussian AR(1)
  shocks for any run length
  ([`ismi_run_probability()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md)),
  the restricted AR(2)
  ([`ismi_ar2()`](https://myaseen208.com/ismi/reference/ismi_ar2.md)),
  simulated panels
  ([`ismi_simulate()`](https://myaseen208.com/ismi/reference/ismi_simulate.md)).
- Data tools: hierarchy inference and level selection
  ([`ismi_infer_hierarchy()`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md),
  [`ismi_select_level()`](https://myaseen208.com/ismi/reference/ismi_select_level.md));
  predictors from raw series with formula recipes
  ([`ismi_read_series()`](https://myaseen208.com/ismi/reference/ismi_read_series.md),
  [`ismi_fetch_fred()`](https://myaseen208.com/ismi/reference/ismi_fetch_fred.md),
  [`ismi_align_series()`](https://myaseen208.com/ismi/reference/ismi_align_series.md),
  [`ismi_combine_series()`](https://myaseen208.com/ismi/reference/ismi_combine_series.md),
  [`ismi_make_controls()`](https://myaseen208.com/ismi/reference/ismi_make_controls.md),
  [`ismi_control_recipe()`](https://myaseen208.com/ismi/reference/ismi_control_recipe.md));
  the United States
  ([`ismi_us_categories()`](https://myaseen208.com/ismi/reference/ismi_us_categories.md),
  [`ismi_us_controls()`](https://myaseen208.com/ismi/reference/ismi_us_controls.md),
  [`ismi_us_load()`](https://myaseen208.com/ismi/reference/ismi_us_load.md),
  the BEA functions) with the data of the paper included (`ismi_us_pce`,
  `ismi_us_macro`); Pakistan
  ([`ismi_pk_download()`](https://myaseen208.com/ismi/reference/ismi_pk_download.md),
  [`ismi_pk_parse_review()`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md),
  [`ismi_pk_panel()`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md),
  [`ismi_pk_read()`](https://myaseen208.com/ismi/reference/ismi_pk_read.md),
  [`ismi_pk_controls()`](https://myaseen208.com/ismi/reference/ismi_pk_controls.md),
  [`ismi_pk_match_items()`](https://myaseen208.com/ismi/reference/ismi_pk_match_items.md),
  [`ismi_splice()`](https://myaseen208.com/ismi/reference/ismi_splice.md)).
- Graphics for publication: every plot uses
  [`theme_ismi()`](https://myaseen208.com/ismi/reference/theme_ismi.md)
  (framed panel, inward ticks, no grid, plain left-aligned titles) and
  [`ismi_palette()`](https://myaseen208.com/ismi/reference/theme_ismi.md)
  (colour or grey; series also differ by line type).
  [`ismi_plot()`](https://myaseen208.com/ismi/reference/ismi_plot.md)
  stacks the index, 12-month inflation and the momentum shares in
  separate panels (a second axis is optional) and can shade periods.
  [`ismi_save()`](https://myaseen208.com/ismi/reference/ismi_save.md)
  writes a PDF (Cairo), TikZ code for LaTeX (via tikzDevice, with
  \\S^{+}\_{t}\\ and \\S^{-}\_{t}\\ set in TeX) or a PNG.
- [`ismi_table()`](https://myaseen208.com/ismi/reference/ismi_table.md):
  any result, regression table or data frame as a LaTeX table with
  booktabs rules (no vertical lines), or as an HTML or Markdown table;
  in a document it follows the output format. Headings can hold LaTeX
  maths, plain text is escaped, numbers keep their trailing zeros.
- [`ismi_app()`](https://myaseen208.com/ismi/reference/ismi_app.md): the
  workflow in a web browser. Every page opens with a short guide (what
  it does, the steps, how to read the result, a tip), every input has an
  information icon that explains it, and a Guide page gathers the help
  of all pages, the export formats and the terms of the method. Each
  result card has the tabs Interpretation, Plot, Table, Output and R
  code: plots download as a vector PDF (cairo), PNG or TikZ code, tables
  as CSV, Excel or booktabs LaTeX, and the R code ends with the lines
  that export the figure and the table. Inputs that do not apply are
  hidden; pages say what to do before the first run.
- Seven vignettes, each installed as HTML and as PDF: getting started,
  theory, the United States, Pakistan, any country, the application, and
  speed and accuracy. The PDF versions are built once with
  `tools/render-pdf.R` and shipped, so `R CMD build` and the website do
  not render them.
- Website with pkgdown and Bootstrap 5 (`_pkgdown.yml`), with a PDF page
  for the vignettes; a GitHub Actions check on Linux, Windows and macOS.
