#!/bin/bash

# pgw4era5_integration_pipeline.sh
# Author: Y.[2025] 
# Description: Automated pipeline to integrate PGW delta files with ERA5 model-level data.
#              PGW Forcing Generation (Model Level Aware).
#              Converts ERA5 GRIB to NetCDF, regrids deltas, and applies PGW forcing.
#              All steps and conventions follow the project technical roadmap.

# =====================================================
# 0. ENVIRONMENT SETUP AND INITIALIZATION
# =====================================================

set -euo pipefail  # Exit on any error, undefined variable, or pipe failure

echo "=========================================="
echo "PGW4ERA5 Integration Pipeline (v2) Started"
echo "$(date)"
echo "=========================================="

# Source configuration
source ./config_pgw.sh

# Activate the pgw4era5 environment using micromamba
echo "Activating pgw4era5 environment..."
eval "$(micromamba shell hook --shell bash)"
micromamba activate ${CONDA_ENV}

# Set LD_LIBRARY_PATH for NetCDF/HDF5 libraries
export LD_LIBRARY_PATH="${MAMBA_ROOT_PREFIX}/envs/${CONDA_ENV}/lib:${LD_LIBRARY_PATH:-}"

# Create necessary directories
echo "Creating working directories..."
mkdir -p "$WORK_DIR"
mkdir -p "$ERA5_CONVERTED_DIR" 
mkdir -p "$REGRIDDED_DIR"
mkdir -p "$PGW_FINAL_OUTPUT_DIR"

echo "Environment setup completed successfully."
echo ""

# =====================================================
# 3.2.2. CONVERT ERA5 GRIB TO MODEL-LEVEL NETCDF
# =====================================================

echo "--- Step 3.2.2: Converting ERA5 GRIB to NetCDF (preserving model levels) ---"

if [ ! -d "$ERA5_RAW_GRIB_DIR" ]; then
    echo "ERROR: ERA5 GRIB directory not found: $ERA5_RAW_GRIB_DIR"
    exit 1
fi

GRIB_FILES=$(find "$ERA5_RAW_GRIB_DIR" -name "*.grib" | wc -l)
if [ "$GRIB_FILES" -eq 0 ]; then
    echo "ERROR: No GRIB files found in $ERA5_RAW_GRIB_DIR"
    exit 1
fi

echo "Found $GRIB_FILES GRIB files to convert..."

# Convert each GRIB file to NetCDF while preserving model levels
find "$ERA5_RAW_GRIB_DIR" -name "*.grib" | while read IN_GRIB_FILE; do
    BASENAME=$(basename "$IN_GRIB_FILE" .grib)
    OUT_NC_FILE="${ERA5_CONVERTED_DIR}/${BASENAME}.nc"
    
    echo "  - Converting $BASENAME.grib to NetCDF..."
    # The '-f nc4' flag tells cdo to convert the format.
    # The 'copy' operator simply copies all data and metadata,
    # preserving the model level structure and ak/bk coefficients.
    cdo -f nc4 -s copy "$IN_GRIB_FILE" "$OUT_NC_FILE"
    
    if [ $? -eq 0 ]; then
        echo "    ✓ Successfully converted: $OUT_NC_FILE"
    else
        echo "    ✗ Failed to convert: $IN_GRIB_FILE"
        exit 1
    fi
done

echo "GRIB to NetCDF conversion completed successfully."
echo ""

# =====================================================
# 3.2.3. REGRID DELTAS TO ERA5 GRID 
# =====================================================

echo "--- Step 3.2.3: Regridding Deltas to ERA5 Grid ---"

# Find a template file from the converted ERA5 NetCDF files
TEMPLATE_FILE=$(ls -1 ${ERA5_CONVERTED_DIR}/*.nc 2>/dev/null | head -n 1)
if [ -z "$TEMPLATE_FILE" ]; then
    echo "ERROR: No converted ERA5 NetCDF files found to use as a grid template."
    exit 1
fi

echo "Using grid template: $(basename $TEMPLATE_FILE)"

# Check if PGW4ERA5 directory exists
if [ ! -d "./PGW4ERA5" ]; then
    echo "ERROR: PGW4ERA5 directory not found. Please ensure it's available in the current directory."
    exit 1
fi

# Run the regridding step
echo "Running delta regridding..."
python ./PGW4ERA5/step_02_preproc_deltas.py regridding \
    --in_dir "$DELTA_INPUT_DIR" \
    --out_dir "$REGRIDDED_DIR" \
    --grid_file "$TEMPLATE_FILE"

if [ $? -eq 0 ]; then
    echo "✓ Delta regridding completed successfully."
else
    echo "✗ Delta regridding failed."
    exit 1
fi
echo ""

# =====================================================
# 3.2.4. APPLY DELTAS TO CONVERTED ERA5
# =====================================================

echo "--- Step 3.2.4: Applying Deltas to Converted ERA5 ---"

# Note: Command line arguments verified from step_03_apply_to_era.py --help
echo "Running PGW delta application..."

# Check if the step_03 script exists
if [ ! -f "./PGW4ERA5/step_03_apply_to_era.py" ]; then
    echo "ERROR: step_03_apply_to_era.py not found in PGW4ERA5 directory."
    exit 1
fi

# Convert dates from YYYY-MM-DD to YYYYMMDDHH format (using 00 for hour)
START_DATE_FORMAT=$(echo "$START_DATE" | sed 's/-//g')00
END_DATE_FORMAT=$(echo "$END_DATE" | sed 's/-//g')21  # End at 21:00 to cover full day

# Apply deltas to ERA5 data
python ./PGW4ERA5/step_03_apply_to_era.py \
    --input_dir "$ERA5_CONVERTED_DIR" \
    --output_dir "$PGW_FINAL_OUTPUT_DIR" \
    --delta_input_dir "$REGRIDDED_DIR" \
    --first_era_step "$START_DATE_FORMAT" \
    --last_era_step "$END_DATE_FORMAT" \
    --hour_inc_step 3

if [ $? -eq 0 ]; then
    echo "✓ PGW delta application completed successfully."
else
    echo "✗ PGW delta application failed."
    echo "NOTE: Check error messages above for debugging information."
    exit 1
fi

echo ""

# =====================================================
# PIPELINE COMPLETION SUMMARY
# =====================================================

echo "=========================================="
echo "PGW4ERA5 Integration Pipeline (v2) Completed Successfully!"
echo "Output directory: $PGW_FINAL_OUTPUT_DIR"
echo "$(date)"
echo "==========================================" 