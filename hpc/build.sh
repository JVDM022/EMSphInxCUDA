#!/usr/bin/env bash
# Build EMSphInx with the CUDA backend on an HPC system.
#
# usage: hpc/build.sh [build_dir] [cuda_archs]
#   build_dir : where to build (default: ./build-cuda)
#   cuda_archs: CMAKE_CUDA_ARCHITECTURES (default: "native" if the build node has a GPU,
#               otherwise "70-real;80-real;90" = V100, A100, H100 + PTX for newer cards)
#
# Typical module setup (names differ between sites, adjust as needed):
#   module load cmake/3.24 gcc/11 cuda/12.2 fftw/3.3.10 hdf5/1.12
#
# FFTW / HDF5: if FFTW_ROOT / HDF5_ROOT (or EasyBuild's EBROOTFFTW / EBROOTHDF5) are set the
# system libraries are used, otherwise they are downloaded and built from source.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="${1:-$PWD/build-cuda}"
if [[ $# -ge 2 ]]; then
	ARCHS="$2"
elif command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
	ARCHS="native"
else
	ARCHS="70-real;80-real;90"
fi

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
