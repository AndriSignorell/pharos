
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
#' in absolute value sets the position. With `fmt = "%"` the position is
#' counted on the percentage scale (`"16% [12%, 20%]"`); in scientific
#' notation each mantissa gets the decimals that reach it
#' (`"1.6e+08 [1.2e+08, 2.0e+08]"`). Whether a value goes scientific is
#' decided for each value, as in [fm()]. `sigDigits` and `fmt` may also
#' come with a Style (`fmt = style(fmt = "%", sigDigits = 2)`). A matrix or data frame is formatted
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
  # [[ ]], not $: the dots have open names and $ matches partially
  dots <- list(...)
  
  # sigDigits may come with the call or with a Style in 'fmt'; the Style is
  # then resolved here, so that its fmt ("%") and sci take part in the
  # rounding position just as given directly
  sdots <- .resolveCIStyle(dots)
  sig   <- sdots[["sigDigits"]]
  
  if (!is.null(sig) && is.numeric(x)) {
    # validated here, before the position is derived from it; fm() would
    # only see the resulting 'digits'
    if (!is.numeric(sig) || length(sig) != 1L || !is.finite(sig) ||
        sig < 1 || sig != trunc(sig))
      stop("'sigDigits' must be one whole number >= 1", call. = FALSE)
    if (!is.null(sdots[["digits"]]))
      stop("give either 'digits' or 'sigDigits', not both", call. = FALSE)
    
    fmt <- sdots[["fmt"]]
    ref <- if (n == 3L) x[1L] else x[which.max(abs(x))]
    # a missing estimate, or a format with rules of its own, leaves the
    # rounding to fm(), element by element
    if (length(ref) == 1L && is.finite(ref) &&
        (is.null(fmt) || identical(fmt, "%") || identical(fmt, "e"))) {
      
      sdots[["sigDigits"]] <- NULL
      
      # the position is counted on the scale that is printed (percent)
      scale <- if (identical(fmt, "%")) 100 else 1
      r <- ref * scale
      d <- as.integer(if (r == 0) sig - 1L
                      else sig - 1L - floor(log10(abs(signif(r, sig)))))
      
      # Every value is rounded at that position. fm() decides for each value
      # on its own whether it goes scientific (as for 1230 with sci = 3
      # next to an estimate of 950), and there 'digits' counts the decimals
      # of the mantissa: such a value gets as many as reach the position,
      # counted from the exponent of the rounded value.
      v   <- unname(x) * scale
      sci <- abs(sdots[["sci"]] %||% coalesceX(naIf(getOption("scipen"), 0), 7))
      lg  <- ifelse(is.finite(v) & v != 0, log10(abs(v)), 0)
      isSci <- if (identical(fmt, "e")) rep(TRUE, n)
               else is.finite(v) & v != 0 & (lg >= sci | lg < -sci)
      vr  <- round(v, d)
      e   <- ifelse(is.finite(vr) & vr != 0, floor(log10(abs(vr))), 0)
      dg  <- ifelse(isSci, pmax(0L, as.integer(e + d)), d)
      
      x <- vapply(seq_len(n), function(i)
        as.character(do.call(fm, c(list(if (isSci[i]) vr[i] / scale else unname(x)[i]),
                                   modifyList(sdots, list(digits = dg[i]))))),
        character(1))
      return(.fillCITemplate(x, template, n))
    }
    
  }

  x <- do.call(fm, c(list(unname(x)), dots))
  
  .fillCITemplate(x, template, n)
  
}


# The arguments for fm() with a Style in 'fmt' (an object or a registered
# name) spread out, the explicit ones overriding the Style's; as in fm(),
# digits and sigDigits given in the call replace the other one of the Style.
# Without a Style the dots are returned as they are.
.resolveCIStyle <- function(dots) {
  
  fmt <- dots[["fmt"]]
  if (is.character(fmt) && length(fmt) == 1L && !is.na(fmt)) {
    st <- styles()
    if (fmt %in% names(st)) fmt <- st[[fmt]]
  }
  if (!inherits(fmt, "Style"))
    return(dots)
  
  sa <- unclass(fmt)
  sa <- sa[!names(sa) %in% c(.styleMetaNames, "x")]
  sa <- sa[names(sa) %in% names(formals(fm.default))]
  
  given <- names(dots)[!vapply(dots, is.null, logical(1))]
  given <- setdiff(given, "fmt")
  if ("digits" %in% given)    sa[["sigDigits"]] <- NULL
  if ("sigDigits" %in% given) sa[["digits"]]    <- NULL
  
  sa[given] <- dots[given]
  sa
}


.fillCITemplate <- function(x, template, n) {
  
  if (is.null(template)) {
    template <- switch(
      as.character(n),
      "2"="[%s, %s]",       # n = 2
      "3"="%s [%s, %s]"     # n = 3
    )
  }
  
  do.call(gettextf, c(list(template), as.list(x)))
  
}


