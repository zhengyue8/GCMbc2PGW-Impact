#!/bin/bash
# Climate Scenario Replayer - Automated Installation Script
# Author: Y.[2025]
# Description: Automated installation script for the Climate Scenario Replayer project
# Usage: ./install.sh

set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_error "This script should not be run as root"
        exit 1
    fi
}

# Detect operating system
detect_os() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    else
        log_error "Cannot detect operating system"
        exit 1
    fi
    log_info "Detected OS: $OS $VER"
}

# Check system requirements
check_requirements() {
    log_info "Checking system requirements..."
    
    # Check disk space (need at least 10GB)
    DISK_SPACE=$(df . | awk 'NR==2 {print $4}')
    if [[ $DISK_SPACE -lt 10485760 ]]; then
        log_error "Insufficient disk space. Need at least 10GB free."
        exit 1
    fi
    
    # Check memory (need at least 4GB)
    MEMORY=$(free -m | awk 'NR==2{printf "%.0f", $2}')
    if [[ $MEMORY -lt 4096 ]]; then
        log_warning "Low memory detected. At least 4GB recommended."
    fi
    
    log_success "System requirements check passed"
}

# Install system dependencies
install_system_deps() {
    log_info "Installing system dependencies..."
    
    case $OS in
        *"Ubuntu"*|*"Debian"*)
            sudo apt update
            sudo apt install -y git git-lfs python3 python3-pip python3-venv \
                build-essential libnetcdf-dev libhdf5-dev libgdal-dev \
                libproj-dev libgeos-dev libcurl4-openssl-dev cdo
            ;;
        *"CentOS"*|*"Red Hat"*|*"Rocky"*)
            sudo yum update -y
            sudo yum groupinstall -y "Development Tools"
            sudo yum install -y git python3 python3-pip python3-devel \
                netcdf-devel hdf5-devel gdal-devel proj-devel geos-devel \
                curl-devel openssl-devel epel-release cdo
            ;;
        *)
            log_error "Unsupported operating system: $OS"
            exit 1
            ;;
    esac
    
    log_success "System dependencies installed"
}

# Setup Python environment
setup_python_env() {
    log_info "Setting up Python environment..."
    
    # Create virtual environment
    if [[ ! -d "pgw4era5_env" ]]; then
        python3 -m venv pgw4era5_env
        log_success "Virtual environment created"
    else
        log_info "Virtual environment already exists"
    fi
    
    # Activate virtual environment
    source pgw4era5_env/bin/activate
    
    # Upgrade pip
    pip install --upgrade pip
    
    # Install Python dependencies
    if [[ -f "requirements.txt" ]]; then
        pip install -r requirements.txt
        log_success "Python dependencies installed"
    else
        log_warning "requirements.txt not found, installing basic dependencies"
        pip install numpy scipy pandas xarray netCDF4 matplotlib
    fi
}

# Setup Git LFS
setup_git_lfs() {
    log_info "Setting up Git LFS..."
    
    # Initialize Git LFS
    git lfs install
    
    # Pull LFS files
    git lfs pull
    
    log_success "Git LFS setup completed"
}

# Setup PGW4ERA5 submodule
setup_pgw4era5() {
    log_info "Setting up PGW4ERA5 submodule..."
    
    # Initialize and update submodules
    git submodule init
    git submodule update
    
    # Install PGW4ERA5
    cd PGW4ERA5
    source ../pgw4era5_env/bin/activate
    pip install -e .
    cd ..
    
    log_success "PGW4ERA5 setup completed"
}

# Create configuration files
setup_config() {
    log_info "Setting up configuration files..."
    
    # Create config directory if it doesn't exist
    mkdir -p 03_pgw4era5_integration
    
    # Copy configuration template if it exists
    if [[ -f "03_pgw4era5_integration/config_pgw.sh.example" ]]; then
        if [[ ! -f "03_pgw4era5_integration/config_pgw.sh" ]]; then
            cp 03_pgw4era5_integration/config_pgw.sh.example 03_pgw4era5_integration/config_pgw.sh
            log_success "Configuration file created from template"
        else
            log_info "Configuration file already exists"
        fi
    else
        log_warning "Configuration template not found"
    fi
}

# Set file permissions
set_permissions() {
    log_info "Setting file permissions..."
    
    # Make scripts executable
    chmod +x *.sh
    chmod +x 03_pgw4era5_integration/*.sh
    chmod +x 02_calculate_deltas/*.sh
    chmod +x 01_data_raw/ERA5_model_level/*.sh
    
    log_success "File permissions set"
}

# Create test script
create_test_script() {
    log_info "Creating test script..."
    
    cat > test_installation.sh << 'EOF'
#!/bin/bash
# Test script for Climate Scenario Replayer installation

set -euo pipefail

echo "=== Testing Installation ==="

# Test CDO
echo "Testing CDO..."
if command -v cdo &> /dev/null; then
    echo "✓ CDO found: $(cdo --version | head -n1)"
else
    echo "✗ CDO not found"
    exit 1
fi

# Test Python
echo "Testing Python..."
if command -v python3 &> /dev/null; then
    echo "✓ Python found: $(python3 --version)"
else
    echo "✗ Python3 not found"
    exit 1
fi

# Test virtual environment
echo "Testing virtual environment..."
if [[ -d "pgw4era5_env" ]]; then
    echo "✓ Virtual environment exists"
else
    echo "✗ Virtual environment not found"
    exit 1
fi

# Test Python packages
echo "Testing Python packages..."
source pgw4era5_env/bin/activate
python3 -c "import xarray, netCDF4, numpy; print('✓ Core packages OK')"

# Test Git LFS
echo "Testing Git LFS..."
if command -v git-lfs &> /dev/null; then
    echo "✓ Git LFS found: $(git-lfs version | head -n1)"
else
    echo "✗ Git LFS not found"
    exit 1
fi

# Test PGW4ERA5
echo "Testing PGW4ERA5..."
python3 -c "import PGW4ERA5; print('✓ PGW4ERA5 OK')"

echo "=== All tests passed ==="
EOF

    chmod +x test_installation.sh
    log_success "Test script created"
}

# Main installation function
main() {
    echo "=========================================="
    echo "Climate Scenario Replayer Installation"
    echo "=========================================="
    
    check_root
    detect_os
    check_requirements
    install_system_deps
    setup_python_env
    setup_git_lfs
    setup_pgw4era5
    setup_config
    set_permissions
    create_test_script
    
    echo ""
    echo "=========================================="
    log_success "Installation completed successfully!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "1. Activate the virtual environment:"
    echo "   source pgw4era5_env/bin/activate"
    echo ""
    echo "2. Test the installation:"
    echo "   ./test_installation.sh"
    echo ""
    echo "3. Configure your environment:"
    echo "   nano 03_pgw4era5_integration/config_pgw.sh"
    echo ""
    echo "4. Run the pipeline:"
    echo "   bash pgw4era5_integration_pipeline.sh"
    echo ""
    echo "For more information, see:"
    echo "- README.md"
    echo "- INSTALL.md"
    echo "- QUICKSTART.md"
    echo ""
}

# Run main function
main "$@" 