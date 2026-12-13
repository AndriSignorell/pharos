# Mark a character vector as HTML

Tags a character vector with the S3 class `"html"` so that it prints via
[`preview.html()`](https://andrisignorell.github.io/pharos/reference/preview.html.md)
as readable text instead of as a raw character vector.

## Usage

``` r
asHtml(x)
```

## Arguments

- x:

  a character vector, typically containing HTML markup

## Value

`x`, with class `"html"` added

## See also

Other html:
[`asFileLink()`](https://andrisignorell.github.io/pharos/reference/asFileLink.md),
[`asImg()`](https://andrisignorell.github.io/pharos/reference/asImg.md),
[`embedFile()`](https://andrisignorell.github.io/pharos/reference/embedFile.md),
[`escapeHtml()`](https://andrisignorell.github.io/pharos/reference/escapeHtml.md),
[`htmlNotation`](https://andrisignorell.github.io/pharos/reference/htmlNotation.md),
[`htmlSubscript`](https://andrisignorell.github.io/pharos/reference/htmlSubscript.md),
[`preview()`](https://andrisignorell.github.io/pharos/reference/preview.md),
[`preview.html()`](https://andrisignorell.github.io/pharos/reference/preview.html.md),
[`toHtmlTable()`](https://andrisignorell.github.io/pharos/reference/toHtmlTable.md)

## Examples

``` r
asHtml("<b>bold</b>")
#> <b>bold</b>
```
