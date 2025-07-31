#!/usr/bin/env python3
"""
Fix RELHUM and FIS data for pgw4era5 format
"""
import xarray as xr
import numpy as np
import argparse
import os

def calculate_relative_humidity(T, QV, PS):
    """
    Calculate relative humidity from temperature, specific humidity, and surface pressure
    T: temperature in K
    QV: specific humidity in kg/kg
    PS: surface pressure in Pa
    Returns: relative humidity in %
    """
    # Constants
    Rd = 287.05  # J/kg/K (dry air gas constant)
    Rv = 461.51  # J/kg/K (water vapor gas constant)
    eps = Rd / Rv  # 0.622
    
    # Calculate pressure at each level (simplified - using surface pressure)
    # In practice, you should calculate pressure at each model level
    P = PS.values.reshape(1, 1, PS.shape[1], PS.shape[2])
    
    # Calculate saturation vapor pressure (Magnus formula)
    # es = 6.1094 * exp(17.625 * (T - 273.15) / (T - 30.11))
    T_celsius = T.values - 273.15
    es = 6.1094 * np.exp(17.625 * T_celsius / (T_celsius + 243.04)) * 100  # Convert to Pa
    
    # Calculate saturation specific humidity
    qs = eps * es / (P - (1 - eps) * es)
    
    # Calculate relative humidity
    RH = (QV.values / qs) * 100
    
    # Clip to reasonable range
    RH = np.clip(RH, 0, 100)
    
    return RH

def extract_surface_geopotential(zg_3d):
    """
    Extract surface geopotential from 3D geopotential
    Use the first level (surface level)
    """
    return zg_3d.isel(model_level=0)

def fix_pgw4era5_files(ml_file, sl_file, zg_3d_file, ml_output=None, sl_output=None):
    """Fix RELHUM and FIS in pgw4era5 files"""
    
    print("=== Fixing RELHUM and FIS data ===")
    
    if ml_output is None:
        ml_output = ml_file.replace('.nc', '_fixed.nc')
    if sl_output is None:
        sl_output = sl_file.replace('.nc', '_fixed.nc')
    
    # Load datasets
    ds_ml = xr.open_dataset(ml_file)
    ds_sl = xr.open_dataset(sl_file)
    ds_zg = xr.open_dataset(zg_3d_file)
    
    print("1. Calculating relative humidity...")
    # Calculate relative humidity
    RH = calculate_relative_humidity(ds_ml.T, ds_ml.QV, ds_sl.PS)
    
    # Create DataArray with proper coordinates
    ds_ml['RELHUM'] = xr.DataArray(
        RH,
        coords=ds_ml.T.coords,
        dims=ds_ml.T.dims,
        attrs={'units': '%', 'long_name': 'Relative humidity'}
    )
    
    print("2. Extracting surface geopotential...")
    # Extract surface geopotential
    FIS = extract_surface_geopotential(ds_zg.zg)
    
    # Create DataArray with proper coordinates
    ds_sl['FIS'] = xr.DataArray(
        FIS.values,
        coords=ds_sl.PS.coords,
        dims=ds_sl.PS.dims,
        attrs={'units': 'm2 s-2', 'long_name': 'Surface geopotential'}
    )
    
    # Save fixed files
    print("3. Saving fixed files...")
    ds_ml.to_netcdf(ml_output)
    ds_sl.to_netcdf(sl_output)
    
    # Close datasets
    ds_ml.close()
    ds_sl.close()
    ds_zg.close()
    
    print("=== Fix completed ===")
    print(f"Fixed ML file: {ml_output}")
    print(f"Fixed SL file: {sl_output}")
    
    return 0

def main():
    parser = argparse.ArgumentParser(description='Fix RELHUM and FIS data for PGW4ERA5')
    parser.add_argument('ml_file', help='Input ML file (PGW4ERA5 format)')
    parser.add_argument('sl_file', help='Input SL file (PGW4ERA5 format)')
    parser.add_argument('zg_3d_file', help='3D geopotential file (for surface geopotential extraction)')
    parser.add_argument('--ml_output', help='Output ML file (default: input_fixed.nc)')
    parser.add_argument('--sl_output', help='Output SL file (default: input_fixed.nc)')
    
    args = parser.parse_args()
    
    if not os.path.exists(args.ml_file):
        print(f"Error: ML file not found: {args.ml_file}")
        return 1
    
    if not os.path.exists(args.sl_file):
        print(f"Error: SL file not found: {args.sl_file}")
        return 1
    
    if not os.path.exists(args.zg_3d_file):
        print(f"Error: 3D geopotential file not found: {args.zg_3d_file}")
        return 1
    
    return fix_pgw4era5_files(args.ml_file, args.sl_file, args.zg_3d_file, args.ml_output, args.sl_output)

if __name__ == "__main__":
    exit(main()) 