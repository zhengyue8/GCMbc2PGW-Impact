#!/bin/bash

# Configuration file for PGW4ERA5 Integration Pipeline
# Project: GCMbc2PGW-Impact
# PGW Forcing Generation (Model Level Aware)
# 
# NOTE: This file now reads main parameters from environment variables
#       set by the pipeline script. Direct modification is no longer needed.

# Read main parameters from environment (set by pipeline script)
# If not set, use default values for backward compatibility
export CASE_NAME="${CASE_NAME:-Mangkhut2018}"
export START_DATE="${START_DATE:-2018-09-13}"
export END_DATE="${END_DATE:-2018-09-13}"
export CONDA_ENV="${CONDA_ENV:-pgw4era5}"

# Load project configuration if not already loaded
if [ -z "${PROJECT_ROOT:-}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
    
    # Check if project_config.sh exists
    if [ -f "${PROJECT_ROOT}/project_config.sh" ]; then
        source "${PROJECT_ROOT}/project_config.sh"
    else
        echo "WARNING: project_config.sh not found, using default PROJECT_ROOT"
        export PROJECT_ROOT="/path/to/your/GCMbc2PGW-Impact"
    fi
fi

# Auto-generate date-related paths from START_DATE
START_YEAR_MONTH=$(echo ${START_DATE} | sed 's/-//g' | cut -c1-6)
START_DATE_COMPACT=$(echo ${START_DATE} | sed 's/-//g')

# Directory paths (auto-generated based on dates)
export ERA5_RAW_GRIB_DIR="${PROJECT_ROOT}/01_data_raw/ERA5_model_level/${START_YEAR_MONTH}"
export PGW_FINAL_OUTPUT_DIR="${PROJECT_ROOT}/03_pgw4era5_integration/output_pgw/${CASE_NAME}"
export DELTA_INPUT_DIR="${PROJECT_ROOT}/02_calculate_deltas/deltas_raw/${START_YEAR_MONTH}/${START_DATE_COMPACT}"

# Working directories (auto-generated based on dates)
export WORK_DIR="./work"
export ERA5_NETCDF_DIR="${PROJECT_ROOT}/01_data_raw/ERA5_model_level/${START_YEAR_MONTH}/${START_DATE_COMPACT}"
export ERA5_SURFACE_GRIB_DIR="${PROJECT_ROOT}/01_data_raw/ERA5/${START_YEAR_MONTH}"
export ERA5_SURFACE_CONVERTED_DIR="${WORK_DIR}/era5_sl_netcdf"
export REGRIDDED_DIR="${WORK_DIR}/regridded_deltas"

echo "Configuration loaded for case: ${CASE_NAME}"
echo "Date range: ${START_DATE} to ${END_DATE}"
echo "Auto-generated paths based on start date: ${START_DATE}" 