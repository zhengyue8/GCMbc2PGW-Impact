#!/bin/bash

# pgw4era5_integration_pipeline.sh
# Author: Y.[2025] 
# Description: Automated pipeline to integrate PGW delta files with ERA5 model-level data.
#              PGW Forcing Generation (Model Level Aware).
#              Converts ERA5 GRIB to NetCDF, regrids deltas, and applies PGW forcing.
#              All steps and conventions follow the project technical roadmap.

# =====================================================
# STEP 1: ENVIRONMENT SETUP AND INITIALIZATION
# =====================================================

set -euo pipefail  # Exit on any error, undefined variable, or pipe failure

echo "==========================================="
echo "PGW4ERA5 Integration Pipeline (v3) Started"
echo "$(date)"
echo "==========================================="

# Source configuration
source ./config_pgw.sh

# Activate the pgw4era5 environment using micromamba
echo "STEP 1: Setting up environment..."
eval "$(micromamba shell hook --shell bash)"
micromamba activate ${CONDA_ENV}

# Set LD_LIBRARY_PATH for NetCDF/HDF5 libraries
export LD_LIBRARY_PATH="${MAMBA_ROOT_PREFIX}/envs/${CONDA_ENV}/lib:${LD_LIBRARY_PATH:-}"

# Create necessary directories
echo "Creating working directories..."
mkdir -p "$WORK_DIR"
mkdir -p "$REGRIDDED_DIR"
mkdir -p "$PGW_FINAL_OUTPUT_DIR"

echo "✓ STEP 1 completed: Environment setup successful"
echo ""



# =====================================================
# STEP 2: REGRID DELTAS TO ERA5 GRID 
# =====================================================

echo "STEP 2: Regridding Deltas to ERA5 Grid..."

# Find a template file from the converted ERA5 NetCDF files
TEMPLATE_FILE=$(ls -1 ${ERA5_NETCDF_DIR}/*.nc 2>/dev/null | head -n 1)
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

# Check if key regridded delta files already exist (excluding siconc)
KEY_DELTA_FILES=("ta_delta.nc" "hur_delta.nc" "tas_delta.nc" "hurs_delta.nc" "ua_delta.nc" "va_delta.nc" "zg_delta.nc" "ps_delta.nc" "tos_delta.nc" "ts_delta.nc")
ALL_EXIST=true

for file in "${KEY_DELTA_FILES[@]}"; do
    if [ ! -s "${REGRIDDED_DIR}/${file}" ]; then
        ALL_EXIST=false
        break
    fi
done

if [ "$ALL_EXIST" = true ]; then
    echo "✓ All key regridded delta files already exist, skipping STEP 2"
    echo "✓ STEP 2 completed: Delta regridding already done"
else
    echo "Some regridded delta files missing, proceeding with regridding..."
    
    # Run the regridding step
    echo "Running delta regridding..."
    python ./PGW4ERA5/step_02_preproc_deltas.py regridding --input_dir "$DELTA_INPUT_DIR" --output_dir "$REGRIDDED_DIR" --era5_file_path "$TEMPLATE_FILE" --var_names "ta,hur,ua,va,zg,hurs,tas,ps,tos,ts"

    if [ $? -eq 0 ]; then
        echo "✓ STEP 2 completed: Delta regridding successful"
    else
        echo "✗ STEP 2 failed: Delta regridding failed"
        exit 1
    fi
fi
echo ""

# =====================================================
# STEP 2.5: CREATE MISSING SICONC DELTA FILE
# =====================================================

echo "STEP 2.5: Creating missing siconc delta file..."

# Check if siconc_delta.nc already exists
if [ -f "$REGRIDDED_DIR/siconc_delta.nc" ]; then
    echo "✓ siconc_delta.nc already exists, skipping creation"
else
    echo "Creating siconc_delta.nc with zero values (no sea ice change expected)..."
    python ./create_siconc_delta.py "$REGRIDDED_DIR"
    
    if [ $? -eq 0 ]; then
        echo "✓ STEP 2.5 completed: siconc_delta.nc created successfully"
    else
        echo "✗ STEP 2.5 failed: Failed to create siconc_delta.nc"
        exit 1
    fi
fi
echo ""

# =====================================================
# STEP 3: APPLY DELTAS TO CONVERTED ERA5
# =====================================================

echo "STEP 3: Applying Deltas to Converted ERA5..."

# Fix hurs_delta.nc dimension issue (remove extra lev dimension for surface variable)
echo "Checking and fixing hurs_delta.nc dimensions..."
echo "  DEBUG: REGRIDDED_DIR = $REGRIDDED_DIR"
if [ -f "$REGRIDDED_DIR/hurs_delta.nc" ]; then
    echo "  DEBUG: hurs_delta.nc file exists"
    echo "  DEBUG: Current dimensions:"
    ncdump -h "$REGRIDDED_DIR/hurs_delta.nc" | grep -E "lev =|hurs.*\("
    # Always fix hurs_delta.nc if it has lev dimension (force fix for surface variable)
    echo "  Forcing fix of hurs_delta.nc dimensions (removing lev dimension for surface variable)..."
    cp "$REGRIDDED_DIR/hurs_delta.nc" "$REGRIDDED_DIR/hurs_delta.nc.backup_dim_fix"
    ncwa -a lev "$REGRIDDED_DIR/hurs_delta.nc.backup_dim_fix" "$REGRIDDED_DIR/hurs_delta.nc"
    echo "  ✓ hurs_delta.nc dimensions fixed with ncwa"
    echo "  DEBUG: After fix:"
    ncdump -h "$REGRIDDED_DIR/hurs_delta.nc" | grep "float hurs"
else
    echo "  ✗  hurs_delta.nc not found"
fi

# Check if the step_03 script exists
if [ ! -f "./PGW4ERA5/step_03_apply_to_era.py" ]; then
    echo "ERROR: step_03_apply_to_era.py not found in PGW4ERA5 directory."
    exit 1
fi

# Convert dates from YYYY-MM-DD to YYYYMMDDHH format (single time point: 00:00)
START_DATE_FORMAT=$(echo "$START_DATE" | sed 's/-//g')00
END_DATE_FORMAT=$(echo "$START_DATE" | sed 's/-//g')00  # Same as start for single time point  

# Apply deltas to ERA5 data
python ./PGW4ERA5/step_03_apply_to_era.py --input_dir "$ERA5_NETCDF_DIR" --output_dir "$PGW_FINAL_OUTPUT_DIR" --delta_input_dir "$REGRIDDED_DIR" --first_era_step "$START_DATE_FORMAT" --last_era_step "$END_DATE_FORMAT" --hour_inc_step 3 --ignore_top_pressure_error

if [ $? -eq 0 ]; then
    echo "✓ STEP 3 completed: PGW delta application successful"
else
    echo "✗ STEP 3 failed: PGW delta application failed"
    echo "NOTE: Check error messages above for debugging information."
    exit 1
fi

echo ""

# =====================================================
# STEP 4: PIPELINE COMPLETION SUMMARY
# =====================================================

echo "==========================================="
echo "PGW4ERA5 Integration Pipeline (v4) Completed!"
echo "Completed steps:"
echo "  1. Environment setup"
echo "  2. Delta regridding to ERA5 grid"
echo "  3. PGW delta application to ERA5 data"
echo ""
echo "Output directory: ${PGW_FINAL_OUTPUT_DIR}"
echo "$(date)"
echo "==========================================="
