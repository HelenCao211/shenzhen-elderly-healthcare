# Healthcare Access for the Elderly in Shenzhen, China

This project examines spatial and demographic disparities in healthcare access  
for elderly populations across Shenzhen, China, using district-level demographic, 
healthcare, and GIS data.

It generates:
, clean data files
, descriptive tables
, correlation tables (Spearman, including confidence intervals)
, static figures (ggplot2)
, interactive figures (plotly)
, an interactive map (leaflet)

## Data
This project uses four types of input data:
, geojson for Shenzhen area 
, geojson for Shenzhen city
, Excel file of Shenzhen's geographical, demographic, and hospital data that I 
  collected through the official websites of Shenzhen's districts
, Excel file for the hospital counts of each district of Shenzhen derived from 
  the aforementioned file

The analysis expects an Excel file with the columns below (`data/raw/shenzhenData.xlsx`):
, street
, district
, elderly_65
, total_pop
, area_km2
, hosp_cnt
, tertiary_cnt
, aging_rate
, hosp_density
, tertiary_density
, hosp_per_10k_elderly

## Key outputs
, Descriptive statistics tables (HTML)
, Spearman correlation matrices and confidence interval tables
, Interactive Spearman correlation scatter plots
, Interactive Leaflet maps with hover tooltips and legends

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
