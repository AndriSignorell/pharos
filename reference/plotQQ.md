# QQ-Plot for Any Distribution

Create a QQ-plot for a variable of any distribution. The assumed
underlying distribution can be defined as a function of f(p), including
all required parameters. Confidence bands are provided by default.

## Usage

``` r
plotQQ(
  x,
  qFun = qnorm,
  main = NULL,
  xlab = NULL,
  ylab = NULL,
  xax = NULL,
  yax = NULL,
  datax = FALSE,
  add = FALSE,
  cex = .useTheme,
  grid = .useTheme,
  box = .useTheme,
  cband = list(conf.level = 0.95),
  qqline = TRUE,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  the data sample

- qFun:

  the quantile function of the assumed distribution. Can either be given
  as simple function name or defined as own function using the required
  arguments. Default is
  [`qnorm()`](https://rdrr.io/r/stats/Normal.html). See examples.

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then derived from the distribution, e.g.
  `"Q-Q-Plot (qnorm)"`. `""`, `NA` or `FALSE` always suppress it and
  compact the top margin; any other string is used as given.

- xlab:

  the xlab for the plot

- ylab:

  the ylab for the plot

- xax, yax:

  control the x- and the y-axis. `NULL` (default) draws the axis with
  default settings, `FALSE` suppresses it. A string is taken as the
  format of the tick labels, `yax = "%"` is short for
  `yax = list(fmt = "%")`. A named list may mix arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  (`fmt`, `digits`, `bigMark`, ...) and for
  [`graphics::axis()`](https://rdrr.io/r/graphics/axis.html) (`las`,
  `col`, `cex`, ...), e.g. `xax = list(bigMark = "'", las = 1)`.

- datax:

  logical. Should data values be on the x-axis? Default is `FALSE`.

- add:

  logical specifying if the points should be added to an already
  existing plot; defaults to `FALSE`.

- cex:

  character expansion factor for the points. `.useTheme` (default)
  resolves to `getTheme()$points$cex`.

- grid:

  controls drawing of the background grid. `.useTheme` (default) follows
  the active theme (`getTheme()$grid`). `TRUE`/`FALSE`/`NA`, or a named
  list, as for
  [`graphics::grid()`](https://rdrr.io/r/graphics/grid.html).

- box:

  controls drawing of the plot box. `.useTheme` (default) resolves to
  `getTheme()$box`. `TRUE`/`FALSE`/`NA`, or a named list, as for
  [`graphics::box()`](https://rdrr.io/r/graphics/box.html).

- cband:

  controls the confidence band. `FALSE`, `NULL`, or `NA` suppress it. A
  named list configures it; its `conf.level` element (default `0.95`)
  controls the confidence level of the pointwise
  Kolmogorov-Smirnov-based band (`conf.level` is consumed before the
  band is drawn and never forwarded as a graphical parameter). Other
  list elements (e.g. `col`, `border`) configure the band's appearance.

- qqline:

  arguments for the qqline. This will be estimated as a line through the
  25\\ procedure as [`qqline()`](https://rdrr.io/r/stats/qqnorm.html)
  does for normal distribution (instead of set it to
  `abline(a = 0, b = 1))`. The quantiles can however be overwritten by
  setting the argument `probs` to some user defined values. Also the
  method for calculating the quantiles can be defined (default is 7, see
  [`quantile()`](https://rdrr.io/r/stats/quantile.html)). The line
  defaults are set to `col = par("fg")`, `lwd = par("lwd")` and
  `lty = par("lty")`. No line will be plotted if `args.qqline` is set to
  `NA`.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or a named list
  of arguments for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md)
  (e.g. `list(text = "...", las = 2)`).

- ...:

  the dots are passed to the plot function.

## Value

No return value (invisible `NULL`), called for its side effect of
drawing the plot.

## Details

The function generates a sequence of points between 0 and 1 and
transforms those into quantiles by means of the defined assumed
distribution.

## Note

The code is inspired by the tip 10.22 "Creating other Quantile-Quantile
plots" from R Cookbook and based on R-Core code from the function
`qqline`. The calculation of confidence bands are rewritten based on an
algorithm published in the package `BoutrosLab.plotting.general`.

Based on code by Ying Wu

## References

Teetor, P. (2011) *R Cookbook*. O'Reilly, pp. 254-255.

## See also

[stats::qqnorm](https://rdrr.io/r/stats/qqnorm.html),
[stats::qqline](https://rdrr.io/r/stats/qqnorm.html),
[stats::qqplot](https://rdrr.io/r/stats/qqnorm.html),
[theme](https://andrisignorell.github.io/pharos/reference/theme.md),
[lines.loess](https://andrisignorell.github.io/pharos/reference/lines.loess.md)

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
[`plotRidge()`](https://andrisignorell.github.io/pharos/reference/plotRidge.md),
[`plotViolin()`](https://andrisignorell.github.io/pharos/reference/plotViolin.md)

## Examples

``` r

y <- rexp(100, 1/10)
plotQQ(y, function(p) qexp(p, rate=1/10))


w <- rweibull(100, shape=2)
plotQQ(w, qFun = function(p) qweibull(p, shape=4))


z <- rchisq(100, df=5)
plotQQ(z, function(p) qchisq(p, df=5),
       qqline=list(col=2, probs=c(0.1, 0.6)),
       main=expression("Q-Q plot for" ~~ {chi^2}[nu == 3]))
abline(0,1)


# 90% confidence band instead of the 95% default
plotQQ(y, function(p) qexp(p, rate=1/10), cband = list(conf.level = 0.90))

# add 5 random sets
for(i in 1:5){
  z <- rchisq(100, df=5)
  plotQQ(z, function(p) qchisq(p, df=5), add=TRUE, qqline = FALSE,
         col="grey", lty="dotted")
}

```
