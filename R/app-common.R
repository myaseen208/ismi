#-------------------------------------------------------------------------------------------------------------------
# Shared layer of the shiny application: look, help system, result cards and downloads (the same design as the
# applications of rgsp and qccrs). The pages and their help texts are in app.R.
#-------------------------------------------------------------------------------------------------------------------

.ismi_app_need <- function() {
  pk <- c("shiny", "bslib", "DT")
  miss <- pk[!vapply(pk, requireNamespace, NA, quietly = TRUE)]
  if (length(miss)) {
    .ismi_stop("ismi_app", "the application needs the package(s) ", paste(miss, collapse = ", "),
              ": install.packages(c(", paste0("\"", miss, "\"", collapse = ", "), ")).")
  }
  if (utils::packageVersion("bslib") < "0.6.0") {
    .ismi_stop("ismi_app", "the application needs bslib 0.6.0 or later: install.packages(\"bslib\").")
  }
}

#-------------------------------------------------------------------------------------------------------------------
# look
#-------------------------------------------------------------------------------------------------------------------
.ismi_app_font <- function(family, kind = c("sans", "mono")) {
  fb <- switch(match.arg(kind),
               sans = c("system-ui", "-apple-system", "Segoe UI", "Helvetica Neue", "Arial", "sans-serif"),
               mono = c("SFMono-Regular", "Menlo", "Consolas", "Liberation Mono", "DejaVu Sans Mono", "monospace"))
  do.call(bslib::font_collection, c(list(bslib::font_google(family, local = FALSE)), as.list(fb)))
}

.ismi_app_theme <- function() {
  bslib::bs_theme(
      version      = 5
    , primary      = "#1f4e9e"
    , secondary    = "#5b6b7f"
    , success      = "#2d7d46"
    , danger       = "#b2182b"
    , base_font    = .ismi_app_font("IBM Plex Sans", "sans")
    , heading_font = .ismi_app_font("IBM Plex Sans", "sans")
    , code_font    = .ismi_app_font("IBM Plex Mono", "mono")
    , "border-radius" = "0.4rem"
    )
}

.ismi_app_css <- "
.navbar-brand{font-weight:600;letter-spacing:.02em}
.navbar-brand small{font-weight:400;opacity:.75;margin-left:.5rem;font-size:.8em}
pre.shiny-text-output{font-family:var(--bs-font-monospace);font-size:.84em;line-height:1.5;white-space:pre;
  overflow-x:auto;background:var(--bs-tertiary-bg);border:1px solid var(--bs-border-color);border-radius:6px;
  padding:10px 12px;}
