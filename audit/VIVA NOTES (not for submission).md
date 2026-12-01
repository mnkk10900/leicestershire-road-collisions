# CW2 viva notes (not for submission)

**Format:** 5 minutes, **one** focused question about your submitted work, no slides. The question will be one of four types:

1. Explain one analytical, technical or visual-design **choice**.
2. **Interpret** a finding or a figure.
3. Name a **limitation** or a defensible **improvement**.
4. Explain a short piece of the **code** or workflow.

The answers below are written in the first person so you can practise them out loud. **Don't memorise them word for word.** The marker is checking that you understand, not that you can recite. Say them in your own words, and it's fine to say "I'd need to check the exact number" rather than guess.

---

## 1. The project in one minute

> In CW1 I found that 31.5% of injury collisions in Leicestershire in 2025 were KSI, against 26.7% in the rest of GB, and motorcyclists were the biggest outlier. In CW2 I asked whether that was a stable pattern and when, where and for whom it happens, using five years of STATS19 data, 2021 to 2025.
>
> Four findings. First, the gap is persistent: it was there every year, even though Leicestershire changed its recording system in January 2024. That change made the raw KSI share jump from 26% to 31.5%, but DfT's adjusted share stayed flat at about 30%. Second, about half of the gap comes from London, whose low-speed collisions pull the national average down; excluding London, and adjusting for road type, road users and year, about 2.5 points remain. Third, collisions are most numerous in Leicester city but most severe in the rural districts. Fourth, the motorcyclist outlier is also mainly a London effect: against riders outside London the gap falls from 18 to 7 points, and bike size and road type explain only a fifth of what is left. The remaining excess is among riders of small bikes.

---

## 2. Key numbers (all from the rendered report)

| Claim | Where | Value |
|---|---|---|
| Collisions in the data, GB / Leicestershire | Table 1 | 513,801 / 5,875 |
| Leics KSI share **as recorded**, 2023 → 2025 | Fig 2 | 26.1% → 31.5% |
| Leics **adjusted** share, 2021–23 vs 2024–25 | Fig 2 | 30.3% vs 30.5% |
| Leics minus rest of GB, by year (adjusted) | Fig 2 | 3.7 to 8.1 pts (mean 5.8 before, 4.2 after the switch) |
| Rest of GB adjusted share, 2021 → 2025 | Fig 2 | 23.8% → 26.7% |
| Gap vs all of GB / excl. London / + road env. / + road users & year | Fig 3 | +5.1 / +2.7 / +2.7 / **+2.5 (95% CI 1.4–3.6)** |
| London: collisions on ≤30 mph roads; adjusted KSI share | Fig 3 text | 93% (vs 63% elsewhere); 16.5% |
| Motorcycle involvement odds ratio (strongest predictor) | Fig 3 text | 3.4 |
| Leics vs elsewhere: on ≥50 mph roads; motorcycle involved | Fig 3 text | 29% vs 27%; 13% vs 13% |
| Leicester city: share of county collisions; adjusted KSI share | Fig 4 | 38%; 25.3% (lowest district) |
| Highest districts | Fig 4 | Harborough, Rutland, Melton (37–43%) |
| Hexagon count vs smoothed share (Spearman) | Fig 4 | ρ = −0.30 |
| Empirical Bayes prior strength | Fig 4 text | ≈ 52 collisions |
| Pedestrian KSI collisions in Leicester city; motorcyclist KSI on rural roads | Fig 5 text | 49%; 55% |
| Motorcyclists: share of casualties / of KSI casualties | Fig 6 text | 10% / 19% |
| Motorcyclist adjusted KSI: Leics / outside London / London / all rest of GB | Fig 6 text | 53.0% / 45.9% / 15.0% / 35.2% |
| Leics motorcyclists in May–Sep; at weekends (other road users) | Fig 6 | 56%; 33% (43%; 27%) |
| Usable make/model text: Leics / outside London / London | Fig 1B | 53% / 65% / 86% (387 Leics riders) |
| Text chart: words, correlation, same direction | Fig 7 | 44 words, r = 0.75, 89% |
| Riders on >500cc: Leics / outside London / London | Fig 8A | 44% / 38% / 12% |
| Standardisation: expected / observed / benchmark | Fig 8 text | 47.0% / 52.7% / 45.5% → explains ≈ 20% |
| KSI share ≤125cc; >500cc (Leics vs outside London) | Fig 8B | 48% vs 37%; 58% vs 57% |
| Main text words | README | ≈ 3,180 incl. citations |

