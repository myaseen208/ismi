#' Several FRED series in one table
#'
#' @description
#' Reads FRED series (\code{\link{ismi_fred}}, cached, no API key) and merges them by date at their native frequency;
#' put them on a grid with \code{\link{ismi_align_series}}.
#' @param ids FRED series identifiers.
#' @param cache_dir the folder of the cached files.
#' @return A \code{data.table}: \code{date} and one column per series.
#' @examples
#' \donttest{
#' if (curl::has_internet()) {
#'   f <-
#'     tryCatch(
#'         ismi_fetch_fred(
#'             ids       = c("PCEPI", "UNRATE")
#'           , cache_dir = tempdir()
#'           )
#'       , error = function(e) message(conditionMessage(e))
#'       )
#' }
#' }
#' @export
ismi_fetch_fred <- function(ids, cache_dir = tempdir()) {
  out <- NULL
  for (id in ids) {
    d <- ismi_fred(id, cache_dir)
    data.table::setnames(d, "value", id)
    out <- if (is.null(out)) d else merge(out, d, by = "date", all = TRUE)
  }
  out
}

#' Read dated series from a file
#'
#' @description
#' Reads any CSV or Excel file with a date column and one or more value columns: downloads from a statistics office or
#' a central bank, Shiller's \code{ie_data.xls}, and so on. Dates in the formats of \code{\link{ismi_parse_month}} are
#' recognized (dates, \code{"2016-07"}, \code{"2016M07"}, \code{"2016Q3"}, \code{2016.07}, Excel serial numbers).
#' @param x a file or a data frame.
#' @param date the name or position of the date column.
#' @param values names or positions of the value columns (default all others).
#' @param names optional new names for the value columns.
#' @param sheet,skip for Excel files (\code{skip} also for CSV files).
#' @return A \code{data.table}: \code{date} and the value columns; rows whose date cannot be read are dropped.
#' @examples
#' ismi_read_series(
#'     x      = data.frame(month = c("2020M01", "2020M02", "note"), cpi = c(100, 101, NA))
#'   , date   = "month"
#'   , values = "cpi"
#'   , names  = "cpi"
#'   , sheet  = 1
#'   , skip   = 0
#'   )
#' @export
ismi_read_series <- function(x, date = 1L, values = NULL, names = NULL, sheet = 1L, skip = 0L) {
  d <- suppressWarnings(suppressMessages(.ismi_read_table(x, sheet, skip)))
  dc <- d[[date]]
  num <- suppressWarnings(as.numeric(as.character(dc)))
  dt <- if (!inherits(dc, c("Date", "POSIXt")) && mean(!is.na(num)) > 0.5) ismi_parse_month(num) else ismi_parse_month(dc)
  di <- if (is.numeric(date)) date else match(date, base::names(d))
  vals <- if (is.null(values)) setdiff(seq_along(d), di) else values
  out <- data.table::data.table(date = dt)
  for (v in vals) {
    nm <- if (is.numeric(v)) base::names(d)[v] else v
    out[[nm]] <- suppressWarnings(as.numeric(d[[v]]))
  }
  if (!is.null(names)) data.table::setnames(out, base::names(out)[-1L], names)
  out[!is.na(out$date)]
}

#' Put several series on one regular grid
#'
#' @description
#' Aggregates each series to the periods of \code{grid} (\code{\link{ismi_to_grid}}): the period average by default,
#' the end-of-period value (\code{"last"}, for example for a policy rate) or the sum.
#' @param ... data frames with a \code{date} column and value columns (from \code{\link{ismi_fetch_fred}},
#'   \code{\link{ismi_read_series}}, ...).
#' @param grid the periods (\code{\link{ismi_periods}}).
#' @param freq \code{"month"} or \code{"quarter"}.
#' @param agg \code{"mean"}, \code{"last"} or \code{"sum"}; a named vector sets it per series, for example
#'   \code{c(policy_rate = "last")}, and unnamed series use \code{"mean"}.
#' @return A \code{data.table}: \code{date} (the grid) and one column per series.
#' @examples
#' a <- data.frame(date = as.Date(c("2020-01-05", "2020-01-25", "2020-02-10")), rate = c(5, 6, 7))
#' b <- data.frame(date = as.Date(c("2020-01-01", "2020-02-01")), cpi = c(100, 101))
#' ismi_align_series(
#'     a
#'   , b
#'   , grid = ismi_months("2020-01-01", n = 2)
#'   , freq = "month"
#'   , agg  = c(rate = "last")
#'   )
#' @export
ismi_align_series <- function(..., grid, freq = c("month", "quarter"), agg = "mean") {
  freq <- match.arg(freq)
  out <- data.table::data.table(date = as.Date(grid))
  for (d in list(...)) {
    for (v in setdiff(names(d), "date")) {
      a <- if (!is.null(names(agg)) && v %in% names(agg)) agg[[v]] else if (is.null(names(agg))) agg[1L] else "mean"
      out[[v]] <- ismi_to_grid(data.frame(date = d$date, value = d[[v]]), grid, freq, a)
    }
  }
  out
}

