# Cloud Silicon Verification & Benchmark Kits (x86-64 AVX-512 & NVIDIA CUDA)

Self-contained, 1-command reproducibility kits to verify and benchmark our discovered sorting & merging networks on real x86-64 AVX-512 CPUs and NVIDIA GPUs.

---

## 1. x86-64 AVX-512 Kit (`bench_cloud_avx512.cpp`)

**Supported Hardware:** Intel Ice Lake (`c6i`/`m6i`), Sapphire Rapids (`c7i`/`m7i`), Emerald Rapids, Granite Rapids, AMD Zen 4 (`c7a`/`m7a`), AMD Zen 5.

### 1-Command Build & Run
```bash
# With GCC (11+) or Clang (14+):
clang++ -O3 -std=c++20 -march=native -mavx512f -mavx512vl bench_cloud_avx512.cpp -o bench_cloud_avx512 && ./bench_cloud_avx512

# Or with GCC:
g++ -O3 -std=c++20 -march=native -mavx512f -mavx512vl bench_cloud_avx512.cpp -o bench_cloud_avx512 && ./bench_cloud_avx512
```

### What It Verifies & Measures
1. **Formal 0--1 Principle Verification (On-Silicon):** Exhaustively verifies **all 65,536 binary inputs** ($2^{16}$, proving all $16!$ permutations) + **1,000,000 random & adversarial `int32_t` arrays** for every `sort16` kernel, and **all 81 sorted-half binary inputs** + **200,000 `int32_t` pairs** for every `merge16` kernel.
2. **Microbenchmarks (median of 15 trials):**
   - `SerLat (ns)`: Dependent serial single-vector latency chain.
   - `Tput4x (ns)`: 4-way independent ZMM throughput (highlights our 9-stage network's **-10.0% GCC vector compute/shuffle reduction** [27 vs. 30 ops] and **-7.3% Clang vector op reduction**).
   - `Batch100k (ns)`: Batched in-memory sorting of 100,000 x 16 `int32_t` blocks (1.6M elements), where the compiler hoists all 4 `vpermd` index vectors outside the loop.
3. **Kernels Compared:** `std::sort`, Intel `x86-simd-sort`/Bramas 10-stage Bitonic, Zero-Const 10-stage Bitonic, Batcher 10-stage Odd-Even Mergesort, **Ours (9-stage depth-optimal `sort16_avx512_discovered_lat`)**, plus `merge16` (`std::inplace_merge`, Odd-Even, Bitonic).

### Disassembly Audit Command
```bash
objdump -d --disassemble=sort16_avx512_discovered_lat_batch bench_cloud_avx512
```

---

## 2. NVIDIA CUDA GPU Warp Kit (`bench_cloud_cuda.cu`)

**Supported Hardware:** NVIDIA Volta (V100, `sm_70`), Ampere (A100 `sm_80`, RTX 3090 `sm_86`), Ada Lovelace (L4 / RTX 4090 `sm_89`), Hopper (H100 / H200 `sm_90`), Blackwell (`sm_100`).

### 1-Command Build & Run
```bash
# Auto-detect local GPU architecture (CUDA 11.5+):
nvcc -O3 -std=c++17 -arch=native bench_cloud_cuda.cu -o bench_cloud_cuda && ./bench_cloud_cuda

# Explicit architecture examples:
nvcc -O3 -std=c++17 -arch=sm_80 bench_cloud_cuda.cu -o bench_cloud_cuda && ./bench_cloud_cuda  # A100
nvcc -O3 -std=c++17 -arch=sm_90 bench_cloud_cuda.cu -o bench_cloud_cuda && ./bench_cloud_cuda  # H100/H200
```

### What It Verifies & Measures
1. **On-GPU Formal Verification:**
   - Exhaustively checks **all 65,536 binary inputs** directly on the GPU for all 3 `sort16` warp kernels.
   - Checks **1,048,576 random & adversarial `int32_t` warps** (verifying both XOR multiset checksum and monotonic sortedness) for all 4 `sort32` warp kernels. (Formal $2^{32}$ `UNSAT` proof is separately provided by `../verify_networks.py` via CaDiCaL 1.9.5 in `< 10 ms`.)
2. **CUDA Event Benchmarks (median of 15 trials):**
   - `WarpLat (ns)`: Single-warp chained register-only latency (`100,000` chained sorts) -- directly exposes the `-1` `SHFL.SYNC` barrier savings of **9-step `sort16`** vs. 10-step Bitonic and **14-step `sort32`** vs. 15-step Bitonic/Odd-Even.
   - `Tput (Gsorts/s)`: Full-GPU saturated throughput (`262,144` warps x `256` chained sorts = `67.1M` warp sorts across all SMs).
3. **SASS Disassembly Audit Command:**
```bash
cuobjdump --dump-sass bench_cloud_cuda | grep -A 80 "bench_warp_kernel"
```
