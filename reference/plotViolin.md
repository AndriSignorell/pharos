# Violin Plot

Draws violin plots for one or more groups, combining kernel density
estimation with optional boxplot overlays. The function follows a
boxplot-like interface and supports both default and formula methods.

## Usage

``` r
plotViolin(x, ...)

# Default S3 method
plotViolin(
  x,
  ...,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  bw = "nrd0",
  trim = TRUE,
  horiz = FALSE,
  at = NULL,
  names = NULL,
  add = FALSE,
  col = "grey80",
  border = "black",
  lwd = 1,
  grid = NA,
  box = TRUE,
  quantiles = NULL,
  stamp = .useTheme
)

# S3 method for class 'formula'
plotViolin(
  formula,
  data,
  subset,
  na.action = na.omit,
  main = NULL,
  xlab = "",
  ylab = "",
  horiz = FALSE,
  names = NULL,
  ...
)
```

## Arguments

- x:

  numeric vector, list of numeric vectors, or first group.

- ...:

  additional data vectors (unnamed) or graphical parameters passed to
  [`par()`](https://rdrr.io/r/graphics/par.html).

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the input: the names of the data
  arguments, or the formula. `""`, `NA` or `FALSE` always suppress it
  and compact the top margin; any other string is used as given.

- xlab, ylab:

  axis labels. For the formula method, empty labels default to the
  grouping variable and the response.

- xlim, ylim:

  axis limits. `NULL` (default) uses the range of the densities, padded
  by 2%; given limits are used as they are.

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- bw:

  bandwidth specification passed to
  [`density()`](https://rdrr.io/r/stats/density.html).

- trim:

  logical. If `TRUE` (default), the kernel density estimate of each
  group is restricted to the observed data range (`from = min(x)`,
  `to = max(x)`), so the violin never extends beyond the actual data —
  matching the default behavior of `ggplot2::geom_violin()`. If `FALSE`,
  [`density()`](https://rdrr.io/r/stats/density.html) is called with its
  own defaults, which extend the tails up to `cut * bw` beyond
  `range(x)` and may produce violins that reach into implausible values
  (e.g. scores above 100 or below 0).

- horiz:

  logical; if `TRUE`, draws horizontal violins.

- at:

  numeric positions of the groups.

- names:

  optional group labels.

- add:

  logical; if `TRUE`, adds to an existing plot.

- col:

  fill color(s) of the violins.

- border:

  border color(s) of the violins.

- lwd:

  line width for violin borders.

- grid:

  logical, `NA`, or list controlling background grid.

- box:

  logical or list controlling the boxplot overlay (see Details).

- quantiles:

  optional numeric vector of probabilities for drawing quantile lines
  inside each violin.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- formula:

  a formula of the form `y ~ group`, or `y ~ a:b` for the cells of
  several grouping variables. `y ~ a + b` is not accepted (unlike
  [`boxplot()`](https://rdrr.io/r/graphics/boxplot.html)), see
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

The violin shape is constructed from a kernel density estimate of each
group, scaled to a fixed maximum width. Optionally, boxplots and
quantile lines can be added.

Graphical elements such as the boxplot overlay and grid are controlled
via a flexible interface using `TRUE`, `FALSE`, `NA`, or `list(...)` and
are evaluated using
[`bedrock::callIf()`](https://andrisignorell.github.io/bedrock/reference/callIf.html).

## Data Handling

The function accepts:

- a numeric vector

- multiple vectors via `...`

- a list of numeric vectors

Groups are handled similarly to
[`boxplot()`](https://rdrr.io/r/graphics/boxplot.html).

## See also

[`boxplot()`](https://rdrr.io/r/graphics/boxplot.html),
[`density()`](https://rdrr.io/r/stats/density.html)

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
[`plotRidge()`](https://andrisignorell.github.io/pharos/reference/plotRidge.md)

## Examples

``` r
set.seed(1)
x <- rnorm(100)
y <- rnorm(100, 1)

plotViolin(x, y)


# horizontal violins
plotViolin(x, y, horiz = TRUE)


# with quantiles
plotViolin(x, y, quantiles = c(0.25, 0.5, 0.75))


# untrimmed: tails extend beyond the observed data range
plotViolin(x, y, trim = FALSE)


# custom styling
plotViolin(x, y,
  col = c("lightblue", "salmon"),
  box = list(col = "white"),
  grid = TRUE
)


# formula interface
df <- data.frame(
  value = rnorm(200),
  group = rep(letters[1:4], each = 50)
)

plotViolin(value ~ group, data = df)


# subset and the cells of two grouping variables
plotViolin(len ~ supp:dose, ToothGrowth, subset = len > 8)

```
