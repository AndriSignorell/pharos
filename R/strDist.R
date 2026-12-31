
#' Compute Distances Between Strings
#' 
#' `strDist` computes distances between strings following to Levenshtein
#' or Hamming method.
#' 
#' The function computes the Hamming and the Levenshtein (edit) distance of two
#' given strings (sequences). The Hamming distance between two vectors is the
#' number of mismatches between corresponding entries.
#' 
#' In case of the Hamming distance the two strings must have the same length.
#' 
#' In case of the Levenshtein (edit) distance a scoring and a trace-back matrix
#' are computed and are saved as attributes `"ScoringMatrix"` and
#' `"TraceBackMatrix"`.  The numbers in the trace-back matrix reflect
#' insertion of a gap in string `y` (1), match/mismatch (2), and
#' insertion of a gap in string `x` (3).
#' 
#' The edit distance is useful, but it is somewhat difficult to judge whether
#' a distance of for example 4 suggests a high or low degree of similarity. The
#' method `"normlevenshtein"` therefore relates it to the largest distance
#' possible for two strings of the given lengths:
#' \deqn{d_{norm} = \frac{d}{d_{max}}, \quad
#' d_{max} = |m - n| g + min(m, n) min(c, 2g)}{dnorm = d / dmax, dmax =
#' |m - n| * g + min(m, n) * min(c, 2 * g)}
#' where \eqn{d} is the edit distance, \eqn{m} and \eqn{n} are the lengths of
#' the strings, \eqn{g} is the cost of a gap and \eqn{c} the cost of a mismatch.
#' With the default costs, \eqn{d_{max}}{dmax} is the length of the longer
#' string.
#' 
#' The normalized distance lies between 0 for identical strings and 1 for
#' strings that have nothing in common. `1 - d` gives the corresponding
#' similarity.
#' 
#' @param x character vector, first string
#' @param y character vector, second string
#' @param method character, name of the distance method. This must be
#' `"levenshtein"`, `"normlevenshtein"` or `"hamming"`. Default
#' is `"levenshtein"`, the classical Levenshtein distance.
#' @param mismatch non-negative number, distance value for a mismatch between
#' symbols
#' @param gap non-negative number, distance value for inserting a gap
#' @param ignoreCase if `FALSE` (default), the distance measure will be
#' case sensitive and if `TRUE`, case is ignored
#' 
#' @return `strDist` returns an object of class `"dist"`; cf.
#' [stats::dist()].
#' 
#' @note For distances between strings and for string alignments see also
#' Bioconductor package \pkg{Biostrings}
#' 
#' @note Based on code by Matthias Kohl, adapted to conform to package standards. 
#' 
#' @seealso [utils::adist()], [stats::dist()]
#' @references R. Merkl and S. Waack (2009) *Bioinformatik Interaktiv*.
#' Wiley.
#' 
#' Harold C. Doran (2010) *MiscPsycho. An R Package for Miscellaneous
#' Psychometric Analyses*



#' @examples
#' 
#' x <- "GACGGATTATG"
#' y <- "GATCGGAATAG"
#' ## Levenshtein distance
#' d <- strDist(x, y)
#' d
#' attr(d, "ScoringMatrix")
#' attr(d, "TraceBackMatrix")
#' 
#' ## Hamming distance
#' strDist(x, y, method="hamming")
#' 
#' ## Levenshtein distance relative to its maximum, and the similarity
#' d <- strDist(x, y, method="normlevenshtein")
#' as.numeric(d)
#' 1 - as.numeric(d)
#' 




