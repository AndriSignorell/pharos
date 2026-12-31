
#' Density and Boxplot Combination (Grouped)
#'
#' Combines density plots and horizontal boxplots for a numeric variable,
#' optionally grouped by a categorical variable. The density plot shows the
#' distribution shape, while the boxplot summarizes key statistics such as
#' median, spread, and outliers.
#'
#' @param x numeric vector, or a formula of the form `x ~ g`.
#' @param groups optional grouping variable (ignored if a formula is used).
#'
#' @param formula a formula of the form `y ~ group`, or `y ~ a:b` for the
#'   cells of several grouping variables. `y ~ a + b` is not accepted, see
#'   [bedrock::resolveFormula()].
#' @param data an optional data frame containing the variables in the
#'   formula.
#' @param subset an optional expression indicating which observations to
#'   use, evaluated in `data` (`subset = len > 10`), as in [boxplot()].
#' @param na.action a function specifying how missing values are handled,
#'   defaults to [na.omit()].
#'
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from the input: the formula, or `x` resp. `x ~ g` for the default method. `""`, `NA` or `FALSE` always
#'   suppress it and remove its outer margin; any other string is used
#'   as given.
#' @param xlab label for the x-axis, drawn below the boxplot. For the
#'   formula method, an empty label defaults to the response.
#' @param ylab label for the y-axis of the density panel.
#'
#' @inheritParams plotDot
#' @param xlim numeric vector of length 2 specifying the x-axis limits.
#'   `NULL` (default) covers the data and the tails of the densities.
#'
#' @param heights numeric vector of length 2 specifying the relative
#' heights of the density plot (top) and boxplot (bottom). Without effect if
#' only one of them is drawn, which then fills the whole figure.
#'
#' @param col vector of colors, recycled over the groups. If `NULL`, a
#'   palette is generated.
#'
#' @param grid controls drawing of the background grid.
#'   Can be:
#'   \itemize{
#'     \item `TRUE`: draw grid with default settings
#'     \item `FALSE`, `NULL`, `NA`: suppress grid
#'     \item a named list: arguments passed to [graphics::grid()]
#'   }
#'
#' @param dens controls density estimation via
#'   [stats::density()].
#'   Can be:
#'   \itemize{
#'     \item `TRUE`: use default density settings
#'     \item `FALSE`, `NULL`, `NA`: suppress densities
#'     \item a named list: additional arguments passed to
#'       [stats::density()]
#'   }
#'   The extra element `bounds` gives the support of `x` as
#'   `c(lower, upper)`, default `c(-Inf, Inf)`. A finite bound is handled
#'   by reflection, as in [plotFreqDist()]: the curve neither leaks past
#'   the bound nor drops towards it, e.g. `list(bounds = c(0, Inf))` for
#'   non-negative data.
#'
#' @param box controls drawing of boxplots via
#'   [graphics::boxplot()].
#'   Can be:
#'   \itemize{
#'     \item `TRUE`: use default boxplot settings
#'     \item `FALSE`, `NULL`, `NA`: suppress boxplots
#'     \item a named list: additional arguments passed to
#'       [graphics::boxplot()]
#'   }
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or a
#'   named list for [stamp()].
#'
#' @param ... further graphical parameters passed to
#'   [graphics::par()] via the internal framework.
#'
#' @details
#' The function arranges two plots vertically using [layout()]:
#' a density plot on top and a horizontal boxplot below. When a grouping
#' variable is provided, densities and boxplots are drawn for each group.
#'
#' Optional plot components are controlled using
#' [bedrock::callIf()] semantics:
#' \itemize{
#'   \item `TRUE`: draw with defaults
#'   \item `FALSE`: suppress component
#'   \item named list: customize component arguments
#' }
#'
#' @return Invisibly returns `NULL`.
#'
#' @seealso
#' [stats::density()],
#' [graphics::boxplot()],
#' [bedrock::callIf()]
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(100)
#' g <- sample(c("A", "B"), 100, TRUE)
#'
#' plotDensBox(x)
#' plotDensBox(x, g)
#'
#' plotDensBox(
#'   x,
#'   dens = list(adjust = 2),
#'   box  = list(notch = TRUE)
#' )
#'
#' plotDensBox(
#'   x,
#'   box = FALSE
#' )
#'
#' plotDensBox(x ~ g)
#'
#' # non-negative data: reflect the densities at 0
#' plotDensBox(len ~ supp, ToothGrowth, dens = list(bounds = c(0, Inf)))
#'
#' # subset and the cells of two grouping variables
#' plotDensBox(len ~ supp:dose, ToothGrowth, subset = dose > 0.5)
#'

#' @family plot.univariate  
#' @concept density  
#' @concept boxplot
#'
#'
#' @export
plotDensBox <- function(x, ...) {
  UseMethod("plotDensBox")
}


