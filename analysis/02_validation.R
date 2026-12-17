source("analysis/00_prepare.R")
library(forcats)

d <- build_flights()
m <- d |>
  filter(!is.na(dep_delay), !is.na(temp), !is.na(precip),
         !is.na(wind_speed), !is.na(visib), !is.na(distance)) |>
  mutate(carrier = fct_lump_min(carrier, min = 1000, other_level = "Other"))

set.seed(2026)
dates <- sort(unique(m$departure_date))
fold_of_date <- data.frame(departure_date = dates,
                           fold = sample(rep(1:5, length.out = length(dates))))
m <- left_join(m, fold_of_date, by = "departure_date")

auc <- function(y, p) {
  r <- rank(p); n1 <- sum(y == 1); n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
brier <- function(y, p) mean((y - p)^2)

full_f <- delayed_15 ~ carrier + origin + month + hour_band + log1p(distance) +
  temp + precip + wind_speed + visib
base_f <- delayed_15 ~ month + hour_band

res <- do.call(rbind, lapply(1:5, function(k) {
  train <- m[m$fold != k, ]
  test  <- m[m$fold == k, ]
  f1 <- glm(full_f, data = train, family = binomial())
  f0 <- glm(base_f, data = train, family = binomial())
  p1 <- predict(f1, test, type = "response")
  p0 <- predict(f0, test, type = "response")
  data.frame(fold = k, test_flights = nrow(test),
             auc_full = auc(test$delayed_15, p1), auc_schedule_only = auc(test$delayed_15, p0),
             brier_full = brier(test$delayed_15, p1), brier_schedule_only = brier(test$delayed_15, p0),
             brier_constant = brier(test$delayed_15, mean(train$delayed_15)))
}))

print(res, digits = 4)
cat("\nMeans across folds:\n")
print(colMeans(res[, -1]), digits = 4)
dir.create("reports/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(res, "reports/tables/validation_by_date_fold.csv", row.names = FALSE)