# 02_biomass_processing.R
# Convert capacitance to DCW, smooth the signal and process culture weight

source("R/00_setup.R")

prepared_file <- file.path(
  "data", "processed", "dat_growth_prepared.rds"
)

if (!file.exists(prepared_file)) {
  stop("Run R/01_import_prepare.R first.")
}

dat_growth <- readRDS(prepared_file)

# Convert capacitance to dry-cell-weight concentration
dat_growth <- dat_growth %>%
  mutate(
    DCW_cap = Capacitance * DCW_conversion_factor
  )

# LOESS smoothing of capacitance-derived DCW
dat_growth <- dat_growth %>%
  group_by(`Source.Name`) %>%
  mutate(
    DCW_smooth = predict(
      loess(
        DCW_cap ~ time_h,
        span = DCW_loess_span,
        degree = 2,
        na.action = na.exclude
      ),
      newdata = data.frame(time_h = time_h)
    )
  ) %>%
  ungroup()

# Identify transient balance disturbances
dat_growth <- dat_growth %>%
  group_by(`Source.Name`) %>%
  mutate(
    weight_change = Weight - lag(Weight),
    time_change = time_h - lag(time_h),
    weight_rate = weight_change / time_change
  ) %>%
  ungroup()

# Filter transient weight disturbances.
# Values identified as disturbances are retained as NA, matching the
# current analysis workflow.
dat_growth <- dat_growth %>%
  mutate(
    Weight_filtered = if_else(
      abs(weight_rate) > weight_rate_threshold,
      NA_real_,
      Weight
    )
  )

saveRDS(
  dat_growth,
  file.path("data", "processed", "dat_growth_biomass.rds")
)

dat_growth
