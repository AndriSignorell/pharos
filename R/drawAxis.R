
# == Axis specification: shared by all plot functions with xax/yax ==========
#
# An axis specification 'ax' (the xax/yax argument of a plot function) is
#   NULL / TRUE   default axis
#   FALSE         no axis (the caller does not draw it; .drawAxis() returns)
#   a string      shorthand for list(fmt = <string>), e.g. yax = "%"
#   a list        arguments for fm() and for axis() in one, e.g.
#                 list(fmt = "%", digits = 0, las = 1, cex = 0.8);
#                 .splitAxisArgs() sorts them by name.


# Normalises the forms above to a (possibly empty) list.
.axisSpec <- function(ax) {

  if (is.null(ax) || isTRUE(ax) || isFALSE(ax))
    return(list())

  if (is.character(ax) || is.function(ax))
    return(list(fmt = ax))

  if (!is.list(ax))
    stop("an axis specification must be NULL, TRUE, FALSE, a format ",
         "string or a named list", call. = FALSE)

  ax
}



.splitAxisArgs <- function(ax) {

  ax <- .axisSpec(ax)

  fm_names <- names(formals(fm))

  # axis + par-Achsenparameter erlauben
  axis_names <- unique(c(
    names(formals(graphics::axis)),
    grep("\\.axis$", names(par()), value = TRUE),
    "col", "lwd", "lty", "tck", "las", "cex", "font"
  ))

  # no partial matching: an abbreviation such as d = 0 or a typo would
  # otherwise be dropped without notice
  unknown <- setdiff(names(ax), c(fm_names, axis_names))
  if (length(unknown))
    warning(gettextf("unknown axis argument(s) ignored: %s",
                     paste(sQuote(unknown, FALSE), collapse = ", ")),
            call. = FALSE, domain = NA)

  fmt  <- ax[names(ax) %in% fm_names]
  axis <- ax[names(ax) %in% axis_names]

  axis <- axis[names(axis) != "labels"]

  # intuitive interpretation
  # col is the color of the axis labels, col.axis the one of the axis
  has_col      <- "col" %in% names(axis)
  has_col_axis <- "col.axis" %in% names(axis)

  if (has_col && has_col_axis){
    tmp <- axis$col.axis
    axis$col.axis <- axis$col
    axis$col <- tmp
  }


  if (has_col && !has_col_axis){
    axis$col.axis <- axis$col
    axis$col <- par("col.axis")
  }

  if (!has_col && has_col_axis){
    axis$col <- axis$col.axis
    axis$col.axis <- par("col")
  }

  if ("cex" %in% names(axis)) {
    axis$cex.axis <- axis$cex
    axis$cex <- NULL
  }

  if ("font" %in% names(axis)) {
    axis$font.axis <- axis$font
    axis$font <- NULL
  }

  list(fmt = fmt, axis = axis)
}



# Tick labels for the axis: 'values' formatted with the fm() arguments
# found in the axis spec 'ax'. Without any, date ticks from .axisAt() use
# the labels pretty() chose for them ("2011", "Mar", ...), all other
# values stay as they are.
.axisLabels <- function(ax, values) {

  fmt <- .splitAxisArgs(ax)$fmt

  if (length(fmt))
    return(do.call(fm, modifyList(list(x = values), fmt)))

  attr(values, "labels") %||% values
}



# Tick positions for 'side'. For a Date or POSIXct 'x' axTicks() would
# return bare numbers on a decimal grid; the calendar-aware positions of
# pretty() are used instead, restricted to the plot region and keeping
# their class, so that fm() can format them with date patterns ("yyyy").
.axisAt <- function(side, x = NULL) {

  if (!inherits(x, c("Date", "POSIXt")))
    return(axTicks(side))

  if (inherits(x, "POSIXlt"))
    x <- as.POSIXct(x)

  # ordered: a reversed axis (xlim = rev(range(d))) has usr[1] > usr[2]
  usr  <- range(par("usr")[if (side %% 2L) 1:2 else 3:4])
  p    <- pretty(x)
  keep <- as.numeric(p) >= usr[1L] & as.numeric(p) <= usr[2L]

  at <- p[keep]
  attr(at, "labels") <- attr(p, "labels")[keep]
  at
}



# 'at' are the tick positions in user coordinates. 'labels' need only be
# given where they are not the formatted positions themselves, as on the
# shifted and mirrored halves of plotPyramid() or for category names.
# 'x' are the data on that axis, needed only to recognise a date axis.
# 'defaults' are axis() arguments of the calling function (las = 1), which
# the spec overrides.
.drawAxis <- function(side, ax, at = .axisAt(side, x),
                      labels = .axisLabels(ax, at),
                      x = NULL, defaults = list()) {

  if (isFALSE(ax))
    return(invisible())

  sp <- .splitAxisArgs(ax)
  sp$axis <- modifyList(defaults, sp$axis)

  # tick positions from the spec (xax = list(at = d) for yearly ticks)
  # replace the computed ones - unless the caller set the labels, which
  # belong to its own positions; passing both would clash in axis()
  if (!is.null(sp$axis$at) && missing(labels))
    at <- sp$axis$at
  sp$axis$at <- NULL

  # labels first: they are a promise on 'at', which loses its date class
  force(labels)
  at <- as.numeric(at)

  # An empty label still counts as drawn in axis() and so crowds out its
  # neighbours: ticks whose label is left out get the tick mark only.
  skip <- !nzchar(as.character(labels))

  if (any(skip)) {
    do.call(
      graphics::axis,
      c(list(side=side, at=at, labels=FALSE), sp$axis)
    )
    do.call(
      graphics::axis,
      c(list(side=side, at=at[!skip], labels=labels[!skip], tick=FALSE),
        sp$axis)
    )
    return(invisible())
  }

  do.call(
    graphics::axis,
    c(list(side=side, at=at, labels=labels), sp$axis)
  )
}
