# ERA5 Model Level Data Pipeline for PGW

This pipeline was developed to reliably download and prepare ERA5 model-level data for use in Pseudo-Global Warming (PGW) simulations. It automates a complex, multi-step process that is often time-consuming and error-prone.

The goal is to provide a "one-click" solution to get from a desired date to a final, PGW-ready NetCDF file.

## Quick Start

The entire pipeline is driven by the main download script. To run it for a specific date and time (UTC):

```bash
# Set the datetime and run the script
export DATETIME=2017082200
./era5_download.sh
```

This single command will:
1.  Download the required ERA5 Model Level (ML) and Single Level (SL) data.
2.  Automatically submit the post-processing job to SLURM.
3.  Generate the final, PGW-compatible data file in the `OUTPUT_DIR`.
4.  Clean up all intermediate files.

## How It Works

The process is broken into two main stages:

### 1. Download (`era5_download.sh`)
This script fetches all required data from the Copernicus Climate Data Store (CDS):
- **Model-Level Data**: Fetches `t`, `q`, `u`, `v`, `z`, and `lnsp` using the `ERA5-ml_multi.py` script.
- **Single-Level Data**: Fetches surface variables like skin temperature and sea-ice cover using `ERA5-sl_simple.py`.
- **Job Submission**: Upon successful download, it configures and submits the `era5_auto_postprocess.sh` job to the scheduler.

### 2. Post-Processing (`era5_auto_postprocess.sh`)
This script chains together six steps to transform the raw data into a final, analysis-ready file:

1.  **Compute Geopotential**: Calculates geopotential on all 137 model levels. This is a critical step that requires careful handling of surface geopotential (`z`) and log surface pressure (`lnsp`).
2.  **Add Hybrid Coefficients**: Adds the `a/b` hybrid sigma-pressure coefficients necessary for vertical interpolation in many models.
3.  **Format for PGW (Part 1)**: Renames variables and coordinates to match PGW conventions.
4.  **Format for PGW (Part 2)**: Correctly calculates fields like relative humidity (`RELHUM`) and surface geopotential (`FIS`).
5.  **Merge & Finalize**: Combines the processed ML and SL data. It also constructs the 4D soil temperature variable (`T_SO`) from the individual soil layers.
6.  **Verify**: Performs a final check on the output file to ensure all required variables, dimensions, and attributes are present and correct.

## Configuration

You can customize the run by setting environment variables before executing `era5_download.sh`:

-   `DATETIME`: The target date and time in `YYYYMMDDHH` format (e.g., `2017082200`).
-   `RESOLUTION`: The grid resolution, default is `0.25`.
-   `HTTP_PROXY`/`HTTPS_PROXY`: Your proxy settings for web access.
-   `OUTPUT_DIR`: The directory where the data will be saved. Defaults to a `YEAR_MONTH/YEAR_MONTH_DAY` structure.

This refined structure and its automation are the results of significant effort to overcome common challenges in preparing ERA5 data. Hopefully, this saves you a great deal of time.
