#' Pakistan CPI commodity indices from a long file
#'
#' @description
#' Reads PBS consumer price indices by commodity in long form, one row per commodity and month, with the columns
#' \code{date} (\code{"2016-07"}, \code{"2016M07"}, \code{"Jul-16"} or a date), \code{code} (the commodity number of the
#' PBS annex), \code{item} (its name), \code{weight} (basket weight, percent, base 2015-16) and \code{index} (base
#' 2015-16 = 100), and optionally \code{area} (\code{"urban"}, \code{"rural"}). A template is
#' \code{system.file("templates", "pk_cpi_template.csv", package = "ismi")}. The file written by
#' \code{as.data.frame()} of a panel (columns \code{item} for the code and \code{label} for the name) is read too.
#' \code{\link{ismi_pk_panel}} builds the same panel from the PBS monthly reviews; \code{\link{ismi_read_panel}} reads
#' other layouts (wide files, quarterly data).
#' @param file a CSV or Excel file, or a data frame.
#' @param sheet the Excel sheet.
#' @param area keep only this area when the file has an \code{area} column.
#' @return An \code{\link{ismi_panel}} with basket weights; \code{items} has \code{id} (the code), \code{label} (the
#'   name), \code{code} and \code{weight}; the element \code{area} holds the area.
#' @examples
#' f <- system.file("templates", "pk_cpi_template.csv", package = "ismi")
#' pk <-
#'   ismi_pk_read(
#'       file  = f
#'     , sheet = 1
#'     , area  = NULL
#'     )
#' pk
#' head(as.data.frame(pk))
#' @export
ismi_pk_read <- function(file, sheet = 1L, area = NULL) {
  fn <- "ismi_pk_read"
  d <- data.table::as.data.table(.ismi_read_table(file, sheet))
  data.table::setnames(d, tolower(trimws(names(d))))
  if ("label" %in% names(d)) {
    if ("code" %in% names(d)) d[, item := NULL] else data.table::setnames(d, "item", "code")
    data.table::setnames(d, "label", "item")
  }
  miss <- setdiff(c("date", "code", "item", "weight", "index"), names(d))
  if (length(miss)) .ismi_stop(fn, "missing column(s): ", paste(miss, collapse = ", "), ".")
  if (!is.null(area) && "area" %in% names(d)) d <- d[tolower(d$area) == tolower(area)]
  d[, date := ismi_parse_month(date)]
  if (anyNA(d$date)) .ismi_stop(fn, "some dates could not be read.")
  .ismi_pk_from_long(d, if (is.null(area)) NA_character_ else area)
}

.ismi_pk_from_long <- function(d, area) {
  d <- d[order(code, date)]
  if (anyDuplicated(d[, c("code", "date")])) .ismi_stop("ismi_pk_read", "a commodity appears twice in one month.")
  dates <- ismi_months(min(d$date), max(d$date))
  codes <- unique(d$code)
  P <- matrix(NA_real_, length(dates), length(codes), dimnames = list(NULL, as.character(codes)))
  P[cbind(match(d$date, dates), match(d$code, codes))] <- as.numeric(d$index)
  info <- d[!duplicated(d$code), c("code", "item", "weight")]
  info <- info[match(codes, info$code)]
  items <- data.frame(id = as.character(codes), label = as.character(info$item), code = info$code,
                      weight = as.numeric(info$weight), stringsAsFactors = FALSE)
  out <- ismi_panel(P, dates, as.numeric(info$weight), "basket", items, "month")
  out$area <- area
  out
}

