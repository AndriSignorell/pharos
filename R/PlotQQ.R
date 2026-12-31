
#' QQ-Plot for Any Distribution 
#' 
#' Create a QQ-plot for a variable of any distribution. The assumed underlying
#' distribution can be defined as a function of f(p), including all required
#' parameters. Confidence bands are provided by default. 
#' 
#' The function generates a sequence of points between 0 and 1 and transforms
#' those into quantiles by means of the defined assumed distribution. 
#' 
#' @param x the data sample 
#' @param qFun the quantile function of the assumed distribution. Can either
#' be given as simple function name or defined as own function using the
#' required arguments. Default is `qnorm()`. See examples.
#' 
#' @param main main title. `NULL` (default) draws none, unless the
#'   theme sets `autoTitle = TRUE` (see [theme]); the title is then
#'   derived from the distribution, e.g. `"Q-Q-Plot (qnorm)"`. `""`, `NA` or `FALSE` always
#'   suppress it and compact the top margin; any other string is used
#'   as given.
#' @param xlab the xlab for the plot 
#' @param ylab the ylab for the plot 
#' 
#' @inheritParams plotXY
#' @param datax logical. Should data values be on the x-axis? Default is
#' `FALSE`.
#' @param add logical specifying if the points should be added to an already
#' existing plot; defaults to `FALSE`.
#' 
#' @param cex character expansion factor for the points. `.useTheme`
#'   (default) resolves to `getTheme()$points$cex`.
#' @param grid controls drawing of the background grid. `.useTheme`
#'   (default) follows the active theme (`getTheme()$grid`).
#'   `TRUE`/`FALSE`/`NA`, or a named list, as for
#'   [graphics::grid()].
#' @param box controls drawing of the plot box. `.useTheme` (default)
#'   resolves to `getTheme()$box`. `TRUE`/`FALSE`/`NA`,
#'   or a named list, as for [graphics::box()].
#' 
#' @param cband controls the confidence band. `FALSE`, `NULL`, or
#'   `NA` suppress it. A named list configures it; its
#'   `conf.level` element (default `0.95`) controls the
#'   confidence level of the pointwise Kolmogorov-Smirnov-based band
#'   (`conf.level` is consumed before the band is drawn and never
#'   forwarded as a graphical parameter). Other list elements (e.g.
#'   `col`, `border`) configure the band's appearance.
#' @param qqline arguments for the qqline. This will be estimated as a
#' line through the 25\% and 75\% quantiles by default, which is the same
#' procedure as [qqline()] does for normal distribution (instead of
#' set it to `abline(a = 0, b = 1))`. The quantiles can however be
#' overwritten by setting the argument `probs` to some user defined
#' values. Also the method for calculating the quantiles can be defined
#' (default is 7, see [quantile()]). The line defaults are set to
#' `col = par("fg")`, `lwd = par("lwd")` and `lty = par("lty")`.
#' No line will be plotted if `args.qqline` is set to `NA`.
#' 
#' @param stamp controls the corner stamp. `.useTheme` (default)
#'   resolves to `getTheme()$stamp`. `TRUE`/`FALSE`/`NULL`,
#'   a string, or a named list of arguments for `stamp()` (e.g.
#'   `list(text = "...", las = 2)`).
#' 
#' @param \dots the dots are passed to the plot function. 
#' 
#' @return No return value (invisible `NULL`), called for its side effect of
#' drawing the plot.
#'
#' @note The code is inspired by the tip 10.22 "Creating other
#' Quantile-Quantile plots" from R Cookbook and based on R-Core code from the
#' function `qqline`. The calculation of confidence bands are rewritten
#' based on an algorithm published in the package
#' `BoutrosLab.plotting.general`.
#' 
#' @note Based on code by Ying Wu
#' 
#' @references Teetor, P. (2011) *R Cookbook*. O'Reilly, pp. 254-255.
#' @examples
#' 
#' y <- rexp(100, 1/10)
#' plotQQ(y, function(p) qexp(p, rate=1/10))
#' 
#' w <- rweibull(100, shape=2)
#' plotQQ(w, qFun = function(p) qweibull(p, shape=4))
#' 
#' z <- rchisq(100, df=5)
#' plotQQ(z, function(p) qchisq(p, df=5),
#'        qqline=list(col=2, probs=c(0.1, 0.6)),
#'        main=expression("Q-Q plot for" ~~ {chi^2}[nu == 3]))
#' abline(0,1)
#' 
#' # 90% confidence band instead of the 95% default
#' plotQQ(y, function(p) qexp(p, rate=1/10), cband = list(conf.level = 0.90))
#' 
#' # add 5 random sets
#' for(i in 1:5){
#'   z <- rchisq(100, df=5)
#'   plotQQ(z, function(p) qchisq(p, df=5), add=TRUE, qqline = FALSE,
#'          col="grey", lty="dotted")
#' }
#' 

