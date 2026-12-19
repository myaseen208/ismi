#' Download a FRED series
#'
#' @description
#' Reads a series from FRED's public CSV interface (no API key) and caches it. Missing values coded \code{"."} become
#' \code{NA}.
#' @param id the FRED series identifier, for example \code{"PCEPI"}.
#' @param cache_dir the folder of the cached file (default a temporary folder).
#' @param refresh download again even when a cached copy exists.
#' @return A \code{data.table} with \code{date} and \code{value}.
#' @examples
#' \donttest{
#' if (curl::has_internet()) {
#'   pce <-
#'     tryCatch(
#'         ismi_fred(
#'             id        = "PCEPI"
#'           , cache_dir = tempdir()
#'           , refresh   = FALSE
#'           )
#'       , error = function(e) message(conditionMessage(e))
#'       )
#' }
#' }
#' @export
ismi_fred <- function(id, cache_dir = tempdir(), refresh = FALSE) {
  f <- file.path(cache_dir, paste0("fred_", id, ".csv"))
  if (refresh || !file.exists(f)) {
    url <- sprintf("https://fred.stlouisfed.org/graph/fredgraph.csv?id=%s", id)
    # FRED refuses some downloads that carry R's default user agent (HTTP 403); a browser-like one is accepted
    ok <- tryCatch({
      utils::download.file(url, f, quiet = TRUE, mode = "wb", method = "libcurl",
                           headers = c(`User-Agent` = "Mozilla/5.0 (compatible; R package ismi)"))
      TRUE
    }, error = function(e) conditionMessage(e), warning = function(w) conditionMessage(w))
    if (!isTRUE(ok)) {
      if (file.exists(f)) unlink(f)
      .ismi_stop("ismi_fred", "could not download the FRED series ", id, " (", ok, "). Check the internet ",
                 "connection, or download ", url, " by hand and pass its folder as cache_dir.")
    }
  }
  d <- data.table::fread(f, na.strings = c(".", ""))
  data.table::data.table(date = as.Date(d[[1L]]), value = as.numeric(d[[2L]]))
}

#' The S&P 500 monthly average: Shiller's data extended with FRED
#'
#' @description
#' Shiller's \code{ie_data.xls} gives the monthly average of daily closes back to 1871; FRED's daily \code{SP500},
#' averaged by month, covers the recent years (the Yale copy ends in 2023). FRED is used for every month it covers in
#' full and Shiller's series elsewhere; the median ratio of the two over their overlap is reported (it should be close
#' to 1).
#' @param shiller_file the path of \code{ie_data.xls}.
#' @param grid the months.
#' @param cache_dir the folder of the FRED download.
#' @return A numeric vector aligned with \code{grid}.
#' @examples
#' \donttest{
#' f <- "ie_data.xls"
#' if (file.exists(f)) {
#'   sp <-
#'     ismi_us_sp500(
#'         shiller_file = f
#'       , grid         = ismi_months("1959-01-01", "2026-09-01")
#'       , cache_dir    = tempdir()
#'       )
#' }
#' }
#' @export
ismi_us_sp500 <- function(shiller_file, grid, cache_dir = tempdir()) {
  if (!requireNamespace("readxl", quietly = TRUE)) .ismi_stop("ismi_us_sp500", "install the 'readxl' package.")
  sh <- suppressWarnings(suppressMessages(as.data.frame(readxl::read_excel(shiller_file, sheet = "Data", skip = 7))))
  sh <- data.frame(date = suppressWarnings(as.numeric(sh[[1L]])), value = suppressWarnings(as.numeric(sh[[2L]])))
  sh <- sh[!is.na(sh$date) & !is.na(sh$value), ]
  sh$date <- ismi_parse_month(sh$date)
  s <- ismi_to_grid(sh, grid)
  fd <- tryCatch(ismi_fred("SP500", cache_dir), error = function(e) NULL, warning = function(w) NULL)
  if (is.null(fd)) {
    warning("ismi_us_sp500(): FRED's SP500 could not be read; Shiller's series is used alone (it ends in ",
            format(max(sh$date), "%b %Y"), ").", call. = FALSE)
    return(s)
  }
  fd <- fd[!is.na(fd$value)]
  first_full <- ismi_floor_month(min(fd$date))
  if (as.integer(format(min(fd$date), "%d")) > 7L) first_full <- seq(first_full, by = "month", length.out = 2L)[2L]
  f <- ismi_to_grid(fd[fd$date >= first_full], grid)
  both <- !is.na(f) & !is.na(s)
  if (any(both)) message(sprintf("S&P 500: FRED/Shiller ratio over %d overlapping months: %.4f", sum(both),
                                 stats::median(f[both] / s[both])))
  ifelse(!is.na(f), f, s)
}

