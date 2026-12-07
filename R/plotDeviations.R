#' Plot deviations
#'
#' Plots one or more deviations for a set of elements using a bar chart.
#'
#' @param data Data frame containing the deviations.
#' @param id Character string specifying the identifier column.
#' @param variables Character vector specifying the deviation columns.
#'
#' @returns
#' A ggplot object.
#'
#' @importFrom rlang .data
#'
#' @export
plotDeviations <- function(data, id, variables) {

  # Reshape data for plotting
  plotData <- tidyr::pivot_longer(
    data[, c(id, variables)],
    cols = tidyselect::all_of(variables),
    names_to = "Variable",
    values_to = "Deviation"
  )

  # Preserve element and variable order
  plotData[[id]] <- factor(plotData[[id]], levels = unique(data[[id]]))

  plotData$Variable <- factor(plotData$Variable, levels = variables)

  # Plot deviations
  ggplot2::ggplot(
    plotData,
    ggplot2::aes(x = .data[[id]], y = .data$Deviation, fill = .data$Variable)
  ) +
    ggplot2::geom_col(position = "dodge", width = 0.7) +
    ggplot2::geom_hline(yintercept = 0) +
    ggplot2::labs(
      x = id,
      y = "Deviation",
      fill = "Variable"
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      legend.position = if (length(variables) == 1) "none" else "right"
    )
}
