
#' Plot Proportions with Confidence Intervals
#'
#' Displays a horizontal bar with nested confidence interval bands from
#' `min(ciLevels)` to `max(ciLevels)` to visualise the uncertainty
#' of a proportion. Bands are drawn in a semi-transparent grey so that the
#' accumulated overlap creates a natural density gradient - darker in the
#' centre, lighter at the edges.
#'
#' @param x A two-column integer matrix where each row represents a group and
#'   the two columns contain counts for the two categories. A numeric vector
#'   of length 2 is also accepted and will be coerced to a one-row matrix.
#'
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from the expression passed as `x`. `""`, `NA` or `FALSE` always
#'   suppress it and compact the top margin; any other string is used
#'   as given.
#' @param labels character vector of length 2 with labels for the two
#'   categories, displayed at the top of the plot. Default `c("", "")`.
#' @param xlab label for the x-axis. Default `""`.
#'
#' @param xlim numeric vector of length 2 for the x-axis limits.
#'   Default `c(0, 1)`.
#'
#' @param col character vector of length 2 specifying fill colours for the
#'   stacked bar. `.useTheme` (default) resolves to
#'   `getTheme()$twin` - the active theme's two-color pair. Note this
#'   is purely "first label gets the first color"; unlike
#'   [plotCor()]/[plotWeb()], there is no positive/
#'   negative sign convention here, since proportions of two arbitrary
#'   categories (e.g. "yes"/"no") have no inherent sign.
#' @param ciCol colour for the confidence interval bands. Default is a
#'   semi-transparent grey (`addOpacity("grey80", 0.12)`). Deliberately
#'   not theme-driven (like the sequential scales in
#'   [plotDens2D()]/[plotHeatmap()]): this is a
#'   structural mechanism (many overlapping translucent bands building a
#'   gradient via overdraw), not a categorical or diverging color choice.
#' @param border border colour for the confidence interval bands and the
#'   stacked bar. Default `NA` (no border).
#' @param ciLevels numeric vector of confidence levels for the nested bands.
#'   Default `seq(0.99, 0.80, by = -0.01)` (20 bands, 99\% down to
#'   80\% in 1\% steps). Draw order does not affect the result, since all
#'   bands share the same translucent color and no border.
#' @param grid controls drawing of the background grid (vertical lines at
#'   the proportion ticks only - there is no meaningful horizontal grid
#'   for the categorical group axis). `.useTheme` (default) follows
#'   the active theme (`getTheme()$grid`). `TRUE`/`FALSE`/
#'   `NA`, or a named list, as for [graphics::grid()].
#' @param box controls drawing of the plot box. Default `FALSE` (no
#'   frame, consistent with this chart's minimal "Few"-style appearance).
#'   `TRUE`/`NA`, or a named list, as for
#'   [graphics::box()].
#'
#' @param legend controls the legend explaining the CI band range.
#'   `TRUE` (default) draws it. `FALSE`/`NA` suppresses it.
#'   A named list overrides arguments forwarded to
#'   [graphics::legend()].
#'
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' @param ... further arguments passed to [graphics::par()] via
#'   the internal framework, and to [graphics::barplot()].
#'
#' @return Invisibly returns `NULL`. Called for its side effect of
#'   producing a plot.
#'
#' @details
#' Each row of `x` is displayed as a horizontal stacked bar showing the
#' proportion of the first category. Confidence intervals are calculated
#' using `prop.test()` and drawn as nested bands per `ciLevels`,
#' all in the same semi-transparent colour. The repeated overdraw naturally
#' darkens the centre of the interval where all bands overlap. A vertical
#' segment marks the observed proportion.
#'
#' @importFrom graphics barplot rect segments mtext legend grid
#' @importFrom grDevices gray.colors
#'
#' @examples
#' m <- matrix(c(22, 111, 33, 120, 80, 100), nrow = 3, byrow = TRUE)
#' plotPropCI(m, labels = c("yes", "no"), main = "Response by Group")
#'
#' # single row - vector input is accepted
#' plotPropCI(m[1, ], labels = c("yes", "no"))
#'
#' @seealso [stats::prop.test()], [theme]
#'

