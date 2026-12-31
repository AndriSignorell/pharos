
#' Confidence Interval Objects
#'
#' Converts common confidence interval representations into a standardized
#' object of class `"CI"`. The standardized representation removes the
#' ambiguity between ordinary numeric data and confidence interval data.
#'
#' @param x object to convert or, for `isCI()`, object to test
#' @param estimate name of the data-frame column containing the point estimates
#' @param lower name of the data-frame column containing the lower confidence
#'   limits
#' @param upper name of the data-frame column containing the upper confidence
#'   limits
#' @param ... further arguments passed to methods
#'
#' @details
#' A `"CI"` object is a data frame containing the columns `est`,
#' `lci`, and `uci`. Additional columns are retained and can be used
#' as grouping variables by functions such as [plotDot()].
#'
#' The primary purpose of `as.CI()` is to declare explicitly that an
#' object contains estimates and confidence limits. For example, a numeric
#' matrix with three columns is normally ambiguous: its columns may represent
#' three groups or the estimate, lower limit, and upper limit. Passing the
#' matrix to `as.CI()` declares that its columns have the latter meaning.
#'
#' Supported inputs are:
#' \itemize{
#'   \item a numeric matrix with exactly three columns, interpreted in the
#'     order `est`, `lci`, and `uci`
#'   \item a data frame containing columns for the estimates and confidence
#'     limits; their names can be specified with `estimate`,
#'     `lower`, and `upper`
#'   \item a list in which every element contains three values representing
#'     `c(est, lci, uci)`
#'   \item an array-like result from [tapply()] in which every cell
#'     contains `c(est, lci, uci)`; its dimensions are converted to
#'     the grouping variables `group1`, `group2`, ..., and empty cells to rows
#'     of `NA`s
#'   \item an existing `"CI"` object, which is returned unchanged
#' }
#'
#' Values, resp. matrix columns, that are completely named `est`, `lci` and
#' `uci` are taken by name, all others by position.
#'
#' The standardized object can be passed directly to [plotDot()] to
#' display the estimates and their confidence intervals. This is particularly
#' useful for matrices, because a bare matrix supplied to `plotDot()` is
#' interpreted as grouped estimates rather than as confidence interval data.
#'
#' @return `as.CI()` returns a data frame of class `"CI"` containing
#'   the columns `est`, `lci`, and `uci`, followed by any
#'   grouping columns; `isCI()` returns a single logical value
#'
#' @examples
#' # matrix containing estimate, lower limit, and upper limit
#' x <- matrix(
#'   c(
#'     10, 20, 30,
#'      8, 18, 28,
#'     12, 22, 32
#'   ),
#'   ncol = 3,
#'   dimnames = list(
#'     c("A", "B", "C"),
#'     c("est", "lci", "uci")
#'   )
#' )
#'
#' ci <- as.CI(x)
#' ci
#' isCI(ci)
#'
#' # display the estimates and confidence intervals
#' plotDot(ci)
#'
#' # data frame using the standard column names
#' d <- data.frame(
#'   est = c(10, 20),
#'   lci = c(8, 18),
#'   uci = c(12, 22),
#'   sex = c("F", "M")
#' )
#'
#' as.CI(d)
#'
#' # data frame using different column names
#' d <- data.frame(
#'   item = c("A", "B"),
#'   estimate = c(10, 20),
#'   lower = c(8, 18),
#'   upper = c(12, 22)
#' )
#'
#' as.CI(
#'   d,
#'   estimate = "estimate",
#'   lower = "lower",
#'   upper = "upper"
#' )
#'
#' # confidence intervals returned by tapply(): every cell holds the
#' # estimate and its limits (as e.g. lumen::meanCI() returns them)
#' meanCI <- function(z) {
#'   ci <- t.test(z)$conf.int
#'   c(est = mean(z), lci = ci[1], uci = ci[2])
#' }
#'
#' xci <- with(
#'   warpbreaks,
#'   tapply(
#'     breaks,
#'     list(wool, tension),
#'     meanCI
#'   )
#' )
#'
#' as.CI(xci)
#' plotDot(as.CI(xci))
#'
#' @seealso [plotDot()], [fmCI()]
#' @concept confidence-interval
#' @export
#'

# ============================================================
# CI objects
# ============================================================

