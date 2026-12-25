#' @useDynLib ismi, .registration = TRUE
#' @importFrom Rcpp sourceCpp
#' @importFrom data.table data.table := .SD
#' @importFrom stats sd
NULL

utils::globalVariables(c("avg", "z", "p_gw", "p_gw_rw", "sel",
                         ".", ".N", "line", "desc", "date", "value", "LineNumber", "LineDescription", "SeriesCode",
                         "TimePeriod", "DataValue", "row", "n_kids", "in_tree", "transparent", "depth", "selected",
                         "h", "b", "se", "S_pos", "S_neg", "ISMI", "pi12", "series", "group", "var", "code", "item",
                         "weight", "index", "area", "p_pce", "lower", "upper", "lower1", "upper1", "source_month", "n",
                         "spread", "role", "ord", "real_rate", "policy_rate", "pkr_dep", "pkr_usd", "kse_ret", "kse100",
                         "lsm_growth", "lsm", "oil_growth", "m2_growth", "m2", "cpi", "pi1", "pi3", "infexp", "unrate",
                         "oil", "sp500", "rec", "inc_growth", "tcu", "tcu_growth", "ip_growth", "core12", "trim12", "p",
                         "review", "n_src", "p10", "p25", "p50", "p75", "p90", "share", "k", "first", "stat", "stat_rw", "p_rw", "cell", "n_init", "lags", "method", "id", "label", "parent", "ridge_change", "ridge_p", "ridge_vs_rw", "ridge_rw_p", "category", "start", "end"))

.ismi_stop <- function(fn, ...) stop(fn, "(): ", ..., call. = FALSE)

.ismi_check_count <- function(x, name, fn, min = 1L) {
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x != round(x) || x < min)
    .ismi_stop(fn, "`", name, "` must be one whole number >= ", min, ".")
  invisible(TRUE)
}

.ismi_check_class <- function(x, cls, fn) {
  if (!inherits(x, cls)) .ismi_stop(fn, "expected an object of class \"", cls, "\".")
  invisible(TRUE)
}

.ismi_as_month <- function(d, fn) {
  out <- ismi_parse_month(d)
  if (!length(out)) .ismi_stop(fn, "no dates given.")
  if (anyNA(out)) .ismi_stop(fn, "some dates could not be read as months.")
  out
}

.ismi_stars <- function(p) ifelse(is.na(p), "", ifelse(p < 0.05, "**", ifelse(p < 0.10, "*", "")))

#' Lags and leads of a series
#'
#' @description
#' \code{ismi_shift()} moves a series by \eqn{k}{k} months: \eqn{y_t = x_{t-k}}{y[t] = x[t - k]} (a lag for
#' \eqn{k > 0}{k > 0}, a lead for \eqn{k < 0}{k < 0}), padded with \code{NA}. \code{ismi_lags()} returns the current
#' values and lags \eqn{0, \dots, L}{0..L} of several columns, named \code{var_L0}, ..., \code{var_L{L}}.
#' @param x a vector.
#' @param k the shift.
#' @return \code{ismi_shift()}: a vector of the same length. \code{ismi_lags()}: a \code{data.table}.
#' @examples
#' ismi_shift(
#'     x = 1:6
#'   , k = 2
#'   )
#' ismi_lags(
#'     data = data.frame(a = 1:5, b = 11:15)
#'   , vars = c("a", "b")
#'   , L    = 1
#'   )
#' @export
ismi_shift <- function(x, k) {
  n <- length(x)
  if (k == 0) return(x)
  if (abs(k) >= n) return(rep(NA_real_, n))
  if (k > 0) c(rep(NA, k), x[seq_len(n - k)]) else c(x[(1 - k):n], rep(NA, -k))
}

#' @rdname ismi_shift
#' @param data a data frame.
#' @param vars column names.
#' @param L the number of lags.
#' @export
ismi_lags <- function(data, vars, L) {
  out <- list()
  for (v in vars) {
    if (!v %in% names(data)) .ismi_stop("ismi_lags", "column `", v, "` not found.")
    for (l in 0:L) out[[paste0(v, "_L", l)]] <- ismi_shift(data[[v]], l)
  }
  data.table::as.data.table(out)
}

