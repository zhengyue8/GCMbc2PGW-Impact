#!/usr/bin/env python3
"""
Analyze different cutoff levels for humidity tapering
Help decide the optimal cutoff pressure level
"""

import numpy as np
import xarray as xr
import matplotlib.pyplot as plt

# Read original hur_delta file
original = xr.open_dataset('work/regridded_deltas/hur_delta_original.nc')

# Extract humidity data for the same location as before
lon_sel = 120.0
lat_sel = 20.0
time_idx = 0

# Select data at the specified location
hur_orig = original['hur'].isel(time=time_idx).sel(lon=lon_sel, lat=lat_sel, method='nearest')
pressure_levels = original['lev'].values / 100  # Convert Pa to hPa

# Analyze the vertical gradient and absolute values
print("=== Analysis of hur_delta vertical structure ===")
print(f"Location: {lon_sel}°E, {lat_sel}°N")
print()

print("Pressure (hPa) | Value (kg/kg) | |Value| | Gradient to next level")
print("-" * 65)

for i in range(len(pressure_levels)):
    p = pressure_levels[i]
    val = hur_orig.values[i]
    abs_val = abs(val)
    
    if i < len(pressure_levels) - 1:
        next_val = hur_orig.values[i + 1]
        gradient = abs(next_val - val)
        gradient_str = f"{gradient:8.3f}"
    else:
        gradient_str = "    N/A "
    
    print(f"{p:11.0f} | {val:10.5f} | {abs_val:7.3f} | {gradient_str}")

print()
print("=== Suggested cutoff analysis ===")

# Define potential cutoff levels
cutoff_candidates = [200, 150, 100, 70, 50]

print("Cutoff (hPa) | Levels tapered | Max tapered value | Levels kept")
print("-" * 60)

for cutoff in cutoff_candidates:
    tapered_mask = pressure_levels < cutoff
    kept_mask = pressure_levels >= cutoff
    
    n_tapered = np.sum(tapered_mask)
    n_kept = np.sum(kept_mask)
    
    if n_tapered > 0:
        max_tapered = np.max(np.abs(hur_orig.values[tapered_mask]))
    else:
        max_tapered = 0.0
    
    print(f"{cutoff:10.0f} | {n_tapered:13d} | {max_tapered:16.3f} | {n_kept:11d}")

print()
print("=== Recommendations ===")

# Look for significant jumps in absolute values
abs_values = np.abs(hur_orig.values)
ratios = []
for i in range(1, len(abs_values)):
    if abs_values[i-1] > 0:
        ratio = abs_values[i] / abs_values[i-1]
        ratios.append((pressure_levels[i], ratio, abs_values[i]))

print("Pressure levels with large increases in |hur_delta|:")
for p, ratio, val in ratios:
    if ratio > 3.0:  # More than 3x increase
        print(f"  {p:6.0f} hPa: {ratio:.1f}x increase, |value| = {val:.3f}")

print()

# Statistical analysis
mean_low = np.mean(np.abs(hur_orig.values[pressure_levels >= 200]))
mean_high = np.mean(np.abs(hur_orig.values[pressure_levels < 100]))

print(f"Mean |hur_delta| in troposphere (>=200 hPa): {mean_low:.3f}")
print(f"Mean |hur_delta| in high levels (<100 hPa): {mean_high:.3f}")
print(f"High/Low ratio: {mean_high/mean_low:.1f}")

print()
print("Suggested cutoff levels (in order of preference):")
print("1. 100 hPa - Conservative, removes clearly anomalous high values (>10)")
print("2.  70 hPa - More aggressive, removes extreme spike but keeps moderate values")
print("3. 150 hPa - Current setting, more conservative approach")

# Create visualization
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(15, 6))

# Plot 1: Original profile with different cutoff options
ax1.plot(hur_orig.values, pressure_levels, 'b-', linewidth=2, label='Original hur_delta')
ax1.invert_yaxis()
ax1.set_ylabel('Pressure (hPa)', fontsize=12)
ax1.set_xlabel('Specific Humidity Delta (kg/kg)', fontsize=12)
ax1.set_title('Humidity Delta Profile with Cutoff Options', fontsize=14)
ax1.grid(True, alpha=0.3)

# Add cutoff lines
colors = ['red', 'orange', 'green']
for i, cutoff in enumerate([150, 100, 70]):
    ax1.axhline(y=cutoff, color=colors[i], linestyle='--', alpha=0.7, 
                label=f'{cutoff} hPa cutoff')

ax1.legend()

# Plot 2: Absolute values (log scale)
ax2.semilogy(np.abs(hur_orig.values), pressure_levels, 'b-', linewidth=2, marker='o')
ax2.invert_yaxis()
ax2.set_ylabel('Pressure (hPa)', fontsize=12)
ax2.set_xlabel('|Specific Humidity Delta| (kg/kg)', fontsize=12)
ax2.set_title('|Humidity Delta| (Log Scale)', fontsize=14)
ax2.grid(True, alpha=0.3)

# Add cutoff lines
for i, cutoff in enumerate([150, 100, 70]):
    ax2.axhline(y=cutoff, color=colors[i], linestyle='--', alpha=0.7)

plt.tight_layout()
plt.savefig('work/regridded_deltas/cutoff_analysis.png', dpi=300, bbox_inches='tight')
print(f"\nPlot saved as: work/regridded_deltas/cutoff_analysis.png")

original.close()