#' @seealso [stats::qqnorm], [stats::qqline], [stats::qqplot],
#'   [theme], [lines.loess]
#'   
#' @family plot.univariate  
#' @concept normality-test  
#' @concept distribution-summary
#'
#'
#' @export
plotQQ <- function(
    # DATA
    x,
    qFun = qnorm,

    # LABELS
    main = NULL,
    xlab = NULL,
    ylab = NULL,

    # AXES
    xax = NULL,
    yax = NULL,

    # STRUCTURE
    datax = FALSE,
    add   = FALSE,

    # STYLE
    cex  = .useTheme,
    grid = .useTheme,
    box  = .useTheme,

    # FEATURES
    cband  = list(conf.level = 0.95),
    qqline = TRUE,

    # FRAMEWORK
    stamp = .useTheme,

    ...
) {
  
  
  .withGraphicsState({
    
    # qqplot for an optional distribution
    
    # example:
    # y <- rexp(100, 1/10)
    # plotQQ(y, function(p) qexp(p, rate=1/10))
    
    
    # resolve main BEFORE applying par defaults, the top margin 
    # depends on it
    main <- .resolveTitle(main, default = gettextf("Q-Q-Plot (%s)",
                                         deparse(substitute(qFun))[1L]))
    
    .applyParFromDots(..., add = add, 
                      defaults=list(
                        mar      = c(left = 5, top=.marTop(main)),  # default
                        col.axis = "grey40", 
                        fg       = "grey30")       # border inherits from here
    ) 
    
    # Sample and theoretical quantiles are kept apart: fit, band and
    # reference line are computed once in the standard orientation, datax
    # only exchanges the coordinates when drawing. Swapping x and y up front
    # handed the theoretical quantiles to the band and the line as "sample".
    smp <- sort(x)
    
    if (!length(smp))
      stop("'x' contains no non-missing values", call. = FALSE)
    
    # length() is required: ppoints(5) are the points for a sample of size 5
    tq  <- qFun(stats::ppoints(length(smp)))
    
    # a single point defines neither a line nor a band
    if (length(smp) < 2L) {
      cband  <- FALSE
      qqline <- FALSE
    }
    
    xy <- function(tx, sy) if (datax) list(x = sy, y = tx) else list(x = tx, y = sy)
    
    # only automatic titles follow the axes
    labTheo <- "Theoretical Quantiles"
    labSmp  <- "Sample Quantiles"
    xlab <- xlab %||% (if (datax) labSmp else labTheo)
    ylab <- ylab %||% (if (datax) labTheo else labSmp)
    
    pts <- xy(tq, smp)
    x <- pts$x
    y <- pts$y
    
    
    # --------------------------------
    # Grid
    # --------------------------------
    
    if(!add){
      plot(x=x, y, main=main, xlab=xlab, ylab=ylab, type="n", frame.plot=FALSE,
           xaxt="n", yaxt="n", ...)
      .drawAxis(1, xax)
      .drawAxis(2, yax)
      
      .drawGrid(grid)
      
      # --- box ---
      .drawBox(box, defaults = list(which = "plot"))
      
    }
    
    
    # conf.level lebt in cband (konsistent mit lines.loess()'s band /
    # plot.Lc()'s cband), wird aber hier herausgeloest, BEVOR die
    # Liste an callIf() weitergeht - sonst haelt 'forbidden' es faelschlich
    # fuer einen Missbrauchsfall und warnt bei jedem normalen Aufruf,
    # auch wenn niemand etwas falsch gemacht hat.
    confLevel <- if (is.list(cband)) cband$conf.level %||% 0.95 else 0.95
    
    cbandSpec <- if (is.list(cband))
      cband[setdiff(names(cband), "conf.level")]
    else
      cband
    
    # add confidence band if desired
    bedrock::callIf(.drawConfBandQQ,
                    cbandSpec,
                    defaults = list(
                      col    = addOpacity(getTheme()$twin[1], 0.25), 
                      border = NA,
                      ci     = .create.qqplot.fit.confidence.interval(
                        smp, distribution = qFun, 
                        conf=confLevel, conf.method = "pointwise"),
                      datax  = datax
                    ),
                    forbidden = c("ci", "datax"),
                    warn = TRUE
    )    
    
    # draw points last so they stay on top of confidence band
    do.call(points, mergeArgs(
      defaults = list(
        x=x, y=y,
        pch = 21,
        cex = .useThemeValue(cex, "points", "cex"),
        bg = addOpacity("white", 0.8)
      ),
      user = list(...)
    ))
    
    bedrock::callIf(
      .drawQQline,
      qqline,
      defaults = list(
        y     = smp,
        qFun  = qFun,
        datax = datax,
        probs = c(0.25, 0.75),
        qtype = 7,
        col   = par("fg"),
        lwd   = par("lwd"),
        lty   = par("lty")
      ),
      forbidden = c("y", "qFun", "datax")
    )
    
  }, stamp = if (add) FALSE else stamp, add = add)
}


