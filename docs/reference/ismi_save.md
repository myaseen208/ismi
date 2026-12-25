# Save a graph as PDF, TikZ or PNG

Saves any graph of the package (or any ggplot or patchwork). The format
follows the file extension:

- `.pdf`: a vector PDF through the Cairo device, which embeds the fonts
  (where Cairo cannot be loaded, as on macOS without XQuartz, through
  [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) instead, with a
  message);

- `.tex`: TikZ code through tikzDevice, for `\input{}` in a LaTeX
  document, so that the labels are set by LaTeX in the document font.
  The series symbols are written in TeX (\\S^+\_t\\, \\S^-\_t\\), and
  the characters `%`, `&` and `#` in other text are escaped.
  `standalone = TRUE` writes a complete document that compiles on its
  own;

- `.png`: a bitmap at `dpi` (through ragg when installed).

## Usage

``` r
ismi_save(
  plot,
  file,
  width = 6.5,
  height = 4,
  dpi = 300,
  standalone = FALSE,
  engine = c("pdftex", "xetex", "luatex")
)
```

## Arguments

- plot:

  a ggplot or patchwork.

- file:

  the file name; its extension sets the format.

- width, height:

  size in inches.

- dpi:

  resolution for PNG.

- standalone:

  for TikZ: write a complete LaTeX document.

- engine:

  for TikZ: the TeX engine used to measure text (`"pdftex"`, `"xetex"`
  or `"luatex"`); use the engine of the document that will include the
  figure.

## Value

The file name, invisibly.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
p <-
  ismi_plot(
      x     = x
    , panel = "components"
    )
ismi_save(
    plot       = p
  , file       = file.path(tempdir(), "ismi_components.pdf")
  , width      = 6.5
  , height     = 3.5
  , dpi        = 300
  , standalone = FALSE
  , engine     = c("pdftex", "xetex", "luatex")[1]
  )
```
