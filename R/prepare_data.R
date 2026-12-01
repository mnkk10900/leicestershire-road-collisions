# Data preparation shared by report.qmd and interactive_map.qmd -------------
#
# Reads the DfT STATS19 collision, vehicle and casualty tables for 2021-2025
# (Department for Transport 2026b), downloading any file that is not already in
# DATA/, and returns decoded analysis tables. Code meanings follow the DfT data
# guide and were checked against stats19::stats19_schema.

library(tidyverse)

years    <- 2021:2025
data_dir <- "DATA"

# Read one table for one year, keeping only the columns the analysis uses.
# Every column is read as text so that codes such as -1 survive unchanged.
read_stats19 <- function(table, year, cols) {
  file_name <- sprintf("dft-road-casualty-statistics-%s-%d.csv", table, year)
  path <- file.path(data_dir, file_name)
  if (!file.exists(path)) {
    dir.create(data_dir, showWarnings = FALSE)
    options(timeout = max(600, getOption("timeout")))
    download.file(paste0("https://data.dft.gov.uk/road-accidents-safety-data/", file_name),
                  path, mode = "wb")
  }
  read_csv(path, col_types = cols(.default = col_character()),
           col_select = all_of(cols), progress = FALSE)
}

read_years <- function(table, cols) map(years, \(y) read_stats19(table, y, cols)) |> list_rbind()

collisions_raw <- read_years("collision", c(
  "collision_index", "collision_year", "police_force", "collision_severity",
  "date", "day_of_week", "time", "location_easting_osgr", "location_northing_osgr",
  "longitude", "latitude", "local_authority_ons_district", "speed_limit",
  "urban_or_rural_area", "light_conditions", "number_of_vehicles",
  "collision_injury_based", "collision_adjusted_severity_serious"))

vehicles_raw <- read_years("vehicle", c(
  "collision_index", "vehicle_reference", "vehicle_type", "generic_make_model"))

casualties_raw <- read_years("casualty", c(
  "collision_index", "vehicle_reference", "casualty_class", "casualty_type",
  "casualty_severity", "casualty_adjusted_severity_serious"))

# Lookup tables -------------------------------------------------------------
motorcycle_codes <- c("2", "3", "4", "5", "23", "97")   # vehicle_type and casualty_type
road_user_lookup <- c(`0` = "Pedestrian", `1` = "Cyclist", `8` = "Car occupant", `9` = "Car occupant",
                      setNames(rep("Motorcyclist", 6), motorcycle_codes))
cc_lookup <- c(`2` = "Up to 125cc", `3` = "Up to 125cc", `4` = "126-500cc", `5` = "Over 500cc")
light_lookup <- c(`1` = "Daylight", `4` = "Dark, lit", `5` = "Dark, unlit", `6` = "Dark, unlit",
                  `7` = "Unknown")                       # -1 (missing) is also set to "Unknown"
leics_districts <- c(
  E06000016 = "Leicester", E06000017 = "Rutland", E07000129 = "Blaby",
  E07000130 = "Charnwood", E07000131 = "Harborough", E07000132 = "Hinckley & Bosworth",
  E07000133 = "Melton", E07000134 = "NW Leicestershire", E07000135 = "Oadby & Wigston")

# Collision table -----------------------------------------------------------
# Flags for who was involved, used by the model and the interactive map
vehicle_flags <- vehicles_raw |>
  group_by(collision_index) |>
  summarise(motorcycle_involved = any(vehicle_type %in% motorcycle_codes),
            cycle_involved = any(vehicle_type == "1"), .groups = "drop")

# Most vulnerable road user hurt in each collision (pedestrian first, car occupant last)
user_rank <- c("Pedestrian", "Cyclist", "Motorcyclist", "Car occupant", "Other")
casualty_flags <- casualties_raw |>
  mutate(road_user = coalesce(unname(road_user_lookup[casualty_type]), "Other")) |>
  group_by(collision_index) |>
  summarise(pedestrian_involved = any(casualty_class == "3"),
            most_vulnerable = user_rank[min(match(road_user, user_rank))], .groups = "drop")

