#!/bin/bash

# Configuration file for PGW4ERA5 Integration Pipeline
# Project: GCMbc2PGW-Impact
# PGW Forcing Generation (Model Level Aware)

# Case study configuration
export CASE_NAME="Mangkhut2018"
export START_DATE="2018-09-13"
export END_DATE="2018-09-13"

# Base project directory
export PROJECT_ROOT="/HOME/zhengyue/EM_data/GCMbc2PGW-Impact"

# Directory paths
export ERA5_RAW_GRIB_DIR="${PROJECT_ROOT}/01_data_raw/ERA5_model_level/201809"
export PGW_FINAL_OUTPUT_DIR="${PROJECT_ROOT}/03_pgw4era5_integration/output_pgw/${CASE_NAME}"
export DELTA_INPUT_DIR="${PROJECT_ROOT}/02_calculate_deltas/deltas_raw"

# Environment configuration
export CONDA_ENV="pgw4era5"

# Working directories (relative to script location)
export WORK_DIR="./work"
export ERA5_NETCDF_DIR="${PROJECT_ROOT}/01_data_raw/ERA5_model_level/201809/20180913"
export ERA5_SURFACE_GRIB_DIR="${PROJECT_ROOT}/01_data_raw/ERA5/201809"
export ERA5_SURFACE_CONVERTED_DIR="${WORK_DIR}/era5_sl_netcdf"
export REGRIDDED_DIR="${WORK_DIR}/regridded_deltas"

echo "Configuration loaded for case: ${CASE_NAME}"
echo "Date range: ${START_DATE} to ${END_DATE}" 