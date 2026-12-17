source("analysis/00_prepare.R")
d <- build_flights()

with_delay <- d |> filter(!is.na(dep_delay))
model_cols <- d |>
  filter(!is.na(dep_delay), !is.na(temp), !is.na(precip),
         !is.na(wind_speed), !is.na(visib), !is.na(distance))

stopifnot(nrow(d) == 336776)
stopifnot(nrow(with_delay) == 328521)
stopifnot(nrow(model_cols) == 326898)

print(with_delay |> group_by(origin) |>
  summarise(n = n(), late_pct = round(100 * mean(delayed_15), 1)))
print(table(d$hour_band))
cat("All checks passed\n")
