// ============================================================================
// Portable 1-Command Cloud Silicon Verification & Benchmark Kit: NVIDIA CUDA
// Targets: NVIDIA Volta (SM_70), Ampere (SM_80/86), Ada (SM_89), Hopper (SM_90)
//
// Build & Run (NVIDIA GPU with CUDA Toolkit):
//   nvcc -O3 -std=c++17 -arch=native bench_cloud_cuda.cu -o bench_cloud_cuda && ./bench_cloud_cuda
//   # Or explicit arch, e.g. A100 (-arch=sm_80), H100/H200 (-arch=sm_90), L4/4090 (-arch=sm_89):
//   nvcc -O3 -std=c++17 -arch=sm_80 bench_cloud_cuda.cu -o bench_cloud_cuda && ./bench_cloud_cuda
// ============================================================================

#include <cuda_runtime.h>

#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <vector>

#include "generated_gpu_warp_sort.cuh"

// ---- Additional Warp Merge Kernels (0 shared memory, 100% pure __shfl_xor_sync!) ----
__device__ __forceinline__ int32_t warp_merge16_bitonic_4step(int32_t val, int sublane) {
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val, 15, 16); val = ((0x0000FF00u >> sublane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  4, 16); val = ((0x0000F0F0u >> sublane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  2, 16); val = ((0x0000CCCCu >> sublane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  1, 16); val = ((0x0000AAAAu >> sublane) & 1u) ? max(val, o) : min(val, o); }
    return val;
}

__device__ __forceinline__ int32_t warp_merge32_bitonic_5step(int32_t val, int lane) {
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val, 31); val = ((0xFFFF0000u >> lane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  8); val = ((0xFF00FF00u >> lane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  4); val = ((0xF0F0F0F0u >> lane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  2); val = ((0xCCCCCCCCu >> lane) & 1u) ? max(val, o) : min(val, o); }
    { int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val,  1); val = ((0xAAAAAAAAu >> lane) & 1u) ? max(val, o) : min(val, o); }
    return val;
}

// ---- Reference CUDA Odd-Even Warp sort32 (15 steps, 191 comps) ----
__device__ __forceinline__ int32_t warp_sort32_oddeven_15step(int32_t val, int lane) {
    // 5-stage 16-sort + 5-stage merge using Batcher Odd-Even network
    auto step_xor = [&](int c, uint32_t hm) {
        int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val, c);
        val = ((hm >> lane) & 1u) ? max(val, o) : min(val, o);
    };
    auto step_part = [&](int c, uint32_t am, uint32_t hm) {
        int32_t o = __shfl_xor_sync(0xFFFFFFFFu, val, c);
        if ((am >> lane) & 1u) val = ((hm >> lane) & 1u) ? max(val, o) : min(val, o);
    };
    auto step_stride = [&](int stride, uint32_t am, uint32_t hm) {
        int hi = (hm >> lane) & 1u;
        int act = (am >> lane) & 1u;
        int partner = act ? (hi ? lane - stride : lane + stride) : lane;
        int32_t o = __shfl_sync(0xFFFFFFFFu, val, partner);
        val = hi ? max(val, o) : min(val, o);
    };
    step_xor(1, 0xAAAAAAAAu);
    step_xor(2, 0xCCCCCCCCu);
    step_part(3, 0x66666666u, 0x44444444u);
    step_xor(4, 0xF0F0F0F0u);
    step_part(6, 0x3C3C3C3Cu, 0x30303030u);
    step_stride(1, 0x7E7E7E7Eu, 0x54545454u);
    step_xor(8, 0xFF00FF00u);
    step_part(12, 0x0FF00FF0u, 0x0F000F00u);
    step_stride(2, 0x3FFC3FFCu, 0x33303330u);
    step_stride(1, 0x7FFE7FFEu, 0x55545554u);
    step_xor(16, 0xFFFF0000u);
    step_part(24, 0x00FFFF00u, 0x00FF0000u);
    step_stride(4, 0x0FFFFFF0u, 0x0F0F0F00u);
    step_stride(2, 0x3FFFFFFCu, 0x33333330u);
    step_stride(1, 0x7FFFFFFEu, 0x55555554u);
    return val;
}

#define CUDA_CHECK(call)                                                                  \
    do {                                                                                  \
        cudaError_t err = (call);                                                         \
        if (err != cudaSuccess) {                                                         \
            std::fprintf(stderr, "CUDA error %s:%d: %s\n", __FILE__, __LINE__,            \
                         cudaGetErrorString(err));                                        \
            std::exit(1);                                                                 \
        }                                                                                 \
    } while (0)

