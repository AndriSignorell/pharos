# Sankey Diagram (Flow Diagram)

Draws a Sankey diagram: nodes arranged in stages (columns) and flows
between them as ribbons whose width is proportional to their value, as
used for money flows, patient pathways or energy balances. The input is
either a plain list of flows or, with `paths = TRUE`, one path per row
across all stages; stages, node order and colors are derived from it.

## Usage

``` r
plotSankey(
  x,
  paths = FALSE,
  weights = NULL,
  stages = NULL,
  main = NULL,
  order = NULL,
  nodeWidth = 0.08,
  gap = 0.03,
  justify = TRUE,
  through = TRUE,
  col = .useTheme,
  border = NA,
  flowCol = "source",
  opacity = 0.4,
  labels = TRUE,
  values = FALSE,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  a data frame. With `paths = FALSE` (default) one row per flow and
  three columns: the origin node, the destination node and the value of
  the flow (finite, non-negative). The column names do not matter, only
  their order. A node may appear as destination in one stage and as
  origin in the next. Node names identify nodes globally: a state that
  recurs at different stages (e.g. "Healthy" before and after treatment)
  needs distinct names, which `labels` can then display alike. With
  `paths = TRUE` see there.

- paths:

  `FALSE` (default) reads `x` as a list of flows between pairs of nodes;
  the ribbons then merge in each node. `TRUE` reads `x` as paths: one
  column per stage holding the node of each stage (any atomic type, also
  0/1 codes), except the column named by `weights`. Identical paths are
  summed. Each path stays one ribbon through all stages, so it keeps the
  color of its origin (alluvial diagram). Nodes are identified per
  stage, so the same value ("Yes") may recur in several stages; `order`,
  a named `col` and named `labels` refer to these values and apply in
  every stage. The order of a factor's levels gives the node order. The
  stage columns must not be named `value`, `yFrom0`, `yFrom1`, `yTo0` or
  `yTo1`, which the returned `flows` use.

- weights:

  only with `paths = TRUE`: name or position of the column of `x`
  holding the weight of each row (finite, non-negative). `NULL`
  (default) counts each row once, so individual records can be passed
  directly. A weight column is never guessed, so a numeric 0/1 stage
  column is not taken for one.

- stages:

  optional character vector of column headings, one per stage, e.g.
  `c("Sources", "Regimes", "Providers")`. With `paths = TRUE` it
  defaults to the names of the stage columns. `FALSE` suppresses the
  headings.

- main:

  main title. `NULL` (default) draws none, unless the theme sets
  `autoTitle = TRUE` (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md));
  the title is then the name of `x`. `""`, `NA` or `FALSE` always
  suppress it and compact the top margin; any other string is used as
  given.

- order:

  optional character vector of node names giving their order from top to
  bottom within each stage. Nodes not listed follow in the order of
  their first appearance in `x` (with `paths = TRUE`: factor levels
  first), which is the default.

- nodeWidth:

  width of the nodes as a fraction of the distance between two stages,
  between 0 and 1.

- gap:

  minimal vertical space between the nodes of a stage, as a fraction of
  the plot height (non-negative). It applies to the stage that needs the
  most room; how the other stages use it, `justify` decides.

- justify:

  `TRUE` (default) spreads the nodes of every stage over the full
  height, so all stages with more than one node are flush at the top and
  bottom; stages with few nodes then get wider gaps. `FALSE` keeps `gap`
  in every stage and centres the stages vertically. A stage with a
  single node is always centred.

- through:

  only with `paths = TRUE`: `TRUE` (default) leads every path straight
  through the nodes between the first and last stage, so it leaves a
  node at the height where it entered it; ribbons heading to different
  destinations may then cross between the stages. `FALSE` bundles the
  outgoing ribbons of a node by destination instead, with fewer
  crossings, and the paths change their height behind the node.

- col:

  node colors. `.useTheme` (default) gives each stage a hue from the
  theme palette and its nodes shades of it. A named vector
  (`c(Bund = "darkgreen", ...)`) sets the colors of the named nodes, an
  unnamed one is recycled over all nodes in stage order.

- border:

  color of a line along the left and right edge of the nodes, where the
  ribbons meet them, e.g. `"white"` for a fine separation; `NA`
  (default) draws none. The line width follows `lwd` in `...`. Top and
  bottom stay open, so the nodes keep exactly the height of their
  ribbons.

- flowCol:

  color of the ribbons: `"source"` (default) takes the color of the
  origin node, `"target"` that of the destination node (with
  `paths = TRUE`: of the first and last stage). A function gets the data
  frame of the flows (the `flows` of the return value, without
  coordinates) and returns one color per row, e.g. to highlight selected
  paths and grey out the rest. Any other value is recycled over the
  flows as colors.

- opacity:

  opacity of the ribbons, between 0 and 1.

- labels:

  controls the node labels. `TRUE` (default) draws the node names, left
  of the first stage, right of all others. `FALSE`, `NULL` or `NA`
  suppress them. A named character vector replaces the text of the named
  nodes, e.g. `c(Healthy.1 = "Healthy", Healthy.2 = "Healthy")`. A named
  list overrides arguments of
  [`graphics::text()`](https://rdrr.io/r/graphics/text.html), e.g.
  `list(cex = 0.7, col = "grey30")`.

- values:

  append the node value to the labels: `FALSE` (default) or `TRUE`,
  which formats with
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md); a
  list of arguments for
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md),
  e.g. `list(digits = 1, bigMark = "'")`; or a function that turns the
  values into strings.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  further graphical parameters passed to
  [`par()`](https://rdrr.io/r/graphics/par.html) via the internal
  framework.

## Value

Invisibly, a list with the data frames `nodes` (name, stage, inflow,
outflow, value = the larger of both, color and the coordinates of each
node), `flows` (the positive flows, or with `paths = TRUE` the summed
paths, with their vertical positions at the first and last node) and
`segments` (one row per drawn ribbon: `id` = row of `flows`, `step`,
`from`, `to` (`NA` for a pass-through node), `value` and the coordinates
`x0`, `x1`, `yFrom0`, `yFrom1`, `yTo0`, `yTo1`), e.g. for checking
balances or adding annotations.

## Details

With `paths = FALSE`, the stage of a node is the length of the longest
directed path that leads to it from a node without incoming flows, so
the stages follow from the flows alone. Flows that lead back to an
earlier node (cycles) are not supported. With `paths = TRUE`, the stage
is the column. Zero flows are dropped, and with them nodes that have no
other flows.

A flow may skip stages. It is then led through an invisible pass-through
node in each stage in between, placed below the real nodes, so that it
does not run through a node it has nothing to do with.

The height of a node is the larger of its total inflow and total
outflow; unequal totals are allowed. Within a node, the ribbons are
stacked in the order of the nodes they lead to or come from, ties broken
by the node they come from or lead to next, which avoids crossings at
the node itself. The order of the nodes within a stage is not optimised;
`order` sets it by hand.

The left and right margins are widened for the labels of the first and
last stage, unless `mar` in `...` sets those sides.

## See also

Other plot.special:
[`plotBinaryTree()`](https://andrisignorell.github.io/pharos/reference/binaryTree.md),
[`plotCirc()`](https://andrisignorell.github.io/pharos/reference/plotCirc.md),
[`plotLift()`](https://andrisignorell.github.io/pharos/reference/plotLift.md),
[`plotMiss()`](https://andrisignorell.github.io/pharos/reference/plotMiss.md),
[`plotPolar()`](https://andrisignorell.github.io/pharos/reference/plotPolar.md),
[`plotPropCI()`](https://andrisignorell.github.io/pharos/reference/plotPropCI.md),
[`plotTernary()`](https://andrisignorell.github.io/pharos/reference/plotTernary.md),
[`plotTimeSeries()`](https://andrisignorell.github.io/pharos/reference/plotTimeSeries.md),
[`plotTreemap()`](https://andrisignorell.github.io/pharos/reference/plotTreemap.md),
[`plotWeb()`](https://andrisignorell.github.io/pharos/reference/plotWeb.md)

## Examples

``` r
# Financing of the Swiss health care system (simplified, CHF bn):
# one row per flow - origin, destination, value
flows <- data.frame(
  from = c("Confederation", "Confederation", "Cantons", "Cantons",
           "Municipalities", "Companies", "Companies",
           "Households", "Households", "Households",
           "State", "State", "Health insurance", "Health insurance",
           "Social insurance", "Social insurance",
           "Private insurance", "Private insurance",
           "Out-of-pocket", "Out-of-pocket"),
  to   = c("State", "Health insurance", "State", "Health insurance",
           "State", "Health insurance", "Social insurance",
           "Health insurance", "Private insurance", "Out-of-pocket",
           "Hospitals", "Nursing homes", "Hospitals", "Physicians",
           "Hospitals", "Nursing homes", "Hospitals", "Physicians",
           "Physicians", "Dentists"),
  value = c(5, 2, 9, 2, 4, 7, 2, 18, 8, 12,
            12, 6, 14, 15, 2, 3, 4, 4, 7, 5)
)