#' @rdname plotDensBox
#' @export
plotDensBox.default <- function(
    
  x,
  groups = NULL,
  
  main = NULL,
  xlab = "",
  ylab = "",
  
  xlim = NULL,
  xax  = NULL,
  
  heights = c(2, 1.4),
  
  col = NULL,
  
  grid = TRUE,
  
  dens = TRUE,
  box  = TRUE,
  
  stamp = .useTheme,
  
  ...
) {
  
  mc   <- match.call()
  main <- .resolveTitle(main, default =
    if (is.null(mc$groups)) deparse1(mc$x)
    else paste(deparse1(mc$x), "~", deparse1(mc$groups)))
  
  .withGraphicsState({
    
    .applyParFromDots(...)
    
    # --- Prepare data ----------------------------------------------------
    if (is.null(groups)) {
      
      split_x <- list(x)
      names(split_x) <- ""
      
    } else {
      
      groups <- factor(groups)
      split_x <- split(x, groups)
    }
    
    ng <- length(split_x)
    
    # --- Colors ----------------------------------------------------------
    if (is.null(col))
      col <- grDevices::hcl.colors(ng, "Dark 3")
    
    col <- rep_len(col, ng)
    
    # --- Layout ----------------------------------------------------------

    # one row for each panel drawn, a single one fills the figure
    isOn <- function(spec)
      !isFALSE(spec) && !is.null(spec) && !bedrock::isNA(spec)
    showDens <- isOn(dens)
    showBox  <- isOn(box)

    if (!showDens && !showBox)
      stop("nothing to plot: 'dens' and 'box' are both suppressed",
           call. = FALSE)

    if (showDens && showBox)
      layout(matrix(c(1, 2), nrow = 2), heights = heights)

    # the x-axis belongs to the lowest panel
    marBottom <- if (nzchar(xlab)) 4.5 else 3
    xAxis <- function() {
      .drawAxis(1, xax)
      if (nzchar(xlab))
        title(xlab = xlab)
    }

    # ====================================================================
    # Density plot
    # ====================================================================
    
    # outer margin for the title only if there is one
    par(mar = c(if (showBox) 0 else marBottom, 4.5, 1, 1),
        oma = c(0, 0, if (nzchar(main)) 3 else 0, 0))
    
    # --- Density precalculation -----------------------------------------
    # A group with fewer than 2 values gets no density (density() fails on
    # it). The list keeps one entry per group, NULL for a missing density:
    # Filter()ing the NULLs out shifted the colours of all later groups.
    dens_list <- lapply(
      
      split_x,
      
      function(v) {
        v <- v[!is.na(v)]
        if (length(v) < 2L)
          return(NULL)
        # .densityBounded() takes the density() arguments plus 'bounds' as
        # one list; NAs are removed beforehand, as the bounds check fails
        # on them
        bedrock::callIf(
          function(...) .densityBounded(list(...)),
          dens,
          defaults = list(x = v)
        )
      }
    )
    
    hasDens <- !vapply(dens_list, is.null, NA)
    
    ymax <- if (any(hasDens))
      max(vapply(dens_list[hasDens], function(d) max(d$y, na.rm = TRUE), 0))
    else
      1
    
    # x-axis: the data and the tails of the densities, which range(x) cut
    # off; shared by both panels
    if (is.null(xlim))
      xlim <- range(x, unlist(lapply(dens_list[hasDens], `[[`, "x")),
                    na.rm = TRUE)
    
    if (showDens) {

      # --- Empty plot ------------------------------------------------------
      plot(
        NA,
        xlim = xlim,
        ylim = c(0, ymax),
        xaxt = "n",
        xlab = "",
        ylab = ylab,
        main = ""
      )
    
      # --- Grid ------------------------------------------------------------
      bedrock::callIf(
        graphics::grid,
        grid,
        defaults = list(col = "grey85")
      )
    
      # --- Density lines ---------------------------------------------------
      for (i in which(hasDens)) {
      
          d <- dens_list[[i]]
        
          lines(
            d$x,
            d$y,
            col = col[i],
            lwd = 2
          )
      }

      if (!showBox)
        xAxis()
    }

    # ====================================================================
    # Boxplot
    # ====================================================================
    
    if (showBox) {

      # room for xlab below the axis labels (title() puts it on line 3)
      par(mar = c(marBottom, 4.5, 1, 1))
    
      bedrock::callIf(
      
        graphics::boxplot,
      
        box,
      
        defaults = list(
          x = split_x,
          horizontal = TRUE,
          frame.plot = FALSE,
          col = adjustcolor(col, alpha.f = 0.6),
          ylim = xlim,
          xlim = c(0.5, length(split_x) + 0.5),
          xaxt = "n",
          yaxt = "n"
        )
      )
    
      xAxis()
    
      if (!is.null(names(split_x))) {
      
        axis(
          2,
          at = seq_along(split_x),
          labels = names(split_x),
          las = 1,
          lwd = 0
        )
      }
    }

    if (nzchar(main))
      title(main = main, outer = TRUE)
    
  },
  stamp = stamp,
  resetLayout = TRUE)
  
  invisible(NULL)
}


#' @rdname plotDensBox
#' @method plotDensBox formula
#' @export
plotDensBox.formula <- function(
    
  formula,
  data,
  subset,
  na.action = na.omit,
  
  main = NULL,
  xlab = "",
  
  ...
) {
  
  # formula, data and subset are forwarded unevaluated, so that 'subset' is
  # evaluated in 'data' as in boxplot(); y ~ a:b yields the cells as one
  # grouping factor, y ~ a + b is rejected
  r <- bedrock::resolveFormulaFromCall(
    allowed   = c("two-sample-independent", "n-sample-independent"),
    na.action = na.action
  )
  
  main <- .resolveTitle(main, default = r$dataName)
  
  if (!nzchar(xlab))
    xlab <- deparse1(formula[[2L]])   # response, below the boxplot
  
  # ylab is left to the caller: it labels the density axis, the group
  # names already label the boxplot. The remaining arguments (xlim, col,
  # dens, box, stamp, ...) reach the default method through ...
  plotDensBox.default(
    x    = r$x,
    groups    = r$group,
    main = main,
    xlab = xlab,
    ...
  )
}
