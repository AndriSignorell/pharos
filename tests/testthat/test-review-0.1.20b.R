# Regression tests for the second review of pharos 0.1.20.

nullDevice <- function(env = parent.frame()) {
  pdf(NULL, width = 8, height = 7)
  withr::defer(dev.off(), envir = env)
}

test_that("plotTreemap copes with empty groups and unusual names", {
  nullDevice()
  for (a in c(0, NA)) {
    z <- plotTreemap(c(a = a, b = 1, c = 2), groups = c("A", "B", "B"),
                     stamp = FALSE)
    expect_identical(names(z), "B")
  }
  z <- plotTreemap(c(a = 3, b = 1, c = 2), groups = c("", "B", "B"),
                   stamp = FALSE)
  expect_setequal(names(z), c("", "B"))
  z <- plotTreemap(table(c("a", NA), useNA = "ifany"), stamp = FALSE)
  expect_setequal(z[[1]]$rect$id, c("a", "<NA>"))
  z <- plotTreemap(1:3, groups = addNA(c("u", "u", NA)), stamp = FALSE)
  expect_setequal(names(z), c("u", "<NA>"))
})

test_that("plotTreemap returns the rectangles", {
  nullDevice()
  x <- c(a = 1, b = 5, c = 4, d = 3)
  z <- plotTreemap(x, groups = c("u", "v", "u", "v"), stamp = FALSE)
  r <- do.call(rbind, lapply(z, `[[`, "rect"))
  expect_equal(r$value, unname(x[r$id]))
  # areas are proportional to the values and fill the plot
  expect_equal((r$x1 - r$x0) * (r$y1 - r$y0), r$value / sum(x))
  # unnamed values are identified by their position
  z <- plotTreemap(c(1, 5, 4), stamp = FALSE)
  expect_equal(z[[1]]$rect$id, c("2", "3", "1"))
})

test_that("strPad treats width as minimum and validates pad", {
  expect_equal(strPad("abcdef", 3), "abcdef")
  expect_equal(strPad("x", 6, "ab", "center"), "abxaba")
  expect_equal(strPad(c("a", "bcd"), align = "right"), c("  a", "bcd"))
  expect_no_warning(expect_equal(strPad(character()), character()))
  expect_error(strPad("x", 3, pad = ""), "pad")
})

test_that("normalized Levenshtein stays within 0 and 1", {
  s <- c("", "a", "b", "ab", "abc", "xyz", "kitten")
  for (gap in c(0.25, 1, 3)) for (mismatch in c(0.5, 1, 2, 10)) {
    d <- outer(s, s, Vectorize(function(a, b)
      as.numeric(strDist(a, b, "normlevenshtein", mismatch, gap))))
    expect_true(all(d >= 0 & d <= 1))
    expect_equal(diag(d), rep(0, length(s)))
    expect_equal(d, t(d))
    expect_equal(d[2, 3], 1)
  }
  # default costs: relative to the longer string
  expect_equal(as.numeric(strDist("kitten", "sitting", "normlevenshtein")),
               3 / 7)
  expect_error(strDist("a", "b", gap = -1), "non-negative")
  expect_error(strDist("a", "b", mismatch = Inf), "finite")
})

test_that("strVal accepts missing decimals before an exponent", {
  num <- function(x, ...) strVal(x, output = "numeric", ...)[[1]]
  expect_equal(num("1.e-3", dec = "."), 0.001)
  expect_equal(num("-1.E3 m", dec = "."), -1000)
  expect_equal(num("1,e-3", dec = ","), 0.001)
  # the end of a sentence, not a number
  expect_equal(num("It was 1. Eleven came, 2.e", dec = "."), c(1, 2))
})

test_that("as.CI takes completely named values by name", {
  expected <- data.frame(est = c(1, 10), lci = c(0, 9), uci = c(2, 11))
  l  <- list(a = c(est = 1, lci = 0, uci = 2), b = c(lci = 9, est = 10, uci = 11))
  ci <- as.CI(l)
  expect_equal(as.list(ci), as.list(expected), ignore_attr = TRUE)
  expect_identical(rownames(ci), c("a", "b"))
  m <- as.matrix(expected)[, c("uci", "est", "lci")]
  expect_equal(as.list(as.CI(m)), as.list(expected), ignore_attr = TRUE)
  tab <- tapply(1:2, c("x", "y"), function(i) c(uci = i + 1, est = i, lci = i - 1))
  expect_equal(as.CI(tab)$est, 1:2)
  # by position otherwise
  expect_equal(as.CI(list(c(mean = 1, lower = 0, upper = 2)))$lci, 0)
})

test_that("cartToPol is stable for extreme coordinates", {
  expect_equal(cartToPol(3e200, 4e200)$r / 1e200, 5)
  expect_equal(cartToPol(3e-200, 4e-200)$r / 1e-200, 5)
  expect_equal(cartToPol(3, c(4, NA))$r, c(5, NA))
  expect_equal(cartToPol(-Inf, 1)$r, Inf)
})

test_that("plotFacet draws the x-axis below the last panel of each column", {
  nullDevice()
  panels <- NULL
  local_mocked_bindings(
    .drawAxis = function(side, ...)
      if (side == 1) panels <<- rbind(panels, par("mfg")[1:2]),
    .package = "pharos")
  s <- rep(list(list(x = 1:3, y = 1:3)), 6)
  f <- function(...) NULL
  xAxes <- function(n) {
    panels <<- NULL
    cols <- NULL
    plotFacet(s[seq_len(n)], dim = c(2, 3), FUN = f, stamp = FALSE)
    nrow(panels)
  }
  expect_identical(xAxes(6), 3L)
  expect_identical(xAxes(4), 3L)
  expect_identical(xAxes(2), 2L)
})
