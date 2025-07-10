# ⚠️ CRITICAL: Data Safety Guidelines

## 🛡️ Protecting Expensive Computations

This workflow involves computationally expensive steps that can take **several hours** to complete:

- **Step 1**: ERA5 GRIB to NetCDF conversion (~30min for full dataset)
- **Step 3**: PGW interpolation and processing (~2-4 hours)
- **Step 4**: GRIB conversion (~30min)

### ❌ **NEVER DELETE THESE DIRECTORIES** ❌



## 🔒 **Safety Measures Implemented**

### 1. **.gitignore Protection**
- Intermediate files are excluded from git operations
- Prevents accidental commits of large files
- Protects against IDE auto-cleanup

### 2. **Staged Cleanup Strategy**
- Only clean files AFTER next step completes
- Verify outputs exist before cleanup
- Archive option for safety

### 3. **Clear File Organization**


## 📋 **Safe Cleanup Workflow**

### When Step 3 Completes:
total 65
drwxrwxr-x 2 zhengyue zhengyue 33280 Jul  8 22:59 .
drwxrwxr-x 4 zhengyue zhengyue 33280 Jul  8 22:59 ..

### When Step 4 Completes:


## 🚨 **Emergency Recovery**

If intermediate files are accidentally deleted:

### ERA5 NetCDF files deleted:
Converting ERA5 GRIB files to NetCDF format...
Input directory: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5
Output directory: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5_netcdf
⏭ Skipping (already exists): era5_pl_0p25_2018090812.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090821.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090806.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090818.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090800.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090803.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090815.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090809.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090803.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090815.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090809.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090821.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090812.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090806.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090800.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090818.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091121.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091112.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091106.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091100.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091118.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091103.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091115.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091109.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091103.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091115.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091109.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091112.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091121.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091106.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091118.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091100.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091609.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091615.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091603.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091600.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091618.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091606.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091621.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091612.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091618.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091600.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091606.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091612.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091621.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091609.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091615.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091603.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092015.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092009.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092003.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092006.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092018.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092000.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092012.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092021.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092006.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092000.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092018.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092021.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092012.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092015.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092009.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092003.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091806.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091818.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091800.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091812.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091821.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091815.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091809.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091803.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091815.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091809.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091803.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091806.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091800.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091818.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091821.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091812.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091203.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091215.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091209.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091212.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091221.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091206.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091218.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091200.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091221.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091212.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091206.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091200.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091218.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091203.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091215.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091209.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091509.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091515.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091503.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091500.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091518.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091506.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091521.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091512.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091518.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091500.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091506.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091512.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091521.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091509.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091515.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091503.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091715.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091709.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091703.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091706.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091718.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091700.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091712.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091721.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091706.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091700.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091718.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091721.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091712.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091715.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091709.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091703.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091015.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091009.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091003.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091006.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091018.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091000.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091012.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091021.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091006.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091000.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091018.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091021.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091012.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091015.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091009.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091003.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090903.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090915.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090909.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090912.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090921.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090906.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090918.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090900.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090921.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090912.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090906.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090900.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090918.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090903.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090915.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090909.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090709.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090715.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090703.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090718.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090700.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090706.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090712.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090721.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090700.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090718.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090706.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090721.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090712.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090709.nc
⏭ Skipping (already exists): era5_pl_0p25_2018090715.nc
⏭ Skipping (already exists): era5_sl_0p25_2018090703.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091403.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091409.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091415.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091412.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091421.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091418.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091400.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091406.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091421.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091412.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091400.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091418.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091406.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091403.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091409.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091415.nc
⏭ Skipping (already exists): era5_sl_0p25_2018092100.nc
⏭ Skipping (already exists): era5_pl_0p25_2018092100.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091318.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091300.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091306.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091312.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091321.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091309.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091315.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091303.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091309.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091315.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091303.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091300.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091318.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091306.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091321.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091312.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091903.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091915.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091909.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091921.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091912.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091906.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091900.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091918.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091912.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091921.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091906.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091918.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091900.nc
⏭ Skipping (already exists): era5_pl_0p25_2018091903.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091915.nc
⏭ Skipping (already exists): era5_sl_0p25_2018091909.nc
Conversion complete\!

