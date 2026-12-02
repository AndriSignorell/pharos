
#' Construct a Path in the Output Directory
#'
#' Returns the configured output directory or constructs a path to a file
#' within it. The output directory is set through the option
#' \code{pharos.outDir}.
#'
#' This is useful for analysis scripts that create multiple figures or other
#' output files: the output location can be defined once at the beginning of
#' the script and individual functions only need to specify the file name.
#'
#' The configured directory must exist. \code{outDir()} does not create
#' directories.
#'
#' @param filename Optional file name, or relative path within the output
#'   directory. If \code{NULL}, the output directory itself is returned.
#'
#' @return A character string containing the normalized output directory or,
#'   if \code{filename} is supplied, the corresponding file path.
#'
#' @examples
#' \dontrun{
#' options(pharos.outDir = "O:/project/graphics")
#'
#' outDir()
#' outDir("Figure 1")
#'
#' plot(1:10) |>
#'   exportPlot(file = outDir("Figure 1"), width = 20, height = 12)
#' }
#'
#' @export
outDir <- function(filename = NULL) {
  
  path <- getOption("pharos.outDir")
  
  if (is.null(path))
    stop("Output directory not set. Use options(pharos.outDir = ...).",
         call. = FALSE)
  
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path))
    stop("Option 'pharos.outDir' must be a single non-empty character string.",
         call. = FALSE)
  
  if (!dir.exists(path))
    stop(sprintf("Output directory does not exist: %s", path), call. = FALSE)
  
  path <- normalizePath(path, winslash = "/")
  
  if (is.null(filename))
    return(path)
  
  if (!is.character(filename) || length(filename) != 1L ||
      is.na(filename) || !nzchar(filename))
    stop("'filename' must be a single non-empty character string.", call. = FALSE)
  
  # absolute, UNC, home-relative or drive-relative (C:x) paths
  if (grepl("^([/\\\\~]|[A-Za-z]:)", filename))
    stop("'filename' must be relative to the output directory.", call. = FALSE)
  
  if (any(strsplit(filename, "[/\\\\]")[[1L]] == ".."))
    stop("'filename' must not contain '..' components.", call. = FALSE)
  
  res <- file.path(path, filename)
  
  if (!dir.exists(dirname(res)))
    stop(sprintf("Subdirectory does not exist: %s", dirname(res)), call. = FALSE)
  
  res
}