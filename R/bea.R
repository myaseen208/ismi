
#' Download a BEA NIPA Underlying Detail table (monthly)
#'
#' Requests the table through the BEA API in chunks of years (to stay under
#' response-size limits) and caches the result as an \code{.rds} file.
#'
#' @param table Table name, e.g. \code{"U20404"} (PCE prices) or \code{"U20405"} (PCE).
#' @param key BEA API key (free at \url{https://apps.bea.gov/API/signup/}).
#' @param years Integer vector of years.
#' @param cache_dir Folder for the cached download.
#' @param chunk Years per request.
#' @return Long \code{data.table}: line, desc, series, date, value.
#' @examples
#' \donttest{
#' if (nzchar(Sys.getenv("BEA_API_KEY"))) {
#'   d <-
#'     ismi_bea_table(
#'         table     = c("U20404", "U20405")[1]
#'       , key       = Sys.getenv("BEA_API_KEY")
#'       , years     = 2024:2025
#'       , cache_dir = tempdir()
#'       , chunk     = 8
#'       )
#' }
#' }
#' @export
ismi_bea_table <- function(table, key = Sys.getenv("BEA_API_KEY"), years, cache_dir, chunk = 8) {
  cache <- file.path(cache_dir, paste0("bea_", table, ".rds"))
  if (file.exists(cache)) return(readRDS(cache))
  if (!nzchar(key)) stop("BEA API key missing. Get one free at https://apps.bea.gov/API/signup/ ",
                         "and set Sys.setenv(BEA_API_KEY = '...').")
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Install 'jsonlite'.")
  chunks <- split(years, ceiling(seq_along(years) / chunk))
  out <- list()
  for (yy in chunks) {
    url <- paste0("https://apps.bea.gov/api/data/?UserID=", key,
                  "&method=GetData&DataSetName=NIUnderlyingDetail&TableName=", table,
                  "&Frequency=M&Year=", paste(yy, collapse = ","), "&ResultFormat=JSON")
    message("BEA ", table, ": ", min(yy), "-", max(yy))
    res <- jsonlite::fromJSON(url)
    err <- res$BEAAPI$Error %or% res$BEAAPI$Results$Error
    if (!is.null(err)) stop("BEA API error: ", paste(unlist(err), collapse = " | "))
    d <- data.table::as.data.table(res$BEAAPI$Results$Data)
    out[[length(out) + 1]] <- d[, list(line = as.integer(LineNumber),
                                    desc = LineDescription,
                                    series = SeriesCode,
                                    date = ismi_parse_month(TimePeriod),
                                    value = suppressWarnings(as.numeric(gsub(",", "", DataValue))))]
    Sys.sleep(1)  # be polite to the API (100 requests/min limit)
  }
  d <- unique(data.table::rbindlist(out))
  saveRDS(d, cache)
  d
}

#' Long BEA table to a lines x months matrix
#' @param d Output of \code{\link{ismi_bea_table}}.
#' @param grid Monthly \code{Date} vector; months outside it are dropped.
#' @return List with \code{M} (lines x months), \code{lines}, \code{desc}.
#' @examples
#' d <-
#'   data.table::data.table(
#'       line  = c(1L, 1L, 2L)
#'     , desc  = c("PCE", "PCE", "Goods")
#'     , date  = as.Date(c("2024-01-01", "2024-02-01", "2024-01-01"))
#'     , value = c(10, 11, 4)
#'     )
#' ismi_bea_matrix(
#'     d    = d
#'   , grid = ismi_months("2024-01-01", n = 2)
#'   )
#' @export
ismi_bea_matrix <- function(d, grid) {
  # keep only months on the sample grid (BEA may already have months after
  # cfg$sample_end) and rows with a valid line number and date
  d <- d[!is.na(line) & !is.na(date) & date %in% grid]
  lines <- sort(unique(d$line))
  M <- matrix(NA_real_, length(lines), length(grid))
  M[cbind(match(d$line, lines), match(d$date, grid))] <- d$value
  desc <- d[, list(desc = desc[1]), by = line][match(lines, line), desc]
  list(M = M, lines = lines, desc = desc)
}

