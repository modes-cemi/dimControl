# Compare segment lengths

Compares the lengths of corresponding segments defined by pairs of
points using Euclidean distances.

## Usage

``` r
compareSegmentLengths(points, reference, segments)
```

## Arguments

- points:

  Numeric matrix with three rows containing the X, Y and Z coordinates
  of the points to be compared.

- reference:

  Numeric matrix with three rows containing the corresponding reference
  coordinates.

- segments:

  Character matrix with two columns containing the identifiers of the
  endpoints of each segment. Row names identify the segments.

## Value

A data frame containing the segment identifiers, their lengths in both
sets of points and the length differences.

## Details

Segment lengths are calculated using
[`euclideanDistance()`](https://modes-cemi.github.io/dimControl/reference/euclideanDistance.md).
Length differences are computed as the segment lengths in `points` minus
the corresponding lengths in `reference`.

## See also

[`euclideanDistance()`](https://modes-cemi.github.io/dimControl/reference/euclideanDistance.md),
[`comparePoints()`](https://modes-cemi.github.io/dimControl/reference/comparePoints.md),
[`plotDeviations()`](https://modes-cemi.github.io/dimControl/reference/plotDeviations.md)

## Examples

``` r
reference <- rbind(
  X = c(A = 0, B = 10, C = 10),
  Y = c(A = 0, B = 0, C = 5),
  Z = c(A = 0, B = 0, C = 0)
)

points <- reference
points["X", "B"] <- 11

segments <- rbind(
  AB = c("A", "B"),
  BC = c("B", "C")
)

compareSegmentLengths(points, reference, segments)
#>   Segment   Length Reference Difference
#> 1      AB 11.00000        10 1.00000000
#> 2      BC  5.09902         5 0.09901951
```
