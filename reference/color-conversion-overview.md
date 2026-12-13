# Color Conversion Functions in pharos

pharos provides a family of functions for converting colors between
representations. Read each matrix as **row -\> column**: the cell at row
X, column Y is the function that converts a color from representation X
to representation Y. `-` marks the diagonal (no self-conversion), `.`
marks a combination with no direct function. RGB is the hub between the
two tables below.

## R color, hex, HSV, and RGB

|  |  |  |  |  |
|----|----|----|----|----|
| From \\ To | Col | Hex | HSV | RGB |
| **Col** | \- | [`colToHex()`](https://andrisignorell.github.io/pharos/reference/colToHex.md) | [`colToHsv()`](https://andrisignorell.github.io/pharos/reference/colToHSV.md) | [`colToRgb()`](https://andrisignorell.github.io/pharos/reference/colToRGB.md) |
| **Hex** | [`hexToCol()`](https://andrisignorell.github.io/pharos/reference/hexToCol.md) | \- | . | [`hexToRgb()`](https://andrisignorell.github.io/pharos/reference/hexToRGB.md) |
| **HSV** | . | . | \- | . |
| **RGB** | [`rgbToCol()`](https://andrisignorell.github.io/pharos/reference/RGBToCol.md) | [`rgbToHex()`](https://andrisignorell.github.io/pharos/reference/RGBToHex.md) | . | \- |

*"Col" is any valid R color specification (name, hex string, or palette
index) as accepted by*
[`grDevices::col2rgb()`](https://rdrr.io/r/grDevices/col2rgb.html). No
function starts from HSV: it is only ever a conversion target (via
[`colToHsv()`](https://andrisignorell.github.io/pharos/reference/colToHSV.md)),
not a source – see the note below the second table for the reason this
gap is left open.

## RGB, CMY, CMYK, and long integer

|  |  |  |  |  |
|----|----|----|----|----|
| From \\ To | CMY | CMYK | Long | RGB |
| **CMY** | \- | [`cmyToCmyk()`](https://andrisignorell.github.io/pharos/reference/CMYToCMYK.md) | . | . |
| **CMYK** | [`cmykToCmy()`](https://andrisignorell.github.io/pharos/reference/CMYKToCMY.md) | \- | . | [`cmykToRgb()`](https://andrisignorell.github.io/pharos/reference/CMYKToRGB.md) |
| **Long** | . | . | \- | [`longToRgb()`](https://andrisignorell.github.io/pharos/reference/longToRGB.md) |
| **RGB** | [`rgbToCmy()`](https://andrisignorell.github.io/pharos/reference/RGBToCMY.md) | . | [`rgbToLong()`](https://andrisignorell.github.io/pharos/reference/RGBToLong.md) | \- |

## Not part of either conversion matrix

Two related functions transform a color without changing its
representation, so they don't fit a row/column slot above:

|  |  |
|----|----|
| Function | Purpose |
| [`colToOpaque()`](https://andrisignorell.github.io/pharos/reference/colToOpaque.md) | Computes the equivalent opaque color for a transparent color against a background – Hex stays Hex |
| [`grayScale()`](https://andrisignorell.github.io/pharos/reference/grayscale.md) | Converts colors to grayscale using luminance weighting – Col stays Col |

## Why HSV has no source functions

Base R already provides the HSV -\> Col/Hex direction via
[`grDevices::hsv()`](https://rdrr.io/r/grDevices/hsv.html), which builds
a hex color string directly from h/s/v values – the same role
[`rgb()`](https://rdrr.io/r/grDevices/rgb.html) plays for RGB triplets.
pharos deliberately doesn't duplicate it; chain
[`hsv()`](https://rdrr.io/r/grDevices/hsv.html) into
[`colToRgb()`](https://andrisignorell.github.io/pharos/reference/colToRGB.md)
or
[`colToHex()`](https://andrisignorell.github.io/pharos/reference/colToHex.md)
instead (see examples).

## See also

[`grDevices::col2rgb()`](https://rdrr.io/r/grDevices/col2rgb.html),
[`grDevices::hsv()`](https://rdrr.io/r/grDevices/hsv.html)

## Examples

``` r
# A "." in the matrix means chaining two functions through a hub
# (usually RGB or Col), not a missing feature.

# CMY -> RGB: no direct function: CMY -> CMYK -> RGB
c(0.2, 0.6, 0.9) |> cmyToCmyk() |> cmykToRgb()
#>     R   G   B
#> C 0.8 0.4 0.1

# Long integer -> R color name: Long -> RGB -> Col
255 |> longToRgb() |> rgbToCol()
#> [1] "red"

# HSV -> RGB: base R's hsv() bridges the gap noted above
hsv(h = 0.6, s = 0.8, v = 0.9) |> colToRgb()
#>       [,1]
#> red     46
#> green  119
#> blue   230
```
