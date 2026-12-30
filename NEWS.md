
# pharos (development version)

## Breaking changes

- The plot functions that now take `xax`/`yax` draw their axes
  themselves. Passing `xaxt` or `yaxt` through `...` therefore fails with
  "formal argument matched by multiple actual arguments"; use
  `xax = FALSE` or `yax = FALSE` instead. In `plotLines()`, `yax` was
  previously passed on as `yaxt`; `yax = "n"` is now read as a label
  format.
- `plot()` for `Desc.table` and `Desc.qn` objects loses the argument
  `verbose`, which never had an effect.

## New features

- `fm()` gains `sigDigits`, the number of significant digits as an
  alternative to the fixed `digits`: every value is rounded to that many
  significant digits and keeps its trailing zeros
  (`fm(c(0.012345, 1, 32363), sigDigits = 2)` gives `"0.012"`, `"1.0"`,
  `"32000"`). It works for plain numbers, `fmt = "%"` and `fmt = "e"`,
  in all methods of `fm()` and in `style()`; it cannot be combined with
  `digits`. In a call with a Style, `digits` replaces the Style's
  `sigDigits` and vice versa. The argument comes last, before `...`, so
  that positional calls of `fm()` keep their meaning.
- `fmCI(sigDigits = )` rounds the estimate and its bounds to one decimal
  position, set by the estimate: `fmCI(c(15.7, 3.2, 72), sigDigits = 2)`
  gives `"16 [3, 72]"`. The position is counted on the
  percentage scale with `fmt = "%"` (`"16% [12%, 20%]"`), and in scientific
  notation each mantissa gets the decimals that reach it
  (`"1.6e+08 [1.2e+08, 2.0e+08]"`). Whether a value is shown in scientific
  notation is decided for each value, as in `fm()`
  (`fmCI(c(950, 820, 1230), sigDigits = 2, sci = 3)` gives
  `"950 [820, 1.23e+03]"`). A Style in `fmt` (`style(fmt = "%")`, also with
  its own `sigDigits`) is treated like the direct arguments.

- `Units`, the conversion factors used by `convUnit()`, is exported and
  documented alongside `Prefix`, so that the available units can be looked up
  and extended (`convUnit(..., units = )`).
- Axis specification `xax`/`yax` throughout: `plotLines()`, `plotArea()`,
  `plotXY()`, `plotBox()`, `plotViolin()`, `plotDensBox()`, `plotECDF()`,
  `plotLift()`, `plotMiss()`, `plotRidge()`, `plotFacet()`,
  `plot.BlandAltman()`, `plot.Lc()`, `plotBag()`, `plotBubble()`,
  `plotDens()`, `plotFun()`, `plotHexbin()` and `plotQQ()`, in line with
  `plotBar()`, `plotDot()` and `plotPyramid()`. `NULL` draws the default
  axis, `FALSE` suppresses it, a string is a label format
  (`yax = "%"`), and a list may mix arguments for `fm()` and `axis()`
  (`yax = list(fmt = "%", digits = 0, las = 1)`). An `at` in the list
  sets the tick positions.
- Date axes: for a `Date` or `POSIXct` x, ticks fall on calendar
  boundaries and can be labelled with the date patterns of `fm()`
  (`xax = "yyyy"`).
- `outDir()` returns the output directory set by the option
  `pharos.outDir`, or a path within it, e.g.
  `exportPlot(file = outDir("Figure 1"))`. Absolute paths, `..`
  components and missing subdirectories are rejected.

## Bug fixes

- `plotFreqDist()` without the histogram left the lower part of the figure
  empty and cut off the ECDF, as the layout kept a row for the suppressed
  panel. The panels drawn now share the whole height, and `heights` refers to
  them. Suppressing all panels is an error.
- `convUnit()` never returned for energy units (`convUnit(1, "Wh", "J")`),
  as the path search did not stop once all reachable units were visited, and
  rejected prefixed derived units (`"kN"`, `"kJ"`, `"hPa"`, `"MW"`) as not
  dimensionally compatible.
- Several factors used by `convUnit()` were wrong or rounded: the yard is
  0.9144 m (was 0.914), the ton of oil equivalent 41.868 GJ as defined by the
  IEA (was 35 GJ), and the remaining ones now carry their exact definitions.
  Conversions among non-reference units are calculated from these, so 1 yd is
  exactly 3 ft and 1 gal exactly 128 fl oz.
- `plot()` of a one-dimensional `Desc.table` failed with "'length.out' must
  be a finite number"; it now draws `plotCatDist()`.
- `plotCatDist()` drew its grid lines off the axis ticks and warned that
  "panel.first" is not a graphical parameter.
- Default axis limits no longer use `pretty()`, which switched to a
  coarser step and added an empty band on either side: x-axis of
  `plotLines()` and `plotArea()` from 9 points on, and `plotHexbin()`.
  `plotFreqDist()` takes its limits from the histogram breaks.
