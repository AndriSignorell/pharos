# Plot Missing Data

Takes a data frame and displays the location of missing data. The
missings can be clustered and be displayed together.

## Usage

``` r
plotMiss(
  x,
  main = NULL,
  xax = NULL,
  cluster = FALSE,
  col = "deeppink4",
  bg = fade("navajowhite3", 0.3),
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  a data.frame to be analysed.

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the expression passed as `x`. `""`,
  `NA` or `FALSE` always suppress it and compact the top margin; any
  other string is used as given.

- xax:

  controls the x-axis. `NULL` (default) or `TRUE` draws it with default
  settings, `FALSE` suppresses it. A string is taken as the format of
  the tick labels, `xax = "%"` is short for `xax = list(fmt = "%")`. A
  named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...).

- cluster:

  logical, defining if the missings should be clustered. Default is
  `FALSE`.

- col:

  the colour of the missings.

- bg:

  the background colour of the plot.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  the dots are passed to
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

## Value

if `cluster` is set to TRUE, the new order will be returned invisibly.

## Details

A graphical display of the position of the missings can be help to
detect dependencies or patterns within the missings.

## Note

Following an idea of Henk Harmsen <henk@carbonmetrics.com>

## See also

[`hclust()`](https://rdrr.io/r/stats/hclust.html),
[`bedrock::countCompCases()`](https://andrisignorell.github.io/bedrock/reference/countCompCases.html)

Other plot.special:
[`plotBinaryTree()`](https://andrisignorell.github.io/pharos/reference/binaryTree.md),
[`plotCirc()`](https://andrisignorell.github.io/pharos/reference/plotCirc.md),
[`plotLift()`](https://andrisignorell.github.io/pharos/reference/plotLift.md),
[`plotPolar()`](https://andrisignorell.github.io/pharos/reference/plotPolar.md),
[`plotPropCI()`](https://andrisignorell.github.io/pharos/reference/plotPropCI.md),
[`plotSankey()`](https://andrisignorell.github.io/pharos/reference/plotSankey.md),
[`plotTernary()`](https://andrisignorell.github.io/pharos/reference/plotTernary.md),
[`plotTimeSeries()`](https://andrisignorell.github.io/pharos/reference/plotTimeSeries.md),
[`plotTreemap()`](https://andrisignorell.github.io/pharos/reference/plotTreemap.md),
[`plotWeb()`](https://andrisignorell.github.io/pharos/reference/plotWeb.md)

## Examples

``` r

plotMiss(airquality, main="Missing data (in original order)")

plotMiss(airquality, main="Missing data (clustered)", cluster=TRUE)

```
