#!/bin/bash

# ==============================================================================
# Slurm Job Submission Script for Data Download Part 4 (v3 - With Conda Activation)
#
# JOB NAME:
#   download_gcmbc_part4
#
# DESCRIPTION:
#   This script downloads the fourth part of GCMbc data files.
#
# ==============================================================================

# --- Slurm Configuration ---

#SBATCH --time=72:00:00
#SBATCH --job-name=download_gcmbc_part4
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --output=download_part4_log_%j.out
#SBATCH --error=download_part4_log_%j.err

# --- Job Execution ---

echo "========================================================"
echo "Job started on:   $(hostname)"
echo "Job started at:   $(date)"
echo "Job ID:           $SLURM_JOB_ID"
echo "Working directory: $(pwd)"
echo "========================================================"
echo

# Load project configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$(dirname "$(dirname "${SCRIPT_DIR}")")")"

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

# --- CRITICAL STEP: Initialize and Activate Conda Environment ---
echo "Initializing Micromamba and activating environment 'myvenv'..."
source "${MICROMAMBA_INIT_SCRIPT}"
micromamba activate myvenv
echo "Environment activated."
echo "Path to wget is now: $(which wget)"
echo

# The main command to execute.
echo "Starting wget to download files (Part 4)..."
wget --content-disposition \
     -c \
     --wait=30 \
     --random-wait \
     --tries=inf \
     --retry-connrefused \
     --http-keep-alive \
     --timeout=300 \
     --read-timeout=300 \
     --input-file="${GCMBC_DOWNLOAD_PART_AD}" \
     -P "${GCMBC_SSP585_DIR}"

# Capture the exit code of the wget command
WGET_EXIT_CODE=$?

echo
echo "========================================================"
echo "wget command finished with exit code: $WGET_EXIT_CODE"
echo "Job finished at: $(date)"
echo "========================================================"

# Exit the script with the same exit code as wget
exit $WGET_EXIT_CODE