#' Addresses of the PBS monthly reviews on price indices
#'
#' @description
#' The Pakistan Bureau of Statistics publishes, for every month, a \emph{Monthly Review on Price Indices} whose annexes
#' give the CPI index of every commodity with its basket weight: Annexure A for the urban CPI (94 commodities, base
#' 2015-16) and Annexure B for the rural CPI (89). Each review gives the index of the current month, the previous month
#' and the same month a year earlier, so consecutive reviews overlap. The file names have changed over the years;
#' \code{ismi_pk_review_urls()} lists the candidate addresses for each month, in the order
#' \code{\link{ismi_pk_download}} tries them. Give your own addresses to \code{ismi_pk_download(urls = )} when the site
#' changes again.
#' @param months the months (dates).
#' @return A \code{data.table}: \code{month}, \code{url} (several rows per month, in order of preference).
#' @examples
#' ismi_pk_review_urls(
#'     months = ismi_months("2024-01-01", n = 2)
#'   )
#' @export
ismi_pk_review_urls <- function(months) {
  months <- ismi_parse_month(months)
  site <- "https://www.pbs.gov.pk"
  data.table::rbindlist(lapply(months, function(m) {
    y <- format(m, "%Y")
    mon <- format(m, "%B")
    lo <- tolower(mon)
    u <- c(sprintf("%s/wp-content/uploads/2020/07/Monthly-Review-%s-%s.pdf", site, mon, y),
           sprintf("%s/wp-content/uploads/2020/07/Monthly-Review-%s-%s.docx", site, mon, y),
           sprintf("%s/sites/default/files/price_statistics/cpi/Monthly%%20Review%%20%s%%2C%%20%s.docx", site, mon, y),
           sprintf("%s/sites/default/files/price_statistics/cpi/Monthly%%20Review%%20%s%%2C%%20%s.pdf", site, mon, y),
           sprintf("%s/sites/default/files/price_statistics/cpi/CPI_Review_%s_%s.pdf", site, mon, y),
           sprintf("%s/sites/default/files/price_statistics/cpi/cpi_review_%s_%s.pdf", site, lo, y),
           sprintf("%s/sites/default/files//price_statistics/monthly_price_indices/%s/cpi_review_%s_%s.pdf", site, y, lo, y))
    data.table::data.table(month = m, url = u)
  }))
}

#' Download the PBS monthly reviews
#'
#' @description
#' Downloads one review per month into \code{dest_dir}, trying the candidate addresses of
#' \code{\link{ismi_pk_review_urls}} (or those given) until a file that starts like a PDF or a Word document arrives.
#' Files already in \code{dest_dir} are kept. Runs on any computer that can reach \url{https://www.pbs.gov.pk}.
#' @param months the months.
#' @param dest_dir the folder of the files.
#' @param urls optional \code{data.table} with \code{month} and \code{url} (as from \code{ismi_pk_review_urls()}).
#' @param quiet suppress progress messages.
#' @return A \code{data.table}: \code{month}, \code{file} (\code{NA} when no address worked), \code{url}.
#' @examples
#' \donttest{
#' if (curl::has_internet()) {
#'   got <-
#'     ismi_pk_download(
#'         months   = ismi_months("2024-01-01", n = 2)
#'       , dest_dir = tempdir()
#'       , urls     = NULL
#'       , quiet    = TRUE
#'       )
#' }
#' }
#' @export
ismi_pk_download <- function(months, dest_dir, urls = NULL, quiet = FALSE) {
  months <- ismi_parse_month(months)
  dir.create(dest_dir, showWarnings = FALSE, recursive = TRUE)
  if (is.null(urls)) urls <- ismi_pk_review_urls(months)
  data.table::rbindlist(lapply(months, function(m) {
    have <- list.files(dest_dir, pattern = paste0("^pbs_review_", format(m, "%Y_%m"), "\\.(pdf|docx)$"), full.names = TRUE)
    if (length(have)) return(data.table::data.table(month = m, file = have[1L], url = NA_character_))
    for (u in urls$url[urls$month == m]) {
      ext <- if (grepl("\\.docx$", u, ignore.case = TRUE)) "docx" else "pdf"
      f <- file.path(dest_dir, sprintf("pbs_review_%s.%s", format(m, "%Y_%m"), ext))
      ok <- tryCatch({
        utils::download.file(u, f, mode = "wb", quiet = TRUE)
        .ismi_file_kind(f) == ext
      }, error = function(e) FALSE, warning = function(w) FALSE)
      if (isTRUE(ok)) {
        if (!quiet) message(format(m, "%b %Y"), ": ", u)
        return(data.table::data.table(month = m, file = f, url = u))
      }
      if (file.exists(f)) unlink(f)
    }
    if (!quiet) message(format(m, "%b %Y"), ": no address worked")
    data.table::data.table(month = m, file = NA_character_, url = NA_character_)
  }))
}

