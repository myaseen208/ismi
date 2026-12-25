#' The Inflation Shock Momentum Index in a web browser
#'
#' @description
#' \code{ismi_app()} starts the application of \pkg{ismi}. On the \emph{Data} page, choose the US PCE categories
#' shipped with the package (\code{\link{ismi_us_pce}}), a Pakistan-shaped simulated CPI, a simulated panel, or upload a
#' CSV or Excel file of category price indices and weights (long or wide; monthly or quarterly). On the \emph{Index}
#' page, set every design choice of the method (rolling or expanding window, benchmark, run rule, size threshold,
#' weight delay) and read the interpretation, the plots (index, momentum shares, run shares, groups), the tables and
#' the R code that repeats the analysis. On the \emph{Evaluate} page, run the tests of the paper (in-sample
#' regressions, local projections, out-of-sample OLS and ridge) with the controls shipped for the US, the simulated
#' controls, or an uploaded file of predictors.
#'
#' Every page opens with a short guide ("How to use this page": what the page does, the steps, how to read the
#' result, a tip), and every input has an information icon that explains it. A \emph{Guide} page gathers the help of
#' all pages, explains the export formats and lists the terms of the method.
#'
#' @details
#' The application needs the suggested packages \pkg{shiny}, \pkg{bslib} (0.6.0 or later) and \pkg{DT} (and
#' \pkg{readxl} for Excel files, \pkg{patchwork} for the stacked plot). Tables can be copied or saved as CSV or Excel,
#' or as LaTeX code with booktabs rules (\code{\link{ismi_table}}). Plots can be saved as a vector PDF (cairo), a PNG
#' and, when \pkg{tikzDevice} and a LaTeX engine are installed, as TikZ code for \code{\\input{}} in LaTeX
#' (\code{\link{ismi_save}}). The R code tab of every page repeats the analysis and ends with the lines that export the
#' figure and the table. The ridge comparisons take about half a minute for the full US grid; leave them out for a
#' quick look.
#' @param launch.browser passed to \code{shiny::runApp()}: \code{TRUE} (default in an interactive session) opens the
#'   application in the web browser.
#' @param ... further arguments to \code{shiny::runApp()}, such as \code{port}.
#' @return \code{ismi_app()} is called for its side effect and returns the value of \code{shiny::runApp()} when the
#'   application is closed; \code{ismi_app_object()} returns the application object (for \code{shiny::runApp()},
#'   \code{shiny::testServer()} or deployment on a server).
#' @references
#' Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock momentum. Federal Reserve Bank of San Francisco
#' Working Paper 2026-10. \doi{10.24148/wp2026-10}
#' @seealso \code{\link{ismi}}, \code{\link{ismi_evaluate}}, \code{\link{ismi_interpret}},
#'   \code{\link{ismi_save}}, \code{\link{ismi_table}}
#' @examples
#' if (interactive()) {
#'   ismi_app(
#'       launch.browser = TRUE
#'     )
#' }
#' @export
ismi_app <- function(launch.browser = interactive(), ...) {
  .ismi_app_need()
  shiny::runApp(ismi_app_object(), launch.browser = launch.browser, ...)
}

#' @rdname ismi_app
#' @export
ismi_app_object <- function() {
  .ismi_app_need()
  shiny::shinyApp(ui = .ismi_app_ui(), server = .ismi_app_server)
}

