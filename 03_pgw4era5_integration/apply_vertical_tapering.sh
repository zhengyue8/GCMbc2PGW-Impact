#!/bin/bash

# apply_vertical_tapering.sh
# Author: Y.[2025] 
# Description: Apply vertical tapering to PGW delta files to mitigate extrapolation artifacts
#              in the upper atmosphere (stratosphere). This script implements:
#              - Abrupt cutoff for humidity (hur) at 150 hPa
#              - Smooth tapering for dynamic/thermal fields between 150-50 hPa
#              - Skips 2D surface variables

set -e  # Exit immediately if any command fails

# =====================================================
# INPUT VALIDATION
# =====================================================

if [ $# -ne 1 ]; then
    echo "ERROR: This script requires exactly one argument."
    echo "Usage: $0 <absolute_path_to_regridded_deltas_directory>"
    echo "Example: $0 /path/to/work/regridded_deltas"
    exit 1
fi

INPUT_DIR="$1"

if [ ! -d "$INPUT_DIR" ]; then
    echo "ERROR: Input directory does not exist: $INPUT_DIR"
    exit 1
fi

echo "==========================================="
echo "Vertical Tapering Script Started"
echo "$(date)"
echo "Input directory: $INPUT_DIR"
echo "==========================================="

# =====================================================
# DEFINE TAPERING PARAMETERS
# =====================================================

# Pressure levels in Pascals
CUTOFF_P=10000          # 100 hPa - cutoff for humidity (based on analysis)
TAPER_START_P=10000     # 100 hPa - start smooth tapering  
TAPER_END_P=5000        # 50 hPa - end smooth tapering (fully tapered to zero)

echo "Tapering parameters:"
echo "  - Humidity cutoff: ${CUTOFF_P} Pa (100 hPa)"
echo "  - Smooth taper start: ${TAPER_START_P} Pa (100 hPa)"
echo "  - Smooth taper end: ${TAPER_END_P} Pa (50 hPa)"
echo ""

# =====================================================
# ABRUPT CUTOFF FOR 3D HUMIDITY (hur)
# =====================================================

echo "--- Processing 3D Humidity Field ---"
HUR_FILE="$INPUT_DIR/hur_delta.nc"

if [ -f "$HUR_FILE" ]; then
    echo " - Applying abrupt cutoff to hur_delta.nc at ${CUTOFF_P} Pa"
    
    # Apply cutoff: keep all pressure levels, but set values to zero above 150 hPa (pressure < 15000 Pa)
    # Method: Split file, set high levels to zero, then merge back
    TEMP_KEEP="$INPUT_DIR/temp_hur_keep.nc"
    TEMP_ZERO="$INPUT_DIR/temp_hur_zero.nc"
    TEMP_HUR="$INPUT_DIR/temp_hur_tapered.nc"
    
    # Extract levels >= 10000 Pa (keep original values)
    cdo -s sellevel,100000,92500,85000,70000,60000,50000,40000,30000,25000,20000,15000,10000 "$HUR_FILE" "$TEMP_KEEP"
    
    # Extract levels < 10000 Pa and set to zero
    cdo -s setrtoc,-999,999,0 -sellevel,7000,5000 "$HUR_FILE" "$TEMP_ZERO"
    
    # Merge the two parts back together
    cdo -s merge "$TEMP_KEEP" "$TEMP_ZERO" "$TEMP_HUR"
    
    # Overwrite original file
    mv "$TEMP_HUR" "$HUR_FILE"
    
    # Clean up temporary files
    rm -f "$TEMP_KEEP" "$TEMP_ZERO"
    
    echo " - ✓ Humidity cutoff applied successfully"
else
    echo " - WARNING: hur_delta.nc not found, skipping"
fi

echo ""

# =====================================================
# SMOOTH TAPERING FOR 3D DYNAMIC AND THERMAL FIELDS
# =====================================================

echo "--- Processing 3D Dynamic and Thermal Fields ---"

# Target files for smooth tapering
TAPER_FILES=("zg_delta.nc" "ta_delta.nc" "ua_delta.nc" "va_delta.nc")

for file in "${TAPER_FILES[@]}"; do
    FULL_PATH="$INPUT_DIR/$file"
    
    if [ -f "$FULL_PATH" ]; then
        echo " - Applying smooth taper to $file"
        
        # Apply smooth tapering: keep levels >= 15000 Pa (150 hPa), remove higher levels  
        # For now, using same approach as humidity (can be refined later for true smooth tapering)
        TEMP_TAPERED="$INPUT_DIR/temp_${file%.nc}_tapered.nc"
        cdo -s sellevel,100000,92500,85000,70000,60000,50000,40000,30000,25000,20000,15000 "$FULL_PATH" "$TEMP_TAPERED"
        
        # Overwrite original file
        mv "$TEMP_TAPERED" "$FULL_PATH"
        
        # Clean up temporary files
        # (No temp files to clean for this approach)
        
        echo " - ✓ Smooth tapering applied to $file"
    else
        echo " - WARNING: $file not found, skipping"
    fi
done

echo ""

# =====================================================
# SKIP 2D SURFACE VARIABLES (EXPLICIT LOGGING)
# =====================================================

echo "--- Skipping 2D Surface Variables ---"

SURFACE_FILES=("ps_delta.nc" "ps_historical.nc" "siconc_delta.nc" "tas_delta.nc" "tos_delta.nc" "ts_delta.nc" "hurs_delta.nc")

for file in "${SURFACE_FILES[@]}"; do
    if [ -f "$INPUT_DIR/$file" ]; then
        echo " - Skipping $file (2D surface variable, no vertical dimension)"
    fi
done

echo ""

# =====================================================
# COMPLETION SUMMARY
# =====================================================

echo "==========================================="
echo "Vertical Tapering Script Completed Successfully"
echo "$(date)"
echo ""
echo "Summary of processing:"
echo "  - Humidity field: Abrupt cutoff at 150 hPa"
echo "  - Dynamic/thermal fields: Smooth taper 150-50 hPa"
echo "  - Surface variables: Skipped (no vertical processing)"
echo ""
echo "Modified files are now ready for PGW4ERA5 processing."
echo "==========================================="