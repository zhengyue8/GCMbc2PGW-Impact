#!/usr/bin/env python3
"""
Test script to merge soil temperature variables in ERA5 files
"""

import xarray as xr
import sys
import os

def merge_soil_temperature(era_file_path):
    """Merge T_SO_1, T_SO_2, T_SO_3, T_SO_4 into T_SO variable"""
    
    print(f"Processing: {era_file_path}")
    
    # Load the ERA5 file
    era_file = xr.open_dataset(era_file_path)
    
    # Check if soil temperature variables exist
    soil_vars = ['T_SO_1', 'T_SO_2', 'T_SO_3', 'T_SO_4']
    existing_vars = [var for var in soil_vars if var in era_file.variables]
    
    print(f"Found soil temperature variables: {existing_vars}")
    
    if len(existing_vars) == 4:
        print(f"  Found all 4 soil temperature variables: {existing_vars}")
        
        # Create soil1 coordinate if it doesn't exist
        if 'soil1' not in era_file.coords:
            era_file['soil1'] = xr.DataArray([1, 2, 3, 4], dims=['soil1'])
        
        # Stack the 4 soil temperature variables into one
        # Ensure dimensions are in correct order: (time, soil1, lat, lon)
        soil_data = xr.concat([
            era_file['T_SO_1'].expand_dims(soil1=1),
            era_file['T_SO_2'].expand_dims(soil1=1),
            era_file['T_SO_3'].expand_dims(soil1=1),
            era_file['T_SO_4'].expand_dims(soil1=1)
        ], dim='soil1').transpose('time', 'soil1', 'lat', 'lon')
        
        # Add the merged variable to the dataset
        era_file['T_SO'] = soil_data
        
        # Copy attributes from T_SO_1 to T_SO
        if 'T_SO_1' in era_file.variables:
            era_file['T_SO'].attrs = era_file['T_SO_1'].attrs.copy()
            era_file['T_SO'].attrs['long_name'] = 'Soil temperature (all layers)'
            era_file['T_SO'].attrs['standard_name'] = 'soil_temperature'
        
        print(f"  Successfully created T_SO variable with shape: {era_file['T_SO'].shape}")
        print(f"  T_SO dimensions: {era_file['T_SO'].dims}")
        
        # Save the modified file to a new file
        output_file = era_file_path.replace('.nc', '_with_T_SO.nc')
        era_file.to_netcdf(output_file)
        era_file.close()
        print(f"  Completed processing: {output_file}")
        return True
    else:
        print(f"  Warning: Only found {len(existing_vars)} soil temperature variables: {existing_vars}")
        era_file.close()
        return False

if __name__ == "__main__":
    # Test with the ERA5 file
    era_file_path = "/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/01_data_raw/ERA5_model_level/201809/20180913/cas20180913000000.nc"
    
    if os.path.exists(era_file_path):
        success = merge_soil_temperature(era_file_path)
        if success:
            print("✓ Soil temperature merging successful!")
        else:
            print("✗ Soil temperature merging failed!")
    else:
        print(f"Error: File not found: {era_file_path}") 