#-------------------------------------------------------------------------------------------------------------------
# help texts, one per page (shown at the top of the page and on the Guide page)
#-------------------------------------------------------------------------------------------------------------------
.ismi_app_help <- list(
    data = list(
        title = "Data"
      , what  = paste("Loads the panel the index is built from: price indices of the categories of a consumer price",
                      "index and their weights. Start with the US data of the paper to see how everything works, or",
                      "bring your own file.")
      , steps = c(
            "Pick the source. <b>US PCE categories</b> are the data of Lansing and Shapiro (2026); the Pakistan-shaped CPI and the simulated panel are generated on the spot."
          , "For <b>your file</b>: upload a CSV or Excel file, say whether it is long (one row per item and period) or wide (periods in columns), and check the columns the page guessed."
          , "Say what the weights are: fixed basket weights of a CPI, expenditure in every period, equal, or your own."
          , "Press <b>Load the data</b>.")
      , read  = c(
            "Plot: the spread of year-over-year inflation across categories, or how many categories have a price in each period."
          , "Table: the list of items with their weights and groups, or the data in long form.")
      , tip   = "The panel stays loaded while you change the settings of the index; load again only to change the data."
      )
  , index = list(
        title = "Index"
      , what  = paste("Builds the index. For every category a benchmark model of its own past inflation, fitted on a",
                      "rolling or expanding window, gives the expected inflation. A category has upward (downward)",
                      "momentum when its inflation beat (fell short of) the benchmark in each of the last <i>k</i>",
                      "periods. The index is the weighted share with upward momentum, S<sup>+</sup>, minus the share",
                      "with downward momentum, S<sup>&minus;</sup>.")
      , steps = c(
            "Load data on the Data page first."
          , "Leave the defaults to reproduce the paper: a 10-year rolling window, AR(1) benchmark, runs of 3, weights of the previous period."
          , "Change one choice at a time to see how much it matters: the window, the benchmark, the run rule, a size threshold or the weight delay."
          , "Press <b>Build the index</b>.")
      , read  = c(
            "Interpretation: where the index stands now, its range and how it moved with inflation."
          , "Plot: the index with 12-month inflation, the two momentum shares, the shares by run length, or the index by group."
          , "Table: the index by period, run shares, groups, or summary statistics.")
      , tip   = "A positive index means more of the basket is running hot than cold. The paper finds it predicts inflation a year ahead."
      )
  , eval = list(
        title = "Evaluate"
      , what  = paste("Runs the tests of the paper on the index: in-sample regressions of future inflation with",
                      "Newey-West standard errors, local projections of the price level, and expanding-window",
                      "least-squares and ridge forecasts compared by Diebold-Mariano tests.")
      , steps = c(
            "Build the index on the Index page first."
          , "Pick the predictors: those that come with the data (US and simulated), or upload a file with a date column."
          , "Choose the price level and the controls; the page proposes those of the paper when it finds them."
          , "Tick the tests. The ridge and adaptive lasso forecasts are the slowest; leave them out for a quick look."
          , "Choose whether the stars mark Diebold-Mariano (the paper) or Giacomini-White p values."
          , "Press <b>Evaluate</b>.")
      , read  = c(
            "In-sample: coefficients with Newey-West errors; ** is p &lt; 0.05, * is p &lt; 0.10."
          , "Out of sample: ratios of forecast errors below 1, or negative percentage changes, mean the index helps; stars mark the chosen test."
          , "Adaptive lasso is an extension beyond the paper; the tables add how often it keeps the index."
          , "The bootstrap checks of the paper (footnotes 16 and 20, Table A7) take minutes; run them from R, see the Code tab."
          , "Plot: the response of the price level to a one-standard-deviation change in the index, with a 90 percent band.")
      , tip   = "Leave the horizons and initial windows blank to use those of the paper, scaled to the frequency of your data."
      )
  , refs = list(
        title = "References"
      , what  = "Lists the papers behind the method and the tests, as text you can copy."
      , steps = c("Open the page.", "Press <b>Copy</b> to take the list.")
      , read  = NULL
      , tip   = "In R, citation(\"ismi\") gives the package and the paper in text and BibTeX."
      )
  )

# terms shown on the Guide page
.ismi_app_terms <- function() {
  data.frame(
      text = c("ISMI_t", "S+_t, S-_t", "benchmark", "run length k", "k of m", "size threshold", "weight delay",
               "Newey-West", "local projection", "RMSFE ratio", "Diebold-Mariano",
               "Giacomini-White", "adaptive lasso")
    , meaning = c(
          "Inflation Shock Momentum Index: S+_t minus S-_t."
        , "Weighted share of the basket with upward (downward) momentum in period t."
        , "The model of a category's own past inflation that gives its expected inflation (AR(p), BIC, mean, trend)."
        , "Number of consecutive surprises of the same sign that make momentum (3 in the paper)."
        , "Momentum when at least k of the last m surprises have the same sign."
        , "Only surprises larger than this many residual standard deviations count."
        , "Weights are taken this many periods before t (1 in the paper)."
        , "Standard errors robust to autocorrelation of overlapping forecast errors."
        , "Regression of the price level h periods ahead on the index, one per horizon (Jorda 2005)."
        , "Root mean squared forecast error with the index over that without it."
        , "Test of equal forecast accuracy of two forecasts."
        , "Test of equal accuracy given what was known at the forecast date (an extension, not in the paper)."
        , "Penalized forecasts that can drop the index entirely; 'kept' is the share of dates it stays in (an extension).")
    , argument = c("", "", "benchmark", "k", "rule, m", "min_size", "weight_lag", "", "", "", "", "test", "method = \"alasso\"")
    )
}