# == internal helper functions ========================================================


.drawConfBandQQ <- function(col = addOpacity("grey", opacity = 0.5), border=NA, 
                            ci, datax = FALSE){
  
  tx <- c(ci$z, rev(ci$z))
  sy <- c(ci$upper.pw, rev(ci$lower.pw))
  
  polygonX(if (datax) band(x = sy, y = tx) else band(x = tx, y = sy),
           col  = col, border = border)
  
}


# The BoutrosLab.statistics.general package is copyright (c) 2012 Ontario Institute for Cancer Research (OICR)
# This package and its accompanying libraries is free software; you can redistribute it and/or modify it under the terms of the GPL
# (either version 1, or at your option, any later version) or the Artistic License 2.0.  Refer to LICENSE for the full license text.
# OICR makes no representations whatsoever as to the SOFTWARE contained herein.  It is experimental in nature and is provided WITHOUT
# WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE OR ANY OTHER WARRANTY, EXPRESS OR IMPLIED. OICR MAKES NO REPRESENTATION
# OR WARRANTY THAT THE USE OF THIS SOFTWARE WILL NOT INFRINGE ANY PATENT OR OTHER PROPRIETARY RIGHT.
# By downloading this SOFTWARE, your Institution hereby indemnifies OICR against any loss, claim, damage or liability, of whatsoever kind or
# nature, which may arise from your Institution's respective use, handling or storage of the SOFTWARE.
# If publications result from research using this SOFTWARE, we ask that the Ontario Institute for Cancer Research be acknowledged and/or
# credit be given to OICR scientists, as scientifically appropriate.

