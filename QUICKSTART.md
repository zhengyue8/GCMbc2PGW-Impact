# Quick Start Guide

Get up and running with the Climate Scenario Replayer in minutes!

## Prerequisites

Before starting, ensure you have:

- [Installation completed](INSTALL.md)
- CDO (Climate Data Operators) installed
- Python 3.8+ with required packages
- Git LFS initialized
- At least 10GB free disk space

## Quick Setup

### 1. Clone and Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/climate-scenario-replayer.git
cd climate-scenario-replayer

# Initialize Git LFS and pull large files
git lfs install
git lfs pull

# Activate Python environment (if using virtual environment)
source pgw4era5_env/bin/activate
```

### 2. Verify Installation

```bash
# Quick verification
python -c "import xarray, netCDF4; print('Python dependencies OK')"
cdo --version
git --version

# Expected output: All tools available
```

### 3. Configure Your Environment

```bash
# Copy and edit configuration
cp 03_pgw4era5_integration/config_pgw.sh.example 03_pgw4era5_integration/config_pgw.sh
nano 03_pgw4era5_integration/config_pgw.sh
```

## Running Your First PGW Experiment

### Option 1: Complete Pipeline (Recommended)

Run the entire workflow from start to finish:

```bash
# Execute the main pipeline
bash pgw4era5_integration_pipeline.sh
```

This will:
1. Download and prepare ERA5 data
2. Calculate climate deltas from GCMbc data
3. Apply deltas to ERA5 using PGW4ERA5
4. Generate PGW-modified ERA5 files
5. Validate the results

### Option 2: Step-by-Step Execution

If you prefer to run steps individually:

```bash
# Step 1: Download ERA5 data
cd 01_data_raw/ERA5_model_level/
bash era5_download.sh

# Step 2: Calculate deltas
cd ../../02_calculate_deltas/
bash calculate_deltas.sh

# Step 3: Apply PGW methodology
cd ../03_pgw4era5_integration/
bash run_pgw4era5.sh

# Step 4: Validate results
cd ../04_model_validation/
python pgw_validation_analysis.py
```

## Expected Output

After successful execution, you should have:

```
03_pgw4era5_integration/output_pgw/
├── 2017082200/                    # Typhoon Hato case
│   ├── cas2017082200.nc          # PGW-modified ERA5 file
│   └── validation_results.nc     # Validation data
└── 2018091300/                    # Typhoon Mangkhut case
    ├── cas2018091300.nc          # PGW-modified ERA5 file
    └── validation_results.nc     # Validation data
```

## Monitoring Progress

### Check Pipeline Status

```bash
# View real-time logs
tail -f pipeline.log

# Check specific step status
grep "STEP" pipeline.log
```

### Verify Results

```bash
# Check file sizes (should be ~150MB each)
ls -lh 03_pgw4era5_integration/output_pgw/*/cas*.nc

# Validate NetCDF files
ncdump -h 03_pgw4era5_integration/output_pgw/2017082200/cas2017082200.nc
```

## Customization

### Modify Climate Scenario

Edit `02_calculate_deltas/calculate_deltas.sh`:

```bash
# Change scenario (default: ssp585)
SCENARIO="ssp245"  # or ssp126, ssp370, ssp585

# Change time period
HISTORICAL_PERIOD="1985-2014"
FUTURE_PERIOD="2071-2100"
```

### Adjust PGW Parameters

Edit `03_pgw4era5_integration/config_pgw.sh`:

```bash
# Modify PGW application parameters
PGW_APPLICATION_METHOD="additive"  # or multiplicative
SMOOTHING_FACTOR="0.1"
```

## Example Use Cases

### Case Study 1: Typhoon Hato (2017)

```bash
# Focus on specific typhoon case
export ERA5_CASE="2017082200"
bash pgw4era5_integration_pipeline.sh
```

### Case Study 2: Typhoon Mangkhut (2018)

```bash
# Focus on specific typhoon case
export ERA5_CASE="2018091300"
bash pgw4era5_integration_pipeline.sh
```

### Custom Time Period

```bash
# Modify time period in configuration
sed -i 's/2017082200/2017091500/g' 03_pgw4era5_integration/config_pgw.sh
bash pgw4era5_integration_pipeline.sh
```

## Troubleshooting Quick Fixes

### Common Issues

| Issue | Quick Fix |
|-------|-----------|
| CDO not found | `sudo apt install cdo` |
| Python import error | `source pgw4era5_env/bin/activate` |
| Git LFS files missing | `git lfs pull` |
| Permission denied | `chmod +x *.sh` |
| Out of disk space | Check with `df -h` |

### Reset and Restart

```bash
# Restart pipeline
bash pgw4era5_integration_pipeline.sh
```

## Next Steps

After successful execution:

1. **Review Results**: Check output files in `03_pgw4era5_integration/output_pgw/`
2. **Validate**: Run validation scripts in `04_model_validation/`
3. **Integrate**: Use PGW files with your regional climate model
4. **Analyze**: Perform detailed analysis of climate change impacts

## Need Help?

- **Documentation**: [Full User Guide](docs/user_guide.md)
- **Issues**: [GitHub Issues](https://github.com/yourusername/climate-scenario-replayer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/climate-scenario-replayer/discussions)

---

**Note**: Keep the pipeline log file for debugging and documentation purposes. It contains detailed information about each step's execution. 