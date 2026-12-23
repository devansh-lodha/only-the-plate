<div align="center">

# Only the Plate?

Michelin says its stars reward only the food on the plate.<br>
This project tests that claim with Michelin's own restaurant pages.

[![R 4.6](https://img.shields.io/badge/R-4.6-2B6CB0?style=flat-square&logo=r&logoColor=white)](report/report.Rmd)
[![Python 3.14](https://img.shields.io/badge/Python-3.14-2B6CB0?style=flat-square&logo=python&logoColor=white)](src/data)
[![Typst 0.15](https://img.shields.io/badge/Typst-0.15-2B6CB0?style=flat-square&logo=typst&logoColor=white)](slides/main.typ)

**[Read the report](report/report.pdf)** &nbsp;·&nbsp; **[See the slides](slides/slides.pdf)** &nbsp;·&nbsp; **[Reproduce it](#reproduce-it)**

<p><img src="assets/banner.png" width="100%" alt="Do stars reward only the food? At the same price, country, and town size, an interesting wine list goes with a 10.3 percentage point higher chance of a star, air conditioning 3.2, a car park 2.0, and wheelchair access 1.7; a terrace goes with a 2.8 point lower chance and brunch 8.5. Five other features show no clear difference."></p>

</div>

At the same price, a great view and valet parking show no advantage, and restaurants with a terrace or brunch are less likely to hold a star. So stars do not simply go with luxury. Comfort and access features, such as air conditioning, show a small advantage. The largest difference is the wine list: restaurants with an interesting one are 10.3 percentage points more likely to hold a star, in a guide where about one in five does.

Whether that breaks Michelin's claim stays open. Ambitious kitchens may simply keep good wine lists, or the star may come first and the wine list after it. One snapshot of the guide cannot tell these stories apart.

## The question

The Michelin Guide sends anonymous inspectors to restaurants and gives the best ones one, two, or three stars (Michelin Guide, 2025a). It says stars are awarded "for the food on the plate": a restaurant's style, comfort, and service play no part, and inspectors do not consider the wine list (Michelin Guide, 2025b).

Each restaurant's page on Michelin's website also lists features that are not food, such as a terrace, valet parking, or an interesting wine list. Michelin writes these pages itself, so it also decides which wine lists count as interesting. That makes the claim testable with Michelin's own data, because two views of the stars predict different results:

| If stars reward only the food | If stars reward luxury |
|---|---|
| At the same price, no feature goes with a better or worse chance of a star, unless it comes with the kind of cooking that earns one. | At the same price, scenic settings and attentive service, such as a great view or valet parking, go with a better chance of a star. |

So this project asks whether holding a star is linked to these features when restaurants are compared within the same price tier and country.

## The raw numbers mislead

At first the claim looks wrong. Restaurants with an interesting wine list or valet parking hold a star far more often than restaurants without them:

<p align="center"><img src="assets/raw-gaps.png" width="640" alt="Share holding a star: 48.7% of restaurants with an interesting wine list and 13.3% without one; 34.7% of restaurants with valet parking and 18.7% without it"></p>

But price goes with both the features and the stars. Michelin shows each restaurant's price as one to four currency symbols, and the most expensive tier holds most of the stars:

<p align="center"><img src="assets/price-tiers.png" width="640" alt="Share holding a star by price tier: 0.1% in tier 1, the cheapest, 1.2% in tier 2, 17.9% in tier 3, and 66.0% in tier 4, the most expensive"></p>

And 48% of the restaurants with valet parking are in that top tier, against 19% of the rest. So valet parking looks linked to stars even if inspectors ignore it. Compare restaurants at the same price, and its advantage is gone.

This is called omitted variable bias: leaving price out credits valet parking with what comes from price. A fair comparison looks within the same price tier. This project also holds fixed the country and the town's size, measured by how many restaurants the guide lists there, because both go with the features and the stars too.

<details>
<summary>How much of valet parking's gap comes from price</summary>
<br>

<p align="center"><img src="assets/price-bias.png" width="640" alt="Omitted variable bias for valet parking: the raw gap of 15.95 points equals −1.30 points at the same tier plus 58.47 × 0.295, or 17.25 points, from price"></p>

A straight-line model that holds only the top price tier fixed splits the raw gap of 15.95 points in two: 17.25 points come with being in the top tier, and −1.30 are left. The full model behind the answer below holds more fixed and puts valet parking at −2.5 points, which is not clearly different from zero.

</details>

## The answer

<p align="center"><img src="assets/differences.png" width="100%" alt="Raw differences and average changes in the chance of a star for the 11 features, grouped into setting, comfort and access, service, and drinks"></p>

Each row is one feature. The open circle is its raw difference. The dot, called the average change in the model, is the difference that remains at the same price tier, in the same country, in towns of the same size, and with the other ten features held fixed. The bar around it shows the uncertainty. Blue means clearly more likely to hold a star, coral clearly less likely, and gray not clear. To count as clear, a difference has to pass a test made stricter because there are 11 of them.

- Restaurants with an interesting wine list are 10.3 points more likely to hold a star, the largest difference. Before anything is held fixed, the gap is 35.4 points.
- Comfort and access features go with a slightly better chance: air conditioning (+3.2 points), a car park (+2.0), and wheelchair access (+1.7).
- Restaurants with a terrace (−2.8) or brunch (−8.5) are less likely to hold a star.
- A great view and valet parking look like advantages in the raw numbers, but show none at the same price.
- Counter dining shows no clear difference. Michelin says the style of service, counter or table, plays no part, and these data do not contradict it.

All six clear differences keep their direction under [eight other reasonable choices](#robustness-checks). The wine list and brunch also stay clear every time. The other four are smaller, and each misses the strict test at least once.

<details>
<summary>All 11 results in numbers</summary>
<br>

Differences are in percentage points. The raw gap compares restaurants with and without the feature. The average change holds price tier, country, town size, and the other ten features fixed. The p-value is the chance of a difference at least this large if the feature made no difference, and a result is clear, and in bold, when it is below 0.0045.

| Feature | Listed by | Raw gap | Average change | Bonferroni interval | p | Result |
|---|--:|--:|--:|--:|--:|---|
| Great&nbsp;view | 9.5% | +10.4 | −1.7 | −3.5&nbsp;to&nbsp;+0.2 | 0.013 | Not&nbsp;clear |
| Terrace | 43.3% | −9.1 | **−2.8** | −5.4&nbsp;to&nbsp;−0.1 | 0.003 | **Clearly&nbsp;lower** |
| Garden&nbsp;or&nbsp;park | 7.8% | +11.3 | −1.4 | −3.4&nbsp;to&nbsp;+0.8 | 0.066 | Not&nbsp;clear |
| Air&nbsp;conditioning | 66.6% | +10.0 | **+3.2** | +1.3&nbsp;to&nbsp;+5.2 | &lt;&nbsp;0.001 | **Clearly&nbsp;higher** |
| Wheelchair&nbsp;access | 30.3% | +8.5 | **+1.7** | +0.0&nbsp;to&nbsp;+3.4 | 0.004 | **Clearly&nbsp;higher** |
| Car&nbsp;park | 30.5% | +8.4 | **+2.0** | +0.1&nbsp;to&nbsp;+3.9 | 0.002 | **Clearly&nbsp;higher** |
| Valet&nbsp;parking | 5.8% | +15.9 | −2.5 | −5.1&nbsp;to&nbsp;+0.4 | 0.015 | Not&nbsp;clear |
| Counter&nbsp;dining | 14.0% | +7.5 | +0.2 | −2.6&nbsp;to&nbsp;+3.3 | 0.821 | Not&nbsp;clear |
| Brunch | 2.1% | −14.1 | **−8.5** | −12.6&nbsp;to&nbsp;−3.3 | &lt;&nbsp;0.001 | **Clearly&nbsp;lower** |
| Interesting&nbsp;wine&nbsp;list | 18.0% | +35.4 | **+10.3** | +7.0&nbsp;to&nbsp;+13.9 | &lt;&nbsp;0.001 | **Clearly&nbsp;higher** |
| Notable&nbsp;sake&nbsp;list | 1.5% | +20.0 | −0.7 | −5.2&nbsp;to&nbsp;+4.3 | 0.667 | Not&nbsp;clear |

A terrace and wheelchair access pass only just, and wheelchair access's interval starts slightly above zero.

</details>

## What it means

Four stories could produce these differences, and only the first breaks Michelin's claim:

1. Inspectors reward or penalize the feature itself.
2. The feature comes with the kind of cooking that earns stars, or with another kind.
3. The star came first and changed the restaurant.
4. The guide creates the link: it chooses which restaurants to list, and may describe starred ones more fully.

Every story could explain the wine list. Michelin itself says that restaurants serious about their food usually keep an interesting one (Michelin Guide, 2025b), and New York restaurants invested in their wine lists after Michelin arrived (Gergaud et al., 2015).

The terrace is harder to explain. A star is unlikely to make a restaurant give up its terrace, and fuller pages for starred restaurants would make a terrace look more common among them, not less. That leaves the first two stories, or the choice of which restaurants to list, which these data cannot check. A taste for luxury would show the opposite.

The small differences for comfort agree with a study of Paris, in which restaurants with better surroundings were more likely to hold a star (Gergaud et al., 2007). The differences for settings do not.

### Limits and next steps

- The data are one snapshot, with no direct measure of the cooking. They show what goes with stars, not what earns them.
- Price tiers are coarse, so restaurants in the same tier can still charge quite different amounts.
- The guide lists only restaurants its inspectors recommend, and Michelin writes every page. Starred restaurants' pages list 2.9 features on average, against 2.2 for the rest.
- Three things would sharpen the answer: following the same restaurants over several years, using menu prices instead of tiers, and comparing country by country.

## Data

| Item | Details |
|---|---|
| Source | Michelin My Maps (Ng, 2026), a public copy of every restaurant page on the Michelin Guide website |
| Version | 3 October 2026 (commit `eb73b9b`), checked with SHA-256 |
| Restaurants | The whole guide on that date: 19,721 in 53 countries and territories. One has no price and is dropped. |
| Stars | 3,880 restaurants (19.7%) hold one: 3,175 have one star, 544 have two, and 161 have three. The others are Selected (12,096, recommended without an award) or hold a Bib Gourmand (3,744, good cooking at moderate prices). |
| Features | 11 of the 14 that a page can list. The other three each appear on fewer than 1% of pages. |
| Price&nbsp;tier | 1 (cheapest) to 4, which Michelin shows as one to four currency symbols |
| Town&nbsp;size | How many restaurants the guide lists in the same town, from 1 to 553 (Tokyo) |

<details>
<summary>How the pages became variables, and what was left out</summary>
<br>

1. The award became the outcome: 1 for one, two, or three stars, and 0 for Selected and Bib Gourmand.
2. The facilities entry on each page became 14 yes-or-no features. Three are too rare to test: no alcohol served (103 restaurants), shoes must be removed (70), and bring your own bottle (38). The 1,657 pages (8.4%) that list no facilities count as having none.
3. Town size enters the model as a base-10 logarithm, which removes its skew (skewness 2.26 before, 0.13 after). Half of the restaurants are in towns where the guide lists 15 or fewer.

The other columns stay out. The inspectors' written reviews are Michelin's own editorial text, cuisine labels follow different conventions in different countries, the Green Star for sustainability is recorded in only 21 of the 53 countries and territories, the pet policy is blank for 62% of restaurants, and phone numbers, websites, and payment rules are contact details.

</details>

## Method

### One model holds everything else fixed

<p align="center"><img src="assets/model.png" width="640" alt="The logit model: the chance of a star is an S-curve of a weighted sum of the 11 features, the price tier, the log of town size, and a baseline for each country"></p>

A logit model gives each restaurant's chance of a star from its 11 features, its price tier, its town size, and a baseline for its country. Its S-shaped curve keeps every chance between 0 and 1. A straight line would not: it predicts a chance below 0 for 25% of restaurants, down to −0.43. Countries with fewer than 30 restaurants or no star share one baseline, which leaves 47 baselines and 60 coefficients, fitted by maximum likelihood.

To turn a coefficient into percentage points, the model predicts every restaurant's chance twice, with the feature and without it, and the difference is averaged over all restaurants. That is the average change.

### Standard errors are clustered by country

<p align="center"><img src="assets/clustering.png" width="640" alt="The wine list's standard error is 0.057 if every restaurant were independent and 0.117 when allowing for links within each country; clustering widens 10 of the 11 standard errors"></p>

The data cover the whole guide, so there is no sampling error. But each award involves luck, such as which nights the inspectors visited, and a standard error measures how much the results would move if the guide were compiled again. The default formula treats every restaurant as independent. Restaurants in the same country often are not: many share the star meeting and local editor that decide their stars (Michelin Guide, 2025a), local habits in listing features, and a food culture. Clustering by country allows for these links. It about doubles the wine list's standard error, from 0.057 to 0.117 on the model's own scale, and widens 10 of the 11.

### Eleven tests need a stricter bar

If no feature made a difference, 11 tests at the usual 5% level would still have a 43% chance of at least one Type I error, calling a difference clear when there is none (treating the tests as independent). The Bonferroni correction tests each feature at 0.05 / 11 = 0.0045 instead, and the bars in the chart use the same level. A great view (p = 0.013) and valet parking (p = 0.015) would pass the usual test but not this one.

<details>
<summary>The model's four assumptions, and how each is handled</summary>
<br>

| Assumption | What it requires | In this data | What the project does |
|---|---|---|---|
| Correct shape | The S-curve fits the data | Not tested directly | Checks that a probit curve gives the same results |
| Independence | Different restaurants' outcomes are unrelated | Fails within countries | Clusters standard errors by country |
| No perfect multicollinearity | No variable is an exact combination of others | Holds once one country is left out | Nothing needed |
| Exogeneity | Nothing left out moves with both a feature and stars | Fails: the cooking is not measured, and a star may change a restaurant | Reads every estimate as an association |

</details>

## Robustness checks

Each check changes one choice and fits the model again. All six clear differences keep their direction every time, and no average change moves by more than 3.4 points. The last column shows which ones stop being clear under that choice.

| Other choice | Restaurants | Largest change, in points | No longer clear |
|---|--:|---|---|
| Probit instead of logit | 19,720 | 0.3 (garden or park) | None |
| A baseline for each price tier | 19,720 | 0.1 (brunch) | None |
| Without town size | 19,720 | 0.6 (car park) | Wheelchair access |
| Without country baselines | 19,720 | 3.4 (brunch) | Air conditioning, wheelchair access |
| With the three rare features | 19,720 | 0.2 (notable sake list) | None |
| Without empty facility lists | 18,063 | 0.5 (interesting wine list) | Terrace |
| Tiers 3 and 4 only | 10,201 | 1.2 (brunch) | Wheelchair access, car park |
| Stars counted from 0 to 3 | 19,720 | 2.1 (valet parking) | None |

The fit on tiers 3 and 4 is compared with the main model over the same restaurants.

## Reproduce it

One command rebuilds the report, the slides, and the figures on this page from the raw data. Once the tools are installed, it takes about half a minute.

```bash
git clone https://github.com/devansh-lodha/only-the-plate.git
cd only-the-plate
make
```

<p align="center"><img src="assets/pipeline.png" width="100%" alt="How the files are built: the pinned CSV is checked and cleaned in src/data, then report.Rmd fits the model and writes report.pdf; export.R takes the report's numbers and figures into main.typ, which compiles to slides.pdf"></p>

The raw file is pinned to one version and checked with SHA-256. Checks inside the report stop the build if one of its key statements no longer matches the data, and the slides take every number from the report's own code, so the two cannot disagree.

| Tool | Version used | Needed for |
|---|---|---|
| [uv](https://docs.astral.sh/uv/) with Python | uv 0.13, Python 3.14, Polars 1.44 | downloading and cleaning the data |
| [R](https://www.r-project.org/) | 4.6.2, with nanoparquet, dplyr, ggplot2, MASS, sandwich, knitr, rmarkdown, and jsonlite | the analysis and the report |
| LaTeX with XeLaTeX | TeX Live 2026 | the report PDF |
| [Typst](https://typst.app/) | 0.15 | the slides and the README images |
| Fonts | [Lato](https://fonts.google.com/specimen/Lato) and [Lete Sans Math](https://github.com/abccsss/LeteSansMath) | the report and the slides |

In R, install the packages with `install.packages(c("nanoparquet", "dplyr", "ggplot2", "MASS", "sandwich", "knitr", "rmarkdown", "jsonlite"))`. To run a single step, use `make data`, `make report`, `make slides`, or `make images`.

### What is where

```text
only-the-plate/
├── report/
│   ├── report.Rmd        the analysis and the text; every number is computed here
│   └── report.pdf
├── slides/
│   ├── main.typ          the slides, written in Typst
│   ├── export.R          reruns the report's code and writes numbers.json and figures/
│   ├── numbers.json
│   ├── figures/
│   └── slides.pdf
├── src/data/             download, checksum, cleaning, and validation
├── assets/               readme.typ and the images it draws
├── Makefile
├── pyproject.toml
├── uv.lock
├── LICENSE               MIT, for the code
└── LICENSE-CC-BY-4.0     CC BY 4.0, for the report and slides
```

## About

Only the Plate? is a course project by [Devansh Lodha](https://github.com/devansh-lodha) for HS 523: Quantitative Research Methods in Social Sciences at the Indian Institute of Technology Gandhinagar, Fall 2026. Thanks to Professor Praharsh M. Patel, who taught the course and whose feedback narrowed the project to one question.

## License

- The code is under the [MIT License](LICENSE).
- The text and figures of the report and slides are under [CC BY 4.0](LICENSE-CC-BY-4.0), so you may share and adapt them with credit.
- Neither covers the data, Michelin's star image on slide 2 (© Michelin, used with credit), or quotes from Michelin. The data are not in this repository. The build downloads them from Jerry Ng's MIT-licensed GitHub repository, and Ng also shares them on Kaggle under CC BY-NC 4.0.

## References

- Gergaud, O., Montano Guzman, L., & Verardi, V. (2007). Stardust over Paris gastronomic restaurants. *Journal of Wine Economics*, *2*(1), 24–39. https://doi.org/10.1017/S1931436100000274
- Gergaud, O., Storchmann, K., & Verardi, V. (2015). Expert opinion and product quality: Evidence from New York City restaurants. *Economic Inquiry*, *53*(2), 812–835. https://doi.org/10.1111/ecin.12178
- Michelin Guide. (2025a, June 25). *Everything you want to know about the MICHELIN Guide inspectors*. https://guide.michelin.com/us/en/article/features/everything-you-want-to-know-about-the-michelin-guide-inspectors
- Michelin Guide. (2025b, November 12). *What is a MICHELIN Star?* https://guide.michelin.com/en/article/features/what-is-a-michelin-star
- Ng, J. (2026). *Michelin My Maps* (Version eb73b9b) [Data set]. GitHub. https://github.com/ngshiheng/michelin-my-maps