table.dataTable thead th{background:#1f4e9e;color:#fff;font-weight:600;}
.ismi-bar{display:flex;gap:.4rem;justify-content:flex-end;flex-wrap:wrap;margin-bottom:.5rem}
.ismi-sec{font-size:.72rem;font-weight:600;letter-spacing:.06em;text-transform:uppercase;color:var(--bs-secondary);
  border-bottom:1px solid var(--bs-border-color);padding-bottom:.2rem;margin:.9rem 0 .5rem}
.ismi-sec:first-child{margin-top:0}
.ismi-plot img{max-width:100%;height:auto;background:#fff;border-radius:4px}
.ismi-empty{border:1px dashed var(--bs-border-color);border-radius:8px;padding:2.2rem 1.5rem;text-align:center;
  color:var(--bs-secondary)}
.ismi-empty .fa{font-size:1.6rem;margin-bottom:.6rem;display:block}
.ismi-help .accordion-button{font-weight:500}
.ismi-help ol{padding-left:1.2rem}
.ismi-help li{margin-bottom:.25rem}
.ismi-hero{background:linear-gradient(135deg,#16365f 0%,#1f4e9e 100%);color:#fff;border-radius:10px;padding:1.8rem 2rem;
  margin-bottom:1.4rem}
.ismi-hero h2{font-weight:600;margin-bottom:.4rem}
.ismi-hero p{opacity:.92;max-width:62rem;margin-bottom:0}
.ismi-steps{counter-reset:s;display:grid;grid-template-columns:repeat(auto-fit,minmax(14rem,1fr));gap:.8rem;
  margin-bottom:1.4rem}
.ismi-steps div{border:1px solid var(--bs-border-color);border-radius:8px;padding:.8rem 1rem .8rem 3rem;position:relative}
.ismi-steps div::before{counter-increment:s;content:counter(s);position:absolute;left:.9rem;top:.75rem;width:1.5rem;
  height:1.5rem;border-radius:50%;background:#1f4e9e;color:#fff;font-size:.8rem;display:flex;align-items:center;
  justify-content:center;font-weight:600}
.ismi-card .card-body p{margin-bottom:.6rem}
.ismi-card .card-header{font-weight:600}
.ismi-foot{font-size:.8rem;color:var(--bs-secondary);border-top:1px solid var(--bs-border-color);margin-top:2rem;
  padding:.8rem 0 1.2rem}
.dataTables_wrapper .dt-buttons{float:left;margin:0 1rem .5rem 0}
.dataTables_wrapper .dataTables_length{float:left;margin-bottom:.5rem}
.dataTables_wrapper .dataTables_filter{float:right;margin-bottom:.5rem}
.dataTables_wrapper .dataTables_length label,.dataTables_wrapper .dataTables_filter label{display:inline-flex;
  align-items:center;gap:.4rem;font-weight:400;margin:0}
.dataTables_wrapper select,.dataTables_wrapper input[type=search]{display:inline-block;width:auto}
.dataTables_wrapper .dataTables_info{float:left;padding-top:.6rem;font-size:.9em}
.dataTables_wrapper .dataTables_paginate{float:right;padding-top:.4rem}
.dataTables_wrapper table.dataTable{clear:both}
.dataTables_wrapper::after{content:'';display:table;clear:both}
.ismi-dtwrap{display:flow-root;overflow:hidden}
.ismi-dtwrap .html-widget{height:auto !important}
.ismi-clear{clear:both}
"

.ismi_app_js <- "
$(document).on('click', '.ismi-copy', function() {
  var el = document.getElementById($(this).data('target')); if (!el) return;
  var txt = el.innerText || el.textContent, b = $(this);
  var done = function() { b.find('.ismi-copy-label').text('Copied'); setTimeout(function() { b.find('.ismi-copy-label').text('Copy'); }, 1500); };
  if (navigator.clipboard && window.isSecureContext) { navigator.clipboard.writeText(txt).then(done); return; }
  var ta = document.createElement('textarea'); ta.value = txt; document.body.appendChild(ta); ta.select();
  document.execCommand('copy'); document.body.removeChild(ta); done();
});
"

.ismi_app_head <- function() {
  shiny::tags$head(
      shiny::tags$style(shiny::HTML(.ismi_app_css))
    , shiny::tags$script(shiny::HTML(.ismi_app_js))
    )
}

.ismi_copy_bar <- function(target, ...) {
  shiny::div(class = "ismi-bar", ...,
             shiny::tags$button(type = "button", class = "btn btn-outline-secondary btn-sm ismi-copy",
                                `data-target` = target, shiny::icon("copy"),
                                shiny::span(class = "ismi-copy-label", "Copy")))
}

.ismi_btn <- "btn btn-sm btn-outline-secondary me-1"

# a label with an information icon; the tip shows on hover or focus
.ismi_lab <- function(label, tip = NULL) {
  if (is.null(tip)) return(label)
  shiny::span(label, bslib::tooltip(
      shiny::span(shiny::icon("circle-info"), class = "text-muted ms-1", tabindex = "0", `aria-label` = "help")
    , tip, placement = "right"))
}

# a heading inside a sidebar
.ismi_sec <- function(title) shiny::div(class = "ismi-sec", title)

# TRUE when TikZ pictures can be made here (tikzDevice measures text with a LaTeX engine)
.ismi_tikz_ok <- function() {
  requireNamespace("tikzDevice", quietly = TRUE) &&
    any(nzchar(Sys.which(c("pdflatex", "xelatex", "lualatex"))))
}

#-------------------------------------------------------------------------------------------------------------------
# help system: one entry per page, shown at the top of the page and gathered on the Guide page
#-------------------------------------------------------------------------------------------------------------------
.ismi_help_body <- function(h) {
  li <- function(s) shiny::tags$ul(lapply(s, function(z) shiny::tags$li(shiny::HTML(z))))
  shiny::tagList(
      shiny::p(shiny::HTML(h$what))
    , shiny::h6("Steps")
    , shiny::tags$ol(lapply(h$steps, function(z) shiny::tags$li(shiny::HTML(z))))
    , if (length(h$read)) shiny::tagList(shiny::h6("Reading the results"), li(h$read))
    , if (length(h$tip)) shiny::div(class = "alert alert-light small mb-0", shiny::icon("lightbulb"), " ",
                                     shiny::HTML(h$tip))
    )
}

.ismi_help_card <- function(h) {
  bslib::accordion(
      id = NULL, open = FALSE, class = "ismi-help mb-3"
    , bslib::accordion_panel(title = paste("How to use this page:", h$title), value = "help",
                             icon = shiny::icon("circle-question"), .ismi_help_body(h))
    )
}

.ismi_empty <- function(text) {
  shiny::div(class = "ismi-empty", shiny::icon("sliders"), shiny::HTML(text))
}

# a page: inputs on the left, help and the result card on the right
.ismi_page <- function(title, help, sidebar, card) {
  bslib::nav_panel(title, value = title, bslib::layout_sidebar(
      sidebar = bslib::sidebar(width = 340, title = NULL, open = "desktop", sidebar)
    , .ismi_help_card(help)
    , card
    ))
}

# the Guide page: how the application works, every page, exporting, terms
.ismi_guide_page <- function(help, notation, export_note) {
  pages <- lapply(help, function(h) bslib::accordion_panel(title = h$title, value = h$title, .ismi_help_body(h)))
  gl <- if (nrow(notation)) {
    shiny::tags$table(class = "table table-sm",
                      shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Term"), shiny::tags$th("Meaning"),
                                                       shiny::tags$th("Argument in R"))),
                      shiny::tags$tbody(lapply(seq_len(nrow(notation)), function(i) shiny::tags$tr(
                          shiny::tags$td(shiny::code(notation$text[i]))
                        , shiny::tags$td(notation$meaning[i])
                        , shiny::tags$td(if (nzchar(notation$argument[i])) shiny::code(notation$argument[i]))))))
  } else NULL
  shiny::tagList(
      shiny::h3("Guide")
    , shiny::p("Every page works the same way, so once you have used one you know them all.")
    , shiny::div(class = "ismi-steps",
          shiny::div(shiny::strong("Set the inputs"), shiny::br(),
                     "on the left. Hover over the ", shiny::icon("circle-info"), " icons for what each one means.")
        , shiny::div(shiny::strong("Press the blue button"), shiny::br(),
                     "at the bottom of the inputs. Nothing is computed until you do.")
        , shiny::div(shiny::strong("Read the tabs"), shiny::br(),
                     "Interpretation first, then Plot, Table and Output.")
        , shiny::div(shiny::strong("Take it with you"), shiny::br(),
                     "Download the figure (PDF, TikZ, PNG) or the table (LaTeX, CSV), or copy the R code."))
    , bslib::layout_columns(col_widths = c(7, 5),
          bslib::card(bslib::card_header("The pages"), do.call(bslib::accordion, c(list(id = NULL, open = FALSE), unname(pages))))
        , shiny::tagList(
              bslib::card(bslib::card_header("Figures and tables for papers"), shiny::HTML(export_note))
            , bslib::card(bslib::card_header("Terms"), gl)))
    )
}

.ismi_export_note <- function() {
  paste0(
      "<p><b>PDF</b> figures are vector graphics written with <code>cairo_pdf</code>, so they stay sharp at any size.</p>"
    , "<p><b>TikZ</b> figures (<code>.tex</code>) are drawn by LaTeX itself: axis labels and numbers come out in the ",
      "font of your document. Put <code>\\usepackage{tikz}</code> in the preamble and <code>\\input{figure.tex}</code> ",
      "where the figure goes. This button appears only when the package tikzDevice and a LaTeX engine are installed.</p>"
    , "<p><b>LaTeX tables</b> use the rules of the booktabs package (<code>\\toprule</code>, <code>\\midrule</code>, ",
      "<code>\\bottomrule</code>, no vertical lines). Add <code>\\usepackage{booktabs}</code> to the preamble. ",
      "The Table tab shows the code so you can copy it directly.</p>"
    , "<p>The <b>R code</b> tab gives the calls that repeat the result, followed by the lines that save the same ",
      "figure as TikZ and the same table in booktabs from R: <code>ismi_save()</code> and <code>ismi_table()</code>. ",
      "In TikZ figures the series symbols S<sup>+</sup> and S<sup>&minus;</sup> are set in TeX.</p>"
    )
}

.ismi_footer <- function() {
  v <- tryCatch(as.character(utils::packageVersion("ismi")), error = function(e) "")
  shiny::div(class = "ismi-foot container-fluid",
             sprintf("ismi %s. The method: Lansing and Shapiro (2026), FRBSF Working Paper 2026-10. ", v),
             "Cite the package and the paper with citation(\"ismi\").")
}

#-------------------------------------------------------------------------------------------------------------------
# result cards
#-------------------------------------------------------------------------------------------------------------------
# a table for the application: Copy, CSV and Excel buttons, all rows on request, numbers rounded
.ismi_dt <- function(d, title = "table") {
  d <- as.data.frame(d, check.names = FALSE)
  num <- which(vapply(d, is.numeric, NA))
  t <- DT::datatable(d, rownames = FALSE, extensions = "Buttons", style = "auto",
                     class = "compact stripe hover cell-border",
                     options = list(pageLength = 15L, scrollX = TRUE, dom = "Blfrtip",
                                    lengthMenu = list(c(15L, 50L, -1L), c("15", "50", "All")),
                                    buttons = list(list(extend = "copy", title = NULL, className = .ismi_btn),
                                                   list(extend = "csv", title = title, className = .ismi_btn),
                                                   list(extend = "excel", title = title, className = .ismi_btn))))
  pcol  <- num[grepl("^p_|^prob|p_value|^Probability", names(d)[num])]
  whole <- setdiff(num[vapply(d[num], function(v) all(is.na(v) | v == round(v)), NA)], pcol)
  dec   <- setdiff(num, c(whole, pcol))
  if (length(pcol)) t <- DT::formatRound(t, pcol, digits = 3L)
  if (length(dec)) t <- DT::formatSignif(t, dec, digits = 5L)
  if (length(whole)) t <- DT::formatRound(t, whole, digits = 0L)
  t
}

# the booktabs code of a table: numeric and character columns only, at most 200 rows
.ismi_booktabs <- function(d, caption = NULL) {
  d <- as.data.frame(d, check.names = FALSE)
  keep <- vapply(d, function(v) is.numeric(v) || is.character(v) || is.factor(v) || is.logical(v), NA)
  d <- d[seq_len(min(nrow(d), 200L)), keep, drop = FALSE]
  for (j in seq_along(d)) if (is.factor(d[[j]]) || is.logical(d[[j]])) d[[j]] <- as.character(d[[j]])
  paste(as.character(ismi_table(x = d, digits = 3L, caption = caption, format = "latex")), collapse = "\n")
}

# a ggplot as a PNG image for renderImage()
.ismi_plot_file <- function(p, width = 1000, height = 620, res = 110) {
  png <- tempfile(fileext = ".png")
  if (requireNamespace("ragg", quietly = TRUE)) ragg::agg_png(png, width = width, height = height, res = res) else
    grDevices::png(png, width = width, height = height, res = res)
  print(p)
  grDevices::dev.off()
  list(src = png, contentType = "image/png", width = "100%", alt = "plot")
}

# a card with tabs: Interpretation, Plot, Table, Output, R code. plots and tables are named vectors of choices
# (label = value); with more than one, a row of buttons picks the one shown
.ismi_result_tabs <- function(id, interpret = TRUE, plots = NULL, tables = NULL, code = TRUE) {
  ns <- shiny::NS(id)
  dl <- function(oid, label, tip, icon) {
    bslib::tooltip(shiny::downloadButton(ns(oid), label, class = "btn-sm btn-outline-primary", icon = shiny::icon(icon)),
                   tip)
  }
  tabs <- list(
      if (interpret) bslib::nav_panel("Interpretation", icon = shiny::icon("comment-dots"),
                                      shiny::uiOutput(ns("int")),
                                      shiny::tags$pre(id = ns("int_text"), class = "shiny-text-output",
                                                      style = "display:none"))
    , if (length(plots)) bslib::nav_panel("Plot", icon = shiny::icon("chart-line"),
          shiny::div(class = "d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2",
              if (length(plots) > 1L) shiny::radioButtons(ns("plot_pick"), NULL, plots, inline = TRUE) else shiny::span()
            , shiny::div(class = "ismi-bar mb-0",
                  dl("pdf", "PDF", "Vector PDF (cairo_pdf), 6.5 x 4 inches", "file-pdf")
                , if (.ismi_tikz_ok()) dl("tex", "TikZ", "A tikzpicture for \\input{} in LaTeX; text in the font of your document", "file-code")
                , dl("png", "PNG", "Raster image at 300 dpi", "file-image")))
        , shiny::div(class = "ismi-plot", shiny::imageOutput(ns("plot"), height = "auto")))
    , if (length(tables)) bslib::nav_panel("Table", icon = shiny::icon("table"),
          if (length(tables) > 1L) shiny::radioButtons(ns("tab_pick"), NULL, tables, inline = TRUE)
        , shiny::div(class = "ismi-dtwrap", DT::DTOutput(ns("table")))
        , bslib::accordion(id = NULL, open = FALSE, class = "mt-3 ismi-clear",
              bslib::accordion_panel("LaTeX table (booktabs)", icon = shiny::icon("file-code"),
                  .ismi_copy_bar(ns("latex"), dl("tex_table", "Download .tex", "The table as a booktabs tabular", "download"))
                , shiny::verbatimTextOutput(ns("latex")))))
    , bslib::nav_panel("Output", icon = shiny::icon("terminal"), .ismi_copy_bar(ns("out")),
                       shiny::verbatimTextOutput(ns("out")))
    , if (code) bslib::nav_panel("R code", icon = shiny::icon("code"), .ismi_copy_bar(ns("code")),
                                 shiny::verbatimTextOutput(ns("code")))
    )
  do.call(bslib::navset_card_tab, c(list(id = ns("tabs")), Filter(Negate(is.null), tabs)))
}

.ismi_int_html <- function(it, id) {
  li <- function(s) if (length(s)) shiny::tags$ul(lapply(s, shiny::tags$li)) else NULL
  shiny::tagList(
      .ismi_copy_bar(shiny::NS(id)("int_text"))
    , shiny::div(class = "alert alert-primary", shiny::strong(it$headline))
    , if (length(it$findings)) shiny::tagList(shiny::h6("Findings"), li(it$findings))
    , if (length(it$recommendations)) shiny::tagList(shiny::h6("Recommendations"), li(it$recommendations))
    , if (length(it$cautions)) shiny::div(class = "alert alert-warning",
                                          shiny::h6(shiny::icon("triangle-exclamation"), " Cautions"), li(it$cautions))
    , if (length(it$guide)) shiny::tags$details(shiny::tags$summary("How this is read"), shiny::p(it$guide))
    )
}

# the server side of a result card: res() the result; table_fun(res, pick) a data frame, plot_fun(res, pick) a
# ggplot, code_fun() the R code; empty is shown before the first run
.ismi_result_server <- function(id, res, table_fun = NULL, plot_fun = NULL, code_fun = NULL, interpret = TRUE,
                                plots = NULL, tables = NULL,
                                empty = "Set the inputs on the left and press the blue button.") {
  force(res)
  force(table_fun)
  force(plot_fun)
  force(code_fun)
  shiny::moduleServer(id, function(input, output, session) {
    pick <- function(v, choices) if (is.null(v)) unname(choices[1L]) else v
    if (interpret) {
      it <- shiny::reactive({
        shiny::req(res())
        ismi_interpret(res())
      })
      output$int <- shiny::renderUI({
        if (is.null(res())) return(.ismi_empty(empty))
        .ismi_int_html(it(), id)
      })
      output$int_text <- shiny::renderText(paste(format(it(), width = 100L), collapse = "\n"))
    }
    output$out <- shiny::renderPrint({
      shiny::req(res())
      op <- options(width = 120L)
      on.exit(options(op))
      print(res())
    })
    if (!is.null(table_fun)) {
      tb <- shiny::reactive({
        shiny::req(res())
        table_fun(res(), pick(input$tab_pick, tables))
      })
      output$table <- DT::renderDT(.ismi_dt(tb(), id))
      output$latex <- shiny::renderText(.ismi_booktabs(tb()))
      output$tex_table <- shiny::downloadHandler(function() paste0(id, "-", pick(input$tab_pick, tables), ".tex"),
                                                 function(file) writeLines(.ismi_booktabs(tb()), file))
    }
    if (!is.null(plot_fun)) {
      pl <- shiny::reactive({
        shiny::req(res())
        plot_fun(res(), pick(input$plot_pick, plots))
      })
      nm <- function(ext) function() paste0(id, "-", pick(input$plot_pick, plots), ".", ext)
      output$plot <- shiny::renderImage(.ismi_plot_file(pl()), deleteFile = TRUE)
      output$pdf <- shiny::downloadHandler(nm("pdf"), function(file)
        .ismi_save_to(pl(), file, "pdf", width = 6.5, height = 4))
      output$png <- shiny::downloadHandler(nm("png"), function(file)
        .ismi_save_to(pl(), file, "png", width = 6.5, height = 4, dpi = 300))
      output$tex <- shiny::downloadHandler(nm("tex"), function(file)
        .ismi_save_to(pl(), file, "tex", width = 6.5, height = 4))
    }
    if (!is.null(code_fun)) output$code <- shiny::renderText({
      shiny::req(res())
      code_fun()
    })
  })
}

# ismi_save() picks the format from the extension of the file name; shiny's temporary file normally has it, and
# when it does not the figure is written next to it and moved
.ismi_save_to <- function(plot, file, ext, ...) {
  if (grepl(paste0("\\.", ext, "$"), file, ignore.case = TRUE)) return(ismi_save(plot = plot, file = file, ...))
  f <- paste0(file, ".", ext)
  ismi_save(plot = plot, file = f, ...)
  file.rename(f, file)
  invisible(file)
}

# run an expression with a progress bar; an error becomes a notification and NULL
.ismi_app_run <- function(expr) {
  r <- tryCatch(shiny::withProgress(message = "Computing", value = 0.5, suppressWarnings(expr)), error = function(e) e)
  if (inherits(r, "error")) {
    shiny::showNotification(conditionMessage(r), type = "error", duration = 12)
    return(NULL)
  }
  r
}
