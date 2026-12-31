# Facet Panel Matrix in Base Graphics

Draws a lattice-like matrix of panels in base graphics with identical
plot region sizes, panel strips, axes on the outer panels only and a
user-supplied panel function for the content. Panel gaps are defined in
margin lines and remain exact, independent of device size and strip
height, as the strip space is reserved separately in the layout.

## Usage

``` r
plotFacet(
  samples,
  dim,
  FUN,
  main = "",
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  horiz = 1,
  vert = NULL,
  col = NULL,
  bg = "grey95",
  strip = TRUE,
  grid = TRUE,
  stamp = .useTheme,
  ...
)
```

## Arguments

- samples:

  a list of samples, each a list (or data.frame) with components `x` and
  `y`.

- dim:

  integer vector of length 2, the number of rows and columns of the
  panel matrix, `c(nrow, ncol)`.

- FUN:

  the panel function, called per panel as `FUN(x, y, col, pch, ...)`
  with a fully set up coordinate system. Components of a sample beyond
  `x` and `y` are passed on under their own names, so a panel can carry
  per-panel data of its own - confidence bounds, weights, labels. They
  are only passed to a `FUN` that can accept them (a matching formal, or
  `...`), so panel functions written for the two-component form keep
  working unchanged.

- main:

  the main title, placed in the outer margin.

- xlab, ylab:

  the axis labels, placed in the outer margins.

- xlim, ylim:

  the axis limits. A numeric vector of length 2 (or `NULL`, the default,
  for the range over all samples) binds every panel to the same scale.
  `"free"` gives each panel its own scale, taken from its own sample. A
  *list* of length 2 vectors, one per sample, does the same with limits
  you choose; a list of length 1 is recycled. See the section on free
  scales.

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- horiz:

  the horizontal gap between adjacent columns in margin lines.

- vert:

  the vertical gap between adjacent rows in margin lines. Default is
  `horiz`, yielding physically equal gaps.

- col:

  the colors for the panels, recycled to the number of samples. Default
  is `hcl.colors(n, "Dark 3")`.

- bg:

  the background color of the plot regions.

