version 18.0
clear all
set more off

capture log close
log using "output/logs/06-build-medium-run-panel.log", text replace

* Begin with the validated country-survey-year analysis panel.
use "data/derived/analysis_panel.dta", clear
xtset country_id year
sort country_id year

* Annualized GDP-per-capita growth between adjacent CARPE survey waves.
* Adjacent intervals do not overlap within a country.
by country_id (year): generate int next_survey_year = year[_n + 1]
by country_id (year): generate double next_survey_gdp_pc = gdp_pc[_n + 1]
generate int interval_years = next_survey_year - year
assert interval_years > 0 if !missing(interval_years)

generate double survey_interval_growth = 100 * ///
    ((next_survey_gdp_pc / gdp_pc)^(1 / interval_years) - 1) ///
    if !missing(next_survey_gdp_pc, gdp_pc, interval_years)

label variable next_survey_year "Year of next CARPE survey"
label variable interval_years "Years to next CARPE survey"
label variable survey_interval_growth ///
    "Annualized GDP-per-capita growth to next survey (%)"

* Construct a fixed five-year forward outcome on the complete annual WDI panel.
preserve
use "data/derived/wdi_country_year.dta", clear
encode country_code, generate(wdi_id)
xtset wdi_id year
generate double forward_five_year_growth = 100 * ///
    ((F5.gdp_pc / gdp_pc)^(1 / 5) - 1)
keep country year forward_five_year_growth
isid country year
tempfile five_year_growth
save `five_year_growth'
restore

merge 1:1 country year using `five_year_growth', ///
    keep(master match) keepusing(forward_five_year_growth) nogen

label variable forward_five_year_growth ///
    "Annualized GDP-per-capita growth over next five years (%)"

order country country_code country_id year next_survey_year interval_years ///
    survey_interval_growth forward_five_year_growth
sort country_id year
compress
datasignature set, reset
save "data/derived/medium_run_panel.dta", replace

quietly count if !missing(survey_interval_growth)
display as result "Adjacent-survey growth observations: " r(N)
quietly count if !missing(forward_five_year_growth)
display as result "Five-year forward growth observations: " r(N)

log close