#' Infer a table's hierarchy from the additivity of nominal values
#'
#' @description
#' Statistical tables are often published as an ordered list of lines without their indentation (the BEA API, for
#' example). This function recovers the tree: the children of a line are the consecutive subtrees right below it whose
#' values add up to it,
#' \deqn{V_{\mathrm{parent},t} \approx \sum_{c \in \mathrm{children}} s_c V_{c,t},}{V[parent, t] = sum over children c
#' of s_c V[c, t],}
#' with \eqn{s_c = -1}{s_c = -1} for lines whose label starts with "Less" and \eqn{+1}{+1} otherwise. Published values
#' are rounded to \code{round_unit}, so a correct sum of \eqn{k}{k} children may miss its parent by about
#' \eqn{0.5(k + 1)}{0.5 (k + 1)} units; a set of children matches when the sums agree, within
#' \eqn{0.6\,u\,(k + 1) + \tau |V_{\mathrm{parent},t}|}{0.6 u (k + 1) + tau |V[parent, t]|}, in at least \code{min_frac}
#' of either all periods in which the parent is reported (unreported children count as zero: discontinued series) or the
#' periods in which the parent and every child are reported (detail that starts later than its parent). A match of the
#' second kind is accepted only if no match of the first kind appears within three more siblings (a discontinued
#' series followed by its replacement). Negative components without a "Less" label are allowed. Line 1 must be the
#' grand total.
#' @param V a lines \eqn{\times}{x} periods matrix of nominal values, in table order.
#' @param desc the line labels.
#' @param tol_rel the relative tolerance \eqn{\tau}{tau} on top of rounding error.
#' @param round_unit the rounding unit \eqn{u}{u} of the published values (BEA: $1 million).
#' @param min_frac the share of periods that must match.
#' @param n_months the number of most recent periods (in which line 1 is reported) used.
#' @param diag_file optional CSV file for a diagnostic table when the inference fails.
#' @return A \code{data.table}: \code{id} (the row), \code{label}, \code{sign}, \code{parent}, \code{n_kids},
#'   \code{in_tree}; ready for \code{\link{ismi_select_level}}.
#' @examples
#' set.seed(1)
#' a <- 100 * exp(cumsum(stats::rnorm(60, 0, 0.01)))
#' b <- 50 * exp(cumsum(stats::rnorm(60, 0, 0.01)))
#' V <- round(rbind(a + b, a, b))
#' tr <-
#'   ismi_infer_hierarchy(
#'       V          = V
#'     , desc       = c("Total", "Goods", "Services")
#'     , tol_rel    = 1e-5
#'     , round_unit = 1
#'     , min_frac   = 0.9
#'     , n_months   = 360
#'     , diag_file  = NULL
#'     )
#' tr
#' @export
ismi_infer_hierarchy <- function(V, desc, tol_rel = 1e-5, round_unit = 1, min_frac = 0.90,
                           n_months = 360, diag_file = NULL) {
  L <- nrow(V)
  sgn <- ifelse(grepl("^\\s*Less", desc), -1, 1)
  allna <- rowSums(!is.na(V)) == 0
  if (any(allna)) message(sum(allna), " BEA line(s) have no data and are treated as zero: ",
                          paste(utils::head(desc[allna], 5), collapse = "; "))
  # Use the most recent months in which total PCE (line 1) is reported.
  ok_cols <- utils::tail(which(!is.na(V[1, ])), n_months)
  A <- !is.na(V[, ok_cols, drop = FALSE])          # which values are reported
  V <- V[, ok_cols, drop = FALSE]
  V[is.na(V)] <- 0
  # BEA rounds each value to `round_unit` ($1 million), so a correct sum of k
  # children can differ from the parent by at most about 0.5 * (k + 1) units.
  # A set of children matches its parent if the sums agree in at least
  # `min_frac` of either
  #   (a) all months in which the parent is reported, with unreported children
  #       counted as zero (handles series that were discontinued or replaced), or
  #   (b) the months in which the parent and every child are reported (handles
  #       detail that starts later than its parent, e.g. new light trucks split
  #       into domestic and foreign).
  # tA = months where the parent is reported; m = months where parent and all
  # children so far are reported. Unreported children count as zero.
  match_test <- function(a, t, k, tA, m) {
    ok <- abs(a - t) <= 0.6 * round_unit * (k + 1) + tol_rel * abs(t)
    c(full = sum(tA) >= 12 && mean(ok[tA]) >= min_frac,
      part = sum(m) >= 24 && mean(ok[m]) >= min_frac)
  }

  sub_end <- rep(NA_integer_, L)
  kids <- vector("list", L)
  get_end <- function(j) {
    if (!is.na(sub_end[j])) return(sub_end[j])
    r <- if (j < L) seq_children(j + 1, V[j, ]) else NULL
    if (is.null(r)) {
      sub_end[j] <<- j
      kids[j] <<- list(integer(0))
    } else {
      sub_end[j] <<- r$end
      kids[j] <<- list(r$kids)
    }
    sub_end[j]
  }
  seq_children <- function(start, target) {
    acc <- 0 * target
    j <- start
    ch <- integer(0)
    tA <- A[start - 1, ]
    m <- tA
    cand <- NULL
    look <- 0
    while (j <= L) {
      e   <- get_end(j)
      acc <- acc + sgn[j] * V[j, ]
      m   <- m & A[j, ]
      ch  <- c(ch, j)
      mt  <- match_test(acc, target, length(ch), tA, m)
      if (mt["full"]) return(list(end = e, kids = ch))
      # A match only on months where every child is reported (b) may be
      # premature: discontinued detail can be followed by its replacement series
      # (e.g. BEA rows "Tenant-occupied stationary homes" + "Tenant landlord
      # durables", then "Tenant-occupied, including landlord durables"). Look up
      # to 3 more siblings ahead for a match in all months before accepting it.
      if (!is.null(cand)) {
        look <- look + 1
        if (look >= 3) return(cand)
      }
      else if (mt["part"]) cand <- list(end = e, kids = ch)
      # No early exit when the running sum overshoots: some BEA components are
      # negative without a "Less:" label (e.g. "Employee reimbursement" under used autos)
      j <- e + 1
    }
    cand
  }
  root_end <- get_end(1)
  if (root_end < L * 0.5) {
    diag <- data.table::data.table(row = seq_len(L), desc = desc, sign = sgn, subtree_end = sub_end,
                       n_kids = lengths(kids), latest = V[, ncol(V)],
                       months_with_data = rowSums(A))
    if (!is.null(diag_file)) data.table::fwrite(diag, diag_file)
    .ismi_stop("ismi_infer_hierarchy", "could not infer the hierarchy (line 1's subtree ends at row ", root_end, " of ",
               L, ").", if (!is.null(diag_file)) paste(" Diagnostic written to", diag_file))
  }

  parent <- rep(NA_integer_, L)
  for (j in seq_len(L)) for (c in kids[[j]]) parent[c] <- j
  in_tree <- seq_len(L) <= root_end
  data.table::data.table(id = seq_len(L), label = desc, sign = sgn, parent = parent, n_kids = lengths(kids),
                         in_tree = in_tree)
}

