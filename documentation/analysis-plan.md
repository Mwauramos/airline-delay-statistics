# Analysis plan: NYC flight departure delays

## Status and scope

This plan records the analysis decisions for the next planned analysis. The airport model and date held-out validation already exist as exploratory work; this document does not make those earlier results prospective. Dataset: `nycflights13` flights departing EWR, JFK, or LGA in 2013. Results describe this dataset and period only.

## Primary question: airport differences

- **Question:** Among NYC flights in 2013 with recorded departure delay and complete model predictors, are departure delay odds different at JFK and LGA than at EWR after adjustment?
- **Outcome:** `delayed_15 = 1` when `dep_delay >= 15` minutes, otherwise 0; rows with missing `dep_delay` are excluded, not treated as on time.
- **Comparison:** Origin airport (`origin`), with EWR as the reference.
- **Hypotheses:** For each contrast, H0: adjusted odds ratio = 1; HA: adjusted odds ratio differs from 1.
- **Method:** Logistic regression adjusted for carrier, month, scheduled departure hour band, log-transformed distance, temperature, precipitation, wind speed, and visibility. Use standard errors clustered by departure date. Report odds ratios and 95% confidence intervals; explain that odds ratios are not probability differences.
- **Smallest effect of practical interest:** An adjusted odds ratio of 1.10 or 0.91 (about a 10% change in odds). This is a provisional threshold for deciding whether an airport difference is operationally noticeable; it is not a claim that the dataset can establish operational consequences.

## Descriptive rates

- Report group delay rates and counts by origin, carrier, month, and scheduled hour band.
- For uncertainty intervals and pairwise differences, resample whole departure dates with replacement so same-date observations and the shared date structure across airports remain together.
- Use percentile intervals with 2,000 date-cluster bootstrap replicates and record the random seed. Include airport rate differences (JFK minus EWR, LGA minus EWR, and JFK minus LGA), not only separate intervals.
- Cross-check one group-rate interval against a date-clustered analytic sandwich standard error. On a small subset, verify the bootstrap implementation against a direct resampling calculation before using the full data.
- Check reproducibility with a second seed; report any material change in interval endpoints.

## Predictive validation

- Keep all flights from a departure date in the same fold. Use the existing seeded five-fold date-held-out design for comparison of the full model with a schedule-only baseline.
- Report AUC and Brier score by fold and as fold summaries; label them held-out validation metrics, separate from the exploratory model's in-sample fit metrics.
- Do not tune model choices against the held-out fold results. If a model is changed after inspecting validation results, describe the validation as exploratory and reserve a new evaluation design for a later study.

## Data and analysis decisions

- Use scheduled-hour bands already defined in `analysis/00_prepare.R`: 5–7, 8–11, 12–15, 16–19, and 20–23. The current reference band is 8–11.
- The package has no weather observations for 31 December 2013: all 776 flights that day have missing weather, and 16 also have missing departure delay. Complete-case weather-adjusted analyses therefore omit that date.
- Among the 1,623 eligible complete-case exclusions, 760 are December 31 flights, 154 are December 30 flights, and 709 fall on other dates. Missing fields overlap: wind speed is missing for 1,606, temperature for 1,545, and precipitation and visibility for 1,528 each; distance is complete. Do not add these field counts as though they were disjoint.
- No long-term trend or national claim: the data covers one calendar year and three NYC airports.
- The flight-delay propagation question below is a planned secondary analysis. It will be treated as associational; the one-year observational data cannot establish causal propagation.

## Planned secondary question: aircraft delay association

- **Question:** Among same-day consecutive flights by the same aircraft where the prior flight lands before the next flight's scheduled departure, is prior arrival delay associated with the next flight's departure delay?
- **Unit and matching:** One eligible pair is the next scheduled departure for the same non-missing `tailnum` on the same calendar date. Order by scheduled departure time; ties are excluded. Overnight links, first flights of each aircraft-day, and aircraft-day sequences without a preceding eligible flight are excluded.
- **Outcome:** Next flight `dep_delay` in minutes. Exclude cancelled flights or rows with missing `dep_delay`.
- **Predictor:** Previous flight `arr_delay` in minutes, using observed arrival delay. Exclude a pair if previous arrival delay is missing. Restrict to pairs where actual prior arrival precedes the next scheduled departure; this avoids counting unavoidable schedule overlap as independent propagation.
- **Hypotheses:** H0: adjusted slope for previous `arr_delay` is 0 minutes of next departure delay per minute of prior arrival delay. HA: the slope differs from 0.
- **Method:** Linear regression with robust inference clustered by aircraft and departure date (two-way cluster sandwich, if estimable). Adjust for next flight's carrier, origin, month, scheduled-hour band, distance, weather, and scheduled turnaround buffer; report residual checks and a sensitivity fit using a robust regression estimator.
- **Smallest effect of practical interest:** 2 additional minutes in next-flight departure delay per 10 minutes of previous arrival delay (slope 0.20). Treat this as a provisional operational threshold and state that observed association does not prove causation.

## Reporting

Clearly distinguish exploratory in-sample results, date-held-out validation, and planned bootstrap inference. Report the eligible sample, missingness, grouping counts, estimate, uncertainty interval, and limitations for every main comparison. Interpret estimates as associations, not causes.
