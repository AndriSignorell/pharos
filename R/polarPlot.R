

#' Polar Plot for Radial Data
#'
#' Creates a polar coordinate plot for one or multiple radial series.
#'
#' @param r numeric vector or matrix of radial values. Each row represents one series.
#' @param theta optional numeric vector or matrix of angles (in radians).
#'   Must match the dimensions of `r`. If `NULL`, equally spaced angles are used.
#' @param main optional plot title.
#' @param type character vector specifying plot type for each series:
#'   \describe{
#'     \item{"p"}{points}
#'     \item{"l"}{polygon (connected and optionally filled)}
#'     \item{"h"}{radial segments ("histogram"-style)}
#'   }
#' @param rlim numeric limit for radial axis. If `NULL`, determined automatically.
#' @param col color for points/lines.
#' @param border color for border in case of type `polygon`.
#' @param add logical; if `TRUE`, adds to an existing plot.
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' @param ... additional graphical parameters passed to base plotting functions.
#'
#' @details
#' The function supports plotting multiple radial series simultaneously.
#' Each row of `r` is treated as a separate series.
#'
#' Angles are interpreted in radians. If `theta` is not provided,
#' points are distributed evenly over \eqn{[0, 2\pi)}.
#'
#' Graphical parameters such as `lwd`, `lty`, `pch`,
#' `cex`, `fill`, and `mar` can be passed via `...`.
#'
#' @return
#' Invisibly returns `NULL`.
#'
#' @examples
#' r <- matrix(runif(20), nrow = 2)
#' plotPolar(r, type = c("l", "p"), col = c("blue", "red"))
#'
#' # with custom angles
#' theta <- seq(0, 2*pi, length.out = 10)
#' plotPolar(r[1,], theta = theta, type = "h")
#'


#' @family plot.special  
#' @concept bivariate
#'
#'
#' @export
plotPolar <- function(
    # DATA
    r,
    theta = NULL,

    # LABELS
    main = NULL,

    # AXES
    rlim = NULL,

    # STRUCTURE
    type = "p",
    add  = FALSE,

    # STYLE
    col    = NULL,
    border = NULL,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {
  
# these are all params, to be set in ...
# , lwd = par("lwd"), lty = par("lty")
# , pch = par("pch")
# , fill = NA, cex = par("cex")
# , mar = c(2, 2, 5, 2)
                      
  .withGraphicsState({

    # par() from ...
    .applyParFromDots(..., add = add)
    
    if( ncol(r <- as.matrix(r)) == 1) r <- t(r)
    k <- nrow(r)
    
    if(is.null(theta)) {
      theta <- seq(0, 2*pi, length=ncol(r)+1)[-(ncol(r)+1)]
      if( nrow(r) > 1 ){
        theta <- matrix( rep(theta, times=nrow(r)), ncol=ncol(r), byrow = TRUE )
      }  else {
        theta <- t(as.matrix(theta))
      }
    } else {
      if( ncol(theta <- as.matrix(theta)) == 1) theta <- t(theta)
    }
    
    
    if (length(type) < k) type <- rep(type, length.out = k)
    # NULL stands for the defaults of the drawing functions; rep(NULL) warns
    if (!is.null(col) && length(col) < k)
      col <- rep(col, length.out = k)
    if (!is.null(border) && length(border) < k)
      border <- rep(border, length.out = k)

    # definition follows plot.default()
    if (is.null(rlim))
      rlim <- max(abs(r[is.finite(r)]))*1.12
    
    if(!add){
      par(pty = "s", xpd=TRUE)
      plot(x=c(-rlim, rlim), y=c(-rlim, rlim),
           type = "n", axes = FALSE, main = main, xlab = "", ylab = "", ...)
    }
    
    for (i in seq_len(k)) {
      xy <- xy.coords( x=cos(theta[i,]) * r[i,], 
                       y=sin(theta[i,])*r[i,])
      if(type[i] == "p"){
        # NULL stands for the current plotting color
        points( xy, col = col[i] %||% par("col") )
      } else if( type[i]=="l") {
        polygon(xy, border = border[i], col = col[i])
      } else if( type[i]=="h") {
        segments(x0=0, y0=0, x1=xy$x, y1=xy$y, col = col[i] %||% par("col"))
      }
    }
  
  }, stamp = if (add) FALSE else stamp, add = add)
  
}


