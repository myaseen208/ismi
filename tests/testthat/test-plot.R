sim <- ismi_simulate(n_months = 240, n_categories = 12, seed = 3)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)

test_that("theme and palette", {
  th <- theme_ismi()
  expect_s3_class(th, "theme")
  expect_true(inherits(th$panel.grid.major, "element_blank"))
  expect_false(inherits(theme_ismi(grid = TRUE)$panel.grid.major, "element_blank"))
  expect_named(ismi_palette("grey"), c("ismi", "infl", "pos", "neg", "ind", "band_in", "band_out"))
  expect_error(ismi_palette("pink"))
})

test_that("labels switch between plotmath and TeX", {
  pm <- ismi:::.ismi_labels(c("pos", "neg", "other"))
  expect_true(is.expression(pm))
  old <- options(ismi.tex = TRUE)
  on.exit(options(old))
  tx <- ismi:::.ismi_labels(c("S_pos", "a_b 5%"))
  expect_identical(tx, c("$S^{+}$", "a\\_b 5\\%"))
})

test_that("plots build with and without inflation", {
  infl <- sim$macro[, c("date", "pi12")]
  for (p in list(
    ismi_plot(x),
    ismi_plot(x, inflation = infl),
    ismi_plot(x, inflation = infl, dual_axis = TRUE),
    ismi_plot(x, inflation = infl, panel = "both"),
    ismi_plot(x, panel = "components", shade = data.frame(start = sim$dates[100], end = sim$dates[120])),
    ismi_plot_runs(x, 4),
    ismi_plot_groups(ismi_by_group(x, sim$groups), ncol = 2)
  )) {
    expect_true(inherits(p, "ggplot") || inherits(p, "patchwork"))
    f <- tempfile(fileext = ".pdf")
    ismi_save(p, f, width = 5, height = 4)
    expect_gt(file.size(f), 1000)
  }
  irf <- data.frame(var = rep(c("ISMI", "S_pos", "S_neg"), each = 7), h = rep(0:6, 3), b = rnorm(21), se = 0.2)
  p <- ismi_plot_irf(irf)
  expect_s3_class(p, "ggplot")
  expect_identical(levels(p$data$var), c("ISMI", "S_pos", "S_neg"))
})

test_that("ismi_save writes PNG and TikZ and rejects other formats", {
  p <- ismi_plot(x, panel = "components")
  f <- tempfile(fileext = ".png")
  ismi_save(p, f, width = 4, height = 3, dpi = 72)
  expect_gt(file.size(f), 1000)
  expect_error(ismi_save(p, tempfile(fileext = ".svgz")), "pdf, .tex or .png")
  skip_if_not_installed("tikzDevice")
  skip_if(Sys.which("pdflatex") == "")
  f <- tempfile(fileext = ".tex")
  ismi_save(p, f, width = 4, height = 3)
  tex <- readLines(f)
  expect_true(any(grepl("tikzpicture", tex)))
  expect_true(any(grepl("$S^{-}_{t}$", tex, fixed = TRUE)))
})

test_that("PDF output uses plotmath labels even inside a TikZ session", {
  old <- options(ismi.tex = TRUE)
  on.exit(options(old))
  f <- tempfile(fileext = ".pdf")
  ismi_save(ismi_plot(x, panel = "components"), f, width = 4, height = 3)
  expect_gt(file.size(f), 1000)
  expect_true(getOption("ismi.tex"))
})

test_that("ismi_save falls back to pdf() where Cairo cannot be loaded", {
  local_mocked_bindings(.ismi_has_cairo = function() FALSE)
  f <- tempfile(fileext = ".pdf")
  expect_message(ismi_save(ismi_plot(x, panel = "components"), f, width = 4, height = 3), "Cairo is not available")
  expect_gt(file.size(f), 1000)
})
