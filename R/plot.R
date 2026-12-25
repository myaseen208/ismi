## Formal graphics: theme, palette, labels, and saving to PDF, TikZ or PNG

.ismi_tex <- function() {
  isTRUE(getOption("ismi.tex", FALSE))
}

## labels of the series: TeX for TikZ output, plotmath otherwise
.ismi_label_map <- list(
  pos = c(tex = "Positive momentum share, $S^{+}_{t}$", pm = "paste('Positive momentum share, ', italic(S)[t]^{+''})"),
  neg = c(tex = "Negative momentum share, $S^{-}_{t}$", pm = "paste('Negative momentum share, ', italic(S)[t]^{-''})"),
  ismi = c(tex = "ISMI", pm = "'ISMI'"),
  infl = c(tex = "12-month inflation", pm = "'12-month inflation'"),
  ind = c(tex = "Independent surprises, $2^{-k}$", pm = "paste('Independent surprises, ', 2^-italic(k))"),
  rpos = c(tex = "Positive runs", pm = "'Positive runs'"),
  rneg = c(tex = "Negative runs", pm = "'Negative runs'"),
  ISMI = c(tex = "ISMI", pm = "'ISMI'"),
  S_pos = c(tex = "$S^{+}$", pm = "italic(S)^{+''}"),
  S_neg = c(tex = "$S^{-}$", pm = "italic(S)^{-''}")
)

.ismi_tex_escape <- function(x) {
  x <- gsub("\\", "\\textbackslash{}", x, fixed = TRUE)
  gsub("([%&#_])", "\\\\\\1", x)
}

## legend labels, resolved when the plot is drawn
.ismi_labels <- function(keys) {
  keys <- as.character(keys)
  known <- keys %in% names(.ismi_label_map)
  if (.ismi_tex()) {
    out <- .ismi_tex_escape(keys)
    out[known] <- vapply(.ismi_label_map[keys[known]], function(m) m[["tex"]], character(1L))
    return(out)
  }
  pm <- ifelse(known, "", .ismi_deparse(keys))
  pm[known] <- vapply(.ismi_label_map[keys[known]], function(m) m[["pm"]], character(1L))
  parse(text = pm)
}

.ismi_deparse <- function(x) {
  vapply(x, function(s) deparse(s), character(1L), USE.NAMES = FALSE)
}

## facet labeller with the same rules
.ismi_labeller <- function(labels) {
  lab <- lapply(labels, as.character)
  if (.ismi_tex()) {
    return(lapply(lab, function(v) as.character(.ismi_labels(v))))
  }
  lapply(lab, function(v) as.list(.ismi_labels(v)))
}