#' @seealso
#' [string-overview] for an overview of all string utilities in pharos.
#'
#' @concept string-inspection
#' @concept numerical-methods
#'
#'
#' @export
strDist <- function(x, y,
                    method = c("levenshtein", "normlevenshtein", "hamming"),
                    mismatch = 1,
                    gap = 1,
                    ignoreCase = FALSE) {
  
  # source MKmisc, Author: Matthias Kohl
  
  method <- match.arg(method)
  
  if (!is.character(x))
    stop("Argument 'x' must be character.")
  
  if (!is.character(y))
    stop("Argument 'y' must be character.")
  
  if (length(x) == 0L)
    stop("Argument 'x' must not be empty.")
  
  if (length(y) == 0L)
    stop("Argument 'y' must not be empty.")
  
  isCost <- function(z)
    is.numeric(z) && length(z) == 1L && is.finite(z) && z >= 0
  
  if (!isCost(mismatch) || !isCost(gap))
    stop("'mismatch' and 'gap' must be finite, non-negative numbers")
  
  if (ignoreCase) {
    x <- tolower(x)
    y <- tolower(y)
  }
  
  # a single string is split into its characters, the empty one into none
  if (length(x) == 1L)
    x1 <- strsplit(x, split = "", fixed = TRUE)[[1]]
  else
    x1 <- x
  
  if (length(y) == 1L)
    y1 <- strsplit(y, split = "", fixed = TRUE)[[1]]
  else
    y1 <- y
  
  if (method %in% c("levenshtein", "normlevenshtein")) {
    
    m <- length(x1)
    n <- length(y1)
    
    D <- matrix(NA_real_, nrow = m + 1L, ncol = n + 1L)
    M <- matrix("",        nrow = m + 1L, ncol = n + 1L)
    
    # aligning the first i symbols with nothing costs i gaps
    D[, 1]  <- (0:m) * gap
    D[1, ]  <- (0:n) * gap
    
    M[, 1]  <- "d"
    M[1, ]  <- "i"
    M[1, 1] <- "start"
    
    ops <- c("d", "m", "i")
    
    if (m > 0L && n > 0L) {
      
      for (i in seq.int(2L, m + 1L)) {
        
        for (j in seq.int(2L, n + 1L)) {
          
          dDel <- D[i - 1L, j] +
            gap
          
          dSub <- D[i - 1L, j - 1L] +
            (x1[i - 1L] != y1[j - 1L]) * mismatch
          
          dIns <- D[i, j - 1L] +
            gap
          
          D[i, j] <- min(dDel, dSub, dIns)
          
          wmin <- ops[which(c(dDel, dSub, dIns) == D[i, j])]
          
          if ("m" %in% wmin &&
              x1[i - 1L] != y1[j - 1L])
            wmin[wmin == "m"] <- "mm"
          
          M[i, j] <- paste(wmin, collapse = "/")
        }
      }
    }
    
    rownames(D) <- rownames(M) <- c("gap", x1)
    colnames(D) <- colnames(M) <- c("gap", y1)
    
    d <- D[m + 1L, n + 1L]
    
    if (method == "normlevenshtein") {
      # the largest distance possible: all symbols of the shorter string are
      # replaced, or deleted and inserted, whichever is cheaper, the surplus
      # ones are gaps; 0 e.g. for two empty strings
      dMax <- abs(m - n) * gap + min(m, n) * min(mismatch, 2 * gap)
      d    <- if (dMax == 0) 0 else d / dMax
    }
  }
  
  if (method == "hamming") {
    
    if (length(x1) != length(y1))
      stop(
        "Hamming distance is only defined for equal-length strings."
      )
    
    d <- sum(x1 != y1)
    
    D <- NULL
    M <- NULL
  }
  
  if (length(x) > 1L)
    x <- paste0(x, collapse = "")
  
  if (length(y) > 1L)
    y <- paste0(y, collapse = "")
  
  attr(d, "Size")            <- 2L
  attr(d, "Diag")            <- FALSE
  attr(d, "Labels")          <- c(x, y)
  attr(d, "Upper")           <- FALSE
  attr(d, "method")          <- method
  attr(d, "call")            <- match.call()
  attr(d, "ScoringMatrix")   <- D
  attr(d, "TraceBackMatrix") <- M
  
  class(d) <- c("stringDist", "dist")
  
  d
}
