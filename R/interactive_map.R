# Interactive map of KSI collisions, shared by report.qmd and interactive_map.qmd
#
# Expects `collisions` (from R/prepare_data.R) and `districts` (an sf object of
# the Leicestershire district boundaries). Returns a crosstalk layout: filters on
# the left, a Leaflet map on the right (leaflet and crosstalk packages).

library(leaflet)
library(crosstalk)

# The collisions the map shows, one row per dot. Kept separate so that the
# report can check that no KSI collision is dropped.
ksi_map_points <- function(collisions) {
  collisions |>
    filter(leics, ksi, !is.na(latitude), !is.na(speed_limit)) |>
    arrange(desc(severity)) |>                           # fatal markers drawn last, on top
    transmute(
      latitude, longitude, severity,
      Year = year,
      road_user = factor(most_vulnerable, levels = c("Pedestrian", "Cyclist", "Motorcyclist",
                                                     "Car occupant", "Other")),
      speed = factor(paste(speed_limit, "mph"), levels = paste(c(20, 30, 40, 50, 60, 70), "mph")),
      colour = if_else(severity == "Fatal", "#7A2E00", "#D55E00"),
      # Popups give month and year only, not the exact date and time, so that
      # individual fatal collisions are harder to identify.
      popup = paste0(
        "<b>", severity, " collision</b><br>",
        format(date, "%B %Y"), if_else(weekend, " (weekend)", " (weekday)"), "<br>",
        "Most vulnerable road user hurt: ", most_vulnerable, "<br>",
        "Speed limit: ", speed_limit, " mph, ", tolower(setting), "<br>",
        "Lighting: ", light)
    )
}

build_ksi_map <- function(collisions, districts) {
  shared <- SharedData$new(ksi_map_points(collisions))
  bb <- st_bbox(st_transform(districts, 4326))

  map <- leaflet(shared, height = 560,
                 options = leafletOptions(preferCanvas = TRUE, zoomSnap = 0.25, zoomDelta = 0.5)) |>
    addProviderTiles(providers$Esri.WorldGrayCanvas) |>   # muted base map, no API key needed
    addPolygons(data = st_transform(districts, 4326), fill = FALSE, weight = 1.2,
                color = "#4D4D4D", label = ~LAD24NM) |>
    addCircleMarkers(lng = ~longitude, lat = ~latitude, radius = ~if_else(severity == "Fatal", 5.5, 3.5),
                     stroke = TRUE, weight = 0.6, color = "white", fillColor = ~colour,
                     fillOpacity = 0.85, popup = ~popup) |>
    addLegend("bottomright", colors = c("#7A2E00", "#D55E00"), labels = c("Fatal", "Serious"),
              title = "KSI collisions,<br>2021-2025", opacity = 0.9) |>
    addScaleBar("bottomleft", options = scaleBarOptions(imperial = FALSE)) |>
    fitBounds(bb[["xmin"]], bb[["ymin"]], bb[["xmax"]], bb[["ymax"]])   # open zoomed to the county

  bscols(
    widths = c(3, 9),
    list(
      filter_checkbox("year", "Year", shared, ~Year, inline = TRUE),
      filter_checkbox("user", "Most vulnerable road user hurt", shared, ~road_user),
      filter_checkbox("speed", "Speed limit", shared, ~speed, inline = TRUE)
    ),
    map
  )
}
