// CUDA 前處理 kernel (骨架，Milestone 3 實作)
//
// 學習對照: PMPP 記憶體階層與 coalescing 章節。
// 實作步驟建議:
//   1. 先寫 naive 版 (每 thread 算一個輸出像素)，量測
//   2. 檢查 memory coalescing 與 occupancy，用 Nsight Compute profiling
//   3. 視需要加 shared memory tiling，再量測比較

#include "preprocess.h"

// TODO: __global__ void preprocess_kernel(...)

bool preprocess_cuda(const uint8_t* /*src*/, int /*src_w*/, int /*src_h*/,
                     float* /*dst*/, int /*dst_w*/, int /*dst_h*/,
                     void* /*stream*/) {
  // TODO Milestone 3
  return false;
}