### PGW files deleted:
Activating pgw4era5 environment...
  ✓ Environment activated successfully
  ✓ Python version: Python 3.9.23

==============================================================================
STEP 3: PGW4ERA5 Integration
==============================================================================
Project root: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6
Delta data directory: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data
ERA5 data directory: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5_netcdf
Step 3 work directory: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/03_pgw4era5_integration/work

Step 1: Checking delta files...
-----------------------------
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/ta_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/hur_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/ua_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/va_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/zg_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/tas_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/tos_delta.nc
  ✓ Found: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data/ps_historical.nc
  ✓ All required delta files found!

Step 2: Finding ERA5 example file for regridding...
------------------------------------------------
  Using ERA5 example file: /HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5_netcdf/201809/20180916/era5_pl_0p25_2018091618.nc

Step 3: Preprocessing deltas (regridding to ERA5 grid)...
-------------------------------------------------------
  Processing variable: ta
Namespace(processing_step='regridding', input_dir='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data', output_dir='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/03_pgw4era5_integration/work/preprocessed_deltas', era5_file_path='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5_netcdf/201809/20180916/era5_pl_0p25_2018091618.nc', var_names='ta')
Run regridding for variable names ['ta'].
ta
Regridding: Use periodic boundary conditions for GCM input data as it appears to be periodic in longitudinal direction.
1
2
3
4
5
Using scipy interpolation for latitude regridding...
  Source grid: 147 points (-90.00 to 90.00)
  Target grid: 721 points (-90.00 to 90.00)
  ✓ Latitude interpolation completed
6
7
Applying longitude interpolation...
8
Regridding: Use periodic boundary conditions for GCM input data as it appears to be periodic in longitudinal direction.
1
2
3
4
5
Using scipy interpolation for latitude regridding...
  Source grid: 147 points (-90.00 to 90.00)
  Target grid: 721 points (-90.00 to 90.00)
  ✓ Latitude interpolation completed
6
7
Applying longitude interpolation...
8
    ✓ Completed regridding for ta
  Processing variable: hur
Namespace(processing_step='regridding', input_dir='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/PGW4ERA5/data', output_dir='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/03_pgw4era5_integration/work/preprocessed_deltas', era5_file_path='/HOME/zhengyue/EM_data/climate-scenario-replayer-pgw4era5-corrected-cmip6/01_data_raw/ERA5_netcdf/201809/20180916/era5_pl_0p25_2018091618.nc', var_names='hur')
Run regridding for variable names ['hur'].
hur
Regridding: Use periodic boundary conditions for GCM input data as it appears to be periodic in longitudinal direction.
1
2
3
4
5
Using scipy interpolation for latitude regridding...
  Source grid: 147 points (-90.00 to 90.00)
  Target grid: 721 points (-90.00 to 90.00)
  ✓ Latitude interpolation completed
6
7
Applying longitude interpolation...
8
Regridding: Use periodic boundary conditions for GCM input data as it appears to be periodic in longitudinal direction.
1
2
3
4
5
Using scipy interpolation for latitude regridding...
  Source grid: 147 points (-90.00 to 90.00)
  Target grid: 721 points (-90.00 to 90.00)
  ✓ Latitude interpolation completed
6
7
Applying longitude interpolation...
8

## 💡 **Best Practices**

1. **Run in background**: Use `nohup` or `screen` for long processes
2. **Monitor disk space**: Check available space before starting
3. **Backup critical outputs**: Copy final files to safe location
4. **Use version control**: Commit scripts, not data
5. **Document runs**: Keep logs of successful completions

## 📊 **Typical Disk Usage**

| Step | Directory | Size | Can Delete After |
|------|-----------|------|------------------|
| 1 | ERA5_netcdf | ~50GB | Step 3 completes |
| 3 | preprocessed_deltas | ~20GB | Step 4 completes |
| 3 | pgw_era5_output | ~60GB | **NEVER** (final output) |
| 4 | grib_output | ~40GB | **NEVER** (final output) |

**Remember: Hours of computation time are more valuable than disk space\!**
