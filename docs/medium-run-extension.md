# Medium-run growth extension

## Motivation

CARPE measures religious participation at irregular survey dates, while annual GDP growth is volatile and responds strongly to short-run macroeconomic shocks. The medium-run extension aligns the outcome horizon with the slower-moving explanatory variable while preserving the project's fixed-effects framework.

## Outcomes

The first outcome is compound annual GDP-per-capita growth between adjacent CARPE survey dates in the same country:

\[
g^{survey}_{it}
=
100\left[
\left(\frac{GDPpc_{i,t+k}}{GDPpc_{it}}\right)^{1/k}-1
\right],
\]

where `k` is the number of years to the next observed survey. These intervals do not overlap within a country.

The second outcome fixes `k = 5` and calculates forward five-year compound annual growth for every survey date with sufficient WDI coverage. Fixed-horizon estimates are easier to compare across observations but may overlap within countries; country-clustered standard errors allow arbitrary within-country dependence.

## Estimation

Attendance and controls are measured at the start of each interval. The preferred medium-run specifications include initial log GDP per capita, log population, urban population share, age dependency, tertiary education, country fixed effects, year fixed effects, and country-clustered standard errors. Adjacent-survey models also control for interval length.

The analysis reports equally weighted and population-weighted estimates. Time-invariant average population weights are used so that the fixed-effects transformation applies a stable weight to each country. The weighted estimand gives larger countries more influence and is closer to an average-resident relationship; the unweighted estimand treats each country equally.

## Survey composition

CARPE harmonizes measures from seven source programs, but the mix of programs varies across country-years. The workflow calculates respondent shares for each program and adds six composition shares, with Eurobarometer omitted, to the survey-adjusted specifications.

This adjustment is especially relevant for Turkey. Its earlier observations are primarily from Eurobarometer programs, whereas several later observations are from ISSP. Weekly-attendance levels differ substantially across these periods and programs.

## Results

The equally weighted medium-run estimates are small and statistically insignificant. Population-weighted estimates are positive and significant for both adjacent-survey growth and fixed five-year growth. The pattern remains under Gini controls, the alternative attendance measure, and survey-program composition controls.

However, leave-one-country-out analysis shows that Turkey is essential to this result. Removing Turkey reduces the survey-adjusted coefficient from `0.067` to `0.009` for adjacent-survey growth and from `0.065` to `0.017` for five-year growth; both exclusion estimates are statistically insignificant.

The appropriate interpretation is therefore narrow: the data contain a positive population-weighted medium-run association concentrated in an influential country. They do not establish a stable average relationship across European countries, and they do not support a causal interpretation.
