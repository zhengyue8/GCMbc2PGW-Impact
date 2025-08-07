#!/bin/bash

#SBATCH --time=06:00:00
#SBATCH --job-name=era5_postprocess
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --output=era5_postprocess_%j.out
#SBATCH --error=era5_postprocess_%j.err

# ==============================================================================
# ERA5 Auto Post-Processing Pipeline (v2.0)
#
# AUTHOR: Assistant
# DATE: 2024
#
# DESCRIPTION:
#   This script automatically processes ERA5 model level and single level data
#   to create the final cas*.nc files required for PGW4ERA5 integration.
#   It includes comprehensive error checking, logging, and validation.
#
# DEPENDENCIES:
#   - Python environment with required packages (xarray, numpy, etc.)
#   - CDO (Climate Data Operators)
#   - NCO (NetCDF Operators)
#
# USAGE:
#   sbatch era5_auto_postprocess.sh [DATETIME] [INPUT_DIR]
#
# EXAMPLES:
#   sbatch era5_auto_postprocess.sh 2018091300 201809/20180913
#   sbatch era5_auto_postprocess.sh 2018091400 201809/20180914
#
# Usage:
#   sbatch era5_auto_postprocess.sh
# ==============================================================================

# Load project configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$(dirname "$(dirname "${SCRIPT_DIR}")")")"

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

# Python environment (configurable via environment variable)
PYTHON_PATH="${PYTHON_PATH:-${MICROMAMBA_ROOT}/envs/${PYTHON_ENV}/bin/python}"

# Configuration from command-line arguments
DATETIME="${1:-2018091300}" # Default if not provided
INPUT_DIR="${2:-201809/20180913}" # Default if not provided
RESOLUTION="${RESOLUTION:-0.25}"

# Input files (from era5_download.sh)
ML_INPUT_FILE="${INPUT_DIR}/era5_ml_${DATETIME}.nc"
SL_INPUT_FILE="${INPUT_DIR}/era5_sl_${DATETIME}.nc"

# Final output file for PGW4ERA5
FINAL_OUTPUT="${INPUT_DIR}/cas${DATETIME}.nc"

# Log file
LOG_FILE="era5_postprocess_${DATETIME}.log"

# Helper function for logging
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

# Helper function for step headers
print_step() {
    echo ""
    echo "===============================================" | tee -a ${LOG_FILE}
    echo "ERA5 Raw Data Post-Processing: STEP $1: $2" | tee -a ${LOG_FILE}
    echo "===============================================" | tee -a ${LOG_FILE}
}

# Helper function to check file existence and size
check_file() {
    local file=$1
    local min_size_mb=$2
    
    if [ ! -f "$file" ]; then
        log_message "[ERROR] File not found: $file"
        return 1
    fi
    
    local file_size=$(stat -c%s "$file")
    local file_size_mb=$((file_size / 1024 / 1024))
    
    if [ $file_size_mb -lt $min_size_mb ]; then
        log_message "[ERROR] File too small: $file (${file_size_mb}MB < ${min_size_mb}MB)"
        return 1
    fi
    
    log_message "[SUCCESS] File check passed: $file (${file_size_mb}MB)"
    return 0
}

# Start processing
log_message "==============================================="
log_message "ERA5 Post-Processing Pipeline Started"
log_message "==============================================="
log_message "DateTime: ${DATETIME}"
log_message "Input Directory: ${INPUT_DIR}"
log_message "Resolution: ${RESOLUTION}°"
log_message "Python: ${PYTHON_PATH}"
log_message "==============================================="

# Check if input files exist
log_message "Checking input files..."
if ! check_file "$ML_INPUT_FILE" 100; then
    log_message "[FATAL] Model Level input file validation failed"
    exit 1
fi

if ! check_file "$SL_INPUT_FILE" 10; then
    log_message "[FATAL] Single Level input file validation failed"  
    exit 1
fi

# Check if final output file already exists
if check_file "$FINAL_OUTPUT" 150; then
    log_message "[SKIP] Post-processing already completed: $FINAL_OUTPUT"
    log_message "==============================================="
    log_message "ERA5 Post-Processing Pipeline SKIPPED"
    log_message "==============================================="
    exit 0
