# Compare 3D point coordinates

Compares two sets of corresponding 3D points by calculating coordinate
differences and Euclidean distances.

## Usage

``` r
comparePoints(points, reference)
```

## Arguments

- points:

  Numeric matrix with three rows containing the X, Y and Z coordinates
  of the points to be compared.

- reference:

  Numeric matrix with three rows containing the corresponding reference
  coordinates.

## Value

A data frame containing the point identifiers, coordinate differences
(DX, DY and DZ) and Euclidean distances.

## Details

Coordinate differences are computed as the point coordinates minus the
reference coordinates. If both matrices have column names, points are
matched by their identifiers. Otherwise, points are matched by column
position.

## See also

[`euclideanDistance()`](https://modes-cemi.github.io/dimControl/reference/euclideanDistance.md),
[`plotDeviations()`](https://modes-cemi.github.io/dimControl/reference/plotDeviations.md)

## Examples

``` r
reference <- rbind(
  X = c(A = 0, B = 0),
  Y = c(A = 0, B = 0),
  Z = c(A = 0, B = 0)
)

points <- rbind(
  X = c(A = 3, B = 0),
  Y = c(A = 4, B = 0),
  Z = c(A = 0, B = -2)
)

comparePoints(points, reference)
#>   Point DX DY DZ Distance
#> 1     A  3  4  0        5
#> 2     B  0  0 -2        2
```
