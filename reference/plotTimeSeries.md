# Combined Plot of a Time Series and Its ACF and PACF

Combined plot of a time Series and its autocorrelation and partial
autocorrelation

## Usage

``` r
plotTimeSeries(
  x,
  main = NULL,
  ylab = NULL,
  maxLag = 10 * log10(length(x)),
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  univariate time series. Missing values are allowed; the
  autocorrelations are then based on the complete pairs, see
  [`stats::acf()`](https://rdrr.io/r/stats/acf.html).

- main:

  an overall title for the plot

- ylab:

  a title for the y axis: see
  [`title()`](https://rdrr.io/r/graphics/title.html).

- maxLag:

  integer. Defines the number of lags to be displayed. The default is 10
  \* log10(length(series)).

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  the dots are passed to the plot command.

## Value

`x`, invisibly. Called for its side effect of drawing the plot.

## Details

plotTimeSeries plots a combination of the time series and its
autocorrelation and partial autocorrelation.

## Note

Rewritten based on ideas of M.Huerzeler

## See also

[`ts()`](https://rdrr.io/r/stats/ts.html)

Other plot.special:
[`plotBinaryTree()`](https://andrisignorell.github.io/pharos/reference/binaryTree.md),
[`plotCirc()`](https://andrisignorell.github.io/pharos/reference/plotCirc.md),
[`plotLift()`](https://andrisignorell.github.io/pharos/reference/plotLift.md),
[`plotMiss()`](https://andrisignorell.github.io/pharos/reference/plotMiss.md),
[`plotPolar()`](https://andrisignorell.github.io/pharos/reference/plotPolar.md),
[`plotPropCI()`](https://andrisignorell.github.io/pharos/reference/plotPropCI.md),
[`plotSankey()`](https://andrisignorell.github.io/pharos/reference/plotSankey.md),
[`plotTernary()`](https://andrisignorell.github.io/pharos/reference/plotTernary.md),
[`plotTreemap()`](https://andrisignorell.github.io/pharos/reference/plotTreemap.md),
[`plotWeb()`](https://andrisignorell.github.io/pharos/reference/plotWeb.md)

## Examples

``` r

plotTimeSeries(AirPassengers)
```
