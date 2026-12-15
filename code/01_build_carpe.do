version 18.0
clear all
set more off

capture log close
log using "output/logs/01-build-carpe.log", text replace

if "$CARPE_SOURCE" == "" {
    global CARPE_SOURCE "data/raw/STATA_AGGREGATE_CARPE_v14.dta"
}
use "$CARPE_SOURCE", clear

confirm variable country2
confirm variable yearsurvey
confirm variable ncases
confirm variable study

decode country2, generate(country_name)
drop country
rename country_name country
replace country = strtrim(country)
replace country = "Bosnia and Herzegovina" ///
    if country == "Bosnia Herzegovina"

rename country2 carpe_country_code
rename yearsurvey year
keep if inrange(year, 1990, 2016)

local measures attendp female ager cath_p prot_p orth_p othden_p ///
    noden_p attendw_p attendm_p low_p upp_p tert_p

keep country carpe_country_code year study ncases `measures'
assert !missing(country, year, ncases)
assert ncases > 0

* Retain survey counts, represented respondents, and survey-program shares.
* Composition controls are needed because harmonized attendance levels can
* still differ systematically across source programs.
preserve
foreach code in 1 2 4 5 6 8 9 {
    generate double study_ncases_`code' = ncases if study == `code'
}
collapse (count) n_surveys=ncases (sum) total_ncases=ncases ///
    study_ncases_1 study_ncases_2 study_ncases_4 study_ncases_5 ///
    study_ncases_6 study_ncases_8 study_ncases_9, ///
    by(country carpe_country_code year)
generate byte n_studies = 0
foreach code in 1 2 4 5 6 8 9 {
    replace study_ncases_`code' = 0 if missing(study_ncases_`code')
    generate double study_share_`code' = ///
        100 * study_ncases_`code' / total_ncases
    replace n_studies = n_studies + (study_ncases_`code' > 0)
    drop study_ncases_`code'
}
egen double study_share_total = rowtotal(study_share_1 study_share_2 ///
    study_share_4 study_share_5 study_share_6 study_share_8 study_share_9)
assert abs(study_share_total - 100) < 1e-6
drop study_share_total
tempfile carpe_counts
save `carpe_counts'
restore

* Multiple surveys in the same country-year are combined using survey sample
* sizes as analytic weights rather than selecting one survey arbitrarily.
collapse (mean) `measures' [aweight=ncases], ///
    by(country carpe_country_code year)
merge 1:1 country carpe_country_code year using `carpe_counts', ///
    assert(match) nogen

isid country year
assert inrange(attendw_p, 0, 100) if !missing(attendw_p)
assert inrange(attendp, 0, 1) if !missing(attendp)
foreach var in cath_p prot_p orth_p othden_p noden_p low_p upp_p tert_p {
    assert inrange(`var', 0, 100) if !missing(`var')
}

label variable n_surveys "Number of CARPE survey records in country-year"
label variable n_studies "Number of CARPE source programs in country-year"
label variable total_ncases "Total CARPE respondents represented"
label variable study_share_1 "Respondent share from Eurobarometer (%)"
label variable study_share_2 "Respondent share from ESS (%)"
label variable study_share_4 "Respondent share from ISSP (%)"
label variable study_share_5 "Respondent share from EVS (%)"
label variable study_share_6 "Respondent share from WVS (%)"
label variable study_share_8 ///
    "Respondent share from CEE Eurobarometer (%)"
label variable study_share_9 ///
    "Respondent share from Candidate Countries Eurobarometer (%)"
label variable attendw_p "Weekly church attendance (%)"
label variable attendp "Implied probability of weekly attendance"

order country carpe_country_code year n_surveys n_studies total_ncases ///
    study_share_1 study_share_2 study_share_4 study_share_5 ///
    study_share_6 study_share_8 study_share_9
sort country year
compress
datasignature set, reset
save "data/derived/carpe_country_year.dta", replace

quietly count
display as result "CARPE country-year observations: " r(N)
quietly levelsof country, local(countries)
local n_countries : word count `countries'
display as result "CARPE countries: " `n_countries'

log close
