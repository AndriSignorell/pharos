# number of layout rows and their heights used by a plotFreqDist() call
freqDistLayout <- function(...) {
  res <- list(rows = 1L, heights = NULL)
  local_mocked_bindings(
    layout = function(mat, heights = NULL, ...) {
      # layout(1) is the reset on exit
      if (is.null(heights)) return(graphics::layout(mat, ...))
      res <<- list(rows = nrow(mat), heights = heights)
      graphics::layout(mat, heights = heights, ...)
    }, .package = "pharos")
  pdf(NULL, width = 8, height = 7)
  on.exit(dev.off(), add = TRUE)
  plotFreqDist(faithful$eruptions, ...)
  res
}

test_that("suppressed panels leave no empty row", {
  expect_identical(freqDistLayout()$rows, 3L)
  expect_identical(freqDistLayout(hist = NA)$rows, 2L)
  expect_identical(freqDistLayout(boxplot = NA)$rows, 2L)
  expect_identical(freqDistLayout(ecdf = NA)$rows, 2L)
  expect_identical(freqDistLayout(hist = NA, ecdf = NA)$rows, 1L)
  expect_identical(freqDistLayout(hist = NA, boxplot = NA)$rows, 1L)
  expect_identical(freqDistLayout(boxplot = NA, ecdf = NA)$rows, 1L)
})

test_that("heights refer to the panels drawn", {
  expect_equal(freqDistLayout(hist = NA, heights = c(1, 3))$heights, c(1, 3))
  expect_equal(freqDistLayout(hist = NA, heights = 1:3)$heights, 2:3)
  expect_error(freqDistLayout(heights = c(1, 3)), "heights")
})

test_that("suppressing all panels is an error", {
  expect_error(freqDistLayout(hist = NA, boxplot = NA, ecdf = NA),
               "nothing to plot")
})
