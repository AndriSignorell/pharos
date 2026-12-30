# Scatterplot with Optional Smooth Lines

Draws a scatterplot of two numeric variables with optional linear and
locally weighted regression lines, and an optional legend.

## Usage

``` r
plotXY(x, ...)

# Default S3 method
plotXY(
  x,
  y,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  col = .useTheme,
  bg = .useTheme,
  pch = .useTheme,
  cex = .useTheme,
  grid = .useTheme,
  box = .useTheme,
  lm = TRUE,
  loess = TRUE,
  legend = TRUE,
  stamp = .useTheme,
  ...
)

# S3 method for class 'formula'
plotXY(
  formula,
  data,
  subset,
  na.action = na.omit,
  main = NULL,
  xlab = "",
  ylab = "",
  ...
)
```

## Arguments

- x:

  numeric vector of x-values, or a formula of the form `y ~ x`.

- ...:

  further graphical parameters passed to
  [`par()`](https://rdrr.io/r/graphics/par.html) via the internal
  framework.

- y:

  numeric vector of y-values (ignored if a formula is used).

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the input: `y ~ x` for the default
  method, or the formula. `""`, `NA` or `FALSE` always suppress it and
  compact the top margin; any other string is used as given.

- xlab:

  label for the x-axis.

- ylab:

  label for the y-axis.

- xlim:

  numeric vector of length 2; x-axis limits. If `NULL` (default), the
  range of `x` is used.

- ylim:

  numeric vector of length 2; y-axis limits. If `NULL` (default), the
  range of `y` is used.

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- col:

  color of the points. `.useTheme` (default) resolves to
  `getTheme()$points$col`.

- bg:

  background (fill) color of the points. `.useTheme` (default) resolves
  to `getTheme()$points$bg`.

- pch:

  plotting character. `.useTheme` (default) resolves to
  `getTheme()$points$pch`.

- cex:

  character expansion factor for points. `.useTheme` (default) resolves
  to `getTheme()$points$cex`.

- grid:

  controls drawing of the background grid. Can be:

  - `.useTheme` (default): follow the active theme (`getTheme()$grid`)

  - `TRUE`: draw grid with theme settings

  - `FALSE`, `NULL`, or `NA`: suppress grid

  - a named list: arguments passed to
    [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html),
    overriding the theme defaults for this call only

- box:

  controls drawing of the plot box. Can be:

  - `.useTheme` (default): follow the active theme (`getTheme()$box`)

  - `TRUE`: draw box with theme settings

  - `FALSE`, `NULL`, or `NA`: suppress box

  - a named list: arguments passed to
    [`graphics::box()`](https://rdrr.io/r/graphics/box.html), overriding
    the theme defaults for this call only

- lm:

  controls drawing of the linear regression line. Can be:

  - `TRUE`: draw with default settings

  - `FALSE`, `NULL`, or `NA`: suppress

  - a named list: arguments passed to
    [`graphics::lines()`](https://rdrr.io/r/graphics/lines.html), e.g.
    `list(col = "blue", lwd = 2)`

- loess:

  controls drawing of the locally weighted regression line. Can be:

  - `TRUE`: draw with default settings

  - `FALSE`, `NULL`, or `NA`: suppress

  - a named list: arguments passed to
    [`graphics::lines()`](https://rdrr.io/r/graphics/lines.html), e.g.
    `list(col = "red", lty = "dashed")`

- legend:

  controls drawing of the legend. Can be:

  - `TRUE`: draw with default settings (position `"topright"`)

  - `FALSE`, `NULL`, or `NA`: suppress

  - a named list: arguments passed to
    [`graphics::legend()`](https://rdrr.io/r/graphics/legend.html), e.g.
    `list(x = "bottomleft")`

  The legend is only drawn when at least one of `lm` or `loess` is
  active. `lm`/`loess` line colors are taken from the active theme's
  `twin` colors (`getTheme()$twin`).

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- formula:

  a formula of the form `y ~ x`, both numeric.

- data:

  an optional data frame containing variables in the formula.

- subset:

  an optional expression indicating which observations to use, evaluated
  in `data` (`subset = delivery_min < 40`), as in
  [`plot.formula()`](https://rdrr.io/r/graphics/plot.formula.html).

- na.action:

  a function specifying how missing values are handled. Defaults to
  `na.omit`.

## Value

Invisibly returns `NULL`.

## Details

Optional plot components (`grid`, `box`, `lm`, `loess`, `legend`) follow
[`bedrock::callIf()`](https://andrisignorell.github.io/bedrock/reference/callIf.html)
semantics:

- `TRUE`: draw with defaults

- `FALSE`, `NULL`, or `NA`: suppress component

- named list: customize component arguments

`col`, `bg`, `pch`, `cex`, `grid`, and `box` default to `.useTheme`,
deferring to the package's active theme (see
[theme](https://andrisignorell.github.io/pharos/reference/theme.md))
rather than a hardcoded value. This means
`setTheme(list(points = list(col = "black")))` changes the point color
for every call to `plotXY()` (and any other function using the same
theme section) that doesn't override `col` explicitly.

## See also

[`graphics::plot()`](https://rdrr.io/r/graphics/plot.default.html),
[`stats::lm()`](https://rdrr.io/r/stats/lm.html),
[`stats::loess()`](https://rdrr.io/r/stats/loess.html),
[`bedrock::callIf()`](https://andrisignorell.github.io/bedrock/reference/callIf.html)

Other plot.bivariate:
[`plotAssoc()`](https://andrisignorell.github.io/pharos/reference/plotAssoc.md),
[`plotBag()`](https://andrisignorell.github.io/pharos/reference/plotBag.md),
[`plotBubble()`](https://andrisignorell.github.io/pharos/reference/plotBubble.md),
[`plotCor()`](https://andrisignorell.github.io/pharos/reference/plotCor.md),
[`plotDens2D()`](https://andrisignorell.github.io/pharos/reference/plotDens2D.md),
[`plotHeatmap()`](https://andrisignorell.github.io/pharos/reference/plotHeatmap.md),
[`plotHexbin()`](https://andrisignorell.github.io/pharos/reference/plotHexbin.md),
[`plotMosaic()`](https://andrisignorell.github.io/pharos/reference/plotMosaic.md),
[`plotPyramid()`](https://andrisignorell.github.io/pharos/reference/plotPyramid.md)

## Examples

``` r
plotXY(temperature ~ delivery_min, bedrock::Pizza,
       main = "Temperature vs. Delivery Time")


# Suppress loess, customize lm line
plotXY(temperature ~ delivery_min, bedrock::Pizza,
       lm    = list(col = "darkred", lwd = 2),
       loess = FALSE)


# No title, compact top margin
plotXY(temperature ~ delivery_min, bedrock::Pizza, main = "")


# subset, evaluated in data
plotXY(temperature ~ delivery_min, bedrock::Pizza,
       subset = area == "Camden")


# formatted axes
plotXY(Income ~ Illiteracy, data.frame(state.x77),
       xax = list(fmt = function(x) paste0(x, "%")),
       yax = list(bigMark = "'", digits = 0, las = 1))

```
