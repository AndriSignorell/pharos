# Regression tests for the review of string, coordinate and plot functions.

onNullDevice <- function(expr) {
  pdf(NULL, width = 8, height = 7)
  on.exit(dev.off(), add = TRUE)
  force(expr)
}

test_that("spherical and polar coordinates survive the round trip", {
  g <- expand.grid(x = c(-2, 0, 1), y = c(-1, 0, 3), z = c(-1.5, 0, 2))
  for (up in c(TRUE, FALSE)) {
    sph <- cartToSph(g$x, g$y, g$z, up = up)
    expect_equal(do.call(sphToCart, c(sph, up = up)), as.list(g),
                 ignore_attr = TRUE)
  }
  expect_equal(do.call(polToCart, cartToPol(g$x, g$y)), as.list(g[1:2]),
               ignore_attr = TRUE)
})

test_that("cartToPol handles NA, origin and recycling", {
  expect_equal(cartToPol(c(-1, NA), 2)$theta, c(atan2(2, -1), NA))
  expect_equal(cartToPol(0, 0), list(r = 0, theta = 0))
  expect_length(cartToPol(-1, 1:3)$theta, 3L)
})

test_that("strDist agrees with adist for arbitrary costs", {
  s <- c("", "a", "ba", "abc", "kitten", "sitting", "aab", "xyz")
  for (gap in c(0.25, 1, 2, 3)) for (mismatch in c(1, 3))
    expect_equal(
      outer(s, s, Vectorize(function(a, b)
        as.numeric(strDist(a, b, gap = gap, mismatch = mismatch)))),
      utils::adist(s, costs = c(ins = gap, del = gap, sub = mismatch)),
      ignore_attr = TRUE)
  expect_equal(as.numeric(strDist("", "", method = "normlevenshtein")), 0)
  expect_equal(as.numeric(strDist("", "ab", method = "normlevenshtein")), 1)
})

test_that("plotCatDist labels unnamed categories by position", {
  r <- onNullDevice(plotCatDist(c(2, 9, 5), type = "freq", stamp = FALSE))
  expect_equal(unlist(as.list(r$freq)), c("1" = 2, "3" = 5, "2" = 9))
  r <- onNullDevice(plotCatDist(c(2, 9, 5), maxCats = 1, stamp = FALSE))
  expect_identical(names(r$freq), "2")
  r <- onNullDevice(plotCatDist(table(c("a", "a", NA), useNA = "ifany"),
                                stamp = FALSE))
  expect_identical(names(r$freq), c("<NA>", "a"))
})

test_that("strVal reads numbers without integer part", {
  num <- function(x, ...) strVal(x, output = "numeric", ...)[[1]]
  expect_equal(num("-.5", dec = "."), -0.5)
  expect_equal(num("p<.05, q = .1", dec = "."), c(0.05, 0.1))
  # no decimal separator, but punctuation
  expect_equal(num("Art.5", dec = "."), 5)
  expect_equal(num("1.2.5", dec = "."), c(1.2, 5))
  expect_equal(num("...5", dec = "."), 5)
  expect_equal(num("-\t2.5", dec = "."), -2.5)
})

test_that("strVal does not depend on OutDec", {
  withr::local_options(OutDec = ",")
  expect_equal(strVal("1,25", output = "numeric")[[1]], 1.25)
  expect_equal(strVal("1.25", dec = ".", output = "numeric")[[1]], 1.25)
  expect_equal(strVal("1,25", output = "numeric", collapse = TRUE), 1.25)
})

test_that("as.CI keeps all grouping variables of tapply", {
  g <- expand.grid(rep(list(c("a", "b")), 4), stringsAsFactors = FALSE)
  ci <- as.CI(tapply(1:16, g, function(i) c(i, i - 1, i + 1)))
  expect_equal(ci$est, 1:16)
  expect_equal(as.list(ci)[paste0("group", 1:4)], as.list(g),
               ignore_attr = TRUE)
})

test_that("as.CI turns empty tapply cells into NA rows", {
  a <- tapply(1:3, list(c("a", "b", "a"), c("x", "x", "y")),
              function(i) c(i, i - 1, i + 1))
  ci <- as.CI(a)
  expect_equal(ci$est, c(1, 2, 3, NA))
  expect_identical(ci$group1, c("a", "b", "a", "b"))
  expect_identical(ci$group2, c("x", "x", "y", "y"))
  expect_no_error(onNullDevice(plotDot(ci)))
})

test_that("strLeft and strRight respect the ends of the string", {
  expect_equal(strRight(rep("abc", 7), 1:7), c("c", "bc", rep("abc", 5)))
  expect_equal(strLeft(rep("abc", 5), -1:-5), c("ab", "a", "", "", ""))
  expect_equal(strRight(rep("abc", 5), -1:-5), c("bc", "c", "", "", ""))
  expect_equal(strLeft(c("abc", "", NA), 9), c("abc", "", NA))
  expect_equal(strRight(c("abc", "", NA), 9), c("abc", "", NA))
})

test_that("strExtractBetween accepts groups and alternations", {
  expect_equal(strExtractBetween("ID:123;", "(ID|NR):", ";"), "123")
  expect_equal(strExtractBetween(c("ID:123;", "NR:45.", "x"), "ID:|NR:", ";|[.]"),
               c("123", "45", NA))
  expect_equal(strExtractBetween(c("a1b", "xy2z"), c("a", "(x)(y)"), c("b", "z")),
               c("1", "2"))
})

test_that("strSplit splits into characters by default", {
  expect_equal(strSplit("abc"), c("a", "b", "c"))
  expect_equal(strSplit(c("ab", NA), fixed = TRUE), list(c("a", "b"), NA_character_))
})

test_that("strTrunc leaves short strings untouched", {
  x <- c("hi!", "...", "Hello\nworld", "end ", NA)
  expect_equal(strTrunc(x, maxLen = 20, wordBound = TRUE), x)
  expect_equal(strTrunc("Hello\nbig world", 11, wordBound = TRUE), "Hello\nbig...")
  expect_equal(strTrunc("----------", 4, wordBound = TRUE), "----...")
})

test_that("plots cope with minimal data", {
  expect_no_error(onNullDevice(plotQQ(5)))
  expect_error(onNullDevice(plotQQ(NA_real_)), "no non-missing")
  d <- data.frame(a = NA, b = 1)
  expect_identical(onNullDevice(plotMiss(d, cluster = TRUE)), 1L)
  m <- rbind(c(3, 7), c(0, 0))
  expect_no_error(onNullDevice(plotPropCI(m)))
  expect_error(onNullDevice(plotPropCI(c(0, 0))), "no observations")
})
