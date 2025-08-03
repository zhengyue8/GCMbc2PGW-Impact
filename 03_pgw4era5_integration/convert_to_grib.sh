#!/bin/bash

# convert_to_grib.sh
# Author: Y.[2025] based on Technical Specification TS-PH3.5-20250707
# Description: Convert PGW-modified NetCDF files back to GRIB format
#              while preserving original ERA5 GRIB metadata structure.
#              Ensures compatibility with NWP pre-processing systems.

set -euo pipefail  # Exit on any error, undefined variable, or pipe failure

echo "==========================================="
echo "GRIB Conversion Script (v1.0) Started"
echo "$(date)"
echo "==========================================="

# Function to display usage information
usage() {
    echo "Usage: $0 <PGW_NC_FILE> <ORIGINAL_GRIB_FILE> <FINAL_GRIB_FILE>"
    echo ""
    echo "Arguments:"
    echo "  PGW_NC_FILE:       Path to the PGW-modified NetCDF file"
    echo "  ORIGINAL_GRIB_FILE: Path to the original ERA5 GRIB file (template)"
    echo "  FINAL_GRIB_FILE:   Path for the output GRIB file"
    echo ""
    echo "Example:"
    echo "  $0 /path/to/cas20180913000000_with_T_SO.nc \\"
    echo "     /path/to/era5_ml_0p25_2018091300.grib \\"
    echo "     /path/to/pgw_era5_ml_2018091300.grib"
    exit 1
}

