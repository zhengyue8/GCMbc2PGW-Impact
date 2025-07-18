#!/bin/bash

#SBATCH --time=6:00:00
#SBATCH --job-name=era5_simple_test
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
#SBATCH --output=era5_simple_test_%j.out
#SBATCH --error=era5_simple_test_%j.err

PYTHON_PATH="/EM/zhengyue/micromamba/envs/pgw4era5/bin/python"

# Proxy settings
http_proxy="http://192.168.134.192:8080"
https_proxy="${http_proxy}"

# Test configuration - just one timestep, one variable
DATETIME="2018091300"
PARAM_CODE="130"  # temperature
RESOLUTION="0.25"

# Create output directory
mkdir -p "201809/20180913"
OUTPUT_FILE="201809/20180913/era5_ml_temperature_simple_${DATETIME}.nc"

echo "==============================================="
echo "ERA5 Simple Model Level Test"
echo "==============================================="
echo "Start time: $(date)"
echo "DateTime: ${DATETIME}"
echo "Parameter: ${PARAM_CODE} (temperature)"
echo "Output: ${OUTPUT_FILE}"
echo "Python: ${PYTHON_PATH}"
echo "==============================================="

# Run the simple downloader
${PYTHON_PATH} ERA5-ml_simple.py \
    ${DATETIME} \
    ${OUTPUT_FILE} \
    ${RESOLUTION} \
    ${PARAM_CODE} \
    ${http_proxy} \
    ${https_proxy}

EXIT_CODE=$?

echo "==============================================="
echo "Download completed with exit code: ${EXIT_CODE}"
echo "End time: $(date)"

if [ -f "${OUTPUT_FILE}" ]; then
    file_size=$(stat -c%s "${OUTPUT_FILE}")
    echo "Output file size: $((file_size / 1024 / 1024)) MB"
    
    # Try to read with xarray
    echo "Testing file readability..."
    ${PYTHON_PATH} -c "
import xarray as xr
try:
    ds = xr.open_dataset('${OUTPUT_FILE}', engine='h5netcdf')
    print(f'✅ File readable! Dimensions: {dict(ds.sizes)}')
    if 'hybrid' in ds.sizes:
        print(f'✅ Hybrid levels: {ds.sizes[\"hybrid\"]}')
    ds.close()
except Exception as e:
    print(f'❌ Cannot read file: {e}')
"
else
    echo "❌ Output file not created"
fi

echo "==============================================="
