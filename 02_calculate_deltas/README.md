# Phase 2: Delta Calculation

This directory contains scripts and tools for calculating climate change deltas (Δ) from bias-corrected CMIP6 data (GCMbc).

## Overview

The delta calculation phase processes raw GCMbc data to generate standardized climate change signals that will be applied to ERA5 reanalysis data in the PGW methodology.

## What are Climate Deltas?

Climate deltas represent the difference between future and historical climate conditions:

```
Δ = Future_Climate - Historical_Climate
```

These deltas capture:
- **Temperature changes** (tas, ta, ts)
- **Humidity changes** (hurs, hur)
- **Wind changes** (ua, va)
- **Pressure changes** (ps)
- **Sea surface temperature changes** (tos)

## Directory Structure

```
02_calculate_deltas/
├── calculate_deltas.sh          # Main automation script
├── deltas_raw/                  # Raw delta files (Git LFS)
│   └── 201809/20180913/        # Organized by time period
│       ├── tas_delta.nc        # Temperature delta
│       ├── hurs_delta.nc       # Humidity delta
│       ├── ua_delta.nc         # Zonal wind delta
│       ├── va_delta.nc         # Meridional wind delta
│       ├── ps_delta.nc         # Surface pressure delta
│       ├── ta_delta.nc         # Air temperature delta
│       ├── ts_delta.nc         # Surface temperature delta
│       ├── tos_delta.nc        # Sea surface temperature delta
│       └── zg_delta.nc         # Geopotential height delta
├── work/                        # Working directory
│   ├── merged_data/            # Merged GCMbc data
│   ├── climatologies/          # Calculated climatologies
│   └── deltas/                 # Final delta files
└── README.md                   # This file
```

## Quick Start

### Automated Execution

```bash
# Run the complete delta calculation
bash calculate_deltas.sh
```

### Step-by-Step Execution

```bash
# 1. Prepare data
python prepare_gcmbc_data.py

# 2. Calculate climatologies
python calculate_climatologies.py

# 3. Compute deltas
python compute_deltas.py

# 4. Validate results
python validate_deltas.py
```

## Configuration

### Main Configuration

Edit `calculate_deltas.sh` to customize:

```bash
# Climate scenarios
SCENARIO="ssp585"              # ssp126, ssp245, ssp370, ssp585

# Time periods
HISTORICAL_PERIOD="1985-2014"
FUTURE_PERIOD="2071-2100"

# Variables to process
VARIABLES=("tas" "hurs" "ua" "va" "ps" "ta" "ts" "tos" "zg")

# Output resolution
TARGET_RESOLUTION="0.25"       # degrees
```

### Input Data Requirements

The script expects GCMbc data in `01_data_raw/GCMbc_raw_data/`:

```
GCMbc_raw_data/
├── ssp585/                    # Scenario data
│   ├── tas/                   # Temperature data
│   ├── hurs/                  # Humidity data
│   └── ...                    # Other variables
└── historical/                # Historical data
    ├── tas/
    ├── hurs/
    └── ...
```

## Processing Steps

### 1. Data Preparation

- **Merging**: Combine multiple GCMbc files
- **Regridding**: Interpolate to target resolution
- **Quality Control**: Check for missing data and outliers

### 2. Climatology Calculation

- **Monthly Means**: Compute monthly climatologies
- **Seasonal Means**: Calculate seasonal averages
- **Annual Means**: Generate annual climatologies

### 3. Delta Computation

- **Difference Calculation**: Δ = Future - Historical
- **Smoothing**: Apply spatial and temporal smoothing
- **Validation**: Check physical consistency

### 4. Output Generation

- **NetCDF Format**: Standard climate data format
- **Metadata**: Include comprehensive attributes
- **Documentation**: Generate processing logs

## Output Files

### Delta Files

Each variable produces a delta file with:

- **Dimensions**: time, lat, lon
- **Variables**: delta values
- **Attributes**: Processing metadata
- **Units**: Standard climate units

### Example Output

```bash
# Check delta file structure
ncdump -h deltas_raw/201809/20180913/tas_delta.nc

# View delta statistics
cdo info deltas_raw/201809/20180913/tas_delta.nc
```

## Validation

### Quality Checks

The script performs automatic validation:

- **Range Checks**: Ensure deltas are physically reasonable
- **Consistency Checks**: Verify spatial and temporal coherence
- **Completeness Checks**: Confirm no missing data

### Manual Validation

```bash
# Check temperature deltas (should be positive for warming)
cdo info deltas_raw/201809/20180913/tas_delta.nc

# Verify spatial patterns
python plot_delta_patterns.py tas_delta.nc
```

## Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| Missing input data | Check `01_data_raw/GCMbc_raw_data/` |
| Memory errors | Reduce chunk size in processing |
| CDO errors | Verify CDO installation and version |
| File permission errors | Check file permissions |

### Debug Mode

```bash
# Enable debug output
export DEBUG=1
bash calculate_deltas.sh
```

## Performance Optimization

### Memory Management

```bash
# Set CDO memory limits
export CDO_CHUNK_SIZE=1000
export CDO_THREADS=4
```

### Parallel Processing

```bash
# Enable parallel processing
export PARALLEL_JOBS=4
bash calculate_deltas.sh
```

## Integration

### Next Steps

After delta calculation:

1. **PGW4ERA5 Integration**: Use deltas in `03_pgw4era5_integration/`
2. **Validation**: Check results in `04_model_validation/`
3. **Analysis**: Perform detailed climate impact analysis

### File Dependencies

- **Input**: GCMbc data from `01_data_raw/`
- **Output**: Delta files for `03_pgw4era5_integration/`
- **Validation**: Results for `04_model_validation/`

## References

- **GCMbc Dataset**: [Documentation](https://gcmbc.readthedocs.io/)
- **CDO Manual**: [Climate Data Operators](https://code.mpimet.mpg.de/projects/cdo)
- **NetCDF Format**: [Documentation](https://www.unidata.ucar.edu/software/netcdf/)

## Support

For issues with delta calculation:

- Check the [Troubleshooting Guide](../TROUBLESHOOTING.md)
- Search [GitHub Issues](https://github.com/yourusername/climate-scenario-replayer/issues)
- Review processing logs in `work/logs/`

---

**Note**: This phase is critical for the PGW methodology. Ensure all deltas are physically consistent and properly validated before proceeding to the next phase.
