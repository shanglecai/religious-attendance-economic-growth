suppressPackageStartupMessages({
  library(haven)
  library(fixest)
})

project_root <- "."
if (!dir.exists("data/derived")) {
  stop("Run this script from the repository root after the Stata pipeline.")
}

carpe <- read_dta(file.path(project_root, "data/derived/carpe_country_year.dta"))
wdi <- read_dta(file.path(project_root, "data/derived/wdi_country_year.dta"))
panel <- read_dta(file.path(project_root, "data/derived/analysis_panel.dta"))
reported <- read.csv(file.path(project_root, "results/tables/main-model-summary.csv"))

stopifnot(
  nrow(carpe) == 683,
  length(unique(carpe$country)) == 45,
  nrow(wdi) == 1161,
  length(unique(wdi$country)) == 43,
  nrow(panel) == 676,
  length(unique(panel$country)) == 43,
  !anyDuplicated(panel[c("country", "year")])
)

panel$country_id <- factor(as.numeric(panel$country_id))
panel$year_fe <- factor(panel$year)
panel$avg_population <- ave(panel$population, panel$country_id, FUN = function(x) {
  mean(x, na.rm = TRUE)
})

country_formula <- gdp_pc_growth ~ lag_ln_gdp_pc + attendw_p + ln_pop +
  urbanshare + dependency + tert_p | country_id
two_way_formula <- gdp_pc_growth ~ lag_ln_gdp_pc + attendw_p + ln_pop +
  urbanshare + dependency + tert_p | country_id + year_fe
gini_formula <- gdp_pc_growth ~ lag_ln_gdp_pc + attendw_p + ln_pop +
  urbanshare + dependency + gini + tert_p | country_id + year_fe
alternative_formula <- gdp_pc_growth ~ lag_ln_gdp_pc + attendp + ln_pop +
  urbanshare + dependency + tert_p | country_id + year_fe

models <- list(
  country_fe = feols(country_formula, panel, cluster = ~country_id),
  two_way_fe = feols(two_way_formula, panel, cluster = ~country_id),
  two_way_fe_gini = feols(gini_formula, panel, cluster = ~country_id),
  alternative_measure = feols(alternative_formula, panel, cluster = ~country_id),
  population_weighted = feols(
    two_way_formula, panel, weights = ~avg_population, cluster = ~country_id
  )
)

for (model_name in names(models)) {
  term <- if (model_name == "alternative_measure") "attendp" else "attendw_p"
  table <- coeftable(models[[model_name]])
  expected <- reported[reported$model == model_name, ]
  stopifnot(nrow(expected) == 1)
  stopifnot(abs(table[term, 1] - expected$coefficient) < 1e-6)
  stopifnot(abs(table[term, 2] - expected$std_error) < 1e-6)
}

message("Independent R validation passed for dimensions, keys, coefficients, and clustered standard errors.")
