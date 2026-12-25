#' Publication table of a result (booktabs)
#'
#' @description
#' Formats a result of \pkg{ismi}, or any data frame or matrix, as a table for a report: with
#' \code{format = "latex"} a \code{tabular} with the rules of the LaTeX package \pkg{booktabs} (\code{\\toprule},
#' \code{\\midrule}, \code{\\bottomrule}, no vertical lines), with \code{format = "html"} an HTML table, and with
#' \code{format = "pipe"} a Markdown table. In R Markdown and Quarto documents the table follows the output format
#' when \code{format = NULL}. The document must load the LaTeX package \pkg{booktabs} (R Markdown and Quarto do so
#' for PDF output).
#'
#' Which table of a result is used:
#' \itemize{
#'   \item an index from \code{\link{ismi}}: \code{component = "index"} (default; date, \eqn{S^+_t}{S+},
#'     \eqn{S^-_t}{S-} and the index), \code{"summary"} or \code{"runs"} (\code{\link{ismi_run_shares}});
#'   \item an evaluation from \code{\link{ismi_evaluate}}: \code{"insample"} (default; the regression table),
#'     \code{"ols"}, \code{"ridge"}, \code{"ridge_rw"}, \code{"alasso"}, \code{"alasso_rw"}
#'     (\code{\link{ismi_oos_table}}) or \code{"lp"};
#'   \item a bootstrap from \code{\link{ismi_block_bootstrap}}: its table of intervals;
#'   \item a regression table from \code{\link{ismi_reg_table}}, a data frame, a \code{data.table} or a matrix:
#'     itself.
#' }
#' @param x a result of \pkg{ismi}, a data frame or a matrix.
#' @param columns the columns to keep, in this order: names or positions (default \code{NULL}: all).
#' @param digits number of decimal places; one value for all numeric columns or one per column (default 3).
#'   Trailing zeros are kept, and columns of whole numbers are shown without decimals.
#' @param caption table caption (default \code{NULL}: none).
#' @param col_names column headings (default \code{NULL}: the column names). In LaTeX they are not escaped, so maths
#'   such as \code{"$S^{+}_{t}$"} can be used.
#' @param format \code{"latex"}, \code{"html"}, \code{"pipe"} or \code{NULL} (default: chosen by \pkg{knitr} from the
#'   output format of the document, \code{"pipe"} outside a document).
#' @param component for a result, the table to format (see Description); \code{NULL} for the default.
#' @param ... passed to \code{knitr::kable()}, for example \code{align} or \code{label}.
#' @return A \code{knitr_kable} object; printing it gives the table.
#' @seealso \code{\link{ismi_save}} for figures, \code{\link{ismi_reg_table}}, \code{\link{ismi_oos_table}}
#' @examples
#' if (requireNamespace("knitr", quietly = TRUE)) {
#'   sim <-
#'     ismi_simulate(
#'         n_months     = 300
#'       , n_categories = 20
#'       , seed         = 1
#'       )
#'   x <-
#'     ismi(
#'         prices  = sim$prices
#'       , dates   = sim$dates
#'       , weights = sim$expenditures
#'       , threads = 1
#'       )
#'   ismi_table(
#'       x         = x
#'     , component = "summary"
#'     , digits    = 3
#'     , col_names = c("Statistic", "$S^{+}_{t}$", "$S^{-}_{t}$", "ISMI")
#'     , format    = "latex"
#'     )
#'   ismi_table(
#'       x       = x
#'     , columns = c("date", "ISMI")
#'     , format  = "pipe"
#'     )
#' }
#' @export
ismi_table <- function(x, columns = NULL, digits = 3L, caption = NULL, col_names = NULL, format = NULL,
                       component = NULL, ...) {
  fn <- "ismi_table"
  if (!requireNamespace("knitr", quietly = TRUE)) {
    .ismi_stop(fn, "needs the package knitr; install it with install.packages(\"knitr\").")
  }
  tab <- .ismi_table_data(x, component)
  if (is.numeric(columns)) {
    if (any(columns < 1 | columns > ncol(tab))) .ismi_stop(fn, "columns: positions from 1 to ", ncol(tab), ".")
    columns <- names(tab)[columns]
  }
  if (!is.null(columns)) {
    columns[!nzchar(columns)] <- " "
    miss <- setdiff(columns, names(tab))
    if (length(miss)) {
      .ismi_stop(fn, "no column ", paste(miss, collapse = ", "), "; columns: ", paste(names(tab), collapse = ", "), ".")
    }
    tab <- tab[, columns, drop = FALSE]
  }
  if (is.null(format)) format <- if (isTRUE(getOption("knitr.in.progress"))) NULL else "pipe"
  latex <- identical(format, "latex") || (is.null(format) && knitr::is_latex_output())
  # numbers are formatted here, not by kable, so that trailing zeros are kept (0.100, not 0.1) and every value of a
  # column has the same number of decimals; whole-number columns stay without decimals; dates become text
  num <- vapply(tab, is.numeric, NA)
  dig <- rep_len(digits, ncol(tab))
  for (j in seq_along(tab)) {
    v <- tab[[j]]
    if (num[j]) {
      whole <- all(is.na(v) | abs(v - round(v)) < 1e-9)
      tab[[j]] <- ifelse(is.na(v), "", formatC(v, format = "f", digits = if (whole) 0L else dig[j]))
    } else {
      v <- if (inherits(v, "Date")) format(v, "%Y-%m") else as.character(v)
      v[is.na(v)] <- ""
      if (latex) v <- .ismi_tex_text(v)
      tab[[j]] <- v
    }
  }
  dots <- list(...)
  if (is.null(dots$align)) dots$align <- ifelse(num, "r", "l")
  if (is.null(col_names)) col_names <- if (latex) .ismi_tex_text(names(tab)) else names(tab)
  do.call(knitr::kable, c(list(x = tab, format = format, caption = caption, col.names = col_names, booktabs = TRUE,
                               linesep = "", escape = !latex, row.names = FALSE), dots))
}