#' Combine two sources of the same series
#'
#' @description
#' Uses \code{primary} where it is available and \code{fallback} elsewhere, for example FRED's daily S&P 500 averaged by
#' month (recent years) with Shiller's monthly series (long history). The median ratio over the overlap is reported; it
#' should be close to 1 when the two measure the same thing.
#' @param primary,fallback numeric vectors on the same grid.
#' @param name a label for the message.
#' @return A numeric vector.
#' @examples
#' ismi_combine_series(
#'     primary  = c(NA, NA, 102, 103)
#'   , fallback = c(100, 101, 102, NA)
#'   , name     = "index"
#'   )
#' @export
ismi_combine_series <- function(primary, fallback, name = "series") {
  both <- !is.na(primary) & !is.na(fallback)
  if (any(both)) message(sprintf("%s: primary / fallback ratio over %d common periods: %.4f", name, sum(both),
                                 stats::median(primary[both] / fallback[both])))
  ifelse(!is.na(primary), primary, fallback)
}

#' Build control variables from a recipe
#'
#' @description
#' A recipe is a named list of one-sided formulas over raw series. Each formula is evaluated with the raw series as
#' variables and these helpers, all aware of the frequency (\eqn{m}{m} periods per year):
#' \itemize{
#'   \item \code{yoy(x)}: the change over one year, \eqn{100(x_t/x_{t-m} - 1)}{100 (x[t] / x[t - m] - 1)};
#'   \item \code{growth(x, n = 1)}: \eqn{100(x_t/x_{t-n} - 1)}{100 (x[t] / x[t - n] - 1)};
#'   \item \code{ann(x, n)}: the annualized change over \eqn{n}{n} periods, \eqn{100\{(x_t/x_{t-n})^{m/n} - 1\}}{100
#'     ((x[t] / x[t - n])^(m / n) - 1)};
#'   \item \code{dlog(x)}: \eqn{100\,m\,\Delta\log x_t}{100 m dlog x[t]};
#'   \item \code{lagged(x, n = 1)}: \eqn{x_{t-n}}{x[t - n]};
#'   \item \code{use_before(x, y, date0)}: \code{y} before \code{date0} or where \code{x} is missing, \code{x}
#'     otherwise;
#'   \item \code{coalesce(x, y)}: \code{x}, with \code{y} where \code{x} is missing;
#'   \item \code{optional("name")}: the series if \code{raw} has it, else \code{NA} (so a fallback can take over);
#'   \item \code{date}: the periods.
#' }
#' Formulas that use a series missing from \code{raw} are skipped with a message, so one recipe works with whatever
#' series are available.
#' @param raw a data frame with \code{date} and the raw series (for example from \code{\link{ismi_align_series}}).
#' @param recipe a named list of formulas, for example from \code{\link{ismi_control_recipe}}.
#' @param freq \code{"month"} or \code{"quarter"}.
#' @param keep_raw also return the raw series.
#' @return A \code{data.table}: \code{date} and one column per recipe entry.
#' @examples
#' raw <-
#'   data.frame(
#'       date = ismi_months("2000-01-01", "2003-12-01")
#'     , CPI  = 100 * 1.003^(0:47)
#'     , RATE = 5
#'     )
#' ismi_make_controls(
#'     raw      = raw
#'   , recipe   = list(infl = ~ yoy(CPI), real_rate = ~ RATE - yoy(CPI))
#'   , freq     = "month"
#'   , keep_raw = FALSE
#'   )[13:15]
#' @export
ismi_make_controls <- function(raw, recipe, freq = c("month", "quarter"), keep_raw = FALSE) {
  freq <- match.arg(freq)
  ppy <- ismi_periods_per_year(freq)
  raw <- as.data.frame(raw)
  env <- list2env(as.list(raw), parent = environment())
  env$yoy <- function(x) 100 * (x / ismi_shift(x, ppy) - 1)
  env$growth <- function(x, n = 1) 100 * (x / ismi_shift(x, n) - 1)
  env$ann <- function(x, n) 100 * ((x / ismi_shift(x, n))^(ppy / n) - 1)
  env$dlog <- function(x) 100 * ppy * c(NA, diff(log(x)))
  env$lagged <- function(x, n = 1) ismi_shift(x, n)
  env$use_before <- function(x, y, date0) ifelse(raw$date < as.Date(date0) | is.na(x), y, x)
  env$coalesce <- function(x, y) ifelse(is.na(x), y, x)
  env$optional <- function(name) if (name %in% names(raw)) raw[[name]] else rep(NA_real_, nrow(raw))
  env$date <- raw$date
  out <- if (keep_raw) data.table::as.data.table(raw) else data.table::data.table(date = raw$date)
  for (nm in names(recipe)) {
    vars <- setdiff(all.vars(recipe[[nm]]), c(ls(env), "date"))
    if (length(vars)) {
      message("ismi_make_controls(): skipping '", nm, "' (missing ", paste(vars, collapse = ", "), ").")
      next
    }
    out[[nm]] <- as.numeric(eval(recipe[[nm]][[2L]], env))
  }
  out
}