// ---- 1. GPU Exhaustive 65,536-Input 0-1 Verification Kernel for sort16 (2x16 sub-warps per warp) ----
template <int Mode>
__global__ void verify_sort16_01_kernel(int* err_count) {
    int subwarp_id = (blockIdx.x * blockDim.x + threadIdx.x) >> 4;
    int sublane = threadIdx.x & 15;
    if (subwarp_id >= 65536) return;

    uint32_t x = static_cast<uint32_t>(subwarp_id);
    int32_t val = static_cast<int32_t>((x >> sublane) & 1u);
    if constexpr (Mode == 0) val = warp_sort16_bitonic_10step(val, sublane);
    if constexpr (Mode == 1) val = warp_sort16_discovered_9step_fast(val, sublane);
    if constexpr (Mode == 2) val = warp_sort16_discovered_9step_mincomp(val, sublane);

    int ones = __popc(x);
    int expected = (sublane >= 16 - ones) ? 1 : 0;
    if (val != expected) atomicAdd(err_count, 1);
}

// ---- 2. GPU Randomized 1M-Warp int32 Verification Kernel for sort32 ----
template <int Mode>
__global__ void verify_sort32_rand_kernel(int n_warps, int* err_count) {
    int warp_id = (blockIdx.x * blockDim.x + threadIdx.x) >> 5;
    int lane = threadIdx.x & 31;
    if (warp_id >= n_warps) return;

    // Deterministic per-warp/lane hash (SplitMix32)
    uint32_t z = static_cast<uint32_t>(warp_id) * 0x9E3779B9u + static_cast<uint32_t>(lane) * 0x85EBCA6Bu + 12345u;
    z = (z ^ (z >> 16)) * 0x85EBCA6Bu;
    z = (z ^ (z >> 13)) * 0xC2B2AE35u;
    int32_t val = static_cast<int32_t>(z ^ (z >> 16));
    if (warp_id == 0) val = 32 - lane;
    else if (warp_id == 1) val = (lane & 1) ? INT32_MIN : INT32_MAX;

    // XOR checksum invariant + sortedness check across warp!
    uint32_t xor_in = static_cast<uint32_t>(val);
    for (int s = 16; s >= 1; s >>= 1) xor_in ^= __shfl_xor_sync(0xFFFFFFFFu, xor_in, s);

    if constexpr (Mode == 0) val = warp_sort32_bitonic_15step(val, lane);
    if constexpr (Mode == 1) val = warp_sort32_oddeven_15step(val, lane);
    if constexpr (Mode == 2) val = warp_sort32_discovered_14step_fast(val, lane);
    if constexpr (Mode == 3) val = warp_sort32_discovered_14step_mincomp(val, lane);

    uint32_t xor_out = static_cast<uint32_t>(val);
    for (int s = 16; s >= 1; s >>= 1) xor_out ^= __shfl_xor_sync(0xFFFFFFFFu, xor_out, s);

    int32_t next_val = __shfl_down_sync(0xFFFFFFFFu, val, 1);
    bool bad = (xor_in != xor_out) || (lane < 31 && val > next_val);
    if (bad) atomicAdd(err_count, 1);
}

// ---- 3. GPU Chained Register-Only Warp Benchmark Kernel (Latency & Throughput) ----
template <int Kind, int Iters>
__global__ void bench_warp_kernel(int32_t* out, int n_warps) {
    int warp_id = (blockIdx.x * blockDim.x + threadIdx.x) >> 5;
    int lane = threadIdx.x & 31;
    if (warp_id >= n_warps) return;

    int32_t mix = static_cast<int32_t>((warp_id * 1664525u + lane * 1013904223u) ^ 0x5A5A5A5Au);
    int32_t val = mix;
    int sublane = lane & 15;

    #pragma unroll 1
    for (int i = 0; i < Iters; ++i) {
        val ^= mix;
        if constexpr (Kind == 0) { val = warp_sort16_bitonic_10step(val, sublane); }
        if constexpr (Kind == 1) { val = warp_sort16_discovered_9step_fast(val, sublane); }
        if constexpr (Kind == 2) { val = warp_sort16_discovered_9step_mincomp(val, sublane); }
        if constexpr (Kind == 3) { val = warp_sort32_bitonic_15step(val, lane); }
        if constexpr (Kind == 4) { val = warp_sort32_oddeven_15step(val, lane); }
        if constexpr (Kind == 5) { val = warp_sort32_discovered_14step_fast(val, lane); }
        if constexpr (Kind == 6) { val = warp_sort32_discovered_14step_mincomp(val, lane); }
        if constexpr (Kind == 7) { val = warp_merge16_bitonic_4step(val, sublane); }
        if constexpr (Kind == 8) { val = warp_merge32_bitonic_5step(val, lane); }
    }
    // Order-sensitive full-warp anti-DCE checksum (not permutation-invariant) so ALL 32 lanes remain strictly live!
    uint32_t acc = static_cast<uint32_t>(val) * (static_cast<uint32_t>(lane) + 1u);
    for (int s = 16; s >= 1; s >>= 1) acc ^= __shfl_xor_sync(0xFFFFFFFFu, acc, s);
    if (lane == 0) out[warp_id] = static_cast<int32_t>(acc);
}

