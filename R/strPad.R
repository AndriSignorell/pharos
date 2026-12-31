
#' Pad a String With Justification
#' 
#' `strPad` will fill a string x with defined characters to fit a given
#' length.
#' 
#' Strings with more characters than `width` are returned unchanged, use
#' [strTrunc()] or [strLeft()] to shorten them. `NA`s remain `NA`.
#' 
#' @param x a vector of strings to be padded
#' @param width minimum width of the padded string. If x is a vector and width is
#' left to NULL, it will be set to the length of the largest string in x.
#' @param pad string to pad with. Will be repeated as often as necessary.
#' Default is " ".
#' @param align adjustment of the old string, one of `"left"`,
#' `"right"`, `"center"`. If set to `"left"` the old string will
#' be adjusted on the left and the new characters will be filled in on the
#' right side.
#' @return the string
#' 
#' @examples
#' 
#' strPad("My string", 25, "XoX", "center")
#'  # [1] "XoXXoXXoMy stringXXoXXoXX"
#' 
#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#' [strAlign()], [strTrunc()]
#'
#' @concept string-manipulation
#' @concept formatting
#'
#'
#' @export
strPad <- function(x, width = NULL, pad = " ",
                   align = c("left", "right", "center")) {
  
  align <- match.arg(align)
  
  if (!is.character(pad) || length(pad) != 1L || is.na(pad) || !nzchar(pad))
    stop("'pad' must be a single, non-empty string", call. = FALSE)
  
  if (is.null(width)) {
    width <- max(0L, stringi::stri_length(x), na.rm = TRUE)
  }
  
  n <- stringi::stri_length(x)
  free <- pmax(0, width - n)
  free[is.na(n)] <- 0
  
  make_pad <- function(npad) {
    vapply(npad, function(k)
      stringi::stri_sub(stringi::stri_dup(pad, ceiling(k / stringi::stri_length(pad))),
                        1, k),
      character(1L))
  }
  
  res <- switch(align,
                left   = paste0(x, make_pad(free)),
                right  = paste0(make_pad(free), x),
                center = paste0(make_pad(free %/% 2), x,
                                make_pad(free - free %/% 2)))
  
  # NAs remain NA
  res[is.na(n)] <- NA_character_
  
  res
}




