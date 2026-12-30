# Unit Conversion Factors

Conversion factors between units of energy, mass, length, volume, time,
power and pressure. Used as default lookup table by
[`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md).

## Usage

``` r
Units
```

## Format

A `data.frame` with 86 rows and 5 columns:

- from:

  `character`, source unit.

- to:

  `character`, target unit.

- fact:

  `numeric`, multiplier: 1 `from` = `fact` `to`.

- uid:

  `character`, identifier of the conversion (e.g. `"yd-m"`).

- description:

  `character`, description of the source unit, `NA` for the calculated
  conversions.

## Value

A `data.frame` as described under *Format*; the object is a constant,
not a function.

## Details

The factors to the reference unit of each quantity (e.g. `"yd"` to
`"m"`) are the exact definitions wherever such exist; the conversions
among the other units (e.g. `"mi"` to `"yd"`) are calculated from them.
Temperatures are not contained, as they cannot be converted by a factor;
[`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md)
handles them separately.

Note that some names have several meanings: `"ton"` and `"tn"` are
metric tons, `"gal"` and `"fl oz"` are US units, `"cal"` is the
International Table calorie, `"hp"` is the mechanical and `"HP"` the
metric horsepower.

## See also

[`convUnit()`](https://andrisignorell.github.io/pharos/reference/convUnit.md),
[Prefix](https://andrisignorell.github.io/pharos/reference/Prefix.md)

## Examples

``` r
head(Units)
#>   from to         fact   uid
#> 1   Wh  J 3.600000e+03  Wh-J
#> 2  toe  J 4.186800e+10 toe-J
#> 3  cal  J 4.186800e+00 cal-J
#> 4   eV  J 1.602177e-19  eV-J
#> 5  ton  g 1.000000e+06 ton-g
#> 6   tn  g 1.000000e+06  tn-g
#>                                               description
#> 1          watt-hour, 1 Wh = 3600 Ws = 3600 J = 0.0036 MJ
#> 2 ton of oil equivalent (IEA), 1 toe = 10 Gcal = 41868 MJ
#> 3                           calorie (International Table)
#> 4                                            electronvolt
#> 5                                              metric ton
#> 6                                              metric ton

# all units directly related to the metre
subset(Units, to == "m")
#>    from to         fact   uid                                   description
#> 16   in  m 2.540000e-02  in-m inch (strangely, some people still use these)
#> 17   ft  m 3.048000e-01  ft-m                              foot = 12 inches
#> 18   yd  m 9.144000e-01  yd-m                                 yard = 3 feet
#> 19   mi  m 1.609344e+03  mi-m                              mile = 5280 feet
#> 20  nmi  m 1.852000e+03 nmi-m                                 nautical mile
#> 21   AA  m 1.000000e-10  AA-m                           1 angstrom = 100 pm
#> 22   au  m 1.495979e+11  au-m                             astronomical unit
```