---

## 3. The methods in plain words

**KSI and adjusted KSI.** KSI means killed or seriously injured. Forces record severity in two ways: injury-based systems (the officer records the injuries and the system works out the severity) and the older system (the officer judges it). Injury-based systems record more people as seriously injured, so raw shares can't be compared between forces or across a switch. DfT's **adjusted** value fixes this. A fatal casualty counts as 1 and a recorded serious one as 1, while a recorded slight casualty under the old system gets a probability that it *would have been* serious under an injury-based system. In Leicestershire in 2022, for example, slight collisions got values between 0.002 and 0.21, with an average of 0.05. I average these values to get the adjusted share.

**Wilson interval** (reused from CW1). This is a 95% confidence interval for a proportion that behaves well for small groups: it never goes below 0% or above 100%. I apply it to adjusted counts, which is an approximation because adjusted counts aren't true binomial counts.

**Centred 12-month average** (Fig 2, `roll12`). Each point is the KSI total for the 12 months around it divided by the collisions in those months. Every calendar month appears once in each window, so seasonality cancels out. The cost is that the lines start and end 6 months in.

**Fractional logistic regression** (Fig 3, `leics_gap`). The outcome is the adjusted value, which lies between 0 and 1 rather than being only 0 or 1, so I use a logit model with a quasibinomial family (Papke and Wooldridge). That keeps predictions between 0 and 1 and gives sensible standard errors. To report the gap in percentage points rather than odds ratios, I take every Leicestershire collision, predict its KSI probability twice (once as Leicestershire and once as if it were elsewhere, with everything else the same) and average the difference. The 95% interval comes from repeating that with 1,000 random draws of the coefficients from their estimated distribution.

**Hexagons and empirical Bayes** (Fig 4). I count collisions in 3 km hexagons. A hexagon with 2 collisions, 1 of them KSI, would show 50% purely by chance. Empirical Bayes fits one beta distribution to all hexagons and pulls each hexagon towards the county average, in proportion to how little data it has: `(KSI + a) / (n + a + b)`. The fitted prior is worth about 52 collisions, so a hexagon needs more than about 52 collisions before its own data outweigh the average. This is the same idea as disease mapping (Clayton and Kaldor 1987).

**Weighted log odds** (Fig 7, `log_odds`). For each word, it asks how much more often the word appears in group A than in group B, given how common it is overall, measured in standard errors. The result is like a z-score: beyond ±1.96 a difference is unlikely to be chance. I use it twice, once for KSI against slight (y axis) and once for Leicestershire against elsewhere outside London (x axis). The method is Monroe et al. (2008), implemented in the `tidylo` package.

**Indirect standardisation** (Fig 8). I take the KSI rates of riders outside London for each combination of bike size and urban/rural setting, and apply them to Leicestershire's own riders. If Leicestershire's riders had those rates, 47.0% would be KSI. They actually were 52.7%, against a benchmark of 45.5%. So bike size and setting explain (47.0 − 45.5) / (52.7 − 45.5) ≈ 20% of the gap.

---

## 4. Figure by figure: likely questions and answers

### Figure 1: data quality

**Q: Why is London missing from panel A?**
> The open-data flag says the Metropolitan Police only became injury-based in 2025, but DfT's guide treats their COPA system as injury-based for years before that and doesn't adjust their records. In the data, the Met's adjusted values are exactly 0 or 1 every year. The flag is inconsistent, so plotting it would mislead; I explain this in the text instead.

**Q: Why does missing make/model text matter?**
> It isn't missing at random. Leicestershire supplied none at all in 2021, only 53% is usable against 86% in London, and DfT redacts rare models. So the text analysis rests on 387 Leicestershire riders and may under-represent unusual bikes.

