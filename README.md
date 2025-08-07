# Climate Scenario Replayer: PGW4ERA5 with CMIP6 Bias Correction

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)](https://www.python.org/)
[![CDO](https://img.shields.io/badge/CDO-Required-green.svg)](https://code.mpimet.mpg.de/projects/cdo)
[![Git LFS](https://img.shields.io/badge/Git%20LFS-Enabled-orange.svg)](https://git-lfs.github.com/)

**Author: [Yue Zheng](https://github.com/zhengyue8)**

A complete, end-to-end scientific workflow for generating high-resolution future climate forcing fields for case-study-based regional climate modeling using Pseudo-Global Warming (PGW) methodology.

## Project Overview

This project addresses a critical challenge in climate science: how to realistically simulate specific historical extreme weather events (e.g., typhoons) under future climate scenarios.

Our approach combines three state-of-the-art resources:

1. **Bias-Corrected CMIP6 Dataset (GCMbc)**: Provides scientifically robust, multi-model ensemble climate change signals (Δ) corrected against observations
2. **ETH Zurich's PGW4ERA5 Software**: Specialized tool implementing PGW methodology with physical consistency checks
3. **Automated Pipeline**: Fully scripted workflow for data preparation, PGW processing, and climate scenario replay

## Quick Start

```bash
# Clone the repository
git clone https://github.com/zhengyue8/climate-scenario-replayer.git
cd climate-scenario-replayer

# Install dependencies
./install.sh

# Run the complete pipeline
bash pgw4era5_integration_pipeline.sh
```

For detailed installation and usage instructions, see [INSTALL.md](INSTALL.md) and [QUICKSTART.md](QUICKSTART.md).

## What is PGW?

The Pseudo-Global Warming (PGW) method simulates how specific historical weather events would behave in a future, warmer climate. Instead of running full climate simulations (which wouldn't reproduce specific historical events), PGW:

- Takes high-resolution, observation-based atmospheric states from historical periods (ERA5 reanalysis)
- Adds large-scale, mean climate change signals (Δ from GCMs) 
- Maintains physical consistency throughout the process

## Project Workflow

```
[User ERA5 Case Study Data] + [GCMbc Raw Data]
           ↓
    [Our Preprocessing Module]
    ├── Δ Signal Calculation (Phase 2)
    └── Data Format Standardization
           ↓
    [PGW4ERA5 Toolkit] ← Core Physical Processing Engine
    ├── Atmospheric State Modification
    ├── Physical Consistency Checks
    └── Surface Pressure Field Adjustment
           ↓
    [PGW-Modified ERA5 Data]
           ↓
    [Regional Model Ready Files]
    (WRF/MPAS/CPAS compatible)
```

## Project Structure

```
climate-scenario-replayer/
├── 01_data_raw/                # Raw input data
│   └── GCMbc_raw_data/            # Bias-corrected CMIP6 data
├── 02_calculate_deltas/        # Delta calculation scripts
│   ├── calculate_deltas.sh        # Main Phase 2 script
│   └── deltas_raw/               # Delta files (Git LFS)
├── 03_pgw4era5_integration/    # PGW4ERA5 integration
│   ├── config_pgw.sh             # Configuration
│   └── work/                     # Working directory
├── 04_model_validation/        # Validation and analysis
├── PGW4ERA5/                  # ETH Zurich's PGW4ERA5 toolkit
├── pgw4era5_integration_pipeline.sh  # Main pipeline script
├── install.sh                 # Installation script
└── README.md                  # This file
```

## Technical Requirements

- **CDO (Climate Data Operators)**: Required for data processing
- **Python 3.8+**: For PGW4ERA5 toolkit
- **Bash**: For automation scripts
- **Git LFS**: For large data files
- **NetCDF**: Data format support

## Project Phases

| Phase | Name | Goal | Status |
|-------|------|------|--------|
| 1 | Data Acquisition | Download GCMbc raw data | COMPLETED |
| 2 | Δ Signal Calculation | Process GCMbc data into standard inputs | COMPLETED |
| 3 | PGW Forcing Generation | Modify ERA5 data with PGW4ERA5 | COMPLETED |
| 4 | Model Integration & Analysis | Regional model integration tools | IN PROGRESS |

## Key Features

- **Automated Δ Signal Calculation**: Processes GCMbc data to generate standardized climate change signals
- **PGW4ERA5 Integration**: Leverages mature PGW4ERA5 toolkit for physical consistency
- **Regional Model Ready**: Outputs compatible with WRF, MPAS, CPAS, and other regional models
- **Case-Study Focused**: Designed for specific historical extreme weather event analysis
- **Open Source**: Complete workflow publicly available for the climate science community
- **Git LFS Support**: Efficient handling of large climate data files

## Documentation

- **[INSTALL.md](INSTALL.md)**: Detailed installation instructions
- **[QUICKSTART.md](QUICKSTART.md)**: Quick start guide
- **[CONTRIBUTING.md](CONTRIBUTING.md)**: How to contribute
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)**: Common issues and solutions
- **[CODEBASE_INDEX.md](CODEBASE_INDEX.md)**: Detailed codebase overview

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details on how to submit issues, feature requests, and pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Citation

If you use this software in your research, please cite:

```bibtex
@software{climate_scenario_replayer_2025,
  title={Climate Scenario Replayer: PGW4ERA5 with CMIP6 Bias Correction},
  author={Zheng, Yue},
  year={2025},
  url={https://github.com/zhengyue8/climate-scenario-replayer}
}
```

## Acknowledgments

- **ETH Zurich**: For the PGW4ERA5 software package
- **CMIP6 Community**: For the climate model data
- **CDO Team**: For the Climate Data Operators
- **Climate Science Community**: For ongoing support and feedback

## Support

- **Issues**: [GitHub Issues](https://github.com/zhengyue8/climate-scenario-replayer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/zhengyue8/climate-scenario-replayer/discussions)
- **Email**: [yue.zheng@outlook.com](mailto:yue.zheng@outlook.com)

---

**Note**: This project is actively maintained. For the latest updates, please check our [releases page](https://github.com/zhengyue8/climate-scenario-replayer/releases). 