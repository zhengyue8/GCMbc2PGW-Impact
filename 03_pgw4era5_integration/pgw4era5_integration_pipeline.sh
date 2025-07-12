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
mkdir -p "$ERA5_CONVERTED_DIR" 
mkdir -p "$ERA5_SURFACE_CONVERTED_DIR"
mkdir -p "$ERA5_COMBINED_DIR"
mkdir -p "$REGRIDDED_DIR"
mkdir -p "$PGW_FINAL_OUTPUT_DIR"

echo "✓ STEP 1 completed: Environment setup successful"
echo ""

# =====================================================
# STEP 2: CONVERT ERA5 MODEL LEVEL GRIB TO NETCDF
# =====================================================

# 取消注释STEP 2，保证STEP 2-4全部执行

echo "STEP 2: Converting ERA5 Model Level GRIB to NetCDF..."

# Check ERA5 model level directory
if [ ! -d "$ERA5_RAW_GRIB_DIR" ]; then
    echo "ERROR: ERA5 model level GRIB directory not found: $ERA5_RAW_GRIB_DIR"
    exit 1
fi

# Generate date range pattern from START_DATE and END_DATE
START_DATE_PATTERN=$(echo "$START_DATE" | sed 's/-//g')
END_DATE_PATTERN=$(echo "$END_DATE" | sed 's/-//g')

echo "Processing date range: $START_DATE to $END_DATE"
echo "Date pattern: ${START_DATE_PATTERN} to ${END_DATE_PATTERN}"

# Find all model level GRIB files in the date range
ML_GRIB_FILES=$(find "$ERA5_RAW_GRIB_DIR" -path "*/${START_DATE_PATTERN}/*ml*.grib" -o -path "*/${END_DATE_PATTERN}/*ml*.grib" | wc -l)

# If START_DATE and END_DATE are different, also check intermediate dates
if [ "$START_DATE_PATTERN" != "$END_DATE_PATTERN" ]; then
    CURRENT_DATE=$(date -d "$START_DATE +1 day" +%Y%m%d)
    END_DATE_CHECK=$(date -d "$END_DATE -1 day" +%Y%m%d)
    while [ "$CURRENT_DATE" -le "$END_DATE_CHECK" ]; do
        INTERMEDIATE_FILES=$(find "$ERA5_RAW_GRIB_DIR" -path "*/${CURRENT_DATE}/*ml*.grib" | wc -l)
        ML_GRIB_FILES=$((ML_GRIB_FILES + INTERMEDIATE_FILES))
        CURRENT_DATE=$(date -d "$CURRENT_DATE +1 day" +%Y%m%d)
    done
fi

if [ "$ML_GRIB_FILES" -eq 0 ]; then
    echo "ERROR: No model level GRIB files found in date range $START_DATE to $END_DATE"
    exit 1
fi

echo "Found $ML_GRIB_FILES model level GRIB files to convert..."

# Convert model level GRIB files to NetCDF
# Build find command with all dates in range
FIND_CMD="find \"$ERA5_RAW_GRIB_DIR\" \\( "
FIND_CMD="${FIND_CMD}-path \"*/${START_DATE_PATTERN}/*ml*.grib\" "

# Add intermediate dates if different
if [ "$START_DATE_PATTERN" != "$END_DATE_PATTERN" ]; then
    CURRENT_DATE=$(date -d "$START_DATE +1 day" +%Y%m%d)
    END_DATE_CHECK=$(date -d "$END_DATE" +%Y%m%d)
    while [ "$CURRENT_DATE" -le "$END_DATE_CHECK" ]; do
        FIND_CMD="${FIND_CMD}-o -path \"*/${CURRENT_DATE}/*ml*.grib\" "
        CURRENT_DATE=$(date -d "$CURRENT_DATE +1 day" +%Y%m%d)
    done
fi
FIND_CMD="${FIND_CMD}\\)"

echo "Executing: $FIND_CMD"

