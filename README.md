# Healthcare Access for the Older Adults in Shenzhen, China

This project examines spatial and demographic disparities in healthcare access  
for aging populations across Shenzhen, China, using district-level demographic, 
healthcare, and GIS data.

The project generates:

- cleaned analysis-ready datasets
- descriptive statistical tables
- static descriptive figures
- Spearman correlation tables with confidence intervals
- interactive figures using plotly
- interactive district-level healthcare map using leaflet

## Research objectives
This project explores:
- How hospital availability varies across Shenzhen districts
- How hospital density relates to aging population distribution
- Whether tertiary hospitals show different spatial patterns compared to the overall hospital supply
- Potential spatial disparities in healthcare access for older adult populations

## Data
This project uses four types of input data:
- GeoJSON boundary data for Shenzhen districts and the city
- Excel file of Shenzhen's geographical, demographic, and hospital data that I collected through the official websites of Shenzhen's districts reports
- Excel file for the hospital counts of each district of Shenzhen derived from the aforementioned file

The analysis expects an Excel file with the columns below (`data/raw/shenzhenData.xlsx`):
- street
- district
- elderly_65
- total_pop
- area_km2
- hosp_cnt
- tertiary_cnt
- aging_rate
- hosp_density
- tertiary_density
- hosp_per_10k_elderly
Raw datasets are not included in this repository due to data usage considerations.


## Methods

### Data collection and preparation
- District-level demographic and healthcare statistics were compiled from official district sources and public reports.
- District land area (km²) was taken directly from official reports.
- Key indicators were computed from the compiled tables, including:
  - Aging rate (%) = (population age ≥65 / total population) × 100
  - Hospital density (hospitals per km²) = total hospitals / district area (km²)
  - Hospitals per 10,000 older adults = (total hospitals / population age ≥65) × 10,000
  - Tertiary hospital density (hospitals per km²) = tertiary hospitals / district area (km²)

### Statistical analysis
- Descriptive statistics summarize aging rates and healthcare indicators across districts.
- Spearman ranking correlation is used to examine monotonic relationships between demographic and healthcare variables, which is appropriate when distributions may be non-normal and relationships may not be strictly linear.
- Confidence intervals for Spearman correlations are calculated to quantify uncertainty.

### Spatial visualization
- District boundary GIS data are used for visualization and mapping.
- Choropleth maps display spatial variation in hospital density across districts.
- Interactive Leaflet maps provide district-level tooltips (hospital counts, area, and density) and legends for exploration.


## Key outputs
, Descriptive statistics tables (HTML)
, Spearman correlation matrices and confidence interval tables
, Interactive Spearman correlation scatter plots
, Interactive Leaflet maps with hover tooltips and legends

## How to access results

After running project scripts, outputs are saved to the `outputs/` directory:

- Descriptive and correlation tables are saved as HTML files.
- Interactive plots and maps can be opened directly in a web browser.
- Static figures are exported as PNG images.

Key output examples include:

- `table1_desc_stats.html` — descriptive statistics
- `table2_spearman_r.html` — Spearman correlation matrix
- `map_district_hospital_density_with_basemap.html` — interactive district hospital density map

---

## How to run the project

1. Place required data files under:
   - `data/raw/`
   - `data/gis/`

2. Open the project in RStudio using the `.Rproj` file.

3. Run scripts in order:

   - `01_load_clean.R`
   - `02_tables.R`
   - `03_static_plots.R`
   - `04_interactive_plots.R`
   - `05_district_maps.R`

Outputs will be generated automatically in the `outputs/` directory.


## Result
We generated tables, static and interactive figures, and an interactive map of our final data.
Using Spearman correlation, the tables and figures can identify trends in 
health access for seniors across the districts of Shenzhen, and the interactive map 
likewise recognizes such biases in hospital distributions.

## Skills Demonstrated
, data collection and cleaning
, R code programming
, statistical analysis (Spearman)
, spatial data analysis
