#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace perception_pipeline {

struct Detection {
  int class_id;
  float score;
  float x, y, w, h;  // 正規化座標 (0-1)
};

// 推論後端抽象介面。
// 第一階段實作: TensorRTBackend
// 第二階段實作: OnnxRuntimeCpuBackend, HailoBackend
// 目的: 同一條管線與量測方法可跑在不同硬體上，數據可比。
class InferenceBackend {
 public:
  virtual ~InferenceBackend() = default;

  // 載入模型 (ONNX 路徑)。TensorRT 後端會在此建置/讀取快取的 engine。
  virtual bool load(const std::string& model_path) = 0;

  // 對一幀已前處理的輸入做推論。
  // TODO: 第一階段先定義清楚輸入張量的形狀與記憶體位置 (host/device)。
  virtual std::vector<Detection> infer(const float* input, int width, int height) = 0;

  virtual std::string name() const = 0;
};

}  // namespace perception_pipeline
