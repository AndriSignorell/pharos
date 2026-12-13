# Stacked Area Plot

Draws one or several stacked area series using cumulative polygons. The
function accepts either a matrix of values or separate `x` and `y`
coordinates. Multiple series are displayed as stacked areas.

## Usage

``` r
plotArea(
  x,
  y,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  prop = FALSE,
  col = NULL,
  border = TRUE,
  grid = .useTheme,
  legend = TRUE,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  numeric vector, matrix or data frame. If `y` is missing, `x` is
  interpreted as a matrix of series where rows correspond to x positions
  and columns to individual areas.

- y:

  optional numeric vector or matrix giving the y-values. If supplied,
  `x` is interpreted as the x-coordinates.

- main:

  main title of the plot.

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
  `col`, `cex`, ...), e.g. `yax = list(fmt = "%", digits = 0)`. See
  Details for a date axis and for row names.

- prop:

  logical indicating whether rows should be converted to proportions so
  that stacked areas sum to one.

- col:

  fill colours used for the areas.

- border:

  controls the line along the upper edge of each area. `TRUE` (default)
  draws a thin line in a darker shade of the area's fill, which keeps
  neighbouring bands of similar colour apart. `FALSE`, `NULL` or `NA`
  draw none. A named list is passed to
  [`graphics::lines()`](https://rdrr.io/r/graphics/lines.html) (`col`,
  `lwd`, `lty`); `col` may be a vector, recycled over the areas, e.g.
  `list(col = "white", lwd = 1.5)`.

- grid:

  controls the background grid. `.useTheme` (default) follows the active
  theme (`getTheme()$grid`), `TRUE` draws it, `FALSE`, `NULL` or `NA`
  suppress it, and a named list is passed to
  [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html).

- legend:

  logical or list controlling the legend. If `TRUE`, a legend is drawn
  using the column names of the data. If a list is supplied, its
  elements are passed to the internal legend drawing routine.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  additional graphical parameters passed to
  [`graphics::par()`](https://rdrr.io/r/graphics/par.html) via
  [`.applyParFromDots()`](https://andrisignorell.github.io/pharos/reference/graphics-framework.md)
  and to the plotting functions.

## Value

Invisibly returns a list containing:

- `x` the x-values used for plotting,

- `y` the original y-values,

- `cumulative` the cumulative values used to construct the areas,

- `legend` the legend specification if drawn.

## Details

If `y` is missing, `x` is interpreted as a matrix and each column is
drawn as a separate stacked area.

The cumulative sums are calculated row-wise and displayed as polygons
stacked on top of each other.

If `prop = TRUE`, each row is converted to proportions before plotting,
so the stacked areas sum to one.

Row names are used as x-axis labels when available and `y` is omitted.
They are category names, so the format arguments in `xax` do not apply
to them, its [`axis()`](https://rdrr.io/r/graphics/axis.html) arguments
do.

If `x` is a `Date` or `POSIXct` vector, the x-axis ticks fall on
calendar boundaries (years, months, days, ...) and the date patterns of
[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md) can be
used to label them, e.g. `xax = "yyyy"`.

## See also

Other plot.univariate:
[`plotBar()`](https://andrisignorell.github.io/pharos/reference/plotBar.md),
[`plotBox()`](https://andrisignorell.github.io/pharos/reference/plotBox.md),
[`plotCatDist()`](https://andrisignorell.github.io/pharos/reference/plotCatDist.md),
[`plotDens()`](https://andrisignorell.github.io/pharos/reference/plotDens.md),
[`plotDensBox()`](https://andrisignorell.github.io/pharos/reference/plotDensBox.md),
[`plotDot()`](https://andrisignorell.github.io/pharos/reference/plotDot.md),
[`plotECDF()`](https://andrisignorell.github.io/pharos/reference/plotECDF.md),
[`plotFreqDist()`](https://andrisignorell.github.io/pharos/reference/plotFreqDist.md),
[`plotLines()`](https://andrisignorell.github.io/pharos/reference/plotLines.md),
[`plotQQ()`](https://andrisignorell.github.io/pharos/reference/plotQQ.md),
[`plotRidge()`](https://andrisignorell.github.io/pharos/reference/plotRidge.md),
[`plotViolin()`](https://andrisignorell.github.io/pharos/reference/plotViolin.md)

## Examples

``` r
plotArea(VADeaths)


# white separators instead of the darker edges
plotArea(VADeaths, border = list(col = "white", lwd = 1.5))


plotArea(
  WorldPhones,
  col = pal("helsana")
)


plotArea(
  WorldPhones,
  prop = TRUE,
  col = rainbow(ncol(WorldPhones)),
  yax = list(fmt = "%", digits = 0)
)


x <- 1:20
y <- cbind(
  A = runif(20, 1, 5),
  B = runif(20, 1, 3),
  C = runif(20, 1, 4)
)

plotArea(x, y)

```
