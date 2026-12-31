

#' Extract Substrings Between Patterns
#'
#' Extracts substrings that occur between two delimiters.
#'
#' @param x a character vector
#' @param left a character string or regular expression marking the left
#'   boundary
#' @param right a character string or regular expression marking the right
#'   boundary
#' @param greedy logical; if `TRUE`, the match is greedy (longest match).
#'   If `FALSE` (default), the match is non-greedy (shortest match).
#'
#' @return A character vector containing the extracted substrings. If no match
#'   is found, `NA` is returned for that element.
#'
#' @details
#' The function uses regular expressions to extract the first substring
#' between `left` and `right`. Internally, it constructs a pattern
#' of the form:
#' \itemize{
#'   \item greedy: `(?:left)(.*)(?:right)`
#'   \item non-greedy: `(?:left)(.*?)(?:right)`
#' }
#' `left` and `right` may contain alternations and capture groups of their own.
#'
#' Extraction is performed using [stringi::stri_match_first_regex()].
#'
#' @seealso [stringi::stri_match_first_regex()],
#'   [strExtract()]
#'
#' @examples
#' x <- c("a[123]b", "x[abc]y", "no match")
#'
#' # non-greedy (default)
#' strExtractBetween(x, "\\[", "\\]")
#'
#' # greedy
#' strExtractBetween("a[1]b[2]c", "\\[", "\\]", greedy = TRUE)
#'
#' # alternative delimiters
#' strExtractBetween(c("ID:123;", "NR:456;"), "ID:|NR:", ";")
#'



#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-manipulation
#' @concept pattern-matching
#'
#'
#' @export
strExtractBetween <- function(x, left, right, greedy = FALSE) {
  
  # the delimiters are grouped, so that an alternation in them ("a|b") does not
  # spread over the whole pattern
  pattern <- paste0("(?:", left, ")", if (greedy) "(.*)" else "(.*?)",
                    "(?:", right, ")")
  
  # the content follows the capture groups contained in 'left'
  nGroups <- vapply(left, function(z)
    ncol(stringi::stri_match_first_regex("", z)) - 1L, integer(1L))
  
  res <- stringi::stri_match_first_regex(x, pattern)
  res <- res[cbind(seq_len(nrow(res)),
                   rep(nGroups + 2L, length.out = nrow(res)))]
  
  res[is.na(res)] <- NA_character_
  res
}
