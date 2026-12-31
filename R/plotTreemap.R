
#' Treemap Plot
#'
#' Draws a treemap in which the area of each rectangle is proportional to the
#' corresponding value in `x`. Optionally, rectangles can be grouped into
#' higher-level regions.
#'
#' The appearance of individual rectangles is controlled through the
#' `area` and `labels` arguments, that of the groups through the elements
#' `area` and `labels` of a `groups` list. These accept logical values,
#' vectors, or lists.
#'
#' @param x numeric vector (or one-dimensional table) of non-negative values
#'   determining the rectangle sizes. `NA`s and zeros have no area and are
#'   left out.
#' @param groups optional grouping variable. Values sharing the same group are
#'   placed within a common enclosing region. A list sets the appearance
#'   of the group regions as well: it holds the grouping variable (element
#'   `by`, or the one unnamed element) and the elements `area` and
#'   `labels`, which follow the conventions of the arguments `area` and
#'   `labels`, e.g.
#'   `groups = list(grp, area = list(border = "black", lwd = 2))`. By
#'   default, group names are used as labels when more than one group is
#'   present. Vectors in `area` and `labels` refer to the groups in the order
#'   of their levels, resp. in alphabetical order. Values without a group
#'   (`NA`) are left out.
#' @param area controls the appearance of individual rectangles.
#'   \itemize{
#'     \item `NULL` or `TRUE`: use defaults.
#'     \item `FALSE` or `NA`: suppress rectangle fill.
#'     \item Atomic vector: interpreted as `col`.
#'     \item List: graphical parameters `col`, `border`, and `lwd`.
#'   }
#'   All of them are recycled along `x`. The default colors come from the
#'   palette of the theme (see [theme]): one color for each rectangle, or, with
#'   more than one group, one for each group, getting lighter with decreasing
#'   size.
#' @param labels controls the labels of individual rectangles.
#'   \itemize{
#'     \item `NULL` or `TRUE`: use default labels (`names(x)`).
#'     \item `FALSE` or `NA`: suppress labels.
#'     \item Character vector: interpreted as label text.
#'     \item List: label properties `text`, `col`, and `cex`.
#'   }
#'   All of them are recycled along `x`. By default, `col` is black or white,
#'   whichever contrasts better with the rectangle.
#' @param main main title of the plot.
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/
#'   `NULL`, a string, or a named list for [stamp()].
#' @param ... additional graphical parameters passed to
#'   `.applyParFromDots()`.
#'
#' @details
#' Individual rectangles are sized according to the values in `x`. When
#' `groups` is supplied, a treemap is first constructed for the groups,
#' and each group's area is then subdivided among its members.
#'
#' The arguments `area` and `labels` - and their counterparts in a
#' `groups` list - provide a flexible interface for controlling the
#' appearance of the plot while keeping the main function signature compact.
#'
#' @return Invisibly returns a list with an element for each group, the largest
#' first, containing the coordinates of the group centre (`groups`), the
#' centres of its rectangles (`child`), and the rectangles themselves (`rect`):
#' a data frame with the columns `id`, `x0`, `y0`, `x1`, `y1` and `value`. They
#' may be used to add further text or to highlight single rectangles.
#'
#' @examples
#' x <- c(A = 6, B = 5, C = 4, D = 3, E = 2, F = 1)
#'
#' plotTreemap(x)
#'
#' # one color, labels with values, text size following the area
#' plotTreemap(x,
#'   area   = "steelblue",
#'   labels = list(text = paste0(names(x), "\n", fm(x / sum(x), fmt = "%",
#'                                                  digits = 0)),
#'                 cex  = 0.6 + sqrt(x / max(x))),
#'   main   = "Shares")
#'
#' # groups: one color each, shaded by size
#' pop <- setNames(state.x77[, "Population"], state.abb)
#'
#' plotTreemap(pop, groups = state.region,
#'   labels = list(cex = pmax(0.4, 2 * sqrt(pop / max(pop)))),
#'   main   = "US population by state, 1975")
#'
#' # appearance of the groups; vectors follow the levels of state.region
#' plotTreemap(pop,
#'   groups = list(state.region,
#'                 area   = list(border = "grey30", lwd = 3),
#'                 labels = list(text = c("NE", "S", "NC", "W"),
#'                               col = "grey30", cex = 2)),
#'   area   = list(col = "grey92", border = "grey70"),
#'   labels = FALSE)
#'
#' # colors for a second variable: income per capita
#' income <- state.x77[, "Income"]
#'
#' plotTreemap(pop, groups = list(state.region, labels = FALSE),
#'   area   = findCol(income, col = pal("steelblue-white", n = 20)[20:1]),
#'   labels = list(cex = 0.7),
#'   main   = "Population (area) and income (color)")
#'
#' # outlines only, adding text by means of the returned coordinates
#' z <- plotTreemap(x, groups = c(1, 1, 1, 2, 2, 2), area = FALSE,
#'                  labels = FALSE)
#' for (g in z)
#'   text(g$child, labels = rownames(g$child), col = "firebrick", font = 2)
#'
#' # highlight a rectangle
#' with(subset(z[["1"]]$rect, id == "B"),
#'      rect(x0, y0, x1, y1, border = "firebrick", lwd = 3))
#'
#' # A one-dimensional table, with the largest category highlighted
#' n <- table(mtcars$cyl)
#' plotTreemap(n,
#'             area = ifelse(n == max(n), "#006D70", "#DCE9E7"),
#'             labels = sprintf("%s cylinders\n%d cars", names(n), n),
#'             stamp = FALSE, main = "Cars in mtcars by cylinder count")
#' 
#' # Use the returned centres to label just the largest state in each region
#' pop <- setNames(state.x77[, "Population"], state.abb)
#' top <- pop == ave(pop, state.region, FUN = max)
#' share <- pop / ave(pop, state.region, FUN = sum)
#' z <- plotTreemap(pop, 
#'   groups = list(by = state.region, labels = FALSE),
#'   area = ifelse(top, "#134968", "#DAE7EE"),
#'   labels = FALSE, stamp = FALSE, 
#'   main = "Most populous state and its share of regional population, 1975"
#' )
#' 
#' for (region in names(z)) {
#'   xy <- z[[region]]$child
#'   id <- rownames(xy)
#'   i <- which.max(pop[id])
#'   text(xy[i, 1], xy[i, 2],
#'        sprintf("%s\n%.0f%%", id[i], 100 * share[id[i]]),
#'        font = 2, col = "white", cex = 0.95)
#' }
#' 
#' # Area shows passenger count. Darker tiles indicate higher survival.
#' # Pool children and adults and omit the crew.
#' tab <- margin.table(Titanic, c(1, 2, 4))
#' tab <- tab[c("1st", "2nd", "3rd"), , ]
#' d <- as.data.frame(margin.table(tab, 1:2))
#' rate <- as.vector(tab[, , "Yes"]) / d$Freq
#' cols <- colorRampPalette(c("#E8F4F0", "#52A69C", "#073952"))(100)
#' 
#' plotTreemap(d$Freq,
#'             groups = list(by = d$Class, labels = FALSE,
#'                           area = list(border = "white", lwd = 6)),
#'             area = findCol(rate, col = cols, minX = 0, maxX = 1),
#'             labels = list(text = sprintf("%s / %s\nn = %d\n%.0f%%",
#'                                          d$Class, d$Sex, d$Freq, 100 * rate),
#'                           cex = 0.67 + 0.46 * sqrt(d$Freq / max(d$Freq))),
#'             stamp = FALSE, main = "Titanic passengers  |  Area = count, darker = higher survival")
#'
#' 
#' @family plot.special  
#' @concept frequency-table
#'
#'
#' @export
plotTreemap <- function(
    # DATA
    x,
    groups = NULL,

    # LABELS
    main = NULL,

    # FEATURES
    area   = NULL,
    labels = NULL,

    # FRAMEWORK
    stamp = .useTheme,
    ...
) {
  
  # NULL, "", NA and FALSE all mean "no title"; resolved first, because
  # .marTop() reads NULL as a title present
  main <- .resolveTitle(main)
  
  .withGraphicsState({
    
    .applyParFromDots(...)
    
    # groups: the grouping variable, or a list with the variable and the
    # appearance of the group regions
    groupSpec   <- .valueSpec(groups, "by", list(area = NULL, labels = NULL),
                              arg = "groups")
    groups      <- groupSpec$by
    groupArea   <- groupSpec$area
    groupLabels <- groupSpec$labels
    
    if(is.null(groups))
      groups <- rep(1, length(x))
    
    if(!is.numeric(x))
      stop("'x' must be numeric", call. = FALSE)
    
    if(length(groups) != length(x))
      stop("'groups' must have the same length as 'x'", call. = FALSE)
    
    # a plain vector: tables would be handled by their own methods below
    x      <- stats::setNames(as.vector(x), names(x))
    groups <- droplevels(as.factor(groups))
    
    # an explicit NA category, as in table(useNA = "ifany")
    if(!is.null(names(x)))
      names(x)[is.na(names(x))] <- "<NA>"
    levels(groups)[is.na(levels(groups))] <- "<NA>"
    
    if(any(x < 0 | is.infinite(x), na.rm = TRUE))
      stop("'x' must contain finite, non-negative values", call. = FALSE)
    
    # keep those with an area, group by group, the largest first
    ord <- order(groups, -x)
    ord <- ord[!is.na(x[ord]) & x[ord] > 0 & !is.na(groups[ord])]
    
    if(!length(ord))
      stop("'x' contains no positive values", call. = FALSE)
    
    # brings a property given along x to the order of drawing
    sorted <- function(z)
      if(is.null(z)) NULL else rep_len(z, length(x))[ord]
    
    area <- .resolveArea(
      area,
      defaults = list(
        col    = .treemapCol(x, groups, ord),
        border = "white",
        lwd    = 1
      ),
      invisible = list(col = NA, border = "grey50")
    )
    area <- lapply(area, sorted)
    
    labels <- .resolveLabels(
      labels,
      defaults = list(
        text = names(x),
        col  = NULL,
        cex  = 1
      )
    )
    labels <- if(!is.null(labels$text)) lapply(labels, sorted)
    
    if(!is.null(labels) && is.null(labels$col))
      labels$col <- contrastCol(area$col)
    
    # groups by level, as given by the user
    lvls <- levels(groups)
    
    groupArea <- .resolveArea(
      groupArea,
      defaults = list(
        col    = NA,
        border = if(all(is.na(area$col))) "grey50" else "white",
        lwd    = 5
      ),
      invisible = list(border = NA)
    )
    groupArea <- lapply(groupArea, rep_len, length(lvls))
    
    # identify unnamed values by their position
    if(is.null(names(x))) names(x) <- seq_along(x)
    
    x      <- x[ord]
    groups <- groups[ord]
    
    # group rectangles
    
    zg <- .sqMap(
      sort(
        tapply(x, groups, sum),
        decreasing = TRUE
      )
    )
    
    # from the order of the levels to the order of display
    toDisplay <- function(z) z[match(rownames(zg), lvls)]
    
    groupArea <- lapply(groupArea, toDisplay)
    
    groupLabels <- .resolveLabels(
      groupLabels,
      defaults = list(
        text = if(nrow(zg) > 1) lvls else NA,
        # shining through beneath the labels of the rectangles
        col  = addOpacity(contrastCol(area$col[match(lvls, groups)]),
                          if(is.null(labels)) 0.6 else 0.25),
        cex  = 3
      )
    )
    
    if(!is.null(groupLabels))
      groupLabels <- lapply(groupLabels, function(z)
        toDisplay(rep_len(z, length(lvls))))
    
    tm <- cbind(
      zg[, 1:2],
      xs = zg$x1 - zg$x0,
      ys = zg$y1 - zg$y0
    )
    
    gmidpt <- data.frame(
      x = apply(zg[, c("x0", "x1")], 1, mean),
      y = apply(zg[, c("y0", "y1")], 1, mean)
    )
    
    canvas(
      c(0, 1),
      xpd = TRUE,
      asp = NA,
      main = main,
      mar = c(
        2.1,
        2.1,
        .marTop(main),
        2.1
      )
    )
    
    res <- vector("list", nrow(zg))
    
    for(i in seq_len(nrow(zg))) {
      
      idx <- groups == rownames(zg)[i]
      
      xg.rect <- .sqMap(
        sort(
          x[idx],
          decreasing = TRUE
        )
      )
      
      xg.rect[, c(1, 3)] <-
        xg.rect[, c(1, 3)] * tm[i, "xs"] + tm[i, "x0"]
      
      xg.rect[, c(2, 4)] <-
        xg.rect[, c(2, 4)] * tm[i, "ys"] + tm[i, "y0"]
      
      .plotSqMap(
        xg.rect,
        col    = area$col[idx],
        border = area$border[idx],
        lwd    = area$lwd[idx],
        add    = TRUE
      )
      
      res[[i]] <- list(
        groups = gmidpt[i, ],
        child = cbind(
          x = apply(xg.rect[, c("x0", "x1")], 1, mean),
          y = apply(xg.rect[, c("y0", "y1")], 1, mean)
        ),
        rect = data.frame(
          id    = names(x)[idx],
          xg.rect[, c("x0", "y0", "x1", "y1")],
          value = unname(x[idx]),
          row.names = NULL
        )
      )
    }
    
    names(res) <- rownames(zg)
    
    .plotSqMap(
      zg,
      col    = groupArea$col,
      border = groupArea$border,
      lwd    = groupArea$lwd,
      add    = TRUE
    )
    
    if(!is.null(groupLabels)) {
      
      text(
        x = apply(zg[, c("x0", "x1")], 1, mean),
        y = apply(zg[, c("y0", "y1")], 1, mean),
        labels = groupLabels$text,
        col    = groupLabels$col,
        cex    = groupLabels$cex
      )
      
    }
    
    # the labels of the rectangles come last, on top of borders and group names
    if(!is.null(labels)) {
      
      # by position, as a group name may be empty
      for(g in seq_along(res)) {
        idx <- groups == rownames(zg)[g]
        text(
          res[[g]]$child,
          labels = labels$text[idx],
          col    = labels$col[idx],
          cex    = labels$cex[idx]
        )
      }
      
    }
    
  }, stamp = stamp)
  
  invisible(res)
  
}


