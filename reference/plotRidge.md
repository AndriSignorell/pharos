# Ridge Plot (Stacked Density Plot)

Draws stacked kernel density estimates (ridge plot) for grouped data.
Each group is displayed as a density curve shifted along the y-axis.

## Usage

``` r
plotRidge(x, ...)

# Default S3 method
plotRidge(
  x,
  ...,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  bw = "nrd0",
  normalize = c("global", "group"),
  add = FALSE,
  scale = 1,
  spacing = 1,
  col = NULL,
  border = NULL,
  lwd = 1,
  lty = 1,
  fill = TRUE,
  grid = NA,
  stamp = .useTheme
)

# S3 method for class 'formula'
plotRidge(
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

  a numeric vector, or a list of numeric vectors representing groups.

- ...:

  further numeric vectors (unnamed), each forming a group, or graphical
  parameters passed to [`par()`](https://rdrr.io/r/graphics/par.html)
  (named). Unnamed vectors are only allowed when `x` is a single vector.

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the input: the names of the data
  arguments, or the formula. `""`, `NA` or `FALSE` always suppress it
  and compact the top margin; any other string is used as given.

- xlab, ylab:

  axis labels. For the formula method, empty labels default to the
  response and the grouping variable.

- xlim, ylim:

  axis limits.

- xax:

  controls the x-axis. `NULL` (default) or `TRUE` draws it with default
  settings, `FALSE` suppresses it. A string is taken as the format of
  the tick labels, `xax = "%"` is short for `xax = list(fmt = "%")`. A
  named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...).

- bw:

  bandwidth for
  [`stats::density()`](https://rdrr.io/r/stats/density.html).

- normalize:

  how the density heights are scaled to `scale`: `"global"` (default)
  divides all densities by the highest peak of all groups, so that
  heights stay comparable across groups (as in ggridges); `"group"`
  divides each density by its own peak, so that every ridge reaches the
  full height. Use the latter when a single narrow group would otherwise
  flatten all others.

- add:

  logical; if `TRUE`, adds to an existing plot.

- scale:

  scaling factor for density height.

- spacing:

  vertical spacing between ridges.

- col:

  fill color(s), recycled over the groups. `NULL` (default) uses the
  palette.

- border:

  border color(s), recycled over the groups. `NULL` (default) uses
  `col`.

- lwd:

  line width(s).

- lty:

  line type(s).

- fill:

  logical; fill area under densities.

- grid:

  logical, `NA`, or list controlling grid.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- formula:

  a formula of the form `y ~ group`, or `y ~ a:b` for the cells of
  several grouping variables. `y ~ a + b` is not accepted, see
  [`bedrock::resolveFormula()`](https://andrisignorell.github.io/bedrock/reference/resolveFormula.html).

- data:

  an optional data frame containing the variables in the formula.

- subset:

  an optional expression indicating which observations to use, evaluated
  in `data` (`subset = len > 10`), as in
  [`boxplot()`](https://rdrr.io/r/graphics/boxplot.html).

- na.action:

  a function specifying how missing values are handled, defaults to
  [`na.omit()`](https://rdrr.io/r/stats/na.fail.html).

## Value

Invisibly returns `NULL`.

## Details

Ridge plots are useful for comparing distributions across multiple
groups. Each density is normalized and vertically offset, improving
readability compared to overlaid density plots.

## See also

[`plotDens()`](https://andrisignorell.github.io/pharos/reference/plotDens.md)

Other plot.univariate:
[`plotArea()`](https://andrisignorell.github.io/pharos/reference/plotArea.md),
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
[`plotViolin()`](https://andrisignorell.github.io/pharos/reference/plotViolin.md)

## Examples

``` r
set.seed(1)
df <- data.frame(
  value = c(rnorm(100), rnorm(100, 2), rnorm(100, 4)),
  group = rep(c("A", "B", "C"), each = 100)
)

plotRidge(value ~ group, data = df)


# subset and the cells of two grouping variables
plotRidge(len ~ supp:dose, ToothGrowth, subset = len > 8)


# the narrow group VC:0.5 flattens all others; scale each ridge to its
# own peak instead
plotRidge(len ~ supp:dose, ToothGrowth, subset = len > 8,
          normalize = "group")

```
