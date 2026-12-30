# Regression tests from the code review of pharos 0.1.15 (numbers refer to
# the findings of the review). Each case uses an isolated PDF device.

ph_fun <- function(name, ...) {
  f <- getFromNamespace(name, "pharos")
  # Instrument a private copy, leaving the namespace and graphics untouched.
  if (length(list(...))) environment(f) <- list2env(list(...), parent = environment(f))
  f
}
ph_plot <- function(expr) {
  pdf(NULL, width = 8, height = 7)
  on.exit(dev.off())
  force(expr)
}
ph_fit <- function(f) {
  d <- data.frame(x = 2:10, y = c(2:9, 11))
  z <- ph_fun(".calcTrendline")(lm(f, data = d), n = 3, xpred = c(2,10))
  as.numeric(unlist(z$x))
}

test_that("01 model formula operators do not shift predictions", {
  expect_equal(ph_fit(y ~ x - 1), c(2,6,10))
})
test_that("01 qualified polynomial has one abscissa per prediction", {
  expect_equal(ph_fit(y ~ stats::poly(x,2)), c(2,6,10))
})
test_that("01 controls for log and polynomial", {
  expect_equal(ph_fit(y ~ log(x)), log(c(2,6,10)))
  expect_equal(ph_fit(y ~ poly(x,2)), c(2,6,10))
})
test_that("02 datax exchanges default axis titles", {
  seen <- NULL
  qq <- ph_fun("plotQQ", plot = function(..., xlab, ylab) {
    seen <<- c(xlab,ylab)
    graphics::plot(..., xlab=xlab, ylab=ylab)
  })
  ph_plot(qq(101:120, datax=TRUE, stamp=FALSE))
  expect_equal(seen, c("Sample Quantiles","Theoretical Quantiles"))
})
test_that("02 QQ fit uses observed values in either orientation", {
  sample_used <- NULL
  ci <- ph_fun(".create.qqplot.fit.confidence.interval")
  qq <- ph_fun("plotQQ", .create.qqplot.fit.confidence.interval=function(x, ...) {
    sample_used <<- x
    ci(x,...)
  })
  ph_plot(qq(101:120, datax=TRUE, stamp=FALSE))
  expect_equal(sample_used, 101:120)
})
test_that("03 ACF and PACF respect maxLag", {
  sizes <- numeric()
  f <- ph_fun("plotTimeSeries", .plotACF=function(x,zero,...) {
    sizes <<- c(sizes, round(max(x$lag)*12))
  })
  ph_plot(f(AirPassengers, maxLag=5, stamp=FALSE))
  expect_equal(sizes,c(5,5))
})
test_that("03 monthly lag labels denote actual sample lags", {
  ticks <- NULL
  f <- ph_fun(".plotACF", axis=function(side,at,labels,...) {
    ticks <<- list(at=at, labels=labels)
  })
  ph_plot(f(acf(AirPassengers,lag.max=12,plot=FALSE),zero="set"))
  expect_equal(as.numeric(ticks$labels), as.numeric(ticks$at)*12)
})
test_that("04 a printed p-value inequality remains true", {
  withr::local_options(OutDec=".")
  p <- 0.0001232
  label <- as.character(fm(p,fmt="p",pThreshold=0.0001234))
  expect_match(label,"^<")
  expect_gt(as.numeric(sub("^< *","",label)),p)
})
test_that("04 zeroForm only suppresses exact zero", {
  s <- as.character(fm(c(-1e-12,0,1e-12),fmt="e",zeroForm="-"))
  expect_equal(s=="-",c(FALSE,TRUE,FALSE))
})
test_that("05 hist counts fit the panel with default density enabled", {
  # This test assumes counts are supported. Adapt if explicitly rejected.
  top <- ph_plot({
    plotFreqDist(1:20,hist=list(breaks=0:4*5,freq=TRUE),
                 boxplot=FALSE,ecdf=FALSE,stamp=FALSE)
    par("usr")[4]
  })
  expect_gte(top,5)
})
test_that("06 boxplot reference mean uses the displayed groups", {
  seen <- NULL
  f <- ph_fun("plotBox.default", .meansBx=function(ytot,...) seen <<- ytot)
  ph_plot(f(c(1:4,1e5),c("A","A","B","B",NA),means=TRUE,stamp=FALSE))
  expect_equal(seen,2.5)
})
test_that("07 adding an ECDF preserves the original coordinate mapping", {
  ph_plot({
    par(mar=c(3,3,2,1))
    plot(0:1,0:1)
    before <- par("plt")
    plotECDF(0:1,add=TRUE,stamp=FALSE)
    expect_equal(par("plt"),before)
  })
})
test_that("07 an error does not leave a split page behind", {
  ph_plot({
    old <- par("mfrow")
    expect_error(plotFreqDist(1:20,hist=list(breaks=c(0,11)),ecdf=FALSE))
    expect_equal(par("mfrow"),old)
  })
})
test_that("08 reversed dates retain calendar ticks", {
  ph_plot({
    d <- as.Date("2025-01-01")+0:7
    plotLines(d,1:8,xlim=rev(range(d)),legend=FALSE,stamp=FALSE)
    expect_gt(length(ph_fun(".axisAt")(1,d)),0)
  })
})
test_that("08 ECDF honours explicit probability ticks", {
  seen <- NULL
  f <- ph_fun("plotECDF.default",.drawAxis=function(side,ax,at,labels,...) {
    if(side==2) seen <<- if(missing(labels)) ax$at else at
  })
  at <- c(0,.33,1)
  ph_plot(f(1:5,yax=list(at=at),stamp=FALSE))
  expect_equal(seen,at)
})
test_that("09 plotCor returns its matrix", {
  m <- cor(swiss)
  z <- ph_plot(plotCor(m,stamp=FALSE))
  expect_equal(dim(z),dim(m))
})
test_that("09 plotWeb returns node coordinates", {
  z <- ph_plot(plotWeb(cor(swiss),stamp=FALSE))
  expect_equal(c(length(z$x),length(z$y)),c(6L,6L))
})
test_that("09 plotMiss returns the row permutation", {
  d <- data.frame(a=c(1,NA,2),b=c(NA,2,3))
  o <- order.dendrogram(as.dendrogram(hclust(dist(is.na(d)*1),method="mcquitty")))
  expect_equal(ph_plot(plotMiss(d,cluster=TRUE,stamp=FALSE)),o)
})
test_that("09 clustering preserves a one-column matrix", {
  expect_no_error(ph_plot(plotMiss(data.frame(a=c(1,NA,2)),cluster=TRUE)))
})
test_that("10 single-row stacked bars support connectors", {
  expect_no_error(ph_plot(plotBar(matrix(1:3,1),connLines=TRUE)))
})


