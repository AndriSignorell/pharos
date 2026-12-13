# Ellipse Geometry

Create an elliptic geometry.

## Usage

``` r
ellipse(x = 0, y = 0, radiusX = 1, radiusY = radiusX, nPoints = 100)
```

## Arguments

- x, y:

  centre coordinates.

- radiusX, radiusY:

  horizontal and vertical radius.

- nPoints:

  number of points used to approximate the ellipse.

## Value

An object inheriting from class `"ellipseGeometry"`.

## Details

Use
[`rotate()`](https://andrisignorell.github.io/pharos/reference/rotate.md)
to rotate the resulting geometry.

## See also

Other geometry.structures:
[`arc()`](https://andrisignorell.github.io/pharos/reference/arc.md),
[`band()`](https://andrisignorell.github.io/pharos/reference/band.md),
[`bezier()`](https://andrisignorell.github.io/pharos/reference/bezier.md),
[`circle()`](https://andrisignorell.github.io/pharos/reference/circle.md),
[`polygonX()`](https://andrisignorell.github.io/pharos/reference/polygonX.md),
[`regPolygon()`](https://andrisignorell.github.io/pharos/reference/regPolygon.md),
[`ring()`](https://andrisignorell.github.io/pharos/reference/ring.md)

## Examples

``` r
canvas(xlim = c(-2, 2))

e <- ellipse(radiusX = 1.8, radiusY = 0.8)
polygonX(e, col = "lightblue")

# the same ellipse, rotated by 45 degrees
polygonX(rotate(e, theta = pi/4), border = "red")

```
