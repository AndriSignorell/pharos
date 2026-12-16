
#' Sankey Diagram (Flow Diagram)
#'
#' Draws a Sankey diagram: nodes arranged in stages (columns) and flows
#' between them as ribbons whose width is proportional to their value, as
#' used for money flows, patient pathways or energy balances. The input is
#' either a plain list of flows or, with `paths = TRUE`, one path per row
#' across all stages; stages, node order and colors are derived from it.
#'
#' @param x a data frame. With `paths = FALSE` (default) one row per flow
#'   and three columns: the origin node, the destination node and the
#'   value of the flow (finite, non-negative). The column names do not
#'   matter, only their order. A node may appear as destination in one
#'   stage and as origin in the next. Node names identify nodes globally:
#'   a state that recurs at different stages (e.g. "Healthy" before and
#'   after treatment) needs distinct names, which `labels` can then display
#'   alike. With `paths = TRUE` see there.
#' @param paths `FALSE` (default) reads `x` as a list of flows between
#'   pairs of nodes; the ribbons then merge in each node. `TRUE` reads `x`
#'   as paths: one column per stage holding the node of each stage (any
#'   atomic type, also 0/1 codes), except the column named by `weights`.
#'   Identical paths are summed. Each path stays one ribbon through all
#'   stages, so it keeps the color of its origin (alluvial diagram). Nodes
#'   are identified per stage, so the same value ("Yes") may recur in
#'   several stages; `order`, a named `col` and named `labels` refer to
#'   these values and apply in every stage. The order of a factor's levels
#'   gives the node order. The stage columns must not be named `value`,
#'   `yFrom0`, `yFrom1`, `yTo0` or `yTo1`, which the returned `flows` use.
#' @param weights only with `paths = TRUE`: name or position of the column
#'   of `x` holding the weight of each row (finite, non-negative). `NULL`
#'   (default) counts each row once, so individual records can be passed
#'   directly. A weight column is never guessed, so a numeric 0/1 stage
#'   column is not taken for one.
#' @param stages optional character vector of column headings, one per
#'   stage, e.g. `c("Sources", "Regimes", "Providers")`. With
#'   `paths = TRUE` it defaults to the names of the stage columns. `FALSE`
#'   suppresses the headings.
#' @param order optional character vector of node names giving their
#'   order from top to bottom within each stage. Nodes not listed follow
#'   in the order of their first appearance in `x` (with `paths = TRUE`:
#'   factor levels first), which is the default.
#' @param main main title. `NULL` (default) draws none, unless the theme
#'   sets `autoTitle = TRUE` (see [theme]); the title is then the name of
#'   `x`. `""`, `NA` or `FALSE` always suppress it and compact the top
#'   margin; any other string is used as given.
#' @param col node colors. `.useTheme` (default) gives each stage a hue
#'   from the theme palette and its nodes shades of it. A named vector
#'   (`c(Bund = "darkgreen", ...)`) sets the colors of the named nodes,
#'   an unnamed one is recycled over all nodes in stage order.
#' @param flowCol color of the ribbons: `"source"` (default) takes the
#'   color of the origin node, `"target"` that of the destination node
#'   (with `paths = TRUE`: of the first and last stage). A function gets
#'   the data frame of the flows (the `flows` of the return value, without
#'   coordinates) and returns one color per row, e.g. to highlight
#'   selected paths and grey out the rest. Any other value is recycled
#'   over the flows as colors.
#' @param opacity opacity of the ribbons, between 0 and 1.
#' @param nodeWidth width of the nodes as a fraction of the distance
#'   between two stages, between 0 and 1.
#' @param gap minimal vertical space between the nodes of a stage, as a
#'   fraction of the plot height (non-negative). It applies to the stage
#'   that needs the most room; how the other stages use it, `justify`
#'   decides.
#' @param justify `TRUE` (default) spreads the nodes of every stage over
#'   the full height, so all stages with more than one node are flush at
#'   the top and bottom; stages with few nodes then get wider gaps.
#'   `FALSE` keeps `gap` in every stage and centres the stages
#'   vertically. A stage with a single node is always centred.
#' @param through only with `paths = TRUE`: `TRUE` (default) leads every
#'   path straight through the nodes between the first and last stage, so
#'   it leaves a node at the height where it entered it; ribbons heading
#'   to different destinations may then cross between the stages. `FALSE`
#'   bundles the outgoing ribbons of a node by destination instead, with
#'   fewer crossings, and the paths change their height behind the node.
#' @param border color of a line along the left and right edge of the
#'   nodes, where the ribbons meet them, e.g. `"white"` for a fine
#'   separation; `NA` (default) draws none. The line width follows `lwd`
#'   in `...`. Top and bottom stay open, so the nodes keep exactly the
#'   height of their ribbons.
#' @param labels controls the node labels. `TRUE` (default) draws the
#'   node names, left of the first stage, right of all others. `FALSE`,
#'   `NULL` or `NA` suppress them. A named character vector replaces the
#'   text of the named nodes, e.g.
#'   `c(Healthy.1 = "Healthy", Healthy.2 = "Healthy")`. A named list
#'   overrides arguments of [graphics::text()], e.g.
#'   `list(cex = 0.7, col = "grey30")`.
#' @param values append the node value to the labels: `FALSE` (default)
#'   or `TRUE`, which formats with [fm()]; a list of arguments for [fm()],
#'   e.g. `list(digits = 1, bigMark = "'")`; or a function that turns the
#'   values into strings.
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or
#'   a named list for [stamp()].
#' @param ... further graphical parameters passed to [par()] via the
#'   internal framework.
#'
#' @details
#' With `paths = FALSE`, the stage of a node is the length of the longest
#' directed path that leads to it from a node without incoming flows, so
#' the stages follow from the flows alone. Flows that lead back to an
#' earlier node (cycles) are not supported. With `paths = TRUE`, the stage
#' is the column. Zero flows are dropped, and with them nodes that have no
#' other flows.
#'
#' A flow may skip stages. It is then led through an invisible
#' pass-through node in each stage in between, placed below the real
#' nodes, so that it does not run through a node it has nothing to do
#' with.
#'
#' The height of a node is the larger of its total inflow and total
#' outflow; unequal totals are allowed. Within a node, the ribbons are
#' stacked in the order of the nodes they lead to or come from, ties
#' broken by the node they come from or lead to next, which avoids
#' crossings at the node itself. The order of the nodes within a stage is
#' not optimised; `order` sets it by hand.
#'
#' The left and right margins are widened for the labels of the first
#' and last stage, unless `mar` in `...` sets those sides.
#'
#' @return Invisibly, a list with the data frames `nodes` (name, stage,
#'   inflow, outflow, value = the larger of both, color and the
#'   coordinates of each node), `flows` (the positive flows, or with
#'   `paths = TRUE` the summed paths, with their vertical positions at the
#'   first and last node) and `segments` (one row per drawn ribbon: `id` =
#'   row of `flows`, `step`, `from`, `to` (`NA` for a pass-through node),
#'   `value` and the coordinates `x0`, `x1`, `yFrom0`, `yFrom1`, `yTo0`,
#'   `yTo1`), e.g. for checking balances or adding annotations.
#'
#' @examples
#' # Financing of the Swiss health care system (simplified, CHF bn):
#' # one row per flow - origin, destination, value
#' flows <- data.frame(
#'   from = c("Confederation", "Confederation", "Cantons", "Cantons",
#'            "Municipalities", "Companies", "Companies",
#'            "Households", "Households", "Households",
#'            "State", "State", "Health insurance", "Health insurance",
#'            "Social insurance", "Social insurance",
#'            "Private insurance", "Private insurance",
#'            "Out-of-pocket", "Out-of-pocket"),
#'   to   = c("State", "Health insurance", "State", "Health insurance",
#'            "State", "Health insurance", "Social insurance",
#'            "Health insurance", "Private insurance", "Out-of-pocket",
#'            "Hospitals", "Nursing homes", "Hospitals", "Physicians",
#'            "Hospitals", "Nursing homes", "Hospitals", "Physicians",
#'            "Physicians", "Dentists"),
#'   value = c(5, 2, 9, 2, 4, 7, 2, 18, 8, 12,
#'             12, 6, 14, 15, 2, 3, 4, 4, 7, 5)
#' )
#'
#' plotSankey(flows, stages = c("Sources", "Financing", "Providers"))
#'
#' # own colors for some nodes, ribbons colored by destination, values
#' plotSankey(flows, col = c(Households = "darkgreen", State = "orange"),
#'            flowCol = "target", values = TRUE, border = "white", lwd = 2)
#'
#' # a flow that skips a stage is led around the nodes in between
#' plotSankey(data.frame(from = c("A", "B", "A"), to = c("B", "C", "C"),
#'                       value = c(5, 5, 3)))
#'
#' # the same state at two stages: distinct names, same label
#' path <- data.frame(from = c("Healthy.1", "Healthy.1", "Ill", "Ill"),
#'                    to   = c("Healthy.2", "Ill", "Healthy.2", "Dead"),
#'                    value = c(70, 30, 20, 10))
#' plotSankey(path, labels = c(Healthy.1 = "Healthy", Healthy.2 = "Healthy"))
#'
#' # paths: one row per patient, the ribbons keep their origin to the end
#' set.seed(1)
#' pat <- data.frame(
#'   Diagnosis  = factor(sample(c("PD", "RLS", "None"), 500, TRUE,
#'                              prob = c(2, 2, 6)),
#'                       levels = c("PD", "RLS", "None")),
#'   Specialist = factor(sample(c("Yes", "No"), 500, TRUE),
#'                       levels = c("Yes", "No")),
#'   Treated    = factor(sample(c("Yes", "No"), 500, TRUE),
#'                       levels = c("Yes", "No")))
#' plotSankey(pat, paths = TRUE, values = TRUE)
#'
#' # highlight the paths of treated PD patients, grey out the others
#' plotSankey(pat, paths = TRUE,
#'            flowCol = function(f)
#'              ifelse(f$Diagnosis == "PD" & f$Treated == "Yes",
#'                     "firebrick", "grey70"))
#'
#' # aggregated paths with an explicit weight column
#' agg <- as.data.frame(table(pat), responseName = "n")
#' plotSankey(agg, paths = TRUE, weights = "n")
#'
#' @family plot.special
#' @concept flow-diagram
#' @concept composition
#'
#' @export
plotSankey <- function(
    # DATA
    x,
    paths   = FALSE,
    weights = NULL,

    # LABELS
    stages = NULL,
    main   = NULL,

    # STRUCTURE
    order     = NULL,
    nodeWidth = 0.08,
    gap       = 0.03,
    justify   = TRUE,
    through   = TRUE,

    # STYLE
    col     = .useTheme,
    border  = NA,
    flowCol = "source",
    opacity = 0.4,

    # FEATURES
    labels = TRUE,
    values = FALSE,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {

  mc   <- match.call()
  main <- .resolveTitle(main, default = deparse1(mc$x))

  # --- arguments -----------------------------------------------------------

  .isNum1 <- function(v) is.numeric(v) && length(v) == 1L && is.finite(v)

  if (!isTRUE(paths) && !isFALSE(paths))
    stop("'paths' must be TRUE or FALSE", call. = FALSE)
  if (!isTRUE(justify) && !isFALSE(justify))
    stop("'justify' must be TRUE or FALSE", call. = FALSE)
  if (!isTRUE(through) && !isFALSE(through))
    stop("'through' must be TRUE or FALSE", call. = FALSE)
  if (!.isNum1(nodeWidth) || nodeWidth <= 0 || nodeWidth >= 1)
    stop("'nodeWidth' must be a single number between 0 and 1", call. = FALSE)
  if (!.isNum1(gap) || gap < 0)
    stop("'gap' must be a single non-negative number", call. = FALSE)
  if (!.isNum1(opacity) || opacity < 0 || opacity > 1)
    stop("'opacity' must be a single number between 0 and 1", call. = FALSE)
  if (!is.data.frame(x))
    stop("'x' must be a data frame", call. = FALSE)

  # --- input -> nodes and routes ---------------------------------------------
  # Both input forms are reduced to the same thing: nodes (internal name,
  # key = the name the user refers to, stage) and routes, i.e. the
  # sequence of nodes each flow passes, with its value.

  if (!paths && !is.null(weights))
    stop("'weights' applies only with 'paths = TRUE'; with flows the ",
         "third column of 'x' holds the values", call. = FALSE)

  sk <- if (paths) .sankeyFromPaths(x, weights) else .sankeyFromFlows(x)

  nodes <- sk$nodes
  route <- sk$route
  val   <- sk$value

  if (paths && is.null(stages))
    stages <- sk$stageNames
  if (isFALSE(stages))
    stages <- NULL

  # --- node order ------------------------------------------------------------

  if (!is.null(order)) {
    bad <- setdiff(order, nodes$key)
    if (length(bad))
      stop(gettextf("unknown node(s) in 'order': %s",
                    toString(dQuote(bad, FALSE))), call. = FALSE)
  }
  rank <- match(nodes$key, order)
  rank[is.na(rank)] <- length(order) + which(is.na(rank))
  nodes <- nodes[order(nodes$stage, rank), , drop = FALSE]
  nodes$real <- TRUE

  nStage <- max(nodes$stage)

  if (!is.null(stages) && length(stages) != nStage)
    stop(gettextf("'stages' must hold %d headings, one per stage", nStage),
         call. = FALSE)

  nodes$col <- .sankeyNodeCol(nodes, col)

  # --- segments, pass-through nodes ------------------------------------------
  # Every route is cut into one segment per pair of adjacent stages. A
  # step that skips stages would run straight through the nodes of the
  # stages in between and look like a connection with them; it is led
  # instead through an invisible pass-through node that takes its place in
  # each stage in between, below the real nodes.

  stageOf <- setNames(nodes$stage, nodes$name)
  seg     <- vector("list", length(route))
  pass    <- list()

  for (k in seq_along(route)) {
    r    <- route[[k]]
    full <- r[1L]
    for (j in seq_along(r)[-1L]) {
      s0 <- stageOf[[r[j - 1L]]]
      s1 <- stageOf[[r[j]]]
      if (s1 - s0 > 1L) {
        st  <- (s0 + 1L):(s1 - 1L)
        via <- sprintf("\001%d.%d", k, st)
        pass[[length(pass) + 1L]] <-
          data.frame(name = via, key = NA_character_, stage = st,
                     stringsAsFactors = FALSE)
        full <- c(full, via)
      }
      full <- c(full, r[j])
    }
    n <- length(full)
    seg[[k]] <- data.frame(from = full[-n], to = full[-1L], value = val[k],
                           id = k, step = seq_len(n - 1L),
                           stringsAsFactors = FALSE)
  }
  seg <- do.call(rbind, seg)

  if (length(pass)) {
    pass <- do.call(rbind, pass)
    pass$real <- FALSE
    pass$col  <- NA_character_
    nodes <- rbind(nodes, pass[, names(nodes)])
    nodes <- nodes[order(nodes$stage, !nodes$real), , drop = FALSE]
  }
  rownames(nodes) <- NULL

  nodes$inflow  <- as.vector(tapply(seg$value, factor(seg$to,   nodes$name),
                                    sum, default = 0))
  nodes$outflow <- as.vector(tapply(seg$value, factor(seg$from, nodes$name),
                                    sum, default = 0))
  nodes$value   <- pmax(nodes$inflow, nodes$outflow)

  # --- vertical layout ------------------------------------------------------
  # One common scale for all stages, so that the same value has the same
  # height everywhere. It is set by the stage that needs the most room;
  # with 'justify', every other stage spans the same height, the space
  # left over going into its gaps, so all stages share the same top and
  # bottom edge; otherwise every stage keeps 'gap' and is centred, as is
  # a stage with a single node in any case.

  nPerStage <- tabulate(nodes$stage)
  if (gap * (max(nPerStage) - 1L) >= 1)
    stop("'gap' leaves no room for the nodes; choose a smaller one",
         call. = FALSE)

  perStage <- split(nodes$value, nodes$stage)
  scale <- min(vapply(perStage, function(v)
    (1 - gap * (length(v) - 1)) / sum(v), numeric(1)))

  nodes$y1 <- nodes$y0 <- NA_real_
  for (s in seq_len(nStage)) {
    i <- which(nodes$stage == s)
    h <- nodes$value[i] * scale
    n <- length(i)
    if (justify && n > 1L) {
      g   <- (1 - sum(h)) / (n - 1)
      top <- 1
    } else {
      g   <- gap
      top <- (1 + sum(h) + gap * (n - 1)) / 2
    }
    nodes$y1[i] <- top - c(0, cumsum(h + g)[-n])
    nodes$y0[i] <- nodes$y1[i] - h
  }

  # horizontal layout: stage s spans [s - 1, s - 1 + w]
  w <- nodeWidth
  nodes$x0 <- nodes$stage - 1
  nodes$x1 <- nodes$x0 + w

  # --- ribbon ends ------------------------------------------------------------
  # The nodes are processed stage by stage from left to right, each node
  # first at its entry, then at its exit, so every ordering can build on
  # the positions already fixed upstream:
  # - incoming ribbons are stacked from the top in the order of their
  #   origins, ties (a bundle between the same two nodes) by their position
  #   at the origin, so a bundle never crosses itself between the stages;
  # - outgoing ribbons of a route that passes the node continue its entry
  #   position: with 'through' this is the only key, so a path leaves the
  #   node in the order it entered, however long it is; otherwise the
  #   destination comes first and the entry position breaks ties;
  # - ribbons that start at the node are ordered by the rest of their
  #   route (destination, then the nodes after it), so bundles that
  #   diverge later are already sorted for it.

  pos <- setNames(seq_len(nrow(nodes)), nodes$name)
  seg$iFrom <- pos[seg$from]
  seg$iTo   <- pos[seg$to]
  seg$h     <- seg$value * scale

  # segments of a route are contiguous and in step order (built so above)
  nSeg <- nrow(seg)
  prev <- c(NA_integer_, seq_len(nSeg - 1L))
  prev[seg$step == 1L] <- NA_integer_

  # rank of the remaining route behind each segment (lexicographic)
  futLen <- max(seg$step)
  fut <- vapply(seq_len(futLen), function(d) {
    j <- seq_len(nSeg) + d - 1L
    ok <- j <= nSeg & seg$id[pmin(j, nSeg)] == seg$id
    ifelse(ok, seg$iTo[pmin(j, nSeg)], NA_integer_)
  }, integer(nSeg))
  fut <- matrix(fut, nrow = nSeg)
  seg$fut <- order(do.call(base::order, c(asplit(fut, 2L), list(seg$id))))

  seg$yFrom1 <- seg$yTo1 <- NA_real_
  stackDown <- function(top, h) top - c(0, cumsum(h)[-length(h)])

  for (i in seq_len(nrow(nodes))) {   # nodes are sorted by stage
    inc <- which(seg$iTo == i)
    inc <- inc[order(seg$iFrom[inc], -seg$yFrom1[inc])]
    seg$yTo1[inc] <- stackDown(nodes$y1[i], seg$h[inc])

    out   <- which(seg$iFrom == i)
    entry <- -seg$yTo1[prev[out]]     # NA for ribbons starting here
    out   <- out[if (through) order(entry, seg$fut[out])
                 else order(seg$iTo[out], entry, seg$fut[out])]
    seg$yFrom1[out] <- stackDown(nodes$y1[i], seg$h[out])
  }
  seg$yFrom0 <- seg$yFrom1 - seg$h
  seg$yTo0   <- seg$yTo1   - seg$h

  # a segment leaving a pass-through node starts at its left edge, so the
  # ribbon runs on across the node's width without a break
  seg$x0 <- ifelse(nodes$real[seg$iFrom], nodes$x1[seg$iFrom],
                   nodes$x0[seg$iFrom])
  seg$x1 <- nodes$x0[seg$iTo]

  # ribbon colors refer to the first and last node of the route
  firstNode <- vapply(route, `[`, "", 1L)
  lastNode  <- vapply(route, function(r) r[length(r)], "")
  ribbonCol <- if (is.function(flowCol)) {
    fc <- flowCol(sk$table)
    if (length(fc) != length(route))
      stop(gettextf("'flowCol' must return %d colors, one per flow",
                    length(route)), call. = FALSE)
    fc
  } else switch(
    if (is.character(flowCol) && length(flowCol) == 1L &&
        flowCol %in% c("source", "target")) flowCol else "fixed",
    source = nodes$col[pos[firstNode]],
    target = nodes$col[pos[lastNode]],
    fixed  = rep_len(flowCol, length(route)))
  ribbonCol <- grDevices::adjustcolor(ribbonCol, alpha.f = opacity)

  # --- labels ---------------------------------------------------------------

  real <- nodes[nodes$real, , drop = FALSE]

  # a named character vector gives the displayed text per node
  labText <- real$key
  if (is.character(labels)) {
    if (is.null(names(labels)))
      stop("a character 'labels' must be named by the nodes it relabels, ",
           "e.g. c(Healthy.1 = \"Healthy\")", call. = FALSE)
    bad <- setdiff(names(labels), real$key)
    if (length(bad))
      stop(gettextf("unknown node(s) in 'labels': %s",
                    toString(dQuote(bad, FALSE))), call. = FALSE)
    hit <- real$key %in% names(labels)
    labText[hit] <- labels[real$key[hit]]
    labels <- TRUE
  }

  if (!isFALSE(values)) {
    v <- if (isTRUE(values)) fm(real$value)
    else if (is.function(values)) values(real$value)
    else if (is.list(values)) do.call(fm, c(list(real$value), values))
    else stop("'values' must be TRUE, FALSE, a list of arguments for fm() ",
              "or a function", call. = FALSE)
    labText <- sprintf("%s (%s)", labText, trimws(v))
  }

  drawLabels <- !(isFALSE(labels) || is.null(labels) ||
                    (length(labels) == 1L && !is.list(labels) && is.na(labels)))
  labCex <- if (is.list(labels) && !is.null(labels$cex)) labels$cex else 0.8

  .withGraphicsState({

    .applyParFromDots(...,
                      defaults = list(
                        mar = c(bottom = 1, left = 1, right = 1,
                                top = .marTop(main) + if (is.null(stages)) 0 else 1)
                      ))

    # room for the labels of the outer stages
    if (drawLabels) {
      userMar <- .userMarSides(list(...))
      lineIn  <- par("csi") * par("mex")
      widthLines <- function(s)
        max(strwidth(labText[real$stage == s], units = "inches",
                     cex = labCex)) / lineIn + 0.8
      mar <- par("mar")
      if (!"left" %in% userMar)
        mar[2L] <- max(mar[2L], widthLines(1))
      if (!"right" %in% userMar)
        mar[4L] <- max(mar[4L], widthLines(nStage))
      par(mar = mar)
      .checkMargins()
    }

    plot.new()
    plot.window(xlim = c(0, nStage - 1 + w), ylim = c(0, 1),
                xaxs = "i", yaxs = "i")

    # ribbons first, nodes on top
    for (k in seq_len(nSeg))
      .sankeyRibbon(seg$x0[k], seg$yFrom0[k], seg$yFrom1[k],
                    seg$x1[k], seg$yTo0[k],   seg$yTo1[k],
                    col = ribbonCol[seg$id[k]])

    rect(real$x0, real$y0, real$x1, real$y1,
         col = real$col, border = NA)

    # separating lines on the vertical edges only: a full outline would
    # also cover the top and bottom and so shorten the nodes against their
    # ribbons. lend = "butt" keeps the lines within the node height.
    if (!all(is.na(border)))
      segments(c(real$x0, real$x1), c(real$y0, real$y0),
               c(real$x0, real$x1), c(real$y1, real$y1),
               col = border, lend = "butt")

    # labels: left of the first stage, right of all others
    if (drawLabels) {
      first <- real$stage == 1L
      bedrock::callIf(
        text, labels,
        defaults = list(
          x      = ifelse(first, real$x0 - 0.02, real$x1 + 0.02),
          y      = (real$y0 + real$y1) / 2,
          labels = labText,
          adj    = NULL,
          pos    = ifelse(first, 2, 4),
          offset = 0.2,
          cex    = labCex,
          col    = "grey20",
          xpd    = NA),
        forbidden = c("x", "y"))
    }

    # stage headings above the nodes
    if (!is.null(stages)) {
      mid <- seq_len(nStage) - 1 + w / 2
      mtext(stages, side = 3, line = 0.4, at = mid, font = 2, cex = 0.85)
    }

    if (nzchar(main))
      title(main = main, line = if (is.null(stages)) 1 else 2.2)

  }, stamp = stamp)

  # flows with the positions at the first and last node of their route
  fl    <- sk$table
  first <- which(seg$step == 1L)
  last  <- which(!duplicated(seg$id, fromLast = TRUE))
  fl$yFrom0 <- seg$yFrom0[first][order(seg$id[first])]
  fl$yFrom1 <- seg$yFrom1[first][order(seg$id[first])]
  fl$yTo0   <- seg$yTo0[last][order(seg$id[last])]
  fl$yTo1   <- seg$yTo1[last][order(seg$id[last])]

  real$name <- real$key
  rownames(real) <- if (anyDuplicated(real$name)) NULL else real$name

  sg <- seg[, c("id", "step", "from", "to", "value", "x0", "x1",
                "yFrom0", "yFrom1", "yTo0", "yTo1")]
  sg$from <- nodes$key[seg$iFrom]
  sg$to   <- nodes$key[seg$iTo]
  rownames(sg) <- NULL

  invisible(list(
    nodes    = real[, c("name", "stage", "inflow", "outflow", "value", "col",
                        "x0", "x1", "y0", "y1")],
    flows    = fl,
    segments = sg
  ))
}


# == internal helper functions ==============================================

# Values and weights are returned as double: sums of large integer
# weights would otherwise overflow to NA.
.sankeyCheckValue <- function(v, what) {
  
  if (!is.numeric(v) || !is.null(dim(v)) || 
                any(!is.finite(v)) || any(v < 0))
    stop(gettextf("the %s must be finite, non-negative numbers", what),
         call. = FALSE)
  as.double(v)
}


# Flows between pairs of nodes: one route of length 2 per positive flow,
# stages from the longest path. Node name and key coincide.
.sankeyFromFlows <- function(x) {

  if (ncol(x) < 3L)
    stop("'x' must be a data frame with the columns origin, destination ",
         "and value", call. = FALSE)

  fl <- data.frame(from  = as.character(x[[1L]]),
                   to    = as.character(x[[2L]]),
                   value = .sankeyCheckValue(x[[3L]],
                                             "values (third column of 'x')"),
                   stringsAsFactors = FALSE)

  if (anyNA(fl$from) || anyNA(fl$to) ||
      any(!nzchar(fl$from)) || any(!nzchar(fl$to)))
    stop("origin and destination must be non-empty node names",
         call. = FALSE)

  # zero flows draw nothing; nodes that only have zero flows disappear
  fl <- fl[fl$value > 0, , drop = FALSE]
  if (nrow(fl) == 0L)
    stop("'x' contains no positive flow", call. = FALSE)
  rownames(fl) <- NULL

  name <- unique(c(rbind(fl$from, fl$to)))
  list(nodes = data.frame(name = name, key = name,
                          stage = .sankeyStages(name, fl),
                          stringsAsFactors = FALSE),
       route = unname(Map(c, fl$from, fl$to)),
       value = fl$value,
       table = fl)
}


# Paths across all stages: one column per stage, optionally a weight
# column named by 'weights'. Identical paths are summed. Nodes are
# identified per stage (internal name "stage\002value"), the key is the
# value itself.
.sankeyFromPaths <- function(x, weights = NULL) {

  if (is.null(weights)) {
    st <- x
    w  <- rep(1, nrow(x))
  } else {
    j <- if (is.character(weights) && length(weights) == 1L)
      match(weights, names(x))
    else if (is.numeric(weights) && length(weights) == 1L &&
             weights %in% seq_along(x)) as.integer(weights)
    else NA_integer_
    if (is.na(j))
      stop("'weights' must name a column of 'x', by name or position",
           call. = FALSE)
    w  <- .sankeyCheckValue(x[[j]], "weights (column 'weights' of 'x')")
    st <- x[-j]
  }

  nS <- ncol(st)
  if (nS < 2L)
    stop("with 'paths = TRUE', 'x' needs at least two stage columns",
         call. = FALSE)
  stageNames <- names(st)
  clash <- intersect(stageNames, c("value", "yFrom0", "yFrom1", "yTo0", "yTo1"))
  if (length(clash))
    stop(gettextf(paste("stage column(s) %s: these names are reserved",
                        "for the returned flows; rename them"),
                  toString(dQuote(clash, FALSE))), call. = FALSE)
  if (!all(vapply(st, function(v) is.atomic(v) && is.null(dim(v)), NA)))  
    stop("the stage columns of 'x' must be atomic vectors", call. = FALSE)

  # node order per stage: factor levels, else first appearance
  lev <- lapply(st, function(v)
    if (is.factor(v)) levels(v) else unique(as.character(v)))
  st  <- unname(lapply(st, as.character))
  if (any(vapply(st, function(v) anyNA(v) || any(!nzchar(v)), NA)))
    stop("the stage columns of 'x' must not contain missing or empty ",
         "values; recode them, e.g. as \"unknown\"", call. = FALSE)

  keep <- w > 0
  if (!any(keep))
    stop("'x' contains no path with positive weight", call. = FALSE)
  st <- lapply(st, `[`, keep)
  w  <- w[keep]

  # sum identical paths, in the order of their first appearance; st is
  # unnamed, so no column name can be taken for an argument of paste()
  id  <- do.call(paste, c(st, sep = "\001"))
  u   <- unique(id)
  row <- match(u, id)
  tab <- list2DF(setNames(lapply(st, `[`, row), stageNames))
  tab$value <- as.vector(rowsum(w, factor(id, u)))

  nodes <- do.call(rbind, lapply(seq_len(nS), function(s) {
    key <- intersect(lev[[s]], tab[[s]])
    data.frame(name = paste0(s, "\002", key), key = key, stage = s,
               stringsAsFactors = FALSE)
  }))

  m <- vapply(seq_len(nS), function(s) paste0(s, "\002", tab[[s]]),
              character(nrow(tab)))
  m <- matrix(m, nrow = nrow(tab))

  list(nodes      = nodes,
       route      = lapply(seq_len(nrow(m)), function(i) m[i, ]),
       value      = tab$value,
       table      = tab,
       stageNames = stageNames)
}


# Stage of every node: 1 for nodes without incoming flows, otherwise one
# more than the highest stage among its origins, i.e. the length of the
# longest directed path from a source node (not the shortest). Layered
# topological sort (Kahn): a node gets its stage in the round in which its
# last origin is settled. Nodes left over lie on a cycle, which is an error.
.sankeyStages <- function(nodes, fl) {

  n     <- length(nodes)
  from  <- match(fl$from, nodes)
  to    <- match(fl$to, nodes)
  indeg <- tabulate(to, n)
  stage <- rep(NA_integer_, n)

  cur <- which(indeg == 0L)
  s   <- 1L
  while (length(cur)) {
    stage[cur] <- s
    indeg <- indeg - tabulate(to[from %in% cur], n)
    cur   <- which(indeg == 0L & is.na(stage))
    s     <- s + 1L
  }

  if (anyNA(stage))
    stop("the flows contain a cycle; this implementation supports only ",
         "flows that lead onwards, not back to an earlier node", call. = FALSE)

  stage
}


# Node colors. The theme default gives every stage a hue of the theme
# palette and spreads its nodes over shades of it (dark to light); named
# colors in 'col' replace the nodes with that key (in every stage),
# unnamed ones are recycled.
.sankeyNodeCol <- function(nodes, col) {

  if (!identical(col, .useTheme) && is.null(names(col)))
    return(rep_len(col, nrow(nodes)))

  res <- character(nrow(nodes))
  hue <- pal(getTheme()$palette)
  for (s in unique(nodes$stage)) {
    i    <- which(nodes$stage == s)
    base <- hue[(s - 1L) %% length(hue) + 1L]
    res[i] <- if (length(i) == 1L) base else
      grDevices::colorRampPalette(c(darken(base, 0.35),
                                    lighten(base, 0.35)))(length(i))
  }

  if (!identical(col, .useTheme)) {
    bad <- setdiff(names(col), nodes$key)
    if (length(bad))
      stop(gettextf("unknown node(s) in 'col': %s",
                    toString(dQuote(bad, FALSE))), call. = FALSE)
    hit <- nodes$key %in% names(col)
    res[hit] <- col[nodes$key[hit]]
  }

  res
}


# One ribbon from (x0, [a0, a1]) to (x1, [b0, b1]): the edges follow a
# smooth S-curve (cubic smoothstep), so ribbons leave and enter the nodes
# horizontally.
.sankeyRibbon <- function(x0, a0, a1, x1, b0, b1, col, n = 50) {

  t <- seq(0, 1, length.out = n)
  s <- 3 * t^2 - 2 * t^3
  xx <- x0 + (x1 - x0) * t

  polygon(c(xx, rev(xx)),
          c(a1 + (b1 - a1) * s, rev(a0 + (b0 - a0) * s)),
          col = col, border = NA)
}
