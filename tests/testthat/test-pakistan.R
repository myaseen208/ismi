annex_text <- function() {
  c("Monthly Review on Price Indices August, 2019",
    "Inflation in Brief: details are given in Annexure A and Annexure B.",
    "Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities (2015-16=100)",
    "Item and Specification Weight Index Numbers % Change in Aug 2019 over",
    "Aug 19 Jul 19 Aug 18 Jul 2019 Aug 2018",
    " General 100.0000 126.77 124.95 114.58 + 1.46 + 10.64",
    " Food and non-alcoholic Bevera 30.4215 123.19 118.77 109.39 + 3.72 + 12.62",
    "01 Wheat 0.6120 108.06 108.38 99.37 - 0.30 + 8.75",
    "02 Wheat flour 3.0075 109.66 108.26 100.47 + 1.29 + 9.15",
    "03 Spices 0.0936 112.56 111.56 103.49 + 0.90 + 8.76",
    "04 Readymade garments and",
    "   tailoring 0.0830 109.49 108.08 100.35 + 1.30 + 9.11",
    "Annexure B:CPI (Rural) Index Numbers by Commodity Groups & Commodities (2015-16=100)",
    "01 Wheat 0.9000 107.00 106.00 99.00 + 0.94 + 8.08",
    "Annexure C: Wholesale 1.0 2.0 3.0 4.0")
}

test_that("annex rows are read: codes, wrapped names, groups, both areas, three months", {
  p <- ismi_pk_parse_review(annex_text(), "2019-08")
  cur <- p[p$role == "current"]
  expect_equal(cur[cur$area == "urban" & !is.na(cur$code)]$item, c("Wheat", "Wheat flour", "Spices", "Readymade garments and tailoring"))
  expect_equal(sum(is.na(cur$code)), 2L)
  expect_equal(cur[cur$area == "rural"]$index, 107)
  expect_equal(sort(unique(p$date)), as.Date(c("2018-08-01", "2019-07-01", "2019-08-01")))
  w <- p[p$area == "urban" & p$code %in% 1 & p$role == "year_ago"]
  expect_equal(w$index, 99.37)
  expect_equal(w$weight, 0.612)
})

test_that("reviews are read from Word and PDF files", {
  skip_if_not_installed("officer")
  skip_if_not_installed("xml2")
  tab <- data.frame(no = c("", "01", "02"), item = c("General", "Wheat", "Wheat flour"), w = c("100.0000", "0.6120", "3.0075"),
                    a = c("126.77", "108.06", "109.66"), b = c("124.95", "108.38", "108.26"), c = c("114.58", "99.37", "100.47"))
  doc <- officer::read_docx()
  doc <- officer::body_add_par(doc, "Annexure A:CPI (Urban) Index Numbers by Commodity Groups & Commodities (2015-16=100)")
  doc <- officer::body_add_table(doc, tab)
  f <- file.path(tempdir(), "pbs_review_2019_08.docx")
  print(doc, target = f)
  q <- ismi_pk_parse_review(f, areas = "urban")
  expect_equal(q[q$role == "current" & q$code %in% 2]$index, 109.66)
  skip_if_not_installed("pdftools")
  pf <- file.path(tempdir(), "pbs_review_2019_08.pdf")
  grDevices::pdf(pf, width = 8.3, height = 11.7)
  graphics::plot.new()
  graphics::plot.window(c(0, 1), c(0, 1))
  tx <- annex_text()
  for (i in seq_along(tx)) graphics::text(0.02, 1 - i * 0.03, tx[i], adj = 0, family = "mono", cex = 0.7)
  grDevices::dev.off()
  r <- ismi_pk_parse_review(pf)
  expect_equal(r[r$role == "current" & r$area == "urban" & r$code %in% 4]$item, "Readymade garments and tailoring")
})

test_that("a panel joins overlapping reviews and reports revisions", {
  mk <- function(m, cur, prev, ya) ismi_pk_parse_review(c("Annexure A:CPI (Urban) Index Numbers by Commodity",
                                                         sprintf("01 Wheat 0.6120 %.2f %.2f %.2f + 0.1 + 1", cur, prev, ya)), m, "urban")
  pp <- rbind(mk("2020-02", 101, 100, 95), mk("2020-03", 102, 101.2, 96))
  pk <- ismi_pk_panel(pp, "urban")
  expect_s3_class(pk, "ismi_panel")
  expect_equal(unname(pk$prices[pk$dates == as.Date("2020-02-01"), 1]), 101)
  expect_equal(pk$check$months_multi, 1L)
  expect_equal(pk$check$max_rel_diff, 0.2 / 101.1, tolerance = 1e-6)
  expect_output(print(pk), "basket weights")
  expect_error(ismi_pk_panel(pp, "rural"), "no commodity rows")
})

test_that("files, controls, splicing, matching, addresses and the simulated stand-in", {
  pk <- ismi_pk_read(system.file("templates", "pk_cpi_template.csv", package = "ismi"))
  expect_equal(dim(pk$prices), c(2L, 2L))
  ct <- ismi_pk_controls(system.file("templates", "pk_controls_template.csv", package = "ismi"))
  expect_true(all(c("pi12", "real_rate", "pkr_dep") %in% names(ct)))
  expect_equal(ismi_splice(c(NA, NA, 100, 102), c(50, 51, 50, 51), 3:4), c(100, 102, 100, 102))
  m <- ismi_pk_match_items(data.frame(code = 1:2, item = c("Wheat", "Wheat Flour")), data.frame(code = 1:2, item = c("Wheat flour", "Wheat")))
  expect_equal(m$old_code, c(2L, 1L))
  u <- ismi_pk_review_urls(as.Date("2024-01-01"))
  expect_true(any(grepl("Monthly-Review-January-2024.pdf", u$url, fixed = TRUE)))
  s <- ismi_pk_simulate("2010-07-01", "2020-06-01", 30, 1)
  x <- ismi(s$cpi, window = 60, threads = 1)
  expect_true(all(abs(x$data$ISMI) <= 1, na.rm = TRUE))
})

test_that("a panel written in long form reads back unchanged", {
  s <- ismi_pk_simulate(start = "2015-07-01", end = "2017-06-01", n_items = 5, seed = 3)
  f <- tempfile(fileext = ".csv")
  data.table::fwrite(as.data.frame(s$cpi), f)
  back <- ismi_pk_read(f)
  expect_equal(unname(back$prices), unname(s$cpi$prices), tolerance = 1e-10)
  expect_equal(unname(back$weights), unname(s$cpi$weights), tolerance = 1e-10)
  back2 <- ismi_read_panel(f, label = "label")
  expect_equal(unname(back2$prices), unname(s$cpi$prices), tolerance = 1e-10)
})