.ismi_file_kind <- function(f) {
  if (!file.exists(f) || file.size(f) < 1000) return("none")
  b <- readBin(f, "raw", 4L)
  if (identical(b, as.raw(c(0x25, 0x50, 0x44, 0x46)))) return("pdf")
  if (identical(b[1:2], as.raw(c(0x50, 0x4b)))) return("docx")
  "other"
}

#' Read the commodity annexes of a PBS monthly review
#'
#' @description
#' Extracts the commodity tables of a PBS \emph{Monthly Review on Price Indices} (PDF through \pkg{pdftools}, Word
#' through \pkg{xml2}): for each area, every commodity row "code, item, weight, index of the current month, of the
#' previous month and of the same month a year earlier" (the percentage changes that follow are not needed). Group rows
#' (no commodity code) are kept with \code{code = NA}. An item name broken over two lines is joined. The three months
#' are the review month \eqn{t}{t}, \eqn{t - 1}{t - 1} and \eqn{t - 12}{t - 12}; the review month is read from the file
#' name (\code{pbs_review_YYYY_MM}) or given.
#' @param file a review (\code{.pdf} or \code{.docx}), or the text of one (a character vector of lines, for testing).
#' @param month the review month (default from the file name).
#' @param areas the annexes to read: \code{"urban"} (Annexure A) and/or \code{"rural"} (Annexure B).
#' @return A long \code{data.table}: \code{review}, \code{area}, \code{code}, \code{item}, \code{weight}, \code{date},
#'   \code{role} (\code{"current"}, \code{"previous"}, \code{"year_ago"}), \code{index}.
#' @examples
#' txt <- c(
#'     "Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities (2015-16=100)"
#'   , " General 100.0000 126.77 124.95 114.58 + 1.46 + 10.64"
#'   , " Food and non-alcoholic Bevera 30.4215 123.19 118.77 109.39 + 3.72 + 12.62"
#'   , "01 Wheat 0.6120 108.06 108.38 99.37 - 0.30 + 8.75"
#'   , "02 Wheat flour 3.0075 109.66 108.26 100.47 + 1.29 + 9.15"
#'   , "Annexure B:CPI (Rural) Index Numbers by Commodity Groups & Commodities (2015-16=100)"
#'   , "01 Wheat 0.9000 107.00 106.00 99.00 + 0.94 + 8.08"
#'   )
#' ismi_pk_parse_review(
#'     file  = txt
#'   , month = "2019-08"
#'   , areas = c("urban", "rural")
#'   )
#' @export
ismi_pk_parse_review <- function(file, month = NULL, areas = c("urban", "rural")) {
  fn <- "ismi_pk_parse_review"
  areas <- match.arg(areas, c("urban", "rural"), several.ok = TRUE)
  if (length(file) > 1L || !file.exists(file[1L])) {
    lines <- as.character(file)
    if (is.null(month)) .ismi_stop(fn, "give the review month for text input.")
  } else {
    if (is.null(month)) {
      mm <- regmatches(basename(file), regexpr("\\d{4}_\\d{2}", basename(file)))
      if (!length(mm)) .ismi_stop(fn, "give the review month (the file name does not hold YYYY_MM).")
      month <- sub("_", "-", mm)
    }
    lines <- .ismi_review_lines(file)
  }
  m <- ismi_parse_month(month)
  if (is.na(m)) .ismi_stop(fn, "the review month could not be read.")
  lines <- enc2utf8(as.character(lines))
  lines <- gsub(intToUtf8(0x2212), "-", lines, fixed = TRUE, useBytes = TRUE)
  lines <- gsub("[[:space:]]+", " ", lines)
  # the table headers ("CPI (Urban) Index Numbers by Commodity ..."); the narrative may also name the annexes, so the
  # last header of each kind is used
  pick <- function(rx_main, rx_fallback) {
    h <- grep(rx_main, lines, ignore.case = TRUE)
    if (!length(h)) h <- grep(rx_fallback, lines)
    if (length(h)) max(h) else integer(0)
  }
  hdr_u <- pick("CPI ?\\(Urban\\).{0,40}Index Numbers|Index Numbers.{0,40}\\(Urban\\)", "Annexure[- ]?A\\b")
  hdr_r <- pick("CPI ?\\(Rural\\).{0,40}Index Numbers|Index Numbers.{0,40}\\(Rural\\)", "Annexure[- ]?B\\b")
  ends <- grep("Annexure[- ]?[C-Z]\\b|Sensitive Price Indicator|Wholesale Price Index", lines)
  section <- function(h, others) {
    if (!length(h)) return(character(0))
    stop_at <- c(others[others > h], ends[ends > h], length(lines) + 1L)
    lines[h:(min(stop_at) - 1L)]
  }
  out <- list()
  if ("urban" %in% areas) out$urban <- .ismi_parse_annex(section(hdr_u, hdr_r), "urban", m)
  if ("rural" %in% areas) out$rural <- .ismi_parse_annex(section(hdr_r, hdr_u), "rural", m)
  res <- data.table::rbindlist(out)
  if (!nrow(res)) warning(fn, "(): no commodity rows found in ", if (length(file) == 1L) file else "the text", ".", call. = FALSE)
  res
}