#-------------------------------------------------------------------------------------------------------------------
# pages
#-------------------------------------------------------------------------------------------------------------------
.ismi_app_ui <- function() {
  num <- function(id, label, value, tip = NULL, ...) shiny::numericInput(id, .ismi_lab(label, tip), value, ...)
  go  <- function(id, label, icon = "play") shiny::actionButton(id, label, class = "btn-primary w-100 mt-2",
                                                                icon = shiny::icon(icon))
  sel <- function(id, label, multiple = FALSE, tip = NULL) {
    shiny::selectInput(id, .ismi_lab(label, tip), character(0), multiple = multiple, selectize = multiple)
  }
  h <- .ismi_app_help
  bslib::page_navbar(
      title = shiny::span("ismi", shiny::tags$small("inflation shock momentum index"))
    , id = "nav", bg = "#16365f", inverse = TRUE, theme = .ismi_app_theme(), fillable = FALSE,
      header = .ismi_app_head(), footer = .ismi_footer(), window_title = "ismi"
    , bslib::nav_panel("Home", value = "Home", icon = shiny::icon("house"), .ismi_app_home())
    , .ismi_page("Data", h$data, shiny::tagList(
          shiny::radioButtons("d_src", .ismi_lab("Data", "Where the category prices and weights come from."),
                              c(`US PCE categories, 1959-2026` = "us", `Pakistan-shaped CPI (simulated)` = "pk",
                                `Simulated panel` = "sim", `Your file` = "file"))
        , shiny::conditionalPanel("input.d_src == 'sim'",
              .ismi_sec("Simulation")
            , num("d_n", "Months", 480, "Length of the simulated panel.", min = 150, step = 12)
            , num("d_N", "Categories", 60, NULL, min = 5, step = 5)
            , num("d_phi", "Persistence of the common force", 0.985, "AR(1) coefficient of the factor shared by all categories; closer to 1 gives longer runs.", min = 0, max = 0.999, step = 0.005)
            , num("d_seed", "Random seed", 1, "The same seed gives the same panel.", min = 1, step = 1))
        , shiny::conditionalPanel("input.d_src == 'file'",
              .ismi_sec("Your file")
            , shiny::fileInput("d_file", .ismi_lab("CSV or Excel file", "Templates are in system.file(\"templates\", package = \"ismi\")."),
                               accept = c(".csv", ".xlsx", ".xls"))
            , shiny::radioButtons("d_format", "Layout", c(`Long: one row per item and period` = "long",
                                                          `Wide: items in rows, periods in columns` = "wide"))
            , sel("c_date", "Date column (long layout)")
            , sel("c_item", "Item column", tip = "A code or name that identifies the category.")
            , sel("c_price", "Index column (long layout)")
            , sel("c_weight", "Weight column")
            , sel("c_label", "Label column (optional)")
            , shiny::selectInput("d_wtype", .ismi_lab("Weights", "Basket: fixed CPI weights. Expenditure: spending in every period, turned into shares."),
                                 c(`Basket (fixed CPI weights)` = "basket", `Expenditure (one per period)` = "expenditure",
                                   Equal = "equal", Custom = "custom"), selectize = FALSE)
            , shiny::selectInput("d_freq", "Frequency", c(Monthly = "month", Quarterly = "quarter"), selectize = FALSE))
        , go("d_run", "Load the data", "upload"))
        , .ismi_result_tabs("dat", interpret = FALSE, plots = c(`Category inflation` = "spread", Coverage = "coverage"),
                            tables = c(Items = "items", `Long form` = "long")))
    , .ismi_page("Index", h$index, shiny::tagList(
          .ismi_sec("Benchmark")
        , shiny::radioButtons("i_wtype", .ismi_lab("Window", "Rolling: the last years only. Expanding: everything up to t."),
                              c(Rolling = "rolling", Expanding = "expanding"), inline = TRUE)
        , shiny::conditionalPanel("input.i_wtype == 'rolling'",
                                  num("i_window", "Rolling window (years)", 10, "10 in the paper.", min = 2, step = 1))
        , shiny::conditionalPanel("input.i_wtype == 'expanding'",
                                  num("i_minwin", "Minimum expanding window (years)", 3, NULL, min = 1, step = 1))
        , shiny::selectInput("i_bench", .ismi_lab("Benchmark", "The model of a category's own past inflation; AR(1) in the paper."),
                             c(`AR(p)` = "ar", `AR, order by BIC` = "ar_bic", `Window mean` = "mean",
                               `Linear trend` = "trend"), selectize = FALSE)
        , shiny::conditionalPanel("input.i_bench == 'ar'", num("i_p", "AR order p", 1, NULL, min = 0, max = 12, step = 1))
        , shiny::conditionalPanel("input.i_bench == 'ar_bic'",
                                  num("i_pmax", "Largest order for BIC", 4, NULL, min = 1, max = 12, step = 1))
        , .ismi_sec("Momentum")
        , shiny::radioButtons("i_rule", .ismi_lab("Run rule", "Consecutive: the last k surprises have the same sign. k of m: at least k of the last m do."),
                              c(Consecutive = "consecutive", `k of the last m` = "k_of_m"), inline = TRUE)
        , num("i_k", "Run length k", 3, "3 in the paper.", min = 1, max = 8, step = 1)
        , shiny::conditionalPanel("input.i_rule == 'k_of_m'", num("i_m", "Look-back m", 4, NULL, min = 1, max = 8, step = 1))
        , num("i_size", "Size threshold (residual s.d.)", 0, "0: every surprise counts. 0.5: only surprises above half a standard deviation.", min = 0, step = 0.25)
        , num("i_lag", "Weight delay (periods)", 1, "Weights of period t minus this delay; 1 in the paper.", min = 0, step = 1)
        , go("i_run", "Build the index"))
        , .ismi_result_tabs("idx", plots = c(`Index and inflation` = "index", `Momentum shares` = "components",
                                             `Run shares` = "runs", Groups = "groups"),
                            tables = c(Index = "index", `Run shares` = "runs", Groups = "groups", Summary = "summary")))
    , .ismi_page("Evaluate", h$eval, shiny::tagList(
          .ismi_sec("Predictors")
        , shiny::radioButtons("e_src", NULL, c(`Those of the data (US, simulated)` = "data", `Your file` = "file"))
        , shiny::conditionalPanel("input.e_src == 'file'",
              shiny::fileInput("e_file", .ismi_lab("CSV or Excel file with a date column", "One column per series, one row per period."),
                               accept = c(".csv", ".xlsx", ".xls"))
            , shiny::checkboxInput("e_recipe", "Build Pakistan-style controls from raw series (cpi, policy_rate, ...)", FALSE))
        , sel("e_price", "Price level", tip = "The price index whose future inflation is forecast.")
        , sel("e_ctrl", "Controls (in-sample and projections)", multiple = TRUE, tip = "Other predictors entered with the index.")
        , sel("e_octrl", "Controls (out of sample)", multiple = TRUE)
        , .ismi_sec("Tests")
        , shiny::checkboxGroupInput("e_parts", NULL, c(`In-sample regressions` = "insample", `Local projections` = "lp",
                                                      `Out-of-sample OLS` = "ols", `Out-of-sample ridge (slower)` = "ridge",
                                                      `Adaptive lasso (extension, slower)` = "alasso"),
                                    selected = c("insample", "lp", "ols"))
        , shiny::radioButtons("e_test", .ismi_lab("Stars in the out-of-sample tables", "Diebold-Mariano is the test of the paper; Giacomini-White (conditional) is an extension."),
                              c(`Diebold-Mariano` = "dm", `Giacomini-White` = "gw"), inline = TRUE)
        , bslib::accordion(id = NULL, open = FALSE, bslib::accordion_panel("Horizons and windows",
              shiny::textInput("e_h", .ismi_lab("In-sample horizons (periods)", "Separated by commas. Blank: those of the paper."), "")
            , shiny::textInput("e_init", .ismi_lab("Initial windows (periods)", "First estimation windows of the out-of-sample forecasts. Blank: those of the paper."), "")))
        , go("e_run", "Evaluate", "scale-balanced"))
        , .ismi_result_tabs("ev", plots = c(`Local projections` = "lp"),
                            tables = c(`In-sample` = "insample", OLS = "ols", `Ridge vs without` = "ridge",
                                       `Ridge vs random walk` = "ridge_rw", `Adaptive lasso vs without` = "alasso",
                                       `Adaptive lasso vs random walk` = "alasso_rw", Projections = "lp")))
    , bslib::nav_panel("Guide", value = "Guide", icon = shiny::icon("book-open"),
                       .ismi_guide_page(h, .ismi_app_terms(), .ismi_export_note()))
    , bslib::nav_panel("References", value = "References", icon = shiny::icon("quote-right"),
                       bslib::card(bslib::card_header("Sources of the method and the tests"), .ismi_copy_bar("about"),
                                   shiny::verbatimTextOutput("about")))
    , bslib::nav_spacer()
    , bslib::nav_item(bslib::input_dark_mode(id = "dark", mode = "light"))
    )
}