# Check command line arguments
if [ $# -ne 3 ]; then
    echo "ERROR: Invalid number of arguments"
    usage
fi

PGW_NC_FILE="$1"
ORIGINAL_GRIB_FILE="$2"
FINAL_GRIB_FILE="$3"

# Validate input files
if [ ! -f "$PGW_NC_FILE" ]; then
    echo "ERROR: PGW NetCDF file not found: $PGW_NC_FILE"
    exit 1
fi

if [ ! -f "$ORIGINAL_GRIB_FILE" ]; then
    echo "ERROR: Original GRIB template file not found: $ORIGINAL_GRIB_FILE"
    exit 1
fi

# Create output directory if it doesn't exist
OUTPUT_DIR=$(dirname "$FINAL_GRIB_FILE")
mkdir -p "$OUTPUT_DIR"

echo "Input PGW NetCDF file: $PGW_NC_FILE"
echo "Original GRIB template: $ORIGINAL_GRIB_FILE"
echo "Output GRIB file: $FINAL_GRIB_FILE"
echo ""

# =====================================================
# STEP 1: SPLITTING VARIABLES (PREPARATION)
# =====================================================

TEMP_DIR="./work/grib_conversion"
mkdir -p "$TEMP_DIR"

echo "--- STEP 1: Splitting NetCDF file into individual variables ---"
echo "Working directory: $TEMP_DIR"

# Split the multi-variable NetCDF file into individual variable files
cdo -s splitvar "$PGW_NC_FILE" "${TEMP_DIR}/var_"

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to split NetCDF file into variables"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# List the created variable files
echo "Created variable files:"
ls -la "${TEMP_DIR}"/var_*.nc

echo "✓ STEP 1 completed: Variable splitting successful"
echo ""

# =====================================================
# STEP 2: CORE CONVERSION (LOOPING AND APPLYING HEADERS)
# =====================================================

echo "--- STEP 2: Converting variables to GRIB with template headers ---"

# Get list of variables from the NetCDF file
VARS_TO_CONVERT=$(cdo -s showname "$PGW_NC_FILE")
echo "Variables to convert: $VARS_TO_CONVERT"
echo ""

# Check if the original GRIB file is GRIB1 or GRIB2
GRIB_VERSION=$(grib_ls -p edition "$ORIGINAL_GRIB_FILE" | tail -n 1 | awk '{print $1}')
if [ "$GRIB_VERSION" = "1" ]; then
    GRIB_FORMAT="grb"
    echo "Detected GRIB version 1, using format: $GRIB_FORMAT"
elif [ "$GRIB_VERSION" = "2" ]; then
    GRIB_FORMAT="grb2"
    echo "Detected GRIB version 2, using format: $GRIB_FORMAT"
else
    echo "WARNING: Could not detect GRIB version, defaulting to GRIB2"
    GRIB_FORMAT="grb2"
fi
echo ""

# Convert each variable
for VAR in $VARS_TO_CONVERT; do
    TEMP_NC_FILE="${TEMP_DIR}/var_${VAR}.nc"
    TEMP_GRIB_FILE="${TEMP_DIR}/var_${VAR}.grib"
    
    echo "  - Processing variable: $VAR"
    
    # Check if the variable exists in the original GRIB file
    if grib_ls -p shortName "$ORIGINAL_GRIB_FILE" | grep -q "^${VAR}$"; then
        echo "    Found variable $VAR in original GRIB file"
        
        # Method 1: Template-based conversion (more robust)
        # Extract template for this variable from original GRIB
        cdo -s -f $GRIB_FORMAT -selvar,$VAR "$ORIGINAL_GRIB_FILE" "${TEMP_DIR}/template_${VAR}.grib"
        
        # Replace data values while preserving GRIB headers
        cdo -s -f $GRIB_FORMAT -replace "${TEMP_DIR}/template_${VAR}.grib" "$TEMP_NC_FILE" "$TEMP_GRIB_FILE"
        
        if [ $? -eq 0 ]; then
            echo "    ✓ Successfully converted $VAR using template method"
            rm -f "${TEMP_DIR}/template_${VAR}.grib"
        else
            echo "    ✗ Template method failed for $VAR, trying manual method..."
            
            # Method 2: Manual parameter setting (fallback)
            PARAM_ID=$(grib_ls -p paramId -w shortName=$VAR "$ORIGINAL_GRIB_FILE" | tail -n 1 | awk '{print $1}')
            if [ -n "$PARAM_ID" ] && [ "$PARAM_ID" != "paramId" ]; then
                echo "    Using parameter ID: $PARAM_ID"
                cdo -s -f $GRIB_FORMAT -setpartabn,-1,user -setctomiss,-9e99 \
                    -setparam,$PARAM_ID "$TEMP_NC_FILE" "$TEMP_GRIB_FILE"
                
                if [ $? -eq 0 ]; then
                    echo "    ✓ Successfully converted $VAR using manual method"
                else
                    echo "    ✗ Both methods failed for variable $VAR"
                fi
            else
                echo "    ✗ Could not extract parameter ID for variable $VAR"
            fi
        fi
    else
        echo "    WARNING: Variable $VAR not found in original GRIB file, using default conversion"
        cdo -s -f $GRIB_FORMAT -copy "$TEMP_NC_FILE" "$TEMP_GRIB_FILE"
    fi
    
    # Verify the converted file
    if [ -f "$TEMP_GRIB_FILE" ] && [ -s "$TEMP_GRIB_FILE" ]; then
        echo "    File size: $(du -h "$TEMP_GRIB_FILE" | cut -f1)"
    else
        echo "    ✗ ERROR: Failed to create GRIB file for variable $VAR"
        exit 1
    fi
    echo ""
done

echo "✓ STEP 2 completed: Variable conversion successful"
echo ""

# =====================================================
# STEP 3: MERGING THE FINAL GRIB FILE
# =====================================================

echo "--- STEP 3: Merging individual GRIB files ---"

# Merge all variable GRIB files into one final file
cat ${TEMP_DIR}/var_*.grib > "$FINAL_GRIB_FILE"

if [ $? -eq 0 ] && [ -f "$FINAL_GRIB_FILE" ] && [ -s "$FINAL_GRIB_FILE" ]; then
    echo "✓ Successfully created final GRIB file: $FINAL_GRIB_FILE"
    echo "Final file size: $(du -h "$FINAL_GRIB_FILE" | cut -f1)"
else
    echo "✗ ERROR: Failed to create final GRIB file"
    exit 1
fi

echo ""

# =====================================================
# STEP 4: VALIDATION AND QUALITY CONTROL
# =====================================================

echo "--- STEP 4: Validation and Quality Control ---"

# Check file existence and basic properties
if [ -f "$FINAL_GRIB_FILE" ]; then
    echo "✓ Final GRIB file exists: $FINAL_GRIB_FILE"
    echo "  File size: $(du -h "$FINAL_GRIB_FILE" | cut -f1)"
    
    # Count messages in both files
    ORIGINAL_MESSAGES=$(grib_ls "$ORIGINAL_GRIB_FILE" | wc -l)
    FINAL_MESSAGES=$(grib_ls "$FINAL_GRIB_FILE" | wc -l)
    
    echo "  Original GRIB messages: $ORIGINAL_MESSAGES"
    echo "  Final GRIB messages: $FINAL_MESSAGES"
    
    # Basic structure validation using grib_ls
    echo "  Creating structure comparison files..."
    grib_ls -p shortName,paramId,levelType "$ORIGINAL_GRIB_FILE" > "${TEMP_DIR}/original_structure.txt"
    grib_ls -p shortName,paramId,levelType "$FINAL_GRIB_FILE" > "${TEMP_DIR}/final_structure.txt"
    
    # Compare structures (focusing on metadata, not data values)
    if diff -q "${TEMP_DIR}/original_structure.txt" "${TEMP_DIR}/final_structure.txt" > /dev/null; then
        echo "  ✓ GRIB structure matches original file"
    else
        echo "  ⚠  GRIB structure differences detected:"
        echo "     (This may be expected if variables were added/modified)"
        diff "${TEMP_DIR}/original_structure.txt" "${TEMP_DIR}/final_structure.txt" | head -10
    fi
    
    # Test basic GRIB validity
    if grib_ls "$FINAL_GRIB_FILE" > /dev/null 2>&1; then
        echo "  ✓ Final GRIB file is valid and readable"
    else
        echo "  ✗ ERROR: Final GRIB file appears to be corrupted"
        exit 1
    fi
    
else
    echo "✗ ERROR: Final GRIB file was not created"
    exit 1
fi

echo ""

# =====================================================
# STEP 5: CLEANUP
# =====================================================

echo "--- STEP 5: Cleanup ---"
rm -rf "$TEMP_DIR"
echo "✓ Temporary files cleaned up"

echo ""
echo "==========================================="
echo "GRIB Conversion Complete!"
echo "Input:  $PGW_NC_FILE"
echo "Output: $FINAL_GRIB_FILE"
echo "$(date)"
echo "==========================================="

echo ""
echo "NEXT STEPS:"
echo "1. Test the GRIB file with your NWP pre-processor (e.g., ungrib.exe)"
echo "2. Verify that all expected variables are present and correctly formatted"
echo "3. Compare data ranges with expected values to ensure data integrity" 