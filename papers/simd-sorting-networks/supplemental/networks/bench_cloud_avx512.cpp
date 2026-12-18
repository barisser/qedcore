// ============================================================================
// Portable 1-Command Cloud Silicon Verification & Benchmark Kit: x86-64 AVX-512
// Targets: Intel Ice Lake / Sapphire Rapids / Emerald Rapids, AMD Zen 4 / Zen 5
//
// Build & Run (Linux x86-64 with AVX-512):
//   g++     -O3 -std=c++20 -march=native -mavx512f -mavx512vl bench_cloud_avx512.cpp -o bench_cloud_avx512 && ./bench_cloud_avx512
//   clang++ -O3 -std=c++20 -march=native -mavx512f -mavx512vl bench_cloud_avx512.cpp -o bench_cloud_avx512 && ./bench_cloud_avx512
// ============================================================================

#include <immintrin.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <random>
#include <string>
#include <vector>

#include "generated_avx512_sort16.hpp"
#include "generated_avx512_merge16.hpp"

namespace {

template <int Imm>
static inline __m512i oe_pshufd(__m512i x, __mmask16 hm) {
    __m512i p = _mm512_shuffle_epi32(x, static_cast<_MM_PERM_ENUM>(Imm));
    return _mm512_mask_max_epi32(_mm512_min_epi32(x, p), hm, x, p);
}
template <int Imm>
static inline __m512i oe_shuf4(__m512i x, __mmask16 hm) {
    __m512i p = _mm512_shuffle_i32x4(x, x, Imm);
    return _mm512_mask_max_epi32(_mm512_min_epi32(x, p), hm, x, p);
}
template <int Imm>
static inline __m512i oe_permq(__m512i x, __mmask16 hm) {
    __m512i p = _mm512_permutex_epi64(x, Imm);
    return _mm512_mask_max_epi32(_mm512_min_epi32(x, p), hm, x, p);
}
static inline __m512i oe_permd(__m512i x, __m512i idx, __mmask16 hm) {
    __m512i p = _mm512_permutexvar_epi32(idx, x);
    return _mm512_mask_max_epi32(_mm512_min_epi32(x, p), hm, x, p);
}

// Additional reference baseline: Batcher Odd-Even Mergesort sort16 (10 stages, 63 comps)
__attribute__((noinline))
__m512i sort16_avx512_oddeven(__m512i v) {
    v = oe_pshufd<0xB1>(v, 0xAAAAu);
    v = oe_pshufd<0x4E>(v, 0xCCCCu);
    v = oe_pshufd<0xD8>(v, 0x4444u);
    v = oe_shuf4<0xB1>(v, 0xF0F0u);
    v = oe_permq<0xD8>(v, 0x3030u);
    v = oe_permd(v, _mm512_setr_epi32(0,2,1,4,3,6,5,7,8,10,9,12,11,14,13,15), 0x5454u);
    v = oe_shuf4<0x4E>(v, 0xFF00u);
    v = oe_shuf4<0xD8>(v, 0x0F00u);
    v = oe_permd(v, _mm512_setr_epi32(0,1,4,5,2,3,8,9,6,7,12,13,10,11,14,15), 0x3330u);
    v = oe_permd(v, _mm512_setr_epi32(0,2,1,4,3,6,5,8,7,10,9,12,11,14,13,15), 0x5554u);
    return v;
}

__attribute__((noinline))
void sort16_avx512_oddeven_batch(int32_t* __restrict data, size_t n_blocks) {
    for (size_t b = 0; b < n_blocks; ++b) {
        __m512i v = _mm512_loadu_si512(data + b * 16);
        v = sort16_avx512_oddeven(v);
        _mm512_storeu_si512(data + b * 16, v);
    }
}

__attribute__((noinline))
void sort16_std_sort_batch(int32_t* __restrict data, size_t n_blocks) {
    for (size_t b = 0; b < n_blocks; ++b) {
        std::sort(data + b * 16, data + b * 16 + 16);
    }
}

__attribute__((noinline))
void merge16_std_batch(int32_t* __restrict data, size_t n_blocks) {
    for (size_t b = 0; b < n_blocks; ++b) {
        std::inplace_merge(data + b * 16, data + b * 16 + 8, data + b * 16 + 16);
    }
}

using Sort16Fn = __m512i (*)(__m512i);
using BatchFn  = void (*)(int32_t*, size_t);

// ---- 1. Exact 0-1 Principle (65,536 binary) + 1,000,000 int32 Verification ----
void verify_sort16_kernel(const char* name, Sort16Fn fn) {
    alignas(64) int32_t buf[16];
    // All 65,536 binary inputs (Knuth 0-1 Principle -> proves all 16! permutations!)
    for (uint32_t x = 0; x < 65536u; ++x) {
        for (int i = 0; i < 16; ++i) buf[i] = static_cast<int32_t>((x >> i) & 1u);
        __m512i out = fn(_mm512_load_si512(buf));
        _mm512_store_si512(buf, out);
        int ones = __builtin_popcount(x);
        for (int i = 0; i < 16; ++i) {
            int exp = (i >= 16 - ones) ? 1 : 0;
            if (buf[i] != exp) {
                std::cerr << "[FAIL] " << name << " failed 0-1 input 0x" << std::hex << x << "\n";
                std::exit(1);
            }
        }
    }
    // 1,000,000 random + adversarial int32 inputs
    std::mt19937_64 rng(20261217ULL);
    std::array<int32_t, 16> ref{};
    for (int t = 0; t < 1000000; ++t) {
        for (int i = 0; i < 16; ++i) {
            if (t == 0) buf[i] = 16 - i;
            else if (t == 1) buf[i] = (i & 1) ? INT32_MIN : INT32_MAX;
            else if (t < 1000) buf[i] = static_cast<int32_t>(rng() % 5) - 2;
            else buf[i] = static_cast<int32_t>(rng());
            ref[i] = buf[i];
        }
        std::sort(ref.begin(), ref.end());
        __m512i out = fn(_mm512_load_si512(buf));
        _mm512_store_si512(buf, out);
        if (std::memcmp(buf, ref.data(), 64) != 0) {
            std::cerr << "[FAIL] " << name << " failed int32 trial " << t << "\n";
            std::exit(1);
        }
    }
    std::cout << "  [PASS] " << std::setw(36) << std::left << name << std::right
              << " | 65,536/65,536 binary (0-1) + 1,000,000/1,000,000 int32\n";
}

void verify_merge16_kernel(const char* name, Sort16Fn fn) {
    alignas(64) int32_t buf[16];
    // All 9x9 = 81 exact sorted-half binary inputs
    for (int a = 0; a <= 8; ++a) {
        for (int b = 0; b <= 8; ++b) {
            for (int i = 0; i < 8; ++i) buf[i]     = (i >= 8 - a) ? 1 : 0;
            for (int i = 0; i < 8; ++i) buf[8 + i] = (i >= 8 - b) ? 1 : 0;
            __m512i out = fn(_mm512_load_si512(buf));
            _mm512_store_si512(buf, out);
            int ones = a + b;
            for (int i = 0; i < 16; ++i) {
                if (buf[i] != ((i >= 16 - ones) ? 1 : 0)) {
                    std::cerr << "[FAIL] " << name << " failed merge 0-1 (" << a << "," << b << ")\n";
                    std::exit(1);
                }
            }
        }
    }
    // 200,000 random int32 sorted-half pairs
    std::mt19937_64 rng(999888777ULL);
    std::array<int32_t, 16> ref{};
    for (int t = 0; t < 200000; ++t) {
        for (int i = 0; i < 16; ++i) buf[i] = static_cast<int32_t>(rng());
        std::sort(buf, buf + 8);
        std::sort(buf + 8, buf + 16);
        std::memcpy(ref.data(), buf, 64);
        std::sort(ref.begin(), ref.end());
        __m512i out = fn(_mm512_load_si512(buf));
        _mm512_store_si512(buf, out);
        if (std::memcmp(buf, ref.data(), 64) != 0) {
            std::cerr << "[FAIL] " << name << " failed int32 merge trial " << t << "\n";
            std::exit(1);
        }
    }
    std::cout << "  [PASS] " << std::setw(36) << std::left << name << std::right
              << " | 81/81 sorted-pair binary (0-1) + 200,000/200,000 int32\n";
}

// ---- 2. High-Precision Benchmark Helpers (median + IQR across 15 trials) ----
struct BenchStat {
    double med = 0.0;
    double q25 = 0.0;
    double q75 = 0.0;
};

template <class SetupFn, class BodyFn>
BenchStat measure_ns_per_op(SetupFn&& setup, BodyFn&& body, size_t ops_per_trial, int trials = 15) {
    setup(); body();
    setup(); body();
    std::vector<double> times;
    times.reserve(trials);
    for (int t = 0; t < trials; ++t) {
        setup();
        auto t0 = std::chrono::steady_clock::now();
        body();
        auto t1 = std::chrono::steady_clock::now();
        double ns = std::chrono::duration<double, std::nano>(t1 - t0).count();
        times.push_back(ns / static_cast<double>(ops_per_trial));
    }
    std::sort(times.begin(), times.end());
    return {times[trials / 2], times[trials / 4], times[(3 * trials) / 4]};
}

volatile int64_t g_sink = 0;

BenchStat bench_serial_latency(Sort16Fn fn) {
    constexpr size_t kIters = 2000000;
    const __m512i mix = _mm512_setr_epi32(17, -31, 43, -59, 71, -83, 97, -101,
                                          113, -127, 139, -149, 163, -179, 191, -199);
    return measure_ns_per_op([]() {}, [&]() {
        __m512i v = mix;
        for (size_t i = 0; i < kIters; ++i) {
            v = fn(_mm512_xor_si512(v, mix));
        }
        alignas(64) int32_t out[16];
        _mm512_store_si512(out, v);
        g_sink = g_sink + out[0] + out[15];
    }, kIters);
}

BenchStat bench_tput4x(Sort16Fn fn) {
    constexpr size_t kIters = 1000000;
    const __m512i mix = _mm512_setr_epi32(17, -31, 43, -59, 71, -83, 97, -101,
                                          113, -127, 139, -149, 163, -179, 191, -199);
    return measure_ns_per_op([]() {}, [&]() {
        __m512i v0 = mix, v1 = _mm512_add_epi32(mix, mix);
        __m512i v2 = _mm512_add_epi32(v1, mix), v3 = _mm512_add_epi32(v2, mix);
        for (size_t i = 0; i < kIters; ++i) {
            v0 = fn(_mm512_xor_si512(v0, mix));
            v1 = fn(_mm512_xor_si512(v1, mix));
            v2 = fn(_mm512_xor_si512(v2, mix));
            v3 = fn(_mm512_xor_si512(v3, mix));
        }
        __m512i acc = _mm512_add_epi32(_mm512_add_epi32(v0, v1), _mm512_add_epi32(v2, v3));
        alignas(64) int32_t out[16];
        _mm512_store_si512(out, acc);
        g_sink = g_sink + out[0] + out[7];
    }, kIters * 4);
}

// Note: input reset (memcpy) runs STRICTLY OUTSIDE the timer!
BenchStat bench_batch_100k(BatchFn fn, const std::vector<int32_t>& src) {
    constexpr size_t kBlocks = 100000;
    std::vector<int32_t> work(src.size());
    return measure_ns_per_op(
        [&]() { std::memcpy(work.data(), src.data(), src.size() * sizeof(int32_t)); },
        [&]() {
            fn(work.data(), kBlocks);
            g_sink = g_sink + work[0] + work[work.size() - 1];
        },
        kBlocks);
}

} // namespace

