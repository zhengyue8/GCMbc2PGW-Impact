#!/bin/bash

# Configuration file for PGW4ERA5 Integration Pipeline
# Project: GCMbc2PGW-Impact
# PGW Forcing Generation (Model Level Aware)

# Case study configuration
export CASE_NAME="Mangkhut2018"
export START_DATE="2018-09-13"
export END_DATE="2018-09-15"

# Directory paths
export ERA5_RAW_GRIB_DIR="/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/01_data_raw/ERA5_model_level/201809"
export PGW_FINAL_OUTPUT_DIR="/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/03_pgw4era5_integration/output_pgw/${CASE_NAME}"
export DELTA_INPUT_DIR="/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/PGW4ERA5/data"

# Environment configuration
export CONDA_ENV="pgw4era5"

# Working directories (relative to script location)
export WORK_DIR="./work"
export ERA5_CONVERTED_DIR="${WORK_DIR}/era5_ml_netcdf"
export REGRIDDED_DIR="${WORK_DIR}/regridded_deltas"

echo "Configuration loaded for case: ${CASE_NAME}"
echo "Date range: ${START_DATE} to ${END_DATE}" 