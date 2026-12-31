
#' Plot Boxed Annotation 
#' 
#' The function can be used to add a title to a plot surrounded by a
#' rectangular box. This is useful for plotting several plots in narrow
#' distances. 
#' 
#' 
#' @param label the main title
#' @param bg the background color of the box.
#' @param border the border color of the box
#' @param col the font color of the title
#' @param xjust the x-justification of the text. This can be `c(0, 0.5,
#' 1)` for left, middle- and right alignement.
#' @param line on which MARgin line, starting at 0 counting outwards
#' @param \dots the dots are passed to the [text()] function, which
#' can be used to change font and similar arguments.
#' 
#' @return nothing is returned
#' @examples
#' 
#' plot(pressure)
#' titleRect("pressure")
#' 
#' 
#' @seealso [title()]
#' 
#' @family graphics.annotation
#' @concept annotation
#' @concept label
#'
#'
#' @export
titleRect <- function(label, bg = "grey", border=1, 
                      col="black", xjust=0.5, line=2, ...){
  
  xpd <- par(xpd=TRUE); on.exit(par(xpd))
  
  # edges in data coordinates, on logarithmic axes par("usr") holds the logs
  x <- grconvertX(c(0, 1, xjust), "npc", "user")
  
  yb <- lineToUser(0, 3)
  yt <- lineToUser(line, 3)
  
  rect(xleft = x[1], ybottom = yb, xright = x[2], ytop = yt,
       col="white", border = border)
  rect(xleft = x[1], ybottom = yb, xright = x[2], ytop = yt,
       col=bg, border = border)
  
  text(x = x[3], y = lineToUser(line / 2, 3), labels=label,
       adj = c(xjust, 0.5), col=col, ...)
}
