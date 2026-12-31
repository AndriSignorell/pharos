# Regression tests for the review of pharos 0.1.20.

nullDevice <- function(env = parent.frame()) {
  pdf(NULL, width = 8, height = 7)
  withr::defer(dev.off(), envir = env)
}

test_that("plot.BlandAltman draws its points by default", {
  nullDevice()
  seen <- NULL
  local_mocked_bindings(plot = function(x, y, col, ...) {
    seen <<- col
    graphics::plot(x, y, col = col, ...)
  }, .package = "pharos")
  ba <- structure(list(mean = 1:3, diff = c(-1, 0, 1), bias = 0,
                       loaLower = -2, loaUpper = 2, loaLowerCI = c(-3, -1),
                       loaUpperCI = c(1, 3), biasCI = c(-1, 1)),
                  class = "BlandAltman")
  plot.BlandAltman(ba, stamp = FALSE)
  expect_identical(seen, par("col"))
})

test_that("plotDensBox leaves no empty panel", {
  nullDevice()
  rows <- 1L
  local_mocked_bindings(layout = function(mat, ...) {
    rows <<- max(rows, NROW(mat))
    graphics::layout(mat, ...)
  }, .package = "pharos")
  x <- faithful$eruptions
  plotDensBox(x, box = FALSE, stamp = FALSE)
  plotDensBox(x, dens = FALSE, stamp = FALSE)
  expect_identical(rows, 1L)
  plotDensBox(x, stamp = FALSE)
  expect_identical(rows, 2L)
  expect_error(plotDensBox(x, box = FALSE, dens = FALSE), "nothing to plot")
})

test_that("barText assigns colors to the bars of their values", {
  nullDevice()
  m   <- matrix(c(3, 5, 2, 4), 2)
  col <- c("red", "blue", "green", "orange")
  for (horiz in c(TRUE, FALSE)) {
    seen <- NULL
    local_mocked_bindings(boxedText = function(x, labels, col, ...)
      seen <<- rbind(seen, data.frame(labels = c(labels), col = c(col))),
      .package = "pharos")
    b <- barplot(m, beside = TRUE, horiz = horiz)
    barText(m, b, beside = TRUE, horiz = horiz, col = col)
    expect_identical(seen$col[match(c(m), seen$labels)], col)
  }
})

test_that("the box of boxedText follows 'pos', and text is clipped like it", {
  nullDevice()
  plot(1:3, 1:3)
  box <- txt <- NULL
  local_mocked_bindings(
    polygon = function(x, y, ...) box <<- list(x = x, y = y),
    text    = function(x, y, xpd, ...) txt <<- list(x = x, y = y, xpd = xpd),
    .package = "pharos")
  for (pos in 1:4) {
    boxedText(2, 2, "label", pos = pos, xpd = NA)
    expect_true(switch(pos, all(box$y < 2), all(box$x < 2),
                            all(box$y > 2), all(box$x > 2)))
    expect_true(is.na(txt$xpd))
  }
})

test_that("helpers for positions work on logarithmic axes", {
  nullDevice()
  plot(1:100, 1:100, log = "xy")
  expect_equal(lineToUser(0, 1), 10^par("usr")[3])
  expect_equal(lineToUser(0, 4), 10^par("usr")[2])
  expect_equal(abcCoords("topright")$xy,
               list(x = 10^par("usr")[2], y = 10^par("usr")[4]))
  expect_no_error(titleRect("title"))
  # linear axes: unchanged
  plot(1:10)
  u <- par("usr")
  expect_equal(abcCoords("center")$xy, list(x = mean(u[1:2]), y = mean(u[3:4])))
  expect_equal(lineToUser(0:2, 3)[1], u[4])
})

test_that("strAbbr copes with duplicates and NAs", {
  # used to loop endlessly
  expect_equal(strAbbr(c("a", "a"), method = "fix"), c("a", "a"))
  expect_equal(strAbbr(c("apple", "apple", "apricot", NA)),
               c("app", "app", "apr", NA))
  expect_equal(strAbbr(c("a", "a", "abcdef")), c("a", "a", "ab"))
  expect_equal(strAbbr(c("ab", "a", "abc"), method = "fix"), c("ab", "a", "abc"))
  expect_equal(strAbbr(character(0)), character(0))
})

test_that("strPad keeps NAs", {
  expect_equal(strPad(c("a", NA), 3), c("a  ", NA))
  expect_equal(strPad(c("a", NA), 3, align = "center"), c(" a ", NA))
  expect_equal(strPad(NA_character_), NA_character_)
})

test_that("plotHeatmap draws high values dark", {
  nullDevice()
  cols <- NULL
  local_mocked_bindings(rect = function(..., col) cols <<- c(cols, col),
                        .package = "pharos")
  plotHeatmap(matrix(1:2, 1), box = FALSE, stamp = FALSE)
  lum <- colSums(col2rgb(cols))
  expect_gt(lum[1], lum[2])
})

test_that("plots cope with missing values, defaults and minimal data", {
  nullDevice()
  x <- faithful$eruptions
  y <- faithful$waiting
  x[3] <- NA
  expect_no_error(plotDens2D(x, y, stamp = FALSE))
  expect_no_error(plotTimeSeries(ts(replace(1:30, 4, NA)), stamp = FALSE))
  expect_no_error(plotProbDist(c(-4, -1, 4), dnorm, areaLabels = TRUE,
                               stamp = FALSE))
  expect_no_error(plotBinaryTree(1, stamp = FALSE))
  expect_warning(plotXY(1:4, c(1, 3, 2, 4), stamp = FALSE), "loess")
  expect_length(findCol(numeric(0)), 0L)
})
