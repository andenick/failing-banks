# FailingBanks R Replication Package (v11.1)

**An R replication of Correia, Luck & Verner (2025), "Failing Banks," *Quarterly Journal of Economics*.**

This package re-implements the published Stata analysis in R. Against the
Stata `qje-repkit` log baseline, it reproduces the reported sample sizes
exactly and matches the reported AUC values to four decimal places on the
checks listed below. This is a focused validation set, not a proof that every
result over the full 161-year analysis is reproduced bit-for-bit.

---

## Validation summary

### Sample sizes (vs. Stata baseline)

| Dataset | Stata baseline | R replication | Status |
|---------|----------------|----------------|--------|
| Historical dataset | 337,426 obs | 337,426 obs | Match |
| Modern dataset | 2,528,198 obs | 2,528,198 obs | Match |
| Combined panel | 2,865,624 obs | 2,865,624 obs | Match |
| Receivership sample | 2,961 obs | 2,961 obs | Match |
| Regression sample | 964,053 obs | 964,053 obs | Match |

### AUC values, historical period 1863–1934 (matched to 4 dp)

| Model | In-sample | Out-of-sample |
|-------|-----------|---------------|
| Model 1 | 0.6834 | 0.7738 |
| Model 2 | 0.8038 | 0.8268 |
| Model 3 | 0.8229 | 0.8461 |
| Model 4 | 0.8642 | 0.8509 |

Full detail and the execution logs behind these numbers are in
`PERFECT_AUC_MATCHES_EVIDENCE.md`, `SAMPLE_SIZE_VERIFICATION.md`, and
`validation/script_execution_logs/`.

---

## Package contents

### Analysis code (`code/`)
```
code/
├── 00_setup.R                      # Environment setup and configuration
├── 00_master.R                     # Master execution script (run this)
├── 01_import_GDP.R                 # GDP data import
├── 02_import_GFD_CPI.R             # CPI data import
├── 03_import_GFD_Yields.R          # Bond yields import
├── 04_create-historical-dataset.R  # Historical bank data
├── 05_create-modern-dataset.R      # Modern bank data
├── 06_create-outflows-receivership-data.R  # Receivership analysis
├── 07_combine-historical-modern-datasets-panel.R  # Combined panel
├── 08_data_for_coefplots.R         # Coefficient plot data
├── 21_descriptives_failures_time_series.R  # Time series analysis
├── 22_descriptives_table.R         # Summary statistics
├── 31_coefplots_combined.R         # Coefficient visualization
├── 51_auc.R                        # AUC validation
└── [additional analysis scripts]
```

### Validation evidence (repo root + `validation/`)
```
COMPREHENSIVE_VALIDATION_REPORT.md     # Validation summary (repo root)
FINAL_TEST_RESULTS.md                  # Execution test results (repo root)
validation/
├── PERFECT_AUC_MATCHES_EVIDENCE.md     # AUC comparison detail
├── SAMPLE_SIZE_VERIFICATION.md         # Sample-size comparison detail
└── script_execution_logs/             # Per-script execution logs
```

### Outputs (`outputs/`)
```
outputs/
├── figures/   # ROC curves, coefficient plots, time series (PDF/PNG)
└── tables/    # Regression and summary tables (CSV, LaTeX)
```

### Documentation (`documentation/`)
```
documentation/
└── INSTALLATION_GUIDE.md           # Step-by-step setup
```

---

## Quick start

### Prerequisites
- **R ≥ 4.0.0** (tested with R 4.4.1)
- **Required packages**: installed automatically by the setup script
- **Source data**: obtain separately from the original Stata replication kit (see below)

### Run

1. Open `FailingBanks_v11.1.Rproj` in RStudio (this sets the working directory).
2. Run the master script:
   ```r
   source("code/00_master.R")
   ```

**Expected runtime**: ~45–60 minutes. **Expected outputs**: 100+ files (figures, tables, datasets).

### Run individual scripts (for testing)
```r
source("code/00_setup.R")       # Setup environment
source("code/01_import_GDP.R")  # An individual data-import step
source("code/51_auc.R")         # AUC validation
```

---

## Setup

Everything below runs from the folder you cloned.

1. Install the R packages: `Rscript -e "install.packages(c('tidyverse','haven','fixest','lubridate','scales','readxl','here','pROC','sandwich','lmtest'))"`
2. Copy `.env.example` to `.env` and set each variable. `DATA_ROOT` is the folder that holds the
   source data obtained from the original replication kit; `OUTPUT_ROOT` is where results are
   written. Both may be relative to the repository root.
3. Check the setup: `python scripts/check_setup.py` prints `OK` or `MISSING <name>: <how to fix>`
   for each item and exits 1 if a required one is missing.
4. First run: `Rscript code/00_master.R`.

Paths are resolved in one module, `code/paths.R`: command-line value, then environment variable,
then `.env`, then `portable_paths.toml`, then a default inside the repository.

---

## Research overview

This package implements the econometric analysis from "Failing Banks," which
studies bank-failure prediction across U.S. banking history (1863–2024).

### Methods
- **Driscoll–Kraay standard errors** for panel inference
- **Rolling out-of-sample** prediction
- **ROC / AUC** analysis
- **Event studies** around bank-failure windows

---

## Technical details

- **Language**: R (≥ 4.0.0)
- **Key dependencies**: tidyverse, haven, fixest, pROC, data.table
- **Memory**: 4 GB minimum (8 GB+ recommended for the large datasets)
- **Storage**: ~1 GB for the package (excluding source data)

### Data requirements
Source data files must be obtained separately, per the original research data
requirements:
- **Historical bank data**: FDIC and archival sources
- **Modern banking data**: Call reports and regulatory filings
- **Macroeconomic data**: GDP, CPI, bond yields
- **Failure events**: receivership and closure data

---

## Citation

```bibtex
@article{correia2025failing,
  title={Failing Banks},
  author={Correia, Sergio and Luck, Stephan and Verner, Emil},
  journal={Quarterly Journal of Economics},
  volume={140},
  number={4},
  pages={2141--2198},
  year={2025},
  publisher={Oxford University Press}
}
```

---

## License

MIT License — see the `LICENSE` file.

---

## Version history

- **v11.1** (November 2025): validation against the Stata baseline (sample sizes + AUC checks above)
- **Earlier versions**: progressive development and validation
