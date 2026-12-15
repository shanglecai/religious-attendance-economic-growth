version 18.0
clear all
set more off

capture log close
log using "output/logs/07-medium-run-analysis.log", text replace

do "code/_mark_twoway_sample.do"
use "data/derived/medium_run_panel.dta", clear
xtset country_id year

bysort country_id: egen double avg_population_medium = mean(population)
local study_controls study_share_2 study_share_4 study_share_5 ///
    study_share_6 study_share_8 study_share_9

local interval_vars survey_interval_growth ln_gdp_pc attendw_p ln_pop ///
    urbanshare dependency tert_p interval_years
local interval_gini_vars `interval_vars' gini
local interval_alt_vars survey_interval_growth ln_gdp_pc attendp ln_pop ///
    urbanshare dependency tert_p interval_years

local five_vars forward_five_year_growth ln_gdp_pc attendw_p ln_pop ///
    urbanshare dependency tert_p
local five_gini_vars `five_vars' gini
local five_alt_vars forward_five_year_growth ln_gdp_pc attendp ln_pop ///
    urbanshare dependency tert_p

mark_twoway_sample `interval_vars', generate(sample_interval)
mark_twoway_sample `interval_gini_vars', generate(sample_interval_gini)
mark_twoway_sample `interval_alt_vars', generate(sample_interval_alt)
mark_twoway_sample `five_vars', generate(sample_five)
mark_twoway_sample `five_gini_vars', generate(sample_five_gini)
mark_twoway_sample `five_alt_vars', generate(sample_five_alt)

* Export design and outcome summaries before estimation.
tempname design_handle
postfile `design_handle' str28 sample long N double mean sd min max ///
    using "output/medium-run-design-summary.dta", replace
foreach specification in interval five {
    local outcome survey_interval_growth
    local sample sample_interval
    if "`specification'" == "five" {
        local outcome forward_five_year_growth
        local sample sample_five
    }
    quietly summarize `outcome' if `sample'
    post `design_handle' ("`specification'_growth") (r(N)) ///
        (r(mean)) (r(sd)) (r(min)) (r(max))
}
quietly summarize interval_years if sample_interval
post `design_handle' ("survey_interval_years") (r(N)) ///
    (r(mean)) (r(sd)) (r(min)) (r(max))
postclose `design_handle'

preserve
use "output/medium-run-design-summary.dta", clear
export delimited using "results/tables/medium-run-design-summary.csv", replace
export excel using "results/tables/medium-run-design-summary.xlsx", ///
    firstrow(variables) replace
restore

