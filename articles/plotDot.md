# Dot plots with plotDot()

[`plotDot()`](https://andrisignorell.github.io/pharos/reference/plotDot.md)
shows estimates as points on a horizontal scale, optionally with
confidence intervals, arranged in items (rows) and groups (blocks). All
examples use `VADeaths`: death rates per 1000 in Virginia (1940), 5 age
classes × 4 population groups.

``` r

VADeaths
#>       Rural Male Rural Female Urban Male Urban Female
#> 50-54       11.7          8.7       15.4          8.4
#> 55-59       18.1         11.7       24.3         13.6
#> 60-64       26.9         20.3       37.0         19.3
#> 65-69       41.0         30.9       54.6         35.1
#> 70-74       66.0         54.3       71.1         50.0
```

## 1 Data formats

| Input | Interpretation |
|----|----|
| numeric vector, 1-d table | one estimate per item, one group |
| matrix | rows = items, columns = groups, estimates only |
| 3-d array `items × 3 × groups` | estimate, lower, upper limit per group |
| `as.CI(x)` | explicit confidence interval data |

``` r

# vector: one series
plotDot(VADeaths[, "Rural Male"], main = "Rural Male")
```

![](plotDot_files/figure-html/unnamed-chunk-2-1.png)

``` r


# matrix: columns become groups
plotDot(VADeaths)
```

![](plotDot_files/figure-html/unnamed-chunk-2-2.png)

``` r


# transposed: groups become items, age classes become groups
plotDot(t(VADeaths))
```

![](plotDot_files/figure-html/unnamed-chunk-2-3.png)

A matrix with three columns is **always** three groups. Confidence
intervals must be declared with
[`as.CI()`](https://andrisignorell.github.io/pharos/reference/as.CI.md):

``` r

est <- VADeaths[, "Rural Male"]
ci  <- cbind(est = est, lci = est * 0.85, uci = est * 1.15)

plotDot(as.CI(ci), main = "With confidence intervals")
```

![](plotDot_files/figure-html/unnamed-chunk-3-1.png)

From a long data frame, the first extra column defines the items and the
second the groups:

``` r

d <- data.frame(
  age   = rep(rownames(VADeaths), ncol(VADeaths)),
  pop   = rep(colnames(VADeaths), each = nrow(VADeaths)),
  rate  = c(VADeaths),
  lower = c(VADeaths) * 0.85,
  upper = c(VADeaths) * 1.15
)

plotDot(as.CI(d, estimate = "rate", lower = "lower", upper = "upper"))
```

![](plotDot_files/figure-html/unnamed-chunk-4-1.png)

## 2 Structure

`items` replaces the item labels, `gap` sets the space between the
groups (in item rows).

`groups` controls the group headers (drawn only for two or more groups):

| `groups` | Effect |
|----|----|
| `NULL` | names from `x`, bold |
| character vector | own labels, one per group |
| `FALSE` | no headers (their rows remain) |
| `list(labels = , col = , ...)` | labels plus arguments for [`text()`](https://rdrr.io/r/graphics/text.html) |

In the list, `font` (default 2), `cex` (default `par("cex.axis")`),
`col` and `adj` are the usual ones; `col`, `font` and `cex` take one
value per group.

``` r

plotDot(VADeaths, gap = 0.3,
        groups = c("RM", "RF", "UM", "UF"))
```

![](plotDot_files/figure-html/unnamed-chunk-5-1.png)

``` r


plotDot(VADeaths,
        groups = list(font = 1, col = "blue"))
```

![](plotDot_files/figure-html/unnamed-chunk-5-2.png)

## 3 Axes

### x-axis: `xlim`, `xax`

`xax` works like the axis argument of the other plot functions: a string
is the label format, a list mixes
[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md) and
[`axis()`](https://rdrr.io/r/graphics/axis.html) arguments.

``` r

plotDot(VADeaths / 1000, xlim = c(0, 0.08),
        xax = list(fmt = "%", digits = 0, las = 1))
```

![](plotDot_files/figure-html/unnamed-chunk-6-1.png)

### y-axis: `yax`

| `yax` | Effect |
|----|----|
| `NULL`, `TRUE` | default item axis |
| `FALSE` | no item axis (group headers remain) |
| `list(tick = FALSE)` | labels without ticks |
| `list(labels = ...)` | own labels: one per item or one per point |
| `list(labels = FALSE)` | ticks only |
| `list(col.axis = ...)` | label colour (`col` = axis line and ticks) |
| `list(font = 2, cex = 0.8)` | short for `font.axis`, `cex.axis` |
| `list(col.ticks = , tcl = , lwd.ticks = )` | colour, length (negative = outwards), width of the ticks |
| `list(lwd = 0)` | no axis line, ticks remain |

`col.axis`, `font` and `cex` may be vectors: **one value per item**
repeats in every group, **one per point** (items × groups, top to
bottom) sets every label.

``` r

ageCol <- c("lightsteelblue4", "darkred", "darkorange2",
            "goldenrod1", "tan")

plotDot(VADeaths,
        yax = list(tick = FALSE, font = 2, col.axis = ageCol))
```

![](plotDot_files/figure-html/unnamed-chunk-7-1.png)

`axes = FALSE` suppresses both axes and overrides `xax` and `yax`.

## 4 Points

`pch` takes a symbol or a list with `pch`, `col`, `bg`, `cex` and `by`:

- `by = "group"` (default): vectors are recycled over the groups,
- `by = "item"`: vectors are recycled over the items, so each item keeps
  its colour in every group,
- a matrix `items × groups` sets every point individually.

Confidence lines take the colour of their point. `cex` as a direct
argument sets the point size.

``` r

# one colour per group
plotDot(VADeaths,
        pch = list(pch = 21, bg = c("steelblue", "orange", "grey60", "darkred")))
```

![](plotDot_files/figure-html/unnamed-chunk-8-1.png)

``` r


# one colour per item, matching the labels
plotDot(VADeaths, cex = 1.3,
        pch = list(pch = 21, by = "item", bg = ageCol),
        yax = list(tick = FALSE, font = 2, col.axis = ageCol))
```

![](plotDot_files/figure-html/unnamed-chunk-8-2.png)

``` r


# every point individually: highlight the maximum
bg <- matrix("grey80", nrow(VADeaths), ncol(VADeaths))
bg[which.max(VADeaths)] <- "red"
plotDot(VADeaths, pch = list(pch = 21, bg = bg))
```

![](plotDot_files/figure-html/unnamed-chunk-8-3.png)

## 5 Grid, box, title, stamp

`grid`, `box` and `stamp` follow the active theme by default
(`.useTheme`). `TRUE`/`FALSE` switch them, a named list sets the
details. For `grid`: `col`, `lty`, `lwd` for the item lines,
`group.col`, `group.lty`, `group.lwd` for the group separators.

`group.col = NA` removes the group separators only, `grid = FALSE` all
lines.

``` r

plotDot(VADeaths,
        grid = list(col = "grey85", lty = 1, lwd = 2, group.col = "grey30"),
        box = FALSE,
        main = "Death rates in Virginia, 1940")
```

![](plotDot_files/figure-html/unnamed-chunk-9-1.png)

``` r


# item lines only, no group separators
plotDot(VADeaths, grid = list(group.col = NA))
```

![](plotDot_files/figure-html/unnamed-chunk-9-2.png)

Further arguments in `...` go to
[`par()`](https://rdrr.io/r/graphics/par.html). A `mar` with a left
value switches off the automatic widening of the left margin.

## 6 Adding elements

[`plotDot()`](https://andrisignorell.github.io/pharos/reference/plotDot.md)
returns the positions invisibly:

- `ypos`: list of the item positions per group,
- `group_y`: positions of the group headers,
- `sep_y`: positions of the separators.

``` r

pos <- plotDot(VADeaths)

# mean per group as a vertical segment
for (g in seq_along(pos$ypos)) {
  y <- range(pos$ypos[[g]])
  segments(mean(VADeaths[, g]), y[1] - 0.3,
           mean(VADeaths[, g]), y[2] + 0.3, col = "red", lwd = 2)
}
```

![](plotDot_files/figure-html/unnamed-chunk-10-1.png)

## Cheat sheet

``` r

plotDot(
  x,                         # vector | matrix | 3-d array | as.CI(...)
  main   = NULL,             # title
  xlim   = NULL,             # x range
  xax    = "%",              # x format or list(fmt=, digits=, las=, ...)
  yax    = list(tick = FALSE, col.axis = cols, font = 2),   # or FALSE
  axes   = TRUE,             # FALSE: no axes at all
  items  = NULL,
  groups = list(labels = , col = , font = 1),               # or FALSE
  gap    = 1,
  pch    = list(pch = 21, bg = cols, by = "item"),
  cex    = 1.2,
  grid   = list(col = , lty = , lwd = , group.col = NA),    # or FALSE
  box    = TRUE, stamp = FALSE,
  ...                        # par()
)
```
