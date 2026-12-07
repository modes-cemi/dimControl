#' Compare segment lengths
#'
#' Compares the lengths of corresponding segments defined by pairs of points using
#' Euclidean distances.
#'
#' @param points Numeric matrix with three rows containing the X, Y and Z coordinates
#' of the points to be compared.
#' @param reference Numeric matrix with three rows containing the corresponding
#' reference coordinates.
#' @param segments Character matrix with two columns containing the identifiers of
#' the endpoints of each segment. Row names identify the segments.
#'
#' @returns
#' A data frame containing the segment identifiers, their lengths in both sets of
#' points and the length differences.
#'
#' @details
#' Segment lengths are calculated using [euclideanDistance()]. Length differences
#' are computed as the segment lengths in `points` minus the corresponding lengths
#' in `reference`.
#'
#' @seealso [euclideanDistance()], [comparePoints()], [plotDeviations()]
#'
#' @examples
#' reference <- rbind(
#'   X = c(A = 0, B = 10, C = 10),
#'   Y = c(A = 0, B = 0, C = 5),
#'   Z = c(A = 0, B = 0, C = 0)
#' )
#'
#' points <- reference
#' points["X", "B"] <- 11
#'
#' segments <- rbind(
#'   AB = c("A", "B"),
#'   BC = c("B", "C")
#' )
#'
#' compareSegmentLengths(points, reference, segments)
#'
#' @export
compareSegmentLengths <- function(points, reference, segments) {

  # Validate point matrices
  if (!is.matrix(points) || !is.matrix(reference) || !is.numeric(points) ||
      !is.numeric(reference) || nrow(points) != 3 || nrow(reference) != 3)
    stop("Both point matrices must contain three numeric rows")

  if (any(!is.finite(points)) || any(!is.finite(reference)))
    stop("Point coordinates must be finite")

  if (anyDuplicated(colnames(points)) || anyDuplicated(colnames(reference)))
    stop("Point identifiers must be unique")

  # Validate segments
  if (!is.matrix(segments) || !is.character(segments) ||
      ncol(segments) != 2 || nrow(segments) == 0)
    stop("Segments must be a character matrix with two columns")

  if (!all(segments %in% colnames(points)) || !all(segments %in% colnames(reference)))
    stop("Segment endpoints must exist in both point matrices")

  # Calculate segment lengths
  segmentLengths <- function(p) {
    apply(segments, 1, function(s) {
      euclideanDistance(p[, s[2]] - p[, s[1]])
    })
  }

  lengths <- segmentLengths(points)
  refLengths <- segmentLengths(reference)

  # Segment identifiers
  segmentNames <- rownames(segments)

  if (is.null(segmentNames))
    segmentNames <- seq_len(nrow(segments))

  # Return length comparison
  data.frame(
    Segment = segmentNames,
    Length = lengths,
    Reference = refLengths,
    Difference = lengths - refLengths,
    row.names = NULL
  )
}
