# R/01_load_clean.R
# Step 1: load raw Excel data using a relative path

library(readxl)
library(dplyr)
library(janitor)
library(here)

load_and_clean <- function(
  xlsx_path = here::here("data","raw","shenzhenData.xlsx")
) {

  stopifnot(file.exists(xlsx_path))

  dat <- read_excel(xlsx_path) %>%
    clean_names()
    required <- c(
      "street","district",
      "elderly_population_65","total_population",
      "street_area_km_2","hospital_cnt","tertiary_referral_hospital_cnt",
      "aging_rate_percent","hospital_density_number_km_2","tertiary_referral_hospital_density_number_km_2",
      "number_of_hospitals_10_000_seniors"
    )
    
    missing <- as.character(setdiff(required, names(dat)))
    if (length(missing) > 0) {
      stop(paste0("Missing required columns: ", paste(missing, collapse = ", ")))
    }

  dat2 <- dat %>%
    dplyr::transmute(
      street = as.character(street),
      district = as.character(district),
      elderly_65 = as.numeric(elderly_population_65),
      total_pop = as.numeric(total_population),
      area_km2 = as.numeric(street_area_km_2),
      hosp_cnt = as.numeric(hospital_cnt),
      tertiary_cnt = as.numeric(tertiary_referral_hospital_cnt),
      aging_rate = as.numeric(aging_rate_percent),
      hosp_density = as.numeric(hospital_density_number_km_2),
      tertiary_density = as.numeric(tertiary_referral_hospital_density_number_km_2),
      hosp_per_10k_elderly = as.numeric(number_of_hospitals_10_000_seniors)
    )
  
  dat2
}

#' Save clean data to outputs
save_clean_data <- function(dat, out_path = here::here("outputs","clean_data.csv")) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(dat, out_path)
  invisible(out_path)
}
