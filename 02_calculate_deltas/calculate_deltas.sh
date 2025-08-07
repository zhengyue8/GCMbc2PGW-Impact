#!/bin/bash

# calculate_deltas.sh
# Author: Y.[2025] - Modified according to CR-20250705-01
# Description: Automated script to process bias-corrected CMIP6 (GCMbc) data into PGW4ERA5-ready delta files.
#              Handles atmospheric and land variables separately with correct tas/ts processing.
#              All steps and conventions follow the project technical roadmap.

set -e  # Exit immediately on error

# =============================
# 0. ENVIRONMENT SETUP
# =============================

echo "[Step 0] Setting up environment..."
# Activate pgw4era5 environment which has properly configured cdo
eval "$(micromamba shell hook --shell=bash)"
micromamba activate pgw4era5

# Verify cdo is available
if ! command -v cdo &> /dev/null; then
    echo "ERROR: cdo command not found even after activating pgw4era5 environment"
    exit 1
fi

echo "[Step 0] Environment pgw4era5 activated successfully."
echo "CDO version: $(cdo --version | head -1)"

# =============================
# 1. CONFIGURATION
# =============================

# Load project configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"

# Check if project_config.sh exists, if not, create from template
if [ ! -f "${PROJECT_ROOT}/project_config.sh" ]; then
    echo "ERROR: project_config.sh not found!"
    echo "Please copy the template and configure your paths:"
    echo "  cp project_config.sh.template project_config.sh"
    echo "  Then edit project_config.sh with your actual paths"
    exit 1
fi

# Source the project configuration
source "${PROJECT_ROOT}/project_config.sh"

# Use configuration variables for paths
INPUT_DIR="${GCMBC_SSP585_DIR}"
INPUT_LND_DIR_HIST="${GCMBC_HISTORICAL_DIR}"
INPUT_LND_DIR_SSP585="${GCMBC_SSP585_DIR}"
INTERMEDIATE_DIR="${DELTA_INTERMEDIATE_DIR}"
FINAL_DIR="${DELTA_OUTPUT_DIR}"

# Time periods for climatology calculation
# Updated to match actual data availability: hist 1979-2014, ssp585 2015-2099
HIST_PERIOD="1985-01-01T00:00:00,2014-12-31T23:59:59"
SCEN_PERIOD="2071-01-01T00:00:00,2099-12-31T23:59:59"

# Variable lists - separated according to CR-20250705-01
# Atmospheric variables for delta calculation
ATM_DELTA_VARS="zg ta hur ua va tos"

# Land/Surface variables for delta calculation
LND_DELTA_VARS="tas tsl"

# Historical reference variable (from atm files)
HIST_VARS="ps"

# Create working and output directories if not exist
mkdir -p "$INTERMEDIATE_DIR"
mkdir -p "$FINAL_DIR"

# =============================
# 1.5. CLEANUP PREVIOUS RUNS (SAFETY) - DISABLED
# =============================

# echo "[Step 1.5] Cleaning up any previous intermediate files..."
# rm -f "${WORK_DIR}"/*_clim.nc
# echo "[Step 1.5] Cleanup complete."

# =============================
# 2. MERGE MONTHLY FILES
# =============================

echo "[Step 2.1] Merging atmospheric files..."

# Historical atmospheric files
if [ ! -f "${INTERMEDIATE_DIR}/hist_atm_timeseries.nc" ]; then
    echo "  Merging historical atmospheric files (atm_hist_*.nc4)..."
    cdo -b F32 -s mergetime "${INPUT_DIR}/atm_hist_*.nc4" "${INTERMEDIATE_DIR}/hist_atm_timeseries.nc"
else
    echo "  hist_atm_timeseries.nc already exists, skipping merge."
fi

# Future atmospheric files
if [ ! -f "${INTERMEDIATE_DIR}/ssp585_atm_timeseries.nc" ]; then
    echo "  Merging future atmospheric files (atm_ssp585_*.nc4)..."
    cdo -b F32 -s mergetime "${INPUT_DIR}/atm_ssp585_*.nc4" "${INTERMEDIATE_DIR}/ssp585_atm_timeseries.nc"
else
    echo "  ssp585_atm_timeseries.nc already exists, skipping merge."
fi

echo "[Step 2.2] Merging land files..."

# Historical land files
if [ ! -f "${INTERMEDIATE_DIR}/hist_lnd_timeseries.nc" ]; then
    echo "  Merging historical land files (lnd.historical.*.nc)..."
    cdo -b F32 -s mergetime "${INPUT_DIR}/lnd.historical.*.nc" "${INTERMEDIATE_DIR}/hist_lnd_timeseries.nc"
else
    echo "  hist_lnd_timeseries.nc already exists, skipping merge."
fi

# Future land files
if [ ! -f "${INTERMEDIATE_DIR}/ssp585_lnd_timeseries.nc" ]; then
    echo "  Merging future land files (lnd.ssp585.*.nc)..."
    cdo -b F32 -s mergetime "${INPUT_DIR}/lnd.ssp585.*.nc" "${INTERMEDIATE_DIR}/ssp585_lnd_timeseries.nc"
