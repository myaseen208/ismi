# A formal theme and palette for the graphs of the package

`theme_ismi()` is the ggplot2 theme used by every graph of the package:
a framed panel, ticks pointing inwards, no grid (or a faint one), plain
strip titles aligned left and a legend without a title below the panel.
It suits journal figures and prints well in black and white.
`ismi_palette()` gives the colours: in the default `"colour"` palette
the index is dark blue, the positive share dark red and the negative
share blue; in `"grey"` all series are black or grey. The series are
also told apart by line type, so either palette reads in grey print. Set
`options(ismi.palette = "grey")` to use the grey palette everywhere.

## Usage

``` r
theme_ismi(
  base_size = 10,
  base_family = "",
  grid = FALSE,
  legend = c("bottom", "top", "right", "none")
)

ismi_palette(type = getOption("ismi.palette", "colour"))
```

## Arguments

- base_size:

  base font size in points.

- base_family:

  font family; `""` uses the device default (with
  [`ismi_save`](https://myaseen208.com/ismi/reference/ismi_save.md) to
  TikZ the text is set by LaTeX in the document font).

- grid:

  draw faint major grid lines.

- legend:

  legend position: `"bottom"`, `"top"`, `"right"` or `"none"`.

- type:

  `"colour"` or `"grey"`; the default is
  `getOption("ismi.palette", "colour")`.

## Value

`theme_ismi()`: a ggplot2 theme. `ismi_palette()`: a named character
vector of colours.

## Examples

``` r
library(ggplot2)
d <- data.frame(x = 1:20, y = cumsum(sin(1:20)))
ggplot(d, aes(x, y)) +
  geom_line() +
  theme_ismi(
      base_size   = 10
    , base_family = ""
    , grid        = c(FALSE, TRUE)[1]
    , legend      = c("bottom", "top", "right", "none")[1]
    )

ismi_palette(
    type = c("colour", "grey")[1]
  )
#>      ismi      infl       pos       neg       ind   band_in  band_out 
#> "#0b2e59"   "black" "#a50f15" "#2b6cb0"  "grey50"  "grey72"  "grey88" 
```
