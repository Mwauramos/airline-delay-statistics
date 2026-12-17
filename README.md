# NYC Flight Departure Delay Analysis

A reproducible statistical analysis of departure delays for flights leaving New York City airports in 2013. The project asks how carrier and origin airport are associated with delays of 15 minutes or more after accounting for season, scheduled departure time, distance, and weather.

## Findings at a glance

- 22.2% of flights with recorded departure delay were delayed by at least 15 minutes.
- The unadjusted rate ranged from 14.4% in September to 30.3% in July, showing a within-year seasonal pattern.
- In the committed hour-band model, adjusted odds at JFK were 0.85 times EWR's (95% CI 0.80–0.90); at LGA they were 0.92 times EWR's (95% CI 0.87–0.97). This model adjusts for carrier, month, scheduled-hour band, distance, and weather, with standard errors clustered by date. Odds ratios compare odds, not probabilities.
- In seeded five-fold date-held-out validation, mean AUC was 0.711 for the full model and 0.679 for the schedule-only model; mean Brier scores were 0.1555 and 0.1608. These are validation results, separate from in-sample model fit.
- Date-cluster bootstrap rates (2,000 replicates, seed 2026) were EWR 25.32% (95% interval 23.99–26.66%), JFK 21.34% (20.09–22.52%), and LGA 19.50% (18.22–20.87%). Paired differences were JFK–EWR −3.98 points (−4.81 to −3.19), LGA–EWR −5.82 (−6.65 to −4.96), and JFK–LGA +1.84 (+1.03 to +2.62).

## Report and results

The [rendered report](reports/analysis.html) presents the adjusted airport model, paired date-cluster bootstrap intervals, and date-held-out validation. Supporting result tables are in `reports/tables/`.

### Bootstrap airport delay rates

![Airport delay rates with 95% date-cluster bootstrap intervals](reports/visuals/airport_delay_rates_bootstrap.png)

### Paired airport differences

![Paired differences in airport delay rates with 95% date-cluster bootstrap intervals](reports/visuals/airport_rate_differences_bootstrap.png)

### Date-held-out validation

![AUC and Brier score for the full and schedule-only models across five held-out date folds](reports/visuals/date_held_out_validation.png)

## Data and scope

The project uses `nycflights13` version 1.0.2: 336,776 flights departing EWR, JFK, or LGA during 2013, plus hourly weather and reference tables. See [`documentation/data-source.md`](documentation/data-source.md) for provenance, license, retrieval details, and checksum.

This is a one-year, three-airport dataset. The seasonal comparison is within 2013; it does not show long-term trends or represent all U.S. flights. Flights with missing departure delay are excluded from delay-rate analysis rather than treated as on time. Cancellations and other non-operation outcomes require separate analysis.

## Methods

- Outcome: departure delay of at least 15 minutes.
- Descriptive airport rates and paired differences use percentile intervals from 2,000 date-cluster bootstrap replicates; seed stability and analytic cross-checks are recorded in the result tables.
- Logistic regression adjusted for carrier, origin, month, scheduled-hour band, log-transformed distance, temperature, precipitation, wind speed, and visibility.
- Regression standard errors are clustered by departure date. Validation keeps each date within a single fold and reports held-out AUC and Brier scores.

See [`documentation/analysis-plan.md`](documentation/analysis-plan.md) for the analysis decisions and [`reports/analysis.qmd`](reports/analysis.qmd) for the report source. The primary model, date-held-out validation, and bootstrap are in `analysis/01_airport_model.R`, `analysis/02_validation.R`, and `analysis/03_cluster_bootstrap.R`.

## Reproduce

From the project root, with R installed:

```powershell
Rscript analysis/01_airport_model.R
Rscript analysis/02_validation.R
Rscript analysis/03_cluster_bootstrap.R
quarto render reports/analysis.qmd
python analysis/04_make_visuals.py
```

The R scripts use the project `renv` library and `nycflights13` package. The visualization script requires Python with `pandas`, `numpy`, and `matplotlib`. The bootstrap outputs include a second-seed stability check, an analytic cross-check, and a small-data equivalence check. Raw source data are excluded from Git. See the data-source notes for provenance.
