
#' Split Strings
#'
#' Splits character vectors into substrings. This is a convenience wrapper
#' around [stringi::stri_split_fixed()] and
#' [stringi::stri_split_regex()] with simplified defaults.
#'
#' If the input `x` has length 1, the result is returned as a character
#' vector instead of a list for convenience.
#'
#' @param x a character vector to be split
#' @param split a character string specifying the delimiter (if
#'   `fixed = TRUE`) or a regular expression (if `fixed = FALSE`). The
#'   default `""` splits into single characters.
#' @param fixed logical; if `TRUE`, `split` is treated as a fixed
#'   string. Otherwise, it is interpreted as a regular expression.
#'
#' @return A list of character vectors. If `x` has length 1, a character
#'   vector is returned.
#'
#' @details
#' This function provides a simplified interface to string splitting using
#' the \pkg{stringi} package. It avoids some of the complexity of
#' [base::strsplit()] while providing consistent and Unicode-aware
#' behavior.
#'
#' @seealso [stringi::stri_split_fixed()],
#' [stringi::stri_split_regex()], [base::strsplit()]
#'
#' @examples
#' strSplit("abc")
#'
#' strSplit("a,b,c", ",", fixed = TRUE)
#'
#' strSplit(c("a b", "c d"), " ")
#'
#' # regex splitting
#' strSplit("a1b2c3", "\\d")
#'


#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-manipulation
#' @concept reshape
#' @concept pattern-matching
#'
#'
#' @export
strSplit <- function(x, split = "", fixed = FALSE) {
  
  if (identical(split, "")) {
    # not supported by stringi
    res <- strsplit(as.character(x), "", fixed = TRUE)
  } else if (fixed) {
    res <- stringi::stri_split_fixed(x, split)
  } else {
    res <- stringi::stri_split_regex(x, split)
  }
  
  if (length(res) == 1) res[[1]] else res
}
