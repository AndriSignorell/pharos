# Metric Prefixes

SI metric prefixes from quetta (\\10^{30}\\) down to quecto
(\\10^{-30}\\), with their name, symbol and multiplier. Used as default
lookup table by
[`convUnit`](https://andrisignorell.github.io/pharos/reference/convUnit.md)
and for SI-prefix formatting in
[`fm`](https://andrisignorell.github.io/pharos/reference/fm.md).

## Usage

``` r
Prefix
```

## Format

A `data.frame` with 24 rows and 3 columns:

- pref:

  `character`, name of the prefix (e.g. `"kilo"`).

- abbr:

  `character`, symbol of the prefix (e.g. `"k"`); `"u"` is used for
  micro.

- mult:

  `numeric`, multiplier, i.e. the power of ten the prefix stands for
  (e.g. `1000`).

## Value

A `data.frame` as described under *Format*; the object is a constant,
not a function.

## See also

[`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md),
[Units](https://andrisignorell.github.io/pharos/reference/Units.md)

## Examples

``` r
Prefix
#>      pref abbr  mult
#> 1  quetta    Q 1e+30
#> 2   ronna    R 1e+27
#> 3   yotta    Y 1e+24
#> 4   zetta    Z 1e+21
#> 5     exa    E 1e+18
#> 6    peta    P 1e+15
#> 7    tera    T 1e+12
#> 8    giga    G 1e+09
#> 9    mega    M 1e+06
#> 10   kilo    k 1e+03
#> 11  hecto    h 1e+02
#> 12   deca   da 1e+01
#> 13   deci    d 1e-01
#> 14  centi    c 1e-02
#> 15  milli    m 1e-03
#> 16  micro    u 1e-06
#> 17   nano    n 1e-09
#> 18   pico    p 1e-12
#> 19  femto    f 1e-15
#> 20   atto    a 1e-18
#> 21  zepto    z 1e-21
#> 22  yocto    y 1e-24
#> 23  ronto    r 1e-27
#> 24 quecto    q 1e-30
Prefix[Prefix$abbr == "k", ]
#>    pref abbr mult
#> 10 kilo    k 1000
```