#' A formal theme and palette for the graphs of the package
#'
#' @description
#' \code{theme_ismi()} is the \pkg{ggplot2} theme used by every graph of the package: a framed panel, ticks pointing
#' inwards, no grid (or a faint one), plain strip titles aligned left and a legend without a title below the panel.
#' It suits journal figures and prints well in black and white. \code{ismi_palette()} gives the colours: in the
#' default \code{"colour"} palette the index is dark blue, the positive share dark red and the negative share blue;
#' in \code{"grey"} all series are black or grey. The series are also told apart by line type, so either palette
#' reads in grey print. Set \code{options(ismi.palette = "grey")} to use the grey palette everywhere.
#' @param base_size base font size in points.
#' @param base_family font family; \code{""} uses the device default (with \code{\link{ismi_save}} to TikZ the text
#'   is set by LaTeX in the document font).
#' @param grid draw faint major grid lines.
#' @param legend legend position: \code{"bottom"}, \code{"top"}, \code{"right"} or \code{"none"}.
#' @return \code{theme_ismi()}: a ggplot2 theme. \code{ismi_palette()}: a named character vector of colours.
#' @examples
#' library(ggplot2)
#' d <- data.frame(x = 1:20, y = cumsum(sin(1:20)))
#' ggplot(d, aes(x, y)) +
#'   geom_line() +
#'   theme_ismi(
#'       base_size   = 10
#'     , base_family = ""
#'     , grid        = c(FALSE, TRUE)[1]
#'     , legend      = c("bottom", "top", "right", "none")[1]
#'     )
#' ismi_palette(
#'     type = c("colour", "grey")[1]
#'   )
#' @export
theme_ismi <- function(base_size = 10, base_family = "", grid = FALSE, legend = c("bottom", "top", "right", "none")) {
  legend <- match.arg(legend)
  half <- base_size / 2
  ggplot2::theme_bw(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      panel.border = ggplot2::element_rect(fill = NA, colour = "black", linewidth = 0.4),
      panel.grid.major = if (grid) ggplot2::element_line(colour = "grey90", linewidth = 0.25) else ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      panel.background = ggplot2::element_rect(fill = "white", colour = NA),
      axis.ticks = ggplot2::element_line(colour = "black", linewidth = 0.3),
      axis.ticks.length = ggplot2::unit(-0.25 * half, "pt"),
      axis.text = ggplot2::element_text(colour = "black", size = ggplot2::rel(0.9)),
      axis.text.x = ggplot2::element_text(margin = ggplot2::margin(t = 0.8 * half)),
      axis.text.x.top = ggplot2::element_text(margin = ggplot2::margin(b = 0.8 * half)),
      axis.text.y = ggplot2::element_text(margin = ggplot2::margin(r = 0.8 * half)),
      axis.text.y.right = ggplot2::element_text(margin = ggplot2::margin(l = 0.8 * half)),
      axis.title = ggplot2::element_text(size = ggplot2::rel(1)),
      legend.position = legend,
      legend.title = ggplot2::element_blank(),
      legend.key = ggplot2::element_blank(),
      legend.key.width = ggplot2::unit(2.4 * base_size, "pt"),
      legend.background = ggplot2::element_blank(),
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      legend.box.spacing = ggplot2::unit(0.6 * half, "pt"),
      legend.text = ggplot2::element_text(size = ggplot2::rel(0.95)),
      strip.background = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(hjust = 0, size = ggplot2::rel(1), margin = ggplot2::margin(b = 0.5 * half)),
      plot.title = ggplot2::element_text(hjust = 0, size = ggplot2::rel(1), face = "plain", margin = ggplot2::margin(b = 0.6 * half)),
      plot.title.position = "plot",
      plot.margin = ggplot2::margin(half, base_size, half, half)
    )
}

#' @rdname theme_ismi
#' @param type \code{"colour"} or \code{"grey"}; the default is \code{getOption("ismi.palette", "colour")}.
#' @export
ismi_palette <- function(type = getOption("ismi.palette", "colour")) {
  type <- match.arg(type, c("colour", "grey"))
  if (type == "grey") {
    return(c(ismi = "black", infl = "grey45", pos = "black", neg = "grey50", ind = "grey60", band_in = "grey72", band_out = "grey88"))
  }
  c(ismi = "#0b2e59", infl = "black", pos = "#a50f15", neg = "#2b6cb0", ind = "grey50", band_in = "grey72", band_out = "grey88")
}

.ismi_lty <- c(ismi = "solid", infl = "solid", pos = "solid", neg = "22", ind = "13", rpos = "solid", rneg = "22")

.ismi_date_scale <- function() {
  ggplot2::scale_x_date(expand = ggplot2::expansion(mult = 0.01), date_labels = "%Y")
}

.ismi_shade <- function(shade) {
  if (is.null(shade)) {
    return(NULL)
  }
  s <- as.data.frame(shade)
  names(s)[1:2] <- c("start", "end")
  ggplot2::geom_rect(
    data = s,
    mapping = ggplot2::aes(xmin = start, xmax = end, ymin = -Inf, ymax = Inf),
    inherit.aes = FALSE,
    fill = "grey90",
    colour = NA
  )
}

.ismi_zero <- function() {
  ggplot2::geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3)
}

