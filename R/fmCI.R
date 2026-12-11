
#' Format Confidence Intervals
#' 
#' Format confidence intervals using a flexible template.
#' 
#' 
#' @param x the numerical values, given in the order in which they are used in
#' the template.
#' @param template character string as template for the desired format.  
#' %s are the placeholders for the numerical values. Default 
#' is \verb{`"\%s [\%s, \%s]"`} for \verb{<est> [<lci>, <uci>]}.
#' @param \dots the dots are passed on to the [fm()] function.
#' @details
#' With `sigDigits`, the estimate and its bounds are rounded to the same
#' decimal position, the one that gives the estimate `sigDigits` significant
#' digits: `fmCI(c(15.7, 3.2, 72), sigDigits = 2)` gives `"16 [3, 72]"`, not
#' `"16 [3.2, 72]"`. Without an estimate (`x` of length 2) the larger bound
#' in absolute value sets the position. A matrix or data frame is formatted
#' row by row, each row with its own position.
#' @return a formatted string
#' @seealso [fm()]
#' @examples
#' 
#' x <- c(est=2.1, lci=1.5, uci=3.8)
#' 
#' # default template
#' fmCI(x)
#' # user defined template (note the double percent code)
#' fmCI(x, template="%s (95%%-CI %s-%s)", digits=1)
#'
#' # significant digits, one decimal position for estimate and bounds
#' fmCI(c(15.7, 3.2, 72.0), sigDigits = 2)
#' fmCI(c(4845.4, 4557.0, 5148.7), sigDigits = 2, bigMark = "'")
#' 
#' # in higher datastructures
#' tapply(warpbreaks$breaks, warpbreaks$wool, 
#'        function(x) fmCI(c(mean(x), t.test(x)$conf.int),
#'                         digits=1))
#' 



#' @family format  
#' @concept formatting  
#' @concept confidence-interval
#'
#'
#' @export  
fmCI <- function(x, template=NULL, ...){
  
  if(is.matrix(x) || is.data.frame(x)) {
    return(apply(x, 1, fmCI, template = template, ...))
  }
  
  n <- length(x)
  
  if (!n %in% c(2, 3))
    stop("x must have length 2 (lci, uci) or 3 (estimate, lci, uci)")

  # sigDigits: one rounding position for estimate and bounds, set by the
  # estimate (or, without one, by the larger bound); element-wise rounding
  # would give the bounds their own decimals ("16 [3.2, 72]")
  dots <- list(...)
  # [[ ]], not $: the dots have open names and $ matches partially
  sig <- dots[["sigDigits"]]
  if (!is.null(sig) && is.numeric(x)) {
    if (!is.null(dots[["digits"]]))
      stop("give either 'digits' or 'sigDigits', not both", call. = FALSE)
    ref <- if (n == 3L) x[1L] else x[which.max(abs(x))]
    # a missing estimate leaves the rounding to fm(), element by element
    if (length(ref) == 1L && is.finite(ref)) {
      dots[["sigDigits"]] <- NULL
      dots[["digits"]] <- if (ref == 0) as.integer(sig - 1L)
                          else as.integer(sig - 1L -
                                          floor(log10(abs(signif(ref, sig)))))
    }
  }

  x <- do.call(fm, c(list(unname(x)), dots))
  
  if (is.null(template)) {
    template <- switch(
      as.character(n),
      "2"="[%s, %s]",       # n = 2
      "3"="%s [%s, %s]"     # n = 3
    )
  }
  
  do.call(gettextf, c(list(template), as.list(x)))
  
}


