library(dplyr)
library(lubridate)
library(nycflights13)

build_flights <- function() {
  weather_hourly <- weather |>
    select(origin, time_hour, temp, precip, wind_speed, visib) |>
    distinct(origin, time_hour, .keep_all = TRUE)

  out <- flights |>
    left_join(weather_hourly, by = c("origin", "time_hour")) |>
    mutate(
      departure_date = make_date(year, month, day),
      delayed_15 = as.integer(dep_delay >= 15),
      hour_band = case_when(
        hour <= 7  ~ "5 to 7",
        hour <= 11 ~ "8 to 11",
        hour <= 15 ~ "12 to 15",
        hour <= 19 ~ "16 to 19",
        TRUE       ~ "20 to 23"
      ),
      hour_band = factor(hour_band,
        levels = c("8 to 11", "5 to 7", "12 to 15", "16 to 19", "20 to 23")),
      carrier = factor(carrier),
      origin = factor(origin),
      month = factor(month)
    )

  stopifnot(nrow(out) == nrow(flights))
  out
}