#' Plots of the index and of impulse responses
#'
#' @description
#' \code{ismi_plot()} draws the index (Figure 1A of the paper), the positive and negative momentum shares
#' \eqn{S^+_t}{S+[t]} and \eqn{S^-_t}{S-[t]} (Figure 1B), or all of them stacked (\code{panel = "both"}). With
#' \code{inflation}, 12-month inflation is drawn in its own panel below the index; \code{dual_axis = TRUE} puts it
#' on a second axis instead, scaled so that the zeros of the two axes coincide. \code{ismi_plot_irf()} draws impulse
#' responses with one-standard-error and \code{level} bands (Figures 2 and 3), one panel per \code{var} when present.
#'
#' All graphs use \code{\link{theme_ismi}} and \code{\link{ismi_palette}}. Save them with \code{\link{ismi_save}}:
#' as PDF (Cairo), as TikZ code for LaTeX (the text is then typeset by LaTeX in the document font, and the
#' symbols \eqn{S^+_t}{S+[t]} and \eqn{S^-_t}{S-[t]} are written in TeX), or as PNG.
#' @param x an \code{"ismi"} object, or a data frame with \code{date}, \code{S_pos}, \code{S_neg}, \code{ISMI}.
#' @param inflation optional data frame with \code{date} and year-over-year inflation (the column \code{pi12}, or
#'   else the second column), in percent.
#' @param panel \code{"index"}, \code{"components"} or \code{"both"}.
#' @param dual_axis draw inflation on a second axis of the index panel rather than in a panel of its own.
#' @param shade optional data frame of periods to shade (first two columns: start and end dates), such as
#'   recessions or tightening episodes.
#' @param base_size,base_family passed to \code{\link{theme_ismi}}.
#' @return A ggplot, or a patchwork of stacked panels (which needs \pkg{patchwork}).
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' ismi_plot(
#'     x           = x
#'   , inflation   = sim$macro[, c("date", "pi12")]
#'   , panel       = c("index", "components", "both")[1]
#'   , dual_axis   = c(FALSE, TRUE)[1]
#'   , shade       = NULL
#'   , base_size   = 10
#'   , base_family = ""
#'   )
#' @export
ismi_plot <- function(x, inflation = NULL, panel = c("index", "components", "both"), dual_axis = FALSE, shade = NULL,
                      base_size = 10, base_family = "") {
  panel <- match.arg(panel)
  d <- as.data.frame(if (inherits(x, "ismi")) x$data else x)
  d <- d[!is.na(d$ISMI), , drop = FALSE]
  pal <- ismi_palette()
  th <- theme_ismi(base_size = base_size, base_family = base_family)
  inf <- NULL
  if (!is.null(inflation)) {
    inf <- as.data.frame(inflation)
    vcol <- if ("pi12" %in% names(inf)) "pi12" else setdiff(names(inf), "date")[1L]
    inf <- data.frame(date = inf$date, pi12 = inf[[vcol]])
    inf <- inf[!is.na(inf$pi12) & inf$date >= min(d$date) & inf$date <= max(d$date), , drop = FALSE]
  }
  title <- function(p, txt) {
    if (panel == "both" || (!is.null(inf) && !dual_axis && panel == "index")) p + ggplot2::ggtitle(txt) else p
  }
  p_index <- function() {
    if (!is.null(inf) && dual_axis) {
      f <- merge(d, inf, by = "date")
      sc <- max(abs(f$pi12), na.rm = TRUE) / max(abs(f$ISMI), na.rm = TRUE)
      long <- rbind(
        data.frame(date = f$date, value = f$ISMI, series = "ismi"),
        data.frame(date = f$date, value = f$pi12 / sc, series = "infl")
      )
      long$series <- factor(long$series, levels = c("ismi", "infl"))
      p <-
        ggplot2::ggplot(long, ggplot2::aes(date, value, colour = series, linetype = series)) +
        .ismi_shade(shade) +
        .ismi_zero() +
        ggplot2::geom_line(linewidth = 0.55) +
        ggplot2::scale_colour_manual(values = pal[c("ismi", "infl")], labels = .ismi_labels) +
        ggplot2::scale_linetype_manual(values = c(ismi = "solid", infl = "22"), labels = .ismi_labels) +
        ggplot2::scale_y_continuous(name = "ISMI", sec.axis = ggplot2::sec_axis(~ . * sc, name = "Inflation (percent)")) +
        .ismi_date_scale() +
        ggplot2::labs(x = NULL) +
        th
      return(title(p, "(a) Index and 12-month inflation"))
    }
    p <-
      ggplot2::ggplot(d, ggplot2::aes(date, ISMI)) +
      .ismi_shade(shade) +
      .ismi_zero() +
      ggplot2::geom_line(colour = pal[["ismi"]], linewidth = 0.55) +
      .ismi_date_scale() +
      ggplot2::labs(x = NULL, y = "ISMI") +
      th
    title(p, "(a) Inflation shock momentum index")
  }
  p_infl <- function() {
    p <-
      ggplot2::ggplot(inf, ggplot2::aes(date, pi12)) +
      .ismi_shade(shade) +
      .ismi_zero() +
      ggplot2::geom_line(colour = pal[["infl"]], linewidth = 0.55) +
      .ismi_date_scale() +
      ggplot2::labs(x = NULL, y = "Percent") +
      th
    title(p, "(b) 12-month inflation")
  }
  p_comp <- function() {
    long <- rbind(
      data.frame(date = d$date, value = d$S_pos, series = "pos"),
      data.frame(date = d$date, value = d$S_neg, series = "neg")
    )
    long$series <- factor(long$series, levels = c("pos", "neg"))
    p <-
      ggplot2::ggplot(long, ggplot2::aes(date, value, colour = series, linetype = series)) +
      .ismi_shade(shade) +
      ggplot2::geom_line(linewidth = 0.5) +
      ggplot2::scale_colour_manual(values = pal[c("pos", "neg")], labels = .ismi_labels) +
      ggplot2::scale_linetype_manual(values = .ismi_lty[c("pos", "neg")], labels = .ismi_labels) +
      ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(mult = c(0, 0.05))) +
      .ismi_date_scale() +
      ggplot2::labs(x = NULL, y = "Share of expenditure") +
      th
    title(p, paste0("(", if (is.null(inf) || dual_axis) "b" else "c", ") Momentum shares"))
  }
  need_pw <- panel == "both" || (panel == "index" && !is.null(inf) && !dual_axis)
  if (need_pw && !requireNamespace("patchwork", quietly = TRUE)) {
    .ismi_stop("ismi_plot", "stacked panels need the 'patchwork' package.")
  }
  switch(panel,
         index = {
           if (is.null(inf) || dual_axis) p_index() else patchwork::wrap_plots(p_index(), p_infl(), ncol = 1L)
         },
         components = p_comp(),
         both = {
           parts <- if (is.null(inf) || dual_axis) list(p_index(), p_comp()) else list(p_index(), p_infl(), p_comp())
           patchwork::wrap_plots(parts, ncol = 1L)
         })
}

