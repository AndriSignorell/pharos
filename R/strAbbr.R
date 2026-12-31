
#' Abbreviate Strings Uniquely
#'
#' Creates abbreviations of character strings such that they remain
#' distinguishable within the input vector.
#'
#' @param x a character vector
#' @param minChar integer; minimum number of characters to retain
#' @param method character string specifying the abbreviation strategy:
#' \itemize{
#'   \item `"left"`: abbreviate each string individually to the shortest
#'     unique prefix
#'   \item `"fix"`: use a common prefix length for all strings such that
#'     they are distinguishable
#' }
#'
#' @return A character vector of abbreviated strings.
#'
#' @details
#' The function ensures that abbreviations are unique (within the given
#' vector) while respecting the minimum length `minChar`. Equal strings get
#' the same abbreviation, `NA`s remain `NA`.
#'
#' For `method = "left"`, each string is shortened individually to the
#' shortest prefix that distinguishes it from all others.
#'
#' For `method = "fix"`, a single prefix length is chosen such that all
#' strings are distinguishable.
#'
#' Unicode-aware substring operations are performed using the \pkg{stringi}
#' package.
#'
#' @seealso [stringi::stri_sub()],
#'   [stringi::stri_length()]
#'
#' @examples
#' x <- c("apple", "apricot", "banana")
#'
#' # individual minimal abbreviations
#' strAbbr(x, method = "left")
#'
#' # fixed length abbreviations
#' strAbbr(x, method = "fix")
#'





#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-manipulation
#' @concept formatting
#'
#'
#' @export
strAbbr <- function(x,
                    minChar = 1,
                    method = c("left", "fix")) {
  
  method <- match.arg(method)
  
  # Equal strings cannot be told apart and share their abbreviation, so only
  # the distinct ones are compared; NAs remain NA.
  u    <- unique(x[!is.na(x)])
  nlen <- stringi::stri_length(u)
  idx  <- rep(minChar, length(u))
  
  repeat {
    abbr <- stringi::stri_sub(u, 1, idx)
    dup  <- duplicated(abbr) | duplicated(abbr, fromLast = TRUE)
    
    if (!any(dup))
      break
    
    if (method == "fix")
      idx <- idx + 1L
    else
      idx[dup] <- pmin(idx[dup] + 1L, pmax(nlen[dup], minChar))
  }
  
  abbr[match(x, u)]
}
