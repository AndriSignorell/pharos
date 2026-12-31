
#' Returns the Left Or the Right Part Of a String 
#' 
#' Returns the left part or the right part of a string. The number of
#' characters are defined by the argument `n`. If `n` is negative,
#' this number of characters will be cut off from the other side. 
#' 
#' The functions `strLeft` and `strRight` are simple wrappers to
#' `substr`.
#' 
#' @name strLeftRight
#' @aliases strRight strLeft
#' @param x a vector of strings
#' @param n a positive or a negative integer, the number of characters to cut.
#' If n is negative, this number of characters will be cut off from the right
#' with `strLeft` and from the left with `strRight`. \cr n will be
#' recycled. If there are fewer than `n` characters, the whole string is
#' returned, resp. the empty string for negative `n`.
#' @return the left (right) n characters of x 
#' @examples
#' 
#' strLeft("Hello world!", n=5)
#' strLeft("Hello world!", n=-5)
#' 
#' strRight("Hello world!", n=6)
#' strRight("Hello world!", n=-6)
#' 
#' strLeft(c("Lorem", "ipsum", "dolor","sit","amet"), n=2)
#' 
#' strRight(c("Lorem", "ipsum", "dolor","sit","amet"), n=c(2,3))
#' 
#' 
#' 
#' @rdname strLeftRight
#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#' @concept string-manipulation
#' @concept reshape
#'
#' @export
strLeft <- function(x, n) {
  n   <- rep(n, length.out = length(x))
  len <- stringi::stri_length(x)
  
  # positions are bounded, stri_sub() counts negative ones from the end
  stringi::stri_sub(x, 1L, ifelse(n >= 0, n, pmax(0, len + n)))
}


#' @rdname strLeftRight
#' @export
strRight <- function(x, n) {
  n   <- rep(n, length.out = length(x))
  len <- stringi::stri_length(x)
  
  stringi::stri_sub(x, ifelse(n >= 0, pmax(1, len - n + 1), 1 - n), len)
}
