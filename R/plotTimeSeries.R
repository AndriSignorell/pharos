
#' Combined Plot of a Time Series and Its ACF and PACF 
#' 
#' Combined plot of a time Series and its autocorrelation and partial
#' autocorrelation 
#' 
#' plotTimeSeries plots a combination of the time series and its autocorrelation and
#' partial autocorrelation. 
#' 
#' @aliases plotTimeSeries
#' 
#' @param x univariate time series. Missing values are allowed; the
#' autocorrelations are then based on the complete pairs, see [stats::acf()].
#' @param maxLag integer. Defines the number of lags to be displayed. The
#' default is 10 * log10(length(series)). 
#' @param main an overall title for the plot
#' @param ylab a title for the y axis: see [title()]. 
#' @param \dots the dots are passed to the plot command. 
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' 
#' @return `x`, invisibly. Called for its side effect of drawing the plot.
#'
#' @note Rewritten based on ideas of M.Huerzeler
#' @seealso [ts()]
#' 
#' @examples
#' 
#' plotTimeSeries(AirPassengers)
 


#' @family plot.special  
#' @concept time-series
#'
#'
#' @export
plotTimeSeries <- function (
    # DATA
    x,

    # LABELS
    main = NULL,
    ylab = NULL,

    # STATISTICS
    maxLag = 10 * log10(length(x)),

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {

    if (!is.null(dim(x))) 
      stop("plotTimeSeries() requires a univariate time series")
    
    ylab   <- ylab %||% deparse(substitute(x))
    maxLag <- maxLag   # force before the layout, it depends on x
    
    
    .withGraphicsState({
      
      layout(matrix(c(1,1,2,3), 2, 2, byrow = TRUE),
             heights = c(2,1))
      
      # oben
      par(mar = c(3,4,3,1))
      # the dots reach the series plot; reserved arguments are set once,
      # user values override the defaults
      do.call(plot, c(list(x),
                      mergeArgs(defaults = list(main = main, xlab = "",
                                                ylab = ylab),
                                user = list(...))))
      
      # unten links
      .plotACF(acf(x, lag.max = maxLag, plot = FALSE,
                   na.action = stats::na.pass), zero = "set")
      
      # unten rechts
      par(mar = c(4,4,0,1))
      .plotACF(pacf(x, lag.max = maxLag, plot = FALSE,
                    na.action = stats::na.pass), zero = "add")
      
      # we changed layout, so set it back here
      layout(1)
      
    }, stamp = stamp)
    
    invisible(x)
    
}


# == internal helper functions =========================================

.plotACF <- function(x, main=NULL, zero=c("set", "add")){
  
    par(mar = c(4,4,0,1), mgp=c(2.5,1,0))
    
    # set first value to 0 instead of 1
    if(zero == "set")
      # needed for acf
      x$acf[,,1][1] <- 0
    
    else if(zero == "add"){
      # used for partial acaf
      x$acf <- bedrock::abind(array(0, dim = c(1,1,1)), 
                            x$acf, along = 1)
      x$lag <- bedrock::abind(array(0, dim = c(1,1,1)), 
                            x$lag, along = 1)
    }
    
    plot(x, main=main, xaxt="n", xlab="Lag k")
    
    # special x-axis: labels count sample lags, ticks sit at the lag in
    # units of the time base (lag k of monthly data is at k/12); element
    # k + 1 holds lag k once the zero lag is in place
    k <- seq.int(0L, length(x$lag) - 1L, by = 5L)
    axis(1, at = as.numeric(x$lag)[k + 1L], labels = k)
    rug(x$lag, ticksize = -0.03)

}

  