.ismi_app_home <- function() {
  card <- function(title, icon, text) {
    bslib::card(class = "ismi-card",
                bslib::card_header(shiny::icon(icon), " ", title),
                shiny::p(text),
                shiny::actionLink(paste0("go_", gsub("[^a-z]", "", tolower(title))), paste("Open", title),
                                  icon = shiny::icon("arrow-right")))
  }
  shiny::tagList(
      shiny::div(class = "ismi-hero",
          shiny::h2("Inflation Shock Momentum Index")
        , shiny::p(paste("For every category of a consumer price index, a benchmark model of its own past inflation",
                         "gives the expected inflation. A category has upward (downward) momentum when its inflation",
                         "came in above (below) the benchmark in each of the last three periods. The index is the",
                         "weighted share of the basket with upward momentum minus the share with downward momentum",
                         "(Lansing and Shapiro, 2026).")))
    , shiny::h5("Getting started")
    , shiny::div(class = "ismi-steps",
          shiny::div(shiny::strong("Load data"), shiny::br(), "on the Data page: the US data of the paper or your own CPI.")
        , shiny::div(shiny::strong("Build the index"), shiny::br(), "on the Index page; the defaults are those of the paper.")
        , shiny::div(shiny::strong("Test it"), shiny::br(), "on the Evaluate page: does it forecast inflation?")
        , shiny::div(shiny::strong("Report it"), shiny::br(), "with the PDF, TikZ and LaTeX table downloads and the R code."))
    , bslib::layout_column_wrap(width = 1 / 3,
          card("Data", "table", "The US PCE categories of the paper, a Pakistan-shaped simulated CPI, a simulated panel, or your own file of category indices and weights, monthly or quarterly.")
        , card("Index", "chart-line", "Every design choice: rolling or expanding window, AR, BIC, mean or trend benchmark, consecutive or k-of-m runs, size threshold, weight delay.")
        , card("Evaluate", "scale-balanced", "The tests of the paper: in-sample regressions with Newey-West errors, local projections, out-of-sample OLS and ridge forecasts with Diebold-Mariano tests.")
        , card("Guide", "book-open", "How every page works, how to export for LaTeX, and the terms of the method.")
        , card("References", "quote-right", "The papers behind the method and the tests."))
    )
}

