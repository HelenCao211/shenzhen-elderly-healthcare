source("R/00_packages.R")

make_district_hosp_density <- function(
    district_table_path = here::here("data", "raw", "区医院数量.xlsx"),
    district_geojson_path = here::here("data", "gis", "深圳市_县.geojson"),
    city_geojson_path = here::here("data", "gis", "深圳市_市.geojson")
) {
  
  districts <- sf::st_read(district_geojson_path, quiet = TRUE)
  city <- NULL
  if (file.exists(city_geojson_path)) {
    city <- sf::st_read(city_geojson_path, quiet = TRUE)
  }
  
  tab <- readxl::read_excel(district_table_path) %>%
    dplyr::transmute(
      name = as.character(name),
      hospital_count = as.numeric(hospital_count)
    )
  
  # area in km^2 computed in projected CRS
  districts_4326 <- districts
  districts_m <- sf::st_transform(districts, 3857)
  area_km2 <- as.numeric(sf::st_area(districts_m)) / 1e6
  
  districts_4326 <- districts_4326 %>%
    dplyr::mutate(area_km2 = area_km2)
  
  dat <- districts_4326 %>%
    dplyr::left_join(tab, by = "name") %>%
    dplyr::mutate(
      hosp_density = hospital_count / area_km2
    )
  
  if (!is.null(city)) {
    city <- sf::st_transform(city, sf::st_crs(dat))
  }
  
  list(dat = dat, city = city)
}

save_district_density_leaflet <- function(
    dat_sf,
    city_sf = NULL,
    out_path = here::here("outputs", "map_district_hospital_density_with_basemap.html"),
    with_basemap = TRUE
) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  
  dat_ll <- sf::st_transform(dat_sf, 4326)
  
  pal <- leaflet::colorNumeric(
    palette = "YlOrRd",
    domain = dat_ll$hosp_density,
    na.color = "#cccccc"
  )
  
  b <- sf::st_bbox(dat_ll)
  b_list <- as.list(b)
  
  m <- leaflet::leaflet(options = leaflet::leafletOptions(preferCanvas = TRUE))
  
  if (isTRUE(with_basemap)) {
    m <- m %>% leaflet::addProviderTiles(leaflet::providers$CartoDB.Positron)
  }
  
  m <- m %>%
    leaflet::addPolygons(
      data = dat_ll,
      weight = 1,
      color = "#444444",
      fillColor = ~pal(hosp_density),
      fillOpacity = 0.75,
      popup = ~paste0(
        "<b>", name, "</b><br>",
        "Hospitals: ", hospital_count, "<br>",
        "Area (km<sup>2</sup>): ", round(area_km2, 1), "<br>",
        "Hospitals per km<sup>2</sup>: ", round(hosp_density, 3)
      ),
      highlightOptions = leaflet::highlightOptions(
        weight = 2,
        color = "#000000",
        bringToFront = TRUE
      )
    ) %>%
    leaflet::addLegend(
      position = "bottomright",
      pal = pal,
      values = dat_ll$hosp_density,
      title = htmltools::HTML("Hospitals per km<sup>2</sup>"),
      opacity = 0.8
    ) %>%
    leaflet::fitBounds(b_list$xmin, b_list$ymin, b_list$xmax, b_list$ymax)
  
  if (!is.null(city_sf)) {
    city_ll <- sf::st_transform(city_sf, 4326)
    m <- m %>% leaflet::addPolylines(
      data = city_ll,
      color = "#000000",
      weight = 2,
      opacity = 0.8
    )
  }
  
  htmlwidgets::saveWidget(
    widget = m,
    file = out_path,
    selfcontained = TRUE
  )
  
  invisible(out_path)
}

save_district_density_png <- function(
    dat_sf,
    city_sf = NULL,
    out_path = here::here("outputs", "map_district_hospital_density.png")
) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  
  dat_m <- sf::st_transform(dat_sf, 3857)
  
  p <- ggplot2::ggplot() +
    ggplot2::geom_sf(
      data = dat_m,
      ggplot2::aes(fill = hosp_density),
      color = "white",
      linewidth = 0.4
    ) +
    ggplot2::scale_fill_viridis_c(option = "C", na.value = "grey85") +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      title = "Shenzhen district hospital density",
      fill = "Hospitals per km^2"
    )
  
  if (!is.null(city_sf)) {
    city_m <- sf::st_transform(city_sf, 3857)
    p <- p + ggplot2::geom_sf(data = city_m, fill = NA, color = "black", linewidth = 0.8)
  }
  
  ggplot2::ggsave(out_path, plot = p, width = 8, height = 7, dpi = 300)
  invisible(out_path)
}

render_district_maps <- function() {
  res <- make_district_hosp_density()
  
  png_path <- save_district_density_png(res$dat, res$city)
  
  html_with_basemap <- save_district_density_leaflet(
    res$dat, res$city,
    out_path = here::here("outputs", "map_district_hospital_density_with_basemap.html"),
    with_basemap = TRUE
  )
  
  html_offline <- save_district_density_leaflet(
    res$dat, res$city,
    out_path = here::here("outputs", "map_district_hospital_density_offline.html"),
    with_basemap = FALSE
  )
  
  list(
    png = png_path,
    html_with_basemap = html_with_basemap,
    html_offline = html_offline
  )
}

