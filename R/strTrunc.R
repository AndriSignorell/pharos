
#' Truncate Strings and Add Ellipses If a String is Truncated.
#' 
#' Truncates one or more strings to a specified length, adding an ellipsis
#' (...)  to those strings that have been truncated. The truncation can also be
#' performed using word boundaries.  Use [strAlign()] to justify
#' the strings if needed.
#' 
#' 
#' @param x a vector of strings
#' @param maxLen the maximum length of the returned strings (NOT counting the
#' appended ellipsis). `maxLen` is recycled.
#' @param ellipsis the string to be appended, if the string is longer than the
#' given maximal length. The default is `"..."`.
#' @param wordBound logical. Determines if the maximal length should be reduced to
#' the next smaller word boundary and so words are not chopped. Default is
#' `FALSE`. Strings not exceeding `maxLen` are never changed.
#' @return The string(s) passed as \samp{x} now with a maximum length of
#' \samp{maxLen} + 3 (for the ellipsis).
#' 
#' @seealso [strAlign()], [strPad()]
#' 
#' @examples
#' 
#' x <- c("this is short", "and this is a longer text", 
#'        "whereas this is a much longer story, which could not be told shorter")
#' 
#' # simple truncation on 10 characters
#' strTrunc(x, maxLen=10)
#' 
#' # NAs remain NA
#' strTrunc(c(x, NA_character_), maxLen=15, wordBound=TRUE)
#' 
#' # using word boundaries
#' for(i in 0:20)
#'   print(strTrunc(x, maxLen=i, wordBound=TRUE))
#' 
#' # compare
#' for(i in 0:20)
#'   print(strTrunc(x, maxLen=i, wordBound=FALSE))
#' 




#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-manipulation
#' @concept formatting
#'
#'
#' @export
strTrunc <- function(x,
                     maxLen = 20,
                     ellipsis = "...",
                     wordBound = FALSE) {
  
  if (any(maxLen < 0, na.rm = TRUE)) {
    stop("'maxLen' must be >= 0")
  }
  
  res    <- as.character(x)
  maxLen <- rep(maxLen, length.out = length(res))
  res[is.na(maxLen)] <- NA_character_
  
  # strings that are short enough remain untouched
  long <- which(stringi::stri_length(res) > maxLen)
  xx   <- res[long]
  n    <- maxLen[long]
  
  cut <- stringi::stri_sub(xx, 1, n)
  
  if (wordBound) {
    
    # (?s): the dot matches line breaks as well
    word <- stringi::stri_extract_first_regex(
      xx,
      paste0("(?s)^.{0,", n, "}(?=\\b)")
    )
    
    # remove trailing whitespace before adding ellipsis; without any word
    # boundary (e.g. "-----") the string is simply cut off
    cut <- ifelse(is.na(word), cut, stringi::stri_trim_right(word))
  }
  
  res[long] <- paste0(cut, rep(ellipsis, length.out = length(cut)))
  
  res
}