#-------------------------------------------------------------------------------------------------------------------
# server
#-------------------------------------------------------------------------------------------------------------------
.ismi_app_server <- function(input, output, session) {
  run <- .ismi_app_run
  for (pg in c("Data", "Index", "Evaluate", "Guide", "References")) {
    local({
      p <- pg
      shiny::observeEvent(input[[paste0("go_", gsub("[^a-z]", "", tolower(p)))]], bslib::nav_select("nav", p))
    })
  }
  raw <- shiny::reactive({
    shiny::req(input$d_file)
    .ismi_read_table(input$d_file$datapath)
  })
  shiny::observe({
    d <- raw()
    nm <- names(d)
    guess <- function(pat, k) {
      g <- grep(pat, nm, ignore.case = TRUE, value = TRUE)
      if (length(g)) g[1L] else nm[min(k, length(nm))]
    }
    shiny::updateSelectInput(session, "c_date", choices = nm, selected = guess("date|month|period", 1L))
    shiny::updateSelectInput(session, "c_item", choices = nm, selected = guess("^item$|code|^id$", 2L))
    shiny::updateSelectInput(session, "c_price", choices = nm, selected = guess("index|price", 3L))
    shiny::updateSelectInput(session, "c_weight", choices = nm, selected = guess("weight", 4L))
    shiny::updateSelectInput(session, "c_label", choices = c("(none)", nm), selected = {
      g <- grep("label|name|desc", nm, ignore.case = TRUE, value = TRUE)
      if (length(g)) g[1L] else "(none)"
    })
  })
  dat <- shiny::reactiveVal(NULL)
  fit <- shiny::reactiveVal(NULL)
  ev <- shiny::reactiveVal(NULL)
  shiny::observeEvent(input$d_run, {
    fit(NULL)
    ev(NULL)
    dat(run({
      src <- input$d_src
      if (identical(src, "us")) {
        list(panel = ismi::ismi_us_pce, macro = ismi::ismi_us_macro, source = "us")
      } else if (identical(src, "pk")) {
        s <- ismi_pk_simulate("2008-07-01", "2026-11-01", 94L, 42L)
        list(panel = s$cpi, macro = s$controls, source = "pk")
      } else if (identical(src, "sim")) {
        s <- ismi_simulate(as.integer(input$d_n), as.integer(input$d_N), "1959-01-01", input$d_phi, 0.25, FALSE, NULL,
                           as.integer(input$d_seed))
        items <- data.frame(id = colnames(s$prices), label = colnames(s$prices), group = s$groups)
        list(panel = ismi_panel(s$prices, s$dates, s$expenditures, "expenditure", items, "month"), macro = s$macro,
             source = "sim")
      } else {
        lab <- if (is.null(input$c_label) || identical(input$c_label, "(none)")) NULL else input$c_label
        pn <- ismi_read_panel(raw(), input$d_format, input$c_date, input$c_item, input$c_price, input$c_weight, lab,
                              input$d_wtype, input$d_freq)
        list(panel = pn, macro = NULL, source = "file")
      }
    }))
  })
  need <- function(v, msg) {
    if (is.null(v)) {
      shiny::showNotification(msg, type = "warning")
      return(FALSE)
    }
    TRUE
  }
  panel_res <- shiny::reactive({
    if (is.null(dat())) return(NULL)
    dat()$panel
  })
  .ismi_result_server("dat", panel_res, function(p, w) {
    if (identical(w, "long")) utils::head(as.data.frame(p), 5000L) else p$items
  }, function(p, w) .ismi_app_panel_plot(p, w), function() .ismi_app_code_data(input), interpret = FALSE,
  plots = c("spread", "coverage"), tables = c("items", "long"))

  shiny::observeEvent(input$i_run, {
    if (!need(dat(), "Load data on the Data page first.")) return()
    ev(NULL)
    fit(run(do.call(ismi, .ismi_app_index_args(input, dat()$panel))))
  })
  .ismi_result_server("idx", fit, function(x, w) {
    switch(w,
           index = x$data[!is.na(x$data$ISMI)],
           runs = ismi_run_shares(x),
           groups = {
             g <- .ismi_app_groups(x)
             if (is.null(g)) data.frame(note = "The item list has no groups.") else g
           },
           summary = summary(x))
  }, function(x, w) {
    switch(w,
           index = {
             m <- dat()$macro
             inf <- if (!is.null(m) && "pi12" %in% names(m)) data.frame(date = m$date, pi12 = m$pi12) else NULL
             ismi_plot(x, inf, "index")
           },
           components = ismi_plot(x, NULL, "components"),
           runs = ismi_plot_runs(x),
           groups = {
             g <- .ismi_app_groups(x)
             if (is.null(g)) ismi_plot(x, NULL, "index") + ggplot2::labs(title = "No groups in the item list")
             else ismi_plot_groups(g)
           })
  }, function() .ismi_app_code_index(input, dat()), plots = c("index", "components", "runs", "groups"),
  tables = c("index", "runs", "groups", "summary"),
  empty = "Load data on the Data page, set the choices on the left, and press <b>Build the index</b>.")

  ctrl_raw <- shiny::reactive({
    if (identical(input$e_src, "file")) {
      shiny::req(input$e_file)
      d <- ismi_read_series(input$e_file$datapath)
      if (isTRUE(input$e_recipe)) d <- ismi_pk_controls(d)
      d
    } else {
      shiny::req(dat())
      m <- dat()$macro
      if (is.null(m)) {
        shiny::showNotification("Your data have no predictors: upload a file of predictors.", type = "warning")
        shiny::req(FALSE)
      }
      m
    }
  })
  shiny::observe({
    d <- ctrl_raw()
    nm <- setdiff(names(d), "date")
    num <- nm[vapply(as.data.frame(d)[nm], is.numeric, NA)]
    price <- intersect(c("p_pce", "cpi", "p"), num)
    price <- if (length(price)) price[1L] else num[1L]
    def <- intersect(c("pi3", "infexp", "unrate", "oil", "sp500", "inc_growth", "spread", "tcu", "tcu_growth",
                       "ip_growth", "rec", "real_rate", "pkr_dep", "kse_ret", "lsm_growth", "oil_growth"), num)
    shiny::updateSelectInput(session, "e_price", choices = num, selected = price)
    shiny::updateSelectInput(session, "e_ctrl", choices = num, selected = def)
    shiny::updateSelectInput(session, "e_octrl", choices = num, selected = setdiff(def, "rec"))
  })
  shiny::observeEvent(input$e_run, {
    if (!need(fit(), "Build the index on the Index page first.")) return()
    ev(run(do.call(ismi_evaluate, .ismi_app_eval_args(input, fit(), ctrl_raw()))))
  })
  .ismi_result_server("ev", ev, function(x, w) {
    switch(w,
           insample = if (is.null(x$insample)) data.frame(note = "not run") else {
             tb <- data.frame(x$insample$table, check.names = FALSE)
             names(tb)[1L] <- "Term"
             tb
           },
           ols = .ismi_app_oos(x, "ols", "vs_without", input$e_test),
           ridge = .ismi_app_oos(x, "ridge", "vs_without", input$e_test),
           ridge_rw = .ismi_app_oos(x, "ridge", "vs_rw", input$e_test),
           alasso = .ismi_app_oos(x, "alasso", "vs_without", input$e_test),
           alasso_rw = .ismi_app_oos(x, "alasso", "vs_rw", input$e_test),
           lp = if (is.null(x$lp)) data.frame(note = "not run") else x$lp)
  }, function(x, w) {
    if (is.null(x$lp)) return(ggplot2::ggplot() + ggplot2::labs(title = "Local projections were not run"))
    ismi_plot_irf(x$lp, "Price level (percent)", paste0("Horizon (", x$settings$freq, "s)"))
  }, function() .ismi_app_code_eval(input, dat()), plots = "lp",
  tables = c("insample", "ols", "ridge", "ridge_rw", "alasso", "alasso_rw", "lp"),
  empty = "Build the index on the Index page, pick the predictors and tests on the left, and press <b>Evaluate</b>.")

  output$about <- shiny::renderText(paste(
      "Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock momentum."
    , "Federal Reserve Bank of San Francisco Working Paper 2026-10. https://doi.org/10.24148/wp2026-10"
    , ""
    , "Newey, W. K. and West, K. D. (1987). A simple, positive semi-definite, heteroskedasticity and autocorrelation"
    , "consistent covariance matrix. Econometrica 55, 703-708."
    , ""
    , "Jorda, O. (2005). Estimation and inference of impulse responses by local projections."
    , "American Economic Review 95, 161-182."
    , ""
    , "Diebold, F. X. and Mariano, R. S. (1995). Comparing predictive accuracy."
    , "Journal of Business and Economic Statistics 13, 253-263."
    , ""
    , paste0("Package ismi ", utils::packageVersion("ismi"), ". In R: citation(\"ismi\") and vignette(package = \"ismi\")."),
      sep = "\n"))
}

