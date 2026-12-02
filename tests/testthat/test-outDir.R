
test_that("outDir returns the configured output directory", {
  
  path <- tempdir()
  old <- options(pharos.outDir = path)
  on.exit(options(old), add = TRUE)
  
  expect_identical(
    outDir(),
    normalizePath(path, winslash = "/")
  )
})


test_that("outDir constructs paths within the output directory", {
  
  path <- tempdir()
  old <- options(pharos.outDir = path)
  on.exit(options(old), add = TRUE)
  
  expect_identical(
    outDir("Figure S1.1"),
    file.path(
      normalizePath(path, winslash = "/"),
      "Figure S1.1"
    )
  )
})


test_that("outDir requires pharos.outDir to be set", {
  
  old <- options(pharos.outDir = NULL)
  on.exit(options(old), add = TRUE)
  
  expect_error(
    outDir("Figure 1"),
    "Output directory not set",
    fixed = TRUE
  )
})


test_that("outDir requires the output directory to exist", {
  
  path <- file.path(
    tempdir(),
    "this-directory-should-not-exist"
  )
  
  old <- options(pharos.outDir = path)
  on.exit(options(old), add = TRUE)
  
  expect_error(
    outDir("Figure 1"),
    "Output directory does not exist",
    fixed = TRUE
  )
})


test_that("outDir validates the option", {
  old <- options(pharos.outDir = c(tempdir(), tempdir()))
  on.exit(options(old), add = TRUE)
  expect_error(outDir(), "single non-empty character string", fixed = TRUE)
})


test_that("outDir validates filename", {
  old <- options(pharos.outDir = tempdir())
  on.exit(options(old), add = TRUE)
  expect_error(outDir(1), "single non-empty character string", fixed = TRUE)
  expect_error(outDir(""), "single non-empty character string", fixed = TRUE)
  expect_error(outDir("/abs/x"), "relative to the output directory", fixed = TRUE)
  expect_error(outDir("nope/Figure 1"), "Subdirectory does not exist", fixed = TRUE)
})



test_that("outDir keeps paths inside the output directory", {
  
  path <- tempfile("outDir-")
  dir.create(file.path(path, "figuren"), recursive = TRUE)
  on.exit(unlink(path, recursive = TRUE), add = TRUE)
  
  old <- options(pharos.outDir = path)
  on.exit(options(old), add = TRUE)
  
  expect_identical(
    outDir("figuren/bericht.csv"),
    file.path(normalizePath(path, winslash = "/"), "figuren/bericht.csv")
  )
  
  expect_error(outDir("../bericht.csv"),         "'..' components", fixed = TRUE)
  expect_error(outDir("figuren/../../x.csv"),    "'..' components", fixed = TRUE)
  expect_error(outDir("C:bericht.csv"),          "relative to the output directory", fixed = TRUE)
  expect_error(outDir("C:/tmp/bericht.csv"),     "relative to the output directory", fixed = TRUE)
  expect_error(outDir("\\\\server/share/x.csv"), "relative to the output directory", fixed = TRUE)
  expect_error(outDir("~/x.csv"),                "relative to the output directory", fixed = TRUE)
})



