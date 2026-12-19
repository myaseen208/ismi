#' A panel of category prices and weights
#'
#' @description
#' The common input of \code{\link{ismi}}: price indices of \eqn{N}{N} categories over \eqn{T}{T} regular periods
#' (months or quarters), with their weights. Any country and any source: the US PCE categories of the BEA
#' (\code{\link{ismi_us_pce}}, \code{\link{ismi_us_categories}}), a statistics office's CPI file
#' (\code{\link{ismi_read_panel}}), or the PBS monthly reviews (\code{\link{ismi_pk_panel}}).
#'
#' The weights depend on \code{weight_type} (see \code{\link{ismi_weights}}):
#' \itemize{
#'   \item \code{"expenditure"}: a \eqn{T \times N}{T x N} matrix of nominal spending or shares;
#'   \item \code{"basket"}: \eqn{N}{N} fixed basket weights of a Laspeyres index, with prices equal to 100 in the base
#'     period;
#'   \item \code{"equal"}: no weights (every category with a price counts the same);
#'   \item \code{"custom"}: a \eqn{T \times N}{T x N} matrix used as given.
#' }
#' @param prices a \eqn{T \times N}{T x N} matrix of price indices (columns: categories).
#' @param dates the \eqn{T}{T} periods (first day of each month or quarter), without gaps.
#' @param weights the weights, see above.
#' @param weight_type \code{"expenditure"}, \code{"basket"}, \code{"equal"} or \code{"custom"}.
#' @param items optional data frame describing the columns (\code{id}, \code{label}, and any other columns such as a
#'   group or a code).
#' @param freq \code{"month"} or \code{"quarter"} (default: inferred from \code{dates}).
#' @param hierarchy optional hierarchy of the items (see \code{\link{ismi_select_level}}).
#' @param x an \code{"ismi_panel"}.
#' @param row.names,optional ignored.
#' @param ... ignored.
#' @return An object of class \code{"ismi_panel"}: a list with \code{prices}, \code{dates}, \code{weights},
#'   \code{weight_type}, \code{items}, \code{freq}, \code{hierarchy}. \code{as.data.frame()} returns it in long form
#'   (\code{date}, \code{item}, \code{label}, \code{weight}, \code{index}), which \code{\link{ismi_read_panel}} reads
#'   back.
#' @examples
#' P <- cbind(bread = c(100, 101, 103, 104), fuel = c(100, 98, 99, 105))
#' pn <-
#'   ismi_panel(
#'       prices      = P
#'     , dates       = ismi_months("2020-01-01", n = 4)
#'     , weights     = c(60, 40)
#'     , weight_type = c("expenditure", "basket", "equal", "custom")[2]
#'     , items       = NULL
#'     , freq        = "month"
#'     , hierarchy   = NULL
#'     )
#' pn
#' as.data.frame(pn)
#' @export
ismi_panel <- function(prices, dates, weights = NULL, weight_type = c("expenditure", "basket", "equal", "custom"),
                       items = NULL, freq = NULL, hierarchy = NULL) {
  fn <- "ismi_panel"
  weight_type <- match.arg(weight_type)
  P <- as.matrix(prices)
  storage.mode(P) <- "double"
  dates <- .ismi_as_month(dates, fn)
  freq <- freq %or% ismi_frequency(dates)
  freq <- match.arg(freq, c("month", "quarter"))
  if (nrow(P) != length(dates)) .ismi_stop(fn, "`dates` must have one period per row of `prices`.")
  dates <- ismi_floor_period(dates, freq)
  if (!identical(seq(dates[1L], by = freq, length.out = length(dates)), dates))
    .ismi_stop(fn, "`dates` must be a regular ", freq, "ly sequence without gaps (see ismi_periods()).")
  if (is.null(colnames(P))) colnames(P) <- paste0("c", seq_len(ncol(P)))
  bad <- !is.na(P) & P <= 0
  if (any(bad)) {
    warning(fn, "(): ", sum(bad), " non-positive price values set to NA.", call. = FALSE)
    P[bad] <- NA_real_
  }
  if (weight_type %in% c("expenditure", "custom")) {
    weights <- as.matrix(weights)
    storage.mode(weights) <- "double"
    if (!all(dim(weights) == dim(P))) .ismi_stop(fn, "the weights must be a T x N matrix like `prices`.")
    colnames(weights) <- colnames(P)
  } else if (weight_type == "basket") {
    if (length(weights) != ncol(P)) .ismi_stop(fn, "give one basket weight per category (", ncol(P), ").")
    weights <- stats::setNames(as.numeric(weights), colnames(P))
  } else {
    weights <- NULL
  }
  if (is.null(items)) items <- data.frame(id = colnames(P), label = colnames(P), stringsAsFactors = FALSE)
  items <- as.data.frame(items, stringsAsFactors = FALSE)
  if (nrow(items) != ncol(P)) .ismi_stop(fn, "`items` must have one row per category.")
  if (!"id" %in% names(items)) items$id <- colnames(P)
  if (!"label" %in% names(items)) items$label <- items$id
  structure(list(prices = P, dates = dates, weights = weights, weight_type = weight_type, items = items, freq = freq,
                 hierarchy = hierarchy),
            class = "ismi_panel")
}

