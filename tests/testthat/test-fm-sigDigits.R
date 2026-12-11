# ===========================================================================
# fm(sigDigits = ) and fmCI(sigDigits = )
# ===========================================================================

test_that("sigDigits rounds to significant digits and keeps trailing zeros", {
  expect_identical(
    unclass(fm(c(0.012345, 1, 15.7, 32363), sigDigits = 2)),
    c("0.012", "1.0", "16", "32000"))
  expect_identical(unclass(fm(c(3.14159, 2.71828), sigDigits = 3)),
                   c("3.14", "2.72"))
  expect_identical(unclass(fm(100, sigDigits = 3)), "100")
  expect_identical(unclass(fm(1.5, sigDigits = 4)), "1.500")
})

test_that("the magnitude is taken after rounding", {
  # 9.96 rounds up to 10: two significant digits are "10", not "10.0"
  expect_identical(unclass(fm(9.96, sigDigits = 2)), "10")
  expect_identical(unclass(fm(0.0996, sigDigits = 2)), "0.10")
  expect_identical(unclass(fm(999.7, sigDigits = 3)), "1000")
})

test_that("large values round to a power of ten, with bigMark", {
  expect_identical(unclass(fm(123456, sigDigits = 2, bigMark = "'")),
                   "120'000")
  expect_identical(unclass(fm(32363, sigDigits = 3, bigMark = "'")),
                   "32'400")
})

test_that("negative values, zero, NA and Inf", {
  expect_identical(unclass(fm(c(-0.012345, -1234), sigDigits = 2)),
                   c("-0.012", "-1200"))
  expect_identical(unclass(fm(0, sigDigits = 2)), "0.0")
  expect_identical(unclass(fm(c(1.234, NA), sigDigits = 2, naForm = "-")),
                   c("1.2", "-"))
  expect_identical(unclass(fm(c(Inf, 1.234), sigDigits = 2)),
                   c("Inf", "1.2"))
})

test_that("scientific values get sigDigits - 1 decimals of the mantissa", {
  expect_identical(unclass(fm(1.23456e-12, sigDigits = 3)), "1.23e-12")
  expect_identical(unclass(fm(1.23456e15, sigDigits = 2)), "1.2e+15")
})

test_that("sigDigits works with fmt = '%' and fmt = 'e'", {
  expect_identical(unclass(fm(c(0.12345, 0.0012345), fmt = "%",
                              sigDigits = 2)),
                   c("12%", "0.12%"))
  expect_identical(unclass(fm(12345, fmt = "e", sigDigits = 3)), "1.23e+04")
})

test_that("sigDigits is validated and exclusive with digits", {
  expect_error(fm(1, digits = 1, sigDigits = 2), "either 'digits'")
  expect_error(fm(1, sigDigits = 0), "sigDigits")
  expect_error(fm(1, sigDigits = 1.5), "sigDigits")
  expect_error(fm(1, sigDigits = c(1, 2)), "sigDigits")
  expect_error(fm(0.01, fmt = "p", sigDigits = 2), "not available")
  expect_error(fm(1e6, fmt = "eng", sigDigits = 2), "not available")
})

test_that("sigDigits reaches matrix, table and data frame methods", {
  m <- matrix(c(0.012345, 15.7, 32363, 1), 2)
  expect_identical(unclass(fm(m, sigDigits = 2))[, 1], c("0.012", "16"))
  d <- data.frame(a = c(1.234, 5678), b = c(0.01234, 2))
  r <- fm(d, sigDigits = c(2, 3))
  expect_identical(unclass(r$a), c("1.2", "5700"))
  expect_identical(unclass(r$b), c("0.0123", "2.00"))
})

test_that("a Style can carry sigDigits", {
  s <- style(sigDigits = 2, bigMark = "'")
  expect_identical(unclass(fm(c(15.7, 32363), fmt = s)), c("16", "32'000"))
  # digits in the call replaces the Style's sigDigits, and vice versa
  expect_identical(unclass(fm(1.234, fmt = s, digits = 1)), "1.2")
  expect_identical(unclass(fm(1.234, fmt = style(digits = 3), sigDigits = 2)),
                   "1.2")
  expect_error(fm(1.234, fmt = s, digits = 1, sigDigits = 2), "either")
})

test_that("fmCI rounds estimate and bounds at the estimate's position", {
  expect_identical(fmCI(c(15.7, 3.2, 72.0), sigDigits = 2), "16 [3, 72]")
  expect_identical(fmCI(c(4845.4, 4557.0, 5148.7), sigDigits = 2,
                        bigMark = "'"),
                   "4'800 [4'600, 5'100]")
  expect_identical(fmCI(c(0.31, 0.064, 0.90), sigDigits = 2),
                   "0.31 [0.06, 0.90]")
  # without an estimate the larger bound sets the position
  expect_identical(fmCI(c(3.2, 72.0), sigDigits = 2), "[3, 72]")
})

test_that("fmCI with sigDigits works row by row and with missing values", {
  m <- rbind(c(15.7, 3.2, 72.0), c(4845.4, 4557.0, 5148.7))
  expect_identical(unname(fmCI(m, sigDigits = 2)),
                   c("16 [3, 72]", "4800 [4600, 5100]"))
  # a missing estimate leaves the rounding to fm(), element by element
  expect_identical(fmCI(c(NA, 3.21, 72.4), sigDigits = 2, naForm = "-"),
                   "- [3.2, 72]")
  expect_error(fmCI(c(1, 0, 2), sigDigits = 2, digits = 1), "either")
})
