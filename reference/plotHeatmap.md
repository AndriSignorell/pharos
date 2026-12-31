# Heatmap for Categorical Data

Visualizes a contingency table using a heatmap representation. Cell
values are mapped to colors based on counts or proportions, optionally
with text labels overlaid.

## Usage

``` r
plotHeatmap(
  x,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  zlim = NULL,
  scale = c("count", "prop", "row", "col"),
  col = .useTheme,
  border = NA,
  naCol = "gray90",
  box = .useTheme,
  text = FALSE,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  a contingency table, matrix, or a pair of categorical vectors
  coercible via [`table()`](https://rdrr.io/r/base/table.html).

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the expression passed as `x` (e.g.
  `"tab"`). `""`, `NA` or `FALSE` always suppress it and compact the top
  margin; any other string is used as given.

- xlab:

  label for the x-axis.

- ylab:

  label for the y-axis.

- xlim, ylim:

  numeric vectors of length 2 specifying axis limits.

- zlim:

  numeric vector of length 2 specifying the range used for color
  scaling. If `NULL`, the range of the data is used.

- scale:

  character specifying how values are computed:

  `"count"`

  :   absolute frequencies

  `"prop"`

  :   joint proportions \\P(X, Y)\\

  `"row"`

  :   row-wise proportions \\P(Y \mid X)\\

  `"col"`

  :   column-wise proportions \\P(X \mid Y)\\

- col:

  optional vector of colors. Default is a hardcoded sequential
  white-to-steelblue ramp (`rev(pal("steelblue-white", n = 100))`) -
  deliberately not theme-driven: cell values here are sequential (one
  direction, no sign change), unlike the active theme's categorical
  `palette` or diverging `twin` pair, neither of which fits a heat
  scale.

- border:

  color of tile borders. Defaults to `NA`.

- naCol:

  color used for missing values.

- box:

  controls drawing of the outer frame around the tile grid, drawn via
  [`rect()`](https://rdrr.io/r/graphics/rect.html) at the exact cell
  boundaries rather than
  [`graphics::box()`](https://rdrr.io/r/graphics/box.html) (the initial
  plot suppresses the standard box via `frame.plot = FALSE`, since cell
  bounds differ from the default plot region). `.useTheme` (default)
  resolves border color/width from `getTheme()$box`. `TRUE`/`FALSE`, or
  a named list overriding
  [`rect()`](https://rdrr.io/r/graphics/rect.html) arguments for this
  call only.

- text:

  logical; if `TRUE`, cell values are printed on top of the tiles using
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  formatting.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, or an explicit string, as
  for
  [`.withGraphicsState()`](https://andrisignorell.github.io/pharos/reference/graphics-framework.md)
  (internal).

- ...:

  further graphical parameters passed to
  [`graphics::par()`](https://rdrr.io/r/graphics/par.html) via the
  internal framework.

## Value

Invisibly returns the matrix used for plotting.

## Details

The heatmap represents values in a contingency table using color
intensity. Depending on `scale`, the plot shows either absolute counts
or different types of proportions. Rows are drawn in reading order: the
first table row appears at the top, matching the printed table and the
other bivariate plots. This plot complements association and spine plots
by focusing on overall structure rather than conditional distributions
or statistical inference.

## See also

[`plotAssoc()`](https://andrisignorell.github.io/pharos/reference/plotAssoc.md),
[`graphics::image()`](https://rdrr.io/r/graphics/image.html),
[theme](https://andrisignorell.github.io/pharos/reference/theme.md)

Other plot.bivariate:
[`plotAssoc()`](https://andrisignorell.github.io/pharos/reference/plotAssoc.md),
[`plotBag()`](https://andrisignorell.github.io/pharos/reference/plotBag.md),
[`plotBubble()`](https://andrisignorell.github.io/pharos/reference/plotBubble.md),
[`plotCor()`](https://andrisignorell.github.io/pharos/reference/plotCor.md),
[`plotDens2D()`](https://andrisignorell.github.io/pharos/reference/plotDens2D.md),
[`plotHexbin()`](https://andrisignorell.github.io/pharos/reference/plotHexbin.md),
[`plotMosaic()`](https://andrisignorell.github.io/pharos/reference/plotMosaic.md),
[`plotPyramid()`](https://andrisignorell.github.io/pharos/reference/plotPyramid.md),
[`plotXY()`](https://andrisignorell.github.io/pharos/reference/plotXY.md)

## Examples

``` r
# applicants by department and gender
tab <- margin.table(UCBAdmissions, c(3, 2))

plotHeatmap(tab,
            scale = "prop",
            text = TRUE)


# share of the genders within the departments
plotHeatmap(tab,
            scale = "row",
            text = TRUE,
            main = "Applicants by department")

```