#' US predictors (defined below equation 9 of the paper)
#'
#' @description
#' Downloads the FRED series and builds the controls of the paper on a monthly grid:
#' \itemize{
#'   \item \code{p_pce} (PCE price index), \code{pi1} \eqn{= 1200\,\Delta\log p_t}{= 1200 diff(log p)}, \code{pi3}
#'     \eqn{= 100\{(p_t/p_{t-3})^4 - 1\}}{= 100 ((p[t] / p[t - 3])^4 - 1)}, \code{pi12} \eqn{= 100(p_t/p_{t-12} -
#'     1)}{= 100 (p[t] / p[t - 12] - 1)};
#'   \item \code{infexp} (Michigan median one-year expectation; before 1978 the previous month's \code{pi12});
#'   \item \code{unrate}, \code{oil} (WTI, level), \code{sp500} (level, \code{\link{ismi_us_sp500}}),
#'     \code{inc_growth} (12-month growth of real disposable income excluding transfers, \eqn{(\mathrm{DSPI} -
#'     \mathrm{PCTR})/\mathrm{PCEPI}}{(DSPI - PCTR) / PCEPI}), \code{spread} (10-year Treasury minus federal funds),
#'     \code{tcu}, \code{tcu_growth} (monthly), \code{ip_growth} (12-month), \code{rec} (NBER);
#'   \item \code{core12} (core PCE) and \code{trim12} (Dallas Fed trimmed mean), for the robustness checks.
#' }
#' @param grid the months.
#' @param shiller_file the path of Shiller's \code{ie_data.xls} (\code{NULL}: FRED's S&P 500 only).
#' @param cache_dir the folder of the downloads.
#' @return A \code{data.table} on \code{grid}.
#' @examples
#' \donttest{
#' if (curl::has_internet()) {
#'   ctrl <-
#'     tryCatch(
#'         ismi_us_controls(
#'             grid         = ismi_months("2015-01-01", "2024-12-01")
#'           , shiller_file = NULL
#'           , cache_dir    = tempdir()
#'           )
#'       , error = function(e) message(conditionMessage(e))
#'       )
#' }
#' }
#' @export
ismi_us_controls <- function(grid, shiller_file = NULL, cache_dir = tempdir()) {
  ids <- c("PCEPI", "PCEPILFE", "PCETRIM12M159SFRBDAL", "MICH", "UNRATE", "WTISPLC", "GS10", "FEDFUNDS", "TCU",
           "INDPRO", "USREC", "DSPI", "PCTR")
  fr <- stats::setNames(lapply(ids, function(i) ismi_to_grid(ismi_fred(i, cache_dir), grid)), ids)
  pce <- fr$PCEPI
  m <- data.table::data.table(date = grid, p_pce = pce)
  m[, pi1 := 1200 * c(NA, diff(log(pce)))]
  m[, pi12 := 100 * (pce / ismi_shift(pce, 12L) - 1)]
  m[, pi3 := 100 * ((pce / ismi_shift(pce, 3L))^4 - 1)]
  m[, infexp := ifelse(grid < as.Date("1978-01-01") | is.na(fr$MICH), ismi_shift(pi12, 1L), fr$MICH)]
  m[, unrate := fr$UNRATE]
  m[, oil := fr$WTISPLC]
  m[, sp500 := if (is.null(shiller_file)) ismi_to_grid(ismi_fred("SP500", cache_dir), grid) else ismi_us_sp500(shiller_file, grid, cache_dir)]
  rdi <- (fr$DSPI - fr$PCTR) / pce
  m[, inc_growth := 100 * (rdi / ismi_shift(rdi, 12L) - 1)]
  m[, spread := fr$GS10 - fr$FEDFUNDS]
  m[, tcu := fr$TCU]
  m[, tcu_growth := 100 * (fr$TCU / ismi_shift(fr$TCU, 1L) - 1)]
  m[, ip_growth := 100 * (fr$INDPRO / ismi_shift(fr$INDPRO, 12L) - 1)]
  m[, rec := fr$USREC]
  m[, core12 := 100 * (fr$PCEPILFE / ismi_shift(fr$PCEPILFE, 12L) - 1)]
  m[, trim12 := fr$PCETRIM12M159SFRBDAL]
  m[]
}

