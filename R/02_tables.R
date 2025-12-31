source("R/00_packages.R")
source("R/01_load_clean.R")

make_desc_table <- function(dat) {
  
  vars <- dat %>%
    dplyr::select(
      aging_rate,
      hosp_density,
      hosp_per_10k_elderly,
      tertiary_density
    )
  
  label_map <- c(
    aging_rate = "Aging rate (%)",
    hosp_density = "Hospital density (hospitals per km^2)",
    hosp_per_10k_elderly = "Hospitals per 10,000 elderly",
    tertiary_density = "Tertiary hospital density (hospitals per km^2)"
  )
  
  desc <- data.frame(
    variable = unname(label_map[names(vars)]),
    mean = sapply(vars, mean, na.rm = TRUE),
    sd   = sapply(vars, sd, na.rm = TRUE),
    min  = sapply(vars, min, na.rm = TRUE),
    max  = sapply(vars, max, na.rm = TRUE)
  )
  
  desc
}

save_desc_table_html <- function(tab, out_path = here::here("outputs","table1_desc_stats.html")) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  
  kable(tab, digits = 2, caption = "Table 1: Descriptive Statistics", align = "c") %>%
    kable_styling(full_width = FALSE, bootstrap_options = c("striped","hover")) %>%
    save_kable(out_path)
  
  invisible(out_path)
}

#spearman
make_spearman_matrix <- function(dat) {
  vars <- dat %>%
    select(aging_rate, hosp_density, hosp_per_10k_elderly, tertiary_density, hosp_cnt, tertiary_cnt, elderly_65)
  
  res <- psych::corr.test(vars, method = "spearman", adjust = "none")
  list(r = res$r, p = res$p, ci = res$ci)
}

save_spearman_r_html <- function(r_mat, out_path = here::here("outputs","table2_spearman_r.html")) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  kable(round(r_mat, 2), caption = "Table 2: Spearman Correlation Coefficients", align = "c") %>%
    kable_styling(full_width = FALSE, bootstrap_options = c("striped","hover")) %>%
    save_kable(out_path)
  invisible(out_path)
}

make_spearman_ci_table <- function(ci_df) {
  ci_mat <- as.data.frame(ci_df)
  ci_mat$pair <- rownames(ci_mat)
  ci_mat <- tidyr::separate(ci_mat, pair, into = c("var_a","var_b"), sep = "-")
  ci_mat <- ci_mat %>% filter(var_a < var_b)
  out <- ci_mat %>% transmute(
    comparison = paste(var_a, "vs", var_b),
    lower = lower,
    correlation = r,
    upper = upper,
    p_value = p
  )
  out
}

save_spearman_ci_html <- function(ci_tab, out_path = here::here("outputs","table3_spearman_ci.html")) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  kable(ci_tab, digits = 3, caption = "Table 3: 95% Confidence Intervals for Spearman Correlation", align = "c") %>%
    kable_styling(full_width = FALSE, bootstrap_options = c("striped","hover")) %>%
    save_kable(out_path)
  invisible(out_path)
}

