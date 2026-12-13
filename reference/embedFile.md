# Base64-encode a file

The building block behind
[`asImg()`](https://andrisignorell.github.io/pharos/reference/asImg.md)
and
[`asFileLink()`](https://andrisignorell.github.io/pharos/reference/asFileLink.md):
reads a file and returns its contents base64-encoded, ready to be placed
in a data URI or in any container format that carries binary payloads as
text.

## Usage

``` r
embedFile(path)
```

## Arguments

- path:

  path to an existing file

## Value

a single character string

## See also

Other html:
[`asFileLink()`](https://andrisignorell.github.io/pharos/reference/asFileLink.md),
[`asHtml()`](https://andrisignorell.github.io/pharos/reference/asHtml.md),
[`asImg()`](https://andrisignorell.github.io/pharos/reference/asImg.md),
[`escapeHtml()`](https://andrisignorell.github.io/pharos/reference/escapeHtml.md),
[`htmlNotation`](https://andrisignorell.github.io/pharos/reference/htmlNotation.md),
[`htmlSubscript`](https://andrisignorell.github.io/pharos/reference/htmlSubscript.md),
[`preview()`](https://andrisignorell.github.io/pharos/reference/preview.md),
[`preview.html()`](https://andrisignorell.github.io/pharos/reference/preview.html.md),
[`toHtmlTable()`](https://andrisignorell.github.io/pharos/reference/toHtmlTable.md)

## Examples

``` r
fn <- tempfile(fileext = ".txt")
writeLines("hello", fn)
substr(embedFile(fn), 1, 8)
#> [1] "aGVsbG8K"
unlink(fn)
```
