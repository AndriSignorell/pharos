# 📦 pharos

**Title:** Descriptive Statistics Graphics and Utilities  
**License:** GPL (≥ 2)

## 🧩 Overview

`pharos` is the graphics layer of the **DescToolsX ecosystem**. It draws
statistical graphics on top of base graphics — distribution and density
displays, bivariate and categorical plots, diagnostic and model
evaluation panels — and supplies the colour, geometry, formatting and
HTML tools they are built from.

A theme system resolves colours, symbols and layout centrally, so the
look of a whole analysis can be set once instead of being repeated at
every call.

The package is self-contained and usable without the rest of the suite.

📖 **Documentation:** <https://andrisignorell.github.io/pharos/>

## ⚙️ Installation

``` r

install.packages("pharos")
```

Or the development version from GitHub:

``` r

remotes::install_github("AndriSignorell/pharos")
```

## 📚 Core Features

### 🔹 Univariate and Distribution Plots

- [`plotFreqDist()`](https://andrisignorell.github.io/pharos/reference/plotFreqDist.md),
  [`plotDens()`](https://andrisignorell.github.io/pharos/reference/plotDens.md),
  [`plotECDF()`](https://andrisignorell.github.io/pharos/reference/plotECDF.md),
  [`plotProbDist()`](https://andrisignorell.github.io/pharos/reference/plotProbDist.md)
- [`plotBox()`](https://andrisignorell.github.io/pharos/reference/plotBox.md),
  [`plotViolin()`](https://andrisignorell.github.io/pharos/reference/plotViolin.md),
  [`plotRidge()`](https://andrisignorell.github.io/pharos/reference/plotRidge.md),
  [`plotDensBox()`](https://andrisignorell.github.io/pharos/reference/plotDensBox.md)
- [`plotDot()`](https://andrisignorell.github.io/pharos/reference/plotDot.md),
  [`plotBar()`](https://andrisignorell.github.io/pharos/reference/plotBar.md),
  [`plotBag()`](https://andrisignorell.github.io/pharos/reference/plotBag.md),
  [`plotQQ()`](https://andrisignorell.github.io/pharos/reference/plotQQ.md)
- [`plotLines()`](https://andrisignorell.github.io/pharos/reference/plotLines.md),
  [`plotTimeSeries()`](https://andrisignorell.github.io/pharos/reference/plotTimeSeries.md),
  [`plotFun()`](https://andrisignorell.github.io/pharos/reference/plotFun.md)

### 🔹 Bivariate and Multivariate Plots

- [`plotXY()`](https://andrisignorell.github.io/pharos/reference/plotXY.md),
  [`plotBubble()`](https://andrisignorell.github.io/pharos/reference/plotBubble.md),
  [`plotDens2D()`](https://andrisignorell.github.io/pharos/reference/plotDens2D.md),
  [`plotHexbin()`](https://andrisignorell.github.io/pharos/reference/plotHexbin.md)
- [`plotCor()`](https://andrisignorell.github.io/pharos/reference/plotCor.md),
  [`plotAssoc()`](https://andrisignorell.github.io/pharos/reference/plotAssoc.md),
  [`plotMosaic()`](https://andrisignorell.github.io/pharos/reference/plotMosaic.md),
  [`plotHeatmap()`](https://andrisignorell.github.io/pharos/reference/plotHeatmap.md)
- [`plotTernary()`](https://andrisignorell.github.io/pharos/reference/plotTernary.md),
  [`plotPolar()`](https://andrisignorell.github.io/pharos/reference/plotPolar.md),
  [`plotCirc()`](https://andrisignorell.github.io/pharos/reference/plotCirc.md),
  [`plotSankey()`](https://andrisignorell.github.io/pharos/reference/plotSankey.md),
  [`plotWeb()`](https://andrisignorell.github.io/pharos/reference/plotWeb.md),
  [`plotTreemap()`](https://andrisignorell.github.io/pharos/reference/plotTreemap.md)

### 🔹 Model and Diagnostic Displays

- [`plotLift()`](https://andrisignorell.github.io/pharos/reference/plotLift.md),
  [`plotPropCI()`](https://andrisignorell.github.io/pharos/reference/plotPropCI.md),
  [`plotMiss()`](https://andrisignorell.github.io/pharos/reference/plotMiss.md),
  [`plotCatDist()`](https://andrisignorell.github.io/pharos/reference/plotCatDist.md)
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods for
  Bland-Altman and Lorenz curve objects,
  [`plotBinaryTree()`](https://andrisignorell.github.io/pharos/reference/binaryTree.md)
- [`lines()`](https://rdrr.io/r/graphics/lines.html) methods for `lm`
  and `loess` fits

### 🔹 Layout and Faceting

- [`plotFacet()`](https://andrisignorell.github.io/pharos/reference/plotFacet.md)
  — panel layouts with a user-supplied panel function
- [`canvas()`](https://andrisignorell.github.io/pharos/reference/canvas.md),
  [`plotArea()`](https://andrisignorell.github.io/pharos/reference/plotArea.md),
  [`mar()`](https://andrisignorell.github.io/pharos/reference/mar.md),
  [`abcCoords()`](https://andrisignorell.github.io/pharos/reference/abcCoords.md),
  [`axisBreak()`](https://andrisignorell.github.io/pharos/reference/axisBreak.md),
  [`axTicksPosixct()`](https://andrisignorell.github.io/pharos/reference/axTicksPosixct.md),
  [`axisFmt()`](https://andrisignorell.github.io/pharos/reference/axisFmt.md)
- [`spreadOut()`](https://andrisignorell.github.io/pharos/reference/spreadOut.md),
  [`lineToUser()`](https://andrisignorell.github.io/pharos/reference/lineToUser.md),
  [`isValidPlotRegion()`](https://andrisignorell.github.io/pharos/reference/isValidPlotRegion.md)

### 🔹 Annotation

- [`boxedText()`](https://andrisignorell.github.io/pharos/reference/boxedText.md),
  [`barText()`](https://andrisignorell.github.io/pharos/reference/barText.md),
  [`textLegend()`](https://andrisignorell.github.io/pharos/reference/textLegend.md),
  [`colLegend()`](https://andrisignorell.github.io/pharos/reference/colLegend.md),
  [`errBars()`](https://andrisignorell.github.io/pharos/reference/errBars.md),
  [`band()`](https://andrisignorell.github.io/pharos/reference/band.md),
  [`stamp()`](https://andrisignorell.github.io/pharos/reference/stamp.md),
  [`titleRect()`](https://andrisignorell.github.io/pharos/reference/titleRect.md),
  [`lineSep()`](https://andrisignorell.github.io/pharos/reference/lineSep.md)

### 🔹 Colour

- Conversions:
  [`colToHex()`](https://andrisignorell.github.io/pharos/reference/colToHex.md),
  [`colToRgb()`](https://andrisignorell.github.io/pharos/reference/colToRGB.md),
  [`colToHsv()`](https://andrisignorell.github.io/pharos/reference/colToHSV.md),
  [`hexToRgb()`](https://andrisignorell.github.io/pharos/reference/hexToRGB.md),
  [`rgbToCmy()`](https://andrisignorell.github.io/pharos/reference/RGBToCMY.md),
  [`cmykToRgb()`](https://andrisignorell.github.io/pharos/reference/CMYKToRGB.md),
  [`longToRgb()`](https://andrisignorell.github.io/pharos/reference/longToRGB.md)
- Manipulation:
  [`addOpacity()`](https://andrisignorell.github.io/pharos/reference/addOpacity.md),
  [`fade()`](https://andrisignorell.github.io/pharos/reference/fade.md),
  [`darken()`](https://andrisignorell.github.io/pharos/reference/darken.md),
  [`lighten()`](https://andrisignorell.github.io/pharos/reference/lighten.md),
  [`shade()`](https://andrisignorell.github.io/pharos/reference/shade.md),
  [`mixCol()`](https://andrisignorell.github.io/pharos/reference/mixCol.md),
  [`contrastCol()`](https://andrisignorell.github.io/pharos/reference/contrastCol.md),
  [`grayScale()`](https://andrisignorell.github.io/pharos/reference/grayscale.md)
- Palettes:
  [`pal()`](https://andrisignorell.github.io/pharos/reference/pal.md),
  [`palNames()`](https://andrisignorell.github.io/pharos/reference/palNames.md),
  [`hcol()`](https://andrisignorell.github.io/pharos/reference/hcol.md),
  [`findCol()`](https://andrisignorell.github.io/pharos/reference/findCol.md),
  [`setBackCol()`](https://andrisignorell.github.io/pharos/reference/setBackCol.md)

### 🔹 Geometry

- [`arc()`](https://andrisignorell.github.io/pharos/reference/arc.md),
  [`bezier()`](https://andrisignorell.github.io/pharos/reference/bezier.md),
  [`circle()`](https://andrisignorell.github.io/pharos/reference/circle.md),
  [`ellipse()`](https://andrisignorell.github.io/pharos/reference/ellipse.md),
  [`ring()`](https://andrisignorell.github.io/pharos/reference/ring.md),
  [`polygonX()`](https://andrisignorell.github.io/pharos/reference/polygonX.md),
  [`regPolygon()`](https://andrisignorell.github.io/pharos/reference/regPolygon.md),
  [`polarGrid()`](https://andrisignorell.github.io/pharos/reference/polarGrid.md)
- [`rotate()`](https://andrisignorell.github.io/pharos/reference/rotate.md),
  [`transformXY()`](https://andrisignorell.github.io/pharos/reference/transformXY.md),
  coordinate conversions, degree/radian conversion,
  [`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md)

### 🔹 Formatting and Strings

- [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md),
  [`fmCI()`](https://andrisignorell.github.io/pharos/reference/fmCI.md),
  [`unit()`](https://andrisignorell.github.io/pharos/reference/unit.md),
  [`ftable()`](https://rdrr.io/r/stats/ftable.html) method for lists
- [`strAbbr()`](https://andrisignorell.github.io/pharos/reference/strAbbr.md),
  [`strAlign()`](https://andrisignorell.github.io/pharos/reference/strAlign.md),
  [`strCap()`](https://andrisignorell.github.io/pharos/reference/strCap.md),
  [`strChop()`](https://andrisignorell.github.io/pharos/reference/strChop.md),
  [`strPad()`](https://andrisignorell.github.io/pharos/reference/strPad.md),
  [`strTrunc()`](https://andrisignorell.github.io/pharos/reference/strTrunc.md),
  [`strRev()`](https://andrisignorell.github.io/pharos/reference/strRev.md),
  [`strDist()`](https://andrisignorell.github.io/pharos/reference/strDist.md),
  [`strSpell()`](https://andrisignorell.github.io/pharos/reference/strSpell.md),
  [`strExtract()`](https://andrisignorell.github.io/pharos/reference/strExtract.md)

### 🔹 HTML Output

- [`asHtml()`](https://andrisignorell.github.io/pharos/reference/asHtml.md),
  [`toHtmlTable()`](https://andrisignorell.github.io/pharos/reference/toHtmlTable.md),
  [`escapeHtml()`](https://andrisignorell.github.io/pharos/reference/escapeHtml.md),
  [`htmlHat()`](https://andrisignorell.github.io/pharos/reference/htmlNotation.md),
  [`htmlBar()`](https://andrisignorell.github.io/pharos/reference/htmlNotation.md),
  `%_%`,
  [`asImg()`](https://andrisignorell.github.io/pharos/reference/asImg.md),
  [`asFileLink()`](https://andrisignorell.github.io/pharos/reference/asFileLink.md),
  [`embedFile()`](https://andrisignorell.github.io/pharos/reference/embedFile.md),
  [`preview()`](https://andrisignorell.github.io/pharos/reference/preview.md)

## 🚀 Design Principles

- **Consistent** — lowerCamelCase API and uniform argument conventions
  across the whole DescToolsX suite
- **Themed** — colours, symbols and layout resolved centrally through
  [`getTheme()`](https://andrisignorell.github.io/pharos/reference/theme.md),
  [`setTheme()`](https://andrisignorell.github.io/pharos/reference/theme.md)
  /
  [`resetTheme()`](https://andrisignorell.github.io/pharos/reference/theme.md)
  and
  [`style()`](https://andrisignorell.github.io/pharos/reference/style.md)
- **Base graphics** — no grid, no extra graphics stack; plots compose
  with everything already in R
- **Fast** — performance-critical routines implemented in Rcpp

## 🧪 Example

``` r

library(pharos)

# distribution overview: histogram, density, boxplot, ecdf in one panel
plotFreqDist(rnorm(500))

# named plot positions without arithmetic
plot(rnorm(20), type = "n")
xy <- abcCoords("topleft", inset = 1)
text(xy$xy$x, xy$xy$y, "annotation", adj = xy$adj)

# colour manipulation
fade(pal("dark"), 0.4)

# faceting: one panel per sample, drawn by a panel function
samples <- lapply(split(iris, iris$Species),
                  function(d) list(x = d$Sepal.Length, y = d$Petal.Length))

plotFacet(samples, dim = c(1, 3),
          FUN  = function(x, y, col, pch, ...) points(x, y, col = col, pch = pch),
          xlab = "Sepal length", ylab = "Petal length")

# flows between stages: one row per flow
plotSankey(data.frame(from  = c("A", "A", "B", "C", "D"),
                      to    = c("C", "D", "D", "E", "F"),
                      value = c(5, 3, 4, 5, 7)))
```

## 🧱 The Suite

`pharos` builds on `bedrock` (base utilities). `DescToolsX` (descriptive
statistics), `lumen` (tests and intervals), `alloy` (modelling), `pons`
(MS-Office) and `swissValet` (RStudio addins) complete the family.

## 🙏 Acknowledgements

Parts of the code and documentation were reviewed with the help of large
language models (OpenAI Codex, Anthropic Claude). Every suggestion was
assessed, edited and verified by the maintainer, who remains solely
responsible for the content of this package.

## 📜 License

GPL (≥ 2)
