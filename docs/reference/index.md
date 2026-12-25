# Package index

## The index

Build the Inflation Shock Momentum Index of Lansing and Shapiro (2026)
and its variants.

- [`ismi()`](https://myaseen208.com/ismi/reference/ismi.md)
  [`print(`*`<ismi>`*`)`](https://myaseen208.com/ismi/reference/ismi.md)
  [`summary(`*`<ismi>`*`)`](https://myaseen208.com/ismi/reference/ismi.md)
  [`as.data.frame(`*`<ismi>`*`)`](https://myaseen208.com/ismi/reference/ismi.md)
  : The Inflation Shock Momentum Index
- [`ismi_variant()`](https://myaseen208.com/ismi/reference/ismi_variant.md)
  : The index for another run rule or weighting
- [`ismi_by_group()`](https://myaseen208.com/ismi/reference/ismi_by_group.md)
  : The index for groups of categories
- [`ismi_aggregate()`](https://myaseen208.com/ismi/reference/ismi_aggregate.md)
  : The momentum indicator of one aggregate series
- [`ismi_run_shares()`](https://myaseen208.com/ismi/reference/ismi_run_shares.md)
  : Shares of category-periods in runs of each length

## Building blocks

The steps of the method, each usable on its own.

- [`ismi_inflation()`](https://myaseen208.com/ismi/reference/ismi_inflation.md)
  : Category inflation rates
- [`ismi_weights()`](https://myaseen208.com/ismi/reference/ismi_weights.md)
  : Category weights dated \\t - \ell\\
- [`ismi_benchmarks()`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md)
  : Benchmark models for the category inflation rates
- [`ismi_rolling()`](https://myaseen208.com/ismi/reference/ismi_rolling.md)
  : Rolling or expanding autoregressive benchmarks (equation 3)
- [`ismi_momentum()`](https://myaseen208.com/ismi/reference/ismi_momentum.md)
  : Inflation shock momentum indicators (equations 4-5, and
  generalizations)
- [`ismi_weight_factor()`](https://myaseen208.com/ismi/reference/ismi_weight_factor.md)
  : Alternative weighting factors (equation 14)
- [`ismi_shares()`](https://myaseen208.com/ismi/reference/ismi_shares.md)
  : Momentum shares and the index (equations 6-8, 12-13)

## Panels of category prices

- [`ismi_panel()`](https://myaseen208.com/ismi/reference/ismi_panel.md)
  [`print(`*`<ismi_panel>`*`)`](https://myaseen208.com/ismi/reference/ismi_panel.md)
  [`as.data.frame(`*`<ismi_panel>`*`)`](https://myaseen208.com/ismi/reference/ismi_panel.md)
  : A panel of category prices and weights
- [`ismi_read_panel()`](https://myaseen208.com/ismi/reference/ismi_read_panel.md)
  : Read a category price panel from a file or data frame
- [`ismi_panel_subset()`](https://myaseen208.com/ismi/reference/ismi_panel_subset.md)
  : Keep a subset of categories
- [`ismi_infer_hierarchy()`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md)
  : Infer a table's hierarchy from the additivity of nominal values
- [`ismi_select_level()`](https://myaseen208.com/ismi/reference/ismi_select_level.md)
  : Select the items at one level of a hierarchy

## Evaluation

In-sample regressions, local projections and out-of-sample forecasts, as
in the paper.

- [`ismi_evaluate()`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)
  [`print(`*`<ismi_eval>`*`)`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)
  : Evaluate an inflation momentum index in one call
- [`ismi_interpret()`](https://myaseen208.com/ismi/reference/ismi_interpret.md)
  [`format(`*`<ismi_interpretation>`*`)`](https://myaseen208.com/ismi/reference/ismi_interpret.md)
  [`print(`*`<ismi_interpretation>`*`)`](https://myaseen208.com/ismi/reference/ismi_interpret.md)
  : Plain-language reading of an index or an evaluation
- [`ismi_insample()`](https://myaseen208.com/ismi/reference/ismi_insample.md)
  : In-sample forecast regressions (Table 1)
- [`ismi_ols()`](https://myaseen208.com/ismi/reference/ismi_ols.md)
  [`print(`*`<ismi_ols>`*`)`](https://myaseen208.com/ismi/reference/ismi_ols.md)
  : Least squares with heteroskedasticity- and
  autocorrelation-consistent standard errors
- [`ismi_reg_table()`](https://myaseen208.com/ismi/reference/ismi_reg_table.md)
  : A regression table
- [`ismi_lp_price()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md)
  [`ismi_lp_shock()`](https://myaseen208.com/ismi/reference/ismi_lp_price.md)
  : Local projections
- [`ismi_oos_ols()`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md)
  [`ismi_oos_design()`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md)
  : Expanding-window least-squares forecasts (Table 2)
- [`ismi_ridge_paths()`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)
  [`ismi_ridge_select()`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)
  : Ridge forecasts with a recursively chosen penalty (Appendix C, Table
  3)
- [`ismi_oos_compare()`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md)
  : Out-of-sample comparison with and without a predictor (Tables 2 and
  3)
- [`ismi_oos_table()`](https://myaseen208.com/ismi/reference/ismi_oos_table.md)
  : Out-of-sample results as a table
- [`ismi_rmsfe()`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md)
  [`ismi_dm_test()`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md)
  : Forecast errors: RMSFE and the Diebold-Mariano test

## Robustness checks of the paper

The bootstrap of footnote 16, the null-model bootstrap of footnote 20
and the averages of Table A7.

- [`ismi_block_bootstrap()`](https://myaseen208.com/ismi/reference/ismi_block_bootstrap.md)
  [`print(`*`<ismi_boot>`*`)`](https://myaseen208.com/ismi/reference/ismi_block_bootstrap.md)
  : Block-weighted bootstrap of the in-sample coefficients (footnote 16)
- [`ismi_oos_bootstrap()`](https://myaseen208.com/ismi/reference/ismi_oos_bootstrap.md)
  : Bootstrap p values for the out-of-sample OLS gains (footnote 20)
- [`ismi_oos_average()`](https://myaseen208.com/ismi/reference/ismi_oos_average.md)
  : Average RMSFE change across lag orders with delta-method tests
  (Table A7)

## Extensions beyond the paper

Not in Lansing and Shapiro (2026); other ways to ask the same
out-of-sample question.

- [`ismi_alasso_paths()`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md)
  [`ismi_alasso_select()`](https://myaseen208.com/ismi/reference/ismi_alasso_paths.md)
  : Adaptive lasso forecasts with a recursively chosen penalty
  (extension)
- [`ismi_gw_test()`](https://myaseen208.com/ismi/reference/ismi_gw_test.md)
  : Giacomini-White test of equal predictive ability (extension)

## Theory and simulation

- [`ismi_run_probability()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md)
  [`ismi_run_probability_markov()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md)
  : Probability of a run of same-signed shocks (Appendix B)
- [`ismi_ar2()`](https://myaseen208.com/ismi/reference/ismi_ar2.md)
  [`ismi_ar2_roots()`](https://myaseen208.com/ismi/reference/ismi_ar2.md)
  [`ismi_momentum_corr()`](https://myaseen208.com/ismi/reference/ismi_ar2.md)
  : Inflation inertia and shock persistence
- [`ismi_simulate()`](https://myaseen208.com/ismi/reference/ismi_simulate.md)
  : Simulated category panels

## Predictors

- [`ismi_read_series()`](https://myaseen208.com/ismi/reference/ismi_read_series.md)
  : Read dated series from a file
- [`ismi_fetch_fred()`](https://myaseen208.com/ismi/reference/ismi_fetch_fred.md)
  : Several FRED series in one table
- [`ismi_fred()`](https://myaseen208.com/ismi/reference/ismi_fred.md) :
  Download a FRED series
- [`ismi_align_series()`](https://myaseen208.com/ismi/reference/ismi_align_series.md)
  : Put several series on one regular grid
- [`ismi_combine_series()`](https://myaseen208.com/ismi/reference/ismi_combine_series.md)
  : Combine two sources of the same series
- [`ismi_make_controls()`](https://myaseen208.com/ismi/reference/ismi_make_controls.md)
  : Build control variables from a recipe
- [`ismi_control_recipe()`](https://myaseen208.com/ismi/reference/ismi_control_recipe.md)
  : Ready-made control recipes
- [`ismi_splice()`](https://myaseen208.com/ismi/reference/ismi_splice.md)
  : Link an older index series to a newer base

## United States

- [`ismi_us_pce`](https://myaseen208.com/ismi/reference/ismi_us_pce.md)
  : US PCE categories (BEA), January 1959 to September 2026
- [`ismi_us_macro`](https://myaseen208.com/ismi/reference/ismi_us_macro.md)
  : US predictors (FRED and Shiller), January 1959 to September 2026
- [`ismi_us_categories()`](https://myaseen208.com/ismi/reference/ismi_us_categories.md)
  : US PCE categories from the BEA (prices and expenditures)
- [`ismi_us_controls()`](https://myaseen208.com/ismi/reference/ismi_us_controls.md)
  : US predictors (defined below equation 9 of the paper)
- [`ismi_us_load()`](https://myaseen208.com/ismi/reference/ismi_us_load.md)
  : Load US data downloaded earlier
- [`ismi_us_sp500()`](https://myaseen208.com/ismi/reference/ismi_us_sp500.md)
  : The S&P 500 monthly average: Shiller's data extended with FRED
- [`ismi_bea_table()`](https://myaseen208.com/ismi/reference/ismi_bea_table.md)
  : Download a BEA NIPA Underlying Detail table (monthly)
- [`ismi_bea_matrix()`](https://myaseen208.com/ismi/reference/ismi_bea_matrix.md)
  : Long BEA table to a lines x months matrix

## Pakistan

- [`ismi_pk_download()`](https://myaseen208.com/ismi/reference/ismi_pk_download.md)
  : Download the PBS monthly reviews
- [`ismi_pk_review_urls()`](https://myaseen208.com/ismi/reference/ismi_pk_review_urls.md)
  : Addresses of the PBS monthly reviews on price indices
- [`ismi_pk_parse_review()`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md)
  : Read the commodity annexes of a PBS monthly review
- [`ismi_pk_panel()`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md)
  : A commodity panel from PBS monthly reviews
- [`ismi_pk_read()`](https://myaseen208.com/ismi/reference/ismi_pk_read.md)
  : Pakistan CPI commodity indices from a long file
- [`ismi_pk_controls()`](https://myaseen208.com/ismi/reference/ismi_pk_controls.md)
  : Pakistan predictors
- [`ismi_pk_match_items()`](https://myaseen208.com/ismi/reference/ismi_pk_match_items.md)
  : Match the commodities of two baskets by name
- [`ismi_pk_simulate()`](https://myaseen208.com/ismi/reference/ismi_pk_simulate.md)
  : Simulated Pakistan-shaped data

## Graphics and tables for papers

- [`ismi_plot()`](https://myaseen208.com/ismi/reference/ismi_plot.md)
  [`ismi_plot_irf()`](https://myaseen208.com/ismi/reference/ismi_plot.md)
  [`plot(`*`<ismi>`*`)`](https://myaseen208.com/ismi/reference/ismi_plot.md)
  : Plots of the index and of impulse responses
- [`ismi_plot_runs()`](https://myaseen208.com/ismi/reference/ismi_plot_runs.md)
  [`ismi_plot_groups()`](https://myaseen208.com/ismi/reference/ismi_plot_runs.md)
  : Plots of run shares and of group indices
- [`theme_ismi()`](https://myaseen208.com/ismi/reference/theme_ismi.md)
  [`ismi_palette()`](https://myaseen208.com/ismi/reference/theme_ismi.md)
  : A formal theme and palette for the graphs of the package
- [`ismi_save()`](https://myaseen208.com/ismi/reference/ismi_save.md) :
  Save a graph as PDF, TikZ or PNG
- [`ismi_table()`](https://myaseen208.com/ismi/reference/ismi_table.md)
  : Publication table of a result (booktabs)

## Application

- [`ismi_app()`](https://myaseen208.com/ismi/reference/ismi_app.md)
  [`ismi_app_object()`](https://myaseen208.com/ismi/reference/ismi_app.md)
  : The Inflation Shock Momentum Index in a web browser

## Utilities

- [`ismi_months()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_periods()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_floor_month()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_floor_period()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_periods_per_year()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_frequency()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_parse_month()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  [`ismi_to_grid()`](https://myaseen208.com/ismi/reference/ismi_dates.md)
  : Date helpers for monthly and quarterly data
- [`ismi_shift()`](https://myaseen208.com/ismi/reference/ismi_shift.md)
  [`ismi_lags()`](https://myaseen208.com/ismi/reference/ismi_shift.md) :
  Lags and leads of a series
- [`ismi-package`](https://myaseen208.com/ismi/reference/ismi-package.md)
  : ismi: the Inflation Shock Momentum Index
