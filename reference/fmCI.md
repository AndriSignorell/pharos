# Format Confidence Intervals

Format confidence intervals using a flexible template.

## Usage

``` r
fmCI(x, template = NULL, ...)
```

## Arguments

- x:

  the numerical values, given in the order in which they are used in the
  template.

- template:

  character string as template for the desired format. %s are the
  placeholders for the numerical values. Default is
  `` `"%s [%s, %s]"` `` for `<est> [<lci>, <uci>]`.

- ...:

  the dots are passed on to the
  [`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)
  function.

## Value

a formatted string

## Details

With `sigDigits`, the estimate and its bounds are rounded to the same
decimal position, the one that gives the estimate `sigDigits`
significant digits: `fmCI(c(15.7, 3.2, 72), sigDigits = 2)` gives
`"16 [3, 72]"`, not `"16 [3.2, 72]"`. Without an estimate (`x` of length
2) the larger bound in absolute value sets the position. With
`fmt = "%"` the position is counted on the percentage scale
(`"16% [12%, 20%]"`); in scientific notation each mantissa gets the
decimals that reach it (`"1.6e+08 [1.2e+08, 2.0e+08]"`). Whether a value
goes scientific is decided for each value, as in
[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md).
`sigDigits` and `fmt` may also come with a Style
(`fmt = style(fmt = "%", sigDigits = 2)`). A matrix or data frame is
formatted row by row, each row with its own position.

## See also

[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md)

Other format:
[`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md),
[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md),
[`print.Unit()`](https://andrisignorell.github.io/pharos/reference/print.Unit.md),
[`style()`](https://andrisignorell.github.io/pharos/reference/style.md),
[`unit()`](https://andrisignorell.github.io/pharos/reference/unit.md)

## Examples

``` r

x <- c(est=2.1, lci=1.5, uci=3.8)

# default template
fmCI(x)
#> [1] "2.1 [1.5, 3.8]"
# user defined template (note the double percent code)
fmCI(x, template="%s (95%%-CI %s-%s)", digits=1)
#> [1] "2.1 (95%-CI 1.5-3.8)"

# significant digits, one decimal position for estimate and bounds
fmCI(c(15.7, 3.2, 72.0), sigDigits = 2)
#> [1] "16 [3, 72]"
fmCI(c(4845.4, 4557.0, 5148.7), sigDigits = 2, bigMark = "'")
#> [1] "4'800 [4'600, 5'100]"

# in higher datastructures
tapply(warpbreaks$breaks, warpbreaks$wool, 
       function(x) fmCI(c(mean(x), t.test(x)$conf.int),
                        digits=1))
#>                   A                   B 
#> "31.0 [24.8, 37.3]" "25.3 [21.6, 28.9]" 
```
