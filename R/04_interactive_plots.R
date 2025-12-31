source("R/00_packages.R")
source("R/01_load_clean.R")
source("R/03_static_plots.R")

save_html <- function(widget, filename) {
  out_path <- here::here("outputs", filename)
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  htmlwidgets::saveWidget(widget, out_path, selfcontained = TRUE)
  invisible(out_path)
}

plotly_scatter_with_tooltip <- function(p, dat, tooltip_cols = c("street","district")) {
  
  tt <- dat %>%
    dplyr::mutate(
      tooltip = paste0(
        "Street: ", .data[[tooltip_cols[1]]],
        "<br>District: ", .data[[tooltip_cols[2]]]
      )
    ) %>%
    dplyr::pull(tooltip)
  
  p2 <- p + ggplot2::aes(text = tt)
  
  plotly::ggplotly(p2, tooltip = "text")
}

render_interactive_plots <- function(dat = load_and_clean()) {
  
  p1 <- plot_ar_vs_hd(dat)
  w1 <- plotly_scatter_with_tooltip(p1, dat)
  save_html(w1, "interactive_fig1_ar_vs_hosp_density.html")
  
  p3 <- plot_hd_vs_tertiary(dat)
  w3 <- plotly_scatter_with_tooltip(p3, dat)
  save_html(w3, "interactive_fig3_hd_vs_tertiary_density.html")
  
  invisible(TRUE)
}

