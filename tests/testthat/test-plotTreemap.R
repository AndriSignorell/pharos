# text() calls of a plotTreemap() call: labels, colors and sizes as drawn
treemapText <- function(...) {
  res <- list()
  local_mocked_bindings(
    text = function(x, y = NULL, labels, col, cex, ...)
      res[[length(res) + 1L]] <<- data.frame(labels, col, cex),
    .package = "pharos")
  pdf(NULL)
  on.exit(dev.off(), add = TRUE)
  plotTreemap(..., stamp = FALSE)
  do.call(rbind, res)
}

x <- c(A = 1, B = 5, C = 4, D = 3)
g <- c("u", "v", "u", "v")

test_that("label properties follow their rectangle, not the drawing order", {
  z <- treemapText(x, labels = list(col = c("red", "blue", "green", "black"),
                                    cex = 1:4))
  z <- z[match(names(x), z$labels), ]
  expect_equal(z$col, c("red", "blue", "green", "black"))
  expect_equal(z$cex, 1:4)
})

test_that("group properties follow the levels, not the size of the groups", {
  # v is the larger group and is drawn first
  z <- treemapText(x, labels = FALSE,
                   groups = list(g, labels = list(text = c("U", "V"),
                                                  col = c("red", "blue"))))
  expect_equal(z$labels, c("V", "U"))
  expect_equal(z$col, c("blue", "red"))
})

test_that("values without area are left out", {
  pdf(NULL)
  on.exit(dev.off())
  z <- plotTreemap(c(a = 3, b = NA, c = 0, d = 1), stamp = FALSE)
  expect_identical(rownames(z[[1]]$child), c("a", "d"))
  expect_error(plotTreemap(c(3, -1)), "non-negative")
  expect_error(plotTreemap(c(0, NA)), "no positive")
  expect_error(plotTreemap(1:3, groups = 1:2), "same length")
})

test_that("tables, unnamed and duplicated names are accepted", {
  pdf(NULL)
  on.exit(dev.off())
  expect_no_error(plotTreemap(table(mtcars$cyl), stamp = FALSE))
  expect_no_error(plotTreemap(3:1, stamp = FALSE))
  expect_no_error(plotTreemap(c(a = 3, a = 2, b = 1), stamp = FALSE))
})

test_that("labels contrast with the rectangles by default", {
  z <- treemapText(x, area = c("black", "white", "navy", "yellow"))
  expect_equal(z$col[match(names(x), z$labels)],
               c("white", "black", "white", "black"))
})
