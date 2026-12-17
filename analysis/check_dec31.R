source("analysis/00_prepare.R")
d <- build_flights()
print(d |> filter(departure_date == as.Date("2013-12-31")) |>
  summarise(flights = n(), no_delay = sum(is.na(dep_delay)), no_weather = sum(is.na(temp))))
