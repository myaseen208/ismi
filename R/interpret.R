#' Plain-language reading of an index or an evaluation
#'
#' @description
#' Turns the numbers into sentences: a headline, findings, cautions and a short guide to reading them. Used by
#' \code{\link{ismi_app}} and useful in reports.
#' \itemize{
#'   \item For an \code{"ismi"} object: the latest value and its percentile in the history of the index, the change
#'     over the last year, the latest shares \eqn{S^+}{S+} and \eqn{S^-}{S-}, the share of category-periods in runs
#'     against the \eqn{2^{-k}}{2^-k} expected from independent shocks (consecutive rule without a threshold), and the
#'     length of the sample.
#'   \item For an \code{"ismi_eval"} object: the in-sample coefficient of the index with controls at each horizon and its
#'     significance, the peak price response in the local projections, and the share of out-of-sample comparisons that
#'     the index wins.
#' }
#' The sentences describe the estimates; they are not forecasts.
#' @param x an \code{"ismi"} or \code{"ismi_eval"} object.
#' @param ... ignored.
#' @return A list of class \code{"ismi_interpretation"}: \code{headline}, \code{findings}, \code{cautions},
#'   \code{guide}. \code{format()} gives the text lines; \code{print()} shows them.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' ismi_interpret(
#'     x = x
#'   )
#' @export
ismi_interpret <- function(x, ...) UseMethod("ismi_interpret")

#' @rdname ismi_interpret
#' @export
ismi_interpret.ismi <- function(x, ...) {
  d <- x$data[!is.na(x$data$ISMI)]
  s <- x$settings
  if (!nrow(d)) return(.ismi_interp("No period has a full benchmark window yet.", character(0),
                                    "Lengthen the sample or shorten the window.", .ismi_guide_index()))
  last <- d[nrow(d)]
  pct <- round(100 * mean(d$ISMI <= last$ISMI))
  ppy <- ismi_periods_per_year(s$freq)
  dir <- if (last$ISMI > 0.05) "upward" else if (last$ISMI < -0.05) "downward" else "no clear"
  head <- sprintf("In %s the index is %.2f: %s momentum in category inflation (percentile %d of its history).",
                  .ismi_fmt(last$date, s$freq), last$ISMI, dir, pct)
  f <- c(sprintf("%.0f%% of the basket is in a run of positive shocks and %.0f%% in a run of negative shocks.",
                 100 * last$S_pos, 100 * last$S_neg))
  if (nrow(d) > ppy) {
    prev <- d$ISMI[nrow(d) - ppy]
    f <- c(f, sprintf("A year earlier the index was %.2f, so it has %s by %.2f.", prev,
                      if (last$ISMI >= prev) "risen" else "fallen", abs(last$ISMI - prev)))
  }
  f <- c(f, sprintf("Over %s to %s it averaged %.2f and ranged from %.2f to %.2f.", .ismi_fmt(min(d$date), s$freq),
                    .ismi_fmt(max(d$date), s$freq), mean(d$ISMI), min(d$ISMI), max(d$ISMI)))
  keep <- x$dates >= s$start
  av <- x$mom$avail[keep, , drop = FALSE]
  sp <- mean(x$mom$pos[keep, , drop = FALSE][av])
  sn <- mean(x$mom$neg[keep, , drop = FALSE][av])
  if (s$rule == "consecutive" && s$min_size == 0) {
    f <- c(f, sprintf("Category-%ss in runs: %.3f positive and %.3f negative, against %.3f each with independent shocks.",
                      s$freq, sp, sn, 2^-s$k))
  }
  ca <- character(0)
  n_years <- nrow(d) / ppy
  if (n_years < 10) ca <- c(ca, sprintf("The index covers only %.1f years; tests of its forecasting value will be imprecise.",
                                        n_years))
  if (length(x$categories) < 30) ca <- c(ca, sprintf("With %d categories the index moves in steps; each category weighs a lot.",
                                                      length(x$categories)))
  if (s$window_type == "expanding") ca <- c(ca, "With an expanding window the benchmark adapts slowly to changes in trend inflation.")
  .ismi_interp(head, f, ca, .ismi_guide_index())
}

