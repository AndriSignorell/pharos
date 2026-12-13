# Compute Axis Tickmark Locations (For POSIXct Axis)

Compute pretty tickmark locations, the same way as R does internally. By
default, gives the at values which axis.POSIXct(side, x) would use.

## Usage

``` r
axTicksPosixct(side, x, at, format, labels = TRUE, ...)

axTicksDate(side = 1, x, ...)
```

## Arguments

- side:

  see [graphics::axis](https://rdrr.io/r/graphics/axis.html)

- x, at:

  date-time or date object.

- format:

  see [base::strptime](https://rdrr.io/r/base/strptime.html)

- labels:

  either a logical value specifying whether annotations are to be made
  at the tickmarks, or a vector of character strings to be placed at the
  tickpoints

- ...:

  further arguments to be passed from or to other methods

## Value

numeric vector of coordinate values at which axis tickmarks can be
drawn.

## Details

[`graphics::axTicks()`](https://rdrr.io/r/graphics/axTicks.html) has no
implementation for POSIXct axis. This function fills the gap.

## See also

[`graphics::axTicks()`](https://rdrr.io/r/graphics/axTicks.html),
[`graphics::axis.POSIXct()`](https://rdrr.io/r/graphics/axis.POSIXct.html)

Other graphics.layout:
[`abcCoords()`](https://andrisignorell.github.io/pharos/reference/abcCoords.md),
[`axisBreak()`](https://andrisignorell.github.io/pharos/reference/axisBreak.md),
[`isValidPlotRegion()`](https://andrisignorell.github.io/pharos/reference/isValidPlotRegion.md),
[`lineToUser()`](https://andrisignorell.github.io/pharos/reference/lineToUser.md),
[`mar()`](https://andrisignorell.github.io/pharos/reference/mar.md),
[`plotFacet()`](https://andrisignorell.github.io/pharos/reference/plotFacet.md),
[`spreadOut()`](https://andrisignorell.github.io/pharos/reference/spreadOut.md)

## Examples

``` r

with(beaver1, {
  time <- strptime(paste(1990, day, time %/% 100, time %% 100),
                   "%Y %j %H %M")
  plot(time, temp, type = "l") # axis at 4-hour intervals.
  # now label every hour on the time axis
  plot(time, temp, type = "l", xaxt = "n")
  r <- as.POSIXct(round(range(time), "hours"))
  axis.POSIXct(1, at = seq(r[1], r[2], by = "hour"), format = "%H")
  # place the grid
  abline(v=axTicksPosixct(1, at = seq(r[1], r[2], by = "hour"), format = "%H"),
         col="grey", lty="dotted")
})


```
