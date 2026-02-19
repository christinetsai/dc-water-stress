#' Process and Clean Aquifer Data
#' @param gpkg_path Path to the GPKG file
#' @param csv_path Path to the WSI CSV
#' @return A cleaned sf object
clean_and_join_aquifer_data <- function(gpkg_path, csv_path) {
  # Fix invalid self-intersecting polygon issue globally
  sf::sf_use_s2(FALSE)

  # Import shapes and WSI data
  aquifer_shapes <- sf::st_read(gpkg_path, quiet = TRUE)
  aquifer_wsi <- read.csv(csv_path)

  # Filter on US aquifers and join
  us_aquifer_sf <- aquifer_shapes %>%
    dplyr::inner_join(
      aquifer_wsi %>%
        dplyr::filter(gid_0 == "USA"), by = "string_id"
    ) %>%
    sf::st_make_valid() # Fix broken polygon edge 'Loop 51' errors

  return(us_aquifer_sf)
}

#' Spatialize Data Center Locations
#' Using the Coordinate Reference System (CRS)
#' @param df Dataframe with Lat/Long
#' @return sf object
vectorize_dc_data <- function(df) {
  sf::st_as_sf(df, coords = c("long", "lat"), crs = 4326)
}

#' Generate Risk Analysis Table
#' @param dc_sf Data center sf
#' @param aquifers_sf Aquifers sf
#' @return list containing the risk table and us county shapes df
generate_risk_analysis <- function(dc_sf, aquifers_sf) {
  dc_aquifer_sf <- st_join(data_centers_sf, aquifer_sf, join = st_intersects)

  # Get US County boundaries for a common spatial unit
  us_counties <- counties(cb = TRUE, resolution = "20m", class = "sf") %>%
    st_transform(st_crs(dc_aquifer_sf)) %>%
    select(GEOID, COUNTY_NAME = NAME, STATE_NAME = STATE_NAME)

  # Spatial join each Data Center to its respective county
  dc_with_county <- st_join(dc_aquifer_sf, us_counties, join = st_intersects)

  # Generate risk table
  risk_table <- dc_with_county %>%
    st_drop_geometry() %>%
    group_by(STATE_NAME, COUNTY_NAME) %>%
    summarise(
      dc_count = n(),
      total_size = sum(size_rank_numeric, na.rm = TRUE),
      avg_water_stress = mean(bws_score.x, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    # Filter out counties with no data centers
    filter(!is.na(total_size)) %>%
    # Calculate composite risk score and quadrant category
    # Water stress levels: Low, low-medium, medium-high, high, extremely high
    mutate(
      composite_risk = total_size * avg_water_stress,
      med_size = median(total_size, na.rm = TRUE),
      risk_category = case_when(
        total_size >= med_size & avg_water_stress >= 3.0 ~ "High Exposure",
        total_size < med_size  & avg_water_stress >= 3.0 ~ "Fragile Locations",
        total_size >= med_size & avg_water_stress < 3.0  ~ "Stable Hubs",
        TRUE ~ "Baseline"
      )
    )
  return(return(list(data = risk_table, county_shapes = us_counties)))
}
