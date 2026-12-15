# Religious Participation and Economic Growth in Europe

This repository presents my data and empirical-methods work for a collaborative graduate macroeconomics project. I built the data pipeline, constructed the panel, implemented the econometric analysis, and prepared the tables and figures.

The project combines CARPE religious-participation measures with World Development Indicators for 43 countries from 1990 to 2016.

## Overview

| Item | Description |
|---|---|
| Main question | Is weekly religious attendance associated with GDP-per-capita growth? |
| Merged panel | 676 country-year observations across 43 countries |
| Annual-model sample | 630 observations across 41 countries |
| Main method | Country and year fixed effects |
| Inference | Standard errors clustered by country |
| Software | Stata 18, with independent checks in R |

The workflow:

1. imports CARPE and WDI from their source files;
2. aggregates overlapping CARPE surveys with respondent weights;
3. constructs annual and medium-run GDP-per-capita growth;
4. estimates fixed-effects, weighted, alternative-measure, and subgroup models; and
5. exports tables, figures, logs, and influence diagnostics automatically.

## Results

The preferred annual model finds no statistically significant association:

```text
Coefficient = 0.026
Clustered SE = 0.052
p-value = 0.627
N = 630
```

The unweighted medium-run models are also statistically insignificant. Population-weighted models produce positive estimates for growth to the next survey wave and fixed five-year forward growth:

| Population-weighted model | Coefficient | p-value |
|---|---:|---:|
| Growth to next survey wave | 0.073 | 0.019 |
| Fixed five-year growth | 0.067 | 0.004 |
| Next-wave growth with survey controls | 0.067 | 0.038 |
| Five-year growth with survey controls | 0.065 | 0.002 |

These weighted estimates remain positive with an alternative attendance measure and survey-program controls. However, they are highly sensitive to Turkey. Removing Turkey reduces the coefficients to `0.009` (`p = 0.864`) and `0.017` (`p = 0.523`).

The evidence therefore does not support a general relationship across European countries. It shows a positive population-weighted medium-run association concentrated in an influential country.

![Annual estimates](results/figures/main-attendance-estimates.png)

![Medium-run estimates](results/figures/medium-run-attendance-estimates.png)

Detailed results are in [`results/README.md`](results/README.md). The medium-run design is explained in [`docs/medium-run-extension.md`](docs/medium-run-extension.md).

## Reproduction

Place these source files in `data/raw/`:

```text
STATA_AGGREGATE_CARPE_v14.dta
P_Data_Extract_From_Jobs.xlsx
```

In this local workspace, `00_run_all.do` also finds the original files one directory above the repository, so no duplicate copy is required.

From the repository root, run:

```stata
do code/00_run_all.do
```

The tested pipeline completes successfully in Stata/MP 18. After Stata creates `data/derived/`, the optional R checks can be run from the repository root:

```bash
Rscript validation/validate_pipeline.R
Rscript validation/validate_medium_run.R
```

## Files

```text
code/         Stata data-processing and analysis scripts
data/         Source-file instructions; data are not included
docs/         Methodology and variable definitions
results/      Generated tables and figures selected for the portfolio
validation/   Independent R checks
```

Source and derived data are excluded from Git. The supplied CARPE files do not state clear redistribution terms, so this repository contains code, documentation, and aggregate results only. See [`data/README.md`](data/README.md).

Data sources: CARPE v1.4 aggregate release and World Bank World Development Indicators.
