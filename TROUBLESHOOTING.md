# Troubleshooting Guide

This guide helps you resolve common issues when using the Climate Scenario Replayer project.

## Quick Diagnosis

### Check System Status

```bash
# Check system resources
df -h                    # Disk space
free -h                  # Memory usage
nproc                    # CPU cores

# Check software versions
cdo --version           # CDO version
python --version        # Python version
git --version           # Git version
git lfs version         # Git LFS version
```

### Verify Installation

```bash
# Run installation verification
./test_installation.sh

# Check Python environment
python -c "import xarray, netCDF4, PGW4ERA5; print('All OK')"
```

## Common Issues and Solutions

### 1. Installation Issues

#### CDO Not Found
**Error**: `command not found: cdo`

**Solutions**:
```bash
# Ubuntu/Debian
sudo apt update && sudo apt install cdo

# CentOS/RHEL
sudo yum install epel-release
sudo yum install cdo

# Check installation
which cdo
cdo --version
```

#### Python Import Errors
**Error**: `ModuleNotFoundError: No module named 'xarray'`

**Solutions**:
```bash
# Activate virtual environment
source pgw4era5_env/bin/activate

# Reinstall dependencies
pip install -r requirements.txt --force-reinstall

# Check installation
python -c "import xarray; print(xarray.__version__)"
```

#### Git LFS Issues
**Error**: `Git LFS not initialized`

**Solutions**:
```bash
# Initialize Git LFS
git lfs install

# Pull LFS files
git lfs pull

# Verify LFS files
git lfs ls-files
```

### 2. Pipeline Execution Issues

#### Permission Denied
**Error**: `Permission denied: ./script.sh`

**Solutions**:
```bash
# Fix permissions
chmod +x *.sh
chmod +x scripts/*.sh
chmod +x 03_pgw4era5_integration/*.sh

# Check ownership
ls -la *.sh
```

#### File Not Found
**Error**: `No such file or directory: config_pgw.sh`

**Solutions**:
```bash
# Check if file exists
ls -la 03_pgw4era5_integration/

# Copy template if missing
cp 03_pgw4era5_integration/config_pgw.sh.example 03_pgw4era5_integration/config_pgw.sh

# Edit configuration
nano 03_pgw4era5_integration/config_pgw.sh
```

#### Out of Disk Space
**Error**: `No space left on device`

**Solutions**:
```bash
# Check disk usage
df -h

# Clean temporary files
rm -rf 03_pgw4era5_integration/work/tmp/*
rm -rf 01_data_raw/ERA5_model_level/tmp/*

# Clean old log files
find . -name "*.log" -mtime +7 -delete
```

### 3. Data Processing Issues

#### NetCDF File Corruption
**Error**: `NetCDF: Unknown file format`

**Solutions**:
```bash
# Check file integrity
ncdump -h filename.nc

# Try to repair with CDO
cdo copy corrupted_file.nc repaired_file.nc

# Verify file
ncdump -h repaired_file.nc
```

#### Memory Issues
**Error**: `MemoryError` or `Killed`

**Solutions**:
```bash
# Check available memory
free -h

# Reduce processing chunk size
export CDO_CHUNK_SIZE=1000

# Process in smaller batches
# Modify scripts to process data in chunks
```

#### CDO Processing Errors
**Error**: `cdo: ERROR no variables fit criteria for processing`

**Solutions**:
```bash
# Check variable names
ncdump -v variable_name file.nc

# List all variables
cdo showname file.nc

# Check file structure
cdo sinfo file.nc
```

### 4. ERA5 Download Issues

#### Download Failures
**Error**: `Download failed: Connection timeout`

**Solutions**:
```bash
# Check internet connection
ping -c 3 cds.climate.copernicus.eu

# Retry with different settings
export CDS_TIMEOUT=300
export CDS_RETRY=3

# Manual download
# Use CDS web interface for specific files
```

#### Authentication Issues
**Error**: `Authentication failed`

**Solutions**:
```bash
# Check CDS API key
cat ~/.cdsapirc

# Regenerate API key
# Visit: https://cds.climate.copernicus.eu/user
# Download new .cdsapirc file
```

