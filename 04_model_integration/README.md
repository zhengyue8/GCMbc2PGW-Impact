# Step 4: Model Integration

This step converts PGW-modified ERA5 files from NetCDF format back to GRIB format for maximum compatibility with numerical weather prediction (NWP) models.

## Overview

After step 3 generates PGW-modified ERA5 data in NetCDF format, step 4 converts these files to GRIB format, which is the standard format expected by most NWP models including:

- **WRF** (Weather Research and Forecasting)
- **MPAS** (Model for Prediction Across Scales)
- **CPAS** (Climate Prediction Across Scales)
- **COSMO** (Consortium for Small-scale Modeling)
- **ICON** (Icosahedral Nonhydrostatic)

## Usage

### Quick Start

Run the complete step 4 conversion:

```bash
./convert_pgw_to_grib.sh
```

### Prerequisites

- Step 3 must be completed successfully
- PGW-modified NetCDF files in `03_pgw4era5_integration/work/pgw_era5_output/`
- CDO (Climate Data Operators) installed in the environment

## Input and Output

### Input Files
```
03_pgw4era5_integration/work/pgw_era5_output/
├── era5_pl_0p25_2018092100_pgw.nc    # PGW-modified pressure level data
├── era5_sl_0p25_2018092100_pgw.nc    # PGW-modified surface level data
└── ...                               # All other PGW-modified ERA5 files
```

### Output Files
```
04_model_integration/grib_output/
├── era5_pl_0p25_2018092100_pgw.grib  # GRIB format for NWP models
├── era5_sl_0p25_2018092100_pgw.grib  # Ready for direct use
└── ...                               # All converted GRIB files
```

## Using the Output with NWP Models

### WRF Integration

The converted GRIB files can be used directly with WRF preprocessing system:

```bash
# Use the PGW GRIB files instead of original ERA5
ln -sf /path/to/04_model_integration/grib_output/*.grib ./DATA/
./ungrib.exe
./metgrid.exe
./real.exe
./wrf.exe
```

### MPAS Integration

For MPAS, you can use the GRIB files to create initial and boundary conditions:

```bash
# Convert GRIB to MPAS format
./init_atmosphere_model
# with PGW GRIB files as input
```

### CPAS Integration

CPAS can directly ingest the GRIB files as boundary conditions for regional simulations.

## Technical Details

### Conversion Process

The script uses CDO (Climate Data Operators) to convert from NetCDF to GRIB:

```bash
cdo -f grb -setgridtype,regular input.nc output.grib
```

### Grid Specifications

- **Resolution**: 0.25° × 0.25° (same as original ERA5)
- **Domain**: Global coverage
- **Vertical levels**: 37 pressure levels (standard ERA5 levels)
- **Variables**: All standard atmospheric variables (temperature, winds, humidity, etc.)

### File Naming Convention

The output GRIB files maintain the same naming convention as the input NetCDF files, only changing the extension:

```
era5_pl_0p25_YYYYMMDDHH_pgw.nc  →  era5_pl_0p25_YYYYMMDDHH_pgw.grib
```

## Quality Control

The conversion script includes basic quality checks:
- Verifies input files exist
- Reports conversion success/failure for each file
- Maintains file metadata and attributes where possible

## Next Steps

After completing step 4, researchers can:

1. **Run NWP simulations** using the PGW-modified ERA5 data as initial/boundary conditions
2. **Compare results** with simulations using original ERA5 data
3. **Analyze differences** to understand climate change impacts on extreme weather events
4. **Generate high-resolution projections** of future extreme events

## Troubleshooting

### Common Issues

1. **No input files found**: Ensure step 3 completed successfully
2. **CDO conversion errors**: Check that all required variables are present in NetCDF files
3. **Large file sizes**: GRIB files may be smaller than NetCDF due to compression

### Getting Help

For technical issues or questions about using the converted data with specific NWP models, please refer to the respective model documentation or contact the development team.

## References

- CDO Documentation: https://code.mpimet.mpg.de/projects/cdo
- WRF User Guide: https://www2.mmm.ucar.edu/wrf/users/
- MPAS Documentation: https://mpas-dev.github.io/
