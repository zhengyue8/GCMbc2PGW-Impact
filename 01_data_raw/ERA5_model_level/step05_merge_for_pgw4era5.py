#!/usr/bin/env python3
"""
Merge ML and SL files into single file for pgw4era5
"""
import xarray as xr
import numpy as np
import os
import argparse

def merge_era5_files(ml_file, sl_file, output_file):
    """Merge ML and SL files into single pgw4era5 file"""
    
    print("=== Merging ERA5 files for pgw4era5 ===")
    
    # Load datasets
    ds_ml = xr.open_dataset(ml_file)
    ds_sl = xr.open_dataset(sl_file)
    
    # Unify longitude coordinates to 0-360 system (same as ML)
    if ds_sl.lon.min() < 0:
        print("Converting SL longitude from -180/+180 to 0/360 system...")
        new_lon = xr.where(ds_sl.lon < 0, ds_sl.lon + 360, ds_sl.lon)
        ds_sl = ds_sl.assign_coords(lon=new_lon)
    
    # Merge datasets
    ds_merged = xr.merge([ds_ml, ds_sl])
    
    # Add required coordinate variables for pgw4era5
    print("Adding coordinate variables...")
    
    # Add level1 coordinate (half levels) - 138 values for ak/bk coefficients
    if 'level' in ds_merged.dims:
        # Half levels are 0.5, 1.5, 2.5, ..., 137.5 (138 values)
        level1_values = np.arange(0.5, 138.0, 1.0)  # 0.5 to 137.5
        ds_merged['level1'] = xr.DataArray(
            level1_values,
            coords={'level1': level1_values},
            dims=['level1']
        )
    
    # Add soil1 coordinate if needed
    soil_vars = [var for var in ds_merged.data_vars if 'T_SO_' in var or 'SWVL' in var]
    if soil_vars:
        soil_levels = [1, 2, 3, 4]  # 4 soil levels
        ds_merged['soil1'] = xr.DataArray(
            soil_levels,
            coords={'soil1': soil_levels},
            dims=['soil1']
        )
    
    # Create combined T_SO variable (time, soil1, lat, lon)
    if all(var in ds_merged.data_vars for var in ['T_SO_1', 'T_SO_2', 'T_SO_3', 'T_SO_4']):
        print("Creating combined T_SO variable...")
        t_so_layers = []
        for i in range(1, 5):
            t_so_layers.append(ds_merged[f'T_SO_{i}'])
        
        # Stack along new soil1 dimension
        ds_merged['T_SO'] = xr.concat(t_so_layers, dim='soil1')
        ds_merged['T_SO'].attrs.update({
            'long_name': 'Soil temperature (all layers)',
            'units': 'K',
            'standard_name': 'soil_temperature'
        })
    
    # Save merged file
    print(f"Saving merged file: {output_file}")
    os.makedirs(os.path.dirname(output_file), exist_ok=True)
    ds_merged.to_netcdf(output_file)
    
    # Close datasets
    ds_ml.close()
    ds_sl.close()
    
    print("=== Merge completed ===")
    print(f"Output file: {output_file}")
    print(f"Variables: {list(ds_merged.data_vars.keys())}")
    print(f"Dimensions: {dict(ds_merged.sizes)}")
    
    return 0

def main():
    parser = argparse.ArgumentParser(description='Merge ERA5 ML and SL files for PGW4ERA5')
    parser.add_argument('ml_file', help='Input ML file (fixed)')
    parser.add_argument('sl_file', help='Input SL file (fixed)')
    parser.add_argument('output_file', help='Output merged file for PGW4ERA5')
    
    args = parser.parse_args()
    
    if not os.path.exists(args.ml_file):
        print(f"Error: ML file not found: {args.ml_file}")
        return 1
    
    if not os.path.exists(args.sl_file):
        print(f"Error: SL file not found: {args.sl_file}")
        return 1
    
    # Create output directory if needed
    os.makedirs(os.path.dirname(args.output_file), exist_ok=True)
    
    return merge_era5_files(args.ml_file, args.sl_file, args.output_file)

if __name__ == "__main__":
    exit(main()) 