# == internal helper functions =============================================

# Default colors along x: the theme palette, one color for each element, or one
# for each group, lightened from the largest to the smallest member. 'ord' sorts
# x by group and decreasing size.
.treemapCol <- function(x, groups, ord) {
  
  col <- rep(NA_character_, length(x))
  one <- nlevels(groups) < 2L
  
  base <- pal(getTheme()$palette, n = if(one) length(ord) else nlevels(groups))
  base <- as.character(base)
  
  if(one) {
    col[ord] <- lighten(base, 0.25)
    
  } else {
    for(i in seq_len(nlevels(groups))) {
      k <- ord[as.integer(groups[ord]) == i]
      # a group without any area left keeps its color, but has no members
      if(!length(k)) next
      col[k] <- mapply(lighten, base[i],
                       seq(0.15, 0.6, length.out = length(k)))
    }
  }
  
  col
}


.resolveLabels <- function(x, defaults) {
  
  if(isFALSE(x) || isNA(x))
    return(NULL)
  
  if(is.null(x) || isTRUE(x))
    return(defaults)
  
  if(is.character(x))
    return(modifyList(
      defaults,
      list(text = x)
    ))
  
  if(is.list(x))
    return(modifyList(defaults, x))
  
  stop("invalid label specification")
  
}


.resolveArea <- function(x, defaults,
                         invisible = list(col = NA)) {
  
  if(isFALSE(x) || isNA(x))
    return(modifyList(defaults, invisible))
  
  if(is.null(x) || isTRUE(x))
    return(defaults)
  
  if(is.atomic(x) && !is.list(x))
    return(modifyList(
      defaults,
      list(col = x)
    ))
  
  if(is.list(x))
    return(modifyList(defaults, x))
  
  stop("invalid area specification")
  
}