.ismi_review_lines <- function(file) {
  kind <- .ismi_file_kind(file)
  if (kind == "pdf") {
    if (!requireNamespace("pdftools", quietly = TRUE)) .ismi_stop("ismi_pk_parse_review", "install the 'pdftools' package.")
    return(unlist(strsplit(pdftools::pdf_text(file), "\n", fixed = TRUE)))
  }
  if (kind == "docx") {
    if (!requireNamespace("xml2", quietly = TRUE)) .ismi_stop("ismi_pk_parse_review", "install the 'xml2' package.")
    tmp <- tempfile()
    utils::unzip(file, files = "word/document.xml", exdir = tmp)
    doc <- xml2::read_xml(file.path(tmp, "word", "document.xml"))
    ns <- xml2::xml_ns(doc)
    body <- xml2::xml_children(xml2::xml_find_first(doc, ".//w:body", ns))
    out <- character(0)
    for (node in body) {
      if (xml2::xml_name(node) == "tbl") {
        for (tr in xml2::xml_find_all(node, ".//w:tr", ns)) {
          cells <- vapply(xml2::xml_find_all(tr, "./w:tc", ns), function(tc) trimws(xml2::xml_text(tc)), "")
          out <- c(out, paste(cells, collapse = " "))
        }
      } else {
        out <- c(out, xml2::xml_text(node))
      }
    }
    return(out)
  }
  .ismi_stop("ismi_pk_parse_review", "not a PDF or Word file: ", file, ".")
}

.ismi_parse_annex <- function(lines, area, m) {
  if (!length(lines)) return(NULL)
  num <- "(-?[0-9]+(?:\\.[0-9]+)?)"
  rx <- paste0("^\\s*([0-9]{1,3})?\\s*([A-Za-z(][^0-9]*?[A-Za-z.)&,/'-]?)\\s+", num, "\\s+", num, "\\s+", num, "\\s+",
               num, "(\\s.*)?$")
  carry <- ""
  rows <- list()
  for (ln in lines) {
    ln <- trimws(ln)
    if (!nzchar(ln)) next
    full <- if (nzchar(carry)) paste(carry, ln) else ln
    mt <- regmatches(full, regexec(rx, full, perl = TRUE))[[1L]]
    if (length(mt) && nzchar(mt[1L])) {
      w <- as.numeric(mt[4L])
      idx <- as.numeric(mt[5:7])
      if (is.finite(w) && w <= 100 && all(is.finite(idx)) && all(idx > 0)) {
        rows[[length(rows) + 1L]] <- data.table::data.table(code = if (nzchar(mt[2L])) as.integer(mt[2L]) else NA_integer_,
                                                            item = trimws(mt[3L]), weight = w, cur = idx[1L],
                                                            prev = idx[2L], ya = idx[3L])
      }
      carry <- ""
    } else if (grepl("^[0-9]{1,3}\\s+[A-Za-z]", ln) && !grepl("[0-9]+\\.[0-9]+", ln)) {
      carry <- ln
    } else {
      carry <- ""
    }
  }
  if (!length(rows)) return(NULL)
  r <- data.table::rbindlist(rows)
  r <- r[!grepl("^(Item|Weight|Index|Group|No)\\b", item, ignore.case = TRUE)]
  dts <- c(current = m, previous = seq(m, by = "-1 month", length.out = 2L)[2L], year_ago = seq(m, by = "-1 year", length.out = 2L)[2L])
  data.table::rbindlist(lapply(names(dts), function(role) {
    data.table::data.table(review = m, area = area, code = r$code, item = r$item, weight = r$weight, date = dts[[role]],
                           role = role, index = r[[c(current = "cur", previous = "prev", year_ago = "ya")[[role]]]])
  }))
}

