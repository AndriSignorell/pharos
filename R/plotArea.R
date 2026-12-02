
#' Stacked Area Plot
#'
#' Draws one or several stacked area series using cumulative polygons.
#' The function accepts either a matrix of values or separate `x` and
#' `y` coordinates. Multiple series are displayed as stacked areas.
#'
#' @param x numeric vector, matrix or data frame. If `y` is missing,
#'   `x` is interpreted as a matrix of series where rows correspond to
#'   x positions and columns to individual areas.
#' @param y optional numeric vector or matrix giving the y-values. If supplied,
#'   `x` is interpreted as the x-coordinates.
#' @param prop logical indicating whether rows should be converted to
#'   proportions so that stacked areas sum to one.
#' @param col fill colours used for the areas.
#' @param border controls the line along the upper edge of each area.
#'   `TRUE` (default) draws a thin line in a darker shade of the area's
#'   fill, which keeps neighbouring bands of similar colour apart.
#'   `FALSE`, `NULL` or `NA` draw none. A named list is passed to
#'   [graphics::lines()] (`col`, `lwd`, `lty`); `col` may be a vector,
#'   recycled over the areas, e.g. `list(col = "white", lwd = 1.5)`.
#' @param xlab label for the x-axis.
#' @param ylab label for the y-axis.
#' @param xlim limits for the x-axis.
#' @param ylim limits for the y-axis.
#' @param xax,yax control the x- and the y-axis. `NULL` (default) draws
#'   the axis with default settings, `FALSE` suppresses it. A string is
#'   taken as the format of the tick labels, `yax = "%"` is short for
#'   `yax = list(fmt = "%")`. A named list may mix arguments for [fm()]
#'   (`fmt`, `digits`, `bigMark`, ...) and for [graphics::axis()]
#'   (`las`, `col`, `cex`, ...), e.g. `yax = list(fmt = "%", digits = 0)`.
#'   See Details for a date axis and for row names.
#' @param legend logical or list controlling the legend. If `TRUE`, a legend
#'   is drawn using the column names of the data. If a list is supplied, its
#'   elements are passed to the internal legend drawing routine.
#' @param main main title of the plot.
#' @param grid controls the background grid. `.useTheme` (default) follows
#'   the active theme (`getTheme()$grid`), `TRUE` draws it, `FALSE`, `NULL`
#'   or `NA` suppress it, and a named list is passed to [graphics::grid()].
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' @param ... additional graphical parameters passed to [graphics::par()]
#'   via `.applyParFromDots()` and to the plotting functions.
#'
#' @details
#' If `y` is missing, `x` is interpreted as a matrix and each column
#' is drawn as a separate stacked area.
#'
#' The cumulative sums are calculated row-wise and displayed as polygons stacked
#' on top of each other.
#'
#' If `prop = TRUE`, each row is converted to proportions before plotting,
#' so the stacked areas sum to one.
#'
#' Row names are used as x-axis labels when available and `y` is omitted.
#' They are category names, so the format arguments in `xax` do not apply
#' to them, its `axis()` arguments do.
#'
#' If `x` is a `Date` or `POSIXct` vector, the x-axis ticks fall on
#' calendar boundaries (years, months, days, ...) and the date patterns of
#' [fm()] can be used to label them, e.g. `xax = "yyyy"`.
#'
#' @return Invisibly returns a list containing:
#' \itemize{
#' \item `x` the x-values used for plotting,
#' \item `y` the original y-values,
#' \item `cumulative` the cumulative values used to construct the areas,
#' \item `legend` the legend specification if drawn.
#' }
#'
#' @examples
#' plotArea(VADeaths)
#'
#' # white separators instead of the darker edges
#' plotArea(VADeaths, border = list(col = "white", lwd = 1.5))
#'
#' plotArea(
#'   WorldPhones,
#'   col = pal("helsana")
#' )
#'
#' plotArea(
#'   WorldPhones,
#'   prop = TRUE,
#'   col = rainbow(ncol(WorldPhones)),
#'   yax = list(fmt = "%", digits = 0)
#' )
#'
#' x <- 1:20
#' y <- cbind(
#'   A = runif(20, 1, 5),
#'   B = runif(20, 1, 3),
#'   C = runif(20, 1, 4)
#' )
#'
#' plotArea(x, y)
#'



