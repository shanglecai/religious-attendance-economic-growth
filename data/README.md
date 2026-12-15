# Data setup

The source and derived data are intentionally excluded from version control. To reproduce the analysis locally, create `data/raw/` and place the following files inside it:

```text
data/raw/
├── STATA_AGGREGATE_CARPE_v14.dta
└── P_Data_Extract_From_Jobs.xlsx
```

The filenames must match exactly because the Stata scripts reference them directly.

## Source files

### CARPE v1.4 aggregate release

Expected file:

```text
STATA_AGGREGATE_CARPE_v14.dta
```

The pipeline uses the country-without-splits identifier, survey year, survey sample size, religious-participation measures, denomination shares, and education shares. Multiple survey records in the same country-year are combined using survey sample sizes as analytic weights.

### World Development Indicators

Expected file:

```text
P_Data_Extract_From_Jobs.xlsx
```

Required indicator codes:

| Code | Indicator |
|---|---|
| `NY.GDP.PCAP.KD` | GDP per capita, constant-price WDI series |
| `SP.POP.TOTL` | Population, total |
| `SP.URB.TOTL.IN.ZS` | Urban population (% of total) |
| `SP.POP.DPND` | Age dependency ratio (% of working-age population) |
| `SI.POV.GINI` | Gini index |

The workbook identifies these WDI indicators as CC BY 4.0.

The workbook's data and metadata sheets use different base-year descriptions
for `NY.GDP.PCAP.KD`. The documentation therefore identifies the series by its
stable WDI code and describes it generically as constant-price GDP per capita.

## Generated local files

Running `code/00_run_all.do` creates:

```text
data/derived/
├── carpe_country_year.dta
├── wdi_country_year.dta
├── analysis_panel.dta
└── medium_run_panel.dta
```

These files are generated locally and ignored by Git.

## Data-quality checks

The workflow verifies:

- positive survey sample sizes;
- unique country-year identifiers;
- valid percentage and probability ranges;
- economically plausible macroeconomic ranges;
- valid country codes and indicator codes;
- country and year singleton observations in two-way fixed-effects samples; and
- consistent construction of annual GDP-per-capita growth and lagged GDP.

## Redistribution

The supplied CARPE documentation does not state an explicit redistribution license. This repository therefore distributes code, documentation, and aggregate results, but not the CARPE source data or merged analysis panel.
