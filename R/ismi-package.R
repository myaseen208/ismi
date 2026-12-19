#' ismi: the Inflation Shock Momentum Index
#'
#' @description
#' Lansing and Shapiro (2026) measure \emph{inflation shock momentum}: the share of the consumption basket whose
#' category inflation has surprised in the same direction for several months in a row, net of the opposite share. For
#' each category \eqn{i}{i} a rolling AR(\eqn{p}{p}) benchmark fitted on the ten years ending in month \eqn{t}{t} leaves
#' residuals \eqn{\hat\varepsilon_{i,s|t}}{e-hat[i, s | t]}; with run length \eqn{k}{k} and weights
#' \eqn{\omega_{i,t}}{omega[i, t]} dated \eqn{t - 1}{t - 1},
#' \deqn{\mathrm{ISMI}_t = \sum_{i=1}^N \omega_{i,t}\Bigl\{\prod_{j=0}^{k-1}\mathbf 1(\hat\varepsilon_{i,t-j|t} > 0) -
#' \prod_{j=0}^{k-1}\mathbf 1(\hat\varepsilon_{i,t-j|t} < 0)\Bigr\} = S^+_t - S^-_t.}{ISMI[t] = sum_i omega[i, t] (1{last
#' k residuals > 0} - 1{last k residuals < 0}) = S+[t] - S-[t].}
#'
#' The package:
#' \itemize{
#'   \item takes a panel of category prices and weights for any country, monthly or quarterly (\code{\link{ismi_panel}},
#'     \code{\link{ismi_read_panel}}, \code{\link{ismi_panel_subset}}), with tools for classifications
#'     (\code{\link{ismi_infer_hierarchy}}, \code{\link{ismi_select_level}});
#'   \item builds the index (\code{\link{ismi}}) with every design choice as an option: rolling or expanding windows;
#'     AR(\eqn{p}{p}), BIC-selected, mean, trend or user-supplied benchmarks (\code{\link{ismi_benchmarks}}, fitted in
#'     compiled code in parallel, \code{options(ismi.threads = )}); consecutive or \eqn{k}{k}-of-\eqn{m}{m} runs with an
#'     optional size threshold (\code{\link{ismi_momentum}}); expenditure, basket, equal or custom weights
#'     (\code{\link{ismi_weights}}); and its variants (\code{\link{ismi_variant}}, \code{\link{ismi_by_group}},
#'     \code{\link{ismi_aggregate}}, \code{\link{ismi_run_shares}});
#'   \item tests it in one call (\code{\link{ismi_evaluate}}): in-sample forecast regressions with Newey-West errors
#'     (\code{\link{ismi_insample}}, \code{\link{ismi_ols}}), local projections (\code{\link{ismi_lp_price}},
#'     \code{\link{ismi_lp_shock}}), expanding-window least-squares and ridge forecasts (\code{\link{ismi_oos_ols}},
#'     \code{\link{ismi_ridge_paths}}, \code{\link{ismi_oos_compare}}) and Diebold-Mariano tests
#'     (\code{\link{ismi_dm_test}}); \code{\link{ismi_interpret}} puts the results in sentences;
#'   \item builds predictors from raw series (\code{\link{ismi_read_series}}, \code{\link{ismi_fetch_fred}},
#'     \code{\link{ismi_align_series}}, \code{\link{ismi_make_controls}}, \code{\link{ismi_control_recipe}});
#'   \item gives the theory: run probabilities (\code{\link{ismi_run_probability}}), the restricted AR(2)
#'     (\code{\link{ismi_ar2}}) and simulated panels (\code{\link{ismi_simulate}});
#'   \item ships the US data of the paper (\code{\link{ismi_us_pce}}, \code{\link{ismi_us_macro}}) and reads data for
#'     the US (\code{\link{ismi_us_categories}}, \code{\link{ismi_us_controls}}) and Pakistan
#'     (\code{\link{ismi_pk_download}}, \code{\link{ismi_pk_parse_review}}, \code{\link{ismi_pk_panel}},
#'     \code{\link{ismi_pk_read}}, \code{\link{ismi_pk_controls}});
#'   \item runs in a web browser (\code{\link{ismi_app}}).
#' }
#' Seven vignettes give the workflow, the theory with proofs, the US replication, the Pakistan application, the use
#' for any country, the application, and the speed of the computations.
#' @references
#' Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock momentum. Federal Reserve Bank of San Francisco
#' Working Paper 2026-10. \doi{10.24148/wp2026-10}
#' @keywords internal
"_PACKAGE"
