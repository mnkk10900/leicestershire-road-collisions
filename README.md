# GY7413 CW2 – Visual Analytics Project (student 259053393)

**When, Where and for Whom? Why injury road collisions in Leicestershire are more severe, 2021–2025**

## Files

| File | What it is |
|---|---|
| `report.qmd` | Source of the report (Quarto, R). All analysis code is here or in `R/`. |
| `report.pdf` | Rendered report (code hidden). |
| `report.html` | Rendered report with folded code and the **live interactive map** (Figure 5). |
| `interactive_map.html` | Standalone interactive map (the interactive visualisation). |
| `interactive_map.qmd` | Source of the standalone map. |
| `R/prepare_data.R` | Reads and decodes the STATS19 tables. Used by both `.qmd` files. |
| `R/interactive_map.R` | Builds the Leaflet map with filters. Used by both `.qmd` files. |
| `R/make_map_screenshot.R` | Optional: makes the static map image used in the PDF. |
| `figures/interactive_map_screenshot.png` | That static image. |
| `references.bib` | Bibliography. |
| `DATA/` | ONS district boundaries. The STATS19 collision, vehicle and casualty files 2021–2025 (about 250 MB) are not stored in this repository; `R/prepare_data.R` downloads them from DfT on the first run. |
| `CW2.Rproj` | RStudio project. |

## How to open the interactive map

Double-click `interactive_map.html` (or `report.html`) to open it in any modern web browser. Tick boxes under **Year**, **Most vulnerable road user hurt** and **Speed limit** to filter the dots; when no box in a group is ticked, that group is not filtered. Click a dot for details and zoom with the +/− buttons or the mouse wheel. The grey base map needs an internet connection; the data points work offline.

## How to reproduce the analysis

1. Install R (4.5 or later) and RStudio, which includes Quarto. For the PDF you also need a LaTeX installation, for example `quarto install tinytex`.
2. Install the R packages:

   ```r
   install.packages(c("tidyverse", "scales", "patchwork", "ggrepel", "sf", "tidylo",
                      "leaflet", "crosstalk", "colorspace", "knitr", "rmarkdown", "png"))
   ```

3. Open `CW2.Rproj`, then render `interactive_map.qmd` and `report.qmd` with the **Render** button. Rendering takes under a minute each.
4. Optional: to remake the static map image for the PDF, run `source("R/make_map_screenshot.R")` after rendering `interactive_map.qmd`. This needs Google Chrome.

If any STATS19 file is missing from `DATA/`, `R/prepare_data.R` downloads it from DfT automatically.

**Note for this computer:** an old Anaconda `pandoc` in `/opt/anaconda3/bin` does not run on Apple silicon and breaks rendering from the Terminal. RStudio's Render button is unaffected. From the Terminal, use:

```bash
PATH=$(echo "$PATH" | tr ':' '\n' | grep -v anaconda | paste -sd: -) RSTUDIO_PANDOC=/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/aarch64 /Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto render report.qmd
```

## Data and licences

- Department for Transport, *Road safety open data* (STATS19), 2021–2025: <https://www.gov.uk/government/statistical-data-sets/road-safety-open-data>. Open Government Licence v3.0.
- Office for National Statistics, *Local Authority Districts (December 2024) Boundaries UK BGC*, Open Geography Portal. OGL v3.0; contains OS data © Crown copyright and database right.
- Base map tiles in the interactive map: © Esri (World Gray Canvas).

## Submission checklist

- **Source upload:** a zip of this folder (`report.qmd`, `interactive_map.qmd`, `R/`, `DATA/`, `figures/`, `references.bib`, `CW2.Rproj`, `README.md`, `interactive_map.html`, `report.html`). **Leave out `audit/`**, which holds private viva notes. The data are about 250 MB, within the 2,560 MB limit.
- **CW2 PDF Submission:** `report.pdf`.
- **Before submitting:** read the Generative AI integrity form in `report.qmd` (appendix) and make sure every line accurately describes your own use of AI. Its dates fill in automatically with the day you render, so render the final version on the day you submit.
- **Word count:** the main text (Introduction to Conclusion) is about 3,250 words including in-text citations. Figure captions, code, tables, references and appendices are excluded.
