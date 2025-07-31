#!/usr/bin/env python
"""
ERA5 Model Level Multi-parameter Downloader
Downloads all required ERA5 model level parameters in one file
"""
import argparse
parser = argparse.ArgumentParser()
parser.add_argument("datetime_string", help="Datetime string in format YYYYMMDDHH", type=str)
parser.add_argument("ofile", help="Output file, e.g. era5_ml_YYYYMMDDHH.nc", type=str)
parser.add_argument("resoln", help="Horizontal resolution (in degree), e.g. 0.25", type=str)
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

print(f"Downloading ERA5 Model Level data for {yyyy}-{mm}-{dd} {hh}")
print(f"Output file: {args.ofile}")
print(f"Resolution: {args.resoln}°")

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

# Model Level parameters for PGW4ERA5
# Split into two groups due to different level requirements
ml_137_params = [
    '130',  # Temperature (137 levels)
    '131',  # U component of wind (137 levels) 
    '132',  # V component of wind (137 levels)
    '133',  # Specific humidity (137 levels)
]

ml_1_params = [
    '129',  # Geopotential (1 level - surface)
    '152',  # Log surface pressure (1 level)
]

print(f"137-level parameters: {ml_137_params}")
print(f"1-level parameters: {ml_1_params}")

import tempfile
import os

temp_files = []

# Step 1: Download 137-level parameters
print(f"\nStep 1: Downloading 137-level parameters...")
temp_137_file = f"temp_137levels_{args.datetime_string}.nc"
temp_files.append(temp_137_file)

request_137 = {
    'class': 'ea',
    'dataset': 'era5', 
    'date': f"{yyyy}-{mm}-{dd}",
    'expver': '1',
    'levtype': 'ml',
    'param': '/'.join(ml_137_params),
    'stream': 'oper',
    'time': hh,
    'type': 'an',
    'grid': [args.resoln, args.resoln],
    'levelist': '/'.join([str(i) for i in range(1, 138)]),  # All 137 levels
    'format': 'netcdf',
}

print("137-level request:")
for key, value in request_137.items():
    if key == 'levelist':
        print(f"  {key}: 1/2/.../137 (137 levels)")
    elif key == 'param':
        print(f"  {key}: {ml_137_params}")
    else:
        print(f"  {key}: {value}")

try:
    c.retrieve('reanalysis-era5-complete', request_137, temp_137_file)
    file_size = os.path.getsize(temp_137_file) / (1024 * 1024)
    print(f"[SUCCESS] 137-level data: {file_size:.1f} MB")
except Exception as e:
    print(f"[ERROR] 137-level download failed: {e}")
    sys.exit(1)

# Step 2: Download 1-level parameters  
print(f"\nStep 2: Downloading 1-level parameters...")
temp_1_file = f"temp_1level_{args.datetime_string}.nc"
temp_files.append(temp_1_file)

request_1 = {
    'class': 'ea',
    'dataset': 'era5',
    'date': f"{yyyy}-{mm}-{dd}",
    'expver': '1', 
    'levtype': 'ml',
    'param': '/'.join(ml_1_params),
    'stream': 'oper',
    'time': hh,
    'type': 'an',
    'grid': [args.resoln, args.resoln],
    'levelist': '1',  # Only level 1
    'format': 'netcdf',
}

print("1-level request:")
for key, value in request_1.items():
    if key == 'param':
        print(f"  {key}: {ml_1_params}")
    else:
        print(f"  {key}: {value}")

try:
    c.retrieve('reanalysis-era5-complete', request_1, temp_1_file)
    file_size = os.path.getsize(temp_1_file) / (1024 * 1024)
    print(f"[SUCCESS] 1-level data: {file_size:.1f} MB")
except Exception as e:
    print(f"[ERROR] 1-level download failed: {e}")
    # Cleanup and exit
    for temp_file in temp_files:
        if os.path.exists(temp_file):
            os.remove(temp_file)
    sys.exit(1)

# Step 3: Merge the files
print(f"\nStep 3: Merging downloaded files...")
try:
    import xarray as xr
    
    # Load datasets
    ds_137 = xr.open_dataset(temp_137_file)
    ds_1 = xr.open_dataset(temp_1_file)
    
    # Merge datasets
    merged_ds = xr.merge([ds_137, ds_1])
    
    # Save merged file
    merged_ds.to_netcdf(args.ofile, engine='h5netcdf')
    
    # Close datasets
    ds_137.close()
    ds_1.close()
    merged_ds.close()
    
    # Cleanup temp files
    for temp_file in temp_files:
        os.remove(temp_file)
    
    print(f"[SUCCESS] Files merged successfully")
    
except Exception as e:
    print(f"[ERROR] File merging failed: {e}")
    # Cleanup and exit
    for temp_file in temp_files:
        if os.path.exists(temp_file):
            os.remove(temp_file)
    sys.exit(1)
    
    # Check file size
    if os.path.exists(args.ofile):
        file_size = os.path.getsize(args.ofile)
        file_size_mb = file_size / (1024 * 1024)
        print(f"✅ Download complete! File size: {file_size_mb:.1f} MB")
        
        # Basic validation
        if file_size > 50 * 1024 * 1024:  # Expect at least 50MB for model level data
            print("✅ File size validation passed")
        else:
            print("⚠️  Warning: File size seems small for model level data")
            
    else:
        print("❌ Output file not found after download")
        sys.exit(1)
        
except Exception as e:
    print(f"❌ Download failed: {e}")
    sys.exit(1)

print(f"✅ ERA5 Model Level download completed successfully")
print(f"📁 Output: {args.ofile}")