### Figure 2: time series (required)

**Q: Interpret this figure.**
> The dashed line is Leicestershire as recorded: it jumps in 2024 because the county switched to injury-based recording, which records more injuries as serious. The solid blue line is DfT's adjusted share, and it stays flat at about 30%. So the apparent rise in severity is an artefact of recording. The grey line, the rest of GB, is always below Leicestershire. The bars show collision counts are stable apart from the 2021 lockdown, so changing volumes aren't driving the shares.

**Q: Why a 12-month centred average and not monthly values or annual bars?**
> Monthly shares are based on about 100 collisions, so they jump between 16% and 40%. A 12-month window removes the noise and the seasonality, because each calendar month counts once. Annual bars would hide when the switch happened. I kept the monthly dots in the background so the noise is still visible.

**Q: The rest of GB rises from 23.8% to 26.7%. Why?**
> More forces moved to injury-based recording during these years. DfT's adjustment is supposed to remove that, so the rise suggests the adjustment is imperfect, or that there was a real increase. I can't separate the two, and I say so in the report.

### Figure 3: gap under four comparisons

**Q: Why exclude London?**
> London is about a fifth of all GB collisions, and they're unusual: 93% are on roads of 30 mph or less, and only 16.5% are KSI. That pulls the national average down, so comparing Leicestershire with "GB" partly compares a county with a big city. Excluding London halves the gap from 5.1 to 2.7 points.

**Q: Why does adding road environment change nothing?**
> A variable can only explain a gap if the two areas differ on it. Outside London they barely do: 29% of Leicestershire's collisions are on roads of 50 mph or more against 27% elsewhere, and 13% involve a motorcycle in both. Motorcycle involvement is the strongest predictor (odds ratio 3.4), but Leicestershire doesn't have more of it.

**Q: What is a fractional logit, and why use it?**
> See section 3. The adjusted outcome is a number between 0 and 1, not just 0 or 1, so I need a model that accepts that and keeps predictions inside 0–1.

**Q: What's a limitation of this model?**
> It treats every collision as independent, but collisions recorded by the same police force share recording practices. The intervals are therefore probably too narrow. A multilevel model with a police-force effect would be better.

### Figure 4: static map (required spatial)

**Q: Why hexagons rather than districts or points?**
> Districts are large and hide the city–countryside contrast inside, for example, Charnwood. Points overlap badly in Leicester: there are 5,874 of them. Hexagons give equal-sized areas, and they're more compact than squares (Carr et al. 1987). The interactive map shows the points for anyone who wants to zoom in.

**Q: Why smooth the shares?**
> Small hexagons give extreme shares by chance, such as 1 KSI out of 2 collisions being 50%. Empirical Bayes pulls those towards the county average, so the dark hexagons are the ones with real evidence of high severity.

**Q: What's the main limitation of the map?**
> The modifiable areal unit problem: a different hexagon size or position would change the local picture. So I only use it for broad contrasts (city against countryside), not claims about specific junctions. Testing 2 km and 4 km hexagons would be a good improvement.

**Q: Why blue for counts and orange for KSI share?**
> They keep the colour meanings from the rest of the report: blue for Leicestershire, orange for KSI. They're also single-hue sequential palettes, which read in order from light to dark, work in greyscale, and avoid the false boundaries of rainbow scales (Crameri et al. 2020). Counts use a log scale because they range from 1 to several hundred.

### Figure 5: interactive map (required interactive)

**Q: What makes it purposeful rather than decoration?**
> It answers questions the static map can't: where serious collisions for a particular road user or speed limit happen, and in which years. That would need dozens of static panels. It follows Shneiderman's "overview first, zoom and filter, then details on demand". For example, filtering shows that 49% of pedestrian KSI collisions are in Leicester city, while 55% of motorcyclist ones are on rural roads.

**Q: Why tick-boxes instead of a slider?**
> Years, road users and speed limits are discrete categories, and tick-boxes select them exactly. With nothing ticked, everything shows, so the default view is the overview.

**Q: How does the filtering work technically?**
> `crosstalk`. I wrap the data in `SharedData$new()`, and both the filter widgets and the Leaflet map use that shared object. The filtering happens in the browser with JavaScript, so it works in a plain HTML file with no server (`R/interactive_map.R`).

