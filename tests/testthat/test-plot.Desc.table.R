# Desc.table objects as DescToolsX::desc() returns them, built by hand so
# that pharos does not need DescToolsX
descTab <- function(tab)
  structure(list(tab = tab, meta = list(xname = "tab")), class = "Desc.table")

nullDevice <- function(env = parent.frame()) {
  grDevices::pdf(NULL)
  dev <- grDevices::dev.cur()
  withr::defer(grDevices::dev.off(dev), envir = env)
}

test_that("one-dimensional tables are drawn, whatever 'which'", {
  nullDevice()
  t1 <- descTab(table(c("a", "b", "b", "c")))
  # ncol() is NULL here: failed with "'length.out' must be a finite number"
  expect_no_error(plot(t1))
  expect_no_error(plot(t1, main = "title", which = 2, col = "red"))
  expect_no_error(plot(t1, main = NA, stamp = FALSE))
  expect_identical(withVisible(plot(t1)), list(value = t1, visible = FALSE))
  # a one-dimensional array, as from tapply()
  expect_no_error(plot(descTab(tapply(1:3, c("a", "b", "c"), sum))))
})

test_that("two-dimensional tables draw every panel", {
  nullDevice()
  t2 <- descTab(margin.table(HairEyeColor, c(1, 2)))
  for (w in 1:5)
    expect_no_error(plot(t2, which = w))
})

test_that("higher dimensions are declined with a message", {
  expect_message(plot(descTab(HairEyeColor)), "not implemented")
})

test_that("the plot methods have no 'verbose' argument", {
  expect_false("verbose" %in% names(formals(plot.Desc.table)))
  expect_false("verbose" %in% names(formals(plot.Desc.qn)))
})

test_that("plotCatDist() draws without warnings", {
  nullDevice()
  x <- c("a", "b", "b", "c")
  for (ty in c("both", "freq", "perc"))
    for (e in c(TRUE, FALSE))
      expect_no_warning(plotCatDist(x, type = ty, ecdf = e))
})