.ks.test.critical.value <- function(n, conf, alternative = "two.sided") {
  
  if(alternative == "one-sided") conf <- 1- (1-conf)*2
  
  # for the small sample size
  
  if (n < 50) {
    # use the exact distribution from the C code in R
    exact.kolmogorov.pdf <- function(x) {
      # p <- .Call("pKolmogorov2x_cpp", p = as.double(x), as.integer(n), 
      #            PACKAGE = "pharos");
      p <- pKolmogorov2x_cpp(x, n)
      return(p - conf);
    }
    
    critical.value <- stats::uniroot(exact.kolmogorov.pdf, lower = 0, upper = 1)$root;
  }
  
  # if the sample size is large(>50), under the null hypothesis, the absolute value of the difference
  # of the empirical cdf and the theoretical cdf should follow a kolmogorov distribution
  
  if (n >= 50) {
    # pdf of the kolmogorov distribution minus the confidence level
    kolmogorov.pdf <- function(x) {
      i <- 1:10^4;
      sqrt(2*pi) / x * sum(exp(-(2*i - 1)^2*pi^2/(8*x^2))) - conf;
    }
    
    # the root of the function above
    # is the critical value for a specific confidence level multiplied by sqrt(n);
    critical.value <- stats::uniroot(kolmogorov.pdf, 
                                     lower = 10^(-6), upper = 3)$root / sqrt(n);
  }
  
  return(critical.value);
}



# The BoutrosLab.statistics.general package is copyright (c) 2011 Ontario Institute for Cancer Research (OICR)
# This package and its accompanying libraries is free software; you can redistribute it and/or modify it under the terms of the GPL
# (either version 1, or at your option, any later version) or the Artistic License 2.0.  Refer to LICENSE for the full license text.
# OICR makes no representations whatsoever as to the SOFTWARE contained herein.  It is experimental in nature and is provided WITHOUT
# WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE OR ANY OTHER WARRANTY, EXPRESS OR IMPLIED. OICR MAKES NO REPRESENTATION
# OR WARRANTY THAT THE USE OF THIS SOFTWARE WILL NOT INFRINGE ANY PATENT OR OTHER PROPRIETARY RIGHT.
# By downloading this SOFTWARE, your Institution hereby indemnifies OICR against any loss, claim, damage or liability, of whatsoever kind or
# nature, which may arise from your Institution's respective use, handling or storage of the SOFTWARE.
# If publications result from research using this SOFTWARE, we ask that the Ontario Institute for Cancer Research be acknowledged and/or
# credit be given to OICR scientists, as scientifically appropriate.

