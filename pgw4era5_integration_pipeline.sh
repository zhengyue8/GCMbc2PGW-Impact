#!/bin/bash

# pgw4era5_integration_pipeline.sh
# Author: Y.[2025] 
# Description: Automated pipeline to integrate PGW delta files with ERA5 model-level data.
#              PGW Forcing Generation (Model Level Aware).
#              Converts ERA5 GRIB to NetCDF, regrids deltas, and applies PGW forcing.
#              All steps and conventions follow the project technical roadmap.

# =============================================================================
# USER CONFIGURATION - Modify only this section
# =============================================================================
# Case study configuration
export CASE_NAME="Hato2017"
export ANALYSIS_TIME="2017082200"  # Format: YYYYMMDDHH (single time point analysis)

# ERA5 Download configuration (optional)
export ENABLE_ERA5_DOWNLOAD="true"  # Set to "true" to enable automatic download
export ERA5_RESOLUTION="0.25"        # Horizontal resolution in degrees

# Cleanup configuration (optional)
export ENABLE_CLEANUP="true"        # Set to "true" to enable automatic cleanup of intermediate files

# Validation configuration (optional)
export ENABLE_VALIDATION="true"     # Set to "true" to enable automatic validation analysis

# Auto-generate derived date formats from ANALYSIS_TIME
export START_DATE=$(echo ${ANALYSIS_TIME} | sed 's/\(....\)\(..\)\(..\).*/\1-\2-\3/')
export END_DATE=${START_DATE}  # Single time point, so start = end

# =============================================================================
# Load project configuration
# =============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if project_config.sh exists, if not, create from template
if [ ! -f "${SCRIPT_DIR}/project_config.sh" ]; then
    echo "ERROR: project_config.sh not found!"
    echo "Please copy the template and configure your paths:"
    echo "  cp project_config.sh.template project_config.sh"
    echo "  Then edit project_config.sh with your actual paths"
    exit 1
fi

# Source the project configuration
source "${SCRIPT_DIR}/project_config.sh"

# Environment configuration
export CONDA_ENV="pgw4era5"
# =============================================================================

# =====================================================
# STEP 0: ERA5 DATA DOWNLOAD (OPTIONAL)
# =====================================================

if [ "${ENABLE_ERA5_DOWNLOAD}" = "true" ]; then
    echo "==========================================="
    echo "STEP 0: ERA5 Data Download"
    echo "==========================================="
    echo "Downloading ERA5 data for: ${ANALYSIS_TIME}"
    echo "Resolution: ${ERA5_RESOLUTION} degrees"
    
    # Navigate to ERA5 download directory
    cd "${PROJECT_ROOT}/01_data_raw/ERA5_model_level"
    
    # Set environment variables for ERA5 download script
    export DATETIME=${ANALYSIS_TIME}
    export RESOLUTION=${ERA5_RESOLUTION}
    export AUTO_POSTPROCESS="true"
    
    # Execute ERA5 download (non-interactive mode)
    echo "Executing ERA5 download script..."
    bash era5_download.sh
    
    if [ $? -eq 0 ]; then
        echo "✓ STEP 0 completed: ERA5 data download successful"
    else
        echo "✗ STEP 0 failed: ERA5 data download error"
        exit 1
    fi
    
    # Return to integration directory
    cd "${PROJECT_ROOT}/03_pgw4era5_integration"
    echo ""
else
    echo "STEP 0: ERA5 download skipped (ENABLE_ERA5_DOWNLOAD=false)"
    echo ""
fi

# =====================================================
# STEP 1: ENVIRONMENT SETUP AND INITIALIZATION
# =====================================================

set -euo pipefail  # Exit on any error, undefined variable, or pipe failure

echo "==========================================="
echo "PGW4ERA5 Integration Pipeline Started"
echo "$(date)"
echo "==========================================="

# Source configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config_pgw.sh"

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
    python "${SCRIPT_DIR}/create_siconc_delta.py" "$REGRIDDED_DIR"
    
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
# NOTE: Since the regridded delta has been processed
# Commented out because hurs_delta.nc does not contain lev dimension
# if [ -f "$REGRIDDED_DIR/hurs_delta.nc" ]; then
#     echo "Fixing hurs_delta.nc dimensions..."
#     cp "$REGRIDDED_DIR/hurs_delta.nc" "$REGRIDDED_DIR/hurs_delta.nc.backup"
#     ncwa -a lev "$REGRIDDED_DIR/hurs_delta.nc.backup" "$REGRIDDED_DIR/hurs_delta.nc"
#     echo "✓ hurs_delta.nc dimensions fixed"
# fi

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
# STEP 4: CLEANUP AND VALIDATION (OPTIONAL)
# =====================================================

# Optional cleanup of intermediate files
if [ "${ENABLE_CLEANUP}" = "true" ]; then
    echo ""
    echo "STEP 4.1: Cleaning up intermediate files..."
    if [ -d "${REGRIDDED_DIR}" ]; then
        CLEANUP_SIZE=$(du -sh "${REGRIDDED_DIR}" 2>/dev/null | cut -f1)
        rm -rf "${REGRIDDED_DIR}" && echo "✓ Cleaned up ${CLEANUP_SIZE} regridded deltas"
    fi
fi

# Optional validation analysis
if [ "${ENABLE_VALIDATION}" = "true" ]; then
    echo ""
    echo "STEP 4.2: Running Validation Analysis..."
    cd "${PROJECT_ROOT}/04_model_validation"
    python3 pgw_validation_analysis.py
    if [ $? -eq 0 ]; then
        echo "✓ Validation analysis completed successfully"
    else
        echo "✗ Validation analysis failed"
        exit 1
    fi
    cd "${PROJECT_ROOT}"
fi

# =====================================================
# PIPELINE COMPLETION SUMMARY
# =====================================================

echo ""
echo "==========================================="
echo "PGW4ERA5 Integration Pipeline Completed!"
echo "==========================================="
echo "Configuration:"
echo "  Case: ${CASE_NAME}"
echo "  Time: ${ANALYSIS_TIME}"
echo "  Date: ${START_DATE}"
echo ""
echo "Completed steps:"
if [ "${ENABLE_ERA5_DOWNLOAD}" = "true" ]; then
    echo "  0. ERA5 data download"
fi
echo "  1. Environment setup"
echo "  2. Delta regridding to ERA5 grid"
echo "  3. PGW delta application to ERA5 data"
if [ "${ENABLE_CLEANUP}" = "true" ]; then
    echo "  4.1. Cleanup of intermediate files"
fi
if [ "${ENABLE_VALIDATION}" = "true" ]; then
    echo "  4.2. Validation analysis"
fi
echo ""
echo "Output files:"
echo "  PGW output: ${PGW_FINAL_OUTPUT_DIR}"
if [ "${ENABLE_VALIDATION}" = "true" ]; then
    echo "  Validation results: ${PROJECT_ROOT}/04_model_validation/${ANALYSIS_TIME}"
fi
echo ""
echo "Completed at: $(date)"
echo "==========================================="

