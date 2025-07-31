#!/usr/bin/env python3
"""
Compute geopotential on all 137 model levels using ECMWF official method
Adapted for our ERA5 data format
"""

import xarray as xr
import numpy as np
import argparse
import sys
import os

# Physical constants
R_D = 287.06  # Gas constant for dry air (J/(kg*K))
R_G = 9.80665  # Earth's gravitational acceleration (m/s²)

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

def compute_pressure_levels(surface_pressure, a_coeff, b_coeff):
    """Compute pressure on model half-levels and full-levels"""
    # Surface pressure should be in Pa
    sp = surface_pressure.values  # Convert to numpy array
    
    # Reshape coefficients for broadcasting
    # a_coeff and b_coeff are 1D arrays of length 138
    # sp is 2D array of shape (lat, lon)
    # We need to reshape coefficients to (138, 1, 1) for broadcasting
    a_coeff_reshaped = a_coeff.reshape(-1, 1, 1)
    b_coeff_reshaped = b_coeff.reshape(-1, 1, 1)
    
    # Pressure at half-levels: shape (138, lat, lon)
    p_half = a_coeff_reshaped + b_coeff_reshaped * sp
    
    # Pressure at full levels (mean of adjacent half-levels): shape (137, lat, lon)
    p_full = (p_half[1:] + p_half[:-1]) / 2.0
    
    return p_half, p_full

def compute_geopotential_level(z_half_below, temperature, specific_humidity, 
                             p_half_above, p_half_below, level):
    """Compute geopotential for a single level"""
    # Compute moist temperature
    t_moist = temperature * (1.0 + 0.609133 * specific_humidity)
    
    # Compute pressure differences
    if level == 1:
        # For the top level, assume p_half_above = 0.1 Pa
        dlog_p = np.log(p_half_below / 0.1)
        alpha = np.log(2)
    else:
        dlog_p = np.log(p_half_below / p_half_above)
        alpha = 1.0 - ((p_half_above / (p_half_below - p_half_above)) * dlog_p)
    
    # Apply gas constant
    t_scaled = t_moist * R_D
    
    # Geopotential at full level
    z_full = z_half_below + (t_scaled * alpha)
    
    # Geopotential at half level above
    z_half_above = z_half_below + (t_scaled * dlog_p)
    
    return z_half_above, z_full

