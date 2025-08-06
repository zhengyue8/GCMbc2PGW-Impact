#!/usr/bin/env python3
"""
Fixed data inspection script to check available variables and dimensions
before running the full PGW validation analysis.
"""

import xarray as xr
import numpy as np

# File paths
PGW_FILE = "/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/03_pgw4era5_integration/output_pgw/Mangkhut2018/cas20180913000000.nc"
ERA5_FILE = "/HOME/zhengyue/EM_data/GCMbc2PGW-Impact/01_data_raw/ERA5_model_level/201809/20180913/cas20180913000000.nc"

def inspect_dataset(filepath, name):
    """Inspect and report on a NetCDF dataset"""
    print(f"\n{'='*60}")
    print(f"INSPECTING {name}")
    print(f"File: {filepath}")
    print(f"{'='*60}")
    
    try:
        ds = xr.open_dataset(filepath)
        
        print(f"Dimensions: {dict(ds.sizes)}")  # Use sizes instead of dims
        print(f"Number of variables: {len(ds.data_vars)}")
        
        print(f"\nData Variables:")
        for var in sorted(ds.data_vars):
            shape = ds[var].shape
            dtype = ds[var].dtype
            print(f"  {var:12s}: {str(shape):20s} {dtype}")
        
        print(f"\nCoordinates:")
        for coord in sorted(ds.coords):
            if coord in ['lon', 'lat', 'level', 'time']:  # Corrected coordinate names
                values = ds[coord].values
                if np.issubdtype(values.dtype, np.number):  # Check if numeric
                    print(f"  {coord:12s}: {len(values):4d} points, range [{np.min(values):.2f}, {np.max(values):.2f}]")
                else:
                    print(f"  {coord:12s}: {len(values):4d} points (non-numeric)")
        
        # Check for key variables - using actual variable names from output
        key_vars = ['T', 'QV', 'RELHUM', 'U', 'V', 'PS', 'SST', 'T2M']
        print(f"\nKey variables present:")
        for var in key_vars:
            status = "✓" if var in ds.data_vars else "✗"
            print(f"  {var:8s}: {status}")
        
        ds.close()
        return True
        
    except Exception as e:
        print(f"ERROR: Could not open file: {e}")
        return False

def main():
    """Main inspection function"""
    print("Data Inspection for PGW Validation Analysis")
    print("=" * 80)
    
    # Inspect both files
    pgw_ok = inspect_dataset(PGW_FILE, "PGW-MODIFIED ERA5")
    era5_ok = inspect_dataset(ERA5_FILE, "ORIGINAL ERA5")
    
    if pgw_ok and era5_ok:
        print(f"\n{'='*60}")
        print("COMPATIBILITY CHECK")
        print(f"{'='*60}")
        
        # Quick compatibility check
        ds_pgw = xr.open_dataset(PGW_FILE)
        ds_era5 = xr.open_dataset(ERA5_FILE)
        
        # Check dimensions
        print("Dimension compatibility:")
        for dim in ['lon', 'lat', 'level', 'time']:  # Corrected dimension names
            if dim in ds_pgw.sizes and dim in ds_era5.sizes:
                pgw_size = ds_pgw.sizes[dim]
                era5_size = ds_era5.sizes[dim]
                match = "✓" if pgw_size == era5_size else "✗"
                print(f"  {dim:12s}: PGW={pgw_size:4d}, ERA5={era5_size:4d} {match}")
        
        # Check common variables
        common_vars = set(ds_pgw.data_vars) & set(ds_era5.data_vars)
        pgw_only = set(ds_pgw.data_vars) - set(ds_era5.data_vars)
        era5_only = set(ds_era5.data_vars) - set(ds_pgw.data_vars)
        
        print(f"\nCommon variables ({len(common_vars)}):")
        for var in sorted(common_vars):
            print(f"  {var}")
            
        if pgw_only:
            print(f"\nPGW-only variables ({len(pgw_only)}):")
            for var in sorted(pgw_only):
                print(f"  {var}")
                
        if era5_only:
            print(f"\nERA5-only variables ({len(era5_only)}):")
            for var in sorted(era5_only):
                print(f"  {var}")
        
        ds_pgw.close()
        ds_era5.close()
        
        print(f"\n{'='*60}")
        print("ANALYSIS NOTES:")
        print("- Use 'QV' for specific humidity (both files)")
        print("- Use 'RELHUM' for relative humidity (ERA5 only)")
        print("- Use 'SST' for sea surface temperature")  
        print("- Use 'T2M' for 2m air temperature")
        print("- Use 'PS' for surface pressure")
        print("- Coordinates: 'lat', 'lon', 'level', 'time'")
        print(f"{'='*60}")
        print("READY FOR VALIDATION ANALYSIS")
        print(f"{'='*60}")
    else:
        print("\nERROR: Could not inspect one or both files. Check file paths.")

if __name__ == "__main__":
    main() 