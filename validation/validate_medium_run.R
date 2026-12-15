suppressPackageStartupMessages({
  library(fixest)
  library(haven)
})

project <- "."
if (!dir.exists(file.path(project, "data/derived"))) {
  stop("Run this script from the repository root after the Stata pipeline.")
}
panel <- as.data.frame(read_dta(file.path(
  project, "data/derived/medium_run_panel.dta"
)))
panel$country <- as.character(panel$country)
panel$avg_population_medium <- ave(
  panel$population,
  panel$country_id,
  FUN = function(x) mean(x, na.rm = TRUE)
)

expected <- read.csv(file.path(
  project, "results/tables/medium-run-model-summary.csv"
))

study_controls <- paste(
  c(
    "study_share_2", "study_share_4", "study_share_5",
    "study_share_6", "study_share_8", "study_share_9"
  ),
  collapse = " + "
)

specifications <- list(
  interval_population_weighted = list(
    formula = survey_interval_growth ~ ln_gdp_pc + attendw_p + ln_pop +
      urbanshare + dependency + tert_p + interval_years |
      country_id + year,
    term = "attendw_p"
  ),
  interval_pop_weighted_gini = list(
    formula = survey_interval_growth ~ ln_gdp_pc + attendw_p + ln_pop +
      urbanshare + dependency + gini + tert_p + interval_years |
      country_id + year,
    term = "attendw_p"
  ),
  interval_pop_weighted_alt = list(
    formula = survey_interval_growth ~ ln_gdp_pc + attendp + ln_pop +
      urbanshare + dependency + tert_p + interval_years |
      country_id + year,
    term = "attendp"
  ),
  five_year_population_weighted = list(
    formula = forward_five_year_growth ~ ln_gdp_pc + attendw_p + ln_pop +
      urbanshare + dependency + tert_p | country_id + year,
    term = "attendw_p"
  ),
  five_year_pop_weighted_gini = list(
    formula = forward_five_year_growth ~ ln_gdp_pc + attendw_p + ln_pop +
      urbanshare + dependency + gini + tert_p | country_id + year,
    term = "attendw_p"
  ),
  five_year_pop_weighted_alt = list(
    formula = forward_five_year_growth ~ ln_gdp_pc + attendp + ln_pop +
      urbanshare + dependency + tert_p | country_id + year,
    term = "attendp"
  ),
  interval_pop_study = list(
    formula = as.formula(paste(
      "survey_interval_growth ~ ln_gdp_pc + attendw_p + ln_pop +",
      "urbanshare + dependency + tert_p + interval_years +",
      study_controls, "| country_id + year"
    )),
    term = "attendw_p"
  ),
  interval_pop_alt_study = list(
    formula = as.formula(paste(
      "survey_interval_growth ~ ln_gdp_pc + attendp + ln_pop +",
      "urbanshare + dependency + tert_p + interval_years +",
      study_controls, "| country_id + year"
    )),
    term = "attendp"
  ),
  five_year_pop_study = list(
    formula = as.formula(paste(
      "forward_five_year_growth ~ ln_gdp_pc + attendw_p + ln_pop +",
      "urbanshare + dependency + tert_p +", study_controls,
      "| country_id + year"
    )),
    term = "attendw_p"
  ),
  five_year_pop_alt_study = list(
    formula = as.formula(paste(
      "forward_five_year_growth ~ ln_gdp_pc + attendp + ln_pop +",
      "urbanshare + dependency + tert_p +", study_controls,
      "| country_id + year"
    )),
    term = "attendp"
  )
)

for (model_name in names(specifications)) {
  specification <- specifications[[model_name]]
  model <- feols(
    specification$formula,
    data = panel,
    weights = ~avg_population_medium,
    cluster = ~country_id,
    notes = FALSE
  )
  term <- specification$term
  target <- expected[expected$model == model_name, ]
  stopifnot(nrow(target) == 1L)
  stopifnot(nobs(model) == target$N)
  stopifnot(abs(coef(model)[term] - target$coefficient) < 1e-6)
  stopifnot(abs(se(model)[term] - target$std_error) < 1e-6)
}

influence <- read.csv(file.path(
  project, "results/tables/medium-run-leave-one-country-out.csv"
))
without_turkey <- panel[panel$country != "Turkey", ]

for (family in c("interval", "five_year")) {
  model_name <- if (family == "interval") {
    "interval_pop_study"
  } else {
    "five_year_pop_study"
  }
  specification <- specifications[[model_name]]
  model <- feols(
    specification$formula,
    data = without_turkey,
    weights = ~avg_population_medium,
    cluster = ~country_id,
    notes = FALSE
  )
  target <- influence[
    influence$family == family & influence$removed_country == "Turkey",
  ]
  stopifnot(nrow(target) == 1L)
  stopifnot(abs(coef(model)["attendw_p"] - target$coefficient) < 1e-6)
  stopifnot(abs(se(model)["attendw_p"] - target$std_error) < 1e-6)
}

cat(paste(
  "Independent R validation passed for the population-weighted medium-run",
  "models and the Turkey influence check.\n"
))
