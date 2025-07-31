#!/usr/bin/env python
"""
ERA5 Single Level Data Downloader
Downloads ERA5 single level variables required for PGW4ERA5
"""
import argparse
parser = argparse.ArgumentParser()
parser.add_argument("datetime_string", help="Datetime string in format YYYYMMDDHH", type=str)
parser.add_argument("ofile", help="Output file, e.g. era5_sl_YYYYMMDDHH.nc", type=str)
parser.add_argument("resoln", help="Horizontal resolution (in degree), e.g. 0.25", type=str)
parser.add_argument("variables", help="Variable names (comma-separated)", type=str)
parser.add_argument("http_proxy", help="HTTP proxy address", type=str)
parser.add_argument("https_proxy", help="HTTPS proxy address", type=str)
args = parser.parse_args()

import datetime
import sys
import logging
import cdsapi
import requests
import os

# Parse datetime
datetime_object = datetime.datetime.strptime(args.datetime_string, "%Y%m%d%H")
yyyy = datetime_object.strftime("%Y")
mm = datetime_object.strftime("%m")
dd = datetime_object.strftime("%d")
hh = datetime_object.strftime("%H:00")

print(f"Downloading ERA5 Single Level data for {yyyy}-{mm}-{dd} {hh}")
print(f"Output file: {args.ofile}")
print(f"Resolution: {args.resoln}°")

# Parse variables
variables_list = [var.strip() for var in args.variables.split(',')]
print(f"Variables: {len(variables_list)} requested")
for var in variables_list:
    print(f"  - {var}")

# Setup proxy for CDS API
try:
    proxies = {
        'http': args.http_proxy,
        'https': args.https_proxy
    }
    
    # Test proxy connection
    test_response = requests.get('http://httpbin.org/ip', proxies=proxies, timeout=10)
    print(f"✅ Proxy working: {test_response.json()}")
    
    # Set proxy for urllib (used by CDS API)
    os.environ['http_proxy'] = args.http_proxy
    os.environ['https_proxy'] = args.https_proxy
    
except Exception as e:
    print(f"❌ Proxy setup failed: {e}")
    sys.exit(1)

# Initialize CDS API client
try:
    c = cdsapi.Client()
    print("✅ CDS API client initialized")
except Exception as e:
    print(f"❌ CDS API client initialization failed: {e}")
    sys.exit(1)

# Define request for single level data
request = {
    'product_type': 'reanalysis',
    'format': 'netcdf',
    'variable': variables_list,
    'year': yyyy,
    'month': mm,
    'day': dd,
    'time': hh,
    'grid': [args.resoln, args.resoln],
    'area': [90, -180, -90, 180],  # Global coverage
}

print("\nRequest configuration:")
for key, value in request.items():
    if key == 'variable':
        print(f"  {key}: {len(value)} variables")
    else:
        print(f"  {key}: {value}")

# Download data
try:
    print(f"\n🌍 Starting download from CDS...")
    c.retrieve('reanalysis-era5-single-levels', request, args.ofile)
    
    # Check file size
    if os.path.exists(args.ofile):
        file_size = os.path.getsize(args.ofile)
        file_size_mb = file_size / (1024 * 1024)
        print(f"✅ Download complete! File size: {file_size_mb:.1f} MB")
        
        # Basic validation - single level files are typically smaller
        if file_size > 5 * 1024 * 1024:  # Expect at least 5MB for single level data
            print("✅ File size validation passed")
        else:
            print("⚠️  Warning: File size seems small for single level data")
            
    else:
        print("❌ Output file not found after download")
        sys.exit(1)
        
except Exception as e:
    print(f"❌ Download failed: {e}")
    sys.exit(1)

print(f"✅ ERA5 Single Level download completed successfully")
print(f"📁 Output: {args.ofile}")

# Display expected variables (from shell script)
expected_vars = [
    "surface_pressure", "skin_temperature", "land_sea_mask", "sea_ice_cover",
    "2m_temperature", "2m_dewpoint_temperature", "sea_surface_temperature",
    "soil_temperature_level_1", "soil_temperature_level_2", "soil_temperature_level_3", "soil_temperature_level_4",
    "volumetric_soil_water_layer_1", "volumetric_soil_water_layer_2", "volumetric_soil_water_layer_3", "volumetric_soil_water_layer_4",
    "10m_u_component_of_wind", "10m_v_component_of_wind", "mean_sea_level_pressure", "snow_depth"
]

print(f"\n📋 Note: PGW4ERA5 requires these {len(expected_vars)} single level variables:")
for i, var in enumerate(expected_vars, 1):
    print(f"  {i:2d}. {var}")