#' A commodity panel from PBS monthly reviews
#'
#' @description
#' Combines the rows read by \code{\link{ismi_pk_parse_review}} from many reviews into one panel. Each month appears in
#' up to three reviews (as the current month, the previous month of the next review and the year-earlier month a year
#' later). The value of the month's own review is used when available, then the later reviews (which carry
#' revisions); the largest relative difference between the sources of a month is reported per commodity, as a check of
#' the extraction. Group rows are dropped; commodities are identified by their code, and the basket weight is the one
#' most often printed.
#' @param parsed a \code{data.table} from \code{\link{ismi_pk_parse_review}} (several reviews stacked).
#' @param area \code{"urban"} or \code{"rural"}.
#' @param prefer \code{"current"} (the month's own review first, the default) or \code{"latest"} (the latest review
#'   that prints the month).
#' @return An \code{\link{ismi_panel}} (as from \code{\link{ismi_pk_read}}) with an extra element \code{check} (per
#'   commodity: the number of months, the months with more than one source and the largest relative difference).
#' @examples
#' txt <- function(cur, prev, ya) {
#'   c(
#'       "Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities"
#'     , sprintf("01 Wheat 0.6120 %.2f %.2f %.2f + 0.10 + 1.00", cur, prev, ya)
#'     )
#' }
#' p <- rbind(ismi_pk_parse_review(txt(101, 100, 95), "2020-02", "urban"),
#'            ismi_pk_parse_review(txt(102, 101, 96), "2020-03", "urban"))
#' pk <-
#'   ismi_pk_panel(
#'       parsed = p
#'     , area   = c("urban", "rural")[1]
#'     , prefer = c("current", "latest")[1]
#'     )
#' pk$prices
#' pk$check
#' @export
ismi_pk_panel <- function(parsed, area = c("urban", "rural"), prefer = c("current", "latest")) {
  area <- match.arg(area)
  prefer <- match.arg(prefer)
  d <- data.table::as.data.table(parsed)
  keep <- tolower(d$area) == area & !is.na(d$code)
  d <- d[keep]
  if (!nrow(d)) .ismi_stop("ismi_pk_panel", "no commodity rows for the ", area, " CPI.")
  chk <- d[, list(n_src = .N, spread = if (.N > 1L) (max(index) - min(index)) / mean(index) else 0), by = c("code", "date")]
  chk <- chk[, list(months = .N, months_multi = sum(n_src > 1L), max_rel_diff = max(spread)), by = "code"]
  rank_role <- c(current = 1L, previous = 2L, year_ago = 3L)
  if (prefer == "current") {
    d[, ord := rank_role[role] * 1e6 - as.numeric(review)]
  } else {
    d[, ord := -as.numeric(review)]
  }
  data.table::setorderv(d, c("code", "date", "ord"))
  best <- d[!duplicated(d[, c("code", "date")])]
  wt <- d[, list(weight = as.numeric(names(which.max(table(weight))))), by = "code"]
  it <- d[, list(item = names(which.max(table(item)))), by = "code"]
  best[, weight := wt$weight[match(code, wt$code)]]
  best[, item := it$item[match(code, it$code)]]
  out <- .ismi_pk_from_long(best[, c("date", "code", "item", "weight", "index")], area)
  out$check <- chk
  out
}


