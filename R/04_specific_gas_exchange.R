# 04_specific_gas_exchange.R
# Calculate specific oxygen uptake and carbon dioxide evolution rates

source("R/00_setup.R")

input_file <- file.path(
  "data", "processed", "dat_growth_biomass.rds"
)

if (!file.exists(input_file)) {
  stop("Run R/02_biomass_processing.R first.")
}

dat_growth <- readRDS(input_file)

dat_growth <- dat_growth %>%
  mutate(
    qO2 = OUR / DCW_smooth,
    qCO2 = CER / DCW_smooth
  )

q_summary <- dat_growth %>%
  group_by(`Source.Name`) %>%
  summarise(
    n_qO2 = sum(!is.na(qO2)),
    mean_qO2 = mean(qO2, na.rm = TRUE),
    median_qO2 = median(qO2, na.rm = TRUE),
    max_qO2 = max(qO2, na.rm = TRUE),

    n_qCO2 = sum(!is.na(qCO2)),
    mean_qCO2 = mean(qCO2, na.rm = TRUE),
    median_qCO2 = median(qCO2, na.rm = TRUE),
    max_qCO2 = max(qCO2, na.rm = TRUE),

    .groups = "drop"
  )

print(q_summary)

saveRDS(
  dat_growth,
  file.path("data", "processed", "dat_growth_gas_exchange.rds")
)

write.csv(
  q_summary,
  file.path("outputs", "specific_gas_exchange_summary.csv"),
  row.names = FALSE
)

dat_growth
