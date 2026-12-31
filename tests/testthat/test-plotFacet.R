test_that("plot regions remain equal in size when the device is resized", {
  store <- new.env()
  # recordGraphics() runs again when the plot is replayed
  panel <- function(x, y, col, pch, ...) {
    grDevices::recordGraphics(
      store$pin <- rbind(store$pin, graphics::par("pin")),
      list = list(store = store), env = baseenv())
  }
  samples <- rep(list(list(x = 1:5, y = 1:5)), 6)

  pdf(NULL, width = 11, height = 9)
  dev.control("enable")
  res <- plotFacet(samples, dim = c(3, 2), FUN = panel, stamp = FALSE)
  plt <- recordPlot()
  dev.off()

  # as announced in the result
  expect_equal(store$pin[, 1], rep(res$plot_width_in, 6), tolerance = 1e-6)
  expect_equal(store$pin[, 2], rep(res$plot_height_in, 6), tolerance = 1e-6)

  store$pin <- NULL
  pdf(NULL, width = 7, height = 5)
  on.exit(dev.off())
  replayPlot(plt)

  expect_identical(nrow(store$pin), 6L)
  expect_lt(store$pin[1, 2], res$plot_height_in)
  expect_equal(store$pin[, 1], rep(store$pin[1, 1], 6), tolerance = 1e-6)
  expect_equal(store$pin[, 2], rep(store$pin[1, 2], 6), tolerance = 1e-6)
})
