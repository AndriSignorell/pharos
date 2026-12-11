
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
  gives `"16 [3, 72]"`.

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