#' @rdname ismi_interpret
#' @export
ismi_interpret.ismi_eval <- function(x, ...) {
  f <- character(0)
  ca <- character(0)
  head <- "Evaluation of the index."
  if (!is.null(x$insample)) {
    fits <- x$insample$fits
    hs <- x$settings$horizons
    nsp <- length(fits) / length(hs)
    idx <- as.integer(seq_along(hs) * nsp)
    for (j in seq_along(hs)) {
      z <- fits[[idx[j]]]
      cf <- as.data.frame(z$coef)
      cf <- cf[cf$term == "ISMI", , drop = FALSE]
      if (!nrow(cf)) next
      f <- c(f, sprintf("Horizon %d %ss, with %s: coefficient %.2f (s.e. %.2f, p = %.3f, n = %d).", hs[j],
                        x$settings$freq, if (length(x$settings$controls)) "controls" else "current inflation only",
                        cf$estimate, cf$se, cf$p, z$n))
    }
    sig <- vapply(idx, function(i) {
      cf <- as.data.frame(fits[[i]]$coef)
      cf <- cf[cf$term == "ISMI", , drop = FALSE]
      nrow(cf) && cf$p < 0.05 && cf$estimate > 0
    }, NA)
    head <- if (any(sig)) {
      sprintf("The index predicts inflation at %d of %d horizons in sample (positive and significant at 5%%).",
              sum(sig), length(sig))
    } else {
      "In sample, the index is not a significant positive predictor of inflation at these horizons."
    }
  }
  if (!is.null(x$lp)) {
    keep <- x$lp$var == "ISMI"
    l <- x$lp[keep]
    if (nrow(l)) {
      k <- which.max(abs(l$b))
      f <- c(f, sprintf("Price level after a one-standard-deviation index surprise: peak %+.2f%% at horizon %d (90%% band %+.2f to %+.2f).",
                        l$b[k], l$h[k], l$b[k] - 1.645 * l$se[k], l$b[k] + 1.645 * l$se[k]))
    }
  }
  if (!is.null(x$oos)) {
    o <- x$oos[!is.na(x$oos$stat)]
    oo <- o[o$method %in% "ols"]
    if (nrow(oo)) f <- c(f, sprintf("Out of sample (OLS) the index lowers the RMSFE in %d of %d comparisons.",
                                    sum(oo$stat < 1), nrow(oo)))
    rr <- o[o$method %in% "ridge"]
    if (nrow(rr)) f <- c(f, sprintf("Ridge: adding the index changes the RMSFE by %+.1f%% on average; against the random walk %+.1f%%.",
                                    mean(rr$stat), mean(rr$stat_rw)))
    aa <- o[o$method %in% "alasso"]
    if (nrow(aa)) f <- c(f, sprintf("Adaptive lasso (an extension): adding the index changes the RMSFE by %+.1f%% on average, and the index is kept at %.0f%% of forecast dates.",
                                    mean(aa$stat), 100 * mean(aa$sel, na.rm = TRUE)))
    if (nrow(o) && max(o$n, na.rm = TRUE) < 60) ca <- c(ca, "Few out-of-sample forecasts: the comparisons are imprecise.")
  }
  ca <- c(ca, "Overlapping horizons make the effective sample much smaller than the number of periods.")
  .ismi_interp(head, f, ca, paste("In-sample coefficients are from Newey-West regressions on a common sample; the",
                                  "out-of-sample comparisons use expanding windows, so only data available at each date",
                                  "enter a forecast. A ratio below 1 (OLS) or a negative change (ridge) favours the index."))
}

.ismi_interp <- function(headline, findings, cautions, guide) {
  structure(list(headline = headline, findings = findings, cautions = cautions, guide = guide),
            class = "ismi_interpretation")
}

.ismi_guide_index <- function() {
  paste("The index is the share of the basket whose inflation has come in above its own benchmark in each of the",
        "last k periods, minus the share that has come in below. It runs from -1 to 1; values near zero mean no",
        "common direction. It measures how widespread persistent surprises are, not how large they are.")
}

#' @rdname ismi_interpret
#' @param width the line width for wrapping (default: the console width, \code{getOption("width")}).
#' @export
format.ismi_interpretation <- function(x, width = getOption("width", 80L), ...) {
  w <- function(s, ind = "") strwrap(s, width = width, prefix = ind, initial = ind)
  out <- w(x$headline)
  if (length(x$findings)) out <- c(out, "", "Findings:", unlist(lapply(x$findings, function(s) w(s, "  "))))
  if (length(x$cautions)) out <- c(out, "", "Cautions:", unlist(lapply(x$cautions, function(s) w(s, "  "))))
  c(out, "", w(x$guide))
}

#' @rdname ismi_interpret
#' @export
print.ismi_interpretation <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}
