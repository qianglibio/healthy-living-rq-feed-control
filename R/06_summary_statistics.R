# 06_summary_statistics.R
# Generate summary statistics for the main comparisons

source("R/00_setup.R")

gas_file <- file.path(
  "data", "processed", "dat_growth_gas_exchange.rds"
)

growth_file <- file.path(
  "data", "processed", "dat_growth_1h.rds"
)

if (!file.exists(gas_file) || !file.exists(growth_file)) {
  stop(
    "Run R/02_biomass_processing.R, R/03_growth_rate.R, and R/04_specific_gas_exchange.R first."
  )
}

dat_growth <- readRDS(gas_file)
dat_growth_1h <- readRDS(growth_file)

# ------------------------------------------------------------
# Growth-rate summary
# ------------------------------------------------------------

growth_rate_summary <- dat_growth_1h %>%
  group_by(`Source.Name`) %>%
  summarise(
    n = sum(is.finite(Growth_rate_1h)),
    mean = mean(Growth_rate_1h, na.rm = TRUE),
    median = median(Growth_rate_1h, na.rm = TRUE),
    SD = sd(Growth_rate_1h, na.rm = TRUE),
    Q1 = quantile(Growth_rate_1h, 0.25, na.rm = TRUE),
    Q3 = quantile(Growth_rate_1h, 0.75, na.rm = TRUE),
    IQR = IQR(Growth_rate_1h, na.rm = TRUE),
    minimum = min(Growth_rate_1h, na.rm = TRUE),
    maximum = max(Growth_rate_1h, na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------
# Specific gas-exchange summary
# ------------------------------------------------------------

gas_exchange_summary <- dat_growth %>%
  group_by(`Source.Name`) %>%
  summarise(
    mean_qO2 = mean(qO2, na.rm = TRUE),
    median_qO2 = median(qO2, na.rm = TRUE),
    max_qO2 = max(qO2, na.rm = TRUE),
    mean_qCO2 = mean(qCO2, na.rm = TRUE),
    median_qCO2 = median(qCO2, na.rm = TRUE),
    max_qCO2 = max(qCO2, na.rm = TRUE),
    .groups = "drop"
  )

print(growth_rate_summary)
print(gas_exchange_summary)

write.csv(
  growth_rate_summary,
  file.path("outputs", "growth_rate_summary.csv"),
  row.names = FALSE
)

write.csv(
  gas_exchange_summary,
  file.path("outputs", "gas_exchange_summary.csv"),
  row.names = FALSE
)
