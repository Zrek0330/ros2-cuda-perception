// Milestone 0 benchmark: image preprocessing, CPU vs CUDA.
// Task: nearest-neighbour resize 1920x1080 BGR uint8 (HWC) -> 640x640 RGB float32 (CHW, TensorRT layout), normalized to [0,1].
// This is exactly the preprocessing step a YOLO-style pipeline needs before inference.
// Build: nvcc -O3 -std=c++17 cuda_kernels/preprocess_bench.cu -o preprocess_bench
// Run:   ./preprocess_bench [iterations]
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <chrono>
#include <vector>
#include <cuda_runtime.h>

// CUDA 錯誤檢查：若 API 回傳非 cudaSuccess，印出錯誤訊息與檔名行號後強制結束
#define CHECK(x) do { cudaError_t e = (x); if (e != cudaSuccess) { \
  fprintf(stderr, "CUDA error %s at %s:%d\n", cudaGetErrorString(e), __FILE__, __LINE__); exit(1); } } while (0)

constexpr int SRC_W = 1920, SRC_H = 1080, DST_W = 640, DST_H = 640;

void preprocess_cpu(const unsigned char* src, float* dst) {
  for (int y = 0; y < DST_H; ++y) {
    int sy = y * SRC_H / DST_H;
    for (int x = 0; x < DST_W; ++x) {
      int sx = x * SRC_W / DST_W;
      const unsigned char* p = src + (sy * SRC_W + sx) * 3;  // BGR, HWC
      const int plane = DST_W * DST_H;                        // RGB, CHW
      dst[0 * plane + y * DST_W + x] = p[2] / 255.0f;
      dst[1 * plane + y * DST_W + x] = p[1] / 255.0f;
      dst[2 * plane + y * DST_W + x] = p[0] / 255.0f;
    }
  }
}

__global__ void preprocess_kernel(const unsigned char* src, float* dst) {
  int x = blockIdx.x * blockDim.x + threadIdx.x;
  int y = blockIdx.y * blockDim.y + threadIdx.y;
  if (x >= DST_W || y >= DST_H) return;
  int sx = x * SRC_W / DST_W, sy = y * SRC_H / DST_H;
  const unsigned char* p = src + (sy * SRC_W + sx) * 3;  // BGR, HWC
  const int plane = DST_W * DST_H;                        // RGB, CHW
  dst[0 * plane + y * DST_W + x] = p[2] / 255.0f;
  dst[1 * plane + y * DST_W + x] = p[1] / 255.0f;
  dst[2 * plane + y * DST_W + x] = p[0] / 255.0f;
}// BGR(HWC) -> RGB(CHW): p[2]->R(plane 0), p[1]->G(plane 1), p[0]->B(plane 2); c*plane+y*W+x 利於 GPU coalescing


int main(int argc, char** argv) {
  int iters = argc > 1 ? atoi(argv[1]) : 200;
  std::vector<unsigned char> src(SRC_W * SRC_H * 3);
  for (size_t i = 0; i < src.size(); ++i) src[i] = (unsigned char)(i * 37 % 256);
  std::vector<float> out_cpu(DST_W * DST_H * 3), out_gpu(DST_W * DST_H * 3);

  // CPU timing
  preprocess_cpu(src.data(), out_cpu.data());  // warmup
  auto t0 = std::chrono::steady_clock::now();
  for (int i = 0; i < iters; ++i) preprocess_cpu(src.data(), out_cpu.data());
  auto t1 = std::chrono::steady_clock::now();
  double cpu_ms = std::chrono::duration<double, std::milli>(t1 - t0).count() / iters;

  // GPU timing (kernel only, and end-to-end including copies)
  unsigned char* d_src; float* d_dst;
  CHECK(cudaMalloc(&d_src, src.size()));
  CHECK(cudaMalloc(&d_dst, out_gpu.size() * sizeof(float)));
  dim3 block(16, 16), grid((DST_W + 15) / 16, (DST_H + 15) / 16);
  CHECK(cudaMemcpy(d_src, src.data(), src.size(), cudaMemcpyHostToDevice));
  preprocess_kernel<<<grid, block>>>(d_src, d_dst);  // warmup
  CHECK(cudaDeviceSynchronize());

  cudaEvent_t a, b; CHECK(cudaEventCreate(&a)); CHECK(cudaEventCreate(&b));
  CHECK(cudaEventRecord(a));
  for (int i = 0; i < iters; ++i) preprocess_kernel<<<grid, block>>>(d_src, d_dst);
  CHECK(cudaEventRecord(b)); CHECK(cudaEventSynchronize(b));
  float kernel_total_ms; CHECK(cudaEventElapsedTime(&kernel_total_ms, a, b));
  double kernel_ms = kernel_total_ms / iters;

  CHECK(cudaEventRecord(a));
  for (int i = 0; i < iters; ++i) {
    CHECK(cudaMemcpy(d_src, src.data(), src.size(), cudaMemcpyHostToDevice));
    preprocess_kernel<<<grid, block>>>(d_src, d_dst);
    CHECK(cudaMemcpy(out_gpu.data(), d_dst, out_gpu.size() * sizeof(float), cudaMemcpyDeviceToHost));
  }
  CHECK(cudaEventRecord(b)); CHECK(cudaEventSynchronize(b));
  float e2e_total_ms; CHECK(cudaEventElapsedTime(&e2e_total_ms, a, b));
  double e2e_ms = e2e_total_ms / iters;

  double max_diff = 0;
  for (size_t i = 0; i < out_cpu.size(); ++i)
    max_diff = fmax(max_diff, fabs((double)out_cpu[i] - out_gpu[i]));

  printf("stage,ms_per_frame,fps\n");
  printf("cpu_preprocess,%.3f,%.1f\n", cpu_ms, 1000.0 / cpu_ms);
  printf("cuda_kernel_only,%.3f,%.1f\n", kernel_ms, 1000.0 / kernel_ms);
  printf("cuda_end_to_end_with_copies,%.3f,%.1f\n", e2e_ms, 1000.0 / e2e_ms);
  fprintf(stderr, "max_abs_diff_cpu_vs_gpu=%.6f (%s)\n", max_diff, max_diff < 1e-5 ? "PASS" : "FAIL");
  cudaFree(d_src); cudaFree(d_dst);
  return max_diff < 1e-5 ? 0 : 2;
}