#' @rdname ismi_plot
#' @param irf a data frame with \code{h}, \code{b}, \code{se} (and optionally \code{var}).
#' @param ylab,xlab axis labels.
#' @param level the outer band (default 0.90); the inner band is one standard error.
#' @examples
#' irf <- data.frame(h = 0:12, b = sin((0:12) / 4), se = 0.2)
#' ismi_plot_irf(
#'     irf         = irf
#'   , ylab        = "Response"
#'   , xlab        = "Horizon (months)"
#'   , level       = 0.90
#'   , base_size   = 10
#'   , base_family = ""
#'   )
#' @export
ismi_plot_irf <- function(irf, ylab = "Response", xlab = "Horizon (months)", level = 0.90, base_size = 10,
                          base_family = "") {
  z <- stats::qnorm(1 - (1 - level) / 2)
  pal <- ismi_palette()
  d <- as.data.frame(irf)
  facet <- "var" %in% names(d) && length(unique(d$var)) > 1L
  if (facet) {
    lv <- unique(as.character(d$var))
    d$var <- factor(d$var, levels = c(intersect(c("ISMI", "S_pos", "S_neg"), lv), setdiff(lv, c("ISMI", "S_pos", "S_neg"))))
  }
  hmax <- max(d$h)
  step <- if (hmax >= 36) 12 else if (hmax >= 12) 6 else max(1, round(hmax / 4))
  p <-
    ggplot2::ggplot(d, ggplot2::aes(h, b)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = b - z * se, ymax = b + z * se), fill = pal[["band_out"]]) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = b - se, ymax = b + se), fill = pal[["band_in"]]) +
    .ismi_zero() +
    ggplot2::geom_line(colour = pal[["ismi"]], linewidth = 0.6) +
    ggplot2::scale_x_continuous(breaks = seq(0, hmax, by = step), expand = ggplot2::expansion(mult = 0.02)) +
    ggplot2::labs(x = xlab, y = ylab) +
    theme_ismi(base_size = base_size, base_family = base_family)
  if (facet) {
    p <- p + ggplot2::facet_wrap(~var, nrow = 1L, labeller = .ismi_labeller)
  }
  p
}

