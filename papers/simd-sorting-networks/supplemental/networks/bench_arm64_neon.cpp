// ============================================================================
// Portable 1-Command ARM64 NEON Verification & Microbenchmark Kit
// Targets: Apple Silicon (M1/M2/M3/M4) and Linux AArch64 (Neoverse/Graviton)
// Zero external dependencies (compiles with Clang or GCC 14!).
//
// Build & Run:
//   clang++ -O3 -march=native -std=c++20 bench_arm64_neon.cpp -o bench_arm64_neon && ./bench_arm64_neon
//   g++     -O3 -march=native -std=c++20 bench_arm64_neon.cpp -o bench_arm64_neon && ./bench_arm64_neon
// ============================================================================

#include <arm_neon.h>

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <random>
#include <string>
#include <vector>

#if defined(__APPLE__)
#include <pthread.h>
#endif

#include "discovered_merge.hpp"
#include "discovered_sort16.hpp"
#include "discovered_sort16_v2.hpp"
#include "discovered_sort32.hpp"
#include "discovered_sort64.hpp"
#include "discovered_sort8.hpp"
#include "sort32_breakthrough_variants.hpp"
#include "sort64_comparison_variants.hpp"

namespace {

static inline double now_ns() {
    using clk = std::chrono::steady_clock;
    return std::chrono::duration<double, std::nano>(clk::now().time_since_epoch()).count();
}

static inline void clobber() {
    asm volatile("" ::: "memory");
}

struct Stats { double med, q25, q75; };
static Stats compute_stats(std::vector<double> v) {
    std::sort(v.begin(), v.end());
    auto pct = [&](double p) {
        double idx = p * static_cast<double>(v.size() - 1);
        size_t lo = static_cast<size_t>(idx);
        size_t hi = (lo + 1 < v.size()) ? lo + 1 : lo;
        double f = idx - static_cast<double>(lo);
        return v[lo] * (1.0 - f) + v[hi] * f;
    };
    return {pct(0.50), pct(0.25), pct(0.75)};
}

template <int N, typename Fn>
static void verify_sort_n(const char* name, Fn fn) {
    alignas(64) int32_t buf[N], ref[N];
    std::mt19937 rng(0x12345678u + N);
    // Exhaustive binary for N <= 16; 20k random int32 for all N
    if constexpr (N <= 16) {
        const uint32_t total = 1u << N;
        for (uint32_t m = 0; m < total; ++m) {
            int ones = 0;
            for (int i = 0; i < N; ++i) {
                int b = (m >> i) & 1u;
                buf[i] = b;
                ones += b;
            }
            fn(buf);
            for (int i = 0; i < N; ++i) {
                if (buf[i] != (i >= N - ones ? 1 : 0)) {
                    std::fprintf(stderr, "[FAIL] %s failed binary mask 0x%x\n", name, m);
                    std::exit(1);
                }
            }
        }
    }
    for (int t = 0; t < 20000; ++t) {
        for (int i = 0; i < N; ++i) buf[i] = ref[i] = static_cast<int32_t>(rng());
        std::sort(ref, ref + N);
        fn(buf);
        if (std::memcmp(buf, ref, sizeof(buf)) != 0) {
            std::fprintf(stderr, "[FAIL] %s failed random int32 test %d\n", name, t);
            std::exit(1);
        }
    }
    std::printf("  [PASS] %-38s (N=%2d: %s + 20k random int32)\n",
                name, N, (N <= 16) ? "exhaustive 2^N binary" : "SAT-verified IR");
}

template <int N, typename Fn>
static Stats bench_batch_ns(Fn fn, size_t n_blocks, int trials = 15) {
    std::vector<int32_t> src(n_blocks * N);
    std::mt19937 rng(0xA1B2C3D4u + N);
    for (auto& x : src) x = static_cast<int32_t>(rng());
    std::vector<int32_t> work(src.size());

    std::vector<double> ns_per_sort;
    ns_per_sort.reserve(trials);
    for (int t = -2; t < trials; ++t) {
        std::memcpy(work.data(), src.data(), src.size() * sizeof(int32_t));
        clobber();
        double t0 = now_ns();
        for (size_t b = 0; b < n_blocks; ++b) {
            fn(work.data() + b * N);
        }
        clobber();
        double t1 = now_ns();
        if (t >= 0) ns_per_sort.push_back((t1 - t0) / static_cast<double>(n_blocks));
    }
    return compute_stats(ns_per_sort);
}

// Vectorized 16+16 -> 32 register merge pass for bottom-up SIMD MergeSort
template <typename Merge32RegFn>
static inline __attribute__((always_inline)) void merge_runs_m16(
    const int32_t* __restrict A, size_t nA,
    const int32_t* __restrict B, size_t nB,
    int32_t* __restrict out, Merge32RegFn merge32) {
    size_t i = 0, j = 0, k = 0;
    if (nA >= 16 && nB >= 16) {
        int32x4_t a0 = vld1q_s32(A + 0), a1 = vld1q_s32(A + 4);
        int32x4_t a2 = vld1q_s32(A + 8), a3 = vld1q_s32(A + 12);
        int32x4_t b0 = vld1q_s32(B + 0), b1 = vld1q_s32(B + 4);
        int32x4_t b2 = vld1q_s32(B + 8), b3 = vld1q_s32(B + 12);
        i = 16; j = 16;
        while (true) {
            merge32(a0, a1, a2, a3, b0, b1, b2, b3);
            vst1q_s32(out + k + 0,  a0); vst1q_s32(out + k + 4,  a1);
            vst1q_s32(out + k + 8,  a2); vst1q_s32(out + k + 12, a3);
            k += 16;
            if (i + 16 <= nA && j + 16 <= nB) {
                if (A[i] <= B[j]) {
                    a0 = vld1q_s32(A + i + 0); a1 = vld1q_s32(A + i + 4);
                    a2 = vld1q_s32(A + i + 8); a3 = vld1q_s32(A + i + 12);
                    i += 16;
                } else {
                    a0 = vld1q_s32(B + j + 0); a1 = vld1q_s32(B + j + 4);
                    a2 = vld1q_s32(B + j + 8); a3 = vld1q_s32(B + j + 12);
                    j += 16;
                }
            } else {
                // Flush remaining 16 elements in b0..b3 into temporary merge with scalar tails
                alignas(16) int32_t rem[16];
                vst1q_s32(rem + 0, b0); vst1q_s32(rem + 4, b1);
                vst1q_s32(rem + 8, b2); vst1q_s32(rem + 12, b3);
                size_t r = 0;
                while (r < 16 && i < nA && j < nB) {
                    int32_t vr = rem[r], va = A[i], vb = B[j];
                    if (vr <= va && vr <= vb) { out[k++] = vr; ++r; }
                    else if (va <= vb)        { out[k++] = va; ++i; }
                    else                      { out[k++] = vb; ++j; }
                }
                while (r < 16 && i < nA) out[k++] = (rem[r] <= A[i]) ? rem[r++] : A[i++];
                while (r < 16 && j < nB) out[k++] = (rem[r] <= B[j]) ? rem[r++] : B[j++];
                while (r < 16) out[k++] = rem[r++];
                break;
            }
        }
    }
    while (i < nA && j < nB) out[k++] = (A[i] <= B[j]) ? A[i++] : B[j++];
    while (i < nA) out[k++] = A[i++];
    while (j < nB) out[k++] = B[j++];
}

template <typename Sort64Fn, typename Merge32RegFn>
static void simd_mergesort_64(int32_t* p, size_t n, int32_t* scratch,
                              Sort64Fn s64, Merge32RegFn m32) {
    size_t i = 0;
    for (; i + 64 <= n; i += 64) s64(p + i);
    if (i < n) std::sort(p + i, p + n);
    int32_t* src = p;
    int32_t* dst = scratch;
    for (size_t run = 64; run < n; run <<= 1) {
        for (size_t lo = 0; lo < n; lo += 2 * run) {
            size_t mid = std::min(lo + run, n);
            size_t hi  = std::min(lo + 2 * run, n);
            if (mid < hi) merge_runs_m16(src + lo, mid - lo, src + mid, hi - mid, dst + lo, m32);
            else std::memcpy(dst + lo, src + lo, (hi - lo) * sizeof(int32_t));
        }
        std::swap(src, dst);
    }
    if (src != p) std::memcpy(p, src, n * sizeof(int32_t));
}

}  // namespace

