#!/bin/bash

#SBATCH --time=12:00:00
#SBATCH --job-name=era5_download
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=32G
#SBATCH --output=era5_download_%j.out
#SBATCH --error=era5_download_%j.err

# ==============================================================================
# ERA5 Download Script
# Downloads ERA5 Model Level and Single Level data for PGW4ERA5 integration
#
# Configuration via environment variables (optional):
#   DATETIME      - Date/time in YYYYMMDDHH format (default: 2017082200)
#   RESOLUTION    - Horizontal resolution in degrees (default: 0.25)
#   PYTHON_PATH   - Path to Python executable (default: auto-detect)
#   HTTP_PROXY    - HTTP proxy address (default: http://192.168.134.192:8080)
#   HTTPS_PROXY   - HTTPS proxy address (default: same as HTTP_PROXY)
#   OUTPUT_DIR    - Output directory (default: auto-generated from DATETIME)
#   AUTO_POSTPROCESS - Enable auto post-processing (default: true)
#
# Usage:
#   sbatch era5_download.sh
#   
# Or with custom settings:
#   DATETIME=2018010100 RESOLUTION=0.25 sbatch era5_download.sh
# ==============================================================================

# Python environment (auto-detect or use environment variable)
PYTHON_PATH="${PYTHON_PATH:-$(which python)}"
if [ ! -f "$PYTHON_PATH" ]; then
    echo "[ERROR] Python not found. Please set PYTHON_PATH environment variable."
    exit 1
fi

# Proxy settings (configurable via environment variables)
http_proxy="${HTTP_PROXY:-http://192.168.134.192:8080}"
https_proxy="${HTTPS_PROXY:-$http_proxy}"

# Configuration
DATETIME="${1:-${DATETIME:-2018091300}}"
RESOLUTION="${RESOLUTION:-0.25}"

# Auto post-processing option (set to "true" to enable)
AUTO_POSTPROCESS="${AUTO_POSTPROCESS:-true}"

# PGW4ERA5 required Single Level variables (19 variables)
SL_VARIABLES="surface_pressure,skin_temperature,land_sea_mask,sea_ice_cover,2m_temperature,2m_dewpoint_temperature,sea_surface_temperature,soil_temperature_level_1,soil_temperature_level_2,soil_temperature_level_3,soil_temperature_level_4,volumetric_soil_water_layer_1,volumetric_soil_water_layer_2,volumetric_soil_water_layer_3,volumetric_soil_water_layer_4,10m_u_component_of_wind,10m_v_component_of_wind,mean_sea_level_pressure,snow_depth"

# Generate output directory based on datetime
YEAR_MONTH=$(echo $DATETIME | cut -c1-6)
YEAR_MONTH_DAY=$(echo $DATETIME | cut -c1-8)
OUTPUT_DIR="${OUTPUT_DIR:-${YEAR_MONTH}/${YEAR_MONTH_DAY}}"

# Create output directory
mkdir -p "${OUTPUT_DIR}"

echo "==============================================="
echo "ERA5 Complete Download (ML + SL)"
echo "==============================================="
echo "Start time: $(date)"
echo "DateTime: ${DATETIME}"
echo "Output Directory: ${OUTPUT_DIR}"
echo "Output: era5_ml_${DATETIME}.nc + era5_sl_${DATETIME}.nc"
echo "Python: ${PYTHON_PATH}"
echo "Proxy: ${http_proxy}"
echo "==============================================="

# Download Model Level data
echo ""
echo "=== Downloading Model Level data ==="
ML_OUTPUT_FILE="${OUTPUT_DIR}/era5_ml_${DATETIME}.nc"

# Check if file already exists
if [ -f "${ML_OUTPUT_FILE}" ]; then
    ml_size=$(stat -c%s "${ML_OUTPUT_FILE}")
    ml_size_mb=$((ml_size / 1024 / 1024))
    if [ $ml_size_mb -gt 100 ]; then
        echo "[SKIP] Model Level file already exists: ${ml_size_mb} MB"
        ML_EXIT_CODE=0
    else
        echo "[WARNING] Model Level file exists but too small (${ml_size_mb}MB), re-downloading..."
        rm -f "${ML_OUTPUT_FILE}"
        echo "Downloading Model Level data..."
        ${PYTHON_PATH} ERA5-ml_multi.py ${DATETIME} ${ML_OUTPUT_FILE} ${RESOLUTION} ${http_proxy} ${https_proxy}
        ML_EXIT_CODE=$?
    fi
else
    echo "Downloading Model Level data..."
    ${PYTHON_PATH} ERA5-ml_multi.py ${DATETIME} ${ML_OUTPUT_FILE} ${RESOLUTION} ${http_proxy} ${https_proxy}
    ML_EXIT_CODE=$?
fi

if [ $ML_EXIT_CODE -eq 0 ] && [ -f "${ML_OUTPUT_FILE}" ]; then
    ml_size=$(stat -c%s "${ML_OUTPUT_FILE}")
    ml_size_mb=$((ml_size / 1024 / 1024))
    echo "[SUCCESS] Model Level: ${ml_size_mb} MB"
else
    echo "[FAILED] Model Level download failed"
fi

# Download Single Level data
echo ""
echo "=== Downloading Single Level data ==="
SL_OUTPUT_FILE="${OUTPUT_DIR}/era5_sl_${DATETIME}.nc"