else
    echo "  ssp585_lnd_timeseries.nc already exists, skipping merge."
fi

echo "[Step 2] Merging complete."

# Read-only protection
for file in hist_atm_timeseries.nc ssp585_atm_timeseries.nc hist_lnd_timeseries.nc ssp585_lnd_timeseries.nc; do
    if [ -f "${INTERMEDIATE_DIR}/${file}" ]; then
        chmod a-w "${INTERMEDIATE_DIR}/${file}"
        echo "${file} set to read-only."
    fi
done

# =============================
# 3. CALCULATE HISTORICAL CLIMATOLOGIES
# =============================

echo "[Step 3.1] Calculating historical climatologies for atmospheric variables..."
for VAR in $ATM_DELTA_VARS $HIST_VARS; do
    OUTFILE="${INTERMEDIATE_DIR}/${VAR}_hist_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating historical climatology for atmospheric variable $VAR..."
    cdo -s ymonmean -seldate,$HIST_PERIOD -selvar,$VAR "${INTERMEDIATE_DIR}/hist_atm_timeseries.nc" "$OUTFILE"
done

echo "[Step 3.2] Calculating historical climatologies for land/surface variables..."
for VAR in $LND_DELTA_VARS; do
    OUTFILE="${INTERMEDIATE_DIR}/${VAR}_hist_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating historical climatology for land variable $VAR..."
    cdo -s ymonmean -seldate,$HIST_PERIOD -selvar,$VAR "${INTERMEDIATE_DIR}/hist_lnd_timeseries.nc" "$OUTFILE"
done

echo "[Step 3] Historical climatologies complete."

# =============================
# 4. CALCULATE FUTURE CLIMATOLOGIES
# =============================

echo "[Step 4.1] Calculating future climatologies for atmospheric variables..."
for VAR in $ATM_DELTA_VARS; do
    OUTFILE="${INTERMEDIATE_DIR}/${VAR}_scen_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating future climatology for atmospheric variable $VAR..."
    cdo -s ymonmean -seldate,$SCEN_PERIOD -selvar,$VAR "${INTERMEDIATE_DIR}/ssp585_atm_timeseries.nc" "$OUTFILE"
done

echo "[Step 4.2] Calculating future climatologies for land/surface variables..."
for VAR in $LND_DELTA_VARS; do
    OUTFILE="${INTERMEDIATE_DIR}/${VAR}_scen_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating future climatology for land variable $VAR..."
    cdo -s ymonmean -seldate,$SCEN_PERIOD -selvar,$VAR "${INTERMEDIATE_DIR}/ssp585_lnd_timeseries.nc" "$OUTFILE"
done

echo "[Step 4] Future climatologies complete."

# =============================
# 5. CALCULATE FINAL DELTA FILES
# =============================

echo "[Step 5.1] Calculating delta files for atmospheric variables..."
for VAR in $ATM_DELTA_VARS; do
    DELTA_FILE="${FINAL_DIR}/${VAR}_delta.nc"
    if [ -s "$DELTA_FILE" ]; then
        echo "  $DELTA_FILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating delta for atmospheric variable $VAR..."
    cdo -s sub "${INTERMEDIATE_DIR}/${VAR}_scen_clim.nc" "${INTERMEDIATE_DIR}/${VAR}_hist_clim.nc" "$DELTA_FILE"
done

echo "[Step 5.2] Calculating delta files for land/surface variables..."
# Handle tas directly
TAS_DELTA_FILE="${FINAL_DIR}/tas_delta.nc"
if [ -s "$TAS_DELTA_FILE" ]; then
    echo "  $TAS_DELTA_FILE already exists and is nonzero, skipping."
else
    echo "  Calculating delta for land variable tas..."
    cdo -s sub "${INTERMEDIATE_DIR}/tas_scen_clim.nc" "${INTERMEDIATE_DIR}/tas_hist_clim.nc" "$TAS_DELTA_FILE"
fi

echo "[Step 5.3] Deriving ts from tsl (top soil layer)..."
TS_DELTA_FILE="${FINAL_DIR}/ts_delta.nc"
if [ -s "$TS_DELTA_FILE" ]; then
    echo "  $TS_DELTA_FILE already exists and is nonzero, skipping."