capture program drop post_medium_result
program define post_medium_result
    syntax, HANDLE(name) ORDER(integer) MODEL(string) FAMILY(string) TERM(name)
    scalar b = _b[`term']
    scalar se = _se[`term']
    scalar p = 2 * ttail(e(df_r), abs(b / se))
    scalar critical = invttail(e(df_r), 0.025)
    scalar lower = b - critical * se
    scalar upper = b + critical * se
    quietly levelsof country_id if e(sample), local(ids)
    local n_countries : word count `ids'
    post `handle' (`order') ("`model'") ("`family'") ("`term'") ///
        (b) (se) (p) (lower) (upper) (e(N)) (`n_countries')
end

tempname result_handle
postfile `result_handle' int model_order str32 model str12 family str16 term ///
    double coefficient std_error p_value ci_low ci_high N countries ///
    using "output/medium-run-model-summary.dta", replace

* Adjacent-survey annualized growth models.
xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p interval_years if sample_interval, ///
    fe vce(cluster country_id)
estimates store interval_country_fe
post_medium_result, handle(`result_handle') order(1) ///
    model("interval_country_fe") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p interval_years i.year if sample_interval, ///
    fe vce(cluster country_id)
estimates store interval_two_way_fe
post_medium_result, handle(`result_handle') order(2) ///
    model("interval_two_way_fe") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency gini tert_p interval_years i.year if sample_interval_gini, ///
    fe vce(cluster country_id)
estimates store interval_two_way_gini
post_medium_result, handle(`result_handle') order(3) ///
    model("interval_two_way_gini") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p interval_years i.year if sample_interval_alt, ///
    fe vce(cluster country_id)
estimates store interval_alternative
post_medium_result, handle(`result_handle') order(4) ///
    model("interval_alternative") family("interval") term(attendp)

xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p interval_years i.year ///
    [aweight=avg_population_medium] if sample_interval, ///
    fe vce(cluster country_id)
estimates store interval_pop_weighted
post_medium_result, handle(`result_handle') order(5) ///
    model("interval_population_weighted") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency gini tert_p interval_years i.year ///
    [aweight=avg_population_medium] if sample_interval_gini, ///
    fe vce(cluster country_id)
estimates store interval_pop_gini
post_medium_result, handle(`result_handle') order(6) ///
    model("interval_pop_weighted_gini") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p interval_years i.year ///
    [aweight=avg_population_medium] if sample_interval_alt, ///
    fe vce(cluster country_id)
estimates store interval_pop_alt
post_medium_result, handle(`result_handle') order(7) ///
    model("interval_pop_weighted_alt") family("interval") term(attendp)

* Fixed five-year forward annualized growth models.
xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p if sample_five, fe vce(cluster country_id)
estimates store five_year_country_fe
post_medium_result, handle(`result_handle') order(8) ///
    model("five_year_country_fe") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p i.year if sample_five, ///
    fe vce(cluster country_id)
estimates store five_year_two_way_fe
post_medium_result, handle(`result_handle') order(9) ///
    model("five_year_two_way_fe") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency gini tert_p i.year if sample_five_gini, ///
    fe vce(cluster country_id)
estimates store five_year_two_way_gini
post_medium_result, handle(`result_handle') order(10) ///
    model("five_year_two_way_gini") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p i.year if sample_five_alt, ///
    fe vce(cluster country_id)
estimates store five_year_alternative
post_medium_result, handle(`result_handle') order(11) ///
    model("five_year_alternative") family("five_year") term(attendp)

xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p i.year [aweight=avg_population_medium] ///
    if sample_five, fe vce(cluster country_id)
estimates store five_year_pop_weighted
post_medium_result, handle(`result_handle') order(12) ///
    model("five_year_population_weighted") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency gini tert_p i.year [aweight=avg_population_medium] ///
    if sample_five_gini, fe vce(cluster country_id)
estimates store five_year_pop_gini
post_medium_result, handle(`result_handle') order(13) ///
    model("five_year_pop_weighted_gini") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p i.year [aweight=avg_population_medium] ///
    if sample_five_alt, fe vce(cluster country_id)
estimates store five_year_pop_alt
post_medium_result, handle(`result_handle') order(14) ///
    model("five_year_pop_weighted_alt") family("five_year") term(attendp)

* Survey-program composition adjustment. Eurobarometer is the omitted share.
xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p interval_years `study_controls' i.year ///
    [aweight=avg_population_medium] if sample_interval, ///
    fe vce(cluster country_id)
estimates store interval_pop_study
post_medium_result, handle(`result_handle') order(15) ///
    model("interval_pop_study") family("interval") term(attendw_p)

xtreg survey_interval_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p interval_years `study_controls' i.year ///
    [aweight=avg_population_medium] if sample_interval_alt, ///
    fe vce(cluster country_id)
estimates store interval_alt_study
post_medium_result, handle(`result_handle') order(16) ///
    model("interval_pop_alt_study") family("interval") term(attendp)

xtreg forward_five_year_growth ln_gdp_pc attendw_p ln_pop urbanshare ///
    dependency tert_p `study_controls' i.year ///
    [aweight=avg_population_medium] if sample_five, ///
    fe vce(cluster country_id)
estimates store five_pop_study
post_medium_result, handle(`result_handle') order(17) ///
    model("five_year_pop_study") family("five_year") term(attendw_p)

xtreg forward_five_year_growth ln_gdp_pc attendp ln_pop urbanshare ///
    dependency tert_p `study_controls' i.year ///
    [aweight=avg_population_medium] if sample_five_alt, ///
    fe vce(cluster country_id)
estimates store five_alt_study
post_medium_result, handle(`result_handle') order(18) ///
    model("five_year_pop_alt_study") family("five_year") term(attendp)

postclose `result_handle'

foreach model in interval_country_fe interval_two_way_fe ///
    interval_two_way_gini interval_alternative ///
    interval_pop_weighted interval_pop_gini interval_pop_alt ///
    five_year_country_fe ///
    five_year_two_way_fe five_year_two_way_gini ///
    five_year_alternative five_year_pop_weighted ///
    five_year_pop_gini five_year_pop_alt ///
    interval_pop_study interval_alt_study ///
    five_pop_study five_alt_study {
    estimates restore `model'
    estimates save "output/estimates/`model'.ster", replace
}

preserve
use "output/medium-run-model-summary.dta", clear
format coefficient std_error p_value ci_low ci_high %9.4f
export delimited using "results/tables/medium-run-model-summary.csv", replace
export excel using "results/tables/medium-run-model-summary.xlsx", ///
    firstrow(variables) replace

keep if term == "attendw_p"

tempfile weekly_results
save `weekly_results'
keep if family == "interval"
sort model_order
generate byte plot_order = _n
twoway ///
    (rcap ci_low ci_high plot_order, lcolor(navy)) ///
    (scatter coefficient plot_order, mcolor(navy) msymbol(O)), ///
    yline(0, lcolor(gs7) lpattern(dash)) ///
    xlabel(1 "Country FE" 2 "Two-way FE" 3 "Two-way FE + Gini" ///
        4 "Population weighted" 5 "Weighted + Gini" ///
        6 "Weighted + survey controls", ///
        angle(25) labsize(small)) ///
    xtitle("") ytitle("Coefficient on weekly attendance", size(small)) ///
    title("Growth Between Adjacent Survey Waves", size(medium)) ///
    legend(off) graphregion(color(white)) name(interval_graph, replace)

use `weekly_results', clear
keep if family == "five_year"
sort model_order
generate byte plot_order = _n
twoway ///
    (rcap ci_low ci_high plot_order, lcolor(maroon)) ///
    (scatter coefficient plot_order, mcolor(maroon) msymbol(O)), ///
    yline(0, lcolor(gs7) lpattern(dash)) ///
    xlabel(1 "Country FE" 2 "Two-way FE" 3 "Two-way FE + Gini" ///
        4 "Population weighted" 5 "Weighted + Gini" ///
        6 "Weighted + survey controls", ///
        angle(25) labsize(small)) ///
    xtitle("") ytitle("Coefficient on weekly attendance", size(small)) ///
    title("Fixed Five-Year Forward Growth", size(medium)) ///
    legend(off) graphregion(color(white)) name(five_graph, replace)

graph combine interval_graph five_graph, cols(1) xsize(12) ysize(10) ///
    graphregion(color(white)) ///
    title("Medium-Run GDP-per-Capita Growth Models", size(medium))
graph export "results/figures/medium-run-attendance-estimates.png", ///
    width(2400) replace
restore

* Leave-one-country-out influence check for the survey-adjusted,
* population-weighted estimates. All exclusions are exported, not selected.
tempname influence_handle
postfile `influence_handle' str12 family str32 removed_country ///
    double coefficient std_error p_value N countries ///
    using "output/medium-run-influence.dta", replace

quietly levelsof country_id if sample_interval, local(influence_ids)
foreach id of local influence_ids {
    quietly levelsof country if country_id == `id', local(country_name) clean

    quietly xtreg survey_interval_growth ln_gdp_pc attendw_p ln_pop ///
        urbanshare dependency tert_p interval_years `study_controls' i.year ///
        [aweight=avg_population_medium] ///
        if sample_interval & country_id != `id', ///
        fe vce(cluster country_id)
    scalar influence_b = _b[attendw_p]
    scalar influence_se = _se[attendw_p]
    scalar influence_p = 2 * ttail(e(df_r), ///
        abs(influence_b / influence_se))
    quietly levelsof country_id if e(sample), local(remaining_ids)
    local remaining_countries : word count `remaining_ids'
    post `influence_handle' ("interval") ("`country_name'") ///
        (influence_b) (influence_se) (influence_p) ///
        (e(N)) (`remaining_countries')

    capture quietly xtreg forward_five_year_growth ln_gdp_pc attendw_p ///
        ln_pop urbanshare dependency tert_p `study_controls' i.year ///
        [aweight=avg_population_medium] ///
        if sample_five & country_id != `id', ///
        fe vce(cluster country_id)
    if _rc == 0 {
        scalar influence_b = _b[attendw_p]
        scalar influence_se = _se[attendw_p]
        scalar influence_p = 2 * ttail(e(df_r), ///
            abs(influence_b / influence_se))
        quietly levelsof country_id if e(sample), local(remaining_ids)
        local remaining_countries : word count `remaining_ids'
        post `influence_handle' ("five_year") ("`country_name'") ///
            (influence_b) (influence_se) (influence_p) ///
            (e(N)) (`remaining_countries')
    }
}
postclose `influence_handle'

preserve
use "output/medium-run-influence.dta", clear
format coefficient std_error p_value %9.4f
sort family removed_country
export delimited using ///
    "results/tables/medium-run-leave-one-country-out.csv", replace
export excel using ///
    "results/tables/medium-run-leave-one-country-out.xlsx", ///
    firstrow(variables) replace
restore

log close