# Check if file already exists
if [ -f "${SL_OUTPUT_FILE}" ]; then
    sl_size=$(stat -c%s "${SL_OUTPUT_FILE}")
    sl_size_mb=$((sl_size / 1024 / 1024))
    if [ $sl_size_mb -gt 5 ]; then
        echo "[SKIP] Single Level file already exists: ${sl_size_mb} MB"
        SL_EXIT_CODE=0
    else
        echo "[WARNING] Single Level file exists but too small (${sl_size_mb}MB), re-downloading..."
        rm -f "${SL_OUTPUT_FILE}"
        echo "Downloading Single Level data..."
        ${PYTHON_PATH} ERA5-sl_simple.py ${DATETIME} ${SL_OUTPUT_FILE} ${RESOLUTION} "${SL_VARIABLES}" ${http_proxy} ${https_proxy}
        SL_EXIT_CODE=$?
    fi
else
    echo "Downloading Single Level data..."
    ${PYTHON_PATH} ERA5-sl_simple.py ${DATETIME} ${SL_OUTPUT_FILE} ${RESOLUTION} "${SL_VARIABLES}" ${http_proxy} ${https_proxy}
    SL_EXIT_CODE=$?
fi

if [ $SL_EXIT_CODE -eq 0 ] && [ -f "${SL_OUTPUT_FILE}" ]; then
    sl_size=$(stat -c%s "${SL_OUTPUT_FILE}")
    sl_size_mb=$((sl_size / 1024 / 1024))
    echo "[SUCCESS] Single Level: ${sl_size_mb} MB"
else
    echo "[FAILED] Single Level download failed"
fi

echo ""
echo "==============================================="
echo "Download Summary"
echo "==============================================="
echo "Model Level: ${ML_OUTPUT_FILE}"
echo "Single Level: ${SL_OUTPUT_FILE}"
echo "End time: $(date)"

# Quick file validation
if [ -f "${ML_OUTPUT_FILE}" ] && [ -f "${SL_OUTPUT_FILE}" ]; then
    echo "[SUCCESS] Both files downloaded successfully"
else
    echo "[ERROR] Download incomplete - check individual file status above"
fi

echo ""
echo "==============================================="
echo "Download Phase Completed"
echo "==============================================="

# Auto post-processing
if [ "$AUTO_POSTPROCESS" = "true" ]; then
    echo ""
    echo "==============================================="
    echo "Starting Automated Post-Processing"
    echo "==============================================="
    
    # Check if both files are successfully downloaded
    if [ -f "${ML_OUTPUT_FILE}" ] && [ -f "${SL_OUTPUT_FILE}" ]; then
        echo "[SUCCESS] Both input files available, starting post-processing..."
        
        # Check if running in SLURM environment
        if [ ! -z "${SLURM_JOB_ID:-}" ]; then
            echo "[INFO] Running in SLURM environment, submitting post-processing job..."
            # Submit post-processing job via sbatch
            POSTPROCESS_JOB=$(sbatch era5_auto_postprocess.sh "${DATETIME}" "${OUTPUT_DIR}" | awk '{print $4}')
            
            if [ ! -z "$POSTPROCESS_JOB" ]; then
                echo "[SUCCESS] Post-processing job submitted: ${POSTPROCESS_JOB}"
                echo "Monitor with: squeue -j ${POSTPROCESS_JOB}"
                echo "Check progress: tail -f era5_postprocess_${POSTPROCESS_JOB}.out"
            else
                echo "[FAILED] Failed to submit post-processing job"
            fi
        else
            echo "[INFO] Running in non-SLURM environment, executing post-processing directly..."
            # Execute post-processing directly
            bash era5_auto_postprocess.sh "${DATETIME}" "${OUTPUT_DIR}"
            POSTPROCESS_EXIT=$?
            
            if [ $POSTPROCESS_EXIT -eq 0 ]; then
                echo "[SUCCESS] Post-processing completed successfully"
            else
                echo "[FAILED] Post-processing failed with exit code: $POSTPROCESS_EXIT"
            fi
        fi
    else
        echo "[ERROR] Cannot start post-processing: input files missing"
        echo "   ML file: ${ML_OUTPUT_FILE} $([ -f "${ML_OUTPUT_FILE}" ] && echo "[OK]" || echo "[MISSING]")"
        echo "   SL file: ${SL_OUTPUT_FILE} $([ -f "${SL_OUTPUT_FILE}" ] && echo "[OK]" || echo "[MISSING]")"
    fi
else
    echo ""
    echo "[INFO] Auto post-processing disabled"
    echo "   To enable: set AUTO_POSTPROCESS=\"true\" in this script"
    echo "   Manual run: bash era5_auto_postprocess.sh"
fi

echo ""
echo "==============================================="
echo "ERA5 Download Pipeline Completed"
echo "==============================================="

# Self-destruct SLURM logs on success (only in SLURM environment)
if [ -f "${ML_OUTPUT_FILE}" ] && [ -f "${SL_OUTPUT_FILE}" ]; then
    if [ ! -z "${SLURM_JOB_ID:-}" ]; then
        echo "[INFO] Download successful. Removing SLURM log files..."
        rm -f "era5_download_${SLURM_JOB_ID}.out"
        rm -f "era5_download_${SLURM_JOB_ID}.err"
    else
        echo "[INFO] Download successful. Running in non-SLURM environment."
    fi
fi 