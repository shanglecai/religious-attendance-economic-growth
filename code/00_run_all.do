version 18.0
clear all
set more off

* Allow the file to be run from either the repository root or code/.
capture confirm file "code/01_build_carpe.do"
if _rc {
    capture confirm file "01_build_carpe.do"
    if !_rc cd ".."
}

confirm file "code/01_build_carpe.do"

foreach dir in "data/derived" "output" "output/logs" "output/estimates" ///
    "results" "results/tables" "results/figures" {
    capture mkdir `dir'
}

* Public clones use data/raw/. In this local workspace, fall back to the
* original files one directory above the repository without copying them.
global CARPE_SOURCE "data/raw/STATA_AGGREGATE_CARPE_v14.dta"
capture confirm file "$CARPE_SOURCE"
if _rc {
    global CARPE_SOURCE "../STATA_AGGREGATE_CARPE_v14.dta"
}
confirm file "$CARPE_SOURCE"

global WDI_SOURCE "data/raw/P_Data_Extract_From_Jobs.xlsx"
capture confirm file "$WDI_SOURCE"
if _rc {
    global WDI_SOURCE "../P_Data_Extract_From_Jobs.xlsx"
}
confirm file "$WDI_SOURCE"

do "code/01_build_carpe.do"
do "code/02_build_wdi.do"
do "code/03_build_panel.do"
do "code/04_main_analysis.do"
do "code/05_robustness.do"
do "code/06_build_medium_run_panel.do"
do "code/07_medium_run_analysis.do"

display as result "Raw-to-results pipeline completed successfully."
