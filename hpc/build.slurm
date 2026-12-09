#!/bin/bash
# Update and build EMSphInx on a Kamiak CPU node (building needs no GPU).
#   sbatch ~/EMSphInx/hpc/build.slurm            # build
#   EMSPHINX_PULL=1 sbatch ~/EMSphInx/hpc/build.slurm   # git pull first
#SBATCH --job-name=emsphinx-build
#SBATCH --partition=kamiak
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=01:00:00
#SBATCH --output=emsphinx-build-%j.out
set -euo pipefail

SRC="${EMSPHINX_SRC:-$HOME/EMSphInx}"
module load ${EMSPHINX_MODULES:-gcc/11.5 cuda/12.2.0 hdf5/1.10.2}
if command -v h5cc > /dev/null; then export HDF5_ROOT="$(dirname "$(dirname "$(command -v h5cc)")")"; fi
cd "$SRC"
[[ "${EMSPHINX_PULL:-0}" == 1 ]] && git pull --ff-only
git log --oneline -1
hpc/build.sh "${EMSPHINX_BUILD:-$SRC/build-cuda}"
