# RQ-Based Adaptive Feed Control in *Saccharomyces cerevisiae*

R scripts and supporting analysis files for the study of respiratory-quotient (RQ)-based adaptive feeding in fed-batch fermentation of *Saccharomyces cerevisiae*.

## Overview

This repository contains the R workflow used to process and analyse online fermentation data from the Healthy Living project. The analysis compares a predefined exponential feeding profile with an RQ-adaptive feeding strategy and examines:

- biomass formation;
- growth-rate behaviour;
- specific oxygen uptake rate (qO2);
- specific carbon dioxide evolution rate (qCO2);
- process variables including RQ, feed rate and off-gas measurements.

The current analysis dataset contains two experimental runs:

| Run | Feeding strategy |
|---|---|
| Run 05.01 | Fixed profile feed |
| Run 05.02 | Adaptive profile feed |

The adaptive controller applies a feed scaling factor, alpha (α), to the predefined feed profile. When RQ exceeds the setpoint of 2.0, α is reduced by 20%; otherwise α is unchanged.

## Analysis workflow

The analysis is divided into numbered scripts:

1. `01_import_prepare.R` — imports the experimental workbook, identifies the two runs and prepares common variables.
2. `02_biomass_processing.R` — converts capacitance to DCW, applies LOESS smoothing and processes culture weight.
3. `03_growth_rate.R` — calculates total biomass inventory and specific growth rate using a 1-hour moving window.
4. `04_specific_gas_exchange.R` — calculates qO2 and qCO2 from OUR, CER and smoothed DCW.
5. `05_figures.R` — generates the main analysis figures.
6. `06_summary_statistics.R` — produces summary statistics used for interpretation and reporting.

`00_setup.R` contains common package loading, paths and analysis constants.

## Key analysis settings

The cleaned scripts preserve the analysis settings used in the current analysis:

- Capacitance-to-DCW conversion factor: `1.48`
- LOESS span: `0.20`
- Weight disturbance threshold: `0.5 kg h-1`
- Growth-rate window: `1 h`
- Data acquisition interval: approximately 1 min
- RQ setpoint: `2.0`

Specific gas-exchange rates are calculated as:

- qO2 = OUR / DCW_smooth
- qCO2 = CER / DCW_smooth

Total biomass inventory is calculated as:

`DCW_smooth × Weight_filtered`

## Data availability

An approved reduced dataset is included in `data/raw/` as:

`healthy_living_data.xlsx`

The workbook contains only the variables required to reproduce the analysis presented in this repository. The full experimental dataset, including additional process and project-specific variables, is not included.

The analysis scripts expect the approved workbook to be named:

`healthy_living_data.xlsx`

Do not commit:

- the full internal experimental dataset;
- customer data;
- confidential project information;
- proprietary instrument/control-system configuration;
- unpublished results that are not approved for release.

The `.gitignore` file is configured to help prevent accidental commitment of other raw and processed data.

## Reproducibility

After placing an approved copy of the raw workbook in `data/raw/`:

```r
source("R/01_import_prepare.R")
source("R/02_biomass_processing.R")
source("R/03_growth_rate.R")
source("R/04_specific_gas_exchange.R")
source("R/05_figures.R")
source("R/06_summary_statistics.R")
```

The scripts use project-relative paths and do not require a machine-specific `setwd()` command.

## Publication and versioning

This repository is intended to support transparent analysis and version control associated with the corresponding scientific work.

Before making the repository public:

1. confirm that the data can be shared;
2. confirm ownership/permission for release of the analysis code;
3. remove any confidential or proprietary material;
4. add an appropriate software licence;
5. consider archiving the final release through Zenodo and linking the resulting DOI to the GitHub repository.

## Licence

No open-source licence is currently granted. A licence should be added after ownership and publication permissions have been confirmed.

## Author

**Dr Qiang Li, CEng**

Industrial biotechnology | Microbial fermentation | Bioprocess development | Process analytical technology | Data analytics
