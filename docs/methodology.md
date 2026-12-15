# Methodology

## Research design

The project examines the within-country association between weekly religious attendance and annual GDP-per-capita growth in Europe from 1990 to 2016. The merged panel contains 676 country-year observations across 43 countries. The preferred complete-case sample contains 630 observations across 41 countries.

The primary explanatory variable, `attendw_p`, is the percentage reporting weekly church attendance. The alternative measure, `attendp`, represents the implied probability of attending church in a given week.

## CARPE construction

CARPE contains 1,665 survey-country-year records from several international survey programs. The analysis:

1. uses the country identifier without regional splits;
2. harmonizes country names with the WDI workbook;
3. restricts the period to 1990-2016; and
4. combines multiple survey records in the same country-year using survey respondent counts as analytic weights.

This produces 683 unique CARPE country-year observations across 45 countries. The workflow retains both the number of contributing survey records and the total represented respondents.

## WDI construction

The WDI workbook is imported directly in Stata and reshaped from indicator-by-country rows to an annual country-year panel. The five required indicators are GDP per capita, population, urbanization, age dependency, and the Gini index.

GDP-per-capita growth and lagged log GDP per capita are constructed before merging with CARPE. Computing these variables in the complete annual WDI panel ensures that annual growth is available even when CARPE surveys are separated by more than one year.

The resulting WDI panel contains 1,161 observations: 43 countries observed annually for 27 years.

## Analysis panel

CARPE and WDI are merged one-to-one by harmonized country and year. The merged panel contains 676 observations across 43 countries. Countries with only one usable observation do not contribute to within-country identification and are removed by the documented singleton procedure for the relevant estimation sample.

Religious-majority and education groups are defined from stable country-level averages. These averages weight each country-year CARPE estimate by the total represented survey respondents, avoiding classifications that change mechanically from one survey year to the next.

## Preferred model

The preferred specification is:

\[
g_{it} = \beta A_{it} + X_{it}'\gamma + \alpha_i + \lambda_t + \varepsilon_{it},
\]

where:

- \(g_{it}\) is annual GDP-per-capita growth;
- \(A_{it}\) is weekly church attendance;
- \(X_{it}\) includes lagged log GDP per capita, log population, urban population share, age dependency, and tertiary education;
- \(\alpha_i\) denotes country fixed effects; and
- \(\lambda_t\) denotes year fixed effects.

Standard errors are clustered by country. The preferred model uses 630 observations across 41 countries.

The Gini index is excluded from the preferred model because it is observed for only 334 of the 630 otherwise usable observations. It is added in an extended specification, which uses 326 observations after two-way singleton handling.

## Additional specifications

- country fixed effects without year effects;
- two-way fixed effects plus the Gini index;
- alternative participation measure (`attendp`);
- population-weighted two-way fixed effects;
- denomination-based exploratory subsamples;
- education-based exploratory subsamples; and
- optional Oster-style coefficient-stability analysis using `psacalc`.

## Medium-run extension

Religious participation is measured only at survey dates and generally changes more slowly than annual GDP growth. The medium-run extension therefore uses two outcomes that align the economic horizon more closely with the survey data:

1. annualized GDP-per-capita growth from one CARPE survey date to the next survey date observed in the same country; and
2. annualized GDP-per-capita growth over a fixed five-year forward horizon.

Attendance and macroeconomic controls are measured at the beginning of each growth interval. The adjacent-survey intervals do not overlap within a country. All models retain country and year fixed effects and country-clustered standard errors. The adjacent-survey specification also controls for the number of years to the next survey.

Population-weighted estimates use each country's average population as a time-invariant analytic weight. This changes the estimand from an equally weighted average-country relationship toward a relationship representative of residents in the sampled countries. Unweighted and weighted estimates are both reported.

CARPE pools several source programs. To address changes in survey composition, the workflow calculates the respondent share contributed by Eurobarometer, ESS, ISSP, EVS, WVS, Central and Eastern Europe Eurobarometer, and Candidate Countries Eurobarometer in each country-year. Survey-adjusted specifications include all program shares except Eurobarometer, which is the omitted category.

Finally, the two survey-adjusted population-weighted models are re-estimated after excluding each country in turn. This diagnostic shows that the positive weighted estimates are highly sensitive to Turkey: removing Turkey reduces both coefficients to values close to zero. The weighted findings are therefore reported as influential-country-sensitive associations, not robust country-general effects.

## Reproducibility and validation

All model summaries and figures are generated from stored Stata estimates. The workflow does not use hand-entered coefficients, standard errors, or confidence intervals.

The full pipeline was successfully run in Stata/MP 18. A separate R implementation independently reproduced the model coefficients and country-clustered standard errors to within `1e-6`.

## Interpretation

The preferred estimate is statistically insignificant, and the sign changes across specifications. The results therefore do not support a robust association between weekly religious attendance and annual GDP-per-capita growth. Heterogeneity estimates are exploratory because several groups contain relatively few countries.
