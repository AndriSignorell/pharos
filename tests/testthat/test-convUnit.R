
library(testthat)

test_that("basic SI conversions work", {
  expect_equal(
    convUnit(1, "m", "m", Prefix, Units),
    1
  )
  
  expect_equal(
    convUnit(1, "km", "m", Prefix, Units),
    1000
  )
  
  expect_equal(
    convUnit(1, "m", "cm", Prefix, Units),
    100
  )
})

test_that("compound units work", {
  expect_equal(
    convUnit(100, "km/h", "m/s", Prefix, Units),
    27.77778,
    tolerance = 1e-5
  )
  
  expect_equal(
    convUnit(1, "m/s", "km/h", Prefix, Units),
    3.6,
    tolerance = 1e-6
  )
})

test_that("derived units expand correctly", {
  expect_equal(
    convUnit(1, "N", "kg*m/s^2", Prefix, Units),
    1
  )
  
  expect_equal(
    convUnit(1, "Pa", "N/m^2", Prefix, Units),
    1
  )
  
  expect_equal(
    convUnit(1, "J", "kg*m^2/s^2", Prefix, Units),
    1
  )
})

test_that("prefix + power works", {
  expect_equal(
    convUnit(1, "cm2", "m2", Prefix, Units),
    1e-4
  )
  
  expect_equal(
    convUnit(1, "km2", "m2", Prefix, Units),
    1e6
  )
})

test_that("temperature conversion works", {
  expect_equal(
    convUnit(0, "C", "F", Prefix, Units),
    32
  )
  
  expect_equal(
    convUnit(32, "F", "C", Prefix, Units),
    0
  )
  
  expect_equal(
    convUnit(0, "C", "K", Prefix, Units),
    273.15
  )
})

test_that("non-SI units via graph work", {
  expect_equal(
    convUnit(1, "mi", "m", Prefix, Units),
    1609.344,
    tolerance = 1e-6
  )
  
  expect_equal(
    convUnit(1, "bar", "Pa", Prefix, Units),
    1e5,
    tolerance = 1e-6
  )
})

test_that("dimension mismatch throws error", {
  expect_error(
    convUnit(1, "m", "s", Prefix, Units)
  )
})

test_that("unknown unit throws error", {
  expect_error(
    convUnit(1, "foo", "m", Prefix, Units)
  )
})


test_that("prefixes work with derived units", {
  expect_equal(convUnit(1, "kN", "N"), 1000)
  expect_equal(convUnit(1, "J", "kJ"), 0.001)
  expect_equal(convUnit(1013.25, "hPa", "atm"), 1)
  expect_equal(convUnit(1, "kN*m", "kJ"), 1)
  expect_error(convUnit(1, "kN", "kJ"), "dimensionally")
})

test_that("energy units are converted", {
  # used to loop endlessly
  expect_equal(convUnit(1, "Wh", "J"), 3600)
  expect_equal(convUnit(1, "kWh", "MJ"), 3.6)
  expect_equal(convUnit(1, "toe", "MWh"), 11.63)
  expect_equal(convUnit(1, "toe", "cal"), 1e10)
})

test_that("Units holds the defining relations", {
  expect_equal(convUnit(1, "yd", "ft"), 3)
  expect_equal(convUnit(1, "ft", "in"), 12)
  expect_equal(convUnit(1, "mi", "yd"), 1760)
  expect_equal(convUnit(1, "lb", "oz"), 16)
  expect_equal(convUnit(1, "gal", "fl oz"), 128)
  expect_equal(convUnit(1, "a", "w"), 365.25 / 7)
  expect_equal(convUnit(1, "psi", "Pa"), 0.45359237 * 9.80665 / 0.0254^2)
})

test_that("Units is exported and consistent", {
  expect_true(all(c("Units", "Prefix") %in% getNamespaceExports("pharos")))
  expect_identical(dim(Units), c(86L, 5L))
  expect_false(anyDuplicated(Units$uid) > 0)

  # every tabulated factor agrees with the conversion via SI units
  expect_equal(mapply(function(f, t) convUnit(1, f, t), Units$from, Units$to,
                      USE.NAMES = FALSE),
               Units$fact)
})

test_that("own units can be added", {
  own <- rbind(Units[c("from", "to", "fact")],
               data.frame(from = "furlong", to = "m", fact = 201.168))
  expect_equal(convUnit(1, "mi", "furlong", units = own), 8)
})

test_that("prefixes are taken from the prefix table", {
  # every prefix
  for (i in seq_len(nrow(Prefix)))
    expect_equal(convUnit(1, paste0(Prefix$abbr[i], "g"), "g"), Prefix$mult[i])

  own <- rbind(Prefix, data.frame(pref = "myria", abbr = "my", mult = 1e4))
  expect_equal(convUnit(1, "mym", "km", prefix = own), 10)
  expect_error(convUnit(1, "mym", "km"), "Unknown unit")

  # the longest prefix wins, unless it leaves no known unit
  expect_equal(convUnit(1, "dam", "m"), 10)
  expect_equal(convUnit(1, "datm", "atm"), 0.1)
  # units take precedence over prefix + unit
  expect_equal(convUnit(1, "min", "s"), 60)
})
