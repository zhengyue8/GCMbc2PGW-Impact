#!/usr/bin/env python3
"""
Verify that the adjusted ERA5 files match pgw4era5 requirements
"""
import xarray as xr
import argparse
import os

def verify_ml_format(ml_file):
    """Verify Model Level file format"""
    print("=== Verifying ML File Format ===")
    
    ds = xr.open_dataset(ml_file)
    
    print("Variables:", list(ds.data_vars.keys()))
    print("Dimensions:", dict(ds.sizes))
    print("Dimension names:", list(ds.dims.keys()))
    
    # Check required variables
    required_vars = ['T', 'U', 'V', 'QV', 'PHI', 'RELHUM']
    missing_vars = [var for var in required_vars if var not in ds.data_vars]
    
    if missing_vars:
        print(f"[MISSING] Missing variables: {missing_vars}")
        return False
    else:
        print("[SUCCESS] All required variables present")
    
    # Check dimensions
    required_dims = ['time', 'level', 'lat', 'lon']
    missing_dims = [dim for dim in required_dims if dim not in ds.dims]
    
    if missing_dims:
        print(f"[MISSING] Missing dimensions: {missing_dims}")
        ds.close()
        return False
    else:
        print("[SUCCESS] All required dimensions present")
    
    # Check level count
    if 'level' in ds.dims and ds.sizes['level'] == 137:
        print("[SUCCESS] 137 levels present")
    else:
        print(f"[FAILED] Expected 137 levels, got {ds.sizes.get('level', 'N/A')}")
        ds.close()
        return False
    
    ds.close()
    return True

def verify_sl_format(sl_file):
    """Verify Single Level file format"""
    print("\n=== Verifying SL File Format ===")
    
    ds = xr.open_dataset(sl_file)
    
    print("Variables:", list(ds.data_vars.keys()))
    print("Dimensions:", dict(ds.sizes))
    print("Dimension names:", list(ds.dims.keys()))
    
    # Check required variables
    required_vars = ['PS', 'T_SKIN', 'FR_LAND', 'FR_SEA_ICE', 'FIS']
    missing_vars = [var for var in required_vars if var not in ds.data_vars]
    
    if missing_vars:
        print(f"[MISSING] Missing variables: {missing_vars}")
        ds.close()
        return False
    else:
        print("[SUCCESS] All required variables present")
    
    # Check dimensions
    required_dims = ['time', 'lat', 'lon']
    missing_dims = [dim for dim in required_dims if dim not in ds.dims]
    
    if missing_dims:
        print(f"[MISSING] Missing dimensions: {missing_dims}")
        ds.close()
        return False
    else:
        print("[SUCCESS] All required dimensions present")
    
    ds.close()
    return True

def main():
    parser = argparse.ArgumentParser(description='Verify PGW4ERA5 format files')
    parser.add_argument('final_file', help='Final merged file to verify')
    
    args = parser.parse_args()
    
    if not os.path.exists(args.final_file):
        print(f"Error: File not found: {args.final_file}")
        return 1
    
    print("=== Verifying PGW4ERA5 Format ===")
    
    ds = xr.open_dataset(args.final_file)
    
    print("Variables:", list(ds.data_vars.keys()))
    print("Dimensions:", dict(ds.sizes))
    print("Dimension names:", list(ds.dims.keys()))
    
    # Check required variables for ML data
    required_ml_vars = ['T', 'U', 'V', 'QV', 'PHI', 'RELHUM']
    required_sl_vars = ['PS', 'T_SKIN', 'FR_LAND', 'FR_SEA_ICE', 'FIS']
    
    all_required = required_ml_vars + required_sl_vars
    missing_vars = [var for var in all_required if var not in ds.data_vars]
    
    if missing_vars:
        print(f"[FAILED] Missing variables: {missing_vars}")
        ds.close()
        return 1
    else:
        print("[SUCCESS] All required variables present")
    
    # Check dimensions
    required_dims = ['time', 'level', 'lat', 'lon']
    missing_dims = [dim for dim in required_dims if dim not in ds.dims]
    
    if missing_dims:
        print(f"[FAILED] Missing dimensions: {missing_dims}")
        ds.close()
        return 1
    else:
        print("[SUCCESS] All required dimensions present")
    
    # Check level count
    if 'level' in ds.dims and ds.sizes['level'] == 137:
        print("[SUCCESS] 137 levels present")
    else:
        print(f"[FAILED] Expected 137 levels, got {ds.sizes.get('level', 'N/A')}")
        ds.close()
        return 1
    
    ds.close()
    
    print("\n=== Summary ===")
    print(f"File verified for PGW4ERA5 format: {args.final_file}")
    print("[SUCCESS] All format checks passed!")
    
    return 0

if __name__ == "__main__":
    exit(main()) 