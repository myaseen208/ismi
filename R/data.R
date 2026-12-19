#' US PCE categories (BEA), January 1959 to September 2026
#'
#' @description
#' Monthly price indices and nominal expenditures of the 120 personal consumption expenditure categories that
#' \code{\link{ismi_us_categories}} selects from the BEA Underlying Detail tables 2.4.4U and 2.4.5U (the fourth level
#' of disaggregation, plus leaves that stop earlier; the paper's hand selection has 130). Downloaded in December 2026;
#' revised data dated by reference month. "Less:" lines enter with negative expenditures (\code{sign = -1}). Prices are
#' rounded to 3 decimals and expenditures to 0.1 million dollars, which leaves the index unchanged.
#' @format An \code{\link{ismi_panel}} with expenditure weights:
#' \describe{
#'   \item{prices}{an \eqn{813 \times 120}{813 x 120} matrix of chain-type price indices (2017 = 100); columns named
#'     \code{L<line>} by BEA line number.}
#'   \item{dates}{the 813 months (\code{Date}).}
#'   \item{weights}{the matching matrix of signed nominal expenditures (millions of dollars, annual rate; \code{NA}
#'     before a series starts).}
#'   \item{items}{a data frame: \code{id}, \code{label} (the BEA description), \code{line}, \code{sign} and
#'     \code{group} (\code{"Goods"} or \code{"Services"}).}
#'   \item{hierarchy}{the inferred hierarchy of table 2.4.5U with the depth and the selection of every line.}
#' }
#' @source U.S. Bureau of Economic Analysis, National Income and Product Accounts, Underlying Detail tables 2.4.4U and
#'   2.4.5U, \url{https://apps.bea.gov/iTable/}. The build script is \code{data-raw/us_data.R} of the package source.
#' @examples
#' ismi_us_pce
#' head(ismi_us_pce$items)
#' table(ismi_us_pce$items$group)
"ismi_us_pce"

#' US predictors (FRED and Shiller), January 1959 to September 2026
#'
#' @description
#' The controls of the paper on the monthly grid of \code{\link{ismi_us_pce}}, built by
#' \code{\link{ismi_us_controls}} (see there for the definitions). The S&P 500 is Shiller's monthly average of daily
#' closes, extended after September 2023 with FRED's daily \code{SP500} averaged by month.
#' @format A \code{data.table} with 813 rows: \code{date}, \code{p_pce}, \code{pi1}, \code{pi12}, \code{pi3},
#'   \code{infexp}, \code{unrate}, \code{oil}, \code{sp500}, \code{inc_growth}, \code{spread}, \code{tcu},
#'   \code{tcu_growth}, \code{ip_growth}, \code{rec}, \code{core12}, \code{trim12}.
#' @source Federal Reserve Bank of St. Louis, FRED (\url{https://fred.stlouisfed.org}): PCEPI, PCEPILFE,
#'   PCETRIM12M159SFRBDAL, MICH, UNRATE, WTISPLC, GS10, FEDFUNDS, TCU, INDPRO, USREC, DSPI, PCTR; R. J. Shiller,
#'   \emph{ie_data.xls} (\url{https://shillerdata.com}).
#' @examples
#' summary(ismi_us_macro$pi12)
"ismi_us_macro"