#' @rdname ismi_panel
#' @export
print.ismi_panel <- function(x, ...) {
  cat(sprintf("ismi_panel: %d categories, %d %ss (%s to %s), %s weights\n", ncol(x$prices), nrow(x$prices), x$freq,
              .ismi_fmt(min(x$dates), x$freq), .ismi_fmt(max(x$dates), x$freq), x$weight_type))
  late <- sum(is.na(x$prices[1L, ]))
  if (late) cat(sprintf("  %d categories start after the first period\n", late))
  miss <- colSums(is.na(x$prices))
  gaps <- sum(vapply(seq_len(ncol(x$prices)), function(j) {
    v <- which(!is.na(x$prices[, j]))
    length(v) && any(is.na(x$prices[min(v):max(v), j]))
  }, NA))
  if (gaps) cat(sprintf("  %d categories have missing periods inside their range (most: %d)\n", gaps, max(miss)))
  if (x$weight_type == "basket") cat(sprintf("  basket weights add up to %.4g\n", sum(x$weights)))
  invisible(x)
}

#' @rdname ismi_panel
#' @export
as.data.frame.ismi_panel <- function(x, row.names = NULL, optional = FALSE, ...) {
  Tn <- length(x$dates)
  N <- ncol(x$prices)
  w <- switch(x$weight_type,
              basket = rep(x$weights, each = Tn),
              equal = rep(NA_real_, Tn * N),
              as.vector(x$weights))
  fmt <- if (x$freq == "month") "%Y-%m" else "%Y-%m-%d"
  out <- data.frame(date = format(rep(x$dates, times = N), fmt), item = rep(x$items$id, each = Tn),
                    label = rep(x$items$label, each = Tn), weight = w, index = as.vector(x$prices),
                    stringsAsFactors = FALSE)
  extra <- setdiff(names(x$items), c("id", "label", "weight"))
  for (v in extra) out[[v]] <- rep(x$items[[v]], each = Tn)
  out[!is.na(out$index), , drop = FALSE]
}

