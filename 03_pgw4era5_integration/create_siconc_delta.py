#!/usr/bin/env python3
"""
Create siconc_delta.nc file with zero values
Author: Y.[2025]
Description: Creates sea ice concentration delta file with all zero values for PGW4ERA5 processing
"""

import numpy as np
import xarray as xr
from pathlib import Path

def create_siconc_delta(output_dir="./work/regridded_deltas"):
    """
    Create siconc_delta.nc file with zero values matching ERA5 grid
    """
    # ERA5 grid dimensions (0.25 degree resolution)
    lat = np.arange(90, -90.125, -0.25)  # 90N to 90S, 0.25 degree resolution
    lon = np.arange(0, 360, 0.25)       # 0E to 359.75E, 0.25 degree resolution  
    
    # Create proper datetime indices for 12 months (compatible with other delta files)
    import pandas as pd
    time = pd.date_range('1850-01-15', periods=12, freq='MS')
    
    # Create zero data array
    siconc_data = np.zeros((len(time), len(lat), len(lon)), dtype=np.float32)
    
    # Create xarray dataset
    ds = xr.Dataset(
        {
            'siconc': (['time', 'lat', 'lon'], siconc_data, {
                'standard_name': 'sea_ice_area_fraction',
                'long_name': 'Sea Ice Area Fraction',
                'units': '1',
                'cell_methods': 'area: mean time: mean',
                '_FillValue': np.nan
            })
        },
        coords={
            'time': (['time'], time, {
                'long_name': 'time'
            }),
            'lat': (['lat'], lat, {
                'standard_name': 'latitude',
                'long_name': 'latitude',
                'units': 'degrees_north'
            }),
            'lon': (['lon'], lon, {
                'standard_name': 'longitude', 
                'long_name': 'longitude',
                'units': 'degrees_east'
            })
        },
        attrs={
            'title': 'Sea Ice Concentration Delta (Climate Change Signal)',
            'description': 'Zero delta values for sea ice concentration (no change expected)',
            'creation_date': '2025-08-02',
            'creator': 'PGW4ERA5 Integration Pipeline'
        }
    )
    
    # Create output directory if it doesn't exist
    Path(output_dir).mkdir(parents=True, exist_ok=True)
    
    # Save to file
    output_file = Path(output_dir) / "siconc_delta.nc"
    ds.to_netcdf(output_file, format='NETCDF4')
    
    print(f"✓ Created {output_file}")
    print(f"  Shape: {siconc_data.shape}")
    print(f"  All values: {np.unique(siconc_data)}")
    
    return output_file

if __name__ == "__main__":
    import sys
    output_dir = sys.argv[1] if len(sys.argv) > 1 else "./work/regridded_deltas"
    create_siconc_delta(output_dir)