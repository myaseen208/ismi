# ismi: the Inflation Shock Momentum Index

Lansing and Shapiro (2026) measure *inflation shock momentum*: the share
of the consumption basket whose category inflation has surprised in the
same direction for several months in a row, net of the opposite share.
For each category \\i\\ a rolling AR(\\p\\) benchmark fitted on the ten
years ending in month \\t\\ leaves residuals
\\\hat\varepsilon\_{i,s\|t}\\; with run length \\k\\ and weights
\\\omega\_{i,t}\\ dated \\t - 1\\, \$\$\mathrm{ISMI}\_t = \sum\_{i=1}^N
\omega\_{i,t}\Bigl\\\prod\_{j=0}^{k-1}\mathbf
1(\hat\varepsilon\_{i,t-j\|t} \> 0) - \prod\_{j=0}^{k-1}\mathbf
1(\hat\varepsilon\_{i,t-j\|t} \< 0)\Bigr\\ = S^+\_t - S^-\_t.\$\$

The package:

- takes a panel of category prices and weights for any country, monthly
  or quarterly
  ([`ismi_panel`](https://myaseen208.com/ismi/reference/ismi_panel.md),
  [`ismi_read_panel`](https://myaseen208.com/ismi/reference/ismi_read_panel.md),
  [`ismi_panel_subset`](https://myaseen208.com/ismi/reference/ismi_panel_subset.md)),
  with tools for classifications
  ([`ismi_infer_hierarchy`](https://myaseen208.com/ismi/reference/ismi_infer_hierarchy.md),
  [`ismi_select_level`](https://myaseen208.com/ismi/reference/ismi_select_level.md));

- builds the index
  ([`ismi`](https://myaseen208.com/ismi/reference/ismi.md)) with every
  design choice as an option: rolling or expanding windows; AR(\\p\\),
  BIC-selected, mean, trend or user-supplied benchmarks
  ([`ismi_benchmarks`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md),
  fitted in compiled code in parallel, `options(ismi.threads = )`);
  consecutive or \\k\\-of-\\m\\ runs with an optional size threshold
  ([`ismi_momentum`](https://myaseen208.com/ismi/reference/ismi_momentum.md));
  expenditure, basket, equal or custom weights
  ([`ismi_weights`](https://myaseen208.com/ismi/reference/ismi_weights.md));
  and its variants
  ([`ismi_variant`](https://myaseen208.com/ismi/reference/ismi_variant.md),
  [`ismi_by_group`](https://myaseen208.com/ismi/reference/ismi_by_group.md),
  [`ismi_aggregate`](https://myaseen208.com/ismi/reference/ismi_aggregate.md),
  [`ismi_run_shares`](https://myaseen208.com/ismi/reference/ismi_run_shares.md));

- tests it in one call
  ([`ismi_evaluate`](https://myaseen208.com/ismi/reference/ismi_evaluate.md)):
  in-sample forecast regressions with Newey-West errors
  ([`ismi_insample`](https://myaseen208.com/ismi/reference/ismi_insample.md),
  [`ismi_ols`](https://myaseen208.com/ismi/reference/ismi_ols.md)),
  local projections
  ([`ismi_lp_price`](https://myaseen208.com/ismi/reference/ismi_lp_price.md),
  [`ismi_lp_shock`](https://myaseen208.com/ismi/reference/ismi_lp_price.md)),
  expanding-window least-squares and ridge forecasts
  ([`ismi_oos_ols`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md),
  [`ismi_ridge_paths`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md),
  [`ismi_oos_compare`](https://myaseen208.com/ismi/reference/ismi_oos_compare.md))
  and Diebold-Mariano tests
  ([`ismi_dm_test`](https://myaseen208.com/ismi/reference/ismi_rmsfe.md));
  [`ismi_interpret`](https://myaseen208.com/ismi/reference/ismi_interpret.md)
  puts the results in sentences;

- builds predictors from raw series
  ([`ismi_read_series`](https://myaseen208.com/ismi/reference/ismi_read_series.md),
  [`ismi_fetch_fred`](https://myaseen208.com/ismi/reference/ismi_fetch_fred.md),
  [`ismi_align_series`](https://myaseen208.com/ismi/reference/ismi_align_series.md),
  [`ismi_make_controls`](https://myaseen208.com/ismi/reference/ismi_make_controls.md),
  [`ismi_control_recipe`](https://myaseen208.com/ismi/reference/ismi_control_recipe.md));

- gives the theory: run probabilities
  ([`ismi_run_probability`](https://myaseen208.com/ismi/reference/ismi_run_probability.md)),
  the restricted AR(2)
  ([`ismi_ar2`](https://myaseen208.com/ismi/reference/ismi_ar2.md)) and
  simulated panels
  ([`ismi_simulate`](https://myaseen208.com/ismi/reference/ismi_simulate.md));

- ships the US data of the paper
  ([`ismi_us_pce`](https://myaseen208.com/ismi/reference/ismi_us_pce.md),
  [`ismi_us_macro`](https://myaseen208.com/ismi/reference/ismi_us_macro.md))
  and reads data for the US
  ([`ismi_us_categories`](https://myaseen208.com/ismi/reference/ismi_us_categories.md),
  [`ismi_us_controls`](https://myaseen208.com/ismi/reference/ismi_us_controls.md))
  and Pakistan
  ([`ismi_pk_download`](https://myaseen208.com/ismi/reference/ismi_pk_download.md),
  [`ismi_pk_parse_review`](https://myaseen208.com/ismi/reference/ismi_pk_parse_review.md),
  [`ismi_pk_panel`](https://myaseen208.com/ismi/reference/ismi_pk_panel.md),
  [`ismi_pk_read`](https://myaseen208.com/ismi/reference/ismi_pk_read.md),
  [`ismi_pk_controls`](https://myaseen208.com/ismi/reference/ismi_pk_controls.md));

- runs in a web browser
  ([`ismi_app`](https://myaseen208.com/ismi/reference/ismi_app.md)).

Seven vignettes give the workflow, the theory with proofs, the US
replication, the Pakistan application, the use for any country, the
application, and the speed of the computations.

## References

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock
momentum. Federal Reserve Bank of San Francisco Working Paper 2026-10.
[doi:10.24148/wp2026-10](https://doi.org/10.24148/wp2026-10)

## See also

Useful links:

- <https://myaseen208.com/ismi/>

- <https://github.com/myaseen208/ismi>

- Report bugs at <https://github.com/myaseen208/ismi/issues>

## Author

**Maintainer**: Muhammad Yaseen <myaseen208@gmail.com>
([ORCID](https://orcid.org/0000-0002-5923-1714)) \[copyright holder\]

Authors:

- Muhammad Yaseen <myaseen208@gmail.com>
  ([ORCID](https://orcid.org/0000-0002-5923-1714)) \[copyright holder\]
