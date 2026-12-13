# Themed Barplot with Grid, Labels and Optional Connecting Lines

Creates a themed wrapper around
[`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html) with
support for consistent styling, optional grid lines, value labels, and
connecting lines for stacked barplots.

## Usage

``` r
plotBar(
  height,
  main = NULL,
  xlab = NULL,
  ylab = NULL,
  yax = NULL,
  beside = FALSE,
  horiz = FALSE,
  col = .useTheme,
  border = .useTheme,
  grid = .useTheme,
  box = FALSE,
  text = NULL,
  legend = TRUE,
  connLines = NULL,
  stamp = .useTheme,
  ...
)
```

## Arguments

- height:

  A vector or matrix of bar heights passed directly to
  [`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html).

- main:

  main title. `NULL` (default) draws none. `""`, `NA` or `FALSE` also
  suppress it; the top margin is compacted whenever no title is drawn.

- xlab, ylab:

  optional axis labels. Defaults follow base graphics behaviour.

- yax:

  controls the numeric axis. `NULL` (default) or `TRUE` draws it with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...).

- beside:

  logical. If `TRUE`, bars are drawn side-by-side. If `FALSE` (default),
  bars are stacked.

- horiz:

  logical. If `TRUE`, bars are drawn horizontally. Defaults to `FALSE`.

- col:

  bar fill colours. `.useTheme` (default) resolves to
  `getTheme()$bar$col` for a vector. For a matrix with several rows,
  whose rows are the segments (stacked) or the bars within a group
  (`beside = TRUE`), it becomes a ramp from a dark to a light shade of
  that color, one per row, so the rows can be told apart.

- border:

  bar border colour. `.useTheme` (default) resolves to
  `getTheme()$bar$border`.

- grid:

  controls drawing of grid lines. Can be:

  - `.useTheme` (default): follow the active theme (`getTheme()$grid`),
    restricted to the axis perpendicular to the value axis (e.g.
    horizontal lines only for vertical bars)

  - `TRUE`: draw grid with theme settings

  - `FALSE`, `NULL`, or `NA`: suppress grid

  - a named list: arguments passed to
    [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html),
    overriding the theme/function defaults for this call only

- box:

  controls drawing of the plot box. `.useTheme` (default) resolves to
  `getTheme()$box`. `TRUE`/`FALSE`/`NA`, or a named list, as for `grid`.

- text:

  optional list of arguments passed to
  [`barText()`](https://andrisignorell.github.io/pharos/reference/barText.md)
  to draw value labels on bars.

- legend:

  controls the legend explaining the rows of a matrix. `TRUE` (default)
  draws one whenever `height` is a matrix with several named rows; it is
  placed in the right margin, which is widened for it unless `mar` in
  `...` sets the right side. `FALSE`, `NULL` or `NA` suppress it. A
  named list overrides arguments of
  [`graphics::legend()`](https://rdrr.io/r/graphics/legend.html); giving
  `x` there places the legend inside the plot instead (e.g.
  `list(x = "topleft")`). Not drawn when `legend.text` is passed on to
  [`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html).

- connLines:

  optional list of arguments controlling connecting lines between
  stacked bars. Only supported when `beside = FALSE`.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, or an explicit string, as
  for
  [`.withGraphicsState()`](https://andrisignorell.github.io/pharos/reference/graphics-framework.md)
  (internal).

- ...:

  additional arguments passed to
  [`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html) and
  graphical parameters (via
  [`graphics::par()`](https://rdrr.io/r/graphics/par.html)).

## Value

Invisibly returns the midpoints of the bars as returned by
[`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html).

## Details

The function first initializes the plotting region invisibly using
[`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html),
optionally adds grid lines, and then draws the actual bars and
additional layers (axis, connecting lines, text labels).

The function internally performs the following steps:

1.  Draws an invisible `barplot` to establish the coordinate system.

2.  Optionally adds grid lines.

3.  Draws the bars.

4.  Draws the numeric axis if enabled.

5.  Optionally adds connecting lines for stacked bars.

6.  Optionally adds value labels via
    [`barText()`](https://andrisignorell.github.io/pharos/reference/barText.md).

7.  Optionally draws a box around the plot region.

Graphical parameters such as `bg`, `cex`, `las`, `mar`, etc. can be
supplied via `...`.

The precedence of theme-aware settings (`col`, `border`, `grid`, `box`,
`stamp`) is


    explicit argument  >  function-specific default  >  active theme (getTheme())

## See also

[graphics::barplot](https://rdrr.io/r/graphics/barplot.html),
[plotPyramid](https://andrisignorell.github.io/pharos/reference/plotPyramid.md),
[barText](https://andrisignorell.github.io/pharos/reference/barText.md),
[theme](https://andrisignorell.github.io/pharos/reference/theme.md)

Other plot.univariate:
[`plotArea()`](https://andrisignorell.github.io/pharos/reference/plotArea.md),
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
# Simple barplot
plotBar(1:5)


# With grid lines
plotBar(1:5, grid = TRUE)

# Stacked bars with labels and connecting lines
m <- matrix(c(3,2,4,1,5,2), nrow = 2)
plotBar(m,
        text = list(pos = "mid"),
        connLines = list(col = "black"))


# a matrix: one shade per row, with a legend
plotBar(VADeaths)


# Grouped bars
plotBar(VADeaths,
        beside = TRUE,
        col = gray.colors(nrow(VADeaths)))


# Horizontal bars
plotBar(VADeaths,
        horiz = TRUE,
        las = 1)

        
        
plotBar(VADeaths, ylim=c(0,250),
        grid=list(col = "grey", lty="dotted"), 
        las=1, main="MyTitle", 
        text = list(labels=VADeaths, 
        border = NA, srt=45, bg="navajowhite"))


plotBar(VADeaths, ylim=c(0,80),
        las=1, main="MyTitle",
        box=FALSE, 
        col=gray.colors(nrow(VADeaths)),
        beside=TRUE, 
        text = list(col="red", bg=addOpacity("white", 0.7), border=NA))


plotBar(VADeaths, connLines = list(lwd=1, col="blue"), 
        box=FALSE, las=1, main="Connecting Lines")


ptab <- proportions(VADeaths, margin=2)
plotBar(ptab,
        las=1, main="VADeaths in %",
        box=FALSE, horiz=TRUE, 
        col=(cols <- gray.colors(nrow(VADeaths))),
        beside=FALSE,
        text = list(labels=fm(ptab, fmt="%"), border=NA, 
                    col=contrastCol(cols)))


plotBar(VADeaths/1e3,  box=FALSE, bg="lightyellow", main="VADeaths",
        horiz=TRUE, 
        text=list(border=FALSE, cex=0.8, col=c("blue", "green","orange")), 
        mar=c(right=5), 
        yax = list(fmt="%", digits=0, bigMark=",",
                   col="red", col.axis="blue", lwd=2))

```