as.CI <- function(x, ...) {
  
  # ----------------------------------------------------------
  # tapply(..., meanCI) result
  # ----------------------------------------------------------
  
  if (is.list(x) &&
      !is.data.frame(x) &&
      !is.null(dim(x)))
    return(.as.CI.tapply(x))
  
  UseMethod("as.CI")
}


# c(est, lci, uci) in this order: completely named vectors are taken by name,
# all others by position
.ciOrder <- function(z) {
  nms <- c("est", "lci", "uci")
  if (!is.null(names(z)) && setequal(names(z), nms)) z[nms] else z
}


# ============================================================
# tapply helper
# ============================================================
.as.CI.tapply <- function(x) {
  
  dm <- dim(x)
  dn <- dimnames(x) %||% vector("list", length(dm))
  
  # combinations without observations are NULL, they become rows of NAs as in
  # tapply() with a scalar function
  cells <- unclass(x)
  cells[lengths(cells) == 0L] <- list(rep(NA_real_, 3L))
  
  if (any(lengths(cells) != 3L))
    stop("Cells must contain (est, lci, uci).")
  
  out <- as.data.frame(do.call(rbind, lapply(cells, .ciOrder)))
  
  names(out) <- c("est", "lci", "uci")
  
  # ---- grouping variables, one for each dimension ------------
  # the first one varies fastest, as in the storage of arrays
  
  groups <- expand.grid(
    Map(function(nam, n) nam %||% as.character(seq_len(n)), dn, dm),
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  names(groups) <- paste0("group", seq_along(dm))
  
  out <- cbind(out, groups)
  
  class(out) <- c("CI", class(out))
  
  out
}


# ============================================================
# matrix
# ============================================================
#' @rdname as.CI
#' @export

as.CI.matrix <- function(x, ...) {
  
  if (!is.numeric(x))
    stop(
      "CI matrix must be numeric."
    )
  
  if (ncol(x) != 3)
    stop(
      "CI matrix must have exactly 3 columns ",
      "(est, lci, uci)."
    )
  
  # columns named est, lci, uci are taken by name, all others by position
  if (!is.null(colnames(x)) && setequal(colnames(x), c("est", "lci", "uci")))
    x <- x[, c("est", "lci", "uci"), drop = FALSE]
  
  out <- as.data.frame(x)
  
  names(out) <- c("est", "lci", "uci")
  
  if (!is.null(rownames(x)))
    rownames(out) <- rownames(x)
  
  class(out) <- c("CI", class(out))
  
  out
}


# ============================================================
# data.frame
# ============================================================
#' @rdname as.CI
#' @export
as.CI.data.frame <- function(
    x,
    estimate = "est",
    lower = "lci",
    upper = "uci",
    ...
) {
  
  est <- x[[estimate]]
  lci <- x[[lower]]
  uci <- x[[upper]]
  
  keep <- setdiff(
    names(x),
    c(estimate, lower, upper)
  )
  
  out <- data.frame(
    est = est,
    lci = lci,
    uci = uci,
    x[keep],
    check.names = FALSE
  )
  
  rownames(out) <- rownames(x)
  
  class(out) <- c("CI", class(out))
  
  out
}


# ============================================================
# list
# ============================================================
#' @rdname as.CI
#' @export
as.CI.list <- function(x, ...) {
  
  if (!all(vapply(x, length, integer(1)) == 3))
    stop(
      "List elements must contain ",
      "(est, lci, uci)."
    )
  
  out <- as.data.frame(
    do.call(rbind, lapply(x, .ciOrder))
  )
  
  names(out) <- c("est", "lci", "uci")
  
  if (!is.null(names(x)))
    rownames(out) <- names(x)
  
  class(out) <- c("CI", class(out))
  
  out
}


# ============================================================
# already ci
# ============================================================
#' @rdname as.CI
#' @export
as.CI.CI <- function(x, ...) {
  x
}


# ============================================================
# default
# ============================================================
#' @rdname as.CI
#' @export
as.CI.default <- function(x, ...) {
  
  stop(
    "Don't know how to convert object of class ",
    sQuote(class(x)[1]),
    " to a CI object."
  )
}


# ============================================================
# helper
# ============================================================

#' @rdname as.CI
#' @export
isCI <- function(x) {
  inherits(x, "CI")
}

