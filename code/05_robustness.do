version 18.0
clear all
set more off

capture log close
log using "output/logs/05-robustness.log", text replace

do "code/_mark_twoway_sample.do"
use "data/derived/analysis_panel.dta", clear
xtset country_id year

local model_vars gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop ///
    urbanshare dependency tert_p

local group_vars catholic_majority protestant_majority orthodox_majority ///
    nonreligious_high low_education high_education
local group_names catholic protestant orthodox nonreligious ///
    low_education high_education

tempname heterogeneity_handle
postfile `heterogeneity_handle' int group_order str24 group ///
    double coefficient std_error p_value ci_low ci_high N countries ///
    using "output/heterogeneity-summary.dta", replace

forvalues i = 1/6 {
    local group_var : word `i' of `group_vars'
    local group_name : word `i' of `group_names'

    mark_twoway_sample `model_vars' if `group_var' == 1, ///
        generate(sample_`i')

    quietly levelsof country_id if sample_`i', local(group_countries)
    local n_countries : word count `group_countries'

    capture noisily xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ///
        ln_pop urbanshare dependency tert_p i.year if sample_`i', ///
        fe vce(cluster country_id)

    if _rc == 0 {
        estimates store heterogeneity_`i'
        scalar b = _b[attendw_p]
        scalar se = _se[attendw_p]
        scalar p = 2 * ttail(e(df_r), abs(b / se))
        scalar critical = invttail(e(df_r), 0.025)
        scalar lower = b - critical * se
        scalar upper = b + critical * se
        post `heterogeneity_handle' (`i') ("`group_name'") ///
            (b) (se) (p) (lower) (upper) (e(N)) (`n_countries')
        estimates save "output/estimates/heterogeneity_`group_name'.ster", ///
            replace
    }
}
postclose `heterogeneity_handle'

preserve
use "output/heterogeneity-summary.dta", clear
format coefficient std_error p_value ci_low ci_high %9.4f
export delimited using "results/tables/heterogeneity-summary.csv", replace
export excel using "results/tables/heterogeneity-summary.xlsx", ///
    firstrow(variables) replace

twoway ///
    (rcap ci_low ci_high group_order, lcolor(navy)) ///
    (scatter coefficient group_order, mcolor(navy) msymbol(O)), ///
    yline(0, lcolor(gs7) lpattern(dash)) ///
    xlabel(1 "Catholic" 2 "Protestant" 3 "Orthodox" ///
        4 "High nonreligious share" 5 "Low education" ///
        6 "High education", angle(30) labsize(small)) ///
    xtitle("") ytitle("Coefficient on weekly attendance") ///
    title("Exploratory Heterogeneity Estimates") ///
    legend(off) graphregion(color(white))
graph export "results/figures/heterogeneity-estimates.png", ///
    width(2400) replace
restore

* Optional Oster-style coefficient-stability calculation. The pipeline does
* not install community-contributed software automatically.
capture which psacalc
if _rc {
    display as text "Optional psacalc analysis skipped: command not installed."
}
else {
    mark_twoway_sample `model_vars', generate(sample_sensitivity)

    xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p i.year ///
        if sample_sensitivity, fe vce(cluster country_id)
    estimates store sensitivity_restricted

    xtreg gdp_pc_growth lag_ln_gdp_pc attendw_p ln_pop urbanshare ///
        dependency tert_p i.year if sample_sensitivity, ///
        fe vce(cluster country_id)
    estimates store sensitivity_full

    capture noisily psacalc beta attendw_p, rmax(0.8)
}

log close
