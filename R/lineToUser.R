
#' Convert Line Coordinates To User Coordinates 
#' 
#' Functions like `mtext` or `axis` use the `line` argument to
#' set the distance from plot. Sometimes it's useful to have the distance in
#' user coordinates. `lineToUser()` does this nontrivial conversion. 
#' 
#' For the `lineToUser` function to work, there must be an open plot.
#' 
#' @param line the number of lines 
#' @param side the side of the plot 
#' @return the user coordinates for the given lines 
#' 
#' @examples
#' 
#' plot(1:10)
#' lineToUser(line=2, side=4)
#' 
#' 
#' @seealso [mtext()] 
#' @family graphics.layout
#' @concept geometry
#' @concept numerical-methods
#'
#' @export 
lineToUser <- function(line, side) {
  
  # http://stackoverflow.com/questions/29125019/get-margin-line-locations-mgp-in-user-coordinates
  # jbaums

  lh <- par('cin')[2] * par('cex') * par('lheight')
  
  # by way of inches, starting from the edge of the plot region, which holds
  # for logarithmic axes as well
  xLine <- function(npc, d)
    grconvertX(grconvertX(npc, 'npc', 'inches') + d, 'inches', 'user')
  yLine <- function(npc, d)
    grconvertY(grconvertY(npc, 'npc', 'inches') + d, 'inches', 'user')
  
  switch(side,
         `1` = yLine(0, -line * lh),
         `2` = xLine(0, -line * lh),
         `3` = yLine(1,  line * lh),
         `4` = xLine(1,  line * lh),
         stop("side must be 1, 2, 3, or 4", call.=FALSE))
}