#' Link an older index series to a newer base
#'
#' @description
#' Splices an index on an older base (for example PBS base 2007-08) to a newer one (base 2015-16) by the ratio of their
#' means over the overlap: \eqn{\tilde P^{\mathrm{old}}_t = P^{\mathrm{old}}_t \cdot \bar P^{\mathrm{new}}_O / \bar
#' P^{\mathrm{old}}_O}{P-old-linked[t] = P-old[t] mean(P-new over O) / mean(P-old over O)}, used before the first month of
#' the new series. Column by column for matrices whose columns are matched (see \code{\link{ismi_pk_match_items}} for
#' matching the commodities of two baskets). Monthly inflation of the linked series is that of the old series before
#' the link and of the new series after it.
#' @param new,old vectors or matrices on the same monthly grid.
#' @param overlap the linking months (logical or integer index).
#' @return The spliced series, with the shape of \code{new}.
#' @examples
#' new <- c(NA, NA, 100, 102, 104)
#' old <- c(180, 185, 190, 194, NA)
#' ismi_splice(
#'     new     = new
#'   , old     = old
#'   , overlap = 3:4
#'   )
#' @export
ismi_splice <- function(new, old, overlap) {
  N <- as.matrix(new)
  O <- as.matrix(old)
  if (!all(dim(N) == dim(O))) .ismi_stop("ismi_splice", "`new` and `old` must have the same shape.")
  out <- N
  for (j in seq_len(ncol(N))) {
    r <- mean(N[overlap, j], na.rm = TRUE) / mean(O[overlap, j], na.rm = TRUE)
    if (!is.finite(r)) next
    first_new <- which(!is.na(N[, j]))[1L]
    if (is.na(first_new)) {
      out[, j] <- O[, j] * r
      next
    }
    before <- seq_len(first_new - 1L)
    out[before, j] <- O[before, j] * r
  }
  if (ncol(out) == 1L) as.vector(out) else out
}

#' Match the commodities of two baskets by name
#'
#' @description
#' Proposes a mapping between the commodity lists of two CPI bases (for example PBS 2007-08 and 2015-16) by
#' normalized names: exact matches first, then the closest name by generalized Levenshtein distance relative to the
#' name length. The result is meant to be checked and edited before it is used with \code{\link{ismi_splice}}.
#' @param old,new data frames with \code{code} and \code{item}, or panels (\code{\link{ismi_panel}}: their \code{items}
#'   with \code{id} and \code{label} are used).
#' @param max_dist the largest relative distance accepted (default 0.25).
#' @return A \code{data.table}: \code{new_code}, \code{new_item}, \code{old_code}, \code{old_item}, \code{distance},
#'   \code{exact}.
#' @examples
#' ismi_pk_match_items(
#'     old      = data.frame(code = 1:3, item = c("Wheat", "Wheat Flour", "Rice Basmati")),
#'     new      = data.frame(code = 1:3, item = c("Wheat flour", "Wheat", "Rice")),
#'     max_dist = 0.5
#'   )
#' @export
ismi_pk_match_items <- function(old, new, max_dist = 0.25) {
  prep <- function(d) {
    d <- as.data.frame(if (inherits(d, "ismi_panel")) d$items else d, stringsAsFactors = FALSE)
    if (!"item" %in% names(d) && "label" %in% names(d)) d$item <- d$label
    if (!"code" %in% names(d) && "id" %in% names(d)) d$code <- d$id
    d
  }
  old <- prep(old)
  new <- prep(new)
  norm <- function(x) gsub("[^a-z0-9]+", " ", tolower(trimws(x)))
  on <- norm(old$item)
  nn <- norm(new$item)
  D <- utils::adist(nn, on) / pmax(outer(nchar(nn), nchar(on), pmax), 1)
  j <- apply(D, 1L, which.min)
  dist <- D[cbind(seq_along(nn), j)]
  ok <- dist <= max_dist
  data.table::data.table(new_code = new$code, new_item = new$item, old_code = ifelse(ok, old$code[j], NA),
                         old_item = ifelse(ok, old$item[j], NA_character_), distance = round(dist, 3), exact = dist == 0)
}

