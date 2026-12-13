# Subscript notation

Infix operator producing an HTML subscript, e.g. for indexed symbols
such as \\x_i\\.

## Usage

``` r
x %_% i
```

## Arguments

- x:

  a character vector (the base symbol)

- i:

  a character vector (the subscript), recycled against `x`

## Value

a character vector: `x` followed by `<sub>i</sub>`

## See also

Other html:
[`asFileLink()`](https://andrisignorell.github.io/pharos/reference/asFileLink.md),
[`asHtml()`](https://andrisignorell.github.io/pharos/reference/asHtml.md),
[`asImg()`](https://andrisignorell.github.io/pharos/reference/asImg.md),
[`embedFile()`](https://andrisignorell.github.io/pharos/reference/embedFile.md),
[`escapeHtml()`](https://andrisignorell.github.io/pharos/reference/escapeHtml.md),
[`htmlNotation`](https://andrisignorell.github.io/pharos/reference/htmlNotation.md),
[`preview()`](https://andrisignorell.github.io/pharos/reference/preview.md),
[`preview.html()`](https://andrisignorell.github.io/pharos/reference/preview.html.md),
[`toHtmlTable()`](https://andrisignorell.github.io/pharos/reference/toHtmlTable.md)

## Examples

``` r
"x" %_% "i"  # -> "x<sub>i</sub>"
#> [1] "x<sub>i</sub>"
```
