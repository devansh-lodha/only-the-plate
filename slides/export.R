# Exports the report's figures and numbers for the deck, so the slides and the report never disagree.
# Run from the repository root: Rscript slides/export.R
#
# The script renders a copy of report/report.Rmd inside temp/deck-export, copies the two figures
# knitr draws there, and writes every number the slides quote to slides/numbers.json,
# formatted with the report's own helpers so the rounding matches.

out_dir <- "temp/deck-export"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Render a copy, never the original: rendering report/report.Rmd itself, even with another output
# folder, deleted report/report.pdf. The copy reads the data file placed next to it.
stopifnot(
  file.copy("report/report.Rmd", file.path(out_dir, "report.Rmd"), overwrite = TRUE),
  file.copy("data/michelin_clean.parquet", file.path(out_dir, "michelin_clean.parquet"), overwrite = TRUE)
)

# Render inside an environment we keep, so every object the report's chunks compute stays available.
e <- new.env()
rmarkdown::render(file.path(out_dir, "report.Rmd"), clean = FALSE, envir = e, quiet = TRUE)

# Figures 1 and 2 exactly as the report draws them: vector PDFs with Lato embedded.
fig_dir <- file.path(out_dir, "report_files", "figure-latex")
dir.create("slides/figures", showWarnings = FALSE)
stopifnot(
  file.copy(file.path(fig_dir, "fig-award-mix-1.pdf"), "slides/figures/award-mix.pdf", overwrite = TRUE),
  file.copy(file.path(fig_dir, "fig-differences-1.pdf"), "slides/figures/differences.pdf", overwrite = TRUE)
)

# Rebuild the clustered standard errors by hand (bread, meat, bread), so the appendix can show the
# formula and state that it reproduces sandwich::vcovCL.
cluster_check <- with(e, {
  X <- model.matrix(main)
  p_hat <- fitted(main)
  N <- nrow(X); K <- ncol(X); G <- length(unique(rest$country))
  bread <- solve(crossprod(X * sqrt(p_hat * (1 - p_hat))))       # (X'WX)^-1
  g <- rowsum(X * (rest$star - p_hat), rest$country)             # country totals of x_i (y_i - p_i)
  adj <- G / (G - 1) * (N - 1) / (N - K)
  se_hand <- sqrt(diag(adj * bread %*% crossprod(g) %*% bread))[main_terms]
  stopifnot(all(round(se_hand, 4) == round(coef_se[main_terms], 4)))
  list(N = N, K = K, G = G, adj = adj)
})