#' US PCE categories from the BEA (prices and expenditures)
#'
#' @description
#' The source adapter for the United States. Downloads the BEA Underlying Detail tables 2.4.4U (price indices) and
#' 2.4.5U (nominal expenditures), infers the hierarchy of the table from the additivity of the expenditures
#' (\code{\link{ismi_infer_hierarchy}}) and keeps the categories at the fourth level of disaggregation plus the leaves
#' that stop earlier (\code{\link{ismi_select_level}}; the paper's level of detail). "Less:" lines enter with negative
#' expenditures, so the shares add up to total PCE. An \code{override} table (columns \code{line}, \code{selected})
#' replaces the automatic selection. For other countries use \code{\link{ismi_read_panel}}.
#' @param grid the months.
#' @param key the BEA API key.
#' @param cache_dir the folder of the downloads.
#' @param depth,transparent passed to \code{\link{ismi_select_level}} (as \code{level} and \code{transparent}).
#' @param override optional data frame with \code{line} and \code{selected}.
#' @return An \code{\link{ismi_panel}} with expenditure weights; \code{items} has \code{id} (\code{"L"} and the BEA line
#'   number), \code{label}, \code{line}, \code{sign} and \code{group} (goods or services), and \code{hierarchy} the
#'   whole table with the selection.
#' @examples
#' \donttest{
#' if (nzchar(Sys.getenv("BEA_API_KEY"))) {
#'   us <-
#'     ismi_us_categories(
#'         grid        = ismi_months("1959-01-01", "2026-09-01")
#'       , key         = Sys.getenv("BEA_API_KEY")
#'       , cache_dir   = tempdir()
#'       , depth       = 4
#'       , transparent = "^Household consumption expenditures"
#'       , override    = NULL
#'       )
#' }
#' }
#' @export
ismi_us_categories <- function(grid, key = Sys.getenv("BEA_API_KEY"), cache_dir = tempdir(), depth = 4L,
                               transparent = "^Household consumption expenditures", override = NULL) {
  years <- as.integer(format(min(grid), "%Y")):as.integer(format(max(grid), "%Y"))
  PR <- ismi_bea_matrix(ismi_bea_table("U20404", key, years, cache_dir), grid)
  EX <- ismi_bea_matrix(ismi_bea_table("U20405", key, years, cache_dir), grid)
  common <- intersect(PR$lines, EX$lines)
  ip <- match(common, PR$lines)
  ie <- match(common, EX$lines)
  tree <- ismi_infer_hierarchy(EX$M[ie, , drop = FALSE], EX$desc[ie],
                               diag_file = file.path(cache_dir, "bea_tree_diagnostic.csv"))
  tree[, line := common]
  tree <- ismi_select_level(tree, depth, transparent)
  if (!is.null(override)) tree[, selected := line %in% override$line[as.logical(override$selected)]]
  sel <- tree[tree$selected]
  message(nrow(sel), " categories selected")
  P <- t(PR$M[ip[sel$id], , drop = FALSE])
  E <- sweep(t(EX$M[ie[sel$id], , drop = FALSE]), 2L, sel$sign, `*`)
  ids <- paste0("L", sel$line)
  colnames(P) <- ids
  colnames(E) <- ids
  items <- data.frame(id = ids, label = sel$label, line = sel$line, sign = sel$sign,
                      group = .ismi_top_group(tree, sel$id), stringsAsFactors = FALSE)
  ismi_panel(P, grid, E, "expenditure", items, "month", tree)
}

