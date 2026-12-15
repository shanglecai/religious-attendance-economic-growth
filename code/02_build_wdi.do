version 18.0
clear all
set more off

capture log close
log using "output/logs/02-build-wdi.log", text replace

if "$WDI_SOURCE" == "" {
    global WDI_SOURCE "data/raw/P_Data_Extract_From_Jobs.xlsx"
}
import excel using "$WDI_SOURCE", ///
    sheet("Data") firstrow clear allstring

* Locate columns from their original Excel headers. This remains robust when
* Stata converts spaces or year headers into legal variable names.
local country_var ""
local country_code_var ""
local series_code_var ""

foreach var of varlist _all {
    local header : variable label `var'
    if `"`header'"' == "" local header "`var'"
    local normalized = lower(subinstr(`"`header'"', " ", "", .))

    if "`normalized'" == "countryname" local country_var "`var'"
    if "`normalized'" == "countrycode" local country_code_var "`var'"
    if "`normalized'" == "seriescode" local series_code_var "`var'"

    if regexm(`"`header'"', "([0-9][0-9][0-9][0-9])") {
        local candidate = regexs(1)
        if inrange(real("`candidate'"), 1990, 2016) {
            rename `var' y`candidate'
        }
    }
}

if "`country_var'" == "" {
    display as error "Country Name column was not found in the WDI workbook."
    exit 111
}
if "`country_code_var'" == "" {
    display as error "Country Code column was not found in the WDI workbook."
    exit 111
}
if "`series_code_var'" == "" {
    display as error "Series Code column was not found in the WDI workbook."
    exit 111
}

rename `country_var' country
rename `country_code_var' country_code
rename `series_code_var' series_code

replace country = strtrim(country)
replace country_code = strtrim(country_code)
replace series_code = strtrim(series_code)

keep if strlen(country_code) == 3
keep if inlist(series_code, "NY.GDP.PCAP.KD", "SP.POP.TOTL", ///
    "SP.URB.TOTL.IN.ZS", "SP.POP.DPND", "SI.POV.GINI")

keep country country_code series_code y1990-y2016
isid country_code series_code

reshape long y, i(country country_code series_code) j(year)
rename y source_value
replace source_value = "" if strtrim(source_value) == ".."
destring source_value, generate(value) force
drop source_value

generate double gdp_pc = value if series_code == "NY.GDP.PCAP.KD"
generate double population = value if series_code == "SP.POP.TOTL"
generate double urbanshare = value if series_code == "SP.URB.TOTL.IN.ZS"
generate double dependency = value if series_code == "SP.POP.DPND"
generate double gini = value if series_code == "SI.POV.GINI"

collapse (firstnm) gdp_pc population urbanshare dependency gini, ///
    by(country country_code year)

isid country_code year
assert gdp_pc > 100 if !missing(gdp_pc)
assert population > 100000 if !missing(population)
assert inrange(urbanshare, 0, 100) if !missing(urbanshare)
assert inrange(dependency, 0, 150) if !missing(dependency)
assert inrange(gini, 0, 100) if !missing(gini)

encode country_code, generate(wdi_id)
xtset wdi_id year

generate double ln_gdp_pc = ln(gdp_pc)
generate double lag_ln_gdp_pc = L.ln_gdp_pc
generate double ln_pop = ln(population)
generate double gdp_pc_growth = 100 * (gdp_pc / L.gdp_pc - 1)

label variable gdp_pc "GDP per capita (constant-price WDI series)"
label variable lag_ln_gdp_pc "Lagged log GDP per capita"
label variable population "Population, total"
label variable urbanshare "Urban population (% of total)"
label variable dependency "Age dependency ratio (% of working-age population)"
label variable gini "Gini index"
label variable gdp_pc_growth "Annual GDP-per-capita growth (%)"

drop wdi_id
order country country_code year gdp_pc gdp_pc_growth lag_ln_gdp_pc ///
    population ln_pop urbanshare dependency gini
sort country year
compress
datasignature set, reset
save "data/derived/wdi_country_year.dta", replace

quietly count
display as result "WDI country-year observations: " r(N)
quietly levelsof country, local(countries)
local n_countries : word count `countries'
display as result "WDI countries: " `n_countries'

log close