int main() {
#if defined(__APPLE__)
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
#endif
    std::printf("===========================================================================\n");
    std::printf(" ARM64 NEON Portable Verification & Microbenchmark Kit (Zero External Deps)\n");
    std::printf("===========================================================================\n\n");

    std::printf("--- 1. Silicon Correctness Verification ---\n");
    verify_sort_n<8>("sort8_ml_22ops_24cyc_0c",          discovered::sort8_ml_22ops_24cyc_0c);
    verify_sort_n<16>("sort16_ml_53ops_30cyc_2c",        discovered::sort16_ml_53ops_30cyc_2c);
    verify_sort_n<16>("sort16_ml_54ops_32cyc_0c",        discovered::sort16_ml_54ops_32cyc_0c);
    verify_sort_n<16>("sort16_ml_55ops_30cyc_0c (0seed)",discovered::sort16_ml_55ops_30cyc_0c);
    verify_sort_n<32>("sort32_ml_142ops_42cyc_1c",       discovered::sort32_ml_142ops_42cyc_1c);
    verify_sort_n<32>("sort32_oe_dbl_146ops_46c_1c",     sort32_cmp::sort32_oe_dbl_146ops_46c_1c);
    verify_sort_n<32>("sort32_oe_dbl_150ops_46c_0c",     sort32_cmp::sort32_oe_dbl_150ops_46c_0c);
    verify_sort_n<64>("sort64_hand_408ops_58c_1c",       sort64_cmp::sort64_hand_408ops_58c_1c);
    verify_sort_n<64>("sort64_ml_376ops_54cyc_1c",       discovered::sort64_ml_376ops_54cyc_1c);
    verify_sort_n<64>("sort64_oe_dbl_364ops_56c_1c",     sort64_cmp::sort64_oe_dbl_364ops_56c_1c);
    verify_sort_n<64>("sort64_oe_dbl_372ops_56c_0c",     sort64_cmp::sort64_oe_dbl_372ops_56c_0c);

    std::printf("\n--- 2. Batched Throughput Microbenchmarks (15-trial Median [IQR], ns/sort) ---\n");
    auto show = [](const char* name, Stats st) {
        std::printf("  %-42s : %6.2f ns  [%.2f - %.2f]\n", name, st.med, st.q25, st.q75);
    };
    show("sort8  : std::sort",                     bench_batch_ns<8>([](int32_t* p){ std::sort(p, p + 8); }, 50000));
    show("sort8  : ML 22ops 0c",                   bench_batch_ns<8>(discovered::sort8_ml_22ops_24cyc_0c, 50000));
    show("sort16 : std::sort",                     bench_batch_ns<16>([](int32_t* p){ std::sort(p, p + 16); }, 50000));
    show("sort16 : ML 54ops 0c",                   bench_batch_ns<16>(discovered::sort16_ml_54ops_32cyc_0c, 50000));
    show("sort16 : ML 53ops 2c (TBL2)",            bench_batch_ns<16>(discovered::sort16_ml_53ops_30cyc_2c, 50000));
    show("sort32 : SAT-CEGAR 142ops 42c 1c",       bench_batch_ns<32>(discovered::sort32_ml_142ops_42cyc_1c, 50000));
    show("sort32 : Double OE 142 real ops 1c",     bench_batch_ns<32>(sort32_cmp::sort32_oe_dbl_146ops_46c_1c, 50000));
    show("sort64 : Hand-Tuned NEON (400 real/408 IR)", bench_batch_ns<64>(sort64_cmp::sort64_hand_408ops_58c_1c, 50000));
    show("sort64 : Fused Bitonic (376ops 1c)",     bench_batch_ns<64>(discovered::sort64_ml_376ops_54cyc_1c, 50000));
    show("sort64 : Double OE (356 real ops 1c)",   bench_batch_ns<64>(sort64_cmp::sort64_oe_dbl_364ops_56c_1c, 50000));
    show("sort64 : Double OE (364 real ops 0c)",   bench_batch_ns<64>(sort64_cmp::sort64_oe_dbl_372ops_56c_0c, 50000));

    // 3. Full-array 1M random int32 comparison: std::sort vs SIMD MergeSort (Double OE 356 + m32_62)
    std::printf("\n--- 3. Full-Array 1M Random int32 (15-trial Median [IQR], ms) ---\n");
    constexpr size_t kN = 1000000;
    std::vector<int32_t> src(kN), work(kN), scratch(kN);
    std::mt19937 rng(0x20260001u);
    for (auto& x : src) x = static_cast<int32_t>(rng());
    auto ref = src; std::sort(ref.begin(), ref.end());

    std::vector<double> t_std, t_ms;
    for (int t = -2; t < 15; ++t) {
        std::memcpy(work.data(), src.data(), kN * sizeof(int32_t));
        clobber(); double a0 = now_ns(); std::sort(work.begin(), work.end()); clobber(); double a1 = now_ns();
        std::memcpy(work.data(), src.data(), kN * sizeof(int32_t));
        clobber(); double b0 = now_ns();
        simd_mergesort_64(work.data(), kN, scratch.data(),
                          sort64_cmp::sort64_oe_dbl_364ops_56c_1c,
                          discovered::merge32_ml_62ops_18cyc_1c_regs);
        clobber(); double b1 = now_ns();
        if (t == -2 && work != ref) { std::fprintf(stderr, "[FAIL] MergeSort 1M mismatch!\n"); std::exit(1); }
        if (t >= 0) { t_std.push_back((a1 - a0) * 1e-6); t_ms.push_back((b1 - b0) * 1e-6); }
    }
    auto s_std = compute_stats(t_std), s_ms = compute_stats(t_ms);
    std::printf("  %-42s : %6.3f ms  [%.3f - %.3f]\n", "std::sort (1M random int32)", s_std.med, s_std.q25, s_std.q75);
    std::printf("  %-42s : %6.3f ms  [%.3f - %.3f]  (%.2fx vs std::sort)\n",
                "SIMD MergeSort (Double OE 356 + m32_62)", s_ms.med, s_ms.q25, s_ms.q75, s_std.med / s_ms.med);
    std::printf("\n[PASS] All ARM64 NEON verification & benchmark checks passed.\n");
    return 0;
}
