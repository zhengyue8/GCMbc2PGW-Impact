#!/usr/bin/env python3
import xarray as xr

# Load the file with geopotential
ds = xr.open_dataset('201809/20180913/era5_ml_with_zg_2018091300.nc')

print('=== Geopotential Verification ===')
print('Successfully added geopotential!')
print('Variables:', list(ds.data_vars.keys()))
print('Dimensions:', dict(ds.sizes))
print('Geopotential range:', ds.zg.min().values, 'to', ds.zg.max().values, 'm²/s²')
print('Geopotential levels:', ds.zg.sizes['model_level'])

# Check if we have all required variables
required_vars = ['t', 'q', 'u', 'v', 'zg']
missing_vars = [var for var in required_vars if var not in ds.data_vars]
if missing_vars:
    print('Missing variables:', missing_vars)
else:
    print('All required variables present!')

# Check geopotential values at different levels
print('\nGeopotential values at different levels:')
for level in [0, 50, 100, 136]:  # First, middle, and last levels
    zg_val = ds.zg.isel(model_level=level, valid_time=0, latitude=360, longitude=720).values
    print(f'Level {level+1}: {zg_val:.1f} m²/s²')

ds.close()
print('\nVerification completed!') 