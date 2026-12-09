#!/bin/bash
# Run the regression tests on a Kamiak camas H100 node.
#
#   sbatch ~/EMSphInx/hpc/regress.slurm                  # built-in tests + synthetic scan
#   sbatch ~/EMSphInx/hpc/regress.slurm myscan.nml       # ... plus GPU vs CPU on your own scan (use a small roimask)
#
# Optional: export EMSPHINX_BASELINE=/path/to/original/IndexEBSD to also compare the CPU results against another build.
#SBATCH --job-name=emsphinx-regress
#SBATCH --partition=camas
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=20
#SBATCH --mem=32G
#SBATCH --time=01:00:00
#SBATCH --output=emsphinx-regress-%j.out
set -uo pipefail

SRC="${EMSPHINX_SRC:-$HOME/EMSphInx}"
BUILD="${EMSPHINX_BUILD:-$SRC/build-cuda}"

module load ${EMSPHINX_MODULES:-gcc/11.5 cuda/12.2.0 hdf5/1.10.2} || echo "warning: module load failed, check names with module avail (or set EMSPHINX_MODULES)"
export OMP_NUM_THREADS=1

ARGS=("$BUILD")
[[ -n "${EMSPHINX_BASELINE:-}" ]] && ARGS=(--baseline="$EMSPHINX_BASELINE" "${ARGS[@]}")
[[ $# -gt 0 ]] && ARGS+=(-- "$@")
"$SRC/hpc/regress.sh" "${ARGS[@]}"
