# 03_growth_rate.R
# Calculate total biomass inventory and specific growth rate

source("R/00_setup.R")

input_file <- file.path(
  "data", "processed", "dat_growth_biomass.rds"
)

if (!file.exists(input_file)) {
  stop("Run R/02_biomass_processing.R first.")
}

dat_growth <- readRDS(input_file)

# Data are recorded approximately every minute.
# A 1-hour window therefore corresponds to 60 observations.
dat_growth_1h <- dat_growth %>%
  group_by(`Source.Name`) %>%
  arrange(time_h, .by_group = TRUE) %>%
  mutate(
    Biomass_inventory =
      DCW_smooth * Weight_filtered,

    Biomass_inventory_previous_1h =
      lag(Biomass_inventory, growth_window_points),

    time_previous_1h =
      lag(time_h, growth_window_points),

    Growth_rate_1h =
      ifelse(
        Biomass_inventory > 0 &
          Biomass_inventory_previous_1h > 0 &
          !is.na(Biomass_inventory) &
          !is.na(Biomass_inventory_previous_1h),

        (
          log(Biomass_inventory) -
            log(Biomass_inventory_previous_1h)
        ) /
          (time_h - time_previous_1h),

        NA_real_
      )
  ) %>%
  ungroup()

growth_rate_summary <- dat_growth_1h %>%
  group_by(`Source.Name`) %>%
  summarise(
    n = sum(is.finite(Growth_rate_1h)),
    mean = mean(Growth_rate_1h, na.rm = TRUE),
    median = median(Growth_rate_1h, na.rm = TRUE),
    SD = sd(Growth_rate_1h, na.rm = TRUE),
    minimum = min(Growth_rate_1h, na.rm = TRUE),
    Q1 = quantile(Growth_rate_1h, 0.25, na.rm = TRUE),
    Q3 = quantile(Growth_rate_1h, 0.75, na.rm = TRUE),
    maximum = max(Growth_rate_1h, na.rm = TRUE),
    .groups = "drop"
  )

print(growth_rate_summary)

saveRDS(
  dat_growth_1h,
  file.path("data", "processed", "dat_growth_1h.rds")
)

write.csv(
  growth_rate_summary,
  file.path("outputs", "growth_rate_summary.csv"),
  row.names = FALSE
)

dat_growth_1h
