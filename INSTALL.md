# Installation Guide

This guide provides detailed instructions for installing and setting up the Climate Scenario Replayer project.

## Prerequisites

### System Requirements

- **Operating System**: Linux (Ubuntu 18.04+, CentOS 7+, or similar)
- **Memory**: Minimum 8GB RAM (16GB+ recommended for large datasets)
- **Storage**: At least 50GB free space (more for large climate datasets)
- **Network**: Stable internet connection for downloading data and dependencies

### Required Software

1. **Git** (version 2.20+)
2. **Git LFS** (version 2.10+)
3. **Python** (version 3.8+)
4. **CDO** (Climate Data Operators, version 1.9+)
5. **Bash** (version 4.0+)

## Quick Installation

### Option 1: Automated Installation (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/climate-scenario-replayer.git
cd climate-scenario-replayer

# Run the automated installation script
./install.sh
```

### Option 2: Manual Installation

Follow the step-by-step instructions below if you prefer manual installation or encounter issues with the automated script.

## Step-by-Step Manual Installation

### Step 1: Install System Dependencies

#### Ubuntu/Debian
```bash
sudo apt update
sudo apt install -y git git-lfs python3 python3-pip python3-venv \
    build-essential libnetcdf-dev libhdf5-dev libgdal-dev \
    libproj-dev libgeos-dev libcurl4-openssl-dev
```

#### CentOS/RHEL/Rocky Linux
```bash
sudo yum update -y
sudo yum groupinstall -y "Development Tools"
sudo yum install -y git python3 python3-pip python3-devel \
    netcdf-devel hdf5-devel gdal-devel proj-devel geos-devel \
    curl-devel openssl-devel

# Install Git LFS
curl -s https://packagecloud.io/install/repositories/github/git-lfs/script.rpm.sh | sudo bash
sudo yum install git-lfs
```

### Step 2: Install CDO (Climate Data Operators)

#### Option A: Package Manager (Recommended)
```bash
# Ubuntu/Debian
sudo apt install -y cdo

# CentOS/RHEL (EPEL repository required)
sudo yum install -y epel-release
sudo yum install -y cdo
```

#### Option B: Source Compilation
```bash
# Download and compile CDO from source
wget https://code.mpimet.mpg.de/attachments/download/26461/cdo-2.0.5.tar.gz
tar -xzf cdo-2.0.5.tar.gz
cd cdo-2.0.5
./configure --prefix=/usr/local
make -j$(nproc)
sudo make install
```

### Step 3: Clone the Repository

```bash
# Clone the repository
git clone https://github.com/yourusername/climate-scenario-replayer.git
cd climate-scenario-replayer

# Initialize Git LFS
git lfs install
git lfs pull
```

### Step 4: Set Up Python Environment

```bash
# Create a virtual environment
python3 -m venv pgw4era5_env

# Activate the environment
source pgw4era5_env/bin/activate

# Upgrade pip
pip install --upgrade pip

# Install Python dependencies
pip install -r requirements.txt
```

### Step 5: Install PGW4ERA5 Submodule

```bash
# Initialize and update submodules
git submodule init
git submodule update

# Set up PGW4ERA5
cd PGW4ERA5
pip install -e .
cd ..
```

### Step 6: Configure Environment

```bash
# Copy configuration template
cp config_pgw.sh.example config_pgw.sh

# Edit configuration (see Configuration section below)
nano config_pgw.sh
```

### Step 7: Verify Installation

```bash
# Test CDO installation
cdo --version

# Test Python environment
python -c "import xarray; import netCDF4; print('Python dependencies OK')"

# Test PGW4ERA5
python -c "import PGW4ERA5; print('PGW4ERA5 OK')"

# Run installation test
./test_installation.sh
```

## Configuration

### Environment Variables

Create or edit your shell profile (`.bashrc`, `.zshrc`, etc.):

```bash
# Add to your shell profile
export PGW4ERA5_ROOT="/path/to/climate-scenario-replayer"
export PYTHONPATH="${PGW4ERA5_ROOT}/PGW4ERA5:${PYTHONPATH}"
export PATH="${PGW4ERA5_ROOT}/scripts:${PATH}"
```

### Configuration File

Edit `config_pgw.sh` to set your specific paths and parameters:

```bash
# Example configuration
PROJECT_ROOT="/path/to/climate-scenario-replayer"
WORK_DIR="${PROJECT_ROOT}/03_pgw4era5_integration/work"
REGRIDDED_DIR="${WORK_DIR}/regridded_deltas"
OUTPUT_DIR="${PROJECT_ROOT}/03_pgw4era5_integration/output_pgw"
```

## Troubleshooting

### Common Issues

#### 1. CDO Not Found
```bash
# Check if CDO is installed
which cdo

# If not found, install via package manager or compile from source
sudo apt install cdo  # Ubuntu/Debian
```

#### 2. Python Import Errors
```bash
# Ensure virtual environment is activated
source pgw4era5_env/bin/activate

# Reinstall dependencies
pip install -r requirements.txt --force-reinstall
```

#### 3. Git LFS Issues
```bash
# Reinitialize Git LFS
git lfs uninstall
git lfs install

# Pull LFS files
git lfs pull
```

#### 4. Permission Issues
```bash
# Fix file permissions
chmod +x *.sh
chmod +x scripts/*.sh
```

### Getting Help

If you encounter issues not covered here:

1. Check the [Troubleshooting Guide](TROUBLESHOOTING.md)
2. Search [GitHub Issues](https://github.com/yourusername/climate-scenario-replayer/issues)
3. Create a new issue with detailed error information

## Verification

After installation, verify everything works:

```bash
# Run the verification script
./verify_installation.sh

# Expected output:
# CDO installation verified
# Python environment verified
# PGW4ERA5 toolkit verified
# Configuration files verified
# All tests passed
```

## Next Steps

After successful installation:

1. Read the [Quick Start Guide](QUICKSTART.md)
2. Review the [User Guide](docs/user_guide.md)
3. Try running the example workflow
4. Join our [Discussions](https://github.com/yourusername/climate-scenario-replayer/discussions)

## Support

For installation support:

- **Documentation**: Check this guide and [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
- **Issues**: [GitHub Issues](https://github.com/yourusername/climate-scenario-replayer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/climate-scenario-replayer/discussions)

---

**Note**: This installation guide is maintained for the latest release. For older versions, please check the [releases page](https://github.com/yourusername/climate-scenario-replayer/releases). 