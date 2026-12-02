
# == test helpers ================================================================

.withDevice <- function(expr) {
  grDevices::pdf(NULL, width = 7, height = 5)
  on.exit(grDevices::dev.off())
  force(expr)
}

d <- seq(as.Date("2011-01-01"), by = "year", length.out = 9)


# == axis specification ==========================================================

test_that("the forms of an axis specification are normalised", {
  expect_identical(.axisSpec(NULL),  list())
  expect_identical(.axisSpec(TRUE),  list())
  expect_identical(.axisSpec(FALSE), list())
  expect_identical(.axisSpec("%"),   list(fmt = "%"))
  expect_identical(.axisSpec(list(digits = 0)), list(digits = 0))
  expect_error(.axisSpec(1), "axis specification")
})

test_that("a spec is split into fm() and axis() arguments", {
  sp <- .withDevice(.splitAxisArgs(list(fmt = "%", digits = 0, las = 1)))
  expect_identical(sp$fmt,  list(fmt = "%", digits = 0))
  expect_identical(sp$axis, list(las = 1))
})

test_that("unknown or abbreviated names warn instead of vanishing", {
  expect_warning(.withDevice(.splitAxisArgs(list(d = 0, big = ","))),
                 "'d', 'big'")
})


# == labels ======================================================================

test_that("numeric ticks are formatted with fm()", {
  # .splitAxisArgs() reads par(), hence the device
  expect_identical(
    as.character(.withDevice(
      .axisLabels(list(fmt = "%", digits = 0), c(0, 0.25, 0.5)))),
    c("0%", "25%", "50%")
  )
  expect_identical(
    as.character(.withDevice(.axisLabels("%", 0.5))),
    as.character(fm(0.5, fmt = "%"))
  )
  expect_identical(.withDevice(.axisLabels(NULL, c(1, 2))), c(1, 2))
})


# == date axis ===================================================================

test_that("date ticks keep their class and lie within the plot region", {
  at <- .withDevice({
    plot.new()
    plot.window(xlim = range(d), ylim = 0:1)
    .axisAt(1, d)
  })

  expect_s3_class(at, "Date")
  expect_true(all(at >= min(d) - 365 & at <= max(d) + 365))
  expect_length(attr(at, "labels"), length(at))
})

test_that("date ticks are labelled by date patterns", {
  at <- .withDevice({
    plot.new()
    plot.window(xlim = range(d), ylim = 0:1)
    .axisAt(1, d)
  })

  expect_match(as.character(.withDevice(.axisLabels("yyyy", at))),
               "^[0-9]{4}$")
  # without a format the labels pretty() chose
  expect_identical(.withDevice(.axisLabels(NULL, at)), attr(at, "labels"))
})

test_that("numeric data use axTicks()", {
  at <- .withDevice({
    plot.new()
    plot.window(xlim = c(0, 10), ylim = 0:1)
    list(.axisAt(1, 1:10), axTicks(1))
  })
  expect_identical(at[[1]], at[[2]])
})


# == plot functions ==============================================================

s <- prop.table(matrix(c(3, 4, 5, 1, 5, 4, 2, 6, 2, 4, 4, 1, 2, 3, 5, 2, 1, 3,
                         5, 2, 1, 3, 4, 5, 2, 1, 3),
                       ncol = 3, dimnames = list(NULL, c("A", "B", "C"))), 1)

test_that("plotLines() accepts xax and yax", {
  expect_no_error(.withDevice(
    plotLines(d, s, yax = list(fmt = "%", digits = 0), xax = "yyyy")))
  expect_no_error(.withDevice(plotLines(s, xax = FALSE, yax = FALSE)))
  # row names are categories: the format does not apply, axis() args do
  expect_no_error(.withDevice(plotLines(VADeaths, xax = list(cex = 0.8))))
})

test_that("plotArea() accepts xax and yax", {
  expect_no_error(.withDevice(
    plotArea(d, s, prop = TRUE, yax = list(fmt = "%", digits = 0),
             xax = "yyyy")))
  expect_no_error(.withDevice(plotArea(WorldPhones, yax = FALSE)))
  # border: default, suppressed, customised with a recycled colour
  expect_no_error(.withDevice(plotArea(WorldPhones, border = FALSE)))
  expect_no_error(.withDevice(
    plotArea(WorldPhones, border = list(col = "white", lwd = 1.5))))
})

test_that("plotXY() accepts xax and yax", {
  expect_no_error(.withDevice(
    plotXY(Income ~ Illiteracy, data.frame(state.x77),
           yax = list(bigMark = "'", digits = 0, las = 1))))
  expect_no_error(.withDevice(plotXY(1:10, (1:10)^2, xax = FALSE)))
})

test_that("the other plot functions accept xax and yax", {
  set.seed(1)
  u <- rnorm(60)
  v <- rnorm(60, 1)
  w <- cbind(u, v)

  pct  <- list(fmt = "%", digits = 0)
  dig1 <- list(digits = 1, las = 1)

  expect_no_error(.withDevice(plotBox(u, yax = dig1)))
  expect_no_error(.withDevice(plotBox(u, yax = FALSE)))
  expect_no_error(.withDevice(plotViolin(u, v, yax = dig1)))
  expect_no_error(.withDevice(plotViolin(u, v, horiz = TRUE, xax = dig1)))
  expect_no_error(.withDevice(plotDensBox(u, xax = dig1)))
  expect_no_error(.withDevice(plotECDF(u, yax = pct, xax = FALSE)))
  expect_no_error(.withDevice(plotECDF(u)))
  expect_no_error(.withDevice(plotMiss(airquality, xax = list(bigMark = "'"))))
  expect_no_error(.withDevice(plotRidge(u, v, xax = dig1)))
  expect_no_error(.withDevice(plotBag(w, xax = FALSE, yax = dig1)))
  expect_no_error(.withDevice(plotBubble(u, v, abs(u) + 1, yax = dig1)))
  expect_no_error(.withDevice(plotDens(u, v, xax = dig1, yax = FALSE)))
  expect_no_error(.withDevice(plotFun(y ~ x^2, yax = pct)))
  expect_no_error(.withDevice(plotQQ(u, xax = dig1, yax = dig1)))

  Lc <- structure(list(p = (0:4) / 4, L = c(0, 0.1, 0.3, 0.6, 1),
                       L.general = c(0, 0.1, 0.3, 0.6, 1)),
                  class = "Lc")
  expect_no_error(.withDevice(plot(Lc, xax = pct, yax = pct)))

  skip_if_not_installed("hexbin")
  expect_no_error(.withDevice(plotHexbin(u, v, xax = dig1, yax = dig1)))
})
