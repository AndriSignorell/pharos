# Plot Mathematical Functions

Flexible plotting of mathematical functions in Cartesian, polar, and
parametric form.

## Usage

``` r
plotFun(
  expr,
  main = NULL,
  xlab = "",
  ylab = "",
  xlim = NULL,
  ylim = NULL,
  xax = NULL,
  yax = NULL,
  from = 0,
  to = 1,
  n = 500,
  args = NULL,
  add = FALSE,
  col = .useTheme,
  lwd = 1,
  lty = 1,
  grid = .useTheme,
  stamp = .useTheme,
  ...
)
```

## Arguments

- expr:

  expression defining the function. Either a formula (`y ~ f(x)`), a
  polar formula (`r ~ f(phi)`), or a list of two formulas for parametric
  plots.

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from `expr`. `""`, `NA` or `FALSE` always
  suppress it and compact the top margin; any other string is used as
  given.

- xlab, ylab:

  labels for the axes.

- xlim, ylim:

  numeric vectors of length 2 defining axis limits. For Cartesian
  functions, `xlim` defaults to `c(from, to)` and `ylim` to the range of
  the finite function values. For polar and parametric plots, limits are
  derived from the data and drawn with `asp = 1`. If only `xlim` is
  supplied for polar/parametric plots, `ylim` mirrors it (ensures
  `asp=1` renders correctly).

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- from, to:

  numeric; lower and upper bound of the parameter domain. Default
  `from=0`, `to=1`.

- n:

  integer; number of evaluation points. Default `500`.

- args:

  named list of additional parameters fixed for the function expression
  (e.g. `list(a = 2)` for `y ~ sin(a*x)`).

- add:

  logical; if `TRUE`, adds to an existing plot without redrawing axes or
  grid. Default `FALSE`.

- col:

  color of the line. `.useTheme` (default) resolves to
  `getTheme()$twin[1]` - the primary accent color, consistent with
  [`lines.loess()`](https://andrisignorell.github.io/pharos/reference/lines.loess.md)
  and
  [`plotQQ()`](https://andrisignorell.github.io/pharos/reference/plotQQ.md).

- lwd:

  line width. Default `1`.

- lty:

  line type. Default `1`.

- grid:

  controls drawing of the background grid. `.useTheme` (default) follows
  the active theme (`getTheme()$grid`). `TRUE`/`FALSE`/`NA`, or a named
  list, as for
  [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html).

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  further graphical parameters passed to
  [`graphics::par()`](https://rdrr.io/r/graphics/par.html) via the
  internal framework.

## Value

Invisibly returns a list with components `x` and `y`, the plotted
coordinates on the grid, with `NA` where the function is not finite.

## Details

The function automatically detects the type of input:

- **Cartesian:** `y ~ f(x)`

- **Polar:** `r ~ f(phi)` or `r ~ f(theta)`

- **Parametric:** `list(x ~ f(t), y ~ g(t))`

The running variable is `x`, `phi`/`theta` or `t` (alias `z`)
respectively; other names in the expression are parameters, taken from
`args` or the environment of the formula (`pi`, a loop variable). If the
expression has no `x`, its single unbound variable runs instead. A
constant (`y ~ 1`) spans the whole grid. Points where the function is
not finite interrupt the curve; a pole between two grid points is not
detected.

Additional parameters fixed for the expression can be passed via `args`.

## See also

Other plot.distribution:
[`plotProbDist()`](https://andrisignorell.github.io/pharos/reference/plotProbDist.md),
[`shade()`](https://andrisignorell.github.io/pharos/reference/shade.md)

## Examples

``` r
# Cartesian
plotFun(y ~ x^2)


# Damped oscillation - add second curve to existing plot
plotFun(y ~ 3*exp(-x/5)*sin(4*x), from = 0, to = 10)
plotFun(y ~ 3*exp(-x/5)*sin(6*x), from = 0, to = 10, add = TRUE)


# Cardioid (polar)
plotFun(r ~ 2*(1 + cos(phi)), from = 0, to = 2*pi)


# Heart curve (parametric)
plotFun(
  list(
    x ~ 13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t),
    y ~ 16*sin(t)^3
  ),
  from = 0, to = 2*pi, lwd = 2
)


# Parameter sweep
for (a in 1:3)
  plotFun(y ~ sin(a*x), args = list(a = a),
          from = 0, to = 2*pi,
          add = (a != 1), col = a)


```
