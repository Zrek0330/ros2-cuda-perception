#pragma once

#include <cstdint>

// CUDA 前處理介面 (骨架，Milestone 3 實作)
//
// 把 letterbox 縮放 + BGR->RGB + normalize 融合為單一 kernel，
// 直接寫入推論後端的輸入緩衝，避免多次記憶體往返。
//
// src:      device 上的 BGR 影像 (HWC, uint8)
// dst:      device 上的推論輸入 (CHW, float, 已 normalize)
// 回傳 false 表示參數錯誤。
bool preprocess_cuda(const uint8_t* src, int src_w, int src_h,
                     float* dst, int dst_w, int dst_h,
                     void* stream);
