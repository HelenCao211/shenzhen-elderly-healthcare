source("R/00_packages.R")
source("R/01_load_clean.R")

plot_ar_vs_hd <- function(dat) {
  ggplot2::ggplot(
    dat,
    ggplot2::aes(
      x = aging_rate,
      y = hosp_density
    )
  ) +
    ggplot2::geom_point(size = 3, alpha = 0.7) +
    ggplot2::geom_smooth(method = "lm", se = FALSE) +
    ggplot2::theme_minimal() +
    ggplot2::labs(x = "Aging Rate (%)", y = "Hospital Density (per km^2)")
}

plot_hosp_per_10k <- function(dat) {
  dat %>%
    dplyr::arrange(dplyr::desc(hosp_per_10k_elderly)) %>%
    ggplot2::ggplot(
      ggplot2::aes(
        x = stats::reorder(street, hosp_per_10k_elderly),
        y = hosp_per_10k_elderly
      )
    ) +
    ggplot2::geom_col() +
    ggplot2::coord_flip() +
    ggplot2::theme_minimal() +
    ggplot2::labs(x = "Street", y = "Hospitals per 10,000 elderly")
}

plot_box_aging_by_district <- function(dat) {
  ggplot2::ggplot(dat, ggplot2::aes(x = district, y = aging_rate)) +
    ggplot2::geom_boxplot() +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      title = "Aging rate distribution by district",
      x = "District",
      y = "Aging Rate (%)"
    ) +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
}

plot_hd_vs_tertiary <- function(dat) {
  ggplot2::ggplot(
    dat,
    ggplot2::aes(
      x = hosp_density,
      y = tertiary_density
    )
  ) +
    ggplot2::geom_point(size = 3, alpha = 0.8) +
    ggplot2::geom_smooth(method = "lm", se = FALSE) +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      x = "Hospital Density (per km^2)",
      y = "Tertiary Referral Hospital Density (per km^2)"
    )
}

plot_corr_heatmap <- function(r_mat) {
  
  labels <- c(
    "aging_rate" = "Aging Rate (%)",
    "hosp_density" = "Hospital Density (n/km^2)",
    "hosp_per_10k_elderly" = "Hospitals per 10,000 elderly",
    "tertiary_density" = "Tertiary hospital density (n/km^2)",
    "hosp_cnt" = "Hospital count",
    "tertiary_cnt" = "Tertiary hospital count",
    "elderly_65" = "Elderly population (65+)"
  )
  
  rn <- rownames(r_mat)
  cn <- colnames(r_mat)
  rownames(r_mat) <- unname(labels[rn])
  colnames(r_mat) <- unname(labels[cn])
  
  ggcorrplot::ggcorrplot(
    r_mat,
    method = "circle",
    type = "lower",
    lab = TRUE,
    title = "Spearman correlation heatmap"
  )
}

save_png <- function(p, filename, width = 8, height = 5, dpi = 300) {
  out_path <- here::here("outputs", filename)
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(out_path, plot = p, width = width, height = height, dpi = dpi)
  invisible(out_path)
}

render_static_plots <- function(dat = load_and_clean()) {
  
  p1 <- plot_ar_vs_hd(dat)
  save_png(p1, "fig1_ar_vs_hosp_density.png")
  
  p2 <- plot_hosp_per_10k(dat)
  save_png(p2, "fig2_hosp_per_10k_by_street.png", width = 9, height = 8)
  
  p3 <- plot_hd_vs_tertiary(dat)
  save_png(p3, "fig3_hd_vs_tertiary_density.png")
  
  p4 <- plot_box_aging_by_district(dat)
  save_png(p4, "fig4_aging_rate_by_district_boxplot.png", width = 10, height = 6)
  
  r_mat <- stats::cor(
    dat %>% dplyr::select(
      aging_rate,
      hosp_density,
      hosp_per_10k_elderly,
      tertiary_density,
      hosp_cnt,
      tertiary_cnt,
      elderly_65
    ),
    method = "spearman",
    use = "complete.obs"
  )
  
  p5 <- plot_corr_heatmap(r_mat)
  save_png(p5, "fig5_spearman_corr_heatmap.png", width = 9, height = 7)
  
  invisible(TRUE)
}

