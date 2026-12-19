test_that("ismi_table() writes booktabs tables of results, matrices and data frames", {
  skip_if_not_installed("knitr")
  sim <-
    ismi_simulate(
        n_months     = 300
      , n_categories = 20
      , seed         = 1
      )
  x <-
    ismi(
        prices  = sim$prices
      , dates   = sim$dates
      , weights = sim$expenditures
      , threads = 1
      )
  tb <- paste(ismi_table(x = x, component = "summary", format = "latex"), collapse = "\n")
  expect_match(tb, "\\toprule", fixed = TRUE)
  expect_match(tb, "\\bottomrule", fixed = TRUE)
  expect_false(grepl("\\hline", tb, fixed = TRUE))
  ix <- ismi_table(x = x, columns = c("date", "ISMI"), digits = 2, format = "pipe")
  expect_match(ix[3L], "^\\|[0-9]{4}-[0-9]{2} ")
  expect_error(ismi_table(x = x, columns = "nope"), "no column")
  expect_identical(names(ismi_table(x = x, columns = 1:2, format = "pipe")), NULL)
  expect_error(ismi_table(x = x, columns = 9), "positions")
  expect_error(ismi_table(x = x, component = "nope"), "component must be one of")
  d <- data.frame(term_a = c("a_b", "10%"), v = c(0.1, 2))
  tl <- paste(ismi_table(x = d, format = "latex"), collapse = "\n")
  expect_match(tl, "term\\_a", fixed = TRUE)
  expect_match(tl, "a\\_b", fixed = TRUE)
  expect_match(tl, "10\\%", fixed = TRUE)
  expect_match(tl, "0.100", fixed = TRUE)
  r <- list(ismi_ols(data.frame(y = sim$macro$pi12[-1], z = sim$macro$pi3[-1]), "y", "z", "iid"))
  tr <- paste(ismi_table(x = ismi_reg_table(r, "z"), format = "latex"), collapse = "\n")
  expect_match(tr, "Adjusted R2", fixed = TRUE)
})
