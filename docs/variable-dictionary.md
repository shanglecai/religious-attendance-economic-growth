# Variable dictionary

This dictionary documents the variables used in the analysis. CARPE descriptions follow the labels supplied in the aggregate release. WDI variables are identified by their source codes so that the exact series can be verified independently of display-name changes.

## Constructed variables

| Variable | Definition | Construction |
|---|---|---|
| `gdp_pc_growth` | Annual real GDP-per-capita growth, percentage points | `100 × (gdp_pc / L.gdp_pc − 1)`, constructed on the complete annual WDI panel before merging |
| `lag_ln_gdp_pc` | Lagged log GDP per capita | One-year lag of `ln(gdp_pc)`, constructed on the complete annual WDI panel |
| `ln_pop` | Log population | Natural logarithm of `population` |
| `n_surveys` | Survey records represented in a country-year | Count of valid CARPE survey records aggregated to the country-year level |
| `total_ncases` | Respondents represented in a country-year | Sum of `ncases` across CARPE survey records in that country-year |
| `n_studies` | Source programs represented in a country-year | Count of CARPE source programs contributing respondents |
| `survey_interval_growth` | Annualized growth to the next survey wave | Compound annual GDP-per-capita growth from the current CARPE survey year to the next survey year in the same country |
| `forward_five_year_growth` | Fixed-horizon medium-run growth | Compound annual GDP-per-capita growth from the survey year through year `t + 5` |
| `interval_years` | Survey interval length | Years from the current CARPE survey to the next survey in the same country |
| `catholic_majority` | Predominantly Catholic country | Respondent-weighted country average of `cath_p` greater than 50% |
| `protestant_majority` | Predominantly Protestant country | Respondent-weighted country average of `prot_p` greater than 50% |
| `orthodox_majority` | Predominantly Orthodox country | Respondent-weighted country average of `orth_p` greater than 50% |
| `nonreligious_high` | High nonreligious share | Respondent-weighted country average of `noden_p` greater than 30% |
| `low_education` | High low-education share | Respondent-weighted country average of `low_p` greater than 50% |
| `high_education` | High tertiary-education share | Respondent-weighted country average of `tert_p` greater than 30% |

## CARPE variables

| Variable | Supplied definition | Analysis role |
|---|---|---|
| `attendw_p` | Percentage declaring weekly church attendance | Primary explanatory variable |
| `attendp` | Implied probability of attending church weekly | Alternative explanatory variable |
| `attendm_p` | Percentage declaring monthly church attendance | Retained in the derived CARPE panel |
| `cath_p` | Percentage declaring Catholic denomination | Group construction |
| `prot_p` | Percentage declaring Protestant denomination | Group construction |
| `orth_p` | Percentage declaring Orthodox denomination | Group construction |
| `othden_p` | Percentage declaring another religious denomination | Retained in the derived CARPE panel |
| `noden_p` | Percentage declaring no denomination | Group construction |
| `low_p` | Percentage with lower-secondary education or less | Group construction |
| `upp_p` | Percentage with upper-secondary education | Retained in the derived CARPE panel |
| `tert_p` | Percentage with tertiary education | Control variable and group construction |
| `ncases` | Number of cases in the survey record | Aggregation weight |

The country-year aggregation uses `ncases` as an analytic weight for each nonmissing CARPE measure. This allows different measures to use all survey records in which that measure is observed.

## Survey-program composition

| Variable | Source program |
|---|---|
| `study_share_1` | Eurobarometer |
| `study_share_2` | European Social Survey |
| `study_share_4` | International Social Survey Programme |
| `study_share_5` | European Values Study |
| `study_share_6` | World Values Survey |
| `study_share_8` | Central and Eastern Europe Eurobarometer |
| `study_share_9` | Candidate Countries Eurobarometer |

Each variable is the percentage of represented respondents in a country-year contributed by that source program. The shares sum to 100. Survey-adjusted regressions omit `study_share_1` and include the remaining shares as composition controls.

## WDI variables

| Variable | WDI code | Definition | Analysis role |
|---|---|---|---|
| `gdp_pc` | `NY.GDP.PCAP.KD` | GDP per capita, constant-price series | Outcome and lagged control construction |
| `population` | `SP.POP.TOTL` | Total population | Log-population control and weighting |
| `urbanshare` | `SP.URB.TOTL.IN.ZS` | Urban population as a percentage of total population | Control variable |
| `dependency` | `SP.POP.DPND` | Age dependency ratio as a percentage of working-age population | Control variable |
| `gini` | `SI.POV.GINI` | Gini index (World Bank estimate) | Extended-specification control |

The supplied workbook uses inconsistent base-year text for `NY.GDP.PCAP.KD` across its data and metadata sheets. The workflow therefore treats the WDI code as authoritative and does not assign a base year that cannot be verified consistently from the supplied file.
