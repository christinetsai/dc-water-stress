
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Visualizing County-Level Water Stress Alongside Data Center Location and Size

The goal of this project was to visualize the spread of data centers
alongside the varying levels of water stress in the US. A simple score
based on data center density and size and water stress at the county
level was used to identify potentially high-risk counties. The driving
motivation was to look for connections between locations of high data
center density and water stressed regions and to highlight locations
that might benefit from more research and policy influence.

## Usage

Project code can be run through the main.R script. To use, make sure
your working directory is set to the dc-water-stress project’s root
directory.

## Datasets

- Data Center Locations (FracTracker Alliance)
  <https://www.arcgis.com/apps/instant/sidebar/index.html?appid=fdb7678fb2e345eb8b0a3a49971240c4>

- Water Stress (World Resources Institute)
  <https://www.wri.org/research/aqueduct-40-updated-decision-relevant-global-water-risk-indicators?auHash=74cRjEQPsH0NDpgT1NqIfNpqV-QpYNR4oiPo1HRhpGs>
  – “Baseline water stress measures the ratio of total water demand to
  available renewable surface and groundwater supplies. Water demand
  include domestic, industrial, irrigation, and livestock uses.
  Available renewable water supplies include the impact of upstream
  consumptive water users and large dams on downstream water
  availability. Higher values indicate more competition among users.”

- Aquifer Basin Geom Data (World Resources Institute)
  <https://www.wri.org/data/aqueduct-global-maps-30-data>

## Limitations

- The current dataset for data center locations is not a comprehensive
  list of operating data centers. It was difficult to find a solid
  dataset that was both complete and and available for free
  web-scraping. The strengths of the FracTracker Alliance data were the
  lat/long spatial information and size information for each data
  center. However, this dataset was definitely not comprehensive
  (e.g. Data Center Map shows ~4,000 data centers) and included
  locations that are operating, approved/under construction, proposed,
  suspended, or cancelled. While this dataset is not the best for
  determining actual impact, it highlights sought-out locations and hot
  spot regions for data center development.

## Future Work

- The code uses the SizeRank.numeric column for displaying visual
  differences in data center sizes and for calculating the county risk
  score. I think this metric can be enhanced with a better scaled
  numeric value. For example, the difference between hyperscale centers
  and medium/small centers is likely not just a +1/+2 difference in
  magnitude, depending on whether we’re examining the center for water
  usage, electricity usage, or another factor.
- I think it would be interesting to do a similar analysis with
  electricity rates across the US.