int main() {
    std::cout << "============================================================================\n";
    std::cout << " x86-64 AVX-512 Cloud Silicon Verification & Benchmark Kit (sort16 & merge16)\n";
    std::cout << "============================================================================\n\n";

    std::cout << "--- 1. Formal 0-1 Principle & 1M int32 Verification ---\n";
    verify_sort16_kernel("sort16_avx512_bitonic_intel (10st)",  sort16_avx512_bitonic_intel);
    verify_sort16_kernel("sort16_avx512_bitonic_0const (10st)", sort16_avx512_bitonic_0const);
    verify_sort16_kernel("sort16_avx512_oddeven (10st)",        sort16_avx512_oddeven);
    verify_sort16_kernel("sort16_avx512_discovered_lat (9st)",  sort16_avx512_discovered_lat);
    verify_merge16_kernel("merge16_avx512_bitonic (4st)",       merge16_avx512_bitonic_4stage);
    verify_merge16_kernel("merge16_avx512_oddeven (4st)",       merge16_avx512_oddeven_4stage);

    // Prepare 100k x 16 = 1.6M random int32 blocks
    constexpr size_t kBlocks = 100000;
    std::vector<int32_t> data_rand(kBlocks * 16);
    std::mt19937_64 rng(424242ULL);
    for (auto& x : data_rand) x = static_cast<int32_t>(rng());

    std::cout << "\n--- 2. AVX-512 sort16 Benchmarks (median [Q25-Q75] of 15 trials, ns/sort) ---\n";
    std::cout << std::left << std::setw(38) << "Kernel"
              << std::right << std::setw(12) << "SerLat(ns)"
              << std::setw(12) << "Tput4x(ns)"
              << std::setw(24) << "Batch100k Med [IQR]" << "\n";
    std::cout << std::string(86, '-') << "\n";

    auto row = [&](const char* name, Sort16Fn fn, BatchFn bfn) {
        BenchStat lat  = fn ? bench_serial_latency(fn) : BenchStat{-1,0,0};
        BenchStat tput = fn ? bench_tput4x(fn)         : BenchStat{-1,0,0};
        BenchStat bat  = bench_batch_100k(bfn, data_rand);
        std::cout << std::left << std::setw(38) << name << std::right << std::fixed << std::setprecision(2);
        if (lat.med >= 0) std::cout << std::setw(12) << lat.med << std::setw(12) << tput.med;
        else              std::cout << std::setw(12) << "N/A" << std::setw(12) << "N/A";
        std::cout << std::setw(10) << bat.med << " [" << bat.q25 << "-" << bat.q75 << "]\n";
    };

    row("std::sort (16 int32)",                     nullptr,                      sort16_std_sort_batch);
    row("Intel/Bramas Bitonic (10st, 2 vpermd)",    sort16_avx512_bitonic_intel,  sort16_avx512_bitonic_intel_batch);
    row("Zero-Const Bitonic (10st, 0 vpermd)",      sort16_avx512_bitonic_0const, sort16_avx512_bitonic_0const_batch);
    row("Batcher Odd-Even (10st, 63 comps)",        sort16_avx512_oddeven,        sort16_avx512_oddeven_batch);
    row("OURS Discovered (9st opt, 27 vec insts)",  sort16_avx512_discovered_lat, sort16_avx512_discovered_lat_batch);

    // Prepare 100k sorted-half merge16 blocks
    std::vector<int32_t> data_merge = data_rand;
    for (size_t b = 0; b < kBlocks; ++b) {
        std::sort(data_merge.data() + b * 16,     data_merge.data() + b * 16 + 8);
        std::sort(data_merge.data() + b * 16 + 8, data_merge.data() + b * 16 + 16);
    }

    auto m_bit_batch = [](int32_t* d, size_t n) {
        for (size_t b = 0; b < n; ++b) {
            __m512i v = _mm512_loadu_si512(d + b * 16);
            _mm512_storeu_si512(d + b * 16, merge16_avx512_bitonic_4stage(v));
        }
    };
    auto m_oe_batch = [](int32_t* d, size_t n) {
        for (size_t b = 0; b < n; ++b) {
            __m512i v = _mm512_loadu_si512(d + b * 16);
            _mm512_storeu_si512(d + b * 16, merge16_avx512_oddeven_4stage(v));
        }
    };

    std::cout << "\n--- 3. AVX-512 merge16 (8+8->16) Benchmarks (median [Q25-Q75] of 15 trials, ns/merge) ---\n";
    std::cout << std::left << std::setw(38) << "Kernel"
              << std::right << std::setw(12) << "SerLat(ns)"
              << std::setw(12) << "Tput4x(ns)"
              << std::setw(24) << "Batch100k Med [IQR]" << "\n";
    std::cout << std::string(86, '-') << "\n";

    auto mrow = [&](const char* name, Sort16Fn fn, BatchFn bfn) {
        BenchStat lat  = fn ? bench_serial_latency(fn) : BenchStat{-1,0,0};
        BenchStat tput = fn ? bench_tput4x(fn)         : BenchStat{-1,0,0};
        BenchStat bat  = bench_batch_100k(bfn, data_merge);
        std::cout << std::left << std::setw(38) << name << std::right << std::fixed << std::setprecision(2);
        if (lat.med >= 0) std::cout << std::setw(12) << lat.med << std::setw(12) << tput.med;
        else              std::cout << std::setw(12) << "N/A" << std::setw(12) << "N/A";
        std::cout << std::setw(10) << bat.med << " [" << bat.q25 << "-" << bat.q75 << "]\n";
    };

    mrow("std::inplace_merge (8+8->16)",           nullptr,                       merge16_std_batch);
    mrow("AVX-512 Odd-Even merge16 (4st, 20c)",    merge16_avx512_oddeven_4stage, +m_oe_batch);
    mrow("AVX-512 Bitonic merge16 (4st, 16c)",     merge16_avx512_bitonic_4stage, +m_bit_batch);

    std::cout << "\nDone. (anti-DCE sink=" << g_sink << ")\n";
    return 0;
}