.sqMap <- function(x) {
  
  .calcsqmap <- function(z, x0 = 0, y0 = 0, x1 = 1, y1 = 1, lst=list()) {
    
    cz <- cumsum(z$area)/sum(z$area)
    n <- which.min(abs(log(max(x1/y1, y1/x1) * sum(z$area) * ((cz^2)/z$area))))
    more <- n < length(z$area)
    a <- c(0, cz[1:n])/cz[n]
    if (y1 > x1) {
      lst <- list( data.frame(idx=z$idx[1:n],
                              x0=x0 + x1 * a[1:(length(a) - 1)],
                              y0=rep(y0, n), x1=x0 + x1 * a[-1], 
                              y1=rep(y0 + y1 * cz[n], n)))
      if (more) {
        lst <- append(lst, Recall(z[-(1:n), ], x0, y0 + y1 * cz[n], 
                                  x1, y1 * (1 - cz[n]), lst))
      }
    } else {
      lst <- list( data.frame(idx=z$idx[1:n],
                              x0=rep(x0, n), y0=y0 + y1 * a[1:(length(a) - 1)],
                              x1=rep(x0 + x1 * cz[n], n), y1=y0 + y1 * a[-1]))
      if (more) {
        lst <- append(lst, Recall(z[-(1:n), ], x0 + x1 * cz[n], 
                                  y0, x1 * (1 - cz[n]), y1, lst))
      }
    }
    
    lst
    
  }
  
  if(is.null(names(x))) names(x) <- seq_along(x)
  x <- data.frame(idx=names(x), area=x)
  
  res <- do.call(rbind, .calcsqmap(x))
  rownames(res) <- make.unique(x$idx)
  
  return(res[,-1])
  
}


.plotSqMap <- function(z, col = NULL, border=NULL, lwd=par("lwd"), add=FALSE){
  
  if(is.null(col)) col <- as.character(z$col)
  
  # plot squarified treemap
  if(!add) canvas(c(0, 1), xpd=TRUE)
  
  for(i in 1:nrow(z)){
    rect(xleft=z[i,]$x0, ybottom=z[i,]$y0, xright=z[i,]$x1, ytop=z[i,]$y1,
         col=col[i], border=rep_len(border, i)[i], lwd=rep_len(lwd, i)[i])
  }
  
}