#' Select the items at one level of a hierarchy
#'
#' @description
#' Keeps the nodes at depth \code{level} plus the leaves that stop above it, so the selection covers the whole basket
#' exactly once. The root has depth 0; a node's depth is its parent's plus one, except below \emph{transparent} nodes,
#' which are skipped when counting levels (their children take their place). For the US PCE table, level 4 with
#' "Household consumption expenditures (for services)" transparent gives the paper's level of detail. Any
#' classification works: a statistics office's item, subgroup, group and total.
#' @param hierarchy a data frame with \code{id} and \code{parent} (\code{NA} for the root), and optionally
#'   \code{label} and \code{in_tree}; for example the result of \code{\link{ismi_infer_hierarchy}}.
#' @param level the target depth.
#' @param transparent nodes skipped when counting levels: regular expressions matched against \code{label}, or ids.
#' @return The hierarchy as a \code{data.table} with the columns \code{n_kids}, \code{transparent}, \code{depth} and
#'   \code{selected}.
#' @examples
#' h <- data.frame(id = 1:6, parent = c(NA, 1, 1, 2, 2, 3),
#'                 label = c("All items", "Food", "Energy", "Bread", "Milk", "Fuel"))
#' ismi_select_level(
#'     hierarchy   = h
#'   , level       = 2
#'   , transparent = NULL
#'   )
#' @export
ismi_select_level <- function(hierarchy, level, transparent = NULL) {
  tr <- data.table::as.data.table(hierarchy)
  if (!all(c("id", "parent") %in% names(tr))) .ismi_stop("ismi_select_level", "the hierarchy needs `id` and `parent`.")
  if (!"in_tree" %in% names(tr)) tr[, in_tree := TRUE]
  if (!"label" %in% names(tr)) tr[, label := as.character(id)]
  tr[, n_kids := vapply(id, function(z) sum(tr$parent == z, na.rm = TRUE), 0L)]
  is_tp <- rep(FALSE, nrow(tr))
  if (length(transparent)) {
    is_tp <- if (is.character(transparent)) {
      Reduce(`|`, lapply(transparent, grepl, x = tr$label), FALSE)
    } else {
      tr$id %in% transparent
    }
  }
  tr[, transparent := is_tp & n_kids > 0]
  tr[, depth := NA_integer_]
  idx <- match(tr$parent, tr$id)
  roots <- which(is.na(tr$parent) & tr$in_tree)
  tr$depth[roots] <- 0L
  repeat {
    todo <- which(is.na(tr$depth) & !is.na(idx) & tr$in_tree)
    ready <- todo[!is.na(tr$depth[idx[todo]])]
    if (!length(ready)) break
    tr$depth[ready] <- tr$depth[idx[ready]] + ifelse(tr$transparent[idx[ready]], 0L, 1L)
  }
  D <- level
  tr[, selected := in_tree & !transparent & !is.na(depth) & (depth == D | (depth < D & n_kids == 0))]
  tr[]
}