#' Read a category price panel from a file or data frame
#'
#' @description
#' A reader for any statistics office's data, in long form (one row per category and period) or wide form (categories
#' in rows, periods in columns, as many offices publish). Dates are read with \code{\link{ismi_parse_month}} (for
#' example \code{"2016-07"}, \code{"2016M07"}, \code{"2016Q3"}, \code{"Jul 2016"}) and floored to the period.
#' @param x a file (\code{.csv}, \code{.xlsx}, \code{.xls}) or a data frame.
#' @param format \code{"long"} or \code{"wide"}.
#' @param date,item,price,weight,label column names. In wide form \code{date} and \code{price} name the columns that
#'   are created: every column that is not \code{item}, \code{label}, \code{weight} or in \code{keep} is a period.
#' @param weight_type see \code{\link{ismi_panel}}. With \code{"basket"} the first weight of each item is used (a warning
#'   is given if it changes); with \code{"expenditure"} or \code{"custom"} weights vary by period.
#' @param freq \code{"month"} or \code{"quarter"}.
#' @param keep extra descriptive columns carried into \code{$items} (a group, a code, a parent id).
#' @param sheet,skip passed to \code{readxl::read_excel()} for Excel files (\code{skip} also for CSV files).
#' @return An \code{"ismi_panel"}.
#' @examples
#' f <- system.file("templates", "panel_template.csv", package = "ismi")
#' ismi_read_panel(
#'     x           = f
#'   , format      = c("long", "wide")[1]
#'   , date        = "date"
#'   , item        = "item"
#'   , price       = "index"
#'   , weight      = "weight"
#'   , label       = "label"
#'   , weight_type = c("basket", "expenditure", "equal", "custom")[1]
#'   , freq        = c("month", "quarter")[1]
#'   , keep        = NULL
#'   , sheet       = 1
#'   , skip        = 0
#'   )
#' @export
ismi_read_panel <- function(x, format = c("long", "wide"), date = "date", item = "item", price = "index",
                            weight = "weight", label = NULL, weight_type = c("basket", "expenditure", "equal", "custom"),
                            freq = c("month", "quarter"), keep = NULL, sheet = 1L, skip = 0L) {
  fn <- "ismi_read_panel"
  format <- match.arg(format)
  weight_type <- match.arg(weight_type)
  freq <- match.arg(freq)
  d <- .ismi_read_table(x, sheet, skip)
  if (format == "wide") {
    idc <- intersect(c(item, label, weight, keep), names(d))
    per <- setdiff(names(d), idc)
    d <- data.table::melt(data.table::as.data.table(d), id.vars = idc, measure.vars = per, variable.name = date,
                          value.name = price, variable.factor = FALSE)
    d <- as.data.frame(d)
  }
  need <- c(date, item, price, if (weight_type != "equal") weight)
  miss <- setdiff(need, names(d))
  if (length(miss)) .ismi_stop(fn, "missing column(s): ", paste(miss, collapse = ", "), ". Available: ",
                               paste(names(d), collapse = ", "), ".")
  d$.date <- ismi_floor_period(ismi_parse_month(d[[date]]), freq)
  if (anyNA(d$.date)) .ismi_stop(fn, "some dates could not be read, for example ",
                                 paste(utils::head(unique(d[[date]][is.na(d$.date)]), 3), collapse = ", "), ".")
  d$.item <- as.character(d[[item]])
  if (anyDuplicated(d[, c(".item", ".date")])) .ismi_stop(fn, "some item-period pairs appear twice.")
  dates <- ismi_periods(min(d$.date), max(d$.date), freq = freq)
  ids <- unique(d$.item)
  fill <- function(col) {
    M <- matrix(NA_real_, length(dates), length(ids), dimnames = list(NULL, ids))
    M[cbind(match(d$.date, dates), match(d$.item, ids))] <- suppressWarnings(as.numeric(d[[col]]))
    M
  }
  P <- fill(price)
  W <- switch(weight_type,
              basket = {
                wv <- suppressWarnings(as.numeric(d[[weight]]))
                if (any(tapply(wv, d$.item, function(v) length(unique(stats::na.omit(v)))) > 1))
                  warning(fn, "(): basket weights change over time for some items; the first value is used.",
                          call. = FALSE)
                as.numeric(tapply(wv, d$.item, function(v) v[!is.na(v)][1L])[ids])
              },
              equal = NULL,
              fill(weight))
  items <- data.frame(id = ids, stringsAsFactors = FALSE)
  items$label <- if (!is.null(label) && label %in% names(d)) as.character(d[[label]][match(ids, d$.item)]) else ids
  for (kk in keep) if (kk %in% names(d)) items[[kk]] <- d[[kk]][match(ids, d$.item)]
  if (weight_type == "basket") items$weight <- W
  ismi_panel(P, dates, W, weight_type, items, freq)
}

.ismi_read_table <- function(x, sheet = 1L, skip = 0L) {
  if (is.data.frame(x)) return(as.data.frame(x))
  if (!file.exists(x)) .ismi_stop("ismi_read_panel", "file not found: ", x)
  if (grepl("\\.xlsx?$", x, ignore.case = TRUE)) {
    if (!requireNamespace("readxl", quietly = TRUE)) .ismi_stop("ismi_read_panel", "install the readxl package to read Excel files.")
    return(as.data.frame(readxl::read_excel(x, sheet = sheet, skip = skip)))
  }
  as.data.frame(data.table::fread(x, skip = skip, check.names = FALSE))
}

#' Keep a subset of categories
#'
#' @description
#' Keeps some categories of a panel, for example the items selected at one level of a hierarchy
#' (\code{\link{ismi_select_level}}), or all items except administered prices.
#' @param panel an \code{"ismi_panel"}.
#' @param items column ids, or a logical or integer index.
#' @return An \code{"ismi_panel"}.
#' @examples
#' pn <- ismi_pk_simulate(start = "2016-07-01", end = "2018-06-01", n_items = 6, seed = 1)$cpi
#' ismi_panel_subset(
#'     panel = pn
#'   , items = 1:3
#'   )
#' @export
ismi_panel_subset <- function(panel, items) {
  .ismi_check_class(panel, "ismi_panel", "ismi_panel_subset")
  j <- if (is.character(items)) match(items, colnames(panel$prices)) else items
  if (is.logical(j)) j <- which(j)
  if (anyNA(j)) .ismi_stop("ismi_panel_subset", "unknown item(s).")
  w <- switch(panel$weight_type,
              basket = panel$weights[j],
              equal = NULL,
              panel$weights[, j, drop = FALSE])
  ismi_panel(panel$prices[, j, drop = FALSE], panel$dates, w, panel$weight_type, panel$items[j, , drop = FALSE],
             panel$freq, panel$hierarchy)
}
