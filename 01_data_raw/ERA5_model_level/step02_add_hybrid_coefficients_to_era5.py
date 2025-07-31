#!/usr/bin/env python3
"""
Add ERA5 hybrid coefficients (ak, bk) to the ERA5 file
These are needed for pgw4era5 step_03_apply_to_era.py
"""

import xarray as xr
import numpy as np
import argparse

def get_hybrid_coefficients():
    """Get the a and b coefficients for ERA5 L137 model levels"""
    # These are the official ERA5 L137 hybrid coefficients
    # From ECMWF documentation
    a_coeff = np.array([
        0.000000, 2.000365, 3.102241, 4.666084, 6.827977, 9.746966,
        13.605424, 18.608931, 24.985718, 32.985710, 42.879242,
        54.955463, 69.520576, 86.895882, 107.415741, 131.425507,
        159.279404, 191.338562, 227.968948, 269.539581, 316.420746,
        368.982361, 427.592499, 492.616028, 564.413452, 643.339905,
        729.744141, 823.967834, 926.344910, 1037.201172, 1156.853638,
        1285.610352, 1423.770142, 1571.622925, 1729.448975, 1897.519287,
        2076.095947, 2265.431641, 2465.770508, 2677.348145, 2900.391357,
        3135.119385, 3381.743652, 3640.468262, 3911.490479, 4194.930664,
        4490.817383, 4799.149414, 5119.895020, 5452.990723, 5798.344727,
        6156.074219, 6526.946777, 6911.870605, 7311.869141, 7727.412109,
        8159.354004, 8608.525391, 9076.400391, 9562.682617, 10065.978516,
        10584.631836, 11116.662109, 11660.067383, 12211.547852, 12766.873047,
        13324.668945, 13881.331055, 14432.139648, 14975.615234, 15508.256836,
        16026.115234, 16527.322266, 17008.789063, 17467.613281, 17901.621094,
        18308.433594, 18685.718750, 19031.289063, 19343.511719, 19620.042969,
        19859.390625, 20059.931641, 20219.664063, 20337.863281, 20412.308594,
        20442.078125, 20425.718750, 20361.816406, 20249.511719, 20087.085938,
        19874.025391, 19608.572266, 19290.226563, 18917.460938, 18489.707031,
        18006.925781, 17471.839844, 16888.687500, 16262.046875, 15596.695313,
        14898.453125, 14173.324219, 13427.769531, 12668.257813, 11901.339844,
        11133.304688, 10370.175781, 9617.515625, 8880.453125, 8163.375000,
        7470.343750, 6804.421875, 6168.531250, 5564.382813, 4993.796875,
        4457.375000, 3955.960938, 3489.234375, 3057.265625, 2659.140625,
        2294.242188, 1961.500000, 1659.476563, 1387.546875, 1143.250000,
        926.507813, 734.992188, 568.062500, 424.414063, 302.476563,
        202.484375, 122.101563, 62.781250, 22.835938, 3.757813,
        0.000000, 0.000000
    ])
    
    b_coeff = np.array([
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000000,
        0.000000, 0.000000, 0.000000, 0.000000, 0.000007,
        0.000024, 0.000059, 0.000112, 0.000199, 0.000340,
        0.000562, 0.000890, 0.001353, 0.001992, 0.002857,
        0.003971, 0.005378, 0.007133, 0.009261, 0.011806,
        0.014816, 0.018318, 0.022355, 0.026964, 0.032176,
        0.038026, 0.044548, 0.051773, 0.059728, 0.068448,
        0.077958, 0.088286, 0.099462, 0.111505, 0.124448,
        0.138313, 0.153125, 0.168910, 0.185689, 0.203491,
        0.222333, 0.242244, 0.263242, 0.285354, 0.308598,
        0.332939, 0.358254, 0.384363, 0.411125, 0.438391,
        0.466003, 0.493800, 0.521619, 0.549301, 0.576692,
        0.603648, 0.630036, 0.655736, 0.680643, 0.704669,
        0.727739, 0.749797, 0.770798, 0.790717, 0.809536,
        0.827256, 0.843881, 0.859432, 0.873929, 0.887408,
        0.899900, 0.911448, 0.922096, 0.931881, 0.940860,
        0.949064, 0.956550, 0.963352, 0.969513, 0.975078,
        0.980072, 0.984542, 0.988500, 0.991984, 0.995003,
        0.997630, 1.000000
    ])
    
    return a_coeff, b_coeff

def add_hybrid_coefficients(input_file, output_file):
    """Add hybrid coefficients to ERA5 file"""
    print(f"Loading ERA5 file: {input_file}")
    ds = xr.open_dataset(input_file)
    
    print("Getting hybrid coefficients...")
    a_coeff, b_coeff = get_hybrid_coefficients()
    
    # Check if level1 already exists and its size
    if 'level1' in ds.coords:
        print(f"Existing level1 dimension: {ds.sizes['level1']}")
        if ds.sizes['level1'] != 138:
            print("WARNING: Existing level1 dimension is not 138. This may cause issues.")
    
    # Create level1 coordinate (138 levels for half-levels)
    level1_values = np.arange(0, 138)
    
    # Remove existing level1 if it exists and has wrong size
    if 'level1' in ds.coords and ds.sizes['level1'] != 138:
        print("Removing existing level1 coordinate with wrong size...")
        ds = ds.drop_vars(['level1'])
    
    # Add ak and bk as variables with level1 dimension
    ds['ak'] = xr.DataArray(
        a_coeff,
        coords={'level1': level1_values},
        dims=['level1'],
        attrs={'long_name': 'hybrid sigma coefficient a', 'units': 'Pa'}
    )
    
    ds['bk'] = xr.DataArray(
        b_coeff,
        coords={'level1': level1_values},
        dims=['level1'],
        attrs={'long_name': 'hybrid sigma coefficient b', 'units': '1'}
    )
    
    # Add level1 coordinate if it doesn't exist
    if 'level1' not in ds.coords:
        ds['level1'] = xr.DataArray(
            level1_values,
            coords={'level1': level1_values},
            dims=['level1'],
            attrs={'long_name': 'hybrid level at half-levels', 'units': '1'}
        )
    
    print(f"Saving updated ERA5 file: {output_file}")
    ds.to_netcdf(output_file)
    ds.close()
    
    print("✓ Hybrid coefficients added successfully!")
    print(f"  - ak: shape {a_coeff.shape}")
    print(f"  - bk: shape {b_coeff.shape}")
    print(f"  - level1: {len(level1_values)} levels")

def main():
    parser = argparse.ArgumentParser(description='Add hybrid coefficients to ERA5 file')
    parser.add_argument('--input', default='era5_ml_with_coeffs.nc',
                       help='Input ERA5 file')
    parser.add_argument('--output', default='era5_ml_with_coeffs_output.nc',
                       help='Output ERA5 file with coefficients')
    
    args = parser.parse_args()
    
    add_hybrid_coefficients(args.input, args.output)

if __name__ == '__main__':
    main() 