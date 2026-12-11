# Changelog

## pharos (development version)

### Breaking changes

- The plot functions that now take `xax`/`yax` draw their axes
  themselves. Passing `xaxt` or `yaxt` through `...` therefore fails
  with “formal argument matched by multiple actual arguments”; use
  `xax = FALSE` or `yax = FALSE` instead. In
  [`plotLines()`](../reference/plotLines.md), `yax` was previously
  passed on as `yaxt`; `yax = "n"` is now read as a label format.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) for
  `Desc.table` and `Desc.qn` objects loses the argument `verbose`, which
  never had an effect.

### New features

- [`fm()`](../reference/fm.md) gains `sigDigits`, the number of
  significant digits as an alternative to the fixed `digits`: every
  value is rounded to that many significant digits and keeps its
  trailing zeros (`fm(c(0.012345, 1, 32363), sigDigits = 2)` gives
  `"0.012"`, `"1.0"`, `"32000"`). It works for plain numbers,
  `fmt = "%"` and `fmt = "e"`, in all methods of
  [`fm()`](../reference/fm.md) and in
  [`style()`](../reference/style.md); it cannot be combined with
  `digits`. In a call with a Style, `digits` replaces the Style’s
  `sigDigits` and vice versa. The argument comes last, before `...`, so
  that positional calls of [`fm()`](../reference/fm.md) keep their
  meaning.

- `fmCI(sigDigits = )` rounds the estimate and its bounds to one decimal
  position, set by the estimate: `fmCI(c(15.7, 3.2, 72), sigDigits = 2)`
  gives `"16 [3, 72]"`.

- Axis specification `xax`/`yax` throughout:
  [`plotLines()`](../reference/plotLines.md),
  [`plotArea()`](../reference/plotArea.md),
  [`plotXY()`](../reference/plotXY.md),
  [`plotBox()`](../reference/plotBox.md),
  [`plotViolin()`](../reference/plotViolin.md),
  [`plotDensBox()`](../reference/plotDensBox.md),
  [`plotECDF()`](../reference/plotECDF.md),
  [`plotLift()`](../reference/plotLift.md),
  [`plotMiss()`](../reference/plotMiss.md),
  [`plotRidge()`](../reference/plotRidge.md),
  [`plotFacet()`](../reference/plotFacet.md),
  [`plot.BlandAltman()`](../reference/plot.BlandAltman.md),
  [`plot.Lc()`](../reference/plot.lc.md),
  [`plotBag()`](../reference/plotBag.md),
  [`plotBubble()`](../reference/plotBubble.md),
  [`plotDens()`](../reference/plotDens.md),
  [`plotFun()`](../reference/plotFun.md),
  [`plotHexbin()`](../reference/plotHexbin.md) and
  [`plotQQ()`](../reference/plotQQ.md), in line with
  [`plotBar()`](../reference/plotBar.md),
  [`plotDot()`](../reference/plotDot.md) and
  [`plotPyramid()`](../reference/plotPyramid.md). `NULL` draws the
  default axis, `FALSE` suppresses it, a string is a label format
  (`yax = "%"`), and a list may mix arguments for
  [`fm()`](../reference/fm.md) and
  [`axis()`](https://rdrr.io/r/graphics/axis.html)
  (`yax = list(fmt = "%", digits = 0, las = 1)`). An `at` in the list
  sets the tick positions.

- Date axes: for a `Date` or `POSIXct` x, ticks fall on calendar
  boundaries and can be labelled with the date patterns of
  [`fm()`](../reference/fm.md) (`xax = "yyyy"`).

- [`outDir()`](../reference/outDir.md) returns the output directory set
  by the option `pharos.outDir`, or a path within it, e.g.
  `exportPlot(file = outDir("Figure 1"))`. Absolute paths, `..`
  components and missing subdirectories are rejected.

### Bug fixes

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of a
  one-dimensional `Desc.table` failed with “‘length.out’ must be a
  finite number”; it now draws
  [`plotCatDist()`](../reference/plotCatDist.md).
- [`plotCatDist()`](../reference/plotCatDist.md) drew its grid lines off
  the axis ticks and warned that “panel.first” is not a graphical
  parameter.
- Default axis limits no longer use
  [`pretty()`](https://rdrr.io/r/base/pretty.html), which switched to a
  coarser step and added an empty band on either side: x-axis of
  [`plotLines()`](../reference/plotLines.md) and
  [`plotArea()`](../reference/plotArea.md) from 9 points on, and
  [`plotHexbin()`](../reference/plotHexbin.md).
  [`plotFreqDist()`](../reference/plotFreqDist.md) takes its limits from
  the histogram breaks.
- [`plotBubble()`](../reference/plotBubble.md) computes its default
  limits from the data and the bubble radii, so bubbles at the edges are
  no longer clipped.
- An axis specification with unknown or abbreviated names
  (`list(d = 0)`) now warns instead of silently ignoring them; the
  [`plotBar()`](../reference/plotBar.md) example used such abbreviations
  and is corrected.
- Low-level additions after a plot
  ([`axis()`](https://rdrr.io/r/graphics/axis.html),
  [`points()`](https://rdrr.io/r/graphics/points.html),
  [`text()`](https://rdrr.io/r/graphics/text.html),
  [`legend()`](https://rdrr.io/r/graphics/legend.html), …) were shifted,
  as the plot region was reset on exit while the user coordinates
  stayed. The region now stays as drawn and is undone when the next plot
  starts, unless the margins have been changed in between.

## pharos 0.1.2

### New features

- Graphics layer of the DescToolsX package suite, built on base
  graphics: distribution and density displays, bivariate and categorical
  plots, diagnostic and model evaluation panels.
- A theme system ([`getTheme()`](../reference/theme.md),
  [`setTheme()`](../reference/theme.md),
  [`resetTheme()`](../reference/theme.md),
  [`style()`](../reference/style.md)) resolves colours, symbols and
  layout centrally, so the appearance of a whole analysis is set once
  rather than at every call.
- [`plotFacet()`](../reference/plotFacet.md) arranges panels from a
  user-supplied panel function and is the mechanism the other packages
  of the suite draw their multi-panel diagnostics with.
- Supporting toolkits for colour conversion and palettes, plot geometry,
  number and string formatting, and HTML output.
- Performance-critical routines are implemented in C++ via Rcpp.

### Acknowledgements

Parts of the code and documentation were reviewed with the help of large
language models (OpenAI Codex, Anthropic Claude). Every suggestion was
assessed, edited and verified by the maintainer, who remains solely
responsible for the content of this package.