def compute_geopotential_on_ml(ml_file, sl_file, output_file):
    """
    Compute geopotential on all 137 model levels using ECMWF hybrid coordinates
    
    Parameters:
    -----------
    ml_file : str
        Path to model level file (era5_ml_*.nc)
    sl_file : str
        Path to single level file (era5_sl_*.nc) 
    output_file : str
        Output file path for geopotential
    """
    
    print("Loading Model Level data...")
    ds_ml = xr.open_dataset(ml_file)
    
    print("Loading Single Level data...")
    ds_sl = xr.open_dataset(sl_file)
    
    print(f"Model Level dimensions: {dict(ds_ml.sizes)}")
    print(f"Single Level dimensions: {dict(ds_sl.sizes)}")
    
    # Check if we have the required variables
    required_ml_vars = ['t', 'q', 'u', 'v']
    required_sl_vars = ['sp']  # surface pressure
    
    missing_ml = [var for var in required_ml_vars if var not in ds_ml.data_vars]
    missing_sl = [var for var in required_sl_vars if var not in ds_sl.data_vars]
    
    if missing_ml:
        print(f"ERROR: Missing Model Level variables: {missing_ml}")
        return False
    if missing_sl:
        print(f"ERROR: Missing Single Level variables: {missing_sl}")
        return False
    
    # Get dimensions
    time_dim = 'valid_time'
    level_dim = 'model_level'
    lat_dim = 'latitude'
    lon_dim = 'longitude'
    
    n_time = ds_ml.sizes[time_dim]
    n_level = ds_ml.sizes[level_dim]
    n_lat = ds_ml.sizes[lat_dim]
    n_lon = ds_ml.sizes[lon_dim]
    
    print(f"Computing geopotential for {n_time} time steps, {n_level} levels, {n_lat}x{n_lon} grid")
    
    # Get temperature and specific humidity
    T = ds_ml['t']  # Temperature on model levels (K)
    q = ds_ml['q']  # Specific humidity
    ps = ds_sl['sp']  # Surface pressure (Pa)
    
    # Get hybrid coefficients
    a_coeff, b_coeff = get_hybrid_coefficients()
    
    print("Computing geopotential using ECMWF hybrid coordinates...")
    
    # Initialize geopotential array
    zg = xr.zeros_like(T)
    
    # For each time step
    for t in range(n_time):
        print(f"Processing time step {t+1}/{n_time}")
        
        # Get surface pressure for this time step
        ps_t = ps.isel({time_dim: t})
        
        # Get temperature and humidity for this time step
        T_t = T.isel({time_dim: t})
        q_t = q.isel({time_dim: t})
        
        # Compute pressure levels
        p_half, p_full = compute_pressure_levels(ps_t, a_coeff, b_coeff)
        
        # Initialize with surface geopotential (approximate from surface pressure)
        # Using standard atmosphere formula
        T_surface = T_t.isel({level_dim: 0})  # First level temperature
        H = R_D * T_surface / R_G  # Scale height
        z_surface = -H * np.log(ps_t / 101325.0)  # Reference pressure 101325 Pa
        z_half = R_G * z_surface
        
        # Compute geopotential for each level (from bottom to top)
        for lev in range(n_level):
            level_idx = lev + 1  # Convert to 1-based index
            
            # Get temperature and humidity for this level
            T_lev = T_t.isel({level_dim: lev})
            q_lev = q_t.isel({level_dim: lev})
            
            # Get pressure at half levels
            p_half_below = p_half[level_idx]      # Below this level (shape: lat, lon)
            p_half_above = p_half[level_idx-1]    # Above this level (shape: lat, lon)
            
            # Compute geopotential
            z_half, z_full = compute_geopotential_level(
                z_half, T_lev, q_lev, p_half_above, p_half_below, level_idx)
            
            # Store result (note: we store from bottom to top, so reverse the order)
            zg.values[t, lev, :, :] = z_full.values
    
    # Add geopotential to dataset
    ds_ml['zg'] = zg
    ds_ml['zg'].attrs['long_name'] = 'Geopotential'
    ds_ml['zg'].attrs['units'] = 'm2 s-2'
    ds_ml['zg'].attrs['standard_name'] = 'geopotential'
    
    print("Saving geopotential to output file...")
    ds_ml.to_netcdf(output_file)
    
    print(f"✅ Successfully computed and saved geopotential to: {output_file}")
    
    # Verify the result
    print("Verifying result...")
    ds_out = xr.open_dataset(output_file)
    print(f"Output file variables: {list(ds_out.data_vars.keys())}")
    print(f"Geopotential shape: {ds_out['zg'].shape}")
    print(f"Geopotential range: {ds_out['zg'].min().values:.1f} to {ds_out['zg'].max().values:.1f} m²/s²")
    
    ds_ml.close()
    ds_sl.close()
    ds_out.close()
    
    return True

def main():
    parser = argparse.ArgumentParser(description='Compute geopotential on 137 model levels')
    parser.add_argument('ml_file', help='Model level file (era5_ml_*.nc)')
    parser.add_argument('sl_file', help='Single level file (era5_sl_*.nc)')
    parser.add_argument('output_file', help='Output file path')
    
    args = parser.parse_args()
    
    # Check input files
    if not os.path.exists(args.ml_file):
        print(f"ERROR: Model level file not found: {args.ml_file}")
        sys.exit(1)
    
    if not os.path.exists(args.sl_file):
        print(f"ERROR: Single level file not found: {args.sl_file}")
        sys.exit(1)
    
    # Create output directory
    os.makedirs(os.path.dirname(args.output_file), exist_ok=True)
    
    # Compute geopotential
    success = compute_geopotential_on_ml(args.ml_file, args.sl_file, args.output_file)
    
    if success:
        print("✅ Geopotential computation completed successfully!")
        sys.exit(0)
    else:
        print("❌ Geopotential computation failed!")
        sys.exit(1)

if __name__ == "__main__":
    main() 