# 架構說明

## 資料流

影像 (sensor_msgs/Image)
  -> perception_node 訂閱
  -> CUDA 前處理：letterbox 縮放 + BGR->RGB + normalize，融合為單一 kernel，
     直接寫入推論後端的輸入緩衝，避免 CPU 中途複製
  -> InferenceBackend::infer()
  -> 後處理 (NMS) -> 發布 vision_msgs/Detection2DArray
  -> 同步記錄每階段耗時，定期輸出 p50/p95/p99

## 設計決策

- 為什麼手寫 kernel 而不是用 OpenCV CUDA 模組：學習目標 + 融合多個操作
  減少記憶體往返，這是前處理加速的關鍵。
- 為什麼後端要抽象：同一條管線要能跑桌機 GPU、Jetson 與便宜 NPU，
  量測方法一致，數據才可比。
- 為什麼先用影片檔輸入：WSL2 攝影機 USB 傳遞不穩定，開發期用檔案最穩，
  且 benchmark 可重現。

## 待決策

- ROS 2 發行版與 CUDA/TensorRT 版本組合（待 GPU 型號確認後釘版）
- 模型選擇（YOLO 系列尺寸）與 INT8 校準資料集
