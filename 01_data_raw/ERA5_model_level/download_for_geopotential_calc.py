#!/usr/bin/env python
# Download ERA5 data for geopotential calculation on model levels
import argparse
parser = argparse.ArgumentParser()
parser.add_argument("date", help="Date in format YYYY-MM-DD", type=str)
parser.add_argument("time", help="Time in format HH:MM:SS", type=str)
parser.add_argument("http_proxy", help="IP address for data download proxy (HTTP)", type=str)
parser.add_argument("https_proxy", help="IP address for data download proxy (HTTPS)", type=str)
args = parser.parse_args()

import sys
import cdsapi
import requests

# Try to use proxy for Climate Data Store access
try:
    proxies = {
        'http': args.http_proxy,
        'https': args.https_proxy
    }
    session = requests.Session()
    session.proxies.update(proxies)

    c = cdsapi.Client(session=session)
    print('Access Climate Data Store with proxy.')

except Exception as e:
    print(e)
    c = cdsapi.Client()
    print('Access Climate Data Store without proxy.')

# Download temperature and specific humidity on all model levels
print("Downloading temperature and specific humidity on all 137 model levels...")
try:
    c.retrieve('reanalysis-era5-complete', {
        'class': 'ea',
        'date': args.date,
        'expver': '1',
        'levelist': '1/to/137',  # All 137 model levels
        'levtype': 'ml',
        'param': '130/133',  # Temperature (t) and specific humidity (q)
        'stream': 'oper',
        'time': args.time,
        'type': 'an',
        'grid': [0.25, 0.25],  # 0.25 degree resolution
        'format': 'netcdf'
    }, 'tq_ml.nc')
    print("✅ Successfully downloaded temperature and specific humidity")
except Exception as err:
    print(f"❌ Error downloading tq_ml.nc: {err}")
    sys.exit(1)

# Download geopotential and logarithm of surface pressure at model level 1
print("Downloading geopotential and ln(surface pressure) at model level 1...")
try:
    c.retrieve('reanalysis-era5-complete', {
        'class': 'ea',
        'date': args.date,
        'expver': '1',
        'levelist': '1',  # Geopotential (z) and lnsp are 2D fields, archived as model level 1
        'levtype': 'ml',
        'param': '129/152',  # Geopotential (z) and Logarithm of surface pressure (lnsp)
        'stream': 'oper',
        'time': args.time,
        'type': 'an',
        'grid': [0.25, 0.25],  # 0.25 degree resolution
        'format': 'netcdf'
    }, 'zlnsp_ml.nc')
    print("✅ Successfully downloaded geopotential and lnsp")
except Exception as err:
    print(f"❌ Error downloading zlnsp_ml.nc: {err}")
    sys.exit(1)

print("All required data downloaded successfully!")
print("Files created:")
print("- tq_ml.nc: Temperature and specific humidity on 137 model levels")
print("- zlnsp_ml.nc: Geopotential and log surface pressure at model level 1")
print("\nNext step: Use compute_geopotential_on_ml.py to calculate geopotential on all levels") 