.ismi_app_groups <- function(x) {
  it <- x$panel$items
  if (!"group" %in% names(it) || all(is.na(it$group))) return(NULL)
  ismi_by_group(x, it$group)
}

.ismi_app_panel_plot <- function(p, what) {
  if (identical(what, "coverage")) {
    d <- data.frame(date = p$dates, n = rowSums(!is.na(p$prices)))
    return(ggplot2::ggplot(d, ggplot2::aes(date, n)) +
             ggplot2::geom_step(colour = ismi_palette()[["ismi"]], linewidth = 0.5) +
             ggplot2::labs(x = NULL, y = "Categories with a price") +
             theme_ismi(base_size = 11))
  }
  ppy <- ismi_periods_per_year(p$freq)
  P <- p$prices
  y <- 100 * (P / rbind(matrix(NA_real_, ppy, ncol(P)), P[seq_len(nrow(P) - ppy), , drop = FALSE]) - 1)
  q <- t(apply(y, 1L, stats::quantile, c(0.1, 0.25, 0.5, 0.75, 0.9), na.rm = TRUE))
  d <- data.frame(date = p$dates, q)
  names(d) <- c("date", "p10", "p25", "p50", "p75", "p90")
  d <- d[stats::complete.cases(d), , drop = FALSE]
  ggplot2::ggplot(d, ggplot2::aes(date)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = p10, ymax = p90), fill = "grey88") +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = p25, ymax = p75), fill = "grey72") +
    ggplot2::geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
    ggplot2::geom_line(ggplot2::aes(y = p50), colour = ismi_palette()[["ismi"]], linewidth = 0.55) +
    ggplot2::labs(x = NULL, y = "Year-over-year inflation of the categories (percent)",
                  caption = "Median, interquartile range and 10th-90th percentiles across categories") +
    theme_ismi(base_size = 11)
}

