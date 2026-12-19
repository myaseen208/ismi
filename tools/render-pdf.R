#!/usr/bin/env Rscript
# PDF versions of the vignettes. The HTML vignettes are built by R CMD build and by pkgdown; this script renders the
# same .qmd files to PDF with Quarto (XeLaTeX, settings in vignettes/_quarto.yaml) and ships them as prebuilt
# vignettes, so that R CMD build does not render PDFs and pkgdown does not see PDF articles.
# Usage (from the package folder): Rscript tools/render-pdf.R [name ...]
#   name   part of a vignette file name (e.g. 04 or pakistan); default: every vignette
# For each vignettes/ismi_XX_name.qmd it writes
#   vignettes/ismi_XX_name-pdf.pdf        the PDF (shipped in the package)
#   vignettes/ismi_XX_name-pdf.pdf.asis   its index entry for R.rsp ("<title> (PDF)")
#   pkgdown/assets/pdf/ismi_XX_name.pdf   the copy on the website, with pkgdown/assets/pdf/index.html
# Needs: quarto on the PATH, a LaTeX installation with xelatex, ghostscript and qpdf (to compact the PDFs), and the
# package installed (the vignettes load it).
args <- commandArgs(trailingOnly = TRUE)
quarto <- Sys.which("quarto")
if (!nzchar(quarto)) stop("quarto not found on the PATH")
pkg <- read.dcf("DESCRIPTION", fields = "Package")[1L, 1L]
qmd <- list.files("vignettes", pattern = "^[^_].*\\.qmd$", full.names = TRUE)
qmd <- qmd[!grepl("^pdf-tmp-", basename(qmd))]
if (length(args)) {
  hit <- vapply(basename(qmd), function(f) any(vapply(args, grepl, NA, x = f, fixed = TRUE)), NA)
  qmd <- qmd[hit]
}
if (!length(qmd)) stop("no vignette matches")
site <- file.path("pkgdown", "assets", "pdf")
dir.create(site, showWarnings = FALSE, recursive = TRUE)
title_of <- function(f) {
  y <- readLines(f, warn = FALSE)
  t <- grep("^title:", y, value = TRUE)[1L]
  gsub("^title:\\s*\"?|\"\\s*$", "", t)
}
res <- data.frame(vignette = basename(qmd), ok = FALSE, seconds = NA_real_)
for (i in seq_along(qmd)) {
  v <- qmd[i]
  name <- sub("\\.qmd$", "", basename(v))
  ttl <- title_of(v)
  tmp <- file.path("vignettes", paste0("pdf-tmp-", name, ".qmd"))
  writeLines(c("---", sprintf("title: \"%s\"", gsub("\"", "\\\\\"", ttl)), "---", "",
               "```{=latex}", "\\fvset{fontsize=\\footnotesize}", "```", "",
               sprintf("{{< include %s >}}", basename(v))), tmp)
  t0 <- Sys.time()
  st <- system2(quarto, c("render", tmp, "--to", "pdf"), stdout = FALSE, stderr = FALSE)
  pdf <- sub("\\.qmd$", ".pdf", tmp)
  ok <- st == 0L && file.exists(pdf)
  if (ok) {
    # R CMD check --as-cran warns when gs and qpdf can shrink a shipped PDF a lot (screenshots), so do it here
    tools::compactPDF(pdf, gs_quality = "ebook")
    file.copy(pdf, file.path("vignettes", paste0(name, "-pdf.pdf")), overwrite = TRUE)
    file.copy(pdf, file.path(site, paste0(name, ".pdf")), overwrite = TRUE)
    writeLines(c(sprintf("%%\\VignetteIndexEntry{%s (PDF)}", ttl), "%\\VignetteEngine{R.rsp::asis}",
                 "%\\VignetteKeyword{PDF}"), file.path("vignettes", paste0(name, "-pdf.pdf.asis")))
  }
  unlink(c(tmp, pdf, sub("\\.qmd$", ".tex", tmp), sub("\\.qmd$", "_files", tmp)), recursive = TRUE)
  res$ok[i] <- ok
  res$seconds[i] <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  message(sprintf("%-32s %s (%.0f s)", name, if (ok) "ok" else "FAILED", res$seconds[i]))
}
# index page of the PDFs on the website
pdfs <- sort(list.files(site, pattern = "\\.pdf$"))
items <- vapply(pdfs, function(p) {
  src <- file.path("vignettes", sub("\\.pdf$", ".qmd", p))
  ttl <- if (file.exists(src)) title_of(src) else p
  sprintf("<li><a href=\"%s\">%s</a></li>", p, ttl)
}, "")
writeLines(c("<!DOCTYPE html>", "<html lang=\"en\"><head><meta charset=\"utf-8\">",
             sprintf("<title>%s: vignettes as PDF</title>", pkg),
             "<style>body{font-family:Georgia,serif;max-width:42rem;margin:3rem auto;line-height:1.6}</style>",
             "</head><body>", sprintf("<h1>%s: vignettes as PDF</h1>", pkg), "<ul>", items, "</ul>",
             "<p><a href=\"../index.html\">Back to the website</a></p>", "</body></html>"),
           file.path(site, "index.html"))
print(res, row.names = FALSE)
if (!all(res$ok)) quit(status = 1L)
