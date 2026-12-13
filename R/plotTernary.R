
#' Ternary Plot
#'
#' Draws a ternary plot for compositional data consisting of three non-negative
#' components per observation. Each row is interpreted as a composition and
#' internally rescaled to sum to 1 if necessary.
#'
#' @details
#' A ternary plot represents three-part compositions on an equilateral triangle.
#' Each observation \eqn{(x_1, x_2, x_3)} is mapped to 2D coordinates using
#' barycentric transformation. If rows do not sum to 1, they are automatically
#' normalized with a warning.
#'
#' Graphical elements such as grids are controlled via the unified plot
#' design system using `bedrock::callIf()` and `.theme()`.
#'
#' @param x A numeric vector, matrix, or data frame. If `y` and `z`
#'   are provided, `x`, `y`, and `z` are combined into a matrix.
#'   Otherwise, `x` must contain exactly three columns.
#' @param y optional numeric vector for the second component.
#' @param z optional numeric vector for the third component.
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#'
#' @param ... additional graphical parameters passed to `par()`.
#'
#' @param col point color(s).
#' @param pch plotting symbol.
#' @param cex point size.
#'
#' @param grid logical, `NA`, or list controlling the ternary grid.
#'
#' @param labels character vector of length 3 specifying axis labels.
#' @param main plot title.
#'
#' @param xlim,ylim plot limits (usually left at defaults).
#'
#' @param add logical; if `TRUE`, adds to an existing plot.
#'
#' @return Invisibly returns `NULL`.
#'
#' @examples
#' set.seed(1)
#' x <- runif(100)
#' y <- runif(100)
#' z <- runif(100)
#'
#' plotTernary(x, y, z)
#'
#' # matrix input
#' M <- cbind(x, y, z)
#' plotTernary(M, labels = c("A", "B", "C"))
#'
#' @seealso [plotDens()], [plotRidge()]



#' @family plot.special  
#' @concept bivariate
#'
#'
#' @export
plotTernary <- function(
    # DATA
    x,
    y = NULL,
    z = NULL,

    # LABELS
    main = "",

    # AXES
    xlim = c(-1, 1),
    ylim = c(-0.5, 1),

    # STRUCTURE
    add = FALSE,

    # STYLE
    col  = NULL,
    pch  = 16,
    cex  = 1,
    grid = NA,

    # FEATURES
    labels = NULL,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {
  
  # --- data parsing --------------------------------------------
  
  if (!(is.null(y) && is.null(z))) {
    
    if (is.null(labels))
      labels <- c(names(x), names(y), names(z))
    
    x <- cbind(x, y, z)
    
  } else {
    
    if (is.null(labels))
      labels <- colnames(x)
    
    x <- as.matrix(x)
  }
  
  if (ncol(x) != 3)
    stop("need exactly 3 components for ternary plot")
  
  if (any(x < 0))
    stop("values must be non-negative")
  
  s <- rowSums(x)
  
  if (any(s <= 0))
    stop("each row must have a positive sum")
  
  if (max(abs(s - 1)) > 1e-6) {
    warning("rows are rescaled to sum to 1")
    x <- x / s
  }
  
  # --- coords --------------------------------------------------
  
  sq3 <- sqrt(3) / 2
  
  px <- (x[, 2] - x[, 3]) * sq3
  py <- x[, 1] * 1.5 - 0.5
  
  # --- theme ---------------------------------------------------
  
  th <- .theme(
    grid = list(col = "grey90", lwd = 1, lty = "dotted", nx = 5),
    point = list(col = col %||% par("fg"), pch = pch, cex = cex),
    border = list(col = par("fg"), lwd = 1)
  )
  
  # --- plotting ------------------------------------------------
  
  .withGraphicsState({
    
    .applyParFromDots(..., add = add)
    
    if (!add) {
      plot(NA,
           xlim = xlim,
           ylim = ylim,
           main = main,
           xlab = "",
           ylab = "",
           axes = FALSE,
           type = "n")
    }
    
    # --- grid --------------------------------------------------
    
    bedrock::callIf(function(col, lty, nx) {
      
      d <- seq(0, 2 * sq3, length.out = nx + 1)
      x0 <- -sq3 + d
      
      segments(x0, -0.5,
               x0 + sq3 - d * 0.5,
               1 - d * sq3,
               col = col, lty = lty)
      
      segments(x0, -0.5,
               -rev(x0 + sq3 - d * 0.5),
               rev(1 - d * sq3),
               col = col, lty = lty)
      
      segments(x0 + sq3 - d * 0.5,
               1 - d * sq3,
               rev(x0 - d * 0.5),
               1 - d * sq3,
               col = col, lty = lty)
      
    },
    grid,
    defaults = th$grid[!startsWith(names(th$grid), "group.")]
    )
    
    # --- triangle ----------------------------------------------
    
    tri <- regPolygon(nVertices = 3, startAngle =pi / 2, radius = 1)
    
    polygonX(tri,
            border = th$border$col,
            lwd = th$border$lwd,
            col = NA)
    
    # --- labels ------------------------------------------------
    
    if (!is.null(labels)) {
      
      eps <- 0.15
      pts <- regPolygon(nVertices = 3, startAngle = pi / 2,
                        radius = 1 + eps)
      
      # the corners lie outside the plot region
      text(pts, labels = labels[c(1, 3, 2)], xpd = NA)
    }
    
    # --- points ------------------------------------------------
    
    points(px, py,
           col = th$point$col,
           pch = th$point$pch,
           cex = th$point$cex)
    
  }, stamp = if (add) FALSE else stamp, add = add)
}



