#!/bin/bash

# calculate_deltas.sh
# Author: Y.[2025]
# Description: Automated script to process bias-corrected CMIP6 (GCMbc) data into PGW4ERA5-ready delta files.
#              Merges monthly files, calculates climatologies, computes deltas, and organizes outputs.
#              All steps and conventions follow the project technical roadmap.

set -e  # Exit immediately on error

# =============================
# 1. CONFIGURATION
# =============================

# Absolute path for input/output/working directories
INPUT_DIR="/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/GCMbc_raw_data/ssp585"
WORK_DIR="/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/02_calculate_deltas/work"
FINAL_DIR="/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data"

# Time periods for climatology calculation
HIST_PERIOD="1985-01-01T00:00:00,2014-12-31T23:59:59"
SCEN_PERIOD="2071-01-01T00:00:00,2100-12-31T23:59:59"

# Variable lists
DELTA_VARS="zg ta hur ua va tas tos"
HIST_VARS="ps"

# Create working and output directories if not exist
mkdir -p "$WORK_DIR"
mkdir -p "$FINAL_DIR"

# =============================
# 1.5. CLEANUP PREVIOUS RUNS (SAFETY)
# =============================

echo "[Step 1.5] Cleaning up any previous intermediate files..."
rm -f "${WORK_DIR}"/*_clim.nc
echo "[Step 1.5] Cleanup complete."

# =============================
# 2. MERGE MONTHLY FILES
# =============================

# echo "[Step 2.1] Merging historical monthly files (atm_hist_*.nc4)..."
# if [ ! -f "${WORK_DIR}/hist_timeseries.nc" ]; then
#     cdo -b F32 -s mergetime "${INPUT_DIR}/atm_hist_*.nc4" "${WORK_DIR}/hist_timeseries.nc"
# else
#     echo "hist_timeseries.nc already exists, skipping merge."
# fi

# echo "[Step 2.2] Merging future (ssp585) monthly files (atm_ssp585_*.nc4)..."
# if [ ! -f "${WORK_DIR}/ssp585_timeseries.nc" ]; then
#     cdo -b F32 -s mergetime "${INPUT_DIR}/atm_ssp585_*.nc4" "${WORK_DIR}/ssp585_timeseries.nc"
# else
#     echo "ssp585_timeseries.nc already exists, skipping merge."
# fi

# echo "[Step 2] Merging complete."

# Read-only protection
if [ -f "${WORK_DIR}/hist_timeseries.nc" ]; then
    chmod a-w "${WORK_DIR}/hist_timeseries.nc"
    echo "hist_timeseries.nc set to read-only."
fi
if [ -f "${WORK_DIR}/ssp585_timeseries.nc" ]; then
    chmod a-w "${WORK_DIR}/ssp585_timeseries.nc"
    echo "ssp585_timeseries.nc set to read-only."
fi

# =============================
# 3. CALCULATE HISTORICAL CLIMATOLOGIES
# =============================

echo "[Step 3] Calculating historical climatologies..."
for VAR in $DELTA_VARS $HIST_VARS; do
    OUTFILE="${WORK_DIR}/${VAR}_hist_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating historical climatology for $VAR..."
    cdo -s ymonmean -seldate,$HIST_PERIOD -selvar,$VAR "${WORK_DIR}/hist_timeseries.nc" "$OUTFILE"
done
# Special: generate tas_hist_clim.nc from ta_hist_clim.nc (surface level)
TA_HIST_CLIM="${WORK_DIR}/ta_hist_clim.nc"
TAS_HIST_CLIM="${WORK_DIR}/tas_hist_clim.nc"
if [ ! -s "$TAS_HIST_CLIM" ] && [ -s "$TA_HIST_CLIM" ]; then
    echo "  Generating tas_hist_clim.nc from ta_hist_clim.nc (surface level)..."
    cdo -s sellevel,1 "$TA_HIST_CLIM" "$TAS_HIST_CLIM"
fi

echo "[Step 3] Historical climatologies complete."

# =============================
# 4. CALCULATE FUTURE CLIMATOLOGIES
# =============================

echo "[Step 4] Calculating future climatologies..."
for VAR in $DELTA_VARS; do
    OUTFILE="${WORK_DIR}/${VAR}_scen_clim.nc"
    if [ -s "$OUTFILE" ]; then
        echo "  $OUTFILE already exists and is nonzero, skipping."
        continue
    fi
    echo "  Calculating future climatology for $VAR..."
    cdo -s ymonmean -seldate,$SCEN_PERIOD -selvar,$VAR "${WORK_DIR}/ssp585_timeseries.nc" "$OUTFILE"
done
# Special: generate tas_scen_clim.nc from ta_scen_clim.nc (surface level)
TA_SCEN_CLIM="${WORK_DIR}/ta_scen_clim.nc"
TAS_SCEN_CLIM="${WORK_DIR}/tas_scen_clim.nc"
if [ ! -s "$TAS_SCEN_CLIM" ] && [ -s "$TA_SCEN_CLIM" ]; then
    echo "  Generating tas_scen_clim.nc from ta_scen_clim.nc (surface level)..."
    cdo -s sellevel,1 "$TA_SCEN_CLIM" "$TAS_SCEN_CLIM"
fi

echo "[Step 4] Future climatologies complete."

# =============================
# 5. CALCULATE FINAL DELTA FILES
# =============================

echo "[Step 5] Calculating final delta (anomaly) files..."
for VAR in $DELTA_VARS; do
    echo "  Calculating delta for $VAR..."
    cdo -s sub "${WORK_DIR}/${VAR}_scen_clim.nc" "${WORK_DIR}/${VAR}_hist_clim.nc" "${FINAL_DIR}/${VAR}_delta.nc"
done

echo "[Step 5] Delta files complete."

# =============================
# 6. PREPARE FINAL HISTORICAL PS FILE
# =============================

echo "[Step 6] Moving historical surface pressure file..."
mv "${WORK_DIR}/ps_hist_clim.nc" "${FINAL_DIR}/ps_historical.nc"
echo "[Step 6] ps_historical.nc ready."

# =============================
# 7. CLEANUP
# =============================

echo "[Step 7] Cleaning up intermediate files..."
# rm -f "${WORK_DIR}"/*_clim.nc

echo "[Step 7] Cleanup complete."

echo "[ALL DONE] All delta and climatology files are ready in $FINAL_DIR."
