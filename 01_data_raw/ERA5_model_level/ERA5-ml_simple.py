#!/usr/bin/env python
# Retrieve ERA5 data on model level (ml) - Simple version based on successful pl script
import argparse
parser = argparse.ArgumentParser()
parser.add_argument("datetime_string", help="Datetime string of the downloaded data in format YYYYMMDDHH", type=str)
parser.add_argument("ofile", help="Output file of the downloaded data, e.g. ERA5-ML-YYYYMMDDHH.nc", type=str)
parser.add_argument("resoln", help="Horizontal resolution of the downloaded data (in degree), e.g. 0.25", type=str)
parser.add_argument("param_code", help="Parameter code: 129(geopotential), 130(temperature), 131(u_wind), 132(v_wind), 133(humidity)", type=str)
parser.add_argument("http_proxy", help="IP address for data download proxy (HTTP)", type=str)
parser.add_argument("https_proxy", help="IP address for data download proxy (HTTPS)", type=str)
args = parser.parse_args()

import datetime
datetime_object = datetime.datetime.strptime(args.datetime_string, "%Y%m%d%H")
yyyy = datetime_object.strftime("%Y")
mm = datetime_object.strftime("%m")
dd = datetime_object.strftime("%d")
hh = datetime_object.strftime("%H:00")

import sys
import logging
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

    c = cdsapi.Client(
        # debug=True,
        session=session
    )
    print('Access Climate Data Store with proxy.')

except Exception as e:
    print(e)

    c = cdsapi.Client()
    print('Access Climate Data Store without proxy.')

# Determine levels based on parameter
if args.param_code == "129":  # geopotential - surface only
    levels = ["1"]
    print(f"Downloading geopotential (surface level only)")
else:  # other variables - all model levels
    levels = [str(i) for i in range(1, 138)]  # 1 to 137
    print(f"Downloading parameter {args.param_code} (all 137 model levels)")

# Retrieve data
try:
    c.retrieve(
        "reanalysis-era5-complete",
        {
            'class': 'ea',
            'dataset': 'era5',
            'date': f"{yyyy}-{mm}-{dd}",
            'expver': '1',
            'levtype': 'ml',
            'param': args.param_code,
            'stream': 'oper',
            'time': hh,
            'type': 'an',
            'grid': [args.resoln, args.resoln],
            'levelist': '/'.join(levels),
            'format': 'netcdf',
        },
        args.ofile)
    
    print(f"Successfully downloaded: {args.ofile}")
    
    # Quick integrity check
    import os
    file_size_mb = os.path.getsize(args.ofile) / (1024 * 1024)
    print(f"File size: {file_size_mb:.1f} MB")
    
    # Expected sizes
    expected_sizes = {
        "129": 2,    # geopotential
        "130": 240,  # temperature  
        "131": 240,  # u_wind
        "132": 240,  # v_wind
        "133": 240,  # humidity
    }
    
    expected = expected_sizes.get(args.param_code, 240)
    if file_size_mb < expected * 0.8:
        print(f"WARNING: File may be incomplete. Expected ~{expected}MB, got {file_size_mb:.1f}MB")
    else:
        print("File size looks reasonable.")

except Exception as err:
    if str(err) == "no data is available within your requested subset. Request returned no data.":
        logging.exception(err)
        sys.exit(96)
    else:
        raise err
