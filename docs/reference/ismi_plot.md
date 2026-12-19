# Plots of the index and of impulse responses

`ismi_plot()` draws the index (Figure 1A of the paper), the positive and
negative momentum shares \\S^+\_t\\ and \\S^-\_t\\ (Figure 1B), or all
of them stacked (`panel = "both"`). With `inflation`, 12-month inflation
is drawn in its own panel below the index; `dual_axis = TRUE` puts it on
a second axis instead, scaled so that the zeros of the two axes
coincide. `ismi_plot_irf()` draws impulse responses with
one-standard-error and `level` bands (Figures 2 and 3), one panel per
`var` when present.

All graphs use
[`theme_ismi`](https://myaseen208.com/ismi/reference/theme_ismi.md) and
[`ismi_palette`](https://myaseen208.com/ismi/reference/theme_ismi.md).
Save them with
[`ismi_save`](https://myaseen208.com/ismi/reference/ismi_save.md): as
PDF (Cairo), as TikZ code for LaTeX (the text is then typeset by LaTeX
in the document font, and the symbols \\S^+\_t\\ and \\S^-\_t\\ are
written in TeX), or as PNG.

## Usage

``` r
ismi_plot(
  x,
  inflation = NULL,
  panel = c("index", "components", "both"),
  dual_axis = FALSE,
  shade = NULL,
  base_size = 10,
  base_family = ""
)

ismi_plot_irf(
  irf,
  ylab = "Response",
  xlab = "Horizon (months)",
  level = 0.9,
  base_size = 10,
  base_family = ""
)

# S3 method for class 'ismi'
plot(x, y, ...)
```

## Arguments

- x:

  an `"ismi"` object, or a data frame with `date`, `S_pos`, `S_neg`,
  `ISMI`.

- inflation:

  optional data frame with `date` and year-over-year inflation (the
  column `pi12`, or else the second column), in percent.

- panel:

  `"index"`, `"components"` or `"both"`.

- dual_axis:

  draw inflation on a second axis of the index panel rather than in a
  panel of its own.

- shade:

  optional data frame of periods to shade (first two columns: start and
  end dates), such as recessions or tightening episodes.

- base_size, base_family:

  passed to
  [`theme_ismi`](https://myaseen208.com/ismi/reference/theme_ismi.md).

- irf:

  a data frame with `h`, `b`, `se` (and optionally `var`).

- ylab, xlab:

  axis labels.

- level:

  the outer band (default 0.90); the inner band is one standard error.

- y:

  ignored.

- ...:

  passed to `ismi_plot()`.

## Value

A ggplot, or a patchwork of stacked panels (which needs patchwork).

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
ismi_plot(
    x           = x
  , inflation   = sim$macro[, c("date", "pi12")]
  , panel       = c("index", "components", "both")[1]
  , dual_axis   = c(FALSE, TRUE)[1]
  , shade       = NULL
  , base_size   = 10
  , base_family = ""
  )

irf <- data.frame(h = 0:12, b = sin((0:12) / 4), se = 0.2)
ismi_plot_irf(
    irf         = irf
  , ylab        = "Response"
  , xlab        = "Horizon (months)"
  , level       = 0.90
  , base_size   = 10
  , base_family = ""
  )
```