#' @rdname ismi_plot
#' @param y ignored.
#' @param ... passed to \code{ismi_plot()}.
#' @export
plot.ismi <- function(x, y, ...) print(ismi_plot(x, ...))

#' Plots of run shares and of group indices
#'
#' @description
#' \code{ismi_plot_runs()} draws the shares of category-periods in positive and negative runs of each length against
#' \eqn{2^{-k}}{2^-k}, the share expected with independent shocks (Figure A2 of the paper). \code{ismi_plot_groups()}
#' draws the index of each group of categories (Figure A4), one panel per group on a common scale.
#' @param x an \code{"ismi"} object.
#' @param kmax the longest run.
#' @param g the result of \code{\link{ismi_by_group}}.
#' @param ncol number of columns of panels.
#' @param base_size,base_family passed to \code{\link{theme_ismi}}.
#' @return A ggplot.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' ismi_plot_runs(
#'     x           = x
#'   , kmax        = 5
#'   , base_size   = 10
#'   , base_family = ""
#'   )
#' ismi_plot_groups(
#'     g           = ismi_by_group(x, sim$groups)
#'   , ncol        = 1
#'   , base_size   = 10
#'   , base_family = ""
#'   )
#' @export
ismi_plot_runs <- function(x, kmax = x$settings$K, base_size = 10, base_family = "") {
  rs <- ismi_run_shares(x, kmax)
  pal <- ismi_palette()
  long <- rbind(
    data.frame(k = rs$k, share = rs$positive, series = "rpos"),
    data.frame(k = rs$k, share = rs$negative, series = "rneg"),
    data.frame(k = rs$k, share = rs$independent, series = "ind")
  )
  long$series <- factor(long$series, levels = c("rpos", "rneg", "ind"))
  cols <- c(rpos = pal[["pos"]], rneg = pal[["neg"]], ind = pal[["ind"]])
  ggplot2::ggplot(long, ggplot2::aes(k, share, colour = series, linetype = series, shape = series)) +
    ggplot2::geom_line(linewidth = 0.5) +
    ggplot2::geom_point(size = 1.8, fill = "white") +
    ggplot2::scale_colour_manual(values = cols, labels = .ismi_labels) +
    ggplot2::scale_linetype_manual(values = c(rpos = "solid", rneg = "22", ind = "13"), labels = .ismi_labels) +
    ggplot2::scale_shape_manual(values = c(rpos = 16, rneg = 17, ind = 21), labels = .ismi_labels) +
    ggplot2::scale_x_continuous(breaks = rs$k) +
    ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = "Run length, k", y = "Share of category-periods") +
    theme_ismi(base_size = base_size, base_family = base_family)
}

#' @rdname ismi_plot_runs
#' @export
ismi_plot_groups <- function(g, ncol = 1L, base_size = 10, base_family = "") {
  d <- as.data.frame(g)
  d <- d[!is.na(d$ISMI), , drop = FALSE]
  lim <- max(abs(d$ISMI), na.rm = TRUE)
  ggplot2::ggplot(d, ggplot2::aes(date, ISMI)) +
    .ismi_zero() +
    ggplot2::geom_line(colour = ismi_palette()[["ismi"]], linewidth = 0.45) +
    ggplot2::facet_wrap(~group, ncol = ncol) +
    ggplot2::scale_y_continuous(limits = c(-lim, lim)) +
    .ismi_date_scale() +
    ggplot2::labs(x = NULL, y = "ISMI") +
    theme_ismi(base_size = base_size, base_family = base_family) +
    ggplot2::theme(panel.spacing = ggplot2::unit(base_size * 0.6, "pt"))
}