**Q: Is it accessible? Any ethical issues?**
> Not fully. The markers can't be used with a keyboard or a screen reader, which falls short of WCAG 2.2, so Figure 4 and the text give the same evidence in static form. On ethics, fatal collisions are real bereavements, so the pop-ups show month and year only, not the exact date or time.

### Figure 6: when motorcyclists are hurt

**Q: Interpret it.**
> In Leicestershire, 56% of motorcyclist casualties happen from May to September and 33% at weekends, against 43% and 27% for other road users. At weekends they peak from late morning to afternoon. That looks like leisure riding rather than commuting or delivery work. Other road users peak in October and November, when the evenings get dark.

### Figure 7: text visualisation (required textual)

**Q: STATS19 has no free text. How is this a textual visualisation?**
> The make and model field is the only free-text field, for example "TRIUMPH STREET TRIPLE". I split the strings into words and analysed the words, not the categories. That reveals things no coded variable holds: model families like ZX, CBR and GSXR, and engine sizes written into names, like "125" and "1000". I then checked the text-based finding against the coded engine-size field in Figure 8. The course data guide itself says STATS19 isn't really a text dataset, so I chose the most text-like field and was open about its limits.

**Q: Interpret the chart.**
> Each word is placed by two scores. Across is whether it's more common in Leicestershire or elsewhere outside London; up is whether it's more common in KSI or slight casualties. The words fall along a rising diagonal: words typical of Leicestershire, such as Suzuki, KTM, BMW, Triumph and GSXR, are also words of severe crashes. Honda's scooters (WW125 for the PCX, NSC for the Vision) and Yamaha's GPD (NMAX) are slight and less common here. 89% of the 44 words point the same way on both axes.

**Q: Why not a word cloud?**
> A word cloud shows frequency by font size, which people judge poorly and which favours long words, and it can only show one comparison. Here I need two comparisons, so I use position on two axes, which is the most accurate encoding (Cleveland and McGill). Frequency is a filter (300+ uses) rather than an encoding.

**Q: What's weak about this chart?**
> Two things. First, on the Leicestershire axis no single word is significant, because only 387 riders have usable text, so the evidence is the overall pattern. Second, weighted log odds grow with frequency on both axes, which inflates the correlation, so the 89% sign agreement is a fairer summary than r = 0.75.

**Q: Why use injury-based records only for the severity axis?**
> So that "KSI" means the same thing for every record. Mixing recording systems would blur severity differences.

### Figure 8: engine size

**Q: Interpret it, and what does it say about the text finding?**
> Leicestershire's riders are slightly more often on big bikes (44% over 500cc against 38% outside London) and on rural roads (51% against 48%). Bigger bikes have higher KSI shares everywhere. But standardisation shows bike size and setting explain only about 20% of the gap with riders outside London. The surprise is that the excess is on **small** bikes, up to 125cc: 48% against 37%. On bikes over 500cc, Leicestershire is the same as elsewhere (58% against 57%). So the text and engine data explain why Leicestershire looks extreme against London-dominated national figures, but not the smaller gap that remains.

**Q: What might explain the small-bike excess?**
> Something STATS19 doesn't record, such as rider age and experience (learners ride up to 125cc), or which roads they use within each setting. Adding casualty age, or linking to licence data, would be the next step. I don't claim a cause.

---

## 5. Code questions

**"Walk me through how the data are read."** (`R/prepare_data.R`)
> `read_stats19()` reads one table for one year. If the file isn't in `DATA/`, it downloads it from DfT first, so the report runs on any machine. It reads every column as text, so codes like `-1` and leading zeros survive, and only the columns I need, which is faster. `read_years()` repeats this for 2021–2025 and stacks the years. Then I decode the codes with lookup tables checked against the `stats19` package schema, and build the collision, casualty and motorcyclist tables. The report and the interactive map both use this one script, so they can't disagree.

**"How do you define London, and why `case_when`?"**
> Police force 33 is Leicestershire; forces 1 (Metropolitan) and 48 (City of London) are London; everything else is "Rest of GB excl. London". `case_when` checks the conditions in order.

