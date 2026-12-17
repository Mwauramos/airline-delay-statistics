source("analysis/00_prepare.R")

d <- build_flights()

ok <- d |>
  filter(
    !is.na(dep_delay),
    !is.na(temp),
    !is.na(precip),
    !is.na(wind_speed),
    !is.na(visib),
    !is.na(distance)
  )

# Dates with flights that have recorded departure delay but are missing
# at least one model predictor.
print(setdiff(
  as.character(unique(d$departure_date[!is.na(d$dep_delay)])),
  as.character(unique(ok$departure_date))
))

# December 31 check.
print(
  d |>
    filter(departure_date == as.Date("2013-12-31")) |>
    summarise(
      flights = n(),
      no_delay = sum(is.na(dep_delay)),
      missing_any_weather = sum(
        is.na(temp) | is.na(precip) | is.na(wind_speed) | is.na(visib)
      )
    )
)