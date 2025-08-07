# GCMbc2PGW-Impact: A PGW Workflow with Bias-Corrected CMIP6 Data

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)](https://www.python.org/)
[![CDO](https://img.shields.io/badge/CDO-Required-green.svg)](https://code.mpimet.mpg.de/projects/cdo)
[![NCO](https://img.shields.io/badge/NCO-Required-red.svg)](https://nco.sourceforge.net/)
[![Git LFS](https://img.shields.io/badge/Git%20LFS-Enabled-orange.svg)](https://git-lfs.github.com/)

**Author: [Yue Zheng](https://github.com/zhengyue8)**

This project builds a computational "time machine" for weather. It provides an end-to-end workflow to take real-world historical weather events (like Hurricane Katrina, Typhoon Mangkhut) and replay them under the conditions of a future climate, allowing scientists to assess how their impacts might change.

## Project Overview

This project addresses a critical challenge in climate science: how to realistically simulate specific historical extreme weather events (e.g., TC) under a future climate scenario. It does so by implementing the **Pseudo-Global Warming (PGW)** methodology.

The PGW method takes the high-resolution, observation-based atmospheric state from a historical period (from ERA5 reanalysis) and adds a large-scale, mean climate change signal (the Δ from GCMs) to it. This preserves the realistic weather patterns of the historical event while embedding it within a future climate context.

Our approach is innovative, combining three state-of-the-art resources:

1.  **Bias-Corrected CMIP6 Dataset (GCMbc):** We utilize a comprehensive, bias-corrected dataset from 18 CMIP6 models as the basis for our climate change signal (Δ), ensuring the projected changes are scientifically robust.
2.  **ETH Zurich's PGW4ERA5 Software:** We use this specialized tool as our core processing engine. Its key feature is a robust algorithm that ensures the modified atmosphere remains in a state of physical, hydrostatic balance.
3.  **An Automated Pipeline:** This repository contains a fully scripted workflow that automates the entire process, from raw data processing to the generation of model-ready forcing files.

## Data and Software Sources

This workflow integrates state-of-the-art resources from the climate science community. We gratefully acknowledge the creators of these essential components. Users of this workflow should ensure they also cite the original sources appropriately.

### 1. Bias-Corrected CMIP6 Dataset (GCMbc)

The climate change signals (Δ) used in this project are derived from the bias-corrected CMIP6 dataset developed by the **Institute of Atmospheric Physics, Chinese Academy of Sciences**.

*   **Dataset Title:** Bias-corrected CMIP6 global dataset for dynamical downscaling of the historical and future climate (1979–2100)
*   **Data Repository:** [Science Data Bank (DOI: 10.11922/sciencedb.j00001.00286)](https://www.scidb.cn/en/detail?dataSetId=791587189614968832)
*   **Original Publication:**
    > Xu, Z., Han, Y., Tam, CY. et al. Bias-corrected CMIP6 global dataset for dynamical downscaling of the historical and future climate (1979–2100). Sci Data 8, 293 (2021). https://doi.org/10.1038/s41597-021-01079-3

### 2. `PGW4ERA5` Software

The core physical processing engine for applying the climate change signal is the `PGW4ERA5` software package, developed at ETH Zurich.

*   **Software Title:** The pseudo-global-warming (PGW) approach: methodology, software package PGW4ERA5 v1.1, validation and sensitivity analyses
*   **Code Repository:** [https://github.com/Potopoles/PGW4ERA5]
*   **Original Publication:**
    > Brogli, R., Heim, C., Mensch, J., Sørland, S. L., and Schär, C.: The pseudo-global-warming (PGW) approach: methodology, software package PGW4ERA5 v1.1, validation, and sensitivity analyses, Geosci. Model Dev., 16, 907–926, https://doi.org/10.5194/gmd-16-907-2023, 2023.

## Quick Start

For detailed installation and usage instructions, please refer to **[QUICKSTART.md](QUICKSTART.md)** and **[INSTALL.md](INSTALL.md)**.

### Basic Usage Steps

```bash
# 1. Clone the repository and its submodules
git clone --recurse-submodules https://github.com/zhengyue8/GCMbc2PGW-Impact.git
cd GCMbc2PGW-Impact

# 2. Set up your environment (choose one):
# Option A: Using micromamba (recommended)
micromamba create -n pgw4era5 python=3.9
micromamba activate pgw4era5
pip install -r requirements.txt

# Option B: Using conda
conda create -n pgw4era5 python=3.9
conda activate pgw4era5
pip install -r requirements.txt

# Option C: Using venv
python3 -m venv pgw4era5_env
source pgw4era5_env/bin/activate
pip install -r requirements.txt

# 3. Configure your paths
cp project_config.sh.template project_config.sh
# Edit project_config.sh with your actual paths

# 4. Run the complete pipeline
bash pgw4era5_integration_pipeline.sh
```

### Key Configuration Points

1. **Set PROJECT_ROOT**: In `project_config.sh`, change `/path/to/your/GCMbc2PGW-Impact` to your actual project path
2. **Set MICROMAMBA_ROOT**: Change `/path/to/your/micromamba` to your micromamba installation path
3. **Use raw_delta**: The pipeline automatically uses the pre-calculated delta files from `02_calculate_deltas/deltas_raw/`

### Expected Output

After successful execution, you will find PGW-modified ERA5 files in:
```
03_pgw4era5_integration/output_pgw/
├── 2022092600/cas2022092600.nc  # Hurricane Ian case
└── 2018091300/cas2018091300.nc  # Typhoon Mangkhut case
```

## Project Workflow

The workflow follows these main steps:

1. **Data Preparation**: Download and prepare ERA5 reanalysis data
2. **Delta Calculation**: Process bias-corrected CMIP6 data to generate climate change deltas
3. **PGW Integration**: Apply deltas to ERA5 data using PGW4ERA5 methodology
4. **Validation**: Verify the physical consistency of the modified data

## Project Structure

```
GCMbc2PGW-Impact/
├── 01_data_raw/                 # Raw ERA5 and GCMbc data
├── 02_calculate_deltas/         # Climate delta calculation
│   └── deltas_raw/             # Pre-calculated delta files (Git LFS)
├── 03_pgw4era5_integration/    # PGW4ERA5 processing
│   └── output_pgw/             # Final PGW-modified files
├── 04_model_validation/        # Validation scripts
├── PGW4ERA5/                   # PGW4ERA5 submodule
├── project_config.sh.template  # Configuration template
└── pgw4era5_integration_pipeline.sh  # Main pipeline script
```

## Key Features

- **Automated & Reproducible**: Fully scripted workflow from raw data to model-ready forcing
- **Scientifically Robust**: Utilizes bias-corrected GCM data and a physics-aware PGW toolkit
- **Model-Agnostic Output**: Generates forcing files compatible with WRF, MPAS, CPAS, and other regional models
- **Case-Study Focused**: Designed for high-resolution analysis of specific historical weather events
- **Pre-Calculated Deltas**: Provides complete set of processed climate change delta files via Git LFS

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Citation

If you use this workflow in your research, please cite this repository:

```bibtex
@software{zheng_gcmbc2pgw_2025,
  title={{GCMbc2PGW-Impact: A Reproducible Workflow for Generating PGW Forcing from Bias-Corrected CMIP6 Data}},
  author={Zheng, Yue},
  year={2025},
  url={https://github.com/zhengyue8/GCMbc2PGW-Impact}
}
```
Acknowledgments

This project builds upon the foundational work of the climate science community. We wish to specifically acknowledge the researchers and institutions responsible for the core data and software components used in this workflow.

For the GCMbc Dataset: We extend our gratitude to Dr. Zhongfeng Xu, Dr. Ying Han, Dr. Chi-Yung Tam, Dr. Zong-Liang Yang, and Dr. Congbin Fu from institutions including the Institute of Atmospheric Physics (Chinese Academy of Sciences), The Chinese University of Hong Kong, the University of Texas at Austin, and the University of Nanjing for their significant effort in creating and providing the bias-corrected CMIP6 dataset.

For the PGW4ERA5 Software: We thank Dr. Roman Brogli, Dr. Christoph Heim, Jonas Mensch, Dr. Stefan L. Sørland, and Prof. Dr. Christoph Schär at ETH Zurich for developing and open-sourcing the PGW4ERA5 software package, which forms the core of our physical processing engine.

We also acknowledge the developers of CDO, NCO, and the broader open-source scientific Python ecosystem, whose tools are essential to this pipeline.