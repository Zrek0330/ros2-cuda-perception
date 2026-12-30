# ros2-cuda-perception

ROS 2 + CUDA 即時視覺感知管線：手寫 CUDA 前處理 kernel + TensorRT 推論，
內建延遲量測，讓感知管線**可部署、可量測、可移植**。

> 狀態：第一階段開發中（寒假）— 管線核心與 benchmark
> 第二階段規劃：部署工具、環境診斷、跨硬體後端

## 為什麼做這個

機器人感知管線裡，CPU 影像前處理與 CPU/GPU 資料複製常常比模型推論本身還慢，
造成掉幀與高延遲。本專案把前處理搬進自寫的 CUDA kernel（縮放 + 色彩轉換 +
normalize 融合為單一 kernel），推論走 TensorRT，並把每一幀的延遲拆解量測出來，
用數據回答「瓶頸在哪、加速了多少」。

## 架構

```
影像輸入 (影片檔 / 攝影機)
  -> ROS 2 perception_node
       -> CUDA 前處理 kernel (letterbox + BGR->RGB + normalize)
       -> 推論後端介面 InferenceBackend
            |- TensorRT (桌機 GPU / Jetson)   [第一階段]
            |- ONNX Runtime CPU (降級模式)    [第二階段]
            |- Hailo NPU                      [第二階段]
       -> 發布偵測結果 + 延遲統計 (p50/p95/p99)
```

## 快速開始

前置需求：NVIDIA GPU、Windows + WSL2 (Ubuntu) 或 Linux、Docker。

```bash
# 1. 檢查環境 (WSL2 與 Docker 是否看得到 GPU)
bash scripts/check_wsl2_gpu.sh

# 2. 跑第一個 benchmark: CPU vs GPU 前處理對照
#    (輸出為 CHW 佈局，與 TensorRT 輸入一致)
nvcc -O3 -o /tmp/preprocess_bench cuda_kernels/preprocess_bench.cu && /tmp/preprocess_bench
```

## Benchmark 結果

任務：1920×1080 BGR → 640×640 RGB float32（最近鄰縮放 + 色彩轉換 + normalize，CHW 佈局），500 次迭代平均，CPU/GPU 輸出一致性檢查 PASS（最大絕對差 0）。

| 項目 | 時間 | FPS |
| --- | --- | --- |
| CPU 前處理 | 1.19 ms | 837 |
| CUDA kernel（僅運算） | 0.011–0.016 ms | 61,000–92,000 |
| CUDA 端到端（含 CPU↔GPU 來回拷貝） | 1.16 ms | 860 |

量測環境：RTX 4060 Laptop GPU (8GB) / 驅動 610.59 / CUDA 12.9（Docker）/ WSL2 Ubuntu 24.04

發現：kernel 本身比 CPU 快約 75–108 倍，但資料拷貝開銷約 1.16 ms（有效頻寬約 9.6 GB/s），
端到端只與 CPU 打平。資料搬移才是瓶頸，後續以 pinned memory 與
「前處理結果留在 GPU、直接餵推論」優化，避免把結果拷回 CPU。

## 兩階段路線圖

- **第一階段（寒假）**：ROS 2 node、CUDA kernel、TensorRT 推論、延遲 benchmark → v0.1
- **第二階段（學期中）**：一鍵部署、環境診斷、可靠性機制、跨硬體後端 → v1.0

詳見 [docs/ROADMAP.md](docs/ROADMAP.md)。

## 授權

MIT
