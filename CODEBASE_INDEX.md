# CODEBASE INDEX

This document provides a structured overview of the codebase for the project `climate-scenario-replayer-pgw4era5-corrected-cmip6`. It is intended to help developers, collaborators, and new users quickly understand the organization, main scripts, and workflow of the project.

---

## Top-Level Structure

| Path                        | Type   | Description                                                                 |
|-----------------------------|--------|-----------------------------------------------------------------------------|
| `README.md`                 | file   | Main project documentation and usage instructions.                          |
| `.gitignore`                | file   | Git ignore rules for version control.                                       |
| `01_data_raw/`              | folder | Raw input data (GCMbc, ERA5, etc.).                                        |
| `02_calculate_deltas/`      | folder | Scripts and workspace for delta (climate signal) calculation.               |
| `03_pgw4era5_integration/`  | folder | Scripts for integrating deltas into ERA5 using PGW4ERA5.                    |
| `04_model_integration/`     | folder | Scripts for further model integration (e.g., COSMO/ICON).                   |
| `PGW4ERA5/`                 | folder | The PGW4ERA5 software package and its documentation.                        |
| `docs/`                     | folder | Additional technical documentation and workflow diagrams.                    |
| `scripts/`                  | folder | Utility scripts (e.g., for data management, batch jobs).                    |
| `.git/`                     | folder | Git version control metadata (hidden).                                      |

---

## Key Folders and Their Contents

### 01_data_raw/
- **Purpose:** Stores all raw input data.
- **Subfolders:**
  - `GCMbc_raw_data/` — Bias-corrected CMIP6 GCM data (historical and scenario).
  - `ERA5/` — ERA5 reanalysis data.

### 02_calculate_deltas/
- **Purpose:** Contains scripts and workspace for calculating climate deltas (SCEN-HIST).
- **Key scripts:**
  - `calculate_deltas.sh` — Main automation script for merging, climatology calculation, and delta computation.
  - `work/` — Intermediate and output NetCDF files (e.g., *_hist_clim.nc, *_scen_clim.nc, *_delta.nc).

### 03_pgw4era5_integration/
- **Purpose:** Scripts for applying calculated deltas to ERA5 data using the PGW4ERA5 methodology.
- **Key scripts:**
  - `run_pgw4era5.sh` (or similar) — Main integration workflow.

### 04_model_integration/
- **Purpose:** Scripts for further integration with regional climate models (e.g., COSMO, ICON).

### PGW4ERA5/
- **Purpose:** The PGW4ERA5 software package for pseudo-global-warming experiments.
- **Key scripts:**
  - `step_02_preproc_deltas.py` — Preprocessing of delta files (e.g., smoothing, regridding).
  - `step_03_apply_to_era.py` — Application of deltas to ERA5 data.
  - `settings.py` — Configuration for variable and file naming conventions.
  - `Documentations/` — In-depth technical documentation and CMOR variable requirements.

### docs/
- **Purpose:** Additional documentation, technical specifications, and workflow diagrams.

### scripts/
- **Purpose:** Utility and helper scripts for data management, job submission, etc.

---

## Main Data Flow & File Types

1. **Raw Data Preparation** (`01_data_raw/`)
2. **Delta Calculation** (`02_calculate_deltas/`)
   - Outputs: `*_hist_clim.nc`, `*_scen_clim.nc`, `*_delta.nc`, `ps_historical.nc`
3. **PGW4ERA5 Integration** (`03_pgw4era5_integration/`, `PGW4ERA5/`)
   - Uses: Delta files and ERA5 data
   - Outputs: Modified ERA5 files for PGW experiments
4. **Model Integration** (`04_model_integration/`)
   - Uses: PGW-modified ERA5 files for regional model runs

---

## Navigation Tips
- Use this file as a quick reference for project structure.
- For detailed usage and workflow, see `README.md`.
- For variable and file naming conventions, see `PGW4ERA5/settings.py`.
- For technical details on delta calculation, see `02_calculate_deltas/calculate_deltas.sh` and `docs/`.

---

*Last updated: 2024-07-06* 