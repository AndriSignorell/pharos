# Hexagonal Binning Plot

Displays a two-dimensional density estimate using hexagonal bins.
Observations are aggregated into hexagons and coloured according to the
number of observations falling into each cell.

## Usage

``` r
plotHexbin(
  x,
  y,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  nBins = 30,
  col = NULL,
  border = NA,
  grid = .useTheme,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  numeric vector of x-values.

- y:

  numeric vector of y-values.

- main:

  main title.

- xlab:

  label for the x-axis.

- ylab:

  label for the y-axis.

- xlim:

  limits for the x-axis.

- ylim:

  limits for the y-axis.

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- nBins:

  number of hexagons across the x-axis.

- col:

  colours used for the count scale. If `NULL`, a default sequential
  palette is used.

- border:

  border colour of the hexagons.

- grid:

  controls the background grid. `.useTheme` (default) follows the active
  theme (`getTheme()$grid`), `TRUE` draws it, `FALSE`, `NULL` or `NA`
  suppress it, and a named list is passed to
  [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html).

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  additional graphical parameters passed to
  [`.applyParFromDots()`](https://andrisignorell.github.io/pharos/reference/graphics-framework.md).

## Value

Invisibly returns a list containing the computed `hexbin` object and the
original `x` and `y`.

## See also

Other plot.bivariate:
[`plotAssoc()`](https://andrisignorell.github.io/pharos/reference/plotAssoc.md),
[`plotBag()`](https://andrisignorell.github.io/pharos/reference/plotBag.md),
[`plotBubble()`](https://andrisignorell.github.io/pharos/reference/plotBubble.md),
[`plotCor()`](https://andrisignorell.github.io/pharos/reference/plotCor.md),
[`plotDens2D()`](https://andrisignorell.github.io/pharos/reference/plotDens2D.md),
[`plotHeatmap()`](https://andrisignorell.github.io/pharos/reference/plotHeatmap.md),
[`plotMosaic()`](https://andrisignorell.github.io/pharos/reference/plotMosaic.md),
[`plotPyramid()`](https://andrisignorell.github.io/pharos/reference/plotPyramid.md),
[`plotXY()`](https://andrisignorell.github.io/pharos/reference/plotXY.md)

## Examples

``` r
if (requireNamespace("hexbin", quietly = TRUE)) {

  set.seed(42)
  x <- rnorm(5000)
  y <- x + rnorm(5000)

  plotHexbin(x, y)

  # fewer and larger cells, user-defined colors
  plotHexbin(x, y, nBins = 15,
             col = hcl.colors(50, "YlOrRd", rev = TRUE), border = "white",
             main = "Hexagonal binning")
}


```
