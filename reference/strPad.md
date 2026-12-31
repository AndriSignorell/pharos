# Pad a String With Justification

`strPad` will fill a string x with defined characters to fit a given
length.

## Usage

``` r
strPad(x, width = NULL, pad = " ", align = c("left", "right", "center"))
```

## Arguments

- x:

  a vector of strings to be padded

- width:

  minimum width of the padded string. If x is a vector and width is left
  to NULL, it will be set to the length of the largest string in x.

- pad:

  string to pad with. Will be repeated as often as necessary. Default is
  " ".

- align:

  adjustment of the old string, one of `"left"`, `"right"`, `"center"`.
  If set to `"left"` the old string will be adjusted on the left and the
  new characters will be filled in on the right side.

## Value

the string

## Details

Strings with more characters than `width` are returned unchanged, use
[`strTrunc()`](https://andrisignorell.github.io/pharos/reference/strTrunc.md)
or
[`strLeft()`](https://andrisignorell.github.io/pharos/reference/strLeftRight.md)
to shorten them. `NA`s remain `NA`.

## See also

[string-overview](https://andrisignorell.github.io/pharos/reference/string-overview.md)
for an overview of all string utilities in pharos.
[`strAlign()`](https://andrisignorell.github.io/pharos/reference/strAlign.md),
[`strTrunc()`](https://andrisignorell.github.io/pharos/reference/strTrunc.md)

## Examples

``` r

strPad("My string", 25, "XoX", "center")
#> [1] "XoXXoXXoMy stringXoXXoXXo"
 # [1] "XoXXoXXoMy stringXXoXXoXX"
```