test_that("11 finite values survive fixed-point rounding", {
  s <- as.character(fm(1e308, sci = 400, digits = 2, decMark = ".", bigMark = ""))
  # compare the string itself: as.numeric() overflows on platforms where
  # long double == double (macOS arm64), since R_strtod accumulates the
  # decimals before rescaling. Digits beyond double precision depend on the
  # C library (sprintf() on Windows deviates), so only the leading 16 digits
  # and the length (309 integer digits) are tested
  expect_match(s, "^10{15}[0-9]+[.]00$")
  expect_identical(nchar(s), 312L)
})

test_that("07 graphics margins do not migrate across devices", {
  ph_plot({
    par(mar=c(3,3,3,3))
    plotLines(1:4,legend=FALSE,stamp=FALSE)
    m <- par("mar")
    ph_plot({
      par(mar=m)
      ph_fun(".withGraphicsState")({ observed <- par("mar") },stamp=FALSE)
      expect_equal(observed,m)
    })
  })
})
test_that("10 stacked connectors begin at the actual right edge", {
  x0 <- NULL
  conn <- ph_fun(".drawConnLines",segments=function(a,...) x0 <<- a)
  f <- ph_fun("plotBar",.drawConnLines=conn)
  b <- ph_plot(f(matrix(1:6,2),width=2,connLines=TRUE,stamp=FALSE))
  expect_equal(as.numeric(x0), as.numeric(b)[1:2]+1)
})
test_that("12 Cartesian default limits contain the curve", {
  ph_plot({
    z <- plotFun(y ~ 100+x, stamp=FALSE)
    expect_true(all(z$y >= par("usr")[3] & z$y <= par("usr")[4]))
  })
})
test_that("12 pi is not the running variable", {
  expect_no_error(z <- ph_plot(plotFun(y ~ sin(2*pi*x), n=5,stamp=FALSE)))
  if (exists("z", inherits=FALSE))
    expect_equal(z$y,c(0,1,0,-1,0),tolerance=1e-12)
})
test_that("12 an undefined point must interrupt the polyline", {
  path <- NULL
  f <- ph_fun("plotFun",lines=function(x,y,...) {
    path <<- c(path,NA_real_,ifelse(is.finite(y),x,NA_real_))
  })
  ph_plot(f(y ~ 1/x,from=-1,to=1,n=5,stamp=FALSE))
  expect_true(any(path<0,na.rm=TRUE) && any(path>0,na.rm=TRUE))
  expect_false(any(head(path,-1)<0 & tail(path,-1)>0,na.rm=TRUE))
})
test_that("12 a constant parametric coordinate spans the grid", {
  expect_no_error(z <- ph_plot(plotFun(list(x ~ t,y ~ 1),n=4,stamp=FALSE)))
  if (exists("z", inherits=FALSE))
    expect_equal(z$y,rep(1,4))
})
