#!/usr/bin/env python
# -*- coding: utf-8 -*-
#
# plot_variables_v2.py
#
# purpose:  Visualize key variables from the final PGW-ready NetCDF file.
# author:   The AI Assistant
# version:  2.0 - Saves plots to date-specific directories.
#
# --------------------------------------------------------------------------
#
# Notes:
#   - This script is designed to provide a quick visual check of the data.
#   - It generates plots for a few key variables to help identify any
#     obvious anomalies or errors in the post-processing pipeline.
#
# --------------------------------------------------------------------------

import argparse
import os
import re
import xarray as xr
import matplotlib.pyplot as plt
import cartopy.crs as ccrs
import numpy as np

def plot_variable(ds, var_name, output_path, level=None, cmap='viridis', title=None):
    """
    Creates and saves a plot for a given variable in the dataset.
    """
    if var_name not in ds.variables:
        print(f"[WARNING] Variable '{var_name}' not found in the dataset. Skipping plot.")
        return

    data = ds[var_name]
    
    # Squeeze out single-dimensional entries like 'time'
    if 'time' in data.dims and data.sizes['time'] == 1:
        data = data.squeeze('time')

    if level is not None and 'level' in data.dims:
        data = data.sel(level=level)
    
    # --- Print Statistics ---
    print(f"  - Stats for {var_name}" + (f" at level {level}" if level else ""))
    print(f"    - Min: {data.min().values:.2f}")
    print(f"    - Max: {data.max().values:.2f}")
    print(f"    - Mean: {data.mean().values:.2f}")
    print(f"    - Std Dev: {data.std().values:.2f}")

    plt.figure(figsize=(12, 6))
    ax = plt.axes(projection=ccrs.PlateCarree())
    
    data.plot.pcolormesh(ax=ax, x='lon', y='lat', transform=ccrs.PlateCarree(), cmap=cmap, cbar_kwargs={'shrink': 0.7})
    
    ax.coastlines()
    ax.gridlines(draw_labels=True, dms=True, x_inline=False, y_inline=False)
    
    if title is None:
        plot_title = f'Global Map of {var_name}'
        if level is not None:
            plot_title += f' at Level {level}'
    else:
        plot_title = title
        
    plt.title(plot_title)
    
    plot_filename = os.path.join(output_path, f'{var_name}_level_{level}.png' if level else f'{var_name}.png')
    plt.savefig(plot_filename, dpi=300, bbox_inches='tight')
    plt.close()
    print(f"[INFO] Saved plot: {plot_filename}")

def plot_vertical_cross_section(ds, var_name, output_path, lon=0, cmap='coolwarm', title=None):
    """
    Creates and saves a vertical cross-section plot for a given variable.
    """
    if var_name not in ds.variables:
        print(f"[WARNING] Variable '{var_name}' not found for vertical plot. Skipping.")
        return

    data = ds[var_name]

    # Squeeze time if it exists
    if 'time' in data.dims and data.sizes['time'] == 1:
        data = data.squeeze('time')

    # Select the cross-section at the specified longitude
    data_slice = data.sel(lon=lon, method='nearest')

    # --- Print Statistics for the slice ---
    print(f"  - Stats for Vertical Slice of {var_name} at longitude {data_slice.lon.values:.2f}")
    print(f"    - Min: {data_slice.min().values:.2f}")
    print(f"    - Max: {data_slice.max().values:.2f}")
    print(f"    - Mean: {data_slice.mean().values:.2f}")

    plt.figure(figsize=(10, 8))
    
    plt.gca().invert_yaxis()
    
    data_slice.plot(y='level', cmap=cmap, yincrease=False)
    
    if title is None:
        plot_title = f'Vertical Profile of {var_name} at {data_slice.lon.values:.2f}°E'
    else:
        plot_title = title

    plt.title(plot_title)
    plt.ylabel('Model Level')
    plt.xlabel('Latitude')
    
    plot_filename = os.path.join(output_path, f'{var_name}_vertical_profile_lon_{lon}.png')
    plt.savefig(plot_filename, dpi=300, bbox_inches='tight')
    plt.close()
    print(f"[INFO] Saved plot: {plot_filename}")

def main():
    """Main function to parse arguments and generate plots."""
    parser = argparse.ArgumentParser(description="Generate validation plots for ERA5 data.")
    parser.add_argument("input_file", type=str, help="Path to the input NetCDF file.")
    parser.add_argument("--output_dir", type=str, default="validate/plots", help="Base directory to save the plots.")
    
    args = parser.parse_args()

    if not os.path.exists(args.input_file):
        print(f"[ERROR] Input file not found: {args.input_file}")
        return

    # --- Create Date-Specific Output Directory ---
    datetime_str = None
    match = re.search(r'(\d{10})', os.path.basename(args.input_file))
    if match:
        datetime_str = match.group(1)

    if not datetime_str:
        print("[ERROR] Could not extract YYYYMMDDHH from filename. Plots will be saved in the base directory.")
        plot_output_dir = args.output_dir
    else:
        plot_output_dir = os.path.join(args.output_dir, datetime_str)

    os.makedirs(plot_output_dir, exist_ok=True)
    print(f"[INFO] Plots will be saved to: {plot_output_dir}")
    
    ds = xr.open_dataset(args.input_file)

    print(f"\n[INFO] Generating plots for {args.input_file}")

    # --- Horizontal Plots ---
    print("\n--- Generating Horizontal Plots ---")
    plot_variable(ds, 'T_SKIN', plot_output_dir, title='Skin Temperature')
    plot_variable(ds, 'T', plot_output_dir, level=50, title='Temperature at Model Level 50')
    plot_variable(ds, 'U', plot_output_dir, level=50, title='U-Wind at Model Level 50')
    plot_variable(ds, 'V', plot_output_dir, level=50, title='V-Wind at Model Level 50')
    plot_variable(ds, 'RELHUM', plot_output_dir, level=70, title='Relative Humidity at Model Level 70')
    plot_variable(ds, 'FR_LAND', plot_output_dir, title='Land Fraction', cmap='terrain')

    # --- Vertical Plots ---
    print("\n--- Generating Vertical Cross-Section Plots ---")
    plot_vertical_cross_section(ds, 'T', plot_output_dir, lon=0)
    
    print("\n[INFO] Plot generation complete.")

if __name__ == "__main__":
    main()
