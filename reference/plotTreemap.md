# Treemap Plot

Draws a treemap in which the area of each rectangle is proportional to
the corresponding value in `x`. Optionally, rectangles can be grouped
into higher-level regions.

## Usage

``` r
plotTreemap(
  x,
  groups = NULL,
  main = NULL,
  area = NULL,
  labels = NULL,
  stamp = .useTheme,
  ...
)
```

## Arguments

- x:

  numeric vector (or one-dimensional table) of non-negative values
  determining the rectangle sizes. `NA`s and zeros have no area and are
  left out.

- groups:

  optional grouping variable. Values sharing the same group are placed
  within a common enclosing region. A list sets the appearance of the
  group regions as well: it holds the grouping variable (element `by`,
  or the one unnamed element) and the elements `area` and `labels`,
  which follow the conventions of the arguments `area` and `labels`,
  e.g. `groups = list(grp, area = list(border = "black", lwd = 2))`. By
  default, group names are used as labels when more than one group is
  present. Vectors in `area` and `labels` refer to the groups in the
  order of their levels, resp. in alphabetical order. Values without a
  group (`NA`) are left out.

- main:

  main title of the plot.

- area:

  controls the appearance of individual rectangles.

  - `NULL` or `TRUE`: use defaults.

  - `FALSE` or `NA`: suppress rectangle fill.

  - Atomic vector: interpreted as `col`.

  - List: graphical parameters `col`, `border`, and `lwd`.

  All of them are recycled along `x`. The default colors come from the
  palette of the theme (see
  [theme](https://andrisignorell.github.io/pharos/reference/theme.md)):
  one color for each rectangle, or, with more than one group, one for
  each group, getting lighter with decreasing size.

- labels:

  controls the labels of individual rectangles.

  - `NULL` or `TRUE`: use default labels (`names(x)`).

  - `FALSE` or `NA`: suppress labels.

  - Character vector: interpreted as label text.

  - List: label properties `text`, `col`, and `cex`.

  All of them are recycled along `x`. By default, `col` is black or
  white, whichever contrasts better with the rectangle.

- stamp:

  controls the corner stamp. `.useTheme` (default) resolves to
  `getTheme()$stamp`. `TRUE`/`FALSE`/ `NULL`, a string, or a named list
  for
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md).

- ...:

  additional graphical parameters passed to
  [`.applyParFromDots()`](https://andrisignorell.github.io/pharos/reference/graphics-framework.md).

## Value

Invisibly returns a list with an element for each group, the largest
first, containing the coordinates of the group centre (`groups`), the
centres of its rectangles (`child`), and the rectangles themselves
(`rect`): a data frame with the columns `id`, `x0`, `y0`, `x1`, `y1` and
`value`. They may be used to add further text or to highlight single
rectangles.

## Details

The appearance of individual rectangles is controlled through the `area`
and `labels` arguments, that of the groups through the elements `area`
and `labels` of a `groups` list. These accept logical values, vectors,
or lists.

Individual rectangles are sized according to the values in `x`. When
`groups` is supplied, a treemap is first constructed for the groups, and
each group's area is then subdivided among its members.

The arguments `area` and `labels` - and their counterparts in a `groups`
list - provide a flexible interface for controlling the appearance of
the plot while keeping the main function signature compact.

## See also

Other plot.special:
[`plotBinaryTree()`](https://andrisignorell.github.io/pharos/reference/binaryTree.md),
[`plotCirc()`](https://andrisignorell.github.io/pharos/reference/plotCirc.md),
[`plotLift()`](https://andrisignorell.github.io/pharos/reference/plotLift.md),
[`plotMiss()`](https://andrisignorell.github.io/pharos/reference/plotMiss.md),
[`plotPolar()`](https://andrisignorell.github.io/pharos/reference/plotPolar.md),
[`plotPropCI()`](https://andrisignorell.github.io/pharos/reference/plotPropCI.md),
[`plotSankey()`](https://andrisignorell.github.io/pharos/reference/plotSankey.md),
[`plotTernary()`](https://andrisignorell.github.io/pharos/reference/plotTernary.md),
[`plotTimeSeries()`](https://andrisignorell.github.io/pharos/reference/plotTimeSeries.md),
[`plotWeb()`](https://andrisignorell.github.io/pharos/reference/plotWeb.md)

## Examples

``` r
x <- c(A = 6, B = 5, C = 4, D = 3, E = 2, F = 1)

plotTreemap(x)


# one color, labels with values, text size following the area
plotTreemap(x,
  area   = "steelblue",
  labels = list(text = paste0(names(x), "\n", fm(x / sum(x), fmt = "%",
                                                 digits = 0)),
                cex  = 0.6 + sqrt(x / max(x))),
  main   = "Shares")


# groups: one color each, shaded by size
pop <- setNames(state.x77[, "Population"], state.abb)

plotTreemap(pop, groups = state.region,
  labels = list(cex = pmax(0.4, 2 * sqrt(pop / max(pop)))),
  main   = "US population by state, 1975")


# appearance of the groups; vectors follow the levels of state.region
plotTreemap(pop,
  groups = list(state.region,
                area   = list(border = "grey30", lwd = 3),
                labels = list(text = c("NE", "S", "NC", "W"),
                              col = "grey30", cex = 2)),
  area   = list(col = "grey92", border = "grey70"),
  labels = FALSE)


# colors for a second variable: income per capita
income <- state.x77[, "Income"]

plotTreemap(pop, groups = list(state.region, labels = FALSE),
  area   = findCol(income, col = pal("steelblue-white", n = 20)[20:1]),
  labels = list(cex = 0.7),
  main   = "Population (area) and income (color)")


# outlines only, adding text by means of the returned coordinates
z <- plotTreemap(x, groups = c(1, 1, 1, 2, 2, 2), area = FALSE,
                 labels = FALSE)
for (g in z)
  text(g$child, labels = rownames(g$child), col = "firebrick", font = 2)

# highlight a rectangle
with(subset(z[["1"]]$rect, id == "B"),
     rect(x0, y0, x1, y1, border = "firebrick", lwd = 3))


# A one-dimensional table, with the largest category highlighted
n <- table(mtcars$cyl)
plotTreemap(n,
            area = ifelse(n == max(n), "#006D70", "#DCE9E7"),
            labels = sprintf("%s cylinders\n%d cars", names(n), n),
            stamp = FALSE, main = "Cars in mtcars by cylinder count")


# Use the returned centres to label just the largest state in each region
pop <- setNames(state.x77[, "Population"], state.abb)
top <- pop == ave(pop, state.region, FUN = max)
share <- pop / ave(pop, state.region, FUN = sum)
z <- plotTreemap(pop, 
  groups = list(by = state.region, labels = FALSE),
  area = ifelse(top, "#134968", "#DAE7EE"),
  labels = FALSE, stamp = FALSE, 
  main = "Most populous state and its share of regional population, 1975"
)

for (region in names(z)) {
  xy <- z[[region]]$child
  id <- rownames(xy)
  i <- which.max(pop[id])
  text(xy[i, 1], xy[i, 2],
       sprintf("%s\n%.0f%%", id[i], 100 * share[id[i]]),
       font = 2, col = "white", cex = 0.95)
}


# Area shows passenger count. Darker tiles indicate higher survival.
# Pool children and adults and omit the crew.
tab <- margin.table(Titanic, c(1, 2, 4))
tab <- tab[c("1st", "2nd", "3rd"), , ]
d <- as.data.frame(margin.table(tab, 1:2))
rate <- as.vector(tab[, , "Yes"]) / d$Freq
cols <- colorRampPalette(c("#E8F4F0", "#52A69C", "#073952"))(100)

plotTreemap(d$Freq,
            groups = list(by = d$Class, labels = FALSE,
                          area = list(border = "white", lwd = 6)),
            area = findCol(rate, col = cols, minX = 0, maxX = 1),
            labels = list(text = sprintf("%s / %s\nn = %d\n%.0f%%",
                                         d$Class, d$Sex, d$Freq, 100 * rate),
                          cex = 0.67 + 0.46 * sqrt(d$Freq / max(d$Freq))),
            stamp = FALSE, main = "Titanic passengers  |  Area = count, darker = higher survival")


```
