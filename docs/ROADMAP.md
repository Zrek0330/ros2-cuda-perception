# 路線圖：兩階段計畫

## 第一階段（寒假，約 40-60 小時）：管線核心

目標：能跑、能量測的感知管線。學習主線是 ROS 2 與 CUDA 本身。

- [ ] Milestone 0：WSL2 + Docker 看得到 GPU（scripts/check_wsl2_gpu.sh）
- [ ] Milestone 1：CPU vs GPU 前處理 benchmark，拿到第一組數字
- [ ] Milestone 2：ROS 2 node 讀影像 topic、OpenCV 前處理、量基準延遲
- [ ] Milestone 3：前處理換成自寫 CUDA kernel（融合縮放/色彩/normalize）
- [ ] Milestone 4：TensorRT 推論整合（YOLO，FP16）
- [ ] Milestone 5：延遲拆解報告 + README 完成，公開 v0.1

完成標準：1080p 輸入端到端延遲有 p50/p95 數據，CPU vs GPU 對照表完成。

## 第二階段（學期中，再加約 30-50 小時）：部署與量測工具

目標：別人 clone 下來 10 分鐘內跑起來，並自動產出效能報告。

- [ ] Docker 一鍵部署 + engine 自動建置/快取（依 GPU 架構與 TensorRT 版本）
- [ ] doctor 環境診斷腳本（中文錯誤訊息與修法）
- [ ] 可靠性：topic 停更警告、超時丟幀、GPU 不可用時 CPU 降級
- [ ] 跨硬體後端：ONNX Runtime CPU、Hailo NPU，產出延遲/功耗/成本對照
- [ ] 找 3-5 位使用者試用，依回饋改進 → v1.0

## 架構接口（第一階段就要留好，避免第二階段重寫）

1. 推論後端抽成 InferenceBackend 介面，TensorRT 只是其中一個實作
2. 延遲量測是管線的一部分（每幀記錄），不是事後外加的腳本
3. 所有設定走參數檔（config/perception.yaml），不寫死在程式裡
