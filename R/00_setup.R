# 00_setup.R
# Common setup for the Healthy Living RQ feed-control analysis

required_packages <- c(
  "readxl",
  "dplyr",
  "tidyr",
  "ggplot2",
  "zoo"
)

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0) {
  stop(
    "Please install the following packages before running the analysis: ",
    paste(missing_packages, collapse = ", ")
  )
}

library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)
library(zoo)

# Project-relative paths
raw_file <- file.path("data", "raw", "healthy_living_data.xlsx")

# Analysis constants
DCW_conversion_factor <- 1.48
DCW_loess_span <- 0.20
weight_rate_threshold <- 0.5
growth_window_points <- 60
RQ_setpoint <- 2.0

if (!file.exists(raw_file)) {
  stop(
    "Raw data file not found: ", raw_file,
    "\nPlace an approved copy of the workbook in data/raw/."
  )
}