# Execute the find command and process files
eval "$FIND_CMD" | while read IN_GRIB_FILE; do
    BASENAME=$(basename "$IN_GRIB_FILE" .grib)
    TEMP_NC_FILE="${ERA5_CONVERTED_DIR}/${BASENAME}_temp.nc"
    OUT_NC_FILE="${ERA5_CONVERTED_DIR}/${BASENAME}.nc"
    
    echo "  - Converting $BASENAME.grib to NetCDF..."
    cdo -f nc4 -s copy "$IN_GRIB_FILE" "$TEMP_NC_FILE"
    
    if [ $? -ne 0 ]; then
        echo "    ✗ Failed to convert: $IN_GRIB_FILE"
        exit 1
    fi
    
    echo "    - Renaming variables to PGW4ERA5 format..."
    cdo -s chname,z,PHI,t,T,q,QV,u,U,v,V "$TEMP_NC_FILE" "${OUT_NC_FILE}.tmp"
    if [ $? -ne 0 ]; then
        echo "    ✗ Failed to rename data variables: $TEMP_NC_FILE"
        rm -f "$TEMP_NC_FILE"
        exit 1
    fi
    
    echo "    - Renaming hybrid coefficients and dimensions..."
    ncrename -O -v hyai,ak -v hybi,bk -v hyam,akm -v hybm,bkm -d nhyi,level1 -d nhym,level2 -d lev,level "${OUT_NC_FILE}.tmp" "$OUT_NC_FILE"
    if [ $? -eq 0 ]; then
        echo "    ✓ Successfully converted and renamed: $OUT_NC_FILE"
        rm -f "$TEMP_NC_FILE" "${OUT_NC_FILE}.tmp"
    else
        echo "    ✗ Failed to rename hybrid coefficients: ${OUT_NC_FILE}.tmp"
        ncdump -h "${OUT_NC_FILE}.tmp" | grep -E "hyai|hybi|hyam|hybm|ak|bk|akm|bkm"
        rm -f "$TEMP_NC_FILE" "${OUT_NC_FILE}.tmp"
        exit 1
    fi
done

echo "✓ STEP 2 completed: Model level GRIB to NetCDF conversion successful"
echo ""

# =====================================================
# VERIFICATION: Check STEP 2 converted files
# =====================================================

