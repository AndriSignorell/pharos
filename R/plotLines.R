
#' Line Plot for Multiple Series
#'
#' Draws one or several line series using [graphics::matplot()].
#' The function accepts either a matrix of values or separate `x` and
#' `y` coordinates and supports optional point symbols, grid lines,
#' and an automatically positioned legend.
#'
#' @param x numeric vector, matrix or data frame. If `y` is missing,
#'   `x` is interpreted as a matrix of series where rows correspond to
#'   x positions and columns to individual lines.
#' @param y optional numeric vector or matrix giving the y-values. If supplied,
#'   `x` is interpreted as the x-coordinates.
#' @param formula a formula `y ~ x`. Several series are given as
#'   `y1 + y2 ~ x` or `cbind(y1, y2) ~ x`; the left-hand side terms
#'   become the legend labels.
#' @param data a data frame (or list) in which the variables of `formula`
#'   are evaluated.
#' @param subset an optional expression selecting the rows of `data`.
#' @param na.action a function handling `NA`s. Defaults to
#'   [stats::na.pass()], so that missing values leave gaps in the lines.
#'
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from the input. `""`, `NA` or `FALSE` always
#'   suppress it and compact the top margin; any other string is used
#'   as given.
#' @param xlab,ylab labels for the axes.
#'
#' @param xlim,ylim limits for the axes.
#'
#' @param lty line type(s).
#' @param lwd line width(s).
#' @param xax,yax control the x- and the y-axis. `NULL` (default) draws
#'   the axis with default settings, `FALSE` suppresses it. A string is
#'   taken as the format of the tick labels, `yax = "%"` is short for
#'   `yax = list(fmt = "%")`. A named list may mix arguments for [fm()]
#'   (`fmt`, `digits`, `bigMark`, ...) and for [graphics::axis()]
#'   (`las`, `col`, `cex`, ...), e.g. `yax = list(fmt = "%", digits = 0)`.
#'   See Details for a date axis and for row names.
#'
#' @param col colours for the lines. `.useTheme` (default) resolves to
#'   `pal(getTheme()$palette)`, the active theme's qualitative palette.
#' @param points controls drawing of points on the lines. `FALSE`
#'   (default) suppresses points; `TRUE` draws with theme defaults
#'   (`getTheme()$points`); a named list overrides individual elements
#'   (`pch`, `col`, `bg`, `cex`).
#' @param grid controls drawing of the background grid. `.useTheme`
#'   (default) follows the active theme (`getTheme()$grid`).
#'   `TRUE`/`FALSE`/`NA`, or a named list, as for
#'   [graphics::grid()].
#' @param legend controls the legend. `TRUE` (default) draws an
#'   inline legend via `textLegend` at the last value of each series.
#'   `FALSE`/`NA` suppresses it. A list overrides legend arguments.
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`,
#'   a string, or a named list for [stamp()].
#' @param ... additional graphical parameters passed to [graphics::par()]
#'   via `.applyParFromDots()` and to the plotting functions.
#'
#' @details
#' If `y` is missing, `x` is interpreted as a matrix and each column
#' is drawn as a separate line. Row names are used for the x-axis labels if
#' available; they are category names, so the format arguments in `xax`
#' do not apply to them, its `axis()` arguments do. The legend labels
#' default to the column names of the data.
#'
#' If `x` is a `Date` or `POSIXct` vector, the x-axis ticks fall on
#' calendar boundaries (years, months, days, ...) and the date patterns of
#' [fm()] can be used to label them, e.g. `xax = "yyyy"` or
#' `xax = list(fmt = "MMM yy")`.
#'
#' @return Invisibly returns a list containing:
#' \itemize{
#'   \item `x` the x-values used for plotting,
#'   \item `y` the y-values (if supplied),
#'   \item `legend` the legend specification if drawn.
#' }
#'
#' @examples
#' m <- matrix(c(3,4,5,1,5,4,2,6,2), nrow = 3,
#'             dimnames = list(
#'               dose = c("A","B","C"),
#'               age  = c("2000","2001","2002")
#'             ))
#'
#' plotLines(m, lwd = 2, main = "Dose ~ Age")
#'
#' # with points
#' plotLines(m, points = TRUE)
#'
#' # custom legend
#' plotLines(m, legend = list(cex = 0.8))
#'
#' # formatted axes: shares in percent over a date axis
#' d <- seq(as.Date("2011-01-01"), by = "year", length.out = 9)
#' s <- prop.table(matrix(runif(27, 1, 5), ncol = 3,
#'                        dimnames = list(NULL, c("A", "B", "C"))), 1)
#' plotLines(d, s, yax = list(fmt = "%", digits = 0), xax = "yyyy")
#'
#' # formula interface
#' df <- data.frame(year = 2014:2025, a = cumsum(runif(12)), b = cumsum(runif(12)))
#' plotLines(a ~ year, df)
#' plotLines(a + b ~ year, df, subset = year >= 2018)
#'

#' @family plot.univariate  
#' @concept line-chart  
#' @concept time-series
#'
#'
#' @export
plotLines <- function(x, ...) UseMethod("plotLines")


#' @rdname plotLines
#' @export
plotLines.default <- function(x, y,
                      
                      # LABELS
                      main = NULL,
                      xlab = "",
                      ylab = "",
                      
                      # AXES
                      xlim = NULL,
                      ylim = NULL,
                      xax = NULL,
                      yax = NULL,
                      
                      # STRUCTURE
                      lty = 1,
                      lwd = 2,
                      
                      # STYLE
                      col    = .useTheme,
                      points = FALSE,
                      grid   = .useTheme,
                      
                      # FEATURES
                      legend = TRUE,
                      
                      # FRAMEWORK
                      stamp = .useTheme,
                      
                      ...) {
  
  if (identical(col, .useTheme))
    col <- pal(getTheme()$palette)
  
  y.missing <- missing(y)
  mc        <- match.call()
  
  # 'add' in ... draws into an existing plot: the plot region stays, and
  # the flag is consumed here, so that the line layer does not get it twice
  lineDots <- list(...)
  add      <- isTRUE(lineDots$add)
  lineDots$add <- NULL

  .withGraphicsState({
    
    if (y.missing) {
      z      <- as.matrix(x)
      x.used <- seq_len(nrow(z))
    } else {
      z      <- as.matrix(y)
      x.used <- x
    }
    
    # 'default' is a promise: deparsed only if the title is actually derived
    main <- .resolveTitle(main, default = if (y.missing)
      deparse1(mc$x)
    else
      paste(deparse1(mc$y), "~", deparse1(mc$x)))
    
    if (is.null(xlim))
      xlim <- range(x.used, finite = TRUE)
    
    if (is.null(ylim))
      ylim <- range(z, finite = TRUE)
    
    add.legend <- !isFALSE(legend) && !bedrock::isNA(legend)
    
    labs <- colnames(z) %||% paste("Series", seq_len(ncol(z)))
    
    rmar <- if (add.legend)
      max(2.1, .marginLines(labs, side = 4, pad = 3))
    else
      2.1
    
    do.call(.applyParFromDots, c(lineDots, list(
      add = add,
      defaults = list(
        mar = c(left = 5, top = .marTop(main), right = rmar),
        fg  = "grey30"
      )
    )))
    
    if (!add) {
      
      matplot(
        x, y,
        type = "n",
        xlim = xlim,
        ylim = ylim,
        xaxt = "n",
        yaxt = "n",
        main = main,
        xlab = xlab,
        ylab = ylab,
        ...
      )
      
      if (!is.null(rownames(z)) && y.missing)
        .drawAxis(1, xax, at = seq_len(nrow(z)), labels = rownames(z))
      else
        .drawAxis(1, xax, x = x.used)
      
      .drawAxis(2, yax, defaults = list(las = 1))
      
      .drawGrid(grid)
    }
    
    do.call(matplot, c(
      if (y.missing) list(x) else list(x, y),
      list(
      type = "l",
      col  = col,
      lty  = lty,
      lwd  = lwd,
      xaxt = "n",
      yaxt = "n",
      add  = TRUE),
      lineDots
    ))
    
    if (!isFALSE(points) && !is.null(points) && !bedrock::isNA(points)) {
      
      pt <- if (identical(points, .useTheme) || isTRUE(points)) {
        getTheme()$points
      } else {
        .modifyListSafe(getTheme()$points, points)
      }
      
      pch.args <- list(
        x    = x,
        type = "p",
        pch  = pt$pch,
        col  = pt$col,
        bg   = pt$bg,
        cex  = pt$cex,
        xaxt = "n",
        yaxt = "n",
        add  = TRUE
      )
      
      if (!y.missing)
        pch.args$y <- y
      
      do.call(matplot, pch.args)
    }
    
    if (add.legend) {
      
      par(xpd = NA)
      
      last <- t(tail(apply(as.matrix(z), 2, locf), 1))
      last <- setNames(as.vector(last), rownames(last))
      
      bedrock::callIf(
        textLegend,
        legend,
        defaults = list(
          y   = last,
          col = col,
          lty = lty,
          lwd = lwd
        )
      )
    }
    
  }, stamp = if (add) FALSE else stamp, add = add)
  
  invisible(list(
    x      = x,
    y      = if (!y.missing) y else NULL,
    legend = if (add.legend) legend else NULL
  ))
}


#' @rdname plotLines
#' @export
plotLines.formula <- function(formula, data = parent.frame(), subset,
                              na.action, main = NULL, ...) {

  if (length(formula) != 3L)
    stop("'formula' needs a left-hand side, e.g. y ~ x or y1 + y2 ~ x",
         call. = FALSE)

  # y1 + y2 ~ x  ->  cbind(y1 = y1, y2 = y2) ~ x; cbind() terms keep
  # their own column names
  lhs  <- .lhsTerms(formula[[2L]])
  isCb <- vapply(lhs, function(e)
    is.call(e) && identical(e[[1L]], as.name("cbind")), logical(1))
  names(lhs) <- ifelse(isCb, "", vapply(lhs, deparse1, character(1)))

  f <- formula
  f[[2L]] <- as.call(c(as.name("cbind"), lhs))

  mf <- match.call(expand.dots = FALSE)
  mf <- mf[c(1L, match(c("formula", "data", "subset", "na.action"),
                       names(mf), 0L))]
  mf$formula <- f
  if (missing(na.action))
    mf$na.action <- quote(stats::na.pass)
  mf[[1L]] <- quote(stats::model.frame)
  mf <- eval(mf, parent.frame())

  if (ncol(mf) != 2L)
    stop("the right-hand side of 'formula' must be a single variable",
         call. = FALSE)

  plotLines.default(
    x    = mf[[2L]],
    y    = stats::model.response(mf),
    main = .resolveTitle(main, default = deparse1(formula)),
    ...
  )
}


# Split the left-hand side of a formula at '+' into its terms.
.lhsTerms <- function(e) {
  if (is.call(e) && identical(e[[1L]], as.name("+")) && length(e) == 3L)
    c(.lhsTerms(e[[2L]]), .lhsTerms(e[[3L]]))
  else
    list(e)
}

