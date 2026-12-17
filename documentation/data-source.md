# Data source and provenance

## Dataset used by the analysis

- **Package:** [`nycflights13` 1.0.2](https://cran.r-project.org/web/packages/nycflights13/)
- **Package archive:** <https://cran.r-project.org/src/contrib/nycflights13_1.0.2.tar.gz>
- **Package data license:** CC0, as listed by the package on CRAN
- **Contents:** Flights departing EWR, JFK, or LGA during 2013, with hourly weather and airline, airport, and plane reference tables
- **Flight rows:** 336,776

The analysis runs against the installed R package. `renv.lock` pins `nycflights13` 1.0.2 from CRAN, and `analysis/00_prepare.R` loads its `flights` and `weather` tables. The scripts do not read a manually downloaded archive or CSV files from `data/`.

## Independent archive check

A copy of the CRAN source archive was downloaded on 2026-12-15. The download returned HTTP 200 and was 4,504,033 bytes. I verified its SHA-256 locally:

```text
0E87C5A4E285F16750E91C75AEBA33B1E4682CDABF4A3EFFE5A1DE7398394A1D
```

The archive remains in the local `data/raw/` directory, which is ignored by Git. This checksum documents an independent copy of the source package; it is not a runtime input and is not required to reproduce the analysis.

## Why this dataset

When the archive was retrieved, the [Bureau of Transportation Statistics' TranStats notice](https://www.bts.gov/topics/airlines-and-airports/quick-links-popular-air-carrier-statistics) reported that the site was unavailable. The CRAN package provided the flight-level delay, carrier, airport, time, and weather fields used here.

## Checks and limitations

- `renv.lock` records package version 1.0.2; the local archive's SHA-256 matches the value above.
- `analysis/00_prepare.R` checks that joining hourly weather preserves the original 336,776 flight rows.
- `analysis/check_data.R` records assertions for total flights, rows with departure delay, and complete model rows. `analysis/check_dates.R` checks dates lost from complete-case analysis and the December 31 weather gap.
- The data covers one calendar year and three NYC airports. It supports within-year analysis, not long-term trends or national estimates.
- Missing delay and weather fields are handled explicitly in the analysis; they are not filled with zero.
