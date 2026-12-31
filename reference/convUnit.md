# Symbolic Unit Conversion Engine

Converts numeric values between units using a symbolic unit system,
SI-derived expansions, and graph-based conversion for non-SI units.

## Usage

``` r
convUnit(x, from, to, prefix = NULL, units = NULL)
```

## Arguments

- x:

  numeric value(s) to convert.

- from:

  character string specifying the source unit.

- to:

  character string specifying the target unit.

- prefix:

  data frame of SI prefixes with columns `abbr` and `mult`. Defaults to
  [Prefix](https://andrisignorell.github.io/pharos/reference/Prefix.md);
  prefixes added to it are recognised.

- units:

  data frame of unit conversion factors with columns `from`, `to`, and
  `fact`. Defaults to
  [Units](https://andrisignorell.github.io/pharos/reference/Units.md).

## Value

Numeric value(s) converted to the target unit.

## Details

Supports:

- SI base units (m, kg, s, A, K, mol, cd)

- Derived units (N, Pa, J, W, Hz)

- Prefixes (k, m, etc.; `u` for micro), see
  [Prefix](https://andrisignorell.github.io/pharos/reference/Prefix.md)

- Compound units (e.g. `"km/h"`, `"kg*m/s^2"`)

- Unit powers (e.g. `"m2"`, `"s^-1"`)

- Temperature conversion (C, F, K)

The function internally:

1.  Parses units into symbolic components

2.  Expands derived units (e.g. `N = kg*m/s^2`)

3.  Computes dimensional vectors

4.  Applies prefix scaling

5.  Uses a graph search (Dijkstra) for non-SI conversions

The function checks dimensional consistency before conversion. If units
are not compatible, an error is thrown.

For non-SI units (e.g. `"mi"`, `"bar"`), conversion paths are resolved
via a graph representation of
[Units](https://andrisignorell.github.io/pharos/reference/Units.md).

Temperature conversions are handled separately and do not use
multiplicative scaling.

## See also

[Units](https://andrisignorell.github.io/pharos/reference/Units.md),
[Prefix](https://andrisignorell.github.io/pharos/reference/Prefix.md)

Other format:
[`fm()`](https://andrisignorell.github.io/pharos/reference/fm.md),
[`fmCI()`](https://andrisignorell.github.io/pharos/reference/fmCI.md),
[`print.Unit()`](https://andrisignorell.github.io/pharos/reference/print.Unit.md),
[`style()`](https://andrisignorell.github.io/pharos/reference/style.md),
[`unit()`](https://andrisignorell.github.io/pharos/reference/unit.md)

## Examples

``` r
convUnit(100, "km/h", "m/s")
#> [1] 27.77778

convUnit(1, "N", "kg*m/s^2")
#> [1] 1
convUnit(1, "Pa", "N/m^2")
#> [1] 1
convUnit(25, "C", "F")
#> [1] 77
convUnit(1, "ml", "l")
#> [1] 0.001
convUnit(1, "kWh", "MJ")
#> [1] 3.6

# the available units, and how to add one of your own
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
myUnits <- rbind(Units[c("from", "to", "fact")],
                 data.frame(from = "furlong", to = "m", fact = 201.168))
convUnit(1, "mi", "furlong", units = myUnits)
#> [1] 8
```
