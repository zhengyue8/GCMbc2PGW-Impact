# Installation Guide for GCMbc2PGW-Impact

This guide provides detailed instructions for setting up the project and its dependencies on a typical Linux-based High-Performance Computing (HPC) cluster.

## Prerequisites

Before you begin, please ensure you have the following available on your system:

1. **A Bash Shell**: The workflow scripts are written in Bash.
2. **Git & Git LFS**: For cloning the repository and handling large data files.
   ```bash
   # Check your versions
   git --version
   git lfs --version
   ```
3. **Micromamba or Conda**: We strongly recommend **Micromamba** for its speed and efficiency, but Conda will also work. This will be used to manage all software dependencies.

## Installation Steps

The entire installation process is handled through a single Conda environment file.

### Step 1: Clone the Repository

First, clone this repository to your chosen directory on the cluster. It is crucial to use the `--recurse-submodules` flag to also clone the `PGW4ERA5` toolkit.

```bash
git clone --recurse-submodules https://github.com/zhengyue8/GCMbc2PGW-Impact.git
cd GCMbc2PGW-Impact
```

### Step 2: Create and Activate the Conda Environment

This project provides an environment.yml file that specifies all required software, including Python, CDO, NCO, and all necessary Python libraries.

Create the environment using Micromamba (recommended) or Conda. This command will create a new environment named gcmbc_pgw and install everything automatically.

```bash
# Using Micromamba (faster)
micromamba env create -f environment.yml

# --- OR ---

# Using Conda (slower)
# conda env create -f environment.yml
```

Activate the new environment. You must do this every time you start a new terminal session to work on the project.

```bash
micromamba activate gcmbc_pgw
```

Your terminal prompt should now be prefixed with (gcmbc_pgw).

### Step 3: Download Pre-calculated Delta Files

This repository uses Git LFS to manage the large delta files. After cloning, you need to pull the actual data from the LFS storage.

```bash
# This command downloads the delta files stored in 02_calculate_deltas/deltas_raw/
git lfs pull
```

### Step 4: Configure Project Paths

Before running the main pipeline, you must tell the scripts where your data and project are located.

Copy the configuration template:

```bash
cp project_config.sh.template project_config.sh
```

Edit the configuration file:
Open project_config.sh with a text editor (like vim or nano) and change the placeholder paths to the correct absolute paths for your system.

## Verification

After completing the steps above, you can verify that the environment is set up correctly.

Ensure the environment is active. Your prompt should show (gcmbc_pgw).

Check the core tools:

```bash
# Check the CDO version
cdo --version

# Check the NCO version
ncks --version

# Check the Python version
python --version
```

These commands should run without a "command not found" error.

You are now ready to run the workflow! Please see the QUICKSTART.md guide for instructions on executing the main pipeline.

## Troubleshooting

If you encounter issues, please refer to the TROUBLESHOOTING.md guide or open an issue on our GitHub page. 