- `plotBubble()` computes its default limits from the data and the
  bubble radii, so bubbles at the edges are no longer clipped.
- An axis specification with unknown or abbreviated names
  (`list(d = 0)`) now warns instead of silently ignoring them; the
  `plotBar()` example used such abbreviations and is corrected.
- Low-level additions after a plot (`axis()`, `points()`, `text()`,
  `legend()`, ...) were shifted, as the plot region was reset on exit while
  the user coordinates stayed. The region now stays as drawn and is undone
  when the next plot starts, unless the margins have been changed in between.
- `lines.lm()` drew the fit of `y ~ x - 1` one unit to the left, as the
  whole right-hand side was evaluated as the abscissa; `y ~ stats::poly(x, 2)`
  gave three x values for six predictions. The abscissa now comes from the
  model terms.
- `plotQQ(datax = TRUE)` swapped only the points: band and reference line
  were computed from the theoretical quantiles as sample, and the axis titles
  stayed. Fit and band are now computed once and only the drawing swaps.
- `plotTimeSeries()` ignored `maxLag` and labelled lag k at lag k - 1; `...`
  now reaches the series plot as documented.
- `fm(fmt = "p")` and `"p*"` rounded `pThreshold` and could print a false
  inequality (`< 1.2e-04` for `p = 1.232e-4` with threshold `1.234e-4`,
  `< 0.007142857` for a Bonferroni threshold of `0.05/7`). The threshold is
  now shown exactly up to 7 significant digits and rounded up beyond,
  independent of `getOption("digits")`. `zeroForm` replaces exact zeros
  only, no longer values such as `1e-12`.
- `fm()` printed `"inf."` for finite extremes in fixed notation
  (`fm(1e308, sci = 400, digits = 2)`).
- `plotFreqDist(hist = list(freq = TRUE))` cut off all bars at the height of
  the density. Counts are now supported; density and fitted curve are scaled
  to match, and left out with a warning for unequal class widths.
- `plotBox()` computed the overall mean and the value axis from all values,
  including those without a group; the vector method now uses the same cases
  as the formula method. Unequal lengths of `x` and `groups` are an error.
- With `add = TRUE`, `plotECDF()`, `plotDens()`, `plotQQ()`, `plotFun()`,
  `plotBubble()`, `plotRidge()`, `plotViolin()`, `plotTernary()`,
  `plotPolar()` and `plotLines()` changed the margins of the existing plot,
  so that the additions were shifted. They now leave its geometry alone
  and are not stamped. `plotLines(add = TRUE)` failed altogether.
- A failed multi-panel plot (`plotFreqDist()`, `plotCatDist()`,
  `plotDensBox()`) left its split page behind. The pending margin restore
  is kept per graphics device and no longer carries margins from one device
  to another, nor to a device reopened under the same number.
- Reversed date axes (`xlim = rev(range(d))`) lost all calendar ticks.
- `plotECDF(yax = list(at = ...))` ignored the given positions.
- `plotCor()`, `plotWeb()` and `plotMiss(cluster = TRUE)` returned `NULL`
  instead of the documented values; `plotMiss(cluster = TRUE)` failed for a
  single variable.
- `plotBar(connLines = TRUE)` started the connecting lines at the edges of
  bars of width 1 whatever `width` was, and failed for a one-row matrix.
  `plotBar(axes = FALSE)` failed with "matched by multiple actual arguments".
- `plotFun()` took the first variable of the expression as the running
  variable (`pi` in `y ~ sin(2*pi*x)`), mirrored the x-limits to the y-axis
  of Cartesian functions (`y ~ 100 + x` was out of view), joined the points
  on both sides of a pole and failed for a constant parametric coordinate.
  Non-finite values now interrupt the curve and are returned as `NA`.

  
# pharos 0.1.2

## New features

- Graphics layer of the DescToolsX package suite, built on base
  graphics: distribution and density displays, bivariate and categorical
  plots, diagnostic and model evaluation panels.
- A theme system (`getTheme()`, `setTheme()`, `resetTheme()`, `style()`)
  resolves colours, symbols and layout centrally, so the appearance of a
  whole analysis is set once rather than at every call.
- `plotFacet()` arranges panels from a user-supplied panel function and
  is the mechanism the other packages of the suite draw their multi-panel
  diagnostics with.
- Supporting toolkits for colour conversion and palettes, plot geometry,
  number and string formatting, and HTML output.
- Performance-critical routines are implemented in C++ via Rcpp.

## Acknowledgements

Parts of the code and documentation were reviewed with the help of large
language models (OpenAI Codex, Anthropic Claude). Every suggestion was
assessed, edited and verified by the maintainer, who remains solely
responsible for the content of this package.