fi

# Step 1: Compute Geopotential on Model Levels
print_step "1" "Computing Geopotential on Model Levels"
STEP1_OUTPUT="${INPUT_DIR}/era5_ml_with_geopotential_${DATETIME}.nc"

${PYTHON_PATH} step01_compute_geopotential_on_ml.py \
    "$ML_INPUT_FILE" \
    "$SL_INPUT_FILE" \
    -o "$STEP1_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP1_EXIT=$?
if [ $STEP1_EXIT -eq 0 ] && check_file "$STEP1_OUTPUT" 100; then
    log_message "[SUCCESS] Step 1 completed successfully"
else
    log_message "[FAILED] Step 1 failed (exit code: $STEP1_EXIT)"
    exit 1
fi

# Step 2: Add Hybrid Coefficients
print_step "2" "Adding Hybrid Coefficients"
STEP2_OUTPUT="${INPUT_DIR}/era5_ml_with_coeffs_${DATETIME}.nc"

${PYTHON_PATH} step02_add_hybrid_coefficients_to_era5.py \
    --input "$STEP1_OUTPUT" \
    --output "$STEP2_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP2_EXIT=$?
if [ $STEP2_EXIT -eq 0 ] && check_file "$STEP2_OUTPUT" 100; then
    log_message "[SUCCESS] Step 2 completed successfully"
else
    log_message "[FAILED] Step 2 failed (exit code: $STEP2_EXIT)"
    exit 1
fi

# Step 3: Adjust Format for PGW4ERA5
print_step "3" "Adjusting Format for PGW4ERA5 (ML and SL)"
STEP3A_OUTPUT="${INPUT_DIR}/era5_ml_pgw4era5_${DATETIME}.nc"
STEP3B_OUTPUT="${INPUT_DIR}/era5_sl_pgw4era5_${DATETIME}.nc"

${PYTHON_PATH} step03_adjust_format_for_pgw4era5.py \
    "$STEP2_OUTPUT" \
    "$SL_INPUT_FILE" \
    --ml_output "$STEP3A_OUTPUT" \
    --sl_output "$STEP3B_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP3_EXIT=$?
if [ $STEP3_EXIT -eq 0 ] && check_file "$STEP3A_OUTPUT" 100 && check_file "$STEP3B_OUTPUT" 10; then
    log_message "[SUCCESS] Step 3 completed successfully"
else
    log_message "[FAILED] Step 3 failed (exit code: $STEP3_EXIT)"
    exit 1
fi

# Step 4: Fix Relative Humidity and Surface Fields
print_step "4" "Fixing Relative Humidity and Surface Fields"
STEP4A_OUTPUT="${INPUT_DIR}/era5_ml_pgw4era5_${DATETIME}_fixed.nc"
STEP4B_OUTPUT="${INPUT_DIR}/era5_sl_pgw4era5_${DATETIME}_fixed.nc"

${PYTHON_PATH} step04_fix_relhum_and_fis.py \
    "$STEP3A_OUTPUT" \
    "$STEP3B_OUTPUT" \
    "$STEP1_OUTPUT" \
    --ml_output "$STEP4A_OUTPUT" \
    --sl_output "$STEP4B_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP4_EXIT=$?
if [ $STEP4_EXIT -eq 0 ] && check_file "$STEP4A_OUTPUT" 100 && check_file "$STEP4B_OUTPUT" 10; then
    log_message "[SUCCESS] Step 4 completed successfully"
else
    log_message "[FAILED] Step 4 failed (exit code: $STEP4_EXIT)"
    exit 1
fi

# Step 5: Merge ML and SL files
print_step "5" "Merging Model Level and Single Level Files"

${PYTHON_PATH} step05_merge_for_pgw4era5.py \
    "$STEP4A_OUTPUT" \
    "$STEP4B_OUTPUT" \
    "$FINAL_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP5_EXIT=$?
