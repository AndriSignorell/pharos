
test_that("the plot region stays for additions and is undone by the next plot", {
  grDevices::pdf(NULL, width = 7, height = 5)
  on.exit(grDevices::dev.off())

  before <- par("mar")
  plotLines(VADeaths)               # widens the right margin for the legend
  expect_false(isTRUE(all.equal(par("mar"), before)))

  seen <- NULL
  .withGraphicsState(seen <- par("mar"), stamp = FALSE)
  expect_equal(seen, before)
})

test_that("margins set by the user in between are respected", {
  grDevices::pdf(NULL, width = 7, height = 5)
  on.exit(grDevices::dev.off())

  plotLines(VADeaths)
  par(mar = c(2, 2, 2, 2))

  seen <- NULL
  .withGraphicsState(seen <- par("mar"), stamp = FALSE)
  expect_equal(seen, c(2, 2, 2, 2))
})