.ismi_app_index_args <- function(input, panel) {
  ppy <- ismi_periods_per_year(panel$freq)
  k <- as.integer(input$i_k)
  m <- if (identical(input$i_rule, "k_of_m")) as.integer(input$i_m) else k
  list(prices = panel, window = as.integer(round(input$i_window * ppy)), window_type = input$i_wtype,
       min_window = as.integer(round(input$i_minwin * ppy)), benchmark = input$i_bench, p = as.integer(input$i_p),
       p_max = as.integer(input$i_pmax), rule = input$i_rule, k = k, m = m, min_size = as.numeric(input$i_size),
       weight_lag = as.integer(input$i_lag))
}

.ismi_app_nums <- function(s) {
  v <- suppressWarnings(as.numeric(strsplit(gsub("[;[:space:]]+", ",", s), ",")[[1L]]))
  v <- v[!is.na(v)]
  if (length(v)) as.integer(v) else NULL
}

.ismi_app_eval_args <- function(input, x, ctrl) {
  ctrl <- data.table::as.data.table(ctrl)
  target <- if ("pi12" %in% names(ctrl) && x$settings$freq == "month") "pi12" else "infl_yoy"
  list(x = x, data = ctrl, price = input$e_price, controls = setdiff(input$e_ctrl, input$e_price),
       target = target, oos_controls = setdiff(input$e_octrl, input$e_price), horizons = .ismi_app_nums(input$e_h),
       oos_init = .ismi_app_nums(input$e_init), parts = input$e_parts)
}

# R code shown on the pages, every argument on its own line
.ismi_app_code_data <- function(input) {
  src <- input$d_src
  if (identical(src, "us")) return("library(ismi)\npanel <- ismi_us_pce\nmacro <- ismi_us_macro\npanel\n")
  if (identical(src, "pk")) {
    return(paste0("library(ismi)\ns <-\n  ismi_pk_simulate(\n      start   = \"2008-07-01\"\n    , end     = \"2026-11-01\"\n",
                  "    , n_items = 94\n    , seed    = 42\n    )\npanel <- s$cpi\nmacro <- s$controls\npanel\n"))
  }
  if (identical(src, "sim")) {
    return(sprintf(paste0("library(ismi)\ns <-\n  ismi_simulate(\n      n_months     = %d\n    , n_categories = %d\n",
                          "    , start        = \"1959-01-01\"\n    , phi          = %s\n    , sd_g         = 0.25\n",
                          "    , basket       = FALSE\n    , base_period  = NULL\n    , seed         = %d\n    )\n",
                          "panel <-\n  ismi_panel(\n      prices      = s$prices\n    , dates       = s$dates\n",
                          "    , weights     = s$expenditures\n    , weight_type = \"expenditure\"\n",
                          "    , items       = data.frame(id = colnames(s$prices), label = colnames(s$prices), group = s$groups)\n",
                          "    , freq        = \"month\"\n    )\nmacro <- s$macro\npanel\n"),
                   as.integer(input$d_n), as.integer(input$d_N), input$d_phi, as.integer(input$d_seed)))
  }
  lab <- if (is.null(input$c_label) || identical(input$c_label, "(none)")) "NULL" else sprintf("\"%s\"", input$c_label)
  sprintf(paste0("library(ismi)\npanel <-\n  ismi_read_panel(\n      x           = \"%s\"\n    , format      = \"%s\"\n",
                 "    , date        = \"%s\"\n    , item        = \"%s\"\n    , price       = \"%s\"\n",
                 "    , weight      = \"%s\"\n    , label       = %s\n    , weight_type = \"%s\"\n",
                 "    , freq        = \"%s\"\n    )\npanel\n"),
          if (is.null(input$d_file)) "your_file.csv" else input$d_file$name, input$d_format, input$c_date, input$c_item,
          input$c_price, input$c_weight, lab, input$d_wtype, input$d_freq)
}

