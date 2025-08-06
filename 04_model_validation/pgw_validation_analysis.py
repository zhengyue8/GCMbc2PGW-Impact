#!/usr/bin/env python3
# pgw_validation_analysis.py
# Author: Y.[2025]
# Description: Automated validation script for PGW-modified ERA5 data analysis.
#              Performs multi-faceted comparison between original ERA5 data 
#              and PGW-modified ERA5 data for validation of climate change signal application.
#              Generates spatial maps, vertical profiles, cross-sections, and statistical analysis.
#              All steps and analysis follow technical specification.


import xarray as xr
import matplotlib.pyplot as plt
import cartopy.crs as ccrs
import cartopy.feature as cfeature
import numpy as np
import pandas as pd
from pathlib import Path
import os
import warnings
warnings.filterwarnings('ignore')

# =============================================================================
# USER CONFIGURATION - Modify only this section
# =============================================================================
# Analysis time format: YYYYMMDDHH (e.g., "2018091300", "2017082200")
# This can also be set via environment variable: export ANALYSIS_TIME="2018091300"
ANALYSIS_TIME = os.environ.get('ANALYSIS_TIME', "2018091300")

# Case name (can be set via environment variable from pipeline)
CASE_NAME = os.environ.get('CASE_NAME', "Mangkhut2018")
# =============================================================================

# Base directories
BASE_DIR = Path("/HOME/zhengyue/EM_data/GCMbc2PGW-Impact")
PGW_BASE_DIR = BASE_DIR / f"03_pgw4era5_integration/output_pgw/{CASE_NAME}"
ERA5_BASE_DIR = BASE_DIR / "01_data_raw/ERA5_model_level"
OUTPUT_BASE_DIR = BASE_DIR / "04_model_validation"

# Generate file paths automatically based on analysis time
def generate_file_paths(analysis_time):
    """Generate all file paths based on analysis time"""
    # Extract date components
    year = analysis_time[:4]
    month = analysis_time[4:6]
    day = analysis_time[6:8]
    hour = analysis_time[8:10]
    
    # Generate paths
    pgw_file = PGW_BASE_DIR / f"cas{analysis_time}.nc"
    era5_file = ERA5_BASE_DIR / f"{year}{month}" / f"{year}{month}{day}" / f"cas{analysis_time}.nc"
    output_dir = OUTPUT_BASE_DIR / analysis_time
    difference_file = f"difference_{analysis_time}.nc"
    
    return pgw_file, era5_file, output_dir, difference_file

# Generate current file paths
PGW_FILE, ERA5_FILE, OUTPUT_DIR, DIFFERENCE_FILE = generate_file_paths(ANALYSIS_TIME)

