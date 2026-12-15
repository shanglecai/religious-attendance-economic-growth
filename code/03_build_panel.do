version 18.0
clear all
set more off

capture log close
log using "output/logs/03-build-panel.log", text replace

use "data/derived/carpe_country_year.dta", clear
merge 1:1 country year using "data/derived/wdi_country_year.dta"

tabulate _merge
keep if _merge == 3
drop _merge

encode country, generate(country_id)
xtset country_id year
isid country_id year

* Construct stable country-level groups from respondent-weighted averages.
foreach var in cath_p prot_p orth_p noden_p low_p tert_p {
    tempvar numerator denominator total_numerator total_denominator
    generate double `numerator' = `var' * total_ncases ///
        if !missing(`var', total_ncases)
    generate double `denominator' = total_ncases ///
        if !missing(`var', total_ncases)
    bysort country_id: egen double `total_numerator' = total(`numerator')
    bysort country_id: egen double `total_denominator' = total(`denominator')
    generate double avg_`var' = `total_numerator' / `total_denominator'
    drop `numerator' `denominator' `total_numerator' `total_denominator'
}

generate byte catholic_majority = avg_cath_p > 50 if !missing(avg_cath_p)
generate byte protestant_majority = avg_prot_p > 50 if !missing(avg_prot_p)
generate byte orthodox_majority = avg_orth_p > 50 if !missing(avg_orth_p)
generate byte nonreligious_high = avg_noden_p > 30 if !missing(avg_noden_p)
generate byte low_education = avg_low_p > 50 if !missing(avg_low_p)
generate byte high_education = avg_tert_p > 30 if !missing(avg_tert_p)

label variable catholic_majority "Country-average Catholic share > 50%"
label variable protestant_majority "Country-average Protestant share > 50%"
label variable orthodox_majority "Country-average Orthodox share > 50%"
label variable nonreligious_high "Country-average nonreligious share > 30%"
label variable low_education "Country-average low education share > 50%"
label variable high_education "Country-average tertiary education share > 30%"

order country country_code country_id year n_surveys total_ncases ///
    gdp_pc gdp_pc_growth lag_ln_gdp_pc population ln_pop ///
    urbanshare dependency gini attendw_p attendp
sort country_id year
compress
datasignature set, reset
save "data/derived/analysis_panel.dta", replace

quietly count
display as result "Merged country-year observations: " r(N)
quietly levelsof country, local(countries)
local n_countries : word count `countries'
display as result "Merged countries: " `n_countries'

log close
