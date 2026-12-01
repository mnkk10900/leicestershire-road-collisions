# Optional helper: creates figures/interactive_map_screenshot.png, the static
# picture of the interactive map that the PDF version of the report shows in
# place of the live map. Run it after rendering interactive_map.qmd, from the
# project folder. It needs Google Chrome (macOS path below) and an internet
# connection for the base-map tiles.

chrome <- "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
full <- file.path(tempdir(), "interactive_map_full.png")

system2(chrome, c(                                     # system2 quotes the command itself
  "--headless=new", "--disable-gpu", "--hide-scrollbars", "--window-size=1400,1000",
  "--virtual-time-budget=20000", shQuote(paste0("--screenshot=", full)),
  shQuote(paste0("file://", normalizePath("interactive_map.html")))
))

# Keep only the filters and the map (pixel rows and columns of the 1400 x 1000 capture)
img <- png::readPNG(full)
dir.create("figures", showWarnings = FALSE)
png::writePNG(img[205:775, 115:1220, ], "figures/interactive_map_screenshot.png")
