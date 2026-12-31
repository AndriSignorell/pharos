
#' Extract Numeric Values from Strings
#'
#' Extracts numeric values from character strings using regular expressions.
#' The function supports integers, decimal numbers, and scientific notation.
#'
#' @param x a character vector
#' @param collapse logical; if `TRUE`, all extracted numbers per element
#'   of `x` are concatenated into a single string. Otherwise, a list of
#'   character vectors is returned.
#' @param output character; controls the type of the returned values.
#'   `"character"` (default) returns strings; `"numeric"` coerces
#'   extracted values to numeric.
#' @param dec character; decimal separator used in the input. Defaults to
#'   `getOption("OutDec")`.
#'
#' @return
#' If `collapse = FALSE`, a list of character or numeric vectors
#' containing the extracted values for each element of `x`.
#' If `collapse = TRUE`, a character or numeric vector with
#' concatenated values per element.
#'
#' @details
#' The function detects numeric values including optional signs, decimal parts,
#' and scientific notation (e.g., `"1.23e-4"`). The integer part may be missing
#' (`"-.5"`), unless the decimal separator directly follows a word or another
#' separator: `"Art.5"` yields `"5"`. The decimals may be missing before an
#' exponent (`"1.e-3"`).
#'
#' Whitespace between sign and number (e.g., `"- 2.5"`) is tolerated and
#' removed before returning results.
#'
#' If `output = "numeric"`, the values are coerced with `dec` as decimal
#' separator, independent of `getOption("OutDec")`.
#'
#' @seealso [as.numeric()], [stringi::stri_extract_all_regex()]
#'
#' @examples
#' x <- c("value = 12.5", "x = -3.2e2 and 7", "no numbers here")
#'
#' # extract as character
#' strVal(x)
#'
#' # extract as numeric
#' strVal(x, output = "numeric")
#'
#' # concatenate values
#' strVal(x, collapse = TRUE)
#'
#' # different decimal separator
#' strVal("value = 3,14", dec = ",", output = "numeric")
#'

#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-manipulation
#' @concept number-formatting
#' @concept pattern-matching
#'
#'
#' @export
strVal <- function(x,
                   collapse = FALSE,
                   output   = c("character", "numeric"),
                   dec      = getOption("OutDec")) {
  
  output <- match.arg(output)
  
  # A number may start with the decimal separator (".5"), but only if this does
  # not follow a word or another separator: "Art.5" and "1.2.5" contain a 5
  d    <- paste0("\\Q", dec, "\\E")
  pat  <- paste0("([+-]\\s?)?",
                 "(\\d+(", d, "(\\d+|(?=[eE][+-]?\\d)))?|(?<!\\w|", d, ")", d, "\\d+)",
                 "([eE][+-]?\\d+)?")
  vals <- stringi::stri_extract_all_regex(x, pat)
  vals <- lapply(vals, function(v) stringi::stri_replace_all_regex(v, "\\s", ""))
  
  # as.numeric() expects a point, whatever getOption("OutDec") says
  if (output == "numeric" && dec != ".") {
    vals <- lapply(vals, function(v)
      stringi::stri_replace_all_fixed(v, dec, "."))
  }
  
  if (collapse) {
    vals <- sapply(vals, paste, collapse = "")
    if (output == "numeric")
      vals <- as.numeric(vals)
  } else {
    if (output == "numeric")
      vals <- lapply(vals, as.numeric)
  }
  
  vals
}


