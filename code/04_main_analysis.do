version 18.0
clear all
set more off

capture log close
log using "output/logs/04-main-analysis.log", text replace

do "code/_mark_twoway_sample.do"
use "data/derived/analysis_panel.dta", clear
xtset country_id year

local baseline_vars gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop ///
    urbanshare dependency tert_p
local extended_vars `baseline_vars' gini
local alternative_vars gdp_pc_growth lag_ln_gdp_pc attendp ln_pop ///
    urbanshare dependency tert_p

mark_twoway_sample `baseline_vars', generate(sample_baseline)
mark_twoway_sample `extended_vars', generate(sample_gini)
mark_twoway_sample `alternative_vars', generate(sample_alternative)

* Descriptive statistics for the preferred estimation sample.
tempname desc_handle
postfile `desc_handle' str24 variable long N double mean sd min max ///
    using "output/descriptive-statistics.dta", replace
foreach var in gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop ///
    urbanshare dependency tert_p gini {
    quietly summarize `var' if sample_baseline
    post `desc_handle' ("`var'") (r(N)) (r(mean)) (r(sd)) (r(min)) (r(max))
}
postclose `desc_handle'

preserve
use "output/descriptive-statistics.dta", clear
export delimited using "results/tables/descriptive-statistics.csv", replace
export excel using "results/tables/descriptive-statistics.xlsx", ///
    firstrow(variables) replace
restore

* Country coverage in the preferred sample.
preserve
keep if sample_baseline
collapse (count) observations=gdp_pc_growth (min) first_year=year ///
    (max) last_year=year, by(country country_code)
sort country
export delimited using "results/tables/sample-coverage.csv", replace
restore

* Country fixed-effects benchmark on the preferred sample.
xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p if sample_baseline, fe vce(cluster country_id)
estimates store country_fe

* Preferred country and year fixed-effects specification.
xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p i.year if sample_baseline, ///
    fe vce(cluster country_id)
estimates store two_way_fe

* Extended specification with the Gini index.
xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency gini tert_p i.year if sample_gini, ///
    fe vce(cluster country_id)
estimates store two_way_fe_gini

* Alternative religious-participation measure.
xtreg gdp_pc_growth lag_ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p i.year if sample_alternative, ///
    fe vce(cluster country_id)
estimates store alternative_measure

* Population-weighted specification.
bysort country_id: egen double avg_population = mean(population)
xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p i.year [aweight=avg_population] ///
    if sample_baseline, fe vce(cluster country_id)
estimates store population_weighted

estimates table country_fe two_way_fe two_way_fe_gini ///
    alternative_measure population_weighted, ///
    b(%9.4f) se(%9.4f) stats(N r2_w)

foreach model in country_fe two_way_fe two_way_fe_gini ///
    alternative_measure population_weighted {
    estimates restore `model'
    estimates save "output/estimates/`model'.ster", replace
}

* Export a compact, machine-readable summary of the key attendance coefficient.
tempname result_handle
postfile `result_handle' int model_order str28 model str16 term ///
    double coefficient std_error p_value ci_low ci_high N ///
    using "output/main-model-summary.dta", replace

local order = 0
foreach model in country_fe two_way_fe two_way_fe_gini ///
    alternative_measure population_weighted {
    local ++order
    estimates restore `model'
    local term "attendw_p"
    if "`model'" == "alternative_measure" local term "attendp"

    scalar b = _b[`term']
    scalar se = _se[`term']
    scalar p = 2 * ttail(e(df_r), abs(b / se))
    scalar critical = invttail(e(df_r), 0.025)
    scalar lower = b - critical * se
    scalar upper = b + critical * se
    post `result_handle' (`order') ("`model'") ("`term'") ///
        (b) (se) (p) (lower) (upper) (e(N))
}
postclose `result_handle'

preserve
use "output/main-model-summary.dta", clear
format coefficient std_error p_value ci_low ci_high %9.4f
export delimited using "results/tables/main-model-summary.csv", replace
export excel using "results/tables/main-model-summary.xlsx", ///
    firstrow(variables) replace

keep if term == "attendw_p"
sort model_order
generate byte plot_order = _n
twoway ///
    (rcap ci_low ci_high plot_order, lcolor(navy)) ///
    (scatter coefficient plot_order, mcolor(navy) msymbol(O)), ///
    yline(0, lcolor(gs7) lpattern(dash)) ///
    xlabel(1 "Country FE" 2 "Two-way FE" 3 "Two-way FE + Gini" ///
        4 "Population weighted", angle(25) labsize(small)) ///
    xtitle("") ytitle("Coefficient on weekly attendance") ///
    title("Religious Attendance and GDP-per-Capita Growth") ///
    legend(off) graphregion(color(white))
graph export "results/figures/main-attendance-estimates.png", ///
    width(2400) replace
restore

log close