.create.qqplot.fit.confidence.interval <- function(x, distribution = stats::qnorm,
                                                  conf = 0.95, conf.method = "both",
                                                  reference.line.method = "quartiles") {
  
  # remove the NA and sort the sample
  # the QQ plot is the plot of the sorted sample against the corresponding quantile from the theoretical distribution
  sorted.sample <- sort(x[!is.na(x)]);
  
  # the corresponding probabilities, should be (i - 0.5)/n, where i = 1,2,3,...,n
  probabilities <- stats::ppoints(length(sorted.sample));
  
  # the corresponding quantile under the theoretical distribution
  theoretical.quantile <- distribution(probabilities);
  
  if(reference.line.method == "quartiles") {
    # get the numbers of the 1/4 and 3/4 quantile in order to draw a reference line
    quantile.x.axis <- stats::quantile(sorted.sample, c(0.25, 0.75));
    quantile.y.axis <- distribution(c(0.25, 0.75));
    
    # the intercept and slope of the reference line
    b <- (quantile.x.axis[2] - quantile.x.axis[1]) / (quantile.y.axis[2] - quantile.y.axis[1]);
    a <- quantile.x.axis[1] - b * quantile.y.axis[1];
  }
  if(reference.line.method == "diagonal") {
    a <- 0;
    b <- 1;
  }
  if(reference.line.method == "robust") {
    coef.linear.model <- stats::coef(stats::lm(sorted.sample ~ theoretical.quantile));
    a <- coef.linear.model[1];
    b <- coef.linear.model[2];
  }
  
  
  # the reference line
  fit.value <- a + b * theoretical.quantile;
  
  # create some vectors to store the returned values
  upper.pw <- NULL;
  lower.pw <- NULL;
  upper.sim <- NULL;
  lower.sim <- NULL;
  u <- NULL;	# a vector of logical value of whether the probabilities are in the interval [0,1] for the upper band
  l <- NULL;	# a vector of logical value of whether the probabilities are in the interval [0,1] for the lower band
  
  ### pointwise method
  if (conf.method == "both" | conf.method == "pointwise") {
    
    # create the numeric derivative of the theoretical quantile distribution
    numeric.derivative <- function(p) {
      # set the change in independent variable
      h <- 10^(-6);
      if (h * length(sorted.sample) > 1) { h <- 1 / (length(sorted.sample) + 1); }
      # the function
      return((distribution(p + h/2) - distribution(p - h/2)) / h);
    }
    
    # the standard errors of pointwise method
    data.standard.error <- b * numeric.derivative(probabilities) * 
         stats::qnorm(1 - (1 - conf)/2) * sqrt(probabilities * 
                           (1 - probabilities) / length(sorted.sample));
    
    # confidence interval of pointwise method
    upper.pw <- fit.value + data.standard.error;
    lower.pw <- fit.value - data.standard.error;
  }
  
  ### simultaneous method
  if (conf.method == "both" | conf.method == "simultaneous") {
    
    # get the threshold value for the statistics---the absolute difference of the empirical cdf and the theoretical cdf
    # Note that this statistics should follow a kolmogorov distribution when the sample size is large
    
    # the critical value from the Kolmogorov-Smirnov Test
    critical.value <- .ks.test.critical.value(length(sorted.sample), conf);
    
    # under the null hypothesis, get the CI for the probabilities
    # the probabilities of the fitted value under the empirical cdf
    expected.prob <- stats::ecdf(sorted.sample)(fit.value);
    
    # the probability should be in the interval [0, 1]
    u <- (expected.prob + critical.value) >= 0 & (expected.prob + critical.value) <= 1;
    l <- (expected.prob - critical.value) >= 0 & (expected.prob - critical.value) <= 1;
    
    # get the corresponding quantiles from the theoretical distribution
    z.upper <- distribution((expected.prob + critical.value)[u]);
    z.lower <- distribution((expected.prob - critical.value)[l]);
    
    # confidence interval of simultaneous method
    upper.sim <- a + b * z.upper;
    lower.sim <- a + b * z.lower;
  }
  
  
  # return the values for constructing the Confidence Bands of one sample QQ plot
  # the list to store the returned values
  returned.values <- list(
    a = a,
    b = b,
    z = theoretical.quantile,
    upper.pw = upper.pw,
    lower.pw = lower.pw,
    u = u,
    l = l,
    upper.sim = upper.sim,
    lower.sim = lower.sim
  );
  return (returned.values);
}


.drawQQline <- function(y, qFun,
                        datax = FALSE,
                        probs = c(0.25, 0.75),
                        qtype = 7,
                        col = par("fg"),
                        lwd = par("lwd"),
                        lty = par("lty")) {
  
  ly <- stats::quantile(
    y,
    probs = probs,
    type = qtype,
    na.rm = TRUE
  )
  
  lx <- qFun(probs)
  
  # the line through the two points, in drawing orientation; a vertical
  # line (datax with zero spread of the sample) is drawn as such
  if (datax) {
    tmp <- lx; lx <- unname(ly); ly <- tmp
  }
  
  if (isTRUE(all.equal(lx[1L], lx[2L])))
    graphics::abline(v = lx[1L], col = col, lwd = lwd, lty = lty)
  else {
    slope <- unname(diff(ly) / diff(lx))
    graphics::abline(a = unname(ly[1L] - slope * lx[1L]), b = slope,
                     col = col, lwd = lwd, lty = lty)
  }
  
  invisible(NULL)
}