struct BenchStats { float med, q25, q75; };

template <int Kind, int Iters>
BenchStats bench_stats_ms(int32_t* d_out, int n_warps, int threads_per_block = 256, int trials = 15) {
    int warps_per_block = threads_per_block / 32;
    int grid = (n_warps + warps_per_block - 1) / warps_per_block;

    cudaEvent_t ev0, ev1;
    CUDA_CHECK(cudaEventCreate(&ev0));
    CUDA_CHECK(cudaEventCreate(&ev1));
    // Warmup
    bench_warp_kernel<Kind, Iters><<<grid, threads_per_block>>>(d_out, n_warps);
    CUDA_CHECK(cudaDeviceSynchronize());

    std::vector<float> ms_list;
    ms_list.reserve(trials);
    for (int t = 0; t < trials; ++t) {
        CUDA_CHECK(cudaEventRecord(ev0));
        bench_warp_kernel<Kind, Iters><<<grid, threads_per_block>>>(d_out, n_warps);
        CUDA_CHECK(cudaEventRecord(ev1));
        CUDA_CHECK(cudaEventSynchronize(ev1));
        float ms = 0.0f;
        CUDA_CHECK(cudaEventElapsedTime(&ms, ev0, ev1));
        ms_list.push_back(ms);
    }
    CUDA_CHECK(cudaEventDestroy(ev0));
    CUDA_CHECK(cudaEventDestroy(ev1));
    std::sort(ms_list.begin(), ms_list.end());
    return {ms_list[trials / 2], ms_list[trials / 4], ms_list[(3 * trials) / 4]};
}

