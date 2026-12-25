test_that("the application builds, has a guide for every page and exports", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib", "0.6.0")
  skip_if_not_installed("DT")
  h <- .ismi_app_help
  expect_true(all(vapply(h, function(z) all(c("title", "what", "steps") %in% names(z)), NA)))
  html <- as.character(htmltools::renderTags(.ismi_app_ui())$html)
  for (z in h[names(h) != "refs"]) expect_true(grepl(paste("How to use this page:", z$title), html, fixed = TRUE))
  expect_true(grepl("Figures and tables for papers", html, fixed = TRUE))
  shiny::testServer(ismi_app_object(), {
    session$setInputs(d_src = "sim", d_n = 300, d_N = 20, d_phi = 0.985, d_seed = 1)
    session$setInputs(d_run = 1)
    expect_s3_class(dat()$panel, "ismi_panel")
    session$setInputs(i_wtype = "rolling", i_window = 10, i_minwin = 3, i_bench = "ar", i_p = 1, i_pmax = 4,
                      i_rule = "consecutive", i_k = 3, i_m = 4, i_size = 0, i_lag = 1)
    session$setInputs(i_run = 1)
    expect_s3_class(fit(), "ismi")
    expect_match(output[["idx-latex"]], "\\toprule", fixed = TRUE)
    expect_match(output[["idx-code"]], "ismi_save(", fixed = TRUE)
    expect_match(output[["idx-code"]], "ismi_table(", fixed = TRUE)
    f <- output[["idx-pdf"]]
    expect_true(file.exists(f))
    expect_identical(readBin(f, "raw", 4L), charToRaw("%PDF"))
    code <- .ismi_app_code_index(input, dat(), export = FALSE)
    e <- new.env()
    eval(parse(text = sub("(?s)\nx\nismi_interpret.*$", "", code, perl = TRUE)), envir = e)
    expect_equal(e$x$data$ISMI, fit()$data$ISMI)
  })
})

test_that("the evaluate page shows adaptive lasso and the chosen test", {
  sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
  x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
  D <- merge(sim$macro, x$data, by = "date")
  ev <- list(oos = ismi_oos_compare(D, "pi12", c("pi12", "unrate"), "ISMI", 12, 0, 120, "1969-01-01",
                                    c("ols", "alasso")))
  tb <- .ismi_app_oos(ev, "alasso", "vs_without", "gw")
  expect_true("kept" %in% names(tb))
  expect_equal(.ismi_app_oos(ev, "ridge", "vs_rw", "dm")$note, "not run")
  html <- as.character(htmltools::renderTags(.ismi_app_ui())$html)
  expect_true(grepl("Adaptive lasso (extension, slower)", html, fixed = TRUE))
  expect_true(grepl("Giacomini-White", html, fixed = TRUE))
})