**"What does `leics_gap()` do?"** (`report.qmd`, about line 347)
> It fits the quasibinomial GLM, then builds two model matrices for Leicestershire's own collisions, one with `leics = TRUE` and one with `leics = FALSE`. `diff_for()` averages the difference in predicted probability. `MASS::mvrnorm` draws 1,000 coefficient vectors from the model's covariance matrix, and the 2.5% and 97.5% quantiles of those differences give the interval. `set.seed(7413)` makes it repeatable.

**"How is the hexagon smoothing coded?"** (about line 435)
> `st_make_grid(..., square = FALSE)` makes 3 km hexagons on the British National Grid, which is in metres, and `st_intersection` clips them to the county. `st_join` assigns each collision to a hexagon. `neg_loglik` is the beta-binomial negative log-likelihood; `optim` finds the prior parameters a and b (on the log scale so they stay positive). Each hexagon's smoothed share is `(k + a) / (n + a + b)`.

**"How is the text tokenised?"** (about line 611)
> I keep usable make/model strings outside London, split each on spaces with `str_split`, `unnest` to one row per word, and use `distinct` so a word counts once per casualty. Then I drop single letters and keep words used 300+ times. `log_odds()` counts words per group, fills zeros with `complete`, and calls `tidylo::bind_log_odds`.

**"Why is the PDF different from the HTML?"**
> A PDF can't run JavaScript, so the interactive map chunk only runs for HTML (`eval: !expr knitr::is_html_output()`). The PDF shows a screenshot made by `R/make_map_screenshot.R`, and the real map is submitted as `interactive_map.html`. Code is folded in the HTML and hidden in the PDF (`echo: false` for PDF) to keep the PDF readable; all the code is in the `.qmd` and `R/` files.

**"How is it reproducible?"**
> It renders from the raw DfT and ONS files, downloads anything missing, uses fixed seeds (`7413`), shares one data script between both outputs, and lists package versions in the appendix. To make it stronger I'd lock package versions with `renv`.

---

## 6. Weak spots: answer honestly, don't defend

- **Adjusted severity is a model, not an observation.** DfT doesn't publish its uncertainty, so my intervals are too narrow, especially for Leicestershire before 2024.
- **Wilson intervals on adjusted counts are an approximation.**
- **The regression ignores clustering by police force,** so its intervals are probably too narrow.
- **There is no traffic exposure data.** Nothing here is risk per mile; Leicestershire's riders may simply ride bigger bikes on faster roads more.
- **The text sample is small** (387 Leicestershire riders) and not missing at random.
- **Hexagon size (3 km) and the 5-collision display threshold are judgement calls** (the modifiable areal unit problem).
- **"Why exclude London rather than pick similar forces?"** Excluding London is simple and transparent; comparing with forces that have similar road networks would be fairer, and I list it as an improvement.
- **Leicestershire's 2024 system** is described by DfT as an "other" injury-based system, not necessarily CRASH. Say "injury-based system".
- **AI use.** Be honest and consistent with your integrity form. The viva checks that you understand the code and choices, so read through `report.qmd` and the `R/` files before the day.

## 7. What changed from CW1 (if asked "what's new?")

- 5 years instead of 1, and the 2024 recording switch is found and handled.
- A benchmark sensitivity check: the London effect **partly corrects CW1**, whose 59% vs 39% motorcyclist contrast compared against a London-dominated national figure.
- A regression adjusting for several factors at once (CW1 could only facet one at a time).
- Maps (static hexagons and interactive), text analysis and engine-size standardisation.
- Automatic references from `references.bib`, which fixes CW1's incomplete reference list.

## 8. On the day

- Have these open: `report.pdf`, `report.html`, `interactive_map.html` in a browser, and `report.qmd` in RStudio.
- Know where each figure is: 1 data quality, 2 time series, 3 gap, 4 map, 5 interactive, 6 timing, 7 text, 8 engine size.
- If you don't know an exact number, say where you'd find it in the report rather than guessing.
- Charge the laptop and make sure it won't fall asleep.