class PGWValidator:
    """Main class for PGW validation analysis"""
    
    def __init__(self, pgw_file, era5_file, output_dir="."):
        self.pgw_file = pgw_file
        self.era5_file = era5_file
        self.output_dir = Path(output_dir)
        
        # Create output directory if it doesn't exist
        self.output_dir.mkdir(parents=True, exist_ok=True)
        
        self.difference_file = self.output_dir / DIFFERENCE_FILE
        
        # Representative location for vertical profiles (near typhoon)
        self.rep_lon = 120.0  # 120E
        self.rep_lat = 20.0   # 20N
        
        print(f"Initializing PGW Validator for analysis time: {ANALYSIS_TIME}")
        print(f"PGW File: {self.pgw_file}")
        print(f"ERA5 File: {self.era5_file}")
        print(f"Output Directory: {self.output_dir}")
        print(f"Representative location: {self.rep_lon}E, {self.rep_lat}N")
    
    def analysis_4_1_difference_calculation(self):
        """
        Analysis 4.1: Sanity Check & Difference Calculation
        Creates difference file (PGW - ERA5) for all key variables
        """
        print("\n" + "="*60)
        print("Analysis 4.1: Sanity Check & Difference Calculation")
        print("="*60)
        
        print("Loading PGW file...")
        ds_pgw = xr.open_dataset(self.pgw_file, chunks={'time': 1})
        
        print("Loading ERA5 file...")
        ds_era5 = xr.open_dataset(self.era5_file, chunks={'time': 1})
        
        print("Verifying dimensions and coordinates...")
        # Check if dimensions match
        pgw_dims = set(ds_pgw.sizes.keys())
        era5_dims = set(ds_era5.sizes.keys())
        
        if pgw_dims != era5_dims:
            print(f"WARNING: Dimension mismatch!")
            print(f"PGW dimensions: {pgw_dims}")
            print(f"ERA5 dimensions: {era5_dims}")
        
        # Check coordinate alignment
        coords_match = True
        for coord in ['lon', 'lat', 'level']:  # Corrected coordinate names
            if coord in ds_pgw.coords and coord in ds_era5.coords:
                if not np.allclose(ds_pgw[coord].values, ds_era5[coord].values):
                    print(f"WARNING: {coord} coordinates don't match!")
                    coords_match = False
        
        if coords_match:
            print("✓ Dimensions and coordinates are compatible")
        
        print("Calculating differences (PGW - ERA5)...")
        # Only calculate differences for common variables
        common_vars = set(ds_pgw.data_vars) & set(ds_era5.data_vars)
        print(f"Common variables for difference calculation: {len(common_vars)}")
        
        # Create difference dataset for common variables only
        diff_dict = {}
        for var in common_vars:
            print(f"  Processing {var}...")
            diff_dict[var] = ds_pgw[var] - ds_era5[var]
        
        ds_diff = xr.Dataset(diff_dict, coords=ds_pgw.coords)
        
        # Add metadata
        ds_diff.attrs['title'] = 'Difference between PGW-modified and original ERA5 data'
        ds_diff.attrs['description'] = 'PGW_minus_ERA5 = PGW_data - ERA5_data'
        ds_diff.attrs['creation_date'] = pd.Timestamp.now().strftime('%Y-%m-%d %H:%M:%S')
        
        print(f"Saving difference file to: {self.difference_file}")
        ds_diff.to_netcdf(self.difference_file)
        
        # Print summary statistics
        print("\nSummary of key variables in difference file:")
        key_vars = ['T', 'QV', 'U', 'V', 'PS']  # Corrected variable names
        for var in key_vars:
            if var in ds_diff.data_vars:
                values = ds_diff[var].values
                print(f"{var:3s}: min={np.nanmin(values):8.3f}, max={np.nanmax(values):8.3f}, mean={np.nanmean(values):8.3f}")
        
        ds_pgw.close()
        ds_era5.close()
        ds_diff.close()
        
        print("✓ Analysis 4.1 completed successfully")
        return True
    
    def analysis_4_2_vertical_profiles(self):
        """
        Analysis 4.2: Vertical Profile Analysis
        Compare vertical profiles at representative location (emulates Brogli et al. Figure 5)
        """
        print("\n" + "="*60)
        print("Analysis 4.2: Vertical Profile Analysis")
        print("="*60)
        
        print("Loading data files...")
        ds_pgw = xr.open_dataset(self.pgw_file, chunks={'time': 1})
        ds_era5 = xr.open_dataset(self.era5_file, chunks={'time': 1})
        
        # Select representative location
        print(f"Extracting profiles at {self.rep_lon}E, {self.rep_lat}N...")
        
        # Find nearest grid point - using corrected coordinate names
        pgw_point = ds_pgw.sel(lon=self.rep_lon, lat=self.rep_lat, method='nearest')
        era5_point = ds_era5.sel(lon=self.rep_lon, lat=self.rep_lat, method='nearest')
        
        # Variables to analyze - using corrected variable names
        variables = [
            ('T', 'Temperature (K)', 'Temperature'),
            ('QV', 'Specific Humidity (kg/kg)', 'Specific Humidity'),  # Using QV instead of hur
            ('U', 'Zonal Wind (m/s)', 'Zonal Wind'),
            ('V', 'Meridional Wind (m/s)', 'Meridional Wind')
        ]
        
        fig, axes = plt.subplots(2, 2, figsize=(12, 10))
        axes = axes.flatten()
        
        for i, (var, ylabel, title) in enumerate(variables):
            ax = axes[i]
            
            if var in ds_pgw.data_vars and var in ds_era5.data_vars:
                # Extract profiles (take first time step)
                pgw_profile = pgw_point[var].isel(time=0)
                era5_profile = era5_point[var].isel(time=0)
                
                # Plot profiles
                ax.plot(era5_profile.values, era5_profile.level, 'b-', linewidth=2, label='Original ERA5')
                ax.plot(pgw_profile.values, pgw_profile.level, 'r-', linewidth=2, label='PGW-modified')
                
                ax.set_ylabel('Model Level')
                ax.set_xlabel(ylabel)
                ax.set_title(f'{title} at {self.rep_lon}°E, {self.rep_lat}°N')
                ax.legend()
                ax.grid(True, alpha=0.3)
                ax.invert_yaxis()  # Higher pressure at bottom
            else:
                ax.text(0.5, 0.5, f'{var} not available in both files', transform=ax.transAxes, ha='center')
                ax.set_title(f'{title} - Variable not available')
        
        plt.tight_layout()
        output_file = self.output_dir / 'vertical_profiles_analysis.png'
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
        print(f"✓ Vertical profiles saved to: {output_file}")
        plt.close()
        
        ds_pgw.close()
        ds_era5.close()
        
        print("✓ Analysis 4.2 completed successfully")
        return True
    
    def analysis_4_3_spatial_maps(self):
        """
        Analysis 4.3: Spatial Map Analysis (2D Fields)
        Create spatial maps to visualize changes in key 2D fields
        """
        print("\n" + "="*60)
        print("Analysis 4.3: Spatial Map Analysis (2D Fields)")
        print("="*60)
        
        print("Loading difference file...")
        ds_diff = xr.open_dataset(self.difference_file)
        
        # Map specifications - using corrected variable names
        maps_config = [
            ('PS', 'Δ Surface Pressure (Pa)', 'RdBu_r', 'surface_pressure_delta'),
            ('SST', 'Δ Sea Surface Temperature (K)', 'RdBu_r', 'sst_delta'),  # Corrected
            ('T2M', 'Δ 2m Air Temperature (K)', 'RdBu_r', 'air_temp_delta')  # Corrected
        ]
        
        for var, title, cmap, filename in maps_config:
            if var in ds_diff.data_vars:
                print(f"Creating map for {var}...")
                
                fig = plt.figure(figsize=(12, 8))
                ax = plt.axes(projection=ccrs.PlateCarree())
                
                # Get data (first time step) - using corrected coordinate names
                data = ds_diff[var].isel(time=0)
                
                # Create the plot
                im = ax.contourf(data.lon, data.lat, data.values, 
                               levels=20, cmap=cmap, transform=ccrs.PlateCarree())
                
                # Add map features
                ax.add_feature(cfeature.COASTLINE, linewidth=0.5)
                ax.add_feature(cfeature.BORDERS, linewidth=0.3)
                ax.add_feature(cfeature.OCEAN, alpha=0.3)
                ax.add_feature(cfeature.LAND, alpha=0.3)
                
                # Add gridlines
                gl = ax.gridlines(draw_labels=True, linewidth=0.5, alpha=0.5)
                gl.top_labels = False
                gl.right_labels = False
                
                # Colorbar
                cbar = plt.colorbar(im, ax=ax, shrink=0.6, pad=0.05)
                cbar.set_label(title, fontsize=12)
                
                # Title and save
                plt.title(title, fontsize=14, fontweight='bold')
                output_file = self.output_dir / f'{filename}_map.png'
                plt.savefig(output_file, dpi=300, bbox_inches='tight')
                print(f"✓ {var} map saved to: {output_file}")
                plt.close()
                
                # Print statistics for surface pressure (priority for 503 hPa issue)
                if var == 'PS':
                    values = data.values
                    print(f"  Surface Pressure Statistics:")
                    print(f"    Min: {np.nanmin(values):8.2f} Pa")
                    print(f"    Max: {np.nanmax(values):8.2f} Pa")
                    print(f"    Mean: {np.nanmean(values):8.2f} Pa")
                    print(f"    Std: {np.nanstd(values):8.2f} Pa")
                    
                    # Check for extreme values
                    extreme_threshold = 3 * np.nanstd(values)
                    extreme_mask = np.abs(values) > extreme_threshold
                    if np.any(extreme_mask):
                        print(f"  WARNING: Found {np.sum(extreme_mask)} extreme values (>3σ)")
            else:
                print(f"WARNING: Variable {var} not found in difference file")
        
        ds_diff.close()
        
        print("✓ Analysis 4.3 completed successfully")
        return True
    
    def analysis_4_4_cross_sections(self):
        """
        Analysis 4.4: Cross-Section Analysis (3D Fields)
        Create vertical cross-sections (emulates Brogli et al. Figure 4)
        """
        print("\n" + "="*60)
        print("Analysis 4.4: Cross-Section Analysis (3D Fields)")
        print("="*60)
        
        print("Loading files...")
        ds_diff = xr.open_dataset(self.difference_file)
        ds_era5 = xr.open_dataset(self.era5_file, chunks={'time': 1})
        
        # Cross-section latitude (around typhoon area)
        cross_lat = 20.0
        print(f"Creating zonal cross-section at {cross_lat}°N...")
        
        # Select cross-section - using corrected coordinate names
        diff_cross = ds_diff.sel(lat=cross_lat, method='nearest').isel(time=0)
        era5_cross = ds_era5.sel(lat=cross_lat, method='nearest').isel(time=0)
        
        # Create plots
        fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(14, 10))
        
        # Plot 1: Δ Zonal Wind (U)
        if 'U' in diff_cross.data_vars:
            print("Plotting Δ Zonal Wind cross-section...")
            
            # Difference field
            im1 = ax1.contourf(diff_cross.lon, diff_cross.level, diff_cross['U'].values, 
                              levels=20, cmap='RdBu_r', extend='both')
            
            # Original field contours for context
            cs1 = ax1.contour(era5_cross.lon, era5_cross.level, era5_cross['U'].values, 
                             levels=10, colors='black', linewidths=0.5, alpha=0.7)
            ax1.clabel(cs1, inline=True, fontsize=8)
            
            ax1.set_ylabel('Model Level')
            ax1.set_title(f'Δ Zonal Wind (U) at {cross_lat}°N', fontsize=12, fontweight='bold')
            ax1.invert_yaxis()
            ax1.grid(True, alpha=0.3)
            
            cbar1 = plt.colorbar(im1, ax=ax1, shrink=0.8, pad=0.02)
            cbar1.set_label('Δ Zonal Wind (m/s)', fontsize=10)
        
        # Plot 2: Δ Temperature (T)
        if 'T' in diff_cross.data_vars:
            print("Plotting Δ Temperature cross-section...")
            
            # Difference field
            im2 = ax2.contourf(diff_cross.lon, diff_cross.level, diff_cross['T'].values, 
                              levels=20, cmap='RdBu_r', extend='both')
            
            # Original field contours for context
            cs2 = ax2.contour(era5_cross.lon, era5_cross.level, era5_cross['T'].values, 
                             levels=15, colors='black', linewidths=0.5, alpha=0.7)
            ax2.clabel(cs2, inline=True, fontsize=8)
            
            ax2.set_xlabel('Longitude (°E)')
            ax2.set_ylabel('Model Level')
            ax2.set_title(f'Δ Temperature (T) at {cross_lat}°N', fontsize=12, fontweight='bold')
            ax2.invert_yaxis()
            ax2.grid(True, alpha=0.3)
            
            cbar2 = plt.colorbar(im2, ax=ax2, shrink=0.8, pad=0.02)
            cbar2.set_label('Δ Temperature (K)', fontsize=10)
        
        plt.tight_layout()
        output_file = self.output_dir / 'cross_section_analysis.png'
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
        print(f"✓ Cross-section analysis saved to: {output_file}")
        plt.close()
        
        ds_diff.close()
        ds_era5.close()
        
        print("✓ Analysis 4.4 completed successfully")
        return True
    
    def analysis_4_5_statistical_analysis(self):
        """
        Analysis 4.5: Quantitative Statistical Analysis
        Compute and report key statistical metrics that quantify the magnitude 
        and distribution of changes applied by PGW4ERA5 tool
        """
        print("\n" + "="*60)
        print("Analysis 4.5: Quantitative Statistical Analysis")
        print("="*60)
        
        print("Loading difference file...")
        ds_diff = xr.open_dataset(self.difference_file)
        
        # 4.5.1 Global & Domain-Average Statistics (Table)
        print("\n4.5.1 Global & Domain-Average Statistics")
        print("-" * 40)
        
        # Variables to analyze - using corrected variable names
        variables_config = [
            ('PS', 'Surface Pressure', 'Pa'),
            ('T', 'Air Temperature (all levels)', 'K'),
            ('QV', 'Specific Humidity (all levels)', 'kg/kg'),  # Corrected
            ('U', 'Zonal Wind (all levels)', 'm/s'),
            ('V', 'Meridional Wind (all levels)', 'm/s'),
            ('SST', 'Sea Surface Temperature', 'K'),  # Corrected
            ('T2M', '2m Air Temperature', 'K')  # Corrected
        ]
        
        # Create statistics table
        stats_data = []
        
        for var_name, description, units in variables_config:
            if var_name in ds_diff.data_vars:
                print(f"Calculating statistics for {var_name}...")
                
                # Get data (first time step)
                data = ds_diff[var_name].isel(time=0)
                
                # For 3D variables, average over vertical levels first
                if 'level' in data.dims:
                    data = data.mean(dim='level')
                
                # Calculate global statistics
                values = data.values.flatten()
                
                # Remove NaN values for statistics
                valid_values = values[~np.isnan(values)]
                
                if len(valid_values) > 0:
                    stats = {
                        'Variable': f"{var_name}",
                        'Description': description,
                        'Units': units,
                        'Mean': np.mean(valid_values),
                        'Std Dev': np.std(valid_values),
                        'Min': np.min(valid_values),
                        'Max': np.max(valid_values),
                        'N_points': len(valid_values)
                    }
                    stats_data.append(stats)
        
        # Print formatted table
        print(f"\n{'Variable':<8} {'Description':<25} {'Units':<8} {'Mean':>10} {'Std Dev':>10} {'Min':>12} {'Max':>12}")
        print("-" * 95)
        
        for stats in stats_data:
            print(f"{stats['Variable']:<8} {stats['Description']:<25} {stats['Units']:<8} "
                  f"{stats['Mean']:>10.3f} {stats['Std Dev']:>10.3f} "
                  f"{stats['Min']:>12.3f} {stats['Max']:>12.3f}")
        
        # 4.5.2 Vertical Profile of Mean Differences (Plot)
        print(f"\n4.5.2 Vertical Profile of Mean Differences")
        print("-" * 40)
        
        # Variables for vertical profiles - using corrected variable names
        vertical_vars = [
            ('T', 'Temperature (K)', 'Temperature'),
            ('QV', 'Specific Humidity (kg/kg)', 'Specific Humidity'),  # Corrected
            ('U', 'Zonal Wind (m/s)', 'Zonal Wind'),
            ('V', 'Meridional Wind (m/s)', 'Meridional Wind')
        ]
        
        fig, axes = plt.subplots(2, 2, figsize=(12, 10))
        axes = axes.flatten()
        
        for i, (var, ylabel, title) in enumerate(vertical_vars):
            ax = axes[i]
            
            if var in ds_diff.data_vars:
                print(f"Creating vertical profile for {var}...")
                
                # Get 3D data (first time step)
                data = ds_diff[var].isel(time=0)
                
                if 'level' in data.dims:
                    # Calculate horizontal mean at each level - using corrected coordinate names
                    mean_profile = data.mean(dim=['lon', 'lat'])
                    
                    # Plot profile
                    ax.plot(mean_profile.values, mean_profile.level, 'b-', linewidth=2, marker='o', markersize=4)
                    ax.axvline(0, color='k', linestyle='--', alpha=0.5)  # Reference line at zero
                    
                    ax.set_ylabel('Model Level')
                    ax.set_xlabel(f'Mean Δ{ylabel}')
                    ax.set_title(f'Vertical Profile: Δ{title}')
                    ax.grid(True, alpha=0.3)
                    ax.invert_yaxis()  # Higher pressure at bottom
                else:
                    ax.text(0.5, 0.5, f'{var} is 2D variable', transform=ax.transAxes, ha='center')
                    ax.set_title(f'{title} - 2D Variable')
            else:
                ax.text(0.5, 0.5, f'{var} not found', transform=ax.transAxes, ha='center')
                ax.set_title(f'{title} - Not Found')
        
        plt.tight_layout()
        output_file = self.output_dir / 'vertical_mean_profiles.png'
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
        print(f"✓ Vertical mean profiles saved to: {output_file}")
        plt.close()
        
        # 4.5.3 Histogram of Differences (Plot)
        print(f"\n4.5.3 Histogram of Differences")
        print("-" * 40)
        
        if 'PS' in ds_diff.data_vars:
            print("Creating histogram for Surface Pressure differences...")
            
            # Get PS difference data (first time step)
            ps_diff = ds_diff['PS'].isel(time=0)
            ps_values = ps_diff.values.flatten()
            
            # Remove NaN values
            ps_valid = ps_values[~np.isnan(ps_values)]
            
            # Create histogram
            fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 6))
            
            # Full histogram
            ax1.hist(ps_valid, bins=50, alpha=0.7, color='skyblue', edgecolor='black')
            ax1.set_xlabel('Δ Surface Pressure (Pa)')
            ax1.set_ylabel('Frequency')
            ax1.set_title('Distribution of Surface Pressure Changes')
            ax1.grid(True, alpha=0.3)
            ax1.axvline(0, color='red', linestyle='--', label='Zero change')
            ax1.legend()
            
            # Statistics annotation
            mean_val = np.mean(ps_valid)
            std_val = np.std(ps_valid)
            min_val = np.min(ps_valid)
            max_val = np.max(ps_valid)
            
            stats_text = f'Mean: {mean_val:.2f} Pa\nStd: {std_val:.2f} Pa\nMin: {min_val:.2f} Pa\nMax: {max_val:.2f} Pa'
            ax1.text(0.02, 0.98, stats_text, transform=ax1.transAxes, 
                    verticalalignment='top', bbox=dict(boxstyle='round', facecolor='white', alpha=0.8))
            
            # Zoomed histogram (excluding extreme outliers for better visibility)
            # Define "normal" range as mean ± 3*std
            normal_range = 3 * std_val
            normal_mask = np.abs(ps_valid - mean_val) <= normal_range
            ps_normal = ps_valid[normal_mask]
            
            if len(ps_normal) > 0:
                ax2.hist(ps_normal, bins=30, alpha=0.7, color='lightgreen', edgecolor='black')
                ax2.set_xlabel('Δ Surface Pressure (Pa)')
                ax2.set_ylabel('Frequency')
                ax2.set_title('Distribution (Excluding Extreme Outliers)')
                ax2.grid(True, alpha=0.3)
                ax2.axvline(0, color='red', linestyle='--', label='Zero change')
                ax2.legend()
                
                # Count outliers
                n_outliers = len(ps_valid) - len(ps_normal)
                outlier_text = f'Excluded {n_outliers} extreme outliers\n(beyond ±3σ = ±{normal_range:.1f} Pa)'
                ax2.text(0.02, 0.98, outlier_text, transform=ax2.transAxes, 
                        verticalalignment='top', bbox=dict(boxstyle='round', facecolor='yellow', alpha=0.8))
            
            plt.tight_layout()
            output_file = self.output_dir / 'pressure_difference_histogram.png'
            plt.savefig(output_file, dpi=300, bbox_inches='tight')
            print(f"✓ Pressure difference histogram saved to: {output_file}")
            plt.close()
            
            # Report extreme values
            if min_val < -1000 or max_val > 1000:  # Flag if changes > 1000 Pa
                print(f"\n⚠️  EXTREME PRESSURE VALUES DETECTED:")
                print(f"   Minimum change: {min_val:.2f} Pa")
                print(f"   Maximum change: {max_val:.2f} Pa")
                
                # Find locations of extreme values
                extreme_threshold = 1000  # Pa
                extreme_mask = np.abs(ps_diff.values) > extreme_threshold
                if np.any(extreme_mask):
                    n_extreme = np.sum(extreme_mask)
                    print(f"   Number of grid points with |ΔPS| > {extreme_threshold} Pa: {n_extreme}")
        
        else:
            print("WARNING: PS (Surface Pressure) variable not found for histogram analysis")
        
        ds_diff.close()
        
        print("✓ Analysis 4.5 completed successfully")
        return True
    
    def run_complete_validation(self):
        """Run all validation analyses in sequence"""
        print("Starting Complete PGW Validation Analysis (CORRECTED VERSION)")
        print("=" * 80)
        
        try:
            # Analysis 4.1: Create difference file
            self.analysis_4_1_difference_calculation()
            
            # Analysis 4.2: Vertical profiles
            self.analysis_4_2_vertical_profiles()
            
            # Analysis 4.3: Spatial maps
            self.analysis_4_3_spatial_maps()
            
            # Analysis 4.4: Cross-sections
            self.analysis_4_4_cross_sections()
            
            # Analysis 4.5: Statistical analysis
            self.analysis_4_5_statistical_analysis()
            
            print("\n" + "=" * 80)
            print("VALIDATION ANALYSIS COMPLETED SUCCESSFULLY")
            print("=" * 80)
            print("Generated files:")
            print(f"  - {self.difference_file}")
            print(f"  - vertical_profiles_analysis.png")
            print(f"  - surface_pressure_delta_map.png")
            print(f"  - sst_delta_map.png") 
            print(f"  - air_temp_delta_map.png")
            print(f"  - cross_section_analysis.png")
            print(f"  - vertical_mean_profiles.png")
            print(f"  - pressure_difference_histogram.png")
            print("\nReady for rigorous quantitative analysis and interpretation!")
            
        except Exception as e:
            print(f"\nERROR during validation: {e}")
            return False
        
        return True


def main():
    """Main execution function"""
    
    print(f"Starting PGW Validation Analysis for time: {ANALYSIS_TIME}")
    print(f"Using configuration:")
    print(f"  PGW File: {PGW_FILE}")
    print(f"  ERA5 File: {ERA5_FILE}")
    print(f"  Output Directory: {OUTPUT_DIR}")
    print("=" * 80)
    
    # Initialize validator with generated paths
    validator = PGWValidator(PGW_FILE, ERA5_FILE, OUTPUT_DIR)
    
    # Run complete validation
    success = validator.run_complete_validation()
    
    if success:
        print(f"\nValidation completed successfully for {ANALYSIS_TIME}.")
        print(f"All output files saved to: {OUTPUT_DIR}")
    else:
        print(f"\nValidation failed for {ANALYSIS_TIME}. Check error messages above.")


if __name__ == "__main__":
    main() 