# the label of the depth-1 ancestor of each node (goods or services for the PCE table)
.ismi_top_group <- function(tree, ids) {
  par <- stats::setNames(tree$parent, tree$id)
  dep <- stats::setNames(tree$depth, tree$id)
  lab <- stats::setNames(tree$label, tree$id)
  vapply(ids, function(j) {
    k <- j
    while (!is.na(dep[as.character(k)]) && dep[as.character(k)] > 1L && !is.na(par[as.character(k)]))
      k <- par[as.character(k)]
    as.character(lab[as.character(k)])
  }, "")
}

#' Load US data downloaded earlier
#'
#' @description
#' Loads the US categories and controls from a folder of earlier downloads, without going online when the files are
#' there. The folder may hold the processed files \code{categories.rds} and \code{macro.rds} (as written by the
#' replication scripts, directly or under \code{processed/}), or the raw downloads (\code{bea_U20404.rds},
#' \code{bea_U20405.rds}, \code{fred_<id>.csv} and optionally \code{ie_data.xls}, directly or under \code{raw/}), from
#' which they are built with \code{\link{ismi_us_categories}} and \code{\link{ismi_us_controls}}. Raw files that are
#' missing are downloaded into the raw folder (the BEA tables need a key).
#' @param dir the folder (for example the \code{data} folder of the replication project).
#' @param grid the months (default January 1959 to September 2026, the sample of the paper).
#' @param override optional data frame with \code{line} and \code{selected} (see \code{\link{ismi_us_categories}}).
#' @return A list: \code{panel} (an \code{\link{ismi_panel}}) and \code{macro} (a \code{data.table}).
#' @examples
#' \donttest{
#' d <- file.path("ismi_replication", "data")
#' if (dir.exists(d)) {
#'   us <-
#'     ismi_us_load(
#'         dir      = d
#'       , grid     = ismi_months("1959-01-01", "2026-09-01")
#'       , override = NULL
#'       )
#' }
#' }
#' @export
ismi_us_load <- function(dir, grid = ismi_months("1959-01-01", "2026-09-01"), override = NULL) {
  if (!dir.exists(dir)) .ismi_stop("ismi_us_load", "folder not found: ", dir)
  find <- function(f) {
    cand <- c(file.path(dir, f), file.path(dir, "processed", f), file.path(dir, "raw", f))
    cand[file.exists(cand)][1L]
  }
  fc <- find("categories.rds")
  fm <- find("macro.rds")
  if (!is.na(fc) && !is.na(fm)) {
    cats <- readRDS(fc)
    if (!inherits(cats, "ismi_panel")) {
      info <- as.data.frame(cats$info)
      lab <- if ("label" %in% names(info)) info$label else info$desc
      items <- data.frame(id = colnames(cats$P), label = lab, line = info$line, sign = info$sign,
                          stringsAsFactors = FALSE)
      cats <- ismi_panel(cats$P, cats$dates, cats$E, "expenditure", items, "month", cats$tree)
    }
    macro <- data.table::as.data.table(readRDS(fm))
    macro[, date := as.Date(date)]
    return(list(panel = cats, macro = macro))
  }
  raw <- if (dir.exists(file.path(dir, "raw"))) file.path(dir, "raw") else dir
  sh <- find("ie_data.xls")
  panel <- ismi_us_categories(grid, cache_dir = raw, override = override)
  macro <- ismi_us_controls(grid, shiller_file = if (is.na(sh)) NULL else sh, cache_dir = raw)
  list(panel = panel, macro = macro)
}
