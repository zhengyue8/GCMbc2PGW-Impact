#!/usr/bin/env python3
"""
Adjust ERA5 file format to match pgw4era5 requirements
"""
import xarray as xr
import warnings
warnings.filterwarnings("ignore", category=UserWarning, message=".*rename.*does not create.*index.*")
import numpy as np
import os
import argparse

def adjust_ml_format(input_file, output_file):
    """Adjust Model Level file format"""
    print(f"Processing ML file: {input_file}")
    
    # Load the dataset
    ds = xr.open_dataset(input_file)
    
    # Rename variables to match pgw4era5 requirements
    var_mapping = {
        't': 'T',      # temperature
        'q': 'QV',     # specific humidity  
        'u': 'U',      # u-wind
        'v': 'V',      # v-wind
        'zg': 'PHI'    # geopotential
    }
    
    # Rename variables
    ds = ds.rename_vars(var_mapping)
    
    # Rename dimensions to match pgw4era5 requirements
    dim_mapping = {
        'valid_time': 'time',
        'model_level': 'level',
        'latitude': 'lat', 
        'longitude': 'lon'
    }
    
    # Rename dimensions
    ds = ds.rename_dims(dim_mapping)
    
    # Rename coordinate variables
    ds = ds.rename({'valid_time': 'time', 'latitude': 'lat', 'longitude': 'lon'})
    
    # Add missing variables that pgw4era5 expects
    # We need to calculate relative humidity from specific humidity
    # This is a simplified calculation - in practice you might need more accurate method
    print("Calculating relative humidity from specific humidity...")
    
    # For now, we'll create a placeholder RELHUM variable
    # In practice, this should be calculated properly from T, QV, and pressure
    ds['RELHUM'] = ds['QV'] * 0.0 + 80.0  # Placeholder - needs proper calculation
    
    # Save the adjusted file
    ds.to_netcdf(output_file)
    ds.close()
    print(f"ML file saved as: {output_file}")

def adjust_sl_format(input_file, output_file):
    """Adjust Single Level file format"""
    print(f"Processing SL file: {input_file}")
    
    # Load the dataset
    ds = xr.open_dataset(input_file)
    
    # Rename variables to match pgw4era5 requirements
    var_mapping = {
        'sp': 'PS',           # surface pressure
        'skt': 'T_SKIN',      # skin temperature
        'lsm': 'FR_LAND',     # land sea mask
        'siconc': 'FR_SEA_ICE', # sea ice concentration
        't2m': 'T2M',         # 2m temperature
        'd2m': 'D2M',         # 2m dewpoint
        'sst': 'SST',         # sea surface temperature
        'stl1': 'T_SO_1',     # soil temperature level 1
        'stl2': 'T_SO_2',     # soil temperature level 2
        'stl3': 'T_SO_3',     # soil temperature level 3
        'stl4': 'T_SO_4',     # soil temperature level 4
        'swvl1': 'SWVL1',     # soil water volume level 1
        'swvl2': 'SWVL2',     # soil water volume level 2
        'swvl3': 'SWVL3',     # soil water volume level 3
        'swvl4': 'SWVL4',     # soil water volume level 4
        'u10': 'U10',         # 10m u-wind
        'v10': 'V10',         # 10m v-wind
        'msl': 'MSL',         # mean sea level pressure
        'sd': 'SD'            # snow depth
    }
    
    # Rename variables
    ds = ds.rename_vars(var_mapping)
    
    # Rename dimensions to match pgw4era5 requirements
    dim_mapping = {
        'valid_time': 'time',
        'latitude': 'lat',
        'longitude': 'lon'
    }
    
    # Rename dimensions
    ds = ds.rename_dims(dim_mapping)
    
    # Rename coordinate variables
    ds = ds.rename({'valid_time': 'time', 'latitude': 'lat', 'longitude': 'lon'})
    
    # Add missing variables that pgw4era5 expects
    # We need to add FIS (surface geopotential) - this should come from the original ERA5 data
    # For now, we'll create a placeholder
    print("Adding surface geopotential (FIS)...")
    ds['FIS'] = ds['PS'] * 0.0 + 0.0  # Placeholder - needs proper value
    
    # Save the adjusted file
    ds.to_netcdf(output_file)
    ds.close()
    print(f"SL file saved as: {output_file}")

def main():
    parser = argparse.ArgumentParser(description='Adjust ERA5 format for PGW4ERA5')
    parser.add_argument('ml_input', help='Input ML file with coefficients')
    parser.add_argument('sl_input', help='Input SL file')
    parser.add_argument('--ml_output', help='Output ML file for PGW4ERA5')
    parser.add_argument('--sl_output', help='Output SL file for PGW4ERA5')
    
    args = parser.parse_args()
    
    # Set default output names if not provided
    if not args.ml_output:
        args.ml_output = args.ml_input.replace('.nc', '_pgw4era5.nc')
    if not args.sl_output:
        args.sl_output = args.sl_input.replace('.nc', '_pgw4era5.nc')
    
    # Check if input files exist
    if not os.path.exists(args.ml_input):
        print(f"Error: ML input file not found: {args.ml_input}")
        return 1
    
    if not os.path.exists(args.sl_input):
        print(f"Error: SL input file not found: {args.sl_input}")
        return 1
    
    # Process files
    adjust_ml_format(args.ml_input, args.ml_output)
    adjust_sl_format(args.sl_input, args.sl_output)
    
    print("\n=== Format adjustment completed ===")
    print(f"ML file: {args.ml_output}")
    print(f"SL file: {args.sl_output}")
    print("\nNote: Some variables (RELHUM, FIS) are placeholders and need proper calculation!")
    
    return 0

if __name__ == "__main__":
    exit(main()) 