- strip:

  controls the panel strips: `TRUE` (default) draws strips with default
  settings, `FALSE`/`NULL`/`NA` suppresses them (no space is reserved),
  a named list sets the details. Its element `labels` holds the strip
  labels (default: `names(samples)` where the samples are named,
  otherwise the sequence along `samples`); all other elements are passed
  as arguments to
  [`titleRect()`](https://andrisignorell.github.io/pharos/reference/titleRect.md),
  e.g.
  `list(labels = vars, bg = "steelblue", col = "white", line = 1.5)`.
  The `label` argument of
  [`titleRect()`](https://andrisignorell.github.io/pharos/reference/titleRect.md)
  is set per panel and cannot be overridden.

- grid:

  controls the grid lines, evaluated by
  [bedrock::callIf](https://andrisignorell.github.io/bedrock/reference/callIf.html):
  `TRUE` (default) draws grid lines at the positions of
  [`graphics::axTicks()`](https://rdrr.io/r/graphics/axTicks.html) with
  default settings (`col = "grey85", lwd = 0.8`), `FALSE`/`NULL`/`NA`
  suppresses them, a named list is passed as arguments to
  [`abline()`](https://rdrr.io/r/graphics/abline.html), e.g.
  `list(col = "white", lty = "dotted")`. The default positions `v` and
  `h` can be overridden, e.g. `list(v = seq(0, 20, 5))`.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  further arguments passed to `FUN`. Three graphical parameters are
  picked up here and define the page geometry instead: `mar`, the
  margins around the whole panel matrix in lines,
  `c(bottom, left, top, right)`, default `c(2.5, 2.5, 0.5, 0.5)` (the
  bottom and left margins hold the axis annotation of the outer panels);
  `oma`, the outer margins in lines, holding `xlab`, `ylab` and `main`,
  default `c(3, 3, 4, 1.2)` with a title and `c(3, 3, 1.2, 1.2)` without
  one (`main` `""`, `NA`, `FALSE` or `NULL`), so that no empty title
  space is left, consistent with the other plot functions; and `cex`,
  the character expansion used inside the panels (axis annotation, strip
  labels, panel content) and as unit for the panel margin lines, default
  0.66, matching R's own reduction in multi-figure layouts (set
  deterministically after each
  [`plot.new()`](https://rdrr.io/r/graphics/frame.html), see Details).
  `pch` defaults to 16 and is passed to `FUN`.

## Value

Invisibly returns a list with the realized geometry: `horiz`, `vert`,
`strip_line` (reserved strip height in lines) and the common plot region
size `plot_width_in`, `plot_height_in` in inches.

## Details

The available device area inside the outer margins is partitioned with
[`layout()`](https://rdrr.io/r/graphics/layout.html) such that all plot
regions have exactly the same size in inches, also after the device has
been resized. The horizontal gap between two adjacent columns is `horiz`
margin lines, the vertical gap between two adjacent rows is `vert`
lines. Since margin lines have the same physical size in both
directions, `horiz == vert` yields visually equal gaps.

## Bound and free scales

By default all panels share one coordinate system, and the axes are
drawn on the outer panels only - the arrangement that makes small
multiples comparable at a glance. If there are fewer samples than
panels, the x-axis is drawn below the last panel of each column.

Passing `xlim = "free"` - or a list of limits, for control over the
individual panels - frees that dimension: every panel gets its own
limits, and with them its own axis, because an outer axis would no
longer describe the panels above or beside it. The layout answers for
this - a freed dimension reserves the full `mar` on every panel edge
that now carries annotation, not just on the outer ones, so the panels
stay equal in size and the tick labels have room.

Free scales cost what they free: panels can no longer be compared by
position, only by shape. The natural case is a set of diagnostics of one
model against different predictors - the residual scale is shared and
worth comparing, the predictor scales are not commensurable at all.

The strip is drawn with
[`titleRect()`](https://andrisignorell.github.io/pharos/reference/titleRect.md)
above each panel. Its height (`line` argument of `titleRect`) is
reserved in the top margin of every panel, so the strip never eats into
the gap between the rows.

Note that [`plot.new()`](https://rdrr.io/r/graphics/frame.html) silently
reduces `cex` (and with it `csi`, the physical size of a margin line) in
layouts with more than two regions, which would make the realized panel
margins deviate from the computed layout. The function therefore
controls the character size deterministically via `cex` (see `...`) and
sets the panel margins in inches (`mai`/`omi`), so that all plot regions
are exactly equal in size.

## See also

[graphics::layout](https://rdrr.io/r/graphics/layout.html),
[titleRect](https://andrisignorell.github.io/pharos/reference/titleRect.md),
[bedrock::callIf](https://andrisignorell.github.io/bedrock/reference/callIf.html)

Other graphics.layout:
[`abcCoords()`](https://andrisignorell.github.io/pharos/reference/abcCoords.md),
[`axTicksPosixct()`](https://andrisignorell.github.io/pharos/reference/axTicksPosixct.md),
[`axisBreak()`](https://andrisignorell.github.io/pharos/reference/axisBreak.md),
[`isValidPlotRegion()`](https://andrisignorell.github.io/pharos/reference/isValidPlotRegion.md),
[`lineToUser()`](https://andrisignorell.github.io/pharos/reference/lineToUser.md),
[`mar()`](https://andrisignorell.github.io/pharos/reference/mar.md),
[`spreadOut()`](https://andrisignorell.github.io/pharos/reference/spreadOut.md)

## Examples

``` r
samples <- lapply(split(ChickWeight, ChickWeight$Chick)[1:25],
                  function(z) list(x = z$Time, y = z$weight))

my_panel <- function(x, y, col, pch = 16, ...) {
  points(x, y, pch = pch, col = col)
  abline(lm(y ~ x), lwd = 1)
}

plotFacet(samples, dim = c(5, 5), FUN = my_panel,
           xlab = "Time", ylab = "Weight", main = "ChickWeight",
           strip = list(bg = "grey80", cex = 0.8))


# free x scales: mpg against four predictors, each on its own range,
# with a shared y scale. The regression band travels in the samples and
# reaches the panel function under its own names.
vars <- c("disp", "hp", "wt", "qsec")

samples <- lapply(vars, function(v) {
  ord <- order(mtcars[[v]])
  ci  <- predict(lm(reformulate(v, "mpg"), mtcars), interval = "confidence")
  list(x = mtcars[[v]][ord], y = mtcars$mpg[ord],
       lci = ci[ord, "lwr"], uci = ci[ord, "upr"])
})

panelBand <- function(x, y, lci, uci, col, pch = 16, ...) {
  polygon(c(x, rev(x)), c(uci, rev(lci)), col = "grey85", border = NA)
  points(x, y, col = col, pch = pch)
}

plotFacet(setNames(samples, vars), dim = c(2, 2), FUN = panelBand,
          xlim = "free", ylab = "mpg",
          main = "mpg against four predictors")

```
