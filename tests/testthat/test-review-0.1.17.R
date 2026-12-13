# Additional edge cases from the second review round (pharos 0.1.17).

test_that("a Bonferroni threshold remains a true strict upper bound", {
  withr::local_options(digits = 7, OutDec = ".", scipen = 0)
  p <- 0.0071428571
  threshold <- 0.05 / 7
  expect_lt(p, threshold)
  for (code in c("p", "p*")) {
    label <- trimws(as.character(fm(p, fmt = code, pThreshold = threshold)))
    expect_match(label, "^<")
    bound <- sub("[[:space:]]+.*$", "", sub("^< *", "", label))
    expect_gt(as.numeric(bound), p)
  }
})

test_that("fmCI uses two significant digits on the percentage scale", {
  withr::local_options(OutDec = ".", scipen = 0)
  expect_equal(fmCI(c(.157, .12, .198), sigDigits = 2, fmt = "%"),
               "16% [12%, 20%]")
})

test_that("fmCI honours the estimate's rounding position in scientific notation", {
  withr::local_options(OutDec = ".", scipen = 0)
  # Accept either scientific or decimal notation.
  label <- fmCI(c(157000000, 120000000, 198000000), sigDigits = 2, bigMark = "")
  fields <- strsplit(label, "[ ,\\[\\]]+", perl = TRUE)[[1L]]
  expect_equal(as.numeric(fields), c(160000000, 120000000, 200000000))
})

test_that("fmCI validates sigDigits before deriving decimal places", {
  expect_error(fmCI(c(15.7, 3.2, 72), sigDigits = 0))
  expect_error(fmCI(c(15.7, 3.2, 72), sigDigits = 2.5))
})

test_that("a reopened device does not inherit a pending margin restore", {
  on_pdf <- function(expr) {
    pdf(NULL, width = 8, height = 7)
    on.exit(dev.off())
    force(expr)
  }
  old <- on_pdf({
    par(mar = rep(3, 4))
    plotLines(1:4, legend = FALSE, stamp = FALSE)
    list(id = dev.cur(), mar = par("mar"))
  })
  on_pdf({
    skip_if_not(identical(old$id, dev.cur()))
    par(mar = old$mar)
    plotECDF(1:4, stamp = FALSE)
    expect_equal(par("mar")[4], old$mar[4])
  })
})

test_that("fmCI decides scientific notation per value, not by the estimate", {
  withr::local_options(OutDec = ".", scipen = 0)
  expect_equal(fmCI(c(950, 820, 1230), sigDigits = 2, sci = 3),
               "950 [820, 1.23e+03]")
  expect_equal(fmCI(c(9996, 9000, 12000), sigDigits = 3, sci = 4),
               "10000 [9000, 1.20e+04]")
})

test_that("fmCI treats a percentage Style like fmt = \"%\"", {
  withr::local_options(OutDec = ".", scipen = 0)
  x <- c(.157, .12, .198)
  direct <- fmCI(x, sigDigits = 2, fmt = "%")
  expect_equal(fmCI(x, sigDigits = 2, fmt = style(fmt = "%")), direct)
  expect_equal(fmCI(x, fmt = style(fmt = "%", sigDigits = 2)), direct)
  # sigDigits in the call replaces the Style's digits, as in fm()
  expect_equal(fmCI(x, sigDigits = 2, fmt = style(fmt = "%", digits = 3)),
               direct)
})
