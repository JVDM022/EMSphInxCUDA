#!/usr/bin/env bash
# Build EMSphInx with the CUDA backend on an HPC system.
#
# usage: hpc/build.sh [build_dir] [cuda_archs]
#   build_dir : where to build (default: ./build-cuda)
#   cuda_archs: CMAKE_CUDA_ARCHITECTURES (default: "90" = H100, as on the Kamiak camas partition;
#               use e.g. "80" for A100 or "70" for V100)
#
# Typical module setup (names differ between sites, adjust as needed):
#   module load cmake gcc cuda fftw hdf5
# On Kamiak build on a camas node:
#   srun --partition=camas --gres=gpu:1 --cpus-per-task=20 --time=01:00:00 --pty bash
#
# FFTW / HDF5: if FFTW_ROOT / HDF5_ROOT (or EasyBuild's EBROOTFFTW / EBROOTHDF5) are set the
# system libraries are used, otherwise they are downloaded and built from source.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="${1:-$PWD/build-cuda}"
ARCHS="${2:-90}"

[[ -z "${FFTW_ROOT:-}" && -n "${EBROOTFFTW:-}" ]] && export FFTW_ROOT="$EBROOTFFTW"
[[ -z "${HDF5_ROOT:-}" && -n "${EBROOTHDF5:-}" ]] && export HDF5_ROOT="$EBROOTHDF5"

DEPS=()
if [[ -n "${FFTW_ROOT:-}" ]]; then DEPS+=(-DEMSPHINX_BUILD_FFTW=OFF); else echo "FFTW_ROOT not set: FFTW will be built from source"; fi
if [[ -n "${HDF5_ROOT:-}" ]]; then DEPS+=(-DEMSPHINX_BUILD_HDF5=OFF); else echo "HDF5_ROOT not set: HDF5 will be built from source"; fi

cmake -S "$SRC" -B "$BUILD" \
	-DCMAKE_BUILD_TYPE=Release \
	-DEMSPHINX_BUILD_CUDA=ON \
	-DCMAKE_CUDA_ARCHITECTURES="$ARCHS" \
	-DEMSPHINX_BUILD_TESTS=ON \
	"${DEPS[@]}"

cmake --build "$BUILD" -j "${SLURM_CPUS_PER_TASK:-$(nproc)}" --target IndexEBSD TestGpuMath TestGpuBatch TestGpuXCorr

echo
echo "built: $BUILD/IndexEBSD"
echo "validate on a GPU node with: $BUILD/test/TestGpuXCorr 53 256"
