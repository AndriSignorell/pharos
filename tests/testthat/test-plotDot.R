
.withDevice <- function(expr) {
  grDevices::pdf(NULL, width = 7, height = 5)
  on.exit(grDevices::dev.off())
  force(expr)
}

m <- cbind(Control = c(A = 12, B = 18, C = 28),
           Treatment = c(A = 16, B = 24, C = 35))

test_that("point styles can be recycled over the items", {
  cols <- c("red", "blue")
  expect_no_error(.withDevice(
    plotDot(t(m), pch = list(pch = 21, by = "item", col = cols, bg = cols))))
  # default: over the groups, as before
  expect_no_error(.withDevice(
    plotDot(m, pch = list(pch = 21, col = cols, bg = cols))))
})

test_that("a matrix sets every point and must match items x groups", {
  expect_no_error(.withDevice(
    plotDot(m, pch = list(pch = 21, bg = matrix(c("red", "blue", "green"), 3, 2)))))
  expect_error(.withDevice(plotDot(m, pch = list(col = matrix(1, 2, 2)))),
               "one row per item")
})

test_that("an unknown 'by' is rejected", {
  expect_error(.withDevice(plotDot(m, pch = list(by = "foo"))), "should be one of")
})
