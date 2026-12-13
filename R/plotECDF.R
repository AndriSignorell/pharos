
#' Empirical Cumulative Distribution Function 
#' 
#' Fast plotting of the empirical cumulative distribution function (ECDF),
#' designed to stay performant even for very large vectors (n ~ 1e6-1e7).
#' 
#' The base [plot.ecdf()]/[ecdf()] machinery becomes
#' impractically slow well below `n = 1e7`, since it tracks every single
#' jump. Beyond a few thousand points, individual jumps are visually
#' indistinguishable anyway, so `plotECDF()` caps the rendered resolution
#' at `breaks` points by default.
#'
#' Resolution is achieved via quantile subsampling, not histogram binning:
#' `breaks` evenly-spaced probability points are mapped back to their
#' corresponding quantiles ([stats::quantile()], `type = 7`).
#' Each rendered point therefore lies exactly on the true ECDF - unlike an
#' equal-width-histogram approximation, this adapts automatically to the
#' shape of the distribution (no resolution is wasted on near-empty bins in
#' a skewed or heavy-tailed distribution, nor lost in the tails).
#'
#' @name plotECDF
#' 
#' @param x numeric vector of the observations for the ECDF. Missing values
#'   are removed.
#'
#' @param formula a formula of the form `y ~ group`, one ECDF per group, or
#'   `y ~ a:b` for the cells of several grouping variables. `y ~ a + b` is
#'   not accepted, see [bedrock::resolveFormula()].
#' @param data an optional data frame containing the variables in the
#'   formula.
#' @param subset an optional expression indicating which observations to
#'   use, evaluated in `data` (`subset = len > 10`), as in [boxplot()].
#' @param na.action a function specifying how missing values are handled.
#'   Defaults to `na.omit`.
#'   
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from the expression passed as `x`. `""`, `NA` or `FALSE` always
#'   suppress it and compact the top margin; any other string is used
#'   as given.
#' @param xlab label for the x-axis. `NULL` (default) derives a label
#'   the same way as `main`.
#' @param ylab label for the y-axis. The y-axis itself always shows fixed
#'   probability labels (`.00` to `1.00`); `ylab` adds an
#'   axis title above/beside those, empty by default.
#'
#' @inheritParams plotXY
#' @param xlim numeric vector of length 2; x-axis limits. `NULL`
#'   (default) uses `range(x)`.
#'
#' @param breaks controls the rendered resolution. A single integer (default
#'   `1000`) subsamples the ECDF at that many evenly-spaced quantiles
#'   whenever `length(x)` exceeds it; for `length(x) <= breaks`,
#'   full resolution is used regardless (no data is ever thinned below its
#'   actual size). `NULL`, `FALSE`, or `Inf` force full
#'   resolution unconditionally, regardless of `length(x)`.
#' @param add logical; if `TRUE`, adds to an existing plot instead of
#'   starting a new one.
#'
#' @param col color of the step line and the min/max marker points.
#'   `.useTheme` (default) resolves to `getTheme()$twin[1]` - a
#'   single accent color, consistent with [lines.loess()] and
#'   `plotQQ()`'s confidence band.
#' @param lwd line width.
#' @param grid controls drawing of the background grid (vertical lines at
#'   default tick positions, plus a fixed set of horizontal reference
#'   lines at the probability ticks `0`/`.25`/`.5`/`.75`/`1`
#'   - the latter always grey regardless of the active theme, a
#'   deliberately distinct look, not theme-driven). `.useTheme`
#'   (default) follows the active theme's grid on/off state
#'   (`getTheme()$grid`). `TRUE`/`FALSE`/`NA`, or a
#'   named list, as for [graphics::grid()].
#' @param box controls drawing of the plot box. `.useTheme` (default)
#'   resolves to `getTheme()$box`. `TRUE`/`FALSE`/`NA`,
#'   or a named list, as for [graphics::box()].
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`,
#'   a string, or a named list of arguments for `stamp()`.
#'
#' @param legend controls the legend of the formula method, drawn with the
#'   group levels. `TRUE` (default) draws it with default settings,
#'   `FALSE`/`NULL`/`NA` suppress it, a named list is passed on to
#'   [graphics::legend()] (e.g. `list(x = "topleft")`).
#'   
#' @param \dots further graphical parameters passed to [par()] via
#'   the internal framework.
#' 
#' @return Invisibly returns `NULL`.
#' 
#' @seealso [plot.ecdf()], [plotFreqDist()],
#'   [theme]
#' 
#' @examples
#' plotECDF(faithful$eruptions)
#'
#' # large vector - automatically thinned to 1000 points, no breaks= needed
#' x <- rnorm(1e6)
#' plotECDF(x)
#'
#' # force full resolution regardless of size
#' plotECDF(x, breaks = NULL)
#'
#' # grouped ECDFs via the formula interface
#' plotECDF(Sepal.Length ~ Species, data = iris)
#'
#' # subset and the cells of two grouping variables
#' plotECDF(len ~ supp:dose, ToothGrowth, subset = dose > 0.5)
#'

#' @family plot.univariate  
#' @concept distribution-summary
#'
#'
#' @export
plotECDF <- function(x, ...) {
  UseMethod("plotECDF")
}


#' @rdname plotECDF
#' @export
plotECDF.default <- function(
    
  # DATA
  x,
  
  # LABELS
  main = NULL,
  xlab = NULL,
  ylab = "",
  
  # AXES
  xlim = NULL,
  xax  = NULL,
  yax  = NULL,
  
  # STRUCTURE
  breaks = 1000,
  add    = FALSE,
  
  # STYLE
  col  = .useTheme,
  lwd  = 2,
  grid = .useTheme,
  box  = .useTheme,
  
  # FRAMEWORK
  stamp = .useTheme,
  
  ...
) {
  
  mc   <- match.call()
  main <- .resolveTitle(main, default = deparse1(mc$x))
  
  if (is.null(xlab))
    xlab <- deparse1(mc$x)
  
  col <- .useThemeValue(col, "twin")[1]
  
  # missing values are removed: they counted in n, so the curve never
  # reached 1, and range() and quantile() failed on them
  if (!is.numeric(x))
    stop("'x' must be numeric", call. = FALSE)
  x <- x[!is.na(x)]
  if (!length(x))
    stop("'x' contains no non-missing values", call. = FALSE)
  
  n <- length(x)
  useFull <- is.null(breaks) || isFALSE(breaks) || is.infinite(breaks) || n <= breaks
  
  if (useFull) {
    xs <- sort(x)
    xp <- c(xs[1], xs)
    yp <- c(0, seq_len(n) / n)
  } else {
    p  <- seq(0, 1, length.out = breaks)
    xp <- as.numeric(stats::quantile(x, probs = p, names = FALSE, type = 7))
    yp <- p
  }
  
  
  .withGraphicsState({
    
    .applyParFromDots(..., add = add,
                      defaults = list(
                        mar = c(left = 5, top = .marTop(main))
                      ))
    
    if (!add) {
      
      plot(xp, yp,
           type = "n",
           main = main,
           xlab = xlab,
           ylab = "",
           xlim = xlim %||% range(x),
           ylim = c(0, 1),
           xaxt = "n",
           yaxt = "n",
           frame.plot = FALSE)
      
      .drawAxis(1, xax, x = x)
      
      # vertical grid via the generic mechanism (default x-tick spacing);
      # the horizontal reference lines below are drawn separately, with
      # their own fixed grey/dashed-dotted style, regardless of theme.
      .drawGrid(grid, defaults = list(ny = NA))
      
      if (!isFALSE(.resolveToggle(grid, getTheme()$grid)))
        abline(h = c(0, 0.25, 0.5, 0.75, 1), col = "grey",
               lty = c("dashed", "dotted", "dotted", "dotted", "dashed"))
      
      # quartile ticks unless the spec sets its own (yax = list(at = ...));
      # the fixed labels .00 ... 1.00 belong to the quartiles only, a
      # format in the spec (yax = "%") or own positions get fm() labels
      yspec <- .splitAxisArgs(yax)
      at    <- yspec$axis$at %||% seq(0, 1, 0.25)
      .drawAxis(2, yax, at = at,
                labels = if (length(yspec$fmt) || !is.null(yspec$axis$at))
                  .axisLabels(yax, at)
                else
                  c(".00", ".25", ".50", ".75", "1.00"),
                defaults = list(las = 1))
      
      if (nzchar(ylab)) title(ylab = ylab)
      
      .drawBox(box)
    }
    
    lines(xp, yp, type = "s", col = col, lwd = lwd)
    
    # mark min/max
    points(x = range(x), y = c(0, 1), col = col, pch = 3, cex = 2)
    
  }, stamp = if (add) FALSE else stamp, add = add)
  
  invisible(NULL)
}


#' @rdname plotECDF
#' @method plotECDF formula
#' @export
plotECDF.formula <- function(
    
  # DATA
  formula,
  data,
  subset,
  na.action = na.omit,
  
  # LABELS
  main = NULL,
  xlab = NULL,
  
  # AXES
  xlim = NULL,
  
  # STYLE
  col  = .useTheme,
  lwd  = 2,
  
  # FEATURES
  legend = TRUE,
  
  # FRAMEWORK
  stamp = .useTheme,
  
  ...
) {
  
  # formula, data and subset are forwarded unevaluated, so that 'subset' is
  # evaluated in 'data' as in boxplot(); y ~ a:b yields the cells as one
  # grouping factor, y ~ a + b is rejected
  r <- bedrock::resolveFormulaFromCall(
    allowed   = c("two-sample-independent", "n-sample-independent"),
    na.action = na.action
  )
  
  groups    <- split(r$x, r$group)
  groupLevs <- levels(r$group)
  ng        <- length(groups)
  
  main <- .resolveTitle(main, default = r$dataName)
  if (is.null(xlab)) xlab <- deparse1(formula[[2L]])
  
  if (identical(col, .useTheme))
    col <- pal(getTheme()$palette, n = ng)
  col <- rep_len(col, ng)
  
  if (is.null(xlim))
    xlim <- range(r$x, na.rm = TRUE)
  
  # one ECDF per group, the first one sets up the plot; the remaining
  # arguments (ylab, breaks, grid, box, ...) reach the default method
  # through ...
  for (i in seq_len(ng)) {
    
    plotECDF.default(
      groups[[i]],
      main = main, xlab = xlab,
      xlim = xlim,
      add = (i > 1),
      col = col[i], lwd = lwd,
      stamp = if (i == 1) stamp else FALSE,
      ...
    )
  }
  
  bedrock::callIf(
    graphics::legend,
    legend,
    defaults = .legendDefaults(list(
      x      = "bottomright",
      legend = groupLevs,
      col    = col,
      lwd    = lwd,
      bty    = "n"
    )),
    forbidden = "legend"
  )
  
  invisible(NULL)
}
