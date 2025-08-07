#!/bin/bash

# ==============================================================================
# Slurm Job Submission Script for Delta Calculation (v1)
#
# JOB NAME:
#   calculate_deltas
#
# DESCRIPTION:
#   This script initializes the Micromamba environment and runs the delta
#   calculation workflow. It processes GCMbc data to generate climate delta
#   files for PGW4ERA5 integration.
#
# ==============================================================================

# --- Slurm Configuration ---

#SBATCH --time=24:00:00
#SBATCH --job-name=calculate_deltas
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --output=calculate_deltas_log_%j.out
#SBATCH --error=calculate_deltas_log_%j.err

# --- Job Execution ---

echo "========================================================"
echo "Delta Calculation Job started on:   $(hostname)"
echo "Job started at:   $(date)"
echo "Job ID:           $SLURM_JOB_ID"
echo "Working directory: $(pwd)"
echo "========================================================"
echo

# --- CRITICAL STEP: Initialize and Activate Conda Environment ---
# First, source the micromamba initialization script to make 'micromamba' command available.
# Then, activate the specific environment where cdo, nco tools are installed.
echo "Initializing Micromamba and activating environment 'myvenv'..."
source "${MICROMAMBA_INIT_SCRIPT}"
micromamba activate myvenv
echo "Environment activated."
echo "Path to cdo is now: $(which cdo)"
echo "Path to nco tools is now: $(which ncatted)"
echo

# Load project configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"

# Check if project_config.sh exists, if not, create from template
if [ ! -f "${PROJECT_ROOT}/project_config.sh" ]; then
    echo "ERROR: project_config.sh not found!"
    echo "Please copy the template and configure your paths:"
    echo "  cp project_config.sh.template project_config.sh"
    echo "  Then edit project_config.sh with your actual paths"
    exit 1
fi

# Source the project configuration
source "${PROJECT_ROOT}/project_config.sh"

# Change to the project directory
cd "${DELTA_CALC_DIR}"

# The main command to execute delta calculation
echo "Starting delta calculation workflow..."
./calculate_deltas.sh

# Capture the exit code of the delta calculation script
DELTA_EXIT_CODE=$?

echo
echo "========================================================"
echo "Delta calculation script finished with exit code: $DELTA_EXIT_CODE"
echo "Job finished at: $(date)"
echo "========================================================"

# Exit the script with the same exit code as the delta calculation
exit $DELTA_EXIT_CODE 