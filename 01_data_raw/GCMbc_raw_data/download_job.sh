#!/bin/bash

# ==============================================================================
# Slurm Job Submission Script for Data Download (v3 - With Conda Activation)
#
# JOB NAME:
#   download_gcmbc
#
# DESCRIPTION:
#   This script now correctly initializes the Micromamba environment before
#   running wget. This ensures that the 'wget' command, likely installed
#   within the conda environment, is found in the shell's PATH on the
#   compute node. This is the standard procedure for running conda-based
#   applications in a Slurm job.
#
# ==============================================================================

# --- Slurm Configuration ---

#SBATCH --time=72:00:00
#SBATCH --job-name=download_gcmbc
#SBATCH --partition=knl
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --output=download_log_%j.out
#SBATCH --error=download_log_%j.err

# --- Job Execution ---

echo "========================================================"
echo "Job started on:   $(hostname)"
echo "Job started at:   $(date)"
echo "Job ID:           $SLURM_JOB_ID"
echo "Working directory: $(pwd)"
echo "========================================================"
echo

# --- CRITICAL STEP: Initialize and Activate Conda Environment ---
# First, source the micromamba initialization script to make 'micromamba' command available.
# Then, activate the specific environment where wget is installed.
echo "Initializing Micromamba and activating environment 'myvenv'..."
source /EM/zhengyue/micromamba/etc/profile.d/micromamba.sh
micromamba activate myvenv
echo "Environment activated."
echo "Path to wget is now: $(which wget)"
echo

# The main command to execute.
echo "Starting wget to download files..."
wget --content-disposition \
     -c \
     --wait=30 \
     --random-wait \
     --tries=inf \
     --retry-connrefused \
     --http-keep-alive \
     --timeout=300 \
     --read-timeout=300 \
     --input-file=/EM/zhengyue/pgw/GCMbc_raw_data/urls_to_download_ssp585.txt \
     -P /EM/zhengyue/pgw/GCMbc_raw_data/ssp585

# Capture the exit code of the wget command
WGET_EXIT_CODE=$?

echo
echo "========================================================"
echo "wget command finished with exit code: $WGET_EXIT_CODE"
echo "Job finished at: $(date)"
echo "========================================================"

# Exit the script with the same exit code as wget
exit $WGET_EXIT_CODE