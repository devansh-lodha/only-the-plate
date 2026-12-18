<div align="center">

# Only the Plate?

Testing Michelin's claim with its own restaurant pages

[![R 4.6](https://img.shields.io/badge/R-4.6-2B6CB0?style=flat-square&logo=r&logoColor=white)](report/report.Rmd)
[![Python 3.14](https://img.shields.io/badge/Python-3.14-2B6CB0?style=flat-square&logo=python&logoColor=white)](src/data)
[![Typst 0.15](https://img.shields.io/badge/Typst-0.15-2B6CB0?style=flat-square&logo=typst&logoColor=white)](slides/main.typ)
[![Code: MIT](https://img.shields.io/badge/code-MIT-1D7A74?style=flat-square)](LICENSE)
[![Report and slides: CC BY 4.0](https://img.shields.io/badge/report%20%26%20slides-CC%20BY%204.0-1D7A74?style=flat-square)](LICENSE-CC-BY-4.0)

**[Read the report](report/report.pdf)** &nbsp;·&nbsp; **[See the slides](slides/slides.pdf)** &nbsp;·&nbsp; **[Rebuild it](#rebuild-everything)**

<img src="assets/banner.png" width="100%" alt="Do stars reward only the food? At the same price, country, and town size, an interesting wine list goes with a 10.3 percentage point higher chance of a star, air conditioning 3.2, a car park 2.0, and wheelchair access 1.7; a terrace goes with a 2.8 point lower chance and brunch 8.5. Five other features show no clear difference.">

</div>

## In one minute

Michelin says it awards stars for the food alone. Its own website lists each restaurant's facilities, such as a terrace, valet parking, or an interesting wine list, so the claim can be tested with Michelin's own data. Comparing restaurants at the same price tier, in the same country, and in towns of the same size, 6 of the 11 common features go clearly with a higher or lower chance of a star. The pattern is not a taste for luxury: a great view and valet parking lose their raw advantage, a terrace and brunch go with fewer stars, and the one large difference is the interesting wine list.

The data are one snapshot of the guide, so these are associations. They cannot show whether a feature helped earn a star, came with the cooking, or followed the star.

| Restaurants | Countries and territories | Hold a star | Features tested | Differ clearly | Robustness checks |
|:-:|:-:|:-:|:-:|:-:|:-:|
| **19,720** | **53** | **3,880** | **11** | **6** | **8** |

## The question

Michelin is unusually explicit about what its stars reward. Its page on the stars lists five criteria, all about the cooking, and says stars are awarded "for the food on the plate". A restaurant's style, comfort, and service play no part, and inspectors do not consider the wine list (Michelin Guide, 2025b).

Every restaurant page on Michelin's website also lists the restaurant's facilities. That makes the claim testable, because the two views predict different results:

| If stars reward only the food | If stars reward luxury |
|---|---|
| At the same price, no feature goes with more or fewer stars, unless it comes with the kind of cooking that earns them. | At the same price, scenic settings and attentive service, such as a great view or valet parking, go with more stars. |

This project asks:

> In the October 2026 Michelin Guide, is holding a star associated with the non-food features listed on a restaurant's page, when restaurants are compared within the same price tier and country?

The raw data already pose a puzzle: restaurants with an interesting wine list are far more likely to hold a star.

<p align="center"><img src="assets/puzzle.png" width="640" alt="Share holding a star: 48.7% of restaurants with an interesting wine list, 13.3% without one, a gap of 35.4 percentage points"></p>

## The answer

<p align="center"><img src="assets/differences.png" width="100%" alt="Raw differences and average changes in the chance of a star for the 11 features, grouped into setting, comfort and access, service, and drinks"></p>

Open circles show the raw difference in the chance of a star, with the feature minus without. Dots show the average change at the same price tier, in the same country, and in a town of the same size, and their bars are Bonferroni intervals. Blue is clearly higher, coral clearly lower, and gray not clear.

- An interesting wine list goes with a 10.3 percentage point higher chance of a star, by far the largest difference. Before holding anything fixed, the gap is 35.4 points.
- Everyday comforts go with slightly more stars: air conditioning (+3.2 points), a car park (+2.0), and wheelchair access (+1.7).
- A terrace (−2.8) and brunch (−8.5) go clearly with fewer stars.
- A great view (+10.4) and valet parking (+15.9) look like advantages in the raw data only because they are more common at higher prices. At the same price, neither shows an advantage.
- Counter dining, the most direct test of Michelin's statement about service, shows no clear difference.

So the features on Michelin's pages are linked to stars, but not as a taste for luxury would predict.

## Why the raw numbers mislead

Price goes with both the features and the stars. Two thirds of the most expensive restaurants hold a star, against almost none of the cheapest:

| Price tier | Restaurants | Hold a star |
|:-:|--:|--:|
| 1 | 1,677 | 0.1% |
| 2 | 7,842 | 1.2% |
| 3 | 6,135 | 17.9% |
| 4 | 4,066 | 66.0% |

So any feature that is common at high prices looks linked to stars. Valet parking shows how much this matters. Restaurants with valet parking are 15.95 percentage points more likely to hold a star, but 48% of them are in tier 4, against 19% of other restaurants. A straight-line comparison that holds only tier 4 fixed splits the raw gap into two parts: the gap within the same tier, and the part that comes from price, the omitted variable bias.

<p align="center"><img src="assets/price-bias.png" width="640" alt="Omitted variable bias for valet parking: the raw gap of 15.95 points equals −1.30 points at the same tier plus 58.47 × 0.295, or 17.25 points, from price"></p>

## Data

| Item | Details |
|---|---|
| Source | Michelin My Maps (Ng, 2026), a public copy of every restaurant page on the Michelin Guide website |
| Version | 3 October 2026 (commit `eb73b9b`), checked with a SHA-256 checksum |
| Coverage | A census of the guide on that date: 19,721 restaurants in 53 countries and territories, of which 19,720 have a price |
| Outcome | Holds at least one star: 3,880 restaurants (19.7%) |
| Features | The 11 facility tags listed by at least 1% of restaurants |
| Held&nbsp;fixed | Price tier (1 to 4), country, and town size |

| Award | Restaurants |
|---|--:|
| Selected (recommended without an award) | 12,096 |
| Bib Gourmand (good cooking at moderate prices) | 3,744 |
| One star | 3,175 |
| Two stars | 544 |
| Three stars | 161 |

<details>
<summary>How the raw pages became variables</summary>
<br>

1. The award became the outcome: 1 for one, two, or three stars, and 0 for Selected and Bib Gourmand.
2. The price, shown as one to four currency symbols, became a price tier from 1 to 4. One restaurant has no price and is dropped.
3. The facilities entry, a list drawn from a fixed set of 14 tags, became 14 yes-or-no features. The 3 tags listed by fewer than 1% of restaurants are left out: no alcohol served (103), shoes must be removed (70), and bring your own bottle (38). A page that lists no facilities, as 1,657 pages (8.4%) do, counts as having none.
4. Town size became the number of guide restaurants in the same city of the same country, from 1 to 553 (Tokyo), with a median of 15. It enters the model as a base-10 logarithm, which removes its skew (skewness 2.26 before, 0.13 after).

The other columns stay out: the inspectors' written reviews are Michelin's own editorial text, cuisine labels follow different conventions in different countries, the Green Star for sustainability is recorded in only 21 of the 53 markets, the pet policy is blank for 62% of restaurants, and phone numbers, websites, and payment rules are contact details.

</details>

## Method

### One model holds three variables fixed

<p align="center"><img src="assets/model.png" width="640" alt="The logit model: the chance of a star is an S-curve of a weighted sum of the 11 features, the price tier, the log of town size, and a baseline for each country"></p>

A logit model links each restaurant's chance of a star to its 11 features, its price tier, its town size, and a baseline for its country. The S-shaped curve keeps every predicted chance between 0 and 1. A straight line would not: it predicts a chance below 0 for 25% of restaurants, down to −0.43. Markets with fewer than 30 restaurants or no star share one baseline, which leaves 47 baselines and 60 coefficients, fitted by maximum likelihood.

Each feature's result is its average change: the model predicts every restaurant's chance with the feature switched on and off, and the difference, averaged over all restaurants, is reported in percentage points.

### Standard errors are clustered by country

<p align="center"><img src="assets/clustering.png" width="640" alt="The wine list's standard error is 0.057 if every restaurant were independent and 0.117 when allowing for links within each country; clustering widens 10 of the 11 standard errors"></p>

The data cover the whole guide, so there is no sampling error. Each award still involves luck, such as which nights the inspectors visited, and a standard error measures how much the estimates would move if the guide were compiled again. Default standard errors treat every restaurant as independent. Restaurants in the same country are not: they share the star meetings and local editors that decide their stars (Michelin Guide, 2025a), local habits in listing facilities, and a food culture. Standard errors clustered by country count 53 independent units instead of 19,720. Clustering roughly doubles the wine list's standard error and widens 10 of the 11.

### A stricter bar for 11 tests

Testing 11 features at the usual 5% level would give a 43% chance of at least one Type I error, calling a feature clear when it makes no difference (treating the tests as independent). The Bonferroni correction tests each feature at 0.05 / 11 = 0.0045 instead, so a feature is clear only if its z statistic is beyond ±2.84. A great view (p = 0.013) and valet parking (p = 0.015) pass the usual bar but not this one.

### Assumptions, and how each is handled

| Assumption | What it requires | In this data | What the project does |
|---|---|---|---|
| Correct shape | The S-curve fits the data | Cannot be tested directly | Checks that a probit curve gives the same results |
| Independence | Different restaurants' outcomes are unrelated | Fails within countries | Clusters standard errors by country |
| No perfect multicollinearity | No variable is an exact combination of others | Holds once one country is left out | Nothing needed |
| Exogeneity | Nothing left out moves with both a feature and stars | Fails: the cooking is not measured, and a star may change a restaurant | Reads every estimate as an association |

## Results in full

Changes are in percentage points. The raw gap compares restaurants with and without each feature. The average change holds price tier, country, and town size fixed. A result is clear when p < 0.0045, shown in bold.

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

Holding price, country, and town size fixed shrinks all 11 gaps. The 4 features whose sign flips are all among the 5 that are not clear.

## Other reasonable choices

Each check changes one choice and refits the model. No average change moves by more than 3.4 points, and all six clear results keep their direction every time.

| Other choice | Restaurants | Largest change, in points | Clear results that keep their direction |
|---|--:|---|:-:|
| Probit instead of logit | 19,720 | 0.3 (garden or park) | 6 of 6 |
| A baseline for each price tier | 19,720 | 0.1 (brunch) | 6 of 6 |
| Without town size | 19,720 | 0.6 (car park) | 6 of 6 |
| Without country baselines | 19,720 | 3.4 (brunch) | 6 of 6 |
| With the three rare features | 19,720 | 0.2 (notable sake list) | 6 of 6 |
| Without empty facility lists | 18,063 | 0.5 (interesting wine list) | 6 of 6 |
| Tiers 3 and 4 only | 10,201 | 1.2 (brunch) | 6 of 6 |
| Stars counted from 0 to 3 | 19,720 | 2.1 (valet parking) | 6 of 6 |

## What it means

Four explanations could produce these associations, and only the first contradicts Michelin's claim:

1. Inspectors reward or penalize the feature itself.
2. The feature comes with the kind of cooking that earns stars.
3. The star came first and changed the restaurant.
4. The way the guide is compiled: Michelin chooses which restaurants to list and writes every page.

The pattern narrows them down. A newly starred restaurant can expand its wine list or stop serving brunch, but it cannot gain or lose a view or a garden, and rarely a terrace, without moving. So timing could contribute to the wine list and brunch results, but not to the terrace. Fuller pages for starred restaurants cannot produce a lower chance either, and a terrace going with fewer stars is the opposite of what a taste for luxury would produce. The comfort results agree with an earlier Paris study, in which better surroundings raised the chance of a star (Gergaud et al., 2007); the setting results do not.

The wine list, the largest difference, is the one result every explanation could produce. Michelin itself says that restaurants serious about their food usually keep an interesting wine list (Michelin Guide, 2025b), and New York restaurants invested in their wine lists after Michelin arrived (Gergaud et al., 2015).

### Limits and next steps

- The data are one snapshot with no direct measure of the cooking, so they cannot say whether a feature helped earn a star, came with the cooking, or followed the star.
- Price tiers are coarse: restaurants in the same tier can still charge quite different amounts.
- The guide lists only restaurants its inspectors recommend, and Michelin writes every page. Starred restaurants' pages list 2.9 features on average, against 2.2 for the rest.
- Following the same restaurants across yearly snapshots would show whether features change before or after a star. Menu prices would sharpen the price comparison, and repeating the analysis country by country would test Michelin's further claim that a star means the same everywhere (Michelin Guide, 2025b).

## Rebuild everything

Every number, table, and figure in the report and slides rebuilds from the raw data with one command. The build downloads the pinned CSV and checks its SHA-256, cleans it with Polars, renders the report in R, exports the report's numbers and figures for the slides, and compiles the slides with Typst. The report stops rendering if a sentence in it stops matching the data, and the slides take every number from the report's own code, so the two cannot disagree. Once the tools are installed, it takes about half a minute on a laptop.

```bash
git clone https://github.com/devansh-lodha/only-the-plate.git
cd only-the-plate
make
```

| Tool | Version used | Needed for |
|---|---|---|
| [uv](https://docs.astral.sh/uv/) with Python | uv 0.13, Python 3.14, Polars 1.44 | downloading and cleaning the data |
| [R](https://www.r-project.org/) | 4.6.2, with nanoparquet, dplyr, ggplot2, MASS, sandwich, knitr, rmarkdown, and jsonlite | the analysis and the report |
| LaTeX with XeLaTeX | TeX Live 2026 | the report PDF |
| [Typst](https://typst.app/) | 0.15 | the slides and the README images |
| Fonts | [Lato](https://fonts.google.com/specimen/Lato) and [Lete Sans Math](https://github.com/abccsss/LeteSansMath) | the report and the slides |

Install the R packages with `install.packages(c("nanoparquet", "dplyr", "ggplot2", "MASS", "sandwich", "knitr", "rmarkdown", "jsonlite"))`.

| Command | What it does |
|---|---|
| `make` | Everything below, in order |
| `make data` | Downloads the pinned CSV, checks its SHA-256, and writes the cleaned data to `data/` |
| `make report` | Renders `report/report.pdf` |
| `make slides` | Exports the report's numbers and figures, then compiles `slides/slides.pdf` |
| `make images` | Renders the README images into `assets/` |
| `make clean` | Removes the downloaded data and scratch files |

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#DCEBFB", "primaryBorderColor": "#2B6CB0", "primaryTextColor": "#1E293B", "lineColor": "#64748B"}}}%%
flowchart LR
    csv["Pinned CSV"] --> data["src/data<br/>check and clean"]
    data --> rmd["report.Rmd<br/>model and text"]
    rmd --> pdf["report.pdf"]
    rmd --> export["export.R<br/>numbers and figures"]
    export --> typ["main.typ"]
    typ --> slides["slides.pdf"]
```

## Repository layout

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
├── assets/               readme.typ and the README images it draws
├── Makefile
├── pyproject.toml
├── uv.lock
├── LICENSE               MIT, for the code
└── LICENSE-CC-BY-4.0     CC BY 4.0, for the report and slides
```

## About

Only the Plate? is a course project for HS 523: Quantitative Research Methods in Social Sciences at the Indian Institute of Technology Gandhinagar, Fall 2026, taught by Professor Praharsh M. Patel. Thanks to Professor Patel, whose feedback narrowed the project to one question.

By [Devansh Lodha](https://github.com/devansh-lodha).

## License

- The code is under the [MIT License](LICENSE): the Python in `src/`, the R code in the report and in `slides/export.R`, the Typst code, and the Makefile.
- The report and slides are under [CC BY 4.0](LICENSE-CC-BY-4.0): their text and figures, including `report/report.pdf` and `slides/slides.pdf`. You may share and adapt them with credit.
- Neither license covers the data, Michelin's star image on slide 2 (© Michelin, used with credit), or quotations from Michelin. This repository does not include the data: the build downloads them from Jerry Ng's GitHub repository, which is MIT-licensed, and Ng also shares the dataset on Kaggle under CC BY-NC 4.0. The restaurant information itself comes from the Michelin Guide website.

## References

- Gergaud, O., Montano Guzman, L., & Verardi, V. (2007). Stardust over Paris gastronomic restaurants. *Journal of Wine Economics*, *2*(1), 24–39. https://doi.org/10.1017/S1931436100000274
- Gergaud, O., Storchmann, K., & Verardi, V. (2015). Expert opinion and product quality: Evidence from New York City restaurants. *Economic Inquiry*, *53*(2), 812–835. https://doi.org/10.1111/ecin.12178
- Michelin Guide. (2025a, June 25). *Everything you want to know about the MICHELIN Guide inspectors*. https://guide.michelin.com/us/en/article/features/everything-you-want-to-know-about-the-michelin-guide-inspectors
- Michelin Guide. (2025b, November 12). *What is a MICHELIN Star?* https://guide.michelin.com/en/article/features/what-is-a-michelin-star
- Ng, J. (2026). *Michelin My Maps* (Version eb73b9b) [Data set]. GitHub. https://github.com/ngshiheng/michelin-my-maps