# the data frame behind a result
.ismi_table_data <- function(x, component = NULL) {
  pick <- function(choices) {
    if (is.null(component)) return(choices[1L])
    if (!component %in% choices) {
      .ismi_stop("ismi_table", "component must be one of ", paste(sprintf("\"%s\"", choices), collapse = ", "), ".")
    }
    component
  }
  if (inherits(x, "ismi")) {
    d <- switch(pick(c("index", "summary", "runs")),
      index = x$data[!is.na(x$data$ISMI)],
      summary = summary(x),
      runs = ismi_run_shares(x))
    return(as.data.frame(d, check.names = FALSE))
  }
  if (inherits(x, "ismi_eval")) {
    w <- pick(c("insample", "ols", "ridge", "ridge_rw", "alasso", "alasso_rw", "lp"))
    has <- function(m) !is.null(x$oos) && any(x$oos$method == m)
    d <- switch(w,
      insample = if (is.null(x$insample)) NULL else x$insample$table,
      ols = if (is.null(x$oos) || !any(x$oos$method == "ols")) NULL else ismi_oos_table(x$oos, "ols"),
      ridge = if (is.null(x$oos) || !any(x$oos$method == "ridge")) NULL else ismi_oos_table(x$oos, "ridge", "vs_without"),
      ridge_rw = if (is.null(x$oos) || !any(x$oos$method == "ridge")) NULL else ismi_oos_table(x$oos, "ridge", "vs_rw"),
      alasso = if (has("alasso")) ismi_oos_table(x$oos, "alasso", "vs_without") else NULL,
      alasso_rw = if (has("alasso")) ismi_oos_table(x$oos, "alasso", "vs_rw") else NULL,
      lp = x$lp)
    if (is.null(d)) .ismi_stop("ismi_table", "the evaluation has no part \"", w, "\"; run ismi_evaluate() with it.")
    return(.ismi_matrix_df(d))
  }
  if (inherits(x, "ismi_boot")) return(.ismi_matrix_df(x$table))
  .ismi_matrix_df(x)
}

.ismi_matrix_df <- function(d) {
  if (is.matrix(d)) {
    cn <- colnames(d)
    if (is.null(cn)) cn <- paste0("V", seq_len(ncol(d)))
    cn[!nzchar(cn)] <- " "
    d <- as.data.frame(d, stringsAsFactors = FALSE)
    names(d) <- make.unique(cn, sep = " ")
    return(d)
  }
  as.data.frame(d, check.names = FALSE)
}

# LaTeX special characters in plain text
.ismi_tex_text <- function(s) {
  s <- gsub("\\\\", "\001", s)
  s <- gsub("([&%$#_{}])", "\\\\\\1", s)
  s <- gsub("~", "\\\\textasciitilde{}", s)
  s <- gsub("\\^", "\\\\textasciicircum{}", s)
  gsub("\001", "\\textbackslash{}", s, fixed = TRUE)
}