#' Ready-made control recipes
#'
#' @description
#' Recipes for \code{\link{ismi_make_controls}}; they are plain lists, so entries can be added, dropped or edited.
#' \itemize{
#'   \item \code{"us"}: the controls of Lansing and Shapiro (2026) from the FRED series in \code{attr(, "fred")} plus
#'     an \code{SP500} column (see \code{\link{ismi_combine_series}}): \code{p_pce}, \code{pi1}, \code{pi12},
#'     \code{pi3}, \code{infexp} (Michigan expectations; before 1978 last month's 12-month inflation), \code{unrate},
#'     \code{oil}, \code{sp500}, \code{inc_growth} (real disposable income less transfers), \code{spread} (10-year
#'     Treasury minus federal funds), \code{tcu}, \code{tcu_growth}, \code{ip_growth}, \code{rec}, \code{core12},
#'     \code{trim12}.
#'   \item \code{"pk"}: Pakistan's analogues from the columns \code{cpi} and, when present, \code{policy_rate},
#'     \code{infexp}, \code{pib10y}, \code{pkr_usd}, \code{kse100}, \code{lsm}, \code{oil}, \code{m2}, \code{remit}:
#'     inflation terms, the real policy rate, the term spread, and 12-month changes of the exchange rate, the KSE-100,
#'     large-scale manufacturing, oil, money and remittances.
#'   \item \code{"generic"}: inflation terms only, from a \code{cpi} column.
#' }
#' @param which \code{"us"}, \code{"pk"} or \code{"generic"}.
#' @return A named list of formulas.
#' @examples
#' r <-
#'   ismi_control_recipe(
#'       which = c("us", "pk", "generic")[2]
#'     )
#' names(r)
#' @export
ismi_control_recipe <- function(which = c("us", "pk", "generic")) {
  which <- match.arg(which)
  r <- switch(which,
              us = list(
                  p_pce = ~ PCEPI
                , pi1 = ~ dlog(PCEPI)
                , pi12 = ~ yoy(PCEPI)
                , pi3 = ~ ann(PCEPI, 3)
                , infexp = ~ use_before(MICH, lagged(yoy(PCEPI), 1), "1978-01-01")
                , unrate = ~ UNRATE
                , oil = ~ WTISPLC
                , sp500 = ~ SP500
                , inc_growth = ~ yoy((DSPI - PCTR) / PCEPI)
                , spread = ~ GS10 - FEDFUNDS
                , tcu = ~ TCU
                , tcu_growth = ~ growth(TCU, 1)
                , ip_growth = ~ yoy(INDPRO)
                , rec = ~ USREC
                , core12 = ~ yoy(PCEPILFE)
                , trim12 = ~ PCETRIM12M159SFRBDAL
                ),
              pk = list(
                  cpi = ~ cpi
                , pi1 = ~ dlog(cpi)
                , pi12 = ~ yoy(cpi)
                , pi3 = ~ ann(cpi, 3)
                , infexp = ~ coalesce(optional("infexp"), lagged(yoy(cpi), 1))
                , policy_rate = ~ policy_rate
                , real_rate = ~ policy_rate - yoy(cpi)
                , spread = ~ pib10y - policy_rate
                , pkr_dep = ~ yoy(pkr_usd)
                , kse_ret = ~ yoy(kse100)
                , lsm_growth = ~ yoy(lsm)
                , oil_growth = ~ yoy(oil)
                , m2_growth = ~ yoy(m2)
                , remit_growth = ~ yoy(remit)
                ),
              generic = list(
                  cpi = ~ cpi
                , pi1 = ~ dlog(cpi)
                , pi12 = ~ yoy(cpi)
                , pi3 = ~ ann(cpi, 3)
                ))
  if (which == "us") attr(r, "fred") <- c("PCEPI", "PCEPILFE", "PCETRIM12M159SFRBDAL", "MICH", "UNRATE", "WTISPLC",
                                          "GS10", "FEDFUNDS", "TCU", "INDPRO", "USREC", "DSPI", "PCTR")
  r
}