numbers <- with(e, {
  # Short keys for the 11 features, in the report's group order (Table 1 and Figure 2).
  key <- c(facility_great_view = "view", facility_terrace = "terrace", facility_garden_or_park = "garden",
           facility_air_conditioning = "ac", facility_wheelchair_access = "wheelchair",
           facility_car_park = "car_park", facility_valet_parking = "valet",
           facility_counter_dining = "counter", facility_brunch = "brunch",
           facility_interesting_wine_list = "wine", facility_notable_sake_list = "sake")
  stopifnot(setequal(names(key), main_terms))

  # Short keys for the eight other reasonable choices (Table 4 of the report).
  check_key <- c("Probit instead of logit" = "probit", "A baseline for each price tier" = "tier_dummies",
                 "Without town size" = "no_town", "Without country baselines" = "no_country",
                 "With the three rare features" = "rare", "Without empty facility lists" = "listed",
                 "Tiers 3 and 4 only" = "top", "Stars counted from 0 to 3" = "ordered")
  check_names <- sapply(check_rows, `[[`, "name")
  stopifnot(setequal(names(check_key), check_names))

  features <- lapply(main_terms, function(f) list(
    # Average change under each other choice, and the main model averaged over tiers 3 and 4
    # (the comparison for the tiers 3 and 4 fit).
    alt = setNames(lapply(check_rows, function(ch) signed(100 * ch$values[[f]])), unname(check_key[check_names])),
    top_main = signed(100 * top_change[[f]]),
    key = unname(key[f]),
    label = unname(feature_label[f]),
    group = unname(feature_group[f]),
    count = int(sum(rest[[f]])),
    share = pct(mean(rest[[f]])),
    # Share holding a star with and without the feature; their gap is the raw difference.
    rate_with = pct(mean(rest$star[rest[[f]] == 1])),
    rate_without = pct(mean(rest$star[rest[[f]] == 0])),
    raw = signed(100 * raw[f]),
    est = signed(100 * est[f]),
    lo = signed(100 * ci_lo[f]),
    hi = signed(100 * ci_hi[f]),
    coef = signed(coef(main)[f], 2),
    se = num(coef_se[f], 2),
    p = fmt_p(coef_p[f]),
    # Three-decimal versions for the appendix's worked examples, and the default (unclustered) error.
    coef3 = signed(coef(main)[f], 3),
    se3 = num(coef_se[f], 3),
    # Four decimals, so a worked division on a slide reproduces the printed z exactly.
    coef4 = signed(coef(main)[f], 4),
    se4 = num(coef_se[f], 4),
    se_default3 = num(default_se[f], 3),
    se_ratio = num(coef_se[f] / default_se[f], 2),
    z2 = signed(coef(main)[f] / coef_se[f], 2),
    p3 = formatC(coef_p[f], format = "f", digits = 3),
    # The test statistic z = coefficient / clustered standard error, as a number for the bell-curve
    # diagrams and as text for labels.
    z = unname(coef(main)[f] / coef_se[f]),
    z_text = signed(coef(main)[f] / coef_se[f], 1),
    clear = f %in% clear
  ))

  # The three facility tags listed by fewer than 1% of restaurants, left out of the model.
  rare <- lapply(rare_terms, function(f) list(
    label = unname(feature_label[f]),
    count = int(sum(rest[[f]])),
    share = pct(mean(rest[[f]]))
  ))

  checks <- lapply(seq_along(check_rows), function(i) with(check_rows[[i]], list(
    name = name,
    n = int(n),
    change = paste0(num(shift), " (", feature, ")"),
    shift = num(shift),
    feature = feature,
    kept = paste(kept, "of", length(clear)),
    # The clear differences that miss the Bonferroni level under this choice.
    missed = I(unname(tolower(feature_label[clear[check_p[, i] >= bonferroni]])))
  )))

  list(
    n_raw = int(n_raw),
    n_rest = int(n_rest),
    n_markets = as.character(n_markets),
    n_groups = as.character(n_groups),
    n_clusters = as.character(n_clusters),
    n_features = as.character(length(main_terms)),
    n_clear = as.character(length(clear)),
    n_checks = as.character(length(check_rows)),
    # Counts in words for titles, with the report's own helper.
    n_features_word = number_word(length(main_terms)),
    n_clear_word = number_word(length(clear)),
    n_unclear_word = number_word(length(main_terms) - length(clear)),
    n_checks_word = number_word(length(check_rows)),
    # The clear differences that miss the Bonferroni level under at least one other choice.
    n_sometimes_word = number_word(length(clear) - length(always_clear)),
    n_stars = int(sum(rest$star)),
    star_share = pct(mean(rest$star)),
    tier_rate = unname(pct(tier_rate)),
    green_markets = as.character(green_markets),
    no_feature_n = int(sum(no_feature_rows)),
    no_feature_pct = pct(mean(no_feature_rows)),
    no_feature_shift = num(check_of("Without empty facility lists")$shift),
    listed_star = num(listed_star),
    listed_other = num(listed_other),
    lpm_outside = pct(lpm_outside, 0),
    bonferroni = num(bonferroni, 4),
    bonferroni_pct = pct(bonferroni, 2),
    z_bonferroni = num(z_bonferroni, 2),
    z_bonferroni_value = unname(z_bonferroni),
    z_five = num(qnorm(0.975), 2),
    z_five_value = qnorm(0.975),
    # The multiple-testing arithmetic, step by step: no Type I error in all 11, then at least one.
    none_type1 = pct(0.95^11, 0),
    any_type1 = pct(1 - 0.95^11, 0),
    wine_se = num(coef_se[wine], 3),
    wine_se_default = num(default_se[wine], 3),
    # How many of the 11 feature standard errors clustering widens (the garden's narrows).
    n_se_wider = as.character(sum(coef_se[main_terms] > default_se[main_terms])),
    # Holding price, country, and town size fixed makes every gap smaller than its raw difference;
    # the features whose sign flips are those with raw advantages, and none of them is clear.
    n_shrunk = as.character(sum(abs(est[main_terms]) < abs(raw[main_terms]))),
    n_flipped = as.character(sum(sign(est[main_terms]) != sign(raw[main_terms]))),
    n_flipped_clear = as.character(sum(sign(est[clear]) != sign(raw[clear]))),
    # Omitted variable bias for valet parking, with only tier 4 held fixed (Methodology, first section).
    ovb_raw = num(100 * ovb_short, 2),
    ovb_raw_1 = num(100 * ovb_short),
    ovb_beta1 = signed(100 * ovb_long[2], 2),
    ovb_beta2 = num(100 * ovb_long[3], 2),
    ovb_delta = num(ovb_delta, 3),
    ovb_bias = num(100 * ovb_long[3] * ovb_delta, 2),
    t4_valet = pct(t4_valet, 0),
    t4_other = pct(t4_other, 0),
    # The same shares as proportions, as the report writes delta = 0.484 - 0.189.
    t4_valet_prop = num(t4_valet, 3),
    t4_other_prop = num(t4_other, 3),
    top_wine = signed(100 * top_change[wine]),
    top_brunch = signed(100 * top_change["facility_brunch"]),
    brunch_no_country = signed(100 * check_of("Without country baselines")$values["facility_brunch"]),
    tier_coef = signed(coef(main)["price_tier"], 2),
    tier_se = num(coef_se["price_tier"], 2),
    tier_p = fmt_p(coef_p["price_tier"]),
    town_coef = signed(coef(main)["log_town"], 2),
    town_se = num(coef_se["log_town"], 2),
    town_p = fmt_p(town_p),
    tier_steps = unname(num(tier_steps, 2)),
    tier_baseline_shift = num(check_of("A baseline for each price tier")$shift),
    town_max = int(max(rest$town_size)),
    largest_city = largest_city,
    # Model size and the clustering adjustment (appendix).
    n_coef = as.character(cluster_check$K),
    n_dummies = as.character(n_groups - 1),
    cluster_adj = num(cluster_check$adj, 3),
    cluster_g1 = as.character(cluster_check$G - 1),
    cluster_n1 = int(cluster_check$N - 1),
    cluster_nk = int(cluster_check$N - cluster_check$K),
    reference_baseline = levels(rest$baseline)[1],
    pooled_markets = sort(pooled),
    # The straight line's predicted chances, and the share below 0 or above 1.
    lpm_min = signed(min(fitted(lpm)), 2),
    lpm_max = num(max(fitted(lpm)), 2),
    # Software used to build every number.
    r_version = paste(R.version$major, R.version$minor, sep = "."),
    packages = lapply(c("nanoparquet", "dplyr", "sandwich", "MASS", "ggplot2", "rmarkdown"),
                      function(p) list(name = p, version = as.character(packageVersion(p)))),
    # The award ladder from Table 1, for the restaurants with a price.
    ladder = lapply(list(
      c("Selected", "recommended without an award", "Selected Restaurants"),
      c("Bib Gourmand", "good cooking at moderate prices", "Bib Gourmand"),
      c("One star", "", "1 Star"),
      c("Two stars", "", "2 Stars"),
      c("Three stars", "", "3 Stars")
    ), function(a) list(label = a[1], note = a[2], count = int(sum(rest$award == a[3])),
                        value = sum(rest$award == a[3]))),
    n_three = int(sum(rest$award == "3 Stars")),
    pet_blank = pct(pet_blank, 0),
    # Price tiers and town size from Table 1, and the skewness behind the log10 transform.
    tiers = lapply(1:4, function(t) count_share(rest$price_tier == t)),
    town_mean = num(town_mean),
    town_sd = num(town_sd),
    town_median = as.character(town_median),
    town_min = as.character(min(rest$town_size)),
    town_skew = num(town_skew, 2),
    log_town_skew = num(log_town_skew, 2),
    # Why country and town size are held fixed (Data section of the report).
    tier4_usa = pct(tier4_rate("USA"), 0),
    tier4_japan = pct(tier4_rate("Japan"), 0),
    ac_japan = pct(ac_share("Japan"), 0),
    ac_germany = pct(ac_share("Germany"), 0),
    star_big_city = pct(share_in(rest$star, big_city), 0),
    star_village = pct(share_in(rest$star, village), 0),
    features = features,
    rare = rare,
    checks = checks
  )
})

jsonlite::write_json(numbers, "slides/numbers.json", auto_unbox = TRUE, pretty = TRUE)

# Remove the render's scratch files; temp/ itself is left for the caller to delete.
unlink(out_dir, recursive = TRUE)
