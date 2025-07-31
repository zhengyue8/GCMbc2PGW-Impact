#!/usr/bin/env python3
"""
Download ERA5 hybrid coefficients (ak, bk) from CDS
These are needed for pressure level calculations in pgw4era5
"""

import cdsapi
import argparse
import os

def download_hybrid_coefficients(output_file, date='2018-09-13'):
    """
    Download ERA5 hybrid coefficients for a specific date
    """
    c = cdsapi.Client()
    
    print(f"Downloading ERA5 hybrid coefficients for {date}...")
    print(f"Output file: {output_file}")
    
    # Download hybrid coefficients
    c.retrieve(
        'reanalysis-era5-complete',
        {
            'class': 'ea',
            'date': date,
            'expver': '1',
            'levtype': 'ml',
            'param': '129/130/131/132/133',  # Include all ML parameters to get coefficients
            'levelist': '1/2/3/4/5/6/7/8/9/10/11/12/13/14/15/16/17/18/19/20/21/22/23/24/25/26/27/28/29/30/31/32/33/34/35/36/37/38/39/40/41/42/43/44/45/46/47/48/49/50/51/52/53/54/55/56/57/58/59/60/61/62/63/64/65/66/67/68/69/70/71/72/73/74/75/76/77/78/79/80/81/82/83/84/85/86/87/88/89/90/91/92/93/94/95/96/97/98/99/100/101/102/103/104/105/106/107/108/109/110/111/112/113/114/115/116/117/118/119/120/121/122/123/124/125/126/127/128/129/130/131/132/133/134/135/136/137',
            'stream': 'oper',
            'time': '00:00:00',
            'type': 'an',
            'format': 'netcdf',
        },
        output_file
    )
    
    print("Download completed!")

def main():
    parser = argparse.ArgumentParser(description='Download ERA5 hybrid coefficients')
    parser.add_argument('--date', default='2018-09-13', help='Date in YYYY-MM-DD format')
    parser.add_argument('--output', default='era5_hybrid_coefficients_20180913.nc', 
                       help='Output file name')
    
    args = parser.parse_args()
    
    # Create output directory if it doesn't exist
    output_dir = os.path.dirname(args.output)
    if output_dir and not os.path.exists(output_dir):
        os.makedirs(output_dir)
    
    download_hybrid_coefficients(args.output, args.date)

if __name__ == '__main__':
    main() 