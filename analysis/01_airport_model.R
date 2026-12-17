source("analysis/00_prepare.R")
library(sandwich)
library(lmtest)
library(performance)

d <- build_flights()
m <- d |>
  filter(!is.na(dep_delay), !is.na(temp), !is.na(precip),
         !is.na(wind_speed), !is.na(visib), !is.na(distance)) |>
  mutate(carrier = relevel(carrier, ref = "UA"),
         origin = relevel(origin, ref = "EWR"))

fit <- withCallingHandlers(
  glm(delayed_15 ~ carrier + origin + month + hour_band + log1p(distance) +
        temp + precip + wind_speed + visib,
      data = m, family = binomial()),
  warning = function(w) {
    message("glm warning: ", conditionMessage(w))
    invokeRestart("muffleWarning")
  }
)

G <- length(unique(m$departure_date))

# Method 1: the sandwich package
vc_pkg <- vcovCL(fit, cluster = m$departure_date)

# Method 2: the hand written version from the first script
hand_vcov <- function(fit, cluster) {
  X <- model.matrix(fit)
  y <- model.response(model.frame(fit))
  p <- fitted(fit)
  score <- X * as.numeric(y - p)
  cs <- rowsum(score, group = cluster, reorder = FALSE)
  meat <- crossprod(cs)
  bread <- solve(crossprod(X, X * as.numeric(p * (1 - p))))
  corr <- (G / (G - 1)) * ((nrow(X) - 1) / (nrow(X) - ncol(X)))
  bread %*% meat %*% bread * corr
}
vc_hand <- hand_vcov(fit, m$departure_date)

cat("Largest absolute difference in standard errors:",
    format(max(abs(sqrt(diag(vc_pkg)) - sqrt(diag(vc_hand)))), digits = 3), "\n")

ct <- coeftest(fit, vcov. = vc_pkg, df = G - 1)
crit <- qt(0.975, G - 1)
out <- data.frame(
  term = rownames(ct),
  odds_ratio = exp(ct[, 1]),
  ci_low = exp(ct[, 1] - crit * ct[, 2]),
  ci_high = exp(ct[, 1] + crit * ct[, 2]),
  p_value = ct[, 4]
)
rownames(out) <- NULL
dir.create("reports/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(out, "reports/tables/airport_model_hour_bands.csv", row.names = FALSE)

print(out[grepl("^origin|^hour_band", out$term), ], digits = 3)
print(check_collinearity(fit))
cat("Clusters (dates):", G, " Observations:", nrow(m), "\n")