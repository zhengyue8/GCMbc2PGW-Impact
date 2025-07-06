# climate-scenario-replayer-pgw4era5-corrected-cmip6: End-to-End PGW Workflow for Regional Climate Modeling

**Author: Y.[2025]**

## Project Overview

This project constructs and open-sources a complete, end-to-end scientific workflow to generate high-resolution future climate forcing fields for case-study-based regional climate modeling. It addresses a critical challenge in climate science: how to realistically simulate specific historical extreme weather events (e.g., typhoons) under a future climate scenario.

## Core Innovation

Our approach combines three state-of-the-art resources:

1. **Bias-Corrected CMIP6 Dataset (GCMbc)**: Provides scientifically robust, multi-model ensemble climate change signals (Δ) corrected against observations to reduce systematic model biases. All GCMbc data is stored in `01_data_raw/GCMbc_raw_data/`.

2. **ETH Zurich's PGW4ERA5 Software**: A specialized tool implementing the Pseudo-Global Warming (PGW) methodology with physical consistency checks.

3. **Automated Pipeline**: Fully scripted workflow for data preparation, PGW processing, NWP postprocessing, and climate scenario replay of historical extremes.

## What is PGW?

The Pseudo-Global Warming (PGW) method simulates how specific historical weather events would behave in a future, warmer climate. Instead of running full climate simulations (which wouldn't reproduce specific historical events), PGW takes high-resolution, observation-based atmospheric states from historical periods (ERA5 reanalysis) and adds large-scale, mean climate change signals (Δ from GCMs) while maintaining physical consistency.

## Project Workflow

```
[User ERA5 Case Study Data] + [GCMbc Raw Data in 01_data_raw/GCMbc_raw_data/]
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

## Project Phases

| Phase | Name | Goal | Status |
|-------|------|------|--------|
| Phase 1 | Data Acquisition | Download GCMbc raw data (in 01_data_raw/GCMbc_raw_data/) | ✅ COMPLETED |
| Phase 2 | Δ Signal Calculation | Process raw GCMbc data into 8 standard input files for PGW4ERA5 | 🔄 CURRENT |
| Phase 3 | PGW Forcing Generation | Use PGW4ERA5 pipeline to modify user-provided ERA5 data | 📋 PLANNED |
| Phase 4 | Model Integration & Analysis | Provide guidance and tools for regional model integration | 📋 PLANNED |

## Directory Structure

```
climate-scenario-replayer-pgw4era5-corrected-cmip6/
├── 01_data_raw/                # All raw input data
│   └── GCMbc_raw_data/         # Bias-corrected CMIP6 data (GCMbc)
├── 02_calculate_deltas/        # Scripts and outputs for delta calculation
│   ├── calculate_deltas.sh     # Main script for Phase 2
│   └── README.md              # Phase 2 specific documentation
├── 03_pgw4era5_integration/    # Integration with PGW4ERA5 toolkit
│   ├── run_pgw4era5.sh         # Driver script for PGW4ERA5
│   ├── config/                 # PGW4ERA5 configuration files
│   └── README.md              # Phase 3 specific documentation
├── 04_model_integration/       # Tools/guides for WRF/MPAS/CPAS integration
│   └── README.md              # Phase 4 specific documentation
├── data/                       # Final processed data (e.g., delta files)
│   └── README.md              # Data description and usage
├── scripts/                    # Utility scripts (if needed)
├── docs/                       # Documentation, technical specs, usage guides
│   ├── pgw_workflow_diagram.txt    # Main workflow diagram description
│   ├── delta_calculation_flow.txt  # Δ signal calculation process description
│   ├── technical_specification.md  # Detailed technical specification
│   └── user_guide.md              # User guide for the complete workflow
└── README.md                   # This file
```

## Key Features

- **Automated Δ Signal Calculation**: Processes GCMbc data (in 01_data_raw/GCMbc_raw_data/) to generate standardized climate change signals
- **PGW4ERA5 Integration**: Leverages mature PGW4ERA5 toolkit for physical consistency
- **Regional Model Ready**: Outputs compatible with WRF, MPAS, CPAS, and other regional models
- **Case-Study Focused**: Designed for specific historical extreme weather event analysis
- **Open Source**: Complete workflow will be publicly available for the climate science community

## Technical Requirements

- **Core Tool**: cdo (Climate Data Operators)
- **Scripting**: bash
- **Data Format**: NetCDF
- **PGW4ERA5**: ETH Zurich's PGW4ERA5 software package

## Getting Started

Detailed user guides and technical specifications are available in the `docs/` directory.

## License

[To be determined]

## Citation

[To be added when published] 