.ismi_app_code_index <- function(input, d, export = TRUE) {
  a <- .ismi_app_index_args(input, d$panel)
  out <- paste0(.ismi_app_code_data(input),
         sprintf(paste0("x <-\n  ismi(\n      prices      = panel\n    , window      = %d\n    , window_type = \"%s\"\n",
                        "    , min_window  = %d\n    , benchmark   = \"%s\"\n    , p           = %d\n",
                        "    , p_max       = %d\n    , rule        = \"%s\"\n    , k           = %d\n",
                        "    , m           = %d\n    , min_size    = %s\n    , weight_lag  = %d\n    )\n",
                        "x\nismi_interpret(\n    x = x\n  )\nismi_plot(\n    x     = x\n  , panel = \"index\"\n  )\n"),
                 a$window, a$window_type, a$min_window, a$benchmark, a$p, a$p_max, a$rule, a$k, a$m, a$min_size,
                 a$weight_lag))
  if (!export) return(out)
  paste0(out,
         "# the figure as TikZ code for \\input{} in LaTeX (needs tikzDevice); .pdf gives a vector PDF\n",
         "ismi_save(\n    plot   = ismi_plot(x = x, panel = \"index\")\n  , file   = \"ismi.tex\"\n",
         "  , width  = 6.5\n  , height = 4\n  )\n",
         "# the summary as a table with booktabs rules\n",
         "ismi_table(\n    x         = x\n  , component = \"summary\"\n  , format    = \"latex\"\n  )\n")
}

.ismi_app_code_eval <- function(input, d) {
  q <- function(v) if (length(v)) paste0("c(", paste(sprintf("\"%s\"", v), collapse = ", "), ")") else "character(0)"
  n <- function(v) if (length(v)) paste0("c(", paste(v, collapse = ", "), ")") else "NULL"
  ctrl <- if (identical(input$e_src, "file")) {
    if (isTRUE(input$e_recipe)) {
      "controls <-\n  ismi_pk_controls(\n      file = \"your_predictors.csv\"\n    )\n"
    } else {
      "controls <-\n  ismi_read_series(\n      x = \"your_predictors.csv\"\n    )\n"
    }
  } else {
    "controls <- macro\n"
  }
  paste0(.ismi_app_code_index(input, d, export = FALSE), ctrl,
         sprintf(paste0("ev <-\n  ismi_evaluate(\n      x            = x\n    , data         = controls\n",
                        "    , price        = \"%s\"\n    , controls     = %s\n    , target       = \"%s\"\n",
                        "    , oos_controls = %s\n",
                        "    , horizons     = %s\n    , oos_init     = %s\n    , parts        = %s\n    )\n",
                        "ev\nismi_interpret(\n    x = ev\n  )\n",
                        "# the in-sample regressions as a table with booktabs rules\n",
                        "ismi_table(\n    x         = ev\n  , component = \"insample\"\n  , format    = \"latex\"\n  )\n",
                        "# the out-of-sample OLS table with %s stars\n",
                        "ismi_oos_table(\n    oos    = ev$oos\n  , method = \"ols\"\n  , what   = \"vs_without\"\n  , test   = \"%s\"\n  )\n",
                        "# block-weighted bootstrap of footnote 16 (slow: refits the index B times)\n",
                        "bb <-\n  ismi_block_bootstrap(\n      x        = x\n    , data     = ev$data\n",
                        "    , target   = \"%s\"\n    , controls = %s\n    , block    = 60\n    , B        = 199\n    )\n",
                        "bb\n"),
                 input$e_price, q(setdiff(input$e_ctrl, input$e_price)),
                 if (identical(input$e_src, "data") && identical(d$source, "us")) "pi12" else "infl_yoy",
                 q(setdiff(input$e_octrl, input$e_price)),
                 n(.ismi_app_nums(input$e_h)), n(.ismi_app_nums(input$e_init)), q(input$e_parts),
                 if (identical(input$e_test, "gw")) "Giacomini-White" else "Diebold-Mariano",
                 input$e_test %or% "dm",
                 if (identical(input$e_src, "data") && identical(d$source, "us")) "pi12" else "infl_yoy",
                 q(setdiff(input$e_ctrl, input$e_price))))
}

.ismi_app_oos <- function(x, method, what, test) {
  if (is.null(x$oos) || !any(x$oos$method == method)) return(data.frame(note = "not run"))
  tb <- ismi_oos_table(x$oos, method, what, if (identical(test, "gw")) "gw" else "dm")
  if (method == "alasso") {
    keep <- x$oos$method == "alasso"
    o <- data.table::as.data.table(x$oos)[keep]
    k <- data.table::dcast(o, n_init + lags ~ h, value.var = "sel")
    tb$kept <- apply(as.matrix(k[, -(1:2)]), 1L, function(v) sprintf("%.0f%%", 100 * mean(v, na.rm = TRUE)))
  }
  tb
}
