# 01_import_prepare.R
# Import the experimental workbook and prepare common variables

source("R/00_setup.R")

dat <- read_excel(raw_file)

# Identify the two runs
dat$`Source.Name` <- as.character(dat$`Source.Name`)

dat$`Source.Name` <- recode(
  dat$`Source.Name`,
  "Healthy living Run 05.01.csv" = "Fixed profile feed",
  "Healthy living Run 05.02.csv" = "Adaptive profile feed"
)

dat$`Source.Name` <- factor(
  dat$`Source.Name`,
  levels = c(
    "Fixed profile feed",
    "Adaptive profile feed"
  )
)

# Simplify variables used in the analysis
dat <- dat %>%
  rename(
    RQ = `GasUptakeRatesApplikon1L.RQ, -`,
    OUR = `GasUptakeRatesApplikon1L.OUR, mmol/lh`,
    CER = `GasUptakeRatesApplikon1L.CER, mmol/lh`,
    Ethanol = `PrimaMS.Ethanol, -`,
    Capacitance = `Capacitance, pF/cm`,
    Weight = `Weight, kg`
  )

# Keep the fed-batch phase used for the main analysis
dat_growth <- dat %>%
  filter(Phase == "Fed-batch") %>%
  arrange(`Source.Name`, `Phase Time, sec`) %>%
  group_by(`Source.Name`) %>%
  mutate(
    time_h = `Phase Time, sec` / 3600
  ) %>%
  ungroup()

# Save prepared data locally.
# This file is ignored by Git by default.
saveRDS(
  dat_growth,
  file.path("data", "processed", "dat_growth_prepared.rds")
)

dat_growth
