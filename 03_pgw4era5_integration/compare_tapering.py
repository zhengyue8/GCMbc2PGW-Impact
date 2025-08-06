#!/usr/bin/env python3
"""
Compare hur_delta before and after tapering
Show vertical profiles to verify tapering effectiveness
"""

import numpy as np
import xarray as xr
import matplotlib.pyplot as plt
import matplotlib.patches as patches

# Read original and tapered hur_delta files
original = xr.open_dataset('work/regridded_deltas/hur_delta_original.nc')
tapered = xr.open_dataset('work/regridded_deltas/hur_delta.nc')

# Extract humidity data for a specific location and time
# Use the same location as in the validation: 120°E, 20°N
lon_sel = 120.0
lat_sel = 20.0
time_idx = 0  # First time step

# Select data at the specified location
hur_orig = original['hur'].isel(time=time_idx).sel(lon=lon_sel, lat=lat_sel, method='nearest')
hur_tap = tapered['hur'].isel(time=time_idx).sel(lon=lon_sel, lat=lat_sel, method='nearest')

# Get pressure levels
pressure_levels = original['lev'].values / 100  # Convert Pa to hPa

# Create the comparison plot
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 8))

# Plot 1: Original vs Tapered profiles
ax1.plot(hur_orig.values, pressure_levels, 'b-', linewidth=2, label='Original hur_delta')
ax1.plot(hur_tap.values, pressure_levels, 'r-', linewidth=2, label='Tapered hur_delta')
ax1.invert_yaxis()
ax1.set_ylabel('Pressure (hPa)', fontsize=12)
ax1.set_xlabel('Specific Humidity Delta (kg/kg)', fontsize=12)
ax1.set_title(f'Humidity Delta Profiles at {lon_sel}°E, {lat_sel}°N', fontsize=14)
ax1.grid(True, alpha=0.3)
ax1.legend(fontsize=11)

# Add 100 hPa cutoff line
ax1.axhline(y=100, color='red', linestyle='--', alpha=0.7, linewidth=2)
ax1.text(0.02, 100, '100 hPa Cutoff', fontsize=10, color='red', va='bottom')

# Highlight the tapered region
rect = patches.Rectangle((ax1.get_xlim()[0], 0), 
                        ax1.get_xlim()[1] - ax1.get_xlim()[0], 100,
                        linewidth=0, edgecolor='none', facecolor='red', alpha=0.1)
ax1.add_patch(rect)
ax1.text(0.01, 50, 'Tapered\nRegion', fontsize=10, color='red', alpha=0.7, ha='center', va='center')

# Plot 2: Difference (Original - Tapered)
difference = hur_orig.values - hur_tap.values
ax2.plot(difference, pressure_levels, 'g-', linewidth=2, label='Original - Tapered')
ax2.invert_yaxis()
ax2.set_ylabel('Pressure (hPa)', fontsize=12)
ax2.set_xlabel('Difference (kg/kg)', fontsize=12)
ax2.set_title('Tapering Effect (Original - Tapered)', fontsize=14)
ax2.grid(True, alpha=0.3)
ax2.legend(fontsize=11)

# Add 100 hPa cutoff line
ax2.axhline(y=100, color='red', linestyle='--', alpha=0.7, linewidth=2)
ax2.text(difference.max()*0.1, 100, '100 hPa Cutoff', fontsize=10, color='red', va='bottom')

# Add vertical line at zero
ax2.axvline(x=0, color='black', linestyle='-', alpha=0.3)

plt.tight_layout()

# Print some statistics
print("=== Tapering Analysis Results ===")
print(f"Location: {lon_sel}°E, {lat_sel}°N")
print(f"Time: {original.time.values[time_idx]}")
print()

print("Pressure levels and changes:")
for i, p in enumerate(pressure_levels):
    orig_val = hur_orig.values[i]
    tap_val = hur_tap.values[i]
    diff = orig_val - tap_val
    status = "TAPERED" if p < 100 else "KEPT"
    print(f"{p:6.0f} hPa: {orig_val:8.5f} -> {tap_val:8.5f} (diff: {diff:8.5f}) [{status}]")

print()
print("Summary:")
high_levels = pressure_levels < 100
print(f"High levels (< 100 hPa): {np.sum(high_levels)} levels")
print(f"Original max at high levels: {hur_orig.values[high_levels].max():.6f}")
print(f"Tapered max at high levels: {hur_tap.values[high_levels].max():.6f}")
print(f"All high levels set to zero: {np.all(hur_tap.values[high_levels] == 0)}")

# Save the plot
plt.savefig('work/regridded_deltas/hur_delta_tapering_comparison.png', dpi=300, bbox_inches='tight')
print()
print("Plot saved as: work/regridded_deltas/hur_delta_tapering_comparison.png")

# Close datasets
original.close()
tapered.close()