echo "=== VERIFICATION: STEP 2 Output Check ==="
FIRST_ML_NC=$(ls -1 ${ERA5_CONVERTED_DIR}/*.nc 2>/dev/null | head -n 1)
if [ -n "$FIRST_ML_NC" ]; then
    echo "Files converted: $(ls -1 ${ERA5_CONVERTED_DIR}/*.nc | wc -l) NetCDF files"
    echo "Variables: $(cdo -s showname "$FIRST_ML_NC")"
    echo "  Checking PGW4ERA5 required variables..."
    DATA_VARS=$(ncdump -h "$FIRST_ML_NC" | grep -E "T\(|U\(|V\(|QV\(|PHI\(")
    HYBRID_VARS=$(ncdump -h "$FIRST_ML_NC" | grep -E "ak\(|bk\(|akm\(|bkm\(")
    DIM_VARS=$(ncdump -h "$FIRST_ML_NC" | grep -E "level1|level2")
    if [ -n "$DATA_VARS" ] && [ -n "$HYBRID_VARS" ] && [ -n "$DIM_VARS" ]; then
        echo "PGW4ERA5 variables: All required variables present"
        echo "  Data vars: $DATA_VARS"
        echo "  Hybrid coeffs: $HYBRID_VARS"
        echo "  Dimensions: $DIM_VARS"
    else
        echo "Missing required PGW4ERA5 variables!"
        echo "  Data vars: $DATA_VARS"
        echo "  Hybrid coeffs: $HYBRID_VARS"
        echo "  Dimensions: $DIM_VARS"
        exit 1
    fi
else
    echo "ERROR: No converted files found!"
    exit 1
fi
echo "✓ STEP 2 verification completed"
echo ""

# =====================================================
# STEP 3: CONVERT ERA5 SURFACE LEVEL GRIB TO NETCDF
# =====================================================

echo "STEP 3: Converting ERA5 Surface Level GRIB to NetCDF..."

# Check ERA5 surface level directory  
if [ ! -d "$ERA5_SURFACE_GRIB_DIR" ]; then
    echo "ERROR: ERA5 surface level GRIB directory not found: $ERA5_SURFACE_GRIB_DIR"
    exit 1
fi

# Generate date range pattern from START_DATE and END_DATE
# Convert YYYY-MM-DD to YYYYMMDD format
START_DATE_PATTERN=$(echo "$START_DATE" | sed 's/-//g')
END_DATE_PATTERN=$(echo "$END_DATE" | sed 's/-//g')

echo "Processing date range: $START_DATE to $END_DATE"
echo "Date pattern: ${START_DATE_PATTERN} to ${END_DATE_PATTERN}"

# Find all surface level GRIB files in the date range
SL_GRIB_FILES=$(find "$ERA5_SURFACE_GRIB_DIR" -path "*/${START_DATE_PATTERN}/*sl*.grib" -o -path "*/${END_DATE_PATTERN}/*sl*.grib" | wc -l)

# If START_DATE and END_DATE are different, also check intermediate dates
if [ "$START_DATE_PATTERN" != "$END_DATE_PATTERN" ]; then
    # Generate intermediate dates (simple approach for consecutive days)
    CURRENT_DATE=$(date -d "$START_DATE +1 day" +%Y%m%d)
    END_DATE_CHECK=$(date -d "$END_DATE -1 day" +%Y%m%d)
    
    while [ "$CURRENT_DATE" -le "$END_DATE_CHECK" ]; do
        INTERMEDIATE_FILES=$(find "$ERA5_SURFACE_GRIB_DIR" -path "*/${CURRENT_DATE}/*sl*.grib" | wc -l)
        SL_GRIB_FILES=$((SL_GRIB_FILES + INTERMEDIATE_FILES))
        CURRENT_DATE=$(date -d "$CURRENT_DATE +1 day" +%Y%m%d)
    done
fi

if [ "$SL_GRIB_FILES" -eq 0 ]; then
    echo "ERROR: No surface level GRIB files found in date range $START_DATE to $END_DATE"
    exit 1
fi

echo "Found $SL_GRIB_FILES surface level GRIB files to convert..."

# Convert surface level GRIB files to NetCDF
# Build find command with all dates in range
FIND_CMD="find \"$ERA5_SURFACE_GRIB_DIR\" \\( "
FIND_CMD="${FIND_CMD}-path \"*/${START_DATE_PATTERN}/*sl*.grib\" "

# Add intermediate dates if different
if [ "$START_DATE_PATTERN" != "$END_DATE_PATTERN" ]; then
    CURRENT_DATE=$(date -d "$START_DATE +1 day" +%Y%m%d)
    END_DATE_CHECK=$(date -d "$END_DATE" +%Y%m%d)
    
    while [ "$CURRENT_DATE" -le "$END_DATE_CHECK" ]; do
        FIND_CMD="${FIND_CMD}-o -path \"*/${CURRENT_DATE}/*sl*.grib\" "
        CURRENT_DATE=$(date -d "$CURRENT_DATE +1 day" +%Y%m%d)
    done
fi
FIND_CMD="${FIND_CMD}\\)"

echo "Executing: $FIND_CMD"

# Execute the find command and process files
eval "$FIND_CMD" | while read IN_GRIB_FILE; do
    BASENAME=$(basename "$IN_GRIB_FILE" .grib)
    TEMP_NC_FILE="${ERA5_SURFACE_CONVERTED_DIR}/${BASENAME}_temp.nc"
    OUT_NC_FILE="${ERA5_SURFACE_CONVERTED_DIR}/${BASENAME}.nc"
    
    echo "  - Converting $BASENAME.grib to NetCDF..."
    cdo -f nc4 -s copy "$IN_GRIB_FILE" "$TEMP_NC_FILE"
    
    if [ $? -ne 0 ]; then
        echo "    ✗ Failed to convert: $IN_GRIB_FILE"
        exit 1
    fi
    echo "    - Renaming surface variables to PGW4ERA5 format..."
    cdo -s chname,var134,PS,var31,FR_SEA_ICE,var129,FIS "$TEMP_NC_FILE" "$OUT_NC_FILE"
    if [ $? -eq 0 ]; then
        echo "    ✓ Successfully converted and renamed: $OUT_NC_FILE"
        rm -f "$TEMP_NC_FILE"
    else
        echo "    ✗ Failed to rename surface variables: $TEMP_NC_FILE"
        rm -f "$TEMP_NC_FILE"
        exit 1
    fi
done

echo "✓ STEP 3 completed: Surface level GRIB to NetCDF conversion successful"
echo ""

# =====================================================
# STEP 3 VERIFICATION: Check converted surface files
# =====================================================

echo "=== STEP 3 VERIFICATION ==="
echo "Checking converted surface level files:"
ls -la ${ERA5_SURFACE_CONVERTED_DIR}/
echo ""
echo "Checking first converted surface file structure:"
FIRST_SL_NC=$(ls -1 ${ERA5_SURFACE_CONVERTED_DIR}/*.nc | head -n 1)
if [ -n "$FIRST_SL_NC" ]; then
    echo "File: $(basename $FIRST_SL_NC)"
    echo "Variables:"
    cdo -s showname "$FIRST_SL_NC"
    echo "Key variables check:"
    cdo -s showname "$FIRST_SL_NC" | grep -E "PS|FR_SEA_ICE|FIS"
    echo "Dimensions:"
    ncdump -h "$FIRST_SL_NC" | grep "dimensions:" -A 5
else
    echo "ERROR: No converted surface files found!"
    exit 1
fi
echo "✓ STEP 3 verification completed"
echo ""

# =====================================================
# STEP 4: MERGE MODEL LEVEL AND SURFACE LEVEL DATA
# =====================================================

echo "STEP 4: Merging Model Level and Surface Level Data..."

# Process each time step
find "$ERA5_CONVERTED_DIR" -name "*.nc" | sort | while read ML_FILE; do
    BASENAME=$(basename "$ML_FILE" .nc)
    # Extract time stamp from model level file name (e.g., era5_ml_0p25_2018091306)
    TIMESTAMP=$(echo "$BASENAME" | grep -o '[0-9]\{10\}')
    
    if [ -z "$TIMESTAMP" ]; then
        echo "WARNING: Could not extract timestamp from $BASENAME, skipping..."
        continue
    fi
    
    # Find corresponding surface level file
    SL_FILE=$(find "$ERA5_SURFACE_CONVERTED_DIR" -name "*${TIMESTAMP}*.nc" | head -n 1)
    
    if [ -z "$SL_FILE" ] || [ ! -f "$SL_FILE" ]; then
        echo "WARNING: No corresponding surface file found for timestamp $TIMESTAMP, skipping..."
        continue
    fi
    
    echo "Processing timestamp: $TIMESTAMP"
    echo "  Model level file: $(basename $ML_FILE)"
    echo "  Surface level file: $(basename $SL_FILE)"
    
    # Define output files
    COMBINED_TEMP_FILE="${ERA5_COMBINED_DIR}/combined_${TIMESTAMP}_temp.nc"
    FINAL_FILE="${ERA5_COMBINED_DIR}/cas${TIMESTAMP}0000.nc"
    
    # Step 4.1: Merge model level and surface level data
    echo "    - Merging data files..."
    cdo merge "$ML_FILE" "$SL_FILE" "$COMBINED_TEMP_FILE"
    
    if [ $? -ne 0 ]; then
        echo "    ✗ Failed to merge files for timestamp $TIMESTAMP"
        exit 1
    fi
    
    # Step 4.2: Final file naming for PGW4ERA5 (no variable renaming needed)
    echo "    - Creating final file with PGW4ERA5 naming convention..."
    mv "$COMBINED_TEMP_FILE" "$FINAL_FILE"
    
    if [ $? -eq 0 ]; then
        echo "    ✓ Successfully created: $(basename $FINAL_FILE)"
    else
        echo "    ✗ Failed to create final file for timestamp $TIMESTAMP"
        exit 1
    fi
done

echo "✓ STEP 4 completed: Data merging successful (variables already in PGW4ERA5 format)"
echo ""

# Update ERA5_CONVERTED_DIR to point to the combined files for subsequent steps
export ERA5_CONVERTED_DIR="$ERA5_COMBINED_DIR"

# =====================================================
# STEP 5: REGRID DELTAS TO ERA5 GRID 
# =====================================================

# COMMENTED FOR STEP-BY-STEP TESTING
# echo "STEP 5: Regridding Deltas to ERA5 Grid..."
# 
# # Find a template file from the converted ERA5 NetCDF files
# TEMPLATE_FILE=$(ls -1 ${ERA5_CONVERTED_DIR}/*.nc 2>/dev/null | head -n 1)
# if [ -z "$TEMPLATE_FILE" ]; then
#     echo "ERROR: No converted ERA5 NetCDF files found to use as a grid template."
#     exit 1
# fi
# 
# echo "Using grid template: $(basename $TEMPLATE_FILE)"
# 
# # Check if PGW4ERA5 directory exists
# if [ ! -d "./PGW4ERA5" ]; then
#     echo "ERROR: PGW4ERA5 directory not found. Please ensure it's available in the current directory."
#     exit 1
# fi
# 
# # Run the regridding step
# echo "Running delta regridding..."
# python ./PGW4ERA5/step_02_preproc_deltas.py regridding #     --in_dir "$DELTA_INPUT_DIR" #     --out_dir "$REGRIDDED_DIR" #     --grid_file "$TEMPLATE_FILE"
# 
# if [ $? -eq 0 ]; then
#     echo "✓ STEP 5 completed: Delta regridding successful"
# else
#     echo "✗ STEP 5 failed: Delta regridding failed"
#     exit 1
# fi
# echo ""

# =====================================================
# STEP 6: APPLY DELTAS TO CONVERTED ERA5
# =====================================================

# COMMENTED FOR STEP-BY-STEP TESTING
# echo "STEP 6: Applying Deltas to Converted ERA5..."
# 
# # Check if the step_03 script exists
# if [ ! -f "./PGW4ERA5/step_03_apply_to_era.py" ]; then
#     echo "ERROR: step_03_apply_to_era.py not found in PGW4ERA5 directory."
#     exit 1
# fi
# 
# # Convert dates from YYYY-MM-DD to YYYYMMDDHH format (using 00 for hour)
# START_DATE_FORMAT=$(echo "$START_DATE" | sed 's/-//g')00
# END_DATE_FORMAT=$(echo "$END_DATE" | sed 's/-//g')21  # End at 21:00 to cover full day
# 
# # Apply deltas to ERA5 data
# python ./PGW4ERA5/step_03_apply_to_era.py #     --input_dir "$ERA5_CONVERTED_DIR" #     --output_dir "$PGW_FINAL_OUTPUT_DIR" #     --delta_input_dir "$REGRIDDED_DIR" #     --first_era_step "$START_DATE_FORMAT" #     --last_era_step "$END_DATE_FORMAT" #     --hour_inc_step 3
# 
# if [ $? -eq 0 ]; then
#     echo "✓ STEP 6 completed: PGW delta application successful"
# else
#     echo "✗ STEP 6 failed: PGW delta application failed"
#     echo "NOTE: Check error messages above for debugging information."
#     exit 1
# fi
# 
# echo ""

# =====================================================
# STEP 7: PIPELINE COMPLETION SUMMARY
# =====================================================

echo "==========================================="
echo "PGW4ERA5 Integration Pipeline (v3) - STEP 1-3 Testing Completed!"
echo "Completed steps:"
echo "  1. Environment setup"
echo "  2. [COMMENTED OUT FOR STEP 3 TESTING]"
echo "  3. Surface level GRIB to NetCDF conversion"
echo "  4-6. [COMMENTED OUT FOR TESTING]"
echo ""
echo "Next: Verify surface level conversion and proceed to step 4"
echo "$(date)"
echo "==========================================="
