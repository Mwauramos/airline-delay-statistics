source("analysis/00_prepare.R")
d <- build_flights()
ok <- d |>
  filter(!is.na(dep_delay), !is.na(temp), !is.na(precip),
         !is.na(wind_speed), !is.na(visib), !is.na(distance))
print(setdiff(as.character(unique(d$departure_date)),
              as.character(unique(ok$departure_date))))