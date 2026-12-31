#' Metric Prefixes
#'
#' SI metric prefixes from quetta (\eqn{10^{30}}) down to quecto
#' (\eqn{10^{-30}}), with their name, symbol and multiplier. Used as default
#' lookup table by \code{\link{convUnit}} and for SI-prefix formatting in
#' \code{\link{fm}}.
#'
#' @docType data
#' @name Prefix
#' @aliases constants
#' @format A \code{data.frame} with 24 rows and 3 columns:
#' \describe{
#'   \item{pref}{\code{character}, name of the prefix (e.g. \code{"kilo"}).}
#'   \item{abbr}{\code{character}, symbol of the prefix (e.g. \code{"k"});
#'     \code{"u"} is used for micro.}
#'   \item{mult}{\code{numeric}, multiplier, i.e. the power of ten the
#'     prefix stands for (e.g. \code{1000}).}
#' }
#' @returns A \code{data.frame} as described under \emph{Format}; the object
#'   is a constant, not a function.
#' @seealso [convUnit()], [Units]
#' @keywords datasets
#' @examples
#' Prefix
#' Prefix[Prefix$abbr == "k", ]
#' @export
Prefix <- data.frame(
  pref = c("quetta", "ronna", "yotta", "zetta", "exa", "peta", "tera", "giga", "mega", "kilo", 
           "hecto", "deca", "deci", "centi", "milli", "micro", "nano", 
           "pico", "femto", "atto", "zepto", "yocto", "ronto", "quecto"), 
  abbr = c("Q", "R", "Y", "Z", "E", "P", "T", "G", "M", "k", "h", "da", "d", "c", 
           "m", "u", "n", "p", "f", "a", "z", "y", "r", "q"), 
  mult = c(1e+30, 1e+27, 1e+24, 1e+21, 1e+18, 1e+15, 1e+12, 1000000000, 1000000, 1000, 100, 
           10, 0.1, 0.01, 0.001, 0.000001, 0.000000001, 1e-12, 1e-15, 
           1e-18, 1e-21, 1e-24, 1e-27, 1e-30)
)


#' Unit Conversion Factors
#'
#' Conversion factors between units of energy, mass, length, volume, time,
#' power and pressure. Used as default lookup table by [convUnit()].
#'
#' The factors to the reference unit of each quantity (e.g. `"yd"` to `"m"`)
#' are the exact definitions wherever such exist; the conversions among the
#' other units (e.g. `"mi"` to `"yd"`) are calculated from them.
#' Temperatures are not contained, as they cannot be converted by a factor;
#' [convUnit()] handles them separately.
#'
#' Note that some names have several meanings: `"ton"` and `"tn"` are metric
#' tons, `"gal"` and `"fl oz"` are US units, `"cal"` is the International
#' Table calorie, `"hp"` is the mechanical and `"HP"` the metric horsepower.
#'
#' @docType data
#' @name Units
#' @format A `data.frame` with 86 rows and 5 columns:
#' \describe{
#'   \item{from}{`character`, source unit.}
#'   \item{to}{`character`, target unit.}
#'   \item{fact}{`numeric`, multiplier: 1 `from` = `fact` `to`.}
#'   \item{uid}{`character`, identifier of the conversion
#'     (e.g. `"yd-m"`).}
#'   \item{description}{`character`, description of the source unit, `NA`
#'     for the calculated conversions.}
#' }
#' @returns A `data.frame` as described under *Format*; the object is a
#'   constant, not a function.
#' @seealso [convUnit()], [Prefix]
#' @keywords datasets
#' @examples
#' head(Units)
#' 
#' # all units directly related to the metre
#' subset(Units, to == "m")
#' @export
Units <- local({

  # factors to the reference unit of each quantity
  base <- utils::read.table(
    sep = "|", strip.white = TRUE, header = TRUE, quote = "",
    colClasses = c("character", "character", "numeric", "character"),
    text = "
    from  | to  | fact               | description
    Wh    | J   | 3600               | watt-hour, 1 Wh = 3600 Ws = 3600 J = 0.0036 MJ
    toe   | J   | 4.1868e10          | ton of oil equivalent (IEA), 1 toe = 10 Gcal = 41868 MJ
    cal   | J   | 4.1868             | calorie (International Table)
    eV    | J   | 1.602176634e-19    | electronvolt
    ton   | g   | 1e6                | metric ton
    tn    | g   | 1e6                | metric ton
    lb    | g   | 453.59237          | international avoirdupois pound
    oz    | g   | 28.349523125       | ounce (avoirdupois)
    ozt   | g   | 31.1034768         | ounce (troy)
    g     | kg  | 0.001              | gram
    min   | s   | 60                 | minute
    h     | s   | 3600               | hour
    d     | s   | 86400              | day
    w     | s   | 604800             | week
    a     | s   | 31557600           | year (assuming 365.25 days per year)
    in    | m   | 0.0254             | inch (strangely, some people still use these)
    ft    | m   | 0.3048             | foot = 12 inches
    yd    | m   | 0.9144             | yard = 3 feet
    mi    | m   | 1609.344           | mile = 5280 feet
    nmi   | m   | 1852               | nautical mile
    AA    | m   | 1e-10              | 1 angstrom = 100 pm
    au    | m   | 149597870700       | astronomical unit
    l     | m^3 | 0.001              | litre
    gal   | l   | 3.785411784        | US gallon
    fl oz | l   | 0.0295735295625    | fluid ounce (US), 1 gal = 128 fl oz
    hp    | W   | 745.69987158227022 | horsepower (mechanical)
    HP    | W   | 735.49875          | horsepower (metric), also PS, cv, hk, pk, ks
    psi   | Pa  | 6894.7572931683613 | pound-force per square inch
    bar   | Pa  | 1e5                | bar
    atm   | Pa  | 101325             | atmosphere (standard)
    mmHg  | Pa  | 133.322387415      | millimetre of mercury")

  # conversions among all units sharing the same reference unit
  derived <- lapply(split(base, base$to), function(b) {
    if (nrow(b) < 2L) return(NULL)
    i <- utils::combn(nrow(b), 2L)
    data.frame(from = b$from[i[1L, ]], to = b$from[i[2L, ]],
               fact = b$fact[i[1L, ]] / b$fact[i[2L, ]],
               description = NA_character_)
  })

  res <- do.call(rbind, c(list(base), derived))
  res$uid <- paste(res$from, sub("^", "", res$to, fixed = TRUE), sep = "-")
  rownames(res) <- NULL
  res[c("from", "to", "fact", "uid", "description")]
})
