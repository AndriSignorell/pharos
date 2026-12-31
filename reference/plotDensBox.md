# Density and Boxplot Combination (Grouped)

Combines density plots and horizontal boxplots for a numeric variable,
optionally grouped by a categorical variable. The density plot shows the
distribution shape, while the boxplot summarizes key statistics such as
median, spread, and outliers.

## Usage

``` r
plotDensBox(x, ...)

# Default S3 method
plotDensBox(
  x,
  groups = NULL,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  xax = NULL,
  heights = c(2, 1.4),
  col = NULL,
  grid = TRUE,
  dens = TRUE,
  box = TRUE,
  stamp = .useTheme,
  ...
)

# S3 method for class 'formula'
plotDensBox(
  formula,
  data,
  subset,
  na.action = na.omit,
  main = NULL,
  xlab = "",
  ...
)
```

## Arguments

- x:

  numeric vector, or a formula of the form `x ~ g`.

- ...:

  further graphical parameters passed to
  [`graphics::par()`](https://rdrr.io/r/graphics/par.html) via the
  internal framework.

- groups:

  optional grouping variable (ignored if a formula is used).

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the input: the formula, or `x` resp.
  `x ~ g` for the default method. `""`, `NA` or `FALSE` always suppress
  it and remove its outer margin; any other string is used as given.

- xlab:

  label for the x-axis, drawn below the boxplot. For the formula method,
  an empty label defaults to the response.

- ylab:

  label for the y-axis of the density panel.

- xlim:

  numeric vector of length 2 specifying the x-axis limits. `NULL`
  (default) covers the data and the tails of the densities.

- xax:

  controls the x-axis. `NULL` (default) or `TRUE` draws it with default
  settings, `FALSE` suppresses it. A string is taken as the format of
  the tick labels, `xax = "%"` is short for `xax = list(fmt = "%")`. A
  named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...).

- heights:

  numeric vector of length 2 specifying the relative heights of the
  density plot (top) and boxplot (bottom). Without effect if only one of
  them is drawn, which then fills the whole figure.

- col:

  vector of colors, recycled over the groups. If `NULL`, a palette is
  generated.

- grid:

  controls drawing of the background grid. Can be:

  - `TRUE`: draw grid with default settings

  - `FALSE`, `NULL`, `NA`: suppress grid

  - a named list: arguments passed to
    [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html)

- dens:

  controls density estimation via
  [`stats::density()`](https://rdrr.io/r/stats/density.html). Can be:

  - `TRUE`: use default density settings

  - `FALSE`, `NULL`, `NA`: suppress densities

  - a named list: additional arguments passed to
    [`stats::density()`](https://rdrr.io/r/stats/density.html)

  The extra element `bounds` gives the support of `x` as
  `c(lower, upper)`, default `c(-Inf, Inf)`. A finite bound is handled
  by reflection, as in
  [`plotFreqDist()`](https://andrisignorell.github.io/pharos/reference/plotFreqDist.md):
  the curve neither leaks past the bound nor drops towards it, e.g.
  `list(bounds = c(0, Inf))` for non-negative data.

- box:

  controls drawing of boxplots via
  [`graphics::boxplot()`](https://rdrr.io/r/graphics/boxplot.html). Can
  be:

  - `TRUE`: use default boxplot settings

  - `FALSE`, `NULL`, `NA`: suppress boxplots

  - a named list: additional arguments passed to
    [`graphics::boxplot()`](https://rdrr.io/r/graphics/boxplot.html)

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

The function arranges two plots vertically using
[`layout()`](https://rdrr.io/r/graphics/layout.html): a density plot on
top and a horizontal boxplot below. When a grouping variable is
provided, densities and boxplots are drawn for each group.

Optional plot components are controlled using
[`bedrock::callIf()`](https://andrisignorell.github.io/bedrock/reference/callIf.html)
semantics:

- `TRUE`: draw with defaults

- `FALSE`: suppress component

- named list: customize component arguments

## See also

[`stats::density()`](https://rdrr.io/r/stats/density.html),
[`graphics::boxplot()`](https://rdrr.io/r/graphics/boxplot.html),
[`bedrock::callIf()`](https://andrisignorell.github.io/bedrock/reference/callIf.html)

Other plot.univariate:
[`plotArea()`](https://andrisignorell.github.io/pharos/reference/plotArea.md),
[`plotBar()`](https://andrisignorell.github.io/pharos/reference/plotBar.md),
[`plotBox()`](https://andrisignorell.github.io/pharos/reference/plotBox.md),
[`plotCatDist()`](https://andrisignorell.github.io/pharos/reference/plotCatDist.md),
[`plotDens()`](https://andrisignorell.github.io/pharos/reference/plotDens.md),
[`plotDot()`](https://andrisignorell.github.io/pharos/reference/plotDot.md),
[`plotECDF()`](https://andrisignorell.github.io/pharos/reference/plotECDF.md),
[`plotFreqDist()`](https://andrisignorell.github.io/pharos/reference/plotFreqDist.md),
[`plotLines()`](https://andrisignorell.github.io/pharos/reference/plotLines.md),
[`plotQQ()`](https://andrisignorell.github.io/pharos/reference/plotQQ.md),
[`plotRidge()`](https://andrisignorell.github.io/pharos/reference/plotRidge.md),
[`plotViolin()`](https://andrisignorell.github.io/pharos/reference/plotViolin.md)

## Examples

``` r
set.seed(1)
x <- rnorm(100)
g <- sample(c("A", "B"), 100, TRUE)

plotDensBox(x)

plotDensBox(x, g)


plotDensBox(
  x,
  dens = list(adjust = 2),
  box  = list(notch = TRUE)
)


plotDensBox(
  x,
  box = FALSE
)


plotDensBox(x ~ g)


# non-negative data: reflect the densities at 0
plotDensBox(len ~ supp, ToothGrowth, dens = list(bounds = c(0, Inf)))


# subset and the cells of two grouping variables
plotDensBox(len ~ supp:dose, ToothGrowth, subset = dose > 0.5)

```
