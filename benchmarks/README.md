# Benchmarks

量測原則：
- 每個數字都要能重現：記錄 GPU 型號、驅動、CUDA/TensorRT 版本、輸入尺寸、精度
- 報告 p50/p95/p99，不只報平均（平均會藏掉掉幀）
- 分開量 kernel 本身時間與含資料傳輸的總時間，瓶頸常常在傳輸

## 項目

1. `cuda_kernels/preprocess_bench.cu` — CPU vs GPU 前處理對照（Milestone 1）
2. 端到端管線延遲拆解（Milestone 5）
3. 跨硬體對照：桌機 GPU / Jetson / NPU（第二階段）

結果 CSV 放 `results/`，用 `scripts/csv_to_markdown.py` 轉成 README 表格。