#' Pakistan predictors
#'
#' @description
#' Reads a monthly file of Pakistan predictors (template: \code{system.file("templates", "pk_controls_template.csv",
#' package = "ismi")}) with \code{date} and \code{cpi} (the headline index of the same area as the commodity panel)
#' and, when present, \code{policy_rate} (SBP), \code{infexp} (SBP-IBA survey), \code{pib10y} (10-year PIB yield),
#' \code{pkr_usd}, \code{kse100}, \code{lsm}, \code{oil}, \code{m2}, \code{remit}, and builds the analogues of the
#' paper's controls with \code{\link{ismi_make_controls}} and \code{ismi_control_recipe("pk")}: \code{pi1}
#' \eqn{= 1200\,\Delta\log \mathrm{cpi}}{= 1200 dlog cpi}, \code{pi3}, \code{pi12} from \code{cpi}; \code{infexp}
#' (last month's \code{pi12} where the survey is missing); \code{real_rate} (\code{policy_rate} minus \code{pi12});
#' \code{spread} (\code{pib10y} minus \code{policy_rate}); and the 12-month changes \code{pkr_dep}, \code{kse_ret},
#' \code{lsm_growth}, \code{oil_growth}, \code{m2_growth}, \code{remit_growth}. Series that are missing are
#' skipped.
#' @param file a CSV file, or a data frame with the same columns.
#' @return A \code{data.table}: the raw columns and the controls.
#' @examples
#' f <- system.file("templates", "pk_controls_template.csv", package = "ismi")
#' ismi_pk_controls(
#'     file = f
#'   )
#' @export
ismi_pk_controls <- function(file) {
  d <- if (is.data.frame(file)) data.table::as.data.table(file) else data.table::fread(file)
  data.table::setnames(d, tolower(trimws(names(d))))
  if (!all(c("date", "cpi") %in% names(d))) .ismi_stop("ismi_pk_controls", "the file needs `date` and `cpi`.")
  d[, date := ismi_parse_month(date)]
  data.table::setorderv(d, "date")
  g <- ismi_months(min(d$date), max(d$date))
  d <- d[match(g, d$date)]
  d[, date := g]
  suppressMessages(ismi_make_controls(d, ismi_control_recipe("pk"), "month", keep_raw = TRUE))
}

#' Simulated Pakistan-shaped data
#'
#' @description
#' A stand-in with the shape of the PBS urban CPI (94 commodities with basket weights, indices with base 2015-16 = 100)
#' and of the Pakistan predictors, built by \code{\link{ismi_simulate}} with a fixed basket. It is used by the examples
#' and by the Pakistan vignette when the real files are not available; its numbers say nothing about Pakistan.
#' @param start,end the first and last month.
#' @param n_items the number of commodities.
#' @param seed random seed.
#' @return A list: \code{cpi} (an \code{\link{ismi_panel}} with basket weights) and \code{controls} (a \code{data.table} as from
#'   \code{\link{ismi_pk_controls}}).
#' @examples
#' s <-
#'   ismi_pk_simulate(
#'       start   = "2008-07-01"
#'     , end     = "2026-11-01"
#'     , n_items = 94
#'     , seed    = 42
#'     )
#' s$cpi
#' @export
ismi_pk_simulate <- function(start = "2008-07-01", end = "2026-11-01", n_items = 94L, seed = 42L) {
  dates <- ismi_months(start, end)
  Tn <- length(dates)
  sim <- ismi_simulate(n_months = Tn, n_categories = n_items, start = start, phi = 0.98, sd_g = 0.6, basket = TRUE,
                       base_period = c("2015-07-01", "2016-06-01"), seed = seed)
  set.seed(seed + 1L)
  P <- sim$prices
  colnames(P) <- as.character(seq_len(n_items))
  items <- data.frame(id = colnames(P), label = paste("Commodity", seq_len(n_items)), code = seq_len(n_items),
                      weight = sim$weights, group = sim$groups, stringsAsFactors = FALSE)
  cpi <- ismi_panel(P, dates, sim$weights, "basket", items, "month")
  cpi$area <- "urban (simulated)"
  ctrl <- data.table::data.table(date = dates, cpi = sim$macro$p,
                                 policy_rate = pmax(5, 10 + as.numeric(stats::arima.sim(list(ar = 0.98), Tn, sd = 0.5))),
                                 pkr_usd = 60 * exp(cumsum(stats::rnorm(Tn, 0.006, 0.02))),
                                 kse100 = 9000 * exp(cumsum(stats::rnorm(Tn, 0.008, 0.06))),
                                 lsm = 100 * exp(cumsum(stats::rnorm(Tn, 0.002, 0.03))),
                                 oil = 70 * exp(cumsum(stats::rnorm(Tn, 0, 0.08))))
  list(cpi = cpi, controls = ismi_pk_controls(ctrl))
}