#' @family plot.univariate  
#' @concept line-chart
#'
#'
#' @export
plotArea <- function(
    # DATA
    x,
    y,

    # LABELS
    main = NULL,
    xlab = "",
    ylab = "",

    # AXES
    xlim = NULL,
    ylim = NULL,
    xax  = NULL,
    yax  = NULL,

    # STRUCTURE
    prop = FALSE,

    # STYLE
    col    = NULL,
    border = TRUE,
    grid   = .useTheme,

    # FEATURES
    legend = TRUE,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {
  
  y.missing <- missing(y)
  
  if (is.null(col))
    col <- pal("helsana")
  
  # NULL, "", NA and FALSE all mean "no title"; resolved first, because
  # .marTop() reads NULL as a title present
  main <- .resolveTitle(main)
  
  .withGraphicsState({
    
    if (y.missing) {
      
      z <- as.matrix(x)
      
      x <- seq_len(nrow(z))
      y <- z
      
    } else {
      
      z <- as.matrix(y)
      
    }
    
    y <- as.matrix(y)
    
    if (prop)
      y <- prop.table(y, 1)
    
    col <- rep_len(col, ncol(y))
    
    cumulative <- t(
      rbind(
        0,
        apply(y, 1, cumsum)
      )
    )
    
    if (is.null(xlim))
      xlim <- range(x, finite = TRUE)
    
    if (is.null(ylim))
      ylim <- if (prop)
        c(0, 1)
    else
      range(pretty(cumulative), finite = TRUE)
    
    add.legend <- !isFALSE(legend) && !isNA(legend)

    labs <- colnames(z)
    
    if (is.null(labs))
      labs <- paste("Series", seq_len(ncol(z)))
    
    rmar <- if(add.legend)
      max(
        2.1,
        .marginLines(
          labs,
          side = 4,
          pad = 3
        )
      )
    else
      2.1
    
    .applyParFromDots(
      ...,
      defaults = list(
        mar = c(
          left  = 5,
          top   = .marTop(main),
          right = rmar
        ),
        fg = "grey30"
      )
    )
    
    add <- bedrock::getDotsArg(list(...), "add", FALSE)
    
    if (!add) {
      
      plot(
        NA,
        xlim = xlim,
        ylim = ylim,
        xaxt = "n",
        yaxt = "n",
        xlab = xlab,
        ylab = ylab,
        main = main,
        ...
      )
      
      if (!is.null(rownames(z)) && y.missing)
        .drawAxis(1, xax, at = seq_len(nrow(z)), labels = rownames(z))
      else
        .drawAxis(1, xax, x = x)
      
      .drawAxis(2, yax, defaults = list(las = 1))
      
    }
    
    xx <- c(x, rev(x))
    
    for (i in seq_len(ncol(cumulative) - 1)) {
      
      polygon(
        x = xx,
        y = c(
          cumulative[, i + 1],
          rev(cumulative[, i])
        ),
        col = col[i],
        border = NA
      )
      
    }
    
    # grid on top of polygons
    
    .drawGrid(
      grid,
      defaults = list(
        nx  = NA,
        ny  = NULL,
        col = "grey85",
        lty = 1,
        lwd = 1
      )
    )
    
    # upper edge of each band, on top of the grid; by default a darker
    # shade of its fill
    if (!isFALSE(border) && !is.null(border) && !isNA(border)) {
      
      bd <- modifyList(
        list(col = darken(col, 0.25), lwd = 1, lty = 1),
        if (is.list(border)) border else list()
      )
      bdCol <- rep_len(bd$col, ncol(y))
      
      for (i in seq_len(ncol(y)))
        do.call(lines, c(list(x = x, y = cumulative[, i + 1]),
                         modifyList(bd, list(col = bdCol[i]))))
    }
    
    if (add.legend) {
      
      par(xpd = NA)
      
      bedrock::callIf(
        textLegend,
        legend,
        defaults = list(
          y      = cumsum(midx(y[nrow(y), ], inclZero = TRUE)),
          labels = labs,
          col    = col,
          lwd    = 3
        ),
        forbidden = "y"
      )
      
    }
    
  }, stamp = stamp)
  
  invisible(
    list(
      x = x,
      y = y,
      cumulative = cumulative,
      legend = if (add.legend) legend else NULL
    )
  )
  
}