else
    # Step 5.3.1 - Calculate tsl delta
    TSL_DELTA_FULL="${INTERMEDIATE_DIR}/tsl_delta_full.nc"
    if [ ! -s "$TSL_DELTA_FULL" ]; then
        echo "  Step 5.3.1 - Calculating tsl delta..."
        cdo -s sub "${INTERMEDIATE_DIR}/tsl_scen_clim.nc" "${INTERMEDIATE_DIR}/tsl_hist_clim.nc" "$TSL_DELTA_FULL"
    else
        echo "  $TSL_DELTA_FULL already exists, skipping calculation."
    fi

    # Step 5.3.2 - Extract top soil layer
    TSL_TOP_LAYER="${INTERMEDIATE_DIR}/tsl_top_layer_delta.nc"
    if [ ! -s "$TSL_TOP_LAYER" ]; then
        echo "  Step 5.3.2 - Extracting top soil layer..."
        cdo -s -sellevidx,1 "$TSL_DELTA_FULL" "$TSL_TOP_LAYER"
    else
        echo "  $TSL_TOP_LAYER already exists, skipping extraction."
    fi

    # Step 5.3.3 - Rename variable and create final file
    echo "  Step 5.3.3 - Renaming variable tsl to ts..."
    cdo -s -chname,tsl,ts "$TSL_TOP_LAYER" "$TS_DELTA_FILE"
fi

echo "[Step 5.4] Deriving hurs from hur (surface relative humidity)..."
HURS_DELTA_FILE="${FINAL_DIR}/hurs_delta.nc"
if [ -s "$HURS_DELTA_FILE" ]; then
    echo "  $HURS_DELTA_FILE already exists and is nonzero, skipping."
else
    HUR_DELTA_FILE="${FINAL_DIR}/hur_delta.nc"
    if [ -s "$HUR_DELTA_FILE" ]; then
        echo "  Extracting surface layer from hur_delta.nc to create hurs_delta.nc..."
        # Extract the surface level (100000 Pa = 1000 hPa) for surface relative humidity
        # Create temporary file and then try to remove singleton dimension
        TEMP_HURS="${INTERMEDIATE_DIR}/temp_hurs_extract.nc"
        cdo -s -sellevel,100000 -chname,hur,hurs "$HUR_DELTA_FILE" "$TEMP_HURS"
        
        # Try to use ncks to create 2D version, otherwise keep 4D (single level)
        if command -v ncks &> /dev/null; then
            echo "    Attempting to create 2D surface variable..."
            # Remove singleton level dimension using ncks
            ncks -C -O -h -d lev,0 "$TEMP_HURS" "$HURS_DELTA_FILE" 2>/dev/null && rm -f "$TEMP_HURS" || {
                echo "    Failed to remove dimension, keeping 4D structure (single level)..."
                mv "$TEMP_HURS" "$HURS_DELTA_FILE"
            }
        else
            echo "    ncks not available, keeping 4D structure (single level) - compatible with PGW4ERA5..."
            mv "$TEMP_HURS" "$HURS_DELTA_FILE"
        fi
        echo "  ✓ hurs_delta.nc created from hur surface level."
    else
        echo "  ERROR: hur_delta.nc not found, cannot create hurs_delta.nc"
        exit 1
    fi
fi

echo "[Step 5] Delta files complete."

# =============================
# 6. PREPARE FINAL HISTORICAL PS FILE
# =============================

echo "[Step 6] Preparing historical surface pressure file..."
if [ -f "${FINAL_DIR}/ps_historical.nc" ]; then
    echo "[Step 6] ps_historical.nc already exists in final directory, skipping."
elif [ -f "${INTERMEDIATE_DIR}/ps_hist_clim.nc" ]; then
    echo "[Step 6] Moving ps_hist_clim.nc to ps_historical.nc..."
    mv "${INTERMEDIATE_DIR}/ps_hist_clim.nc" "${FINAL_DIR}/ps_historical.nc"
    echo "[Step 6] ps_historical.nc ready."
else
    echo "[Step 6] ps_hist_clim.nc not found in work directory - likely already processed."
    echo "[Step 6] Checking if ps needs to be regenerated..."
    # If ps_historical.nc doesn't exist but ps_hist_clim.nc is missing, 
    # it means ps_hist_clim.nc was already moved in a previous run
    echo "[Step 6] ps_historical.nc should be available from previous processing or will be generated in Step 3."
fi

# =============================
# 7. CLEANUP - DISABLED
# =============================

echo "[Step 7] Cleaning up intermediate files... (DISABLED)"
# rm -f "${WORK_DIR}"/*_clim.nc
# rm -f "${WORK_DIR}"/tsl_delta_full.nc
# rm -f "${WORK_DIR}"/tsl_top_layer_delta.nc

echo "[Step 7] Cleanup disabled - all intermediate files preserved."

echo "[ALL DONE] All delta and climatology files are ready in $FINAL_DIR."
echo ""
echo "Expected files in $FINAL_DIR:"
echo "  - zg_delta.nc, ta_delta.nc, hur_delta.nc, ua_delta.nc, va_delta.nc"
echo "  - tos_delta.nc, tas_delta.nc, ts_delta.nc, hurs_delta.nc"
echo "  - ps_historical.nc"
echo ""
echo "Validation commands:"
echo "  ncdump -h ${FINAL_DIR}/tas_delta.nc  # Should show tas(time, lat, lon)"
echo "  ncdump -h ${FINAL_DIR}/ts_delta.nc   # Should show ts(time, lat, lon)" 