### 5. PGW4ERA5 Integration Issues

#### Dimension Mismatch
**Error**: `Dimensions do not match`

**Solutions**:
```bash
# Check file dimensions
ncdump -h era5_file.nc
ncdump -h delta_file.nc

# Regrid to match
cdo remapbil,era5_file.nc delta_file.nc regridded_delta.nc
```

#### Variable Not Found
**Error**: `Variable 'tas' not found`

**Solutions**:
```bash
# List available variables
cdo showname file.nc

# Check variable mapping
cat PGW4ERA5/settings.py

# Add missing variable or update mapping
```

### 6. Validation Issues

#### Validation Script Errors
**Error**: `Validation failed: data mismatch`

**Solutions**:
```bash
# Check input data
python -c "import xarray as xr; ds=xr.open_dataset('file.nc'); print(ds)"

# Verify data ranges
cdo info file.nc

# Check for NaN values
cdo info -s file.nc
```

## Advanced Troubleshooting

### Debug Mode

Enable debug output:

```bash
# Set debug environment variables
export DEBUG=1
export VERBOSE=1

# Run pipeline with debug output
bash -x pgw4era5_integration_pipeline.sh
```

### Log Analysis

```bash
# Check recent errors
grep -i error pipeline.log

# Check specific step
grep "STEP 3" pipeline.log

# Monitor real-time
tail -f pipeline.log
```

### Performance Issues

#### Slow Processing
**Solutions**:
```bash
# Check CPU usage
htop

# Optimize CDO settings
export CDO_THREADS=4
export CDO_CHUNK_SIZE=1000

# Use parallel processing
cdo -P 4 copy input.nc output.nc
```

#### Memory Optimization
**Solutions**:
```bash
# Reduce memory usage
export CDO_CHUNK_SIZE=500

# Process in smaller chunks
# Split large files before processing
cdo split input.nc output_prefix
```

## Diagnostic Scripts

### System Check Script

Create `check_system.sh`:

```bash
#!/bin/bash
echo "=== System Check ==="
echo "Disk space:"
df -h .
echo "Memory:"
free -h
echo "CPU:"
nproc
echo "Software versions:"
cdo --version
python --version
git --version
```

### Data Validation Script

Create `validate_data.sh`:

```bash
#!/bin/bash
echo "=== Data Validation ==="
for file in *.nc; do
    echo "Checking $file..."
    ncdump -h "$file" > /dev/null && echo "OK" || echo "ERROR"
done
```

## Getting Help

### Before Asking for Help

1. **Check this guide** for your specific error
2. **Search existing issues** on GitHub
3. **Gather information**:
   - Error messages
   - System information
   - Steps to reproduce
   - Log files

### Information to Include

When reporting issues, include:

```bash
# System information
uname -a
cat /etc/os-release
python --version
cdo --version

# Error details
tail -n 50 pipeline.log
ls -la *.nc
df -h
```

### Contact Information

- **GitHub Issues**: [Create new issue](https://github.com/yourusername/climate-scenario-replayer/issues)
- **GitHub Discussions**: [Ask question](https://github.com/yourusername/climate-scenario-replayer/discussions)
- **Email**: For sensitive issues

## Recovery Procedures

### Reset Pipeline

```bash
# Clean intermediate files
./clean_intermediate.sh

# Reset to clean state
git checkout -- .
git clean -fd

# Restart pipeline
bash pgw4era5_integration_pipeline.sh
```

### Rebuild Environment

```bash
# Remove virtual environment
rm -rf pgw4era5_env

# Recreate environment
python3 -m venv pgw4era5_env
source pgw4era5_env/bin/activate
pip install -r requirements.txt
```

### Data Recovery

```bash
# Check for backup files
find . -name "*.backup" -o -name "*.bak"

# Restore from backup
cp file.nc.backup file.nc

# Re-download if necessary
bash era5_download.sh
```

---

**Note**: This troubleshooting guide is updated regularly. For the latest solutions, check the [GitHub Issues](https://github.com/yourusername/climate-scenario-replayer/issues) page. 