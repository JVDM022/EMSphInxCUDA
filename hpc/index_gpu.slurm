#!/bin/bash
# Index one EBSD scan on a single node with one or more GPUs.
#
# submit: sbatch hpc/index_gpu.slurm path/to/scan.nml
#
# Adjust partition / account / gres names for your site. CPU threads do the image processing and
# spherical harmonic transforms that feed the GPUs; ~8-16 CPU cores per GPU keeps the GPU busy.
#SBATCH --job-name=emsphinx
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:2
#SBATCH --cpus-per-task=32
#SBATCH --mem=64G
#SBATCH --time=02:00:00
##SBATCH --partition=gpu
##SBATCH --account=myproject
#SBATCH --output=emsphinx-%j.out
set -euo pipefail

NML="${1:?usage: sbatch index_gpu.slurm scan.nml}"
EXE="${EMSPHINX_EXE:-$HOME/EMSphInx/build-cuda/IndexEBSD}"

# module load cuda/12.2 fftw/3.3.10 hdf5/1.12   # same modules as used for the build

export OMP_NUM_THREADS=1   # EMSphInx uses its own thread pool

echo "node: $(hostname), GPUs: ${CUDA_VISIBLE_DEVICES:-none}, CPUs: ${SLURM_CPUS_PER_TASK}"
nvidia-smi -L || true

# --gpu uses every GPU Slurm assigned (CUDA_VISIBLE_DEVICES); --threads sets the CPU worker count
srun --cpu-bind=cores "$EXE" --gpu --threads="${SLURM_CPUS_PER_TASK}" "$NML"
