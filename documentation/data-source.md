# Data source and provenance

## Selected dataset

- **Package:** `nycflights13` version 1.0.2
- **CRAN page:** https://cran.r-project.org/web/packages/nycflights13/
- **Direct archive:** https://cran.r-project.org/src/contrib/nycflights13_1.0.2.tar.gz
- **License:** CC0, as listed on the CRAN package page
- **Package description:** airline on-time data for all flights departing NYC in 2013, with airline, airport, plane, and weather metadata
- **Flight count:** 336,776
- **Retrieved:** 2026-12-15 from the project PC while connected to the phone hotspot
- **HTTP result:** 200 OK
- **Archive size:** 4,504,033 bytes
- **SHA-256:** `0E87C5A4E285F16750E91C75AEBA33B1E4682CDABF4A3EFFE5A1DE7398394A1D`

The package README describes the flight table as flights departing from NYC airports EWR, JFK, and LGA during 2013. The package also provides hourly weather and lookup tables for airlines, airports, and planes.

## Why this dataset

BTS posted an [official notice](https://www.bts.gov/topics/airlines-and-airports/quick-links-popular-air-carrier-statistics) that TranStats was unavailable while its team worked to restore access. A CRAN-hosted package was selected because its download was reachable from the project PC and it preserves flight-level delay, carrier, airport, and hour fields suitable for the planned comparisons and classification analysis.

## Limitations

- The data covers one calendar year (2013), so it supports within-year seasonality analysis but not long-term trend analysis.
- It covers flights departing from the three NYC airports, not a national cross-section.
- The data package is distributed by CRAN and maintained by the package authors; record the package/version and retrieval date when citing the data.
- Missing delay fields must be treated explicitly, especially for cancellations or flights without reported times.