plotSankey(flows, stages = c("Sources", "Financing", "Providers"))


# own colors for some nodes, ribbons colored by destination, values
plotSankey(flows, col = c(Households = "darkgreen", State = "orange"),
           flowCol = "target", values = TRUE, border = "white", lwd = 2)


# a flow that skips a stage is led around the nodes in between
plotSankey(data.frame(from = c("A", "B", "A"), to = c("B", "C", "C"),
                      value = c(5, 5, 3)))


# the same state at two stages: distinct names, same label
path <- data.frame(from = c("Healthy.1", "Healthy.1", "Ill", "Ill"),
                   to   = c("Healthy.2", "Ill", "Healthy.2", "Dead"),
                   value = c(70, 30, 20, 10))
plotSankey(path, labels = c(Healthy.1 = "Healthy", Healthy.2 = "Healthy"))


# paths: one row per patient, the ribbons keep their origin to the end
set.seed(1)
pat <- data.frame(
  Diagnosis  = factor(sample(c("PD", "RLS", "None"), 500, TRUE,
                             prob = c(2, 2, 6)),
                      levels = c("PD", "RLS", "None")),
  Specialist = factor(sample(c("Yes", "No"), 500, TRUE),
                      levels = c("Yes", "No")),
  Treated    = factor(sample(c("Yes", "No"), 500, TRUE),
                      levels = c("Yes", "No")))
plotSankey(pat, paths = TRUE, values = TRUE)


# highlight the paths of treated PD patients, grey out the others
plotSankey(pat, paths = TRUE,
           flowCol = function(f)
             ifelse(f$Diagnosis == "PD" & f$Treated == "Yes",
                    "firebrick", "grey70"))


# aggregated paths with an explicit weight column
agg <- as.data.frame(table(pat), responseName = "n")
plotSankey(agg, paths = TRUE, weights = "n")

```