if [ $STEP5_EXIT -eq 0 ] && check_file "$FINAL_OUTPUT" 150; then
    log_message "[SUCCESS] Step 5 completed successfully"
else
    log_message "[FAILED] Step 5 failed (exit code: $STEP5_EXIT)"
    exit 1
fi

# Step 6: Verify Final Format
print_step "6" "Verifying Final PGW4ERA5 Format"

${PYTHON_PATH} step06_verify_pgw4era5_format.py \
    "$FINAL_OUTPUT" \
    2>&1 | tee -a ${LOG_FILE}

STEP6_EXIT=$?
if [ $STEP6_EXIT -eq 0 ]; then
    log_message "[SUCCESS] Step 6 completed successfully"
else
    log_message "[FAILED] Step 6 failed (exit code: $STEP6_EXIT)"
    exit 1
fi

# Final Summary
echo ""
log_message "==============================================="
log_message "ERA5 Post-Processing Pipeline COMPLETED"
log_message "==============================================="
log_message "Final Output: $FINAL_OUTPUT"

if [ -f "$FINAL_OUTPUT" ]; then
    final_size=$(stat -c%s "$FINAL_OUTPUT")
    final_size_mb=$((final_size / 1024 / 1024))
    log_message "[SUCCESS] Final file size: ${final_size_mb}MB"
    
    # Test final file readability
    log_message "Testing final file readability..."
    ${PYTHON_PATH} -c "
import xarray as xr
try:
    ds = xr.open_dataset('$FINAL_OUTPUT')
    print('[SUCCESS] Final file readable!')
    print(f'Dimensions: {dict(ds.sizes)}')
    print(f'Variables: {list(ds.data_vars.keys())}')
    ds.close()
except Exception as e:
    print(f'[ERROR] Final file error: {e}')
    exit(1)
" 2>&1 | tee -a ${LOG_FILE}
    
    if [ $? -eq 0 ]; then
        log_message "[SUCCESS] Final file validation passed"
        log_message "[COMPLETE] ERA5 data is ready for PGW4ERA5 integration"
    else
        log_message "[FAILED] Final file validation failed"
        exit 1
    fi
else
    log_message "[ERROR] Final output file not found"
    exit 1
fi

# =========================================== 
# ENHANCED CLEANUP: Remove intermediate files 
# ===========================================
log_message "Cleaning up intermediate files..."
# Enhanced cleanup with size reporting
INTERMEDIATE_FILES=(
    "$STEP1_OUTPUT"
    "$STEP2_OUTPUT"
    "$STEP3A_OUTPUT"
    "$STEP3B_OUTPUT"
    "$STEP4A_OUTPUT"
    "$STEP4B_OUTPUT"
)

total_size=0
for file in "${INTERMEDIATE_FILES[@]}"; do
    if [ -f "$file" ]; then
        size=$(stat -c%s "$file" 2>/dev/null || echo "0")
        size_mb=$((size / 1024 / 1024))
        total_size=$((total_size + size_mb))
        rm -f "$file"
        log_message "[CLEANUP] Removed: $(basename "$file") (${size_mb}MB)"
    fi
done

log_message "[SUCCESS] Cleanup completed - freed ${total_size}MB of intermediate files"
log_message "[INFO] Retained files: $(basename "$ML_INPUT_FILE"), $(basename "$SL_INPUT_FILE"), $(basename "$FINAL_OUTPUT")"
log_message "[SUCCESS] Cleanup completed"

log_message "==============================================="
log_message "End time: $(date)"
log_message "Log file: ${LOG_FILE}"
log_message "==============================================="

# Self-destruct SLURM logs on success (only in SLURM environment)
if [ ! -z "${SLURM_JOB_ID:-}" ]; then
    log_message "Pipeline successful. Removing SLURM log files..."
    rm -f "era5_postprocess_${SLURM_JOB_ID}.out"
    rm -f "era5_postprocess_${SLURM_JOB_ID}.err"
    rm -f "${LOG_FILE}"
else
    log_message "Pipeline successful. Log file preserved: ${LOG_FILE}"
fi

# ===========================================
