source("analysis/00_prepare.R")

d <- build_flights() |>
  filter(!is.na(dep_delay)) |>
  mutate(late = as.integer(dep_delay >= 15))

# Aggregate before resampling: each draw samples whole dates, preserving the
# same date draw for all airports and therefore the paired airport contrasts.
daily <- d |>
  group_by(departure_date, origin) |>
  summarise(flights = n(), late = sum(late), .groups = "drop")
dates <- sort(unique(daily$departure_date))
origins <- levels(d$origin)

flight_matrix <- xtabs(flights ~ departure_date + origin, data = daily)
late_matrix <- xtabs(late ~ departure_date + origin, data = daily)

bootstrap_rates <- function(seed, B = 2000L) {
  set.seed(seed)
  ans <- matrix(NA_real_, nrow = B, ncol = length(origins),
                dimnames = list(NULL, origins))
  for (b in seq_len(B)) {
    idx <- sample.int(length(dates), length(dates), replace = TRUE)
    totals <- colSums(flight_matrix[idx, , drop = FALSE])
    late_totals <- colSums(late_matrix[idx, , drop = FALSE])
    ans[b, ] <- 100 * late_totals / totals
  }
  as.data.frame(ans) |>
    mutate(replicate = seq_len(B)) |>
    tidyr::pivot_longer(all_of(origins), names_to = "origin", values_to = "rate")
}

summarise_boot <- function(boot, seed_label) {
  wide <- boot |>
    select(replicate, origin, rate) |>
    tidyr::pivot_wider(names_from = origin, values_from = rate)
  rates <- boot |>
    group_by(origin) |>
    summarise(estimate_pct = 100 * sum(d$late[d$origin == first(origin)]) /
                sum(d$origin == first(origin)),
              low_pct = quantile(rate, .025), high_pct = quantile(rate, .975),
              .groups = "drop")
  pairs <- tibble::tibble(
    contrast = c("JFK - EWR", "LGA - EWR", "JFK - LGA"),
    estimate_pp = c(
      rates$estimate_pct[rates$origin == "JFK"] - rates$estimate_pct[rates$origin == "EWR"],
      rates$estimate_pct[rates$origin == "LGA"] - rates$estimate_pct[rates$origin == "EWR"],
      rates$estimate_pct[rates$origin == "JFK"] - rates$estimate_pct[rates$origin == "LGA"]),
    low_pp = c(quantile(wide$JFK - wide$EWR, .025),
               quantile(wide$LGA - wide$EWR, .025),
               quantile(wide$JFK - wide$LGA, .025)),
    high_pp = c(quantile(wide$JFK - wide$EWR, .975),
                quantile(wide$LGA - wide$EWR, .975),
                quantile(wide$JFK - wide$LGA, .975))
  )
  list(rates = rates, pairs = pairs)
}

boot_2026 <- bootstrap_rates(2026L)
boot_8675309 <- bootstrap_rates(8675309L)
res1 <- summarise_boot(boot_2026, "seed_2026")
res2 <- summarise_boot(boot_8675309, "seed_8675309")

out_dir <- "reports/tables"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(transform(res1$rates, seed = 2026L, replicates = 2000L),
          file.path(out_dir, "bootstrap_origin_rates.csv"), row.names = FALSE)
write.csv(transform(res1$pairs, seed = 2026L, replicates = 2000L),
          file.path(out_dir, "bootstrap_origin_differences.csv"), row.names = FALSE)
write.csv(transform(res2$rates, seed = 8675309L, replicates = 2000L),
          file.path(out_dir, "bootstrap_origin_rates_seed_check.csv"), row.names = FALSE)
write.csv(transform(res2$pairs, seed = 8675309L, replicates = 2000L),
          file.path(out_dir, "bootstrap_origin_differences_seed_check.csv"), row.names = FALSE)

# Analytic cluster sandwich cross-check for EWR's mean binary outcome.
ewr <- d[d$origin == "EWR", ]
p <- mean(ewr$late)
cluster_score <- tapply(ewr$late - p, ewr$departure_date, sum)
analytic_se <- sqrt(length(cluster_score) / (length(cluster_score) - 1) *
  sum(cluster_score^2)) / nrow(ewr) * 100
analytic <- data.frame(origin = "EWR", estimate_pct = 100 * p,
  low_pct = 100 * p - 1.96 * analytic_se,
  high_pct = 100 * p + 1.96 * analytic_se,
  cluster_robust_se_pp = analytic_se)
write.csv(analytic, file.path(out_dir, "analytic_cluster_rate_crosscheck.csv"), row.names = FALSE)

# Small-data implementation check: aggregate bootstrap versus direct row-level
# bootstrap on 14 dates and 4,000 draws, using the same seed and draw scheme.
small_dates <- dates[seq_len(14)]
small <- d[d$departure_date %in% small_dates & d$origin == "EWR", ]
small_daily <- daily[daily$departure_date %in% small_dates & daily$origin == "EWR", ]
set.seed(77); draws <- replicate(4000, sample(small_dates, length(small_dates), TRUE), simplify = FALSE)
direct <- vapply(draws, function(x) {
  sampled_rows <- unlist(lapply(x, function(day) which(small$departure_date == day)), use.names = FALSE)
  mean(small$late[sampled_rows])
}, numeric(1))
# Aggregated-count implementation uses the exact same sampled date vectors.
small_agg <- vapply(seq_along(draws), function(i) {
  w <- table(factor(draws[[i]], levels = small_dates))
  sum(small_daily$late * as.integer(w[match(small_daily$departure_date, small_dates)])) /
    sum(small_daily$flights * as.integer(w[match(small_daily$departure_date, small_dates)]))
}, numeric(1))
check <- data.frame(method = c("date-aggregated weighted counts", "direct date multiplicities"),
  low_pct = 100 * c(quantile(small_agg, .025), quantile(direct, .025)),
  high_pct = 100 * c(quantile(small_agg, .975), quantile(direct, .975)))
write.csv(check, file.path(out_dir, "bootstrap_small_sample_check.csv"), row.names = FALSE)
cat("Bootstrap complete: 2,000 draws per seed; dates:", length(dates), "\n")