#' Date helpers for monthly and quarterly data
#'
#' @description
#' The index works on a regular grid of months or quarters, each dated by its first day.
#' \itemize{
#'   \item \code{ismi_months()} and \code{ismi_periods()} build such grids; \code{ismi_floor_month()} and
#'     \code{ismi_floor_period()} map dates to the first day of their month or quarter.
#'   \item \code{ismi_parse_month()} reads the common formats: \code{"1975M01"}, \code{"1975-01"}, \code{"1975Q2"},
#'     \code{"1975 Q2"}, \code{"Jan 1975"}, \code{"Jan-75"}, Shiller's \code{1975.01}, Excel serial numbers and dates
#'     (a quarter is dated by its first month).
#'   \item \code{ismi_periods_per_year()} gives \eqn{m = 12}{m = 12} or \eqn{4}{4}, which sets the defaults: inflation
#'     \eqn{100\,m\,\Delta\log P}{100 m dlog P} in annualized percent, a ten-year window of \eqn{10m}{10 m} periods, and
#'     year-over-year changes over \eqn{m}{m} periods.
#'   \item \code{ismi_frequency()} infers the frequency of a grid from the spacing of its dates.
#'   \item \code{ismi_to_grid()} puts a dated series on a grid, aggregating within each period by the mean (period
#'     average), the last value (end of period) or the sum.
#' }
#' @param start,end the first and last period.
#' @param n the number of periods (instead of \code{end}).
#' @param freq \code{"month"} or \code{"quarter"}.
#' @param x dates or values.
#' @param d a data frame with columns \code{date} and \code{value}.
#' @param grid the periods.
#' @param agg \code{"mean"}, \code{"last"} or \code{"sum"}.
#' @return Dates; \code{ismi_periods_per_year()}: 12 or 4; \code{ismi_frequency()}: \code{"month"} or
#'   \code{"quarter"}; \code{ismi_to_grid()}: a numeric vector aligned with \code{grid}.
#' @examples
#' ismi_months(
#'     start = "2020-01-01"
#'   , end   = NULL
#'   , n     = 4
#'   )
#' ismi_periods(
#'     start = "2020-02-15"
#'   , end   = "2021-01-01"
#'   , n     = NULL
#'   , freq  = c("month", "quarter")[2]
#'   )
#' ismi_parse_month(
#'     x = c("1975M01", "1975-02", "Mar 1975", "Apr-75", "1975Q3")
#'   )
#' ismi_to_grid(
#'     d    = data.frame(
#'                date  = as.Date(c("2020-01-10", "2020-01-20", "2020-02-05"))
#'              , value = c(1, 3, 5)
#'              )
#'   , grid = ismi_months("2020-01-01", n = 2)
#'   , freq = "month"
#'   , agg  = c("mean", "last", "sum")[1]
#'   )
#' @name ismi_dates
NULL

#' @rdname ismi_dates
#' @export
ismi_months <- function(start, end = NULL, n = NULL) ismi_periods(start, end, n, "month")

#' @rdname ismi_dates
#' @export
ismi_periods <- function(start, end = NULL, n = NULL, freq = c("month", "quarter")) {
  freq <- match.arg(freq)
  s <- ismi_floor_period(ismi_parse_month(start), freq)
  if (!is.null(n)) return(seq(s, by = freq, length.out = n))
  seq(s, ismi_parse_month(end), by = freq)
}

#' @rdname ismi_dates
#' @export
ismi_floor_month <- function(x) as.Date(format(as.Date(x), "%Y-%m-01"))

#' @rdname ismi_dates
#' @export
ismi_floor_period <- function(x, freq = c("month", "quarter")) {
  freq <- match.arg(freq)
  d <- ismi_floor_month(x)
  if (freq == "month") return(d)
  m <- as.integer(format(d, "%m"))
  as.Date(sprintf("%s-%02d-01", format(d, "%Y"), ((m - 1L) %/% 3L) * 3L + 1L))
}

#' @rdname ismi_dates
#' @export
ismi_periods_per_year <- function(freq = c("month", "quarter")) switch(match.arg(freq), month = 12L, quarter = 4L)

#' @rdname ismi_dates
#' @export
ismi_frequency <- function(x) {
  d <- as.numeric(diff(sort(unique(as.Date(x)))))
  if (!length(d)) return("month")
  if (stats::median(d) > 60) "quarter" else "month"
}

#' @rdname ismi_dates
#' @export
ismi_parse_month <- function(x) {
  if (inherits(x, "Date")) return(ismi_floor_month(x))
  if (inherits(x, "POSIXt")) return(ismi_floor_month(as.Date(x)))
  if (is.factor(x)) x <- as.character(x)
  if (is.numeric(x)) {
    if (all(x > 1800 & x < 2200, na.rm = TRUE)) {
      y <- floor(x + 1e-9)
      m <- round((x - y) * 100)
      return(as.Date(ifelse(is.na(x), NA, sprintf("%d-%02d-01", as.integer(y), as.integer(m)))))
    }
    return(ismi_floor_month(as.Date(x, origin = "1899-12-30")))
  }
  x <- trimws(as.character(x))
  out <- rep(as.Date(NA), length(x))
  m1 <- grepl("^\\d{4}M\\d{1,2}$", x)
  if (any(m1)) out[m1] <- as.Date(sprintf("%s-%02d-01", substr(x[m1], 1, 4), as.integer(sub("^\\d{4}M", "", x[m1]))))
  mq <- !m1 & grepl("^\\d{4}[ -]?Q[1-4]$", x)
  if (any(mq)) out[mq] <- as.Date(sprintf("%s-%02d-01", substr(x[mq], 1, 4),
                                          3L * as.integer(substring(x[mq], nchar(x[mq]))) - 2L))
  m2 <- !m1 & !mq & grepl("^\\d{4}-\\d{1,2}$", x)
  if (any(m2)) out[m2] <- as.Date(paste0(x[m2], "-01"))
  m5 <- grepl("^\\d{4}\\.\\d{2}$", x)
  if (any(m5)) out[m5] <- as.Date(sprintf("%s-%s-01", substr(x[m5], 1, 4), substr(x[m5], 6, 7)))
  m3 <- is.na(out) & grepl("^[A-Za-z]{3,9}[ -]\\d{2,4}$", x)
  if (any(m3)) {
    mon <- match(tolower(substr(x[m3], 1, 3)), tolower(month.abb))
    yr <- as.integer(sub("^[A-Za-z]+[ -]", "", x[m3]))
    yr <- ifelse(yr < 100, ifelse(yr < 50, 2000L + yr, 1900L + yr), yr)
    out[m3] <- as.Date(ifelse(is.na(mon), NA, sprintf("%d-%02d-01", yr, mon)))
  }
  m4 <- is.na(out) & !m1 & !mq & !m2 & !is.na(x) & nzchar(x)
  if (any(m4)) out[m4] <- ismi_floor_month(as.Date(x[m4], optional = TRUE))
  out
}

#' @rdname ismi_dates
#' @export
ismi_to_grid <- function(d, grid, freq = c("month", "quarter"), agg = c("mean", "last", "sum")) {
  freq <- match.arg(freq)
  agg <- match.arg(agg)
  dd <- d$date
  ord <- if (inherits(dd, c("Date", "POSIXt"))) as.numeric(as.Date(dd)) else as.numeric(ismi_parse_month(dd))
  dt <- data.table::data.table(date = ismi_floor_period(ismi_parse_month(dd), freq), value = as.numeric(d$value),
                               ord = ord)
  dt <- dt[!is.na(value) & !is.na(date)]
  f <- switch(agg,
              mean = function(v, o) mean(v),
              last = function(v, o) v[which.max(o)],
              sum = function(v, o) sum(v))
  dt <- dt[, list(value = f(value, ord)), by = date]
  dt$value[match(as.Date(grid), dt$date)]
}

`%or%` <- function(a, b) if (is.null(a)) b else a

.ismi_fmt <- function(d, freq = "month") {
  if (identical(freq, "quarter")) {
    paste0(format(d, "%Y"), " Q", (as.integer(format(d, "%m")) - 1L) %/% 3L + 1L)
  } else {
    format(d, "%b %Y")
  }
}

# Package state. `obs_w` holds the time weights of the block-weighted bootstrap while ismi_block_bootstrap() refits
# the index; everywhere else it is NULL and the benchmark fits are unweighted.
.ismi_state <- new.env(parent = emptyenv())
.ismi_state$obs_w <- NULL

.ismi_obs_weights <- function(n) {
  w <- .ismi_state$obs_w
  if (is.null(w) || length(w) != n) numeric(0) else as.numeric(w)
}
