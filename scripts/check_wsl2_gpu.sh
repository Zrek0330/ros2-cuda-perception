#!/usr/bin/env bash
# Run inside WSL2 Ubuntu. Verifies the three things Milestone 0 depends on.
set -u
echo "== 1. GPU visible in WSL2? =="
nvidia-smi || echo "FAIL: install/update the Windows NVIDIA driver (WSL2 uses the Windows driver, do NOT install a Linux driver inside WSL2)."
echo
echo "== 2. Docker can pass the GPU into a container? =="
docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi \
  || echo "FAIL: enable Docker Desktop WSL2 integration for this distro, then retry."
echo
echo "== 3. CUDA compiler available? (only needed for the native benchmark) =="
nvcc --version || echo "No nvcc: either install the CUDA toolkit in WSL2, or build in Docker (see README)."
