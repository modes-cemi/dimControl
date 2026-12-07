#' Compare 3D point coordinates
#'
#' Compares two sets of corresponding 3D points by calculating coordinate differences
#' and Euclidean distances.
#'
#' @param points Numeric matrix with three rows containing the X, Y and Z coordinates
#' of the points to be compared.
#' @param reference Numeric matrix with three rows containing the corresponding
#' reference coordinates.
#'
#' @returns
#' A data frame containing the point identifiers, coordinate differences (DX, DY and DZ)
#' and Euclidean distances.
#'
#' @details
#' Coordinate differences are computed as the point coordinates minus the reference
#' coordinates. If both matrices have column names, points are matched by their
#' identifiers. Otherwise, points are matched by column position.
#'
#' @seealso [euclideanDistance()], [plotDeviations()]
#'
#' @examples
#' reference <- rbind(
#'   X = c(A = 0, B = 0),
#'   Y = c(A = 0, B = 0),
#'   Z = c(A = 0, B = 0)
#' )
#'
#' points <- rbind(
#'   X = c(A = 3, B = 0),
#'   Y = c(A = 4, B = 0),
#'   Z = c(A = 0, B = -2)
#' )
#'
#' comparePoints(points, reference)
#'
#' @export
comparePoints <- function(points, reference) {

  # Validate input matrices
  if (!is.matrix(points) || !is.matrix(reference) || !is.numeric(points) || !is.numeric(reference))
    stop("Both arguments must be numeric matrices")

  if (nrow(points) != 3 || nrow(reference) != 3)
    stop("Both matrices must have three rows")

  if (ncol(points) != ncol(reference) || ncol(points) == 0)
    stop("Both matrices must contain the same non-zero number of points")

  if (any(!is.finite(points)) || any(!is.finite(reference)))
    stop("Point coordinates must be finite")

  # Validate point identifiers
  if (anyDuplicated(colnames(points)) || anyDuplicated(colnames(reference)))
    stop("Point identifiers must be unique")

  # Match corresponding points by column names
  if (!is.null(colnames(points)) && !is.null(colnames(reference))) {

    if (!setequal(colnames(points), colnames(reference)))
      stop("Point identifiers must match")

    reference <- reference[, colnames(points), drop = FALSE]
  }

  # Point identifiers
  pointNames <- colnames(points)

  if (is.null(pointNames))
    pointNames <- colnames(reference)

  if (is.null(pointNames))
    pointNames <- seq_len(ncol(points))

  # Coordinate differences
  delta <- points - reference

  # Euclidean distances
  distance <- apply(delta, 2, euclideanDistance)

  # Return point deviations
  data.frame(
    Point = pointNames,
    DX = delta[1, ],
    DY = delta[2, ],
    DZ = delta[3, ],
    Distance = distance,
    row.names = NULL
  )
}