#' Save a graph as PDF, TikZ or PNG
#'
#' @description
#' Saves any graph of the package (or any ggplot or patchwork). The format follows the file extension:
#' \itemize{
#'   \item \code{.pdf}: a vector PDF through the Cairo device, which embeds the fonts (where Cairo cannot be loaded,
#'     as on macOS without XQuartz, through \code{pdf()} instead, with a message);
#'   \item \code{.tex}: TikZ code through \pkg{tikzDevice}, for \code{\\input{}} in a LaTeX document, so that the
#'     labels are set by LaTeX in the document font. The series symbols are written in TeX
#'     (\eqn{S^+_t}{S+[t]}, \eqn{S^-_t}{S-[t]}), and the characters \code{\%}, \code{&} and \code{#} in other text are
#'     escaped. \code{standalone = TRUE} writes a complete document that compiles on its own;
#'   \item \code{.png}: a bitmap at \code{dpi} (through \pkg{ragg} when installed).
#' }
#' @param plot a ggplot or patchwork.
#' @param file the file name; its extension sets the format.
#' @param width,height size in inches.
#' @param dpi resolution for PNG.
#' @param standalone for TikZ: write a complete LaTeX document.
#' @param engine for TikZ: the TeX engine used to measure text (\code{"pdftex"}, \code{"xetex"} or
#'   \code{"luatex"}); use the engine of the document that will include the figure.
#' @return The file name, invisibly.
#' @examples
#' sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
#' x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
#' p <-
#'   ismi_plot(
#'       x     = x
#'     , panel = "components"
#'     )
#' ismi_save(
#'     plot       = p
#'   , file       = file.path(tempdir(), "ismi_components.pdf")
#'   , width      = 6.5
#'   , height     = 3.5
#'   , dpi        = 300
#'   , standalone = FALSE
#'   , engine     = c("pdftex", "xetex", "luatex")[1]
#'   )
#' @export
ismi_save <- function(plot, file, width = 6.5, height = 4, dpi = 300, standalone = FALSE,
                      engine = c("pdftex", "xetex", "luatex")) {
  engine <- match.arg(engine)
  ext <- tolower(sub(".*\\.([A-Za-z]+)$", "\\1", file))
  if (ext %in% c("pdf", "png")) {
    old_tex <- options(ismi.tex = FALSE)
    on.exit(options(old_tex), add = TRUE)
  }
  if (ext == "pdf") {
    if (.ismi_has_cairo()) {
      grDevices::cairo_pdf(filename = file, width = width, height = height)
    } else {
      message("ismi_save(): Cairo is not available (on macOS it needs XQuartz); writing the PDF with pdf().")
      grDevices::pdf(file = file, width = width, height = height, useDingbats = FALSE)
    }
    on.exit(grDevices::dev.off(), add = TRUE)
    print(plot)
    return(invisible(file))
  }
  if (ext == "tex") {
    if (!requireNamespace("tikzDevice", quietly = TRUE)) .ismi_stop("ismi_save", "TikZ output needs the 'tikzDevice' package.")
    old <-
      options(
        ismi.tex = TRUE,
        tikzSanitizeCharacters = c("%", "&", "#"),
        tikzReplacementCharacters = c("\\%", "\\&", "\\#")
      )
    on.exit(options(old), add = TRUE)
    tikzDevice::tikz(file = file, width = width, height = height, standAlone = standalone, sanitize = TRUE,
                     engine = engine)
    on.exit(grDevices::dev.off(), add = TRUE, after = FALSE)
    print(plot)
    return(invisible(file))
  }
  if (ext == "png") {
    if (requireNamespace("ragg", quietly = TRUE)) {
      ragg::agg_png(filename = file, width = width, height = height, units = "in", res = dpi)
    } else {
      grDevices::png(filename = file, width = width, height = height, units = "in", res = dpi)
    }
    on.exit(grDevices::dev.off(), add = TRUE)
    print(plot)
    return(invisible(file))
  }
  .ismi_stop("ismi_save", "use a file name ending in .pdf, .tex or .png.")
}

# TRUE when the Cairo devices work (on macOS they need XQuartz; without it capabilities() warns and gives FALSE)
.ismi_has_cairo <- function() isTRUE(suppressWarnings(capabilities("cairo")))
