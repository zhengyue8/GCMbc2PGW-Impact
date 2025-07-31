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

1.  **Download (`era5_download.sh`)**:
    *   Fetches multi-level variables (`t`, `q`, `u`, `v`) and surface variables (`z`, `lnsp`) using `ERA5-ml_multi.py`.
    *   Fetches single-level variables (e.g., skin temperature, sea-ice cover) using `ERA5-sl_simple.py`.
    *   If downloads are successful, it configures and submits the post-processing script to the job scheduler.

2.  **Post-Processing (`era5_auto_postprocess.sh`)**:
    This script chains together six steps to transform the raw data:
    *   **Step 1: Compute Geopotential**: Calculates geopotential on all 137 model levels. This is a critical step that requires careful handling of surface geopotential (`z`) and log surface pressure (`lnsp`).
    *   **Step 2: Add Hybrid Coefficients**: Adds the `a/b` hybrid sigma-pressure coefficients necessary for vertical interpolation in many models.
    *   **Step 3 & 4: Format for PGW**: Renames variables, adjusts dimensions, and correctly calculates fields like relative humidity (`RELHUM`) and surface geopotential (`FIS`) to match PGW requirements.
    *   **Step 5: Merge**: Combines the processed ML and SL data into a single file. It also constructs the 4D soil temperature variable (`T_SO`) from individual layers.
    *   **Step 6: Verify**: Performs a final check on the output file to ensure all required variables and dimensions are present.

## Configuration

You can customize the run by setting environment variables before executing `era5_download.sh`:

-   `DATETIME`: The target date and time in `YYYYMMDDHH` format (e.g., `2017082200`).
-   `RESOLUTION`: The grid resolution, default is `0.25`.
-   `HTTP_PROXY`/`HTTPS_PROXY`: Your proxy settings for web access.
-   `OUTPUT_DIR`: The directory where the data will be saved. Defaults to a `YEAR_MONTH/YEAR_MONTH_DAY` structure.

This refined structure and its automation are the results of significant effort to overcome common challenges in preparing ERA5 data. Hopefully, this saves you a great deal of time.
