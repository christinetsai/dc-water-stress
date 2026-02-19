# 0. LIBRARIES -----------------------------------------------------------------
library(sf)
library(dplyr)
library(ggplot2)
library(knitr)
library(tigris)
library(janitor)
# Cache Census Bureau shapefiles data
options(tigris_use_cache = TRUE)
source("R/functions.R")

# 1. EXTRACT / TRANSFORM DATA --------------------------------------------------
# Transform data center lat and long coordinates into spatial points
data_centers_sf <- fread("data/raw/data_center_loc.csv") %>%
  janitor::clean_names() %>%
  vectorize_dc_data()

# Transform and join aquifer wri and geom data sets
aquifer_sf <- clean_and_join_aquifer_data(
  "data/raw/aqueduct30.gpkg",
  "data/raw/aqueduct40_wsi.csv"
)

# 2. VISUALIZE DATA CENTER + WATER STRESS --------------------------------------
dc_size_map <- c("Unknown" = 1,
                "Small (0-10 MW)" = 2,
                "Medium (11-50 MW)" = 3,
                "Large (51-100 MW)" = 4,
                "Hyperscale (101-999 MW)" = 5,
                "Mega campus (>1,000 MW)" = 6)

ggplot() +
  geom_sf(data = aquifer_sf, aes(fill = bws_score.x), color = NA) +
  geom_sf(data = data_centers_sf, alpha = 0.7, color = "black",
          aes(size = size_rank_numeric), stroke = 0.3) +
  scale_size_identity(name = "Facility Size", breaks = dc_size_map,
                      labels = names(dc_size_map), guide = "legend") +
  # Zoom into contiguous US (exclude Alaska and Hawaii) for clearer plot
  coord_sf(xlim = c(-125, -67), ylim = c(24, 50), expand = FALSE) +
  scale_fill_viridis_c(option = "plasma", name = "Baseline Water Stress") +
  theme_minimal() +
  theme(
    panel.grid = element_blank(), # Remove lat/long grid lines for a cleaner look
    plot.title = element_text(face = "bold", size = 14)
  ) +
  labs(title = "US Data Center Water Stress Analysis",
       caption = "Source: WRI Aqueduct 4.0 | FracTracker Alliance Data Center Locations")

ggsave("output/dc_water_stress.png", bg = "white")

# 3. VISUALIZE HIGH RISK COUNTIES ----------------------------------------------
# Generate water stress risk score and quadrant category at the county level
risk_analysis <- generate_risk_analysis(data_centers_sf, aquifer_sf)

# Create county map data
# Left join risk data with full us county shape data to keep counties with no data centers
county_map_data <- risk_analysis$county_shapes %>%
  left_join(risk_analysis$data, by = c("COUNTY_NAME", "STATE_NAME"))

ggplot() +
  # County Layer
  geom_sf(data = county_map_data,
          aes(fill = risk_category),
          color = "gray80",
          linewidth = 0.1) +
  # Data Center Points Layer
  geom_sf(data = data_centers_sf,
          size = 0.5,
          alpha = 0.4,
          color = "black") +
  # County Risk Quadrant Layer
  scale_fill_manual(
    values = c(
      "High Exposure" = "#d73027",
      "Fragile Locations" = "#fc8d59",
      "Stable Hubs" = "#91bfdb",
      "Baseline" = "#f7f7f7"
    ),
    na.value = "white", # Counties with no data centers
    name = "US County Data Center and Water Stress Risk",
    labels = c(
      "High Exposure"     = "High Exposure (Big Hubs/High Stress)",
      "Fragile Locations" = "Fragile Locations (Small Hubs/High Stress)",
      "Stable Hubs"       = "Stable Hubs (Big Hubs/Low Stress)",
      "Baseline"          = "Baseline (Low Risk)"
    )
  ) +
  # Zoom into contiguous US (exclude Alaska and Hawaii) for clearer plot
  coord_sf(xlim = c(-125, -67), ylim = c(24, 50), expand = FALSE) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    legend.direction = "vertical",
    panel.grid = element_blank(), # Remove lat/long grid lines for a cleaner look
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11)
  ) +
  labs(
    title = "US County Water Stress Risk Based on Data Center Clusters",
    subtitle = "Analysis of risk based on facility size and density and aquifer basin baseline water stress",
    caption = "Source: WRI Aqueduct 4.0 | FracTracker Alliance Data Center Locations"
  )

ggsave("output/county_risk.png", bg = "white")