int main() {
    cudaDeviceProp prop{};
    CUDA_CHECK(cudaGetDeviceProperties(&prop, 0));
    std::cout << "============================================================================\n";
    std::cout << " NVIDIA CUDA Warp Sort Cloud Silicon Verification & Benchmark Kit\n";
    std::cout << " GPU: " << prop.name << " (SM " << prop.major << "." << prop.minor
              << ", " << prop.multiProcessorCount << " SMs)\n";
    std::cout << "============================================================================\n\n";

    int* d_err = nullptr;
    CUDA_CHECK(cudaMalloc(&d_err, sizeof(int)));

    // 1. Verify all sort16 kernels exhaustively on GPU (65,536 binary inputs)
    std::cout << "--- 1. GPU Device-Side Exhaustive 0-1 & 1M-Warp int32 Verification ---\n";
    auto run_v16 = [&](const char* name, auto launch_fn) {
        CUDA_CHECK(cudaMemset(d_err, 0, sizeof(int)));
        launch_fn();
        CUDA_CHECK(cudaDeviceSynchronize());
        int h_err = -1;
        CUDA_CHECK(cudaMemcpy(&h_err, d_err, sizeof(int), cudaMemcpyDeviceToHost));
        if (h_err != 0) { std::cerr << "[FAIL] " << name << " errs=" << h_err << "\n"; std::exit(1); }
        std::cout << "  [PASS] " << std::setw(40) << std::left << name << std::right << " | 65,536/65,536 binary (0-1)\n";
    };
    run_v16("warp_sort16_bitonic_10step",           [&]() { verify_sort16_01_kernel<0><<<4096, 256>>>(d_err); });
    run_v16("warp_sort16_discovered_9step_fast",    [&]() { verify_sort16_01_kernel<1><<<4096, 256>>>(d_err); });
    run_v16("warp_sort16_discovered_9step_mincomp", [&]() { verify_sort16_01_kernel<2><<<4096, 256>>>(d_err); });

    constexpr int kVerifyWarps32 = 1048576;
    auto run_v32 = [&](const char* name, auto launch_fn) {
        CUDA_CHECK(cudaMemset(d_err, 0, sizeof(int)));
        launch_fn();
        CUDA_CHECK(cudaDeviceSynchronize());
        int h_err = -1;
        CUDA_CHECK(cudaMemcpy(&h_err, d_err, sizeof(int), cudaMemcpyDeviceToHost));
        if (h_err != 0) { std::cerr << "[FAIL] " << name << " errs=" << h_err << "\n"; std::exit(1); }
        std::cout << "  [PASS] " << std::setw(40) << std::left << name << std::right << " | 1,048,576/1,048,576 random int32 warps\n";
    };
    run_v32("warp_sort32_bitonic_15step",           [&]() { verify_sort32_rand_kernel<0><<<131072, 256>>>(kVerifyWarps32, d_err); });
    run_v32("warp_sort32_oddeven_15step",           [&]() { verify_sort32_rand_kernel<1><<<131072, 256>>>(kVerifyWarps32, d_err); });
    run_v32("warp_sort32_discovered_14step_fast",   [&]() { verify_sort32_rand_kernel<2><<<131072, 256>>>(kVerifyWarps32, d_err); });
    run_v32("warp_sort32_discovered_14step_mincomp",[&]() { verify_sort32_rand_kernel<3><<<131072, 256>>>(kVerifyWarps32, d_err); });

    // 2. Benchmark: (A) Single-Warp Chained Latency (1 warp, 100k chained sorts)
    //               (B) Saturated Full-GPU Throughput (262,144 warps x 256 chained sorts = 67.1M sorts)
    constexpr int kLatIters = 100000;
    constexpr int kTputWarps = 262144;
    constexpr int kTputIters = 256;
    int32_t* d_out = nullptr;
    CUDA_CHECK(cudaMalloc(&d_out, kTputWarps * sizeof(int32_t)));

    std::cout << "\n--- 2. GPU Warp Latency & Saturated Throughput (15-trial Median [Q25-Q75], 2x16 sub-warps for N=16) ---\n";
    std::cout << std::left << std::setw(42) << "Kernel"
              << std::right << std::setw(24) << "WarpLat(ns) [IQR]"
              << std::setw(26) << "Tput(Gsorts/s) [IQR]" << "\n";
    std::cout << std::string(92, '-') << "\n";

    auto report = [&](const char* name, BenchStats lat, BenchStats tput, int sorts_per_warp) {
        auto to_ns = [&](float ms) { return (static_cast<double>(ms) * 1e6) / kLatIters; };
        auto to_gs = [&](float ms) { return (static_cast<double>(sorts_per_warp) * kTputWarps * kTputIters) / (static_cast<double>(ms) * 1e6); };
        char lat_buf[64], tput_buf[64];
        std::snprintf(lat_buf, sizeof(lat_buf), "%.2f [%.2f-%.2f]", to_ns(lat.med), to_ns(lat.q25), to_ns(lat.q75));
        std::snprintf(tput_buf, sizeof(tput_buf), "%.2f [%.2f-%.2f]", to_gs(tput.med), to_gs(tput.q75), to_gs(tput.q25));
        std::cout << std::left << std::setw(42) << name << std::right
                  << std::setw(24) << lat_buf << std::setw(26) << tput_buf << "\n";
    };

    report("sort16: Bitonic (10st, 10 XOR, 2x16/w)",   bench_stats_ms<0, kLatIters>(d_out, 1, 32), bench_stats_ms<0, kTputIters>(d_out, kTputWarps), 2);
    report("sort16: OURS 9-step Fast (5 XOR, 65c)",    bench_stats_ms<1, kLatIters>(d_out, 1, 32), bench_stats_ms<1, kTputIters>(d_out, kTputWarps), 2);
    report("sort16: OURS 9-step MinComp (61c)",        bench_stats_ms<2, kLatIters>(d_out, 1, 32), bench_stats_ms<2, kTputIters>(d_out, kTputWarps), 2);
    report("sort32: Bitonic (15st, 15 XOR, 240c)",     bench_stats_ms<3, kLatIters>(d_out, 1, 32), bench_stats_ms<3, kTputIters>(d_out, kTputWarps), 1);
    report("sort32: Odd-Even (15st, 191c)",            bench_stats_ms<4, kLatIters>(d_out, 1, 32), bench_stats_ms<4, kTputIters>(d_out, kTputWarps), 1);
    report("sort32: OURS 14-step Fast (10 XOR, 210c)", bench_stats_ms<5, kLatIters>(d_out, 1, 32), bench_stats_ms<5, kTputIters>(d_out, kTputWarps), 1);
    report("sort32: OURS 14-step MinComp (187c)",      bench_stats_ms<6, kLatIters>(d_out, 1, 32), bench_stats_ms<6, kTputIters>(d_out, kTputWarps), 1);
    report("merge16: Bitonic (4st, 4 XOR, 2x16/w)",    bench_stats_ms<7, kLatIters>(d_out, 1, 32), bench_stats_ms<7, kTputIters>(d_out, kTputWarps), 2);
    report("merge32: Bitonic (5st, 5 XOR)",            bench_stats_ms<8, kLatIters>(d_out, 1, 32), bench_stats_ms<8, kTputIters>(d_out, kTputWarps), 1);

    CUDA_CHECK(cudaFree(d_out));
    CUDA_CHECK(cudaFree(d_err));
    std::cout << "\nDone.\n";
    return 0;
}