#' @family plot.special  
#' @concept confidence-interval  
#' @concept proportion
#'
#'
#' @export
plotPropCI <- function(
    # DATA
    x,

    # LABELS
    main = NULL,
    xlab = "",

    # AXES
    xlim = c(0, 1),

    # STATISTICS
    ciLevels = seq(0.99, 0.80, by = -0.01),

    # STYLE
    col    = .useTheme,
    ciCol  = addOpacity("grey80", 0.12),
    border = NA,
    grid   = .useTheme,
    box    = FALSE,

    # FEATURES
    labels = c("", ""),
    legend = TRUE,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {
  
  mc           <- match.call()
  defaultTitle <- deparse(mc$x)
  
  if (identical(col, .useTheme))
    col <- getTheme()$twin
  
  .withGraphicsState({
    
    .applyParFromDots(...)
    
    main <- .resolveTitle(main, default = defaultTitle)
    
    # --- coerce vector to one-row matrix ----------------------------------------
    if (is.numeric(x) && !is.matrix(x))
      x <- matrix(x, nrow = 1L, dimnames = list(NULL, names(x)))
    
    # --- pad missing second column with 0 (e.g. all-TRUE or all-FALSE) ----------
    if (is.matrix(x) && ncol(x) == 1L) {
      other <- if (isTRUE(colnames(x) == "TRUE")) "FALSE" else "TRUE"
      x <- cbind(x, matrix(0L, nrow = nrow(x), dimnames = list(NULL, other)))
      x <- x[, c("FALSE", "TRUE"), drop = FALSE]
    }
    
    # --- input checks -----------------------------------------------------------
    if (!is.matrix(x) || !is.numeric(x))
      stop("'x' must be a numeric matrix or numeric vector of length 2.")
    if (ncol(x) != 2L)
      stop("'x' must have exactly 2 columns.")
    if (any(x < 0))
      stop("'x' must contain non-negative counts.")
    if (sum(x) == 0)
      stop("'x' contains no observations.")
    if (length(labels) != 2L)
      stop("'labels' must be a character vector of length 2.")
    if (length(col) != 2L)
      stop("'col' must be a vector of length 2.")
    
    # --- layout constants -------------------------------------------------------
    bar.width <- 1
    bar.space <- 0.8
    
    ylim <- if (nrow(x) == 1L)
      c(-1, 4)
    else
      c(-0.5, nrow(x) * 1.8 + 0.5)
    
    # --- proportions and base barplot -------------------------------------------
    pp <- proportions(x, margin = 1L)
    
    b <- barplot(
      t(pp),
      horiz  = TRUE,
      col    = col,
      beside = FALSE,
      xlim   = xlim,
      ylim   = ylim,
      main   = main,
      xlab   = xlab,
      space  = bar.space,
      ...
    )
    
    # --- confidence interval bands (outermost to innermost) ---------------------
    # Same translucent color/no border on every band, so draw order has no
    # visible effect - overlap accumulation is order-independent here.
    for (lvl in ciLevels) {
      ci <- t(vapply(
        seq_len(nrow(x)),
        function(i) suppressWarnings(
          .binomCI_raw(x[i, 1L], n = sum(x[i, ]), conf.level = lvl)
        ),
        numeric(3L)
      ))
      
      rect(
        xleft   = ci[, "lci"],
        ybottom = b - bar.width / 2,
        xright  = ci[, "uci"],
        ytop    = b + bar.width / 2,
        col     = ciCol,
        border  = border
      )
    }
    
    # --- observed proportion marker ---------------------------------------------
    segments(
      x0  = pp[, 1L],
      y0  = b - bar.width / 2,
      y1  = b + bar.width / 2,
      lwd = 2
    )
    
    # --- category labels at top -------------------------------------------------
    lpos <- if (nrow(x) == 1L) -3 else 0
    
    mtext(paste0(" ", labels[1L]), side = 3, at = 0,
          adj = 0, line = lpos, cex = 1.2)
    mtext(paste0(labels[2L], " "), side = 3, at = 1,
          adj = 1, line = lpos, cex = 1.2)
    
    # --- grid and box -------------------------------------------------------
    .drawGrid(grid, defaults = list(ny = NA))
    .drawBox(box)
    
    # --- legend --------------------------------------------------------
    # Placed in the bottom margin on the line of xlab, flush with x = 0 -
    # xlab is centred, so the two do not meet. The former inset of
    # c(-0.045, -0.24) was a fraction of the plot region, so where it landed
    # depended on the device size - typically right on the tick labels.
    #
    # The key shows the colour of the full overlap of all bands. A single
    # band's colour (alpha 0.12) was practically invisible on white.
    usr     <- par("usr")
    lineH   <- abs(diff(grconvertY(c(0, par("csi")), "inches", "user")))
    legLine <- par("mgp")[1L] - 0.3

    bedrock::callIf(
      graphics::legend,
      legend,
      defaults = .legendDefaults(list(
        x        = usr[1L],
        y        = usr[3L] - legLine * lineH,
        xjust    = 0,
        yjust    = 1,
        legend   = sprintf("%s%% \u2013 %s%% CI",
                           round(min(ciLevels) * 100),
                           round(max(ciLevels) * 100)),
        fill     = .stackOpacity(ciCol, length(ciLevels)),
        border   = NA,
        bty      = "n",
        x.intersp = 0.6,
        xpd      = NA
      ))
    )
    
  }, stamp = stamp)
  
  invisible(NULL)
}


# == internal helper functions =====================================================

# needed here to avoid reverse dependency with binomCI defined in lumen
.binomCI_raw <- function(x, n, conf.level = 0.95) {
  # no observations, no proportion
  if (n == 0)
    return(c(est = NA_real_, lci = NA_real_, uci = NA_real_))
  
  setNamesX(c(est = x/n, prop.test(x, n, conf.level = conf.level, correct = FALSE)$conf.int),
            names = c("est", "lci", "uci"))
}


# Colour of k overlapping layers of one translucent colour: the opacities
# combine as 1 - (1 - a)^k, the hue stays.
.stackOpacity <- function(col, k) {
  v <- grDevices::col2rgb(col, alpha = TRUE) / 255
  grDevices::rgb(v[1L], v[2L], v[3L], 1 - (1 - v[4L])^k)
}