collisions <- collisions_raw |>
  left_join(vehicle_flags, by = "collision_index") |>
  left_join(casualty_flags, by = "collision_index") |>
  transmute(
    collision_index,
    year = as.integer(collision_year),
    date = dmy(date),
    month = floor_date(date, "month"),
    hour = as.integer(substr(time, 1, 2)),
    weekend = day_of_week %in% c("1", "7"),                      # 1 = Sunday, 7 = Saturday
    police_force,
    # Leicestershire Police is force 33; London is the Metropolitan (1) and City of London (48) forces
    area = case_when(police_force == "33" ~ "Leicestershire",
                     police_force %in% c("1", "48") ~ "London",
                     TRUE ~ "Rest of GB excl. London"),
    leics = police_force == "33",
    district = unname(leics_districts[local_authority_ons_district]),
    easting = as.numeric(location_easting_osgr), northing = as.numeric(location_northing_osgr),
    longitude = as.numeric(longitude), latitude = as.numeric(latitude),
    severity = factor(c("Fatal", "Serious", "Slight")[as.integer(collision_severity)],
                      levels = c("Fatal", "Serious", "Slight")),
    ksi = collision_severity %in% c("1", "2"),
    # DfT adjusted KSI: fatal = 1, otherwise the modelled probability that the
    # collision would be recorded as serious under an injury-based system
    ksi_adj = (collision_severity == "1") + as.numeric(collision_adjusted_severity_serious),
    injury_based = collision_injury_based == "1",
    speed_limit = as.integer(if_else(speed_limit %in% c("-1", "99"), NA, speed_limit)),
    setting = factor(c(`1` = "Urban", `2` = "Rural")[urban_or_rural_area], levels = c("Urban", "Rural")),
    light = factor(coalesce(unname(light_lookup[light_conditions]), "Unknown"),
                   levels = unique(light_lookup)),
    vehicles = factor(pmin(as.integer(number_of_vehicles), 3), labels = c("1", "2", "3+")),
    motorcycle_involved = coalesce(motorcycle_involved, FALSE),
    cycle_involved = coalesce(cycle_involved, FALSE),
    pedestrian_involved = coalesce(pedestrian_involved, FALSE),
    most_vulnerable
  )

# Casualty table ------------------------------------------------------------
casualties <- casualties_raw |>
  transmute(
    collision_index, vehicle_reference, casualty_class,
    road_user = coalesce(unname(road_user_lookup[casualty_type]), "Other"),
    cc_band = factor(unname(cc_lookup[casualty_type]), levels = unique(cc_lookup)),
    ksi = casualty_severity %in% c("1", "2"),
    ksi_adj = (casualty_severity == "1") + as.numeric(casualty_adjusted_severity_serious)
  ) |>
  inner_join(select(collisions, collision_index, year, month, date, hour, weekend, area, leics,
                    setting, injury_based), by = "collision_index")

# Motorcyclist casualties (riders and passengers) with the make and model of
# the motorcycle they were on. DfT replaces rare make/models with
# "MAKE AND MODEL REDACTED" for disclosure control and uses "-1" for missing.
motorcyclists <- casualties |>
  filter(road_user == "Motorcyclist", casualty_class != "3") |>
  left_join(select(vehicles_raw, collision_index, vehicle_reference, vehicle_type, generic_make_model),
            by = c("collision_index", "vehicle_reference")) |>
  mutate(make_model_status = case_when(
    is.na(generic_make_model) | generic_make_model == "-1" ~ "Missing",
    str_detect(generic_make_model, "REDACTED") ~ "Redacted",
    str_detect(generic_make_model, "MODEL MISSING") ~ "Make only",
    TRUE ~ "Usable"))
