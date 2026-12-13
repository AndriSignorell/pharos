
#' Plot Mathematical Functions
#'
#' Flexible plotting of mathematical functions in Cartesian, polar, and
#' parametric form.
#'
#' The function automatically detects the type of input:
#' \itemize{
#'   \item **Cartesian:** `y ~ f(x)`
#'   \item **Polar:** \code{r ~ f(phi)} or \code{r ~ f(theta)}
#'   \item **Parametric:** `list(x ~ f(t), y ~ g(t))`
#' }
#'
#' The running variable is `x`, `phi`/`theta` or `t` (alias `z`)
#' respectively; other names in the expression are parameters, taken from
#' `args` or the environment of the formula (`pi`, a loop variable). If
#' the expression has no `x`, its single unbound variable runs instead. A
#' constant (`y ~ 1`) spans the whole grid. Points where the function is
#' not finite interrupt the curve; a pole between two grid points is not
#' detected.
#'
#' Additional parameters fixed for the expression can be passed via
#' `args`.
#'
#' @param expr expression defining the function. Either a formula
#'   (`y ~ f(x)`), a polar formula (\code{r ~ f(phi)}), or a list
#'   of two formulas for parametric plots.
#'
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from `expr`. `""`, `NA` or `FALSE` always
#'   suppress it and compact the top margin; any other string is used
#'   as given.
#' @param xlab,ylab labels for the axes.
#'
#' @inheritParams plotXY
#' @param xlim,ylim numeric vectors of length 2 defining axis limits.
#'   For Cartesian functions, `xlim` defaults to `c(from, to)` and `ylim`
#'   to the range of the finite function values.
#'   For polar and parametric plots, limits are derived from the data and
#'   drawn with `asp = 1`. If only `xlim` is supplied for polar/parametric
#'   plots, `ylim` mirrors it (ensures `asp=1` renders correctly).
#'
#' @param from,to numeric; lower and upper bound of the parameter domain.
#'   Default `from=0`, `to=1`.
#' @param n integer; number of evaluation points. Default `500`.
#' @param args named list of additional parameters fixed for the function
#'   expression (e.g. `list(a = 2)` for `y ~ sin(a*x)`).
#'
#' @param col color of the line. `.useTheme` (default) resolves to
#'   `getTheme()$twin[1]` - the primary accent color, consistent with
#'   [lines.loess()] and `plotQQ()`.
#' @param lwd line width. Default `1`.
#' @param lty line type. Default `1`.
#' @param grid controls drawing of the background grid. `.useTheme`
#'   (default) follows the active theme (`getTheme()$grid`).
#'   `TRUE`/`FALSE`/`NA`, or a named list, as for
#'   [graphics::grid()].
#'
#' @param add logical; if `TRUE`, adds to an existing plot without
#'   redrawing axes or grid. Default `FALSE`.
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' @param \dots further graphical parameters passed to
#'   [graphics::par()] via the internal framework.
#'
#' @return Invisibly returns a list with components `x` and `y`, the
#'   plotted coordinates on the grid, with `NA` where the function is not
#'   finite.
#'
#' @examples
#' # Cartesian
#' plotFun(y ~ x^2)
#'
#' # Damped oscillation - add second curve to existing plot
#' plotFun(y ~ 3*exp(-x/5)*sin(4*x), from = 0, to = 10)
#' plotFun(y ~ 3*exp(-x/5)*sin(6*x), from = 0, to = 10, add = TRUE)
#'
#' # Cardioid (polar)
#' plotFun(r ~ 2*(1 + cos(phi)), from = 0, to = 2*pi)
#'
#' # Heart curve (parametric)
#' plotFun(
#'   list(
#'     x ~ 13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t),
#'     y ~ 16*sin(t)^3
#'   ),
#'   from = 0, to = 2*pi, lwd = 2
#' )
#'
#' # Parameter sweep
#' for (a in 1:3)
#'   plotFun(y ~ sin(a*x), args = list(a = a),
#'           from = 0, to = 2*pi,
#'           add = (a != 1), col = a)
#'
#'
#' @family plot.distribution  
#' @concept distribution-summary
#'
#'
#' @export
plotFun <- function(
    
  # DATA
  expr,
  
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
  from = 0,
  to   = 1,
  n    = 500,
  args = NULL,
  add  = FALSE,
  
  # STYLE
  col  = .useTheme,
  lwd  = 1,
  lty  = 1,
  grid = .useTheme,
  
  # FRAMEWORK
  stamp = .useTheme,
  
  ...
) {
  
  if (identical(col, .useTheme))
    col <- getTheme()$twin[1]
  
  # --- type detection -------------------------------------------
  # The running variable follows the documented syntax: x for y ~ f(x),
  # phi or theta for r ~ f(phi), t (alias z) for the parametric form.
  # Taking the first variable of the expression picked 'pi' in
  # y ~ sin(2*pi*x).
  if (is.list(expr)) {
    type <- "parametric"
  } else {
    vars <- setdiff(all.vars(expr[[3L]]), names(args))
    type <- if (!"x" %in% vars && any(c("phi", "theta") %in% vars))
      "polar" else "cartesian"
  }
  
  # Derive default title from expr before .withGraphicsState()
  defaultTitle <- if (is.list(expr))
    paste(deparse(expr[[1]]), "/", deparse(expr[[2]]))
  else
    deparse(expr)
  
  # bound parameters (args, then the formula's environment) are no running
  # variables
  fenv <- environment(if (is.list(expr)) expr[[1L]] else expr) %||%
    parent.frame()
  env <- new.env(parent = fenv)
  
  if (!is.null(args)) {
    if (!is.list(args))
      stop("'args' must be a named list")
    
    for (nm in names(args)) {
      val <- args[[nm]]
      if (length(val) > 1) {
        val <- val[1]
        warning(sprintf("first element used for '%s'", nm))
      }
      assign(nm, val, envir = env)
    }
  }
  
  t <- seq(from, to, length.out = n)
  
  # evaluates the right-hand side of a formula on the grid: a scalar (a
  # constant coordinate) is recycled, any other length is an error
  evalOnGrid <- function(rhs, what) {
    v <- eval(rhs, envir = env)
    if (!is.numeric(v))
      stop(gettextf("'%s' does not evaluate to numeric values", what),
           call. = FALSE)
    if (length(v) == 1L)
      v <- rep.int(v, n)
    if (length(v) != n)
      stop(gettextf("'%s' gives %d values for %d grid points", what,
                    length(v), n), call. = FALSE)
    as.numeric(v)
  }
  
  # the running variable: the preferred names if present, else the one
  # free (unbound) variable; none means a constant function
  runVar <- function(rhs, preferred) {
    vars <- setdiff(all.vars(rhs), names(args))
    hit  <- intersect(preferred, vars)
    if (length(hit))
      return(hit[1L])
    free <- vars[!vapply(vars, exists, logical(1), envir = fenv,
                         mode = "numeric")]
    if (length(free) > 1L)
      stop(gettextf("cannot tell the running variable among %s; use %s",
                    paste(sQuote(free, FALSE), collapse = ", "),
                    paste(sQuote(preferred, FALSE), collapse = " or ")),
           call. = FALSE)
    free[1L]
  }
  
  # --- CARTESIAN ----------------------------------------------
  if (type == "cartesian") {
    rhs <- expr[[3L]]
    v   <- runVar(rhs, "x")
    if (!is.na(v)) assign(v, t, envir = env)
    x <- t
    y <- evalOnGrid(rhs, deparse1(rhs))
  }
  
  # --- POLAR --------------------------------------------------
  if (type == "polar") {
    rhs <- expr[[3L]]
    assign(runVar(rhs, c("phi", "theta")), t, envir = env)
    r <- evalOnGrid(rhs, deparse1(rhs))
    x <- r * cos(t)
    y <- r * sin(t)
  }
  
  # --- PARAMETRIC ---------------------------------------------
  if (type == "parametric") {
    
    if (!inherits(expr[[1]], "formula") || !inherits(expr[[2]], "formula"))
      stop("parametric: use list(x ~ f(t), y ~ g(t))")
    
    assign("t", t, envir = env)
    assign("z", t, envir = env)   # convenience alias
    x <- evalOnGrid(expr[[1]][[3L]], deparse1(expr[[1]][[3L]]))
    y <- evalOnGrid(expr[[2]][[3L]], deparse1(expr[[2]][[3L]]))
  }
  
  # --- non-finite points --------------------------------------
  # kept as NA, so that lines() breaks the curve there instead of joining
  # the points on either side of a pole
  bad <- !is.finite(x) | !is.finite(y)
  x[bad] <- NA_real_
  y[bad] <- NA_real_
  
  if (all(bad))
    stop("the function has no finite values in [from, to]", call. = FALSE)
  
  # --- axis limits --------------------------------------------
  # Cartesian: x from the domain, y from the finite values. Polar and
  # parametric: from the data, a given xlim is mirrored to y for asp = 1.
  # An explicit ylim is always kept.
  if (type == "cartesian") {
    ylim <- ylim %||% range(y, na.rm = TRUE)
    xlim <- xlim %||% c(from, to)
  } else {
    ylim <- ylim %||% (xlim %||% range(y, na.rm = TRUE))
    xlim <- xlim %||% range(x, na.rm = TRUE)
  }
  
  .withGraphicsState({
    
    .applyParFromDots(..., add = add,
                      defaults = list(
                        mar = c(left = 5, top = .marTop(main))
                      ))
    
    main <- .resolveTitle(main, default = defaultTitle)
    
    # --- draw ---------------------------------------------------
    if (!add) {
      # a fixed aspect ratio only where the geometry matters
      plot(x, y,
           type = "n", asp = if (type == "cartesian") NA else 1,
           xlim = xlim, ylim = ylim,
           xlab = xlab, ylab = ylab,
           main = main, xaxt = "n", yaxt = "n", ...)
      
      .drawAxis(1, xax)
      .drawAxis(2, yax)
      .drawGrid(grid)
    }
    
    lines(x, y, col = col, lwd = lwd, lty = lty)
    
  }, stamp = if (add) FALSE else stamp, add = add)
  
  invisible(list(x = x, y = y))
}

