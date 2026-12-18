#pragma once
// Auto-generated CaDiCaL SAT64-proven (UNSAT over all 2^64 inputs) ARM64 NEON sort64 variants
// Includes: competent hand-tuned 128-bit baselines, fused bitonic, 52c deterministic,
// and Zero-Shuffle Odd-Even Hybrid / Double Odd-Even breakthroughs (down to 536 scalar cmps & 356 NEON ops!).
#include <arm_neon.h>
#include <cstdint>

namespace sort64_cmp {

// Hand-tuned 128-bit NEON baseline (Green 60 + non-fused bitonic, 1c)
// SAT64 UNSAT (127.713 ms): ops=408, cyc=58, cmps=592 (CAS=148), consts=1
// Generated ARM64 NEON sorting network: sort64_hand_408ops_58c_1c (N=64, type=int32_t, asc, exact_neon_ops=408, m2_latency_cycles=58, const_tables=1, comparators=592)
__attribute__((always_inline)) static inline void sort64_hand_408ops_58c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v15, v7); int32x4_t hi = vmaxq_s32(v15, v7); v15 = lo; v7 = hi; } // CAS(15,7)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v14, v6); int32x4_t hi = vmaxq_s32(v14, v6); v14 = lo; v6 = hi; } // CAS(14,6)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v13, v5); int32x4_t hi = vmaxq_s32(v13, v5); v13 = lo; v5 = hi; } // CAS(13,5)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v12, v4); int32x4_t hi = vmaxq_s32(v12, v4); v12 = lo; v4 = hi; } // CAS(12,4)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v13, v12); int32x4_t hi = vmaxq_s32(v13, v12); v13 = lo; v12 = hi; } // CAS(13,12)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v15, v13); int32x4_t hi = vmaxq_s32(v15, v13); v15 = lo; v13 = hi; } // CAS(15,13)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v6, v4); int32x4_t hi = vmaxq_s32(v6, v4); v6 = lo; v4 = hi; } // CAS(6,4)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v14, v10); int32x4_t hi = vmaxq_s32(v14, v10); v14 = lo; v10 = hi; } // CAS(14,10)
    { int32x4_t lo = vminq_s32(v7, v3); int32x4_t hi = vmaxq_s32(v7, v3); v7 = lo; v3 = hi; } // CAS(7,3)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v6, v11); int32x4_t hi = vmaxq_s32(v6, v11); v6 = lo; v11 = hi; } // CAS(6,11)
    { int32x4_t lo = vminq_s32(v15, v2); int32x4_t hi = vmaxq_s32(v15, v2); v15 = lo; v2 = hi; } // CAS(15,2)
    { int32x4_t lo = vminq_s32(v5, v12); int32x4_t hi = vmaxq_s32(v5, v12); v5 = lo; v12 = hi; } // CAS(5,12)
    { int32x4_t lo = vminq_s32(v15, v1); int32x4_t hi = vmaxq_s32(v15, v1); v15 = lo; v1 = hi; } // CAS(15,1)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v5, v11); int32x4_t hi = vmaxq_s32(v5, v11); v5 = lo; v11 = hi; } // CAS(5,11)
    { int32x4_t lo = vminq_s32(v7, v2); int32x4_t hi = vmaxq_s32(v7, v2); v7 = lo; v2 = hi; } // CAS(7,2)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t lo = vminq_s32(v14, v2); int32x4_t hi = vmaxq_s32(v14, v2); v14 = lo; v2 = hi; } // CAS(14,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v1); int32x4_t hi = vmaxq_s32(v7, v1); v7 = lo; v1 = hi; } // CAS(7,1)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v6, v2); int32x4_t hi = vmaxq_s32(v6, v2); v6 = lo; v2 = hi; } // CAS(6,2)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v5, v3); int32x4_t hi = vmaxq_s32(v5, v3); v5 = lo; v3 = hi; } // CAS(5,3)
    { int32x4_t lo = vminq_s32(v14, v6); int32x4_t hi = vmaxq_s32(v14, v6); v14 = lo; v6 = hi; } // CAS(14,6)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v15, v7); int32x4_t t1 = vtrn2q_s32(v15, v7); v15 = t0; v7 = t1; } // TRN(15,7)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v14, v6); int32x4_t t1 = vtrn2q_s32(v14, v6); v14 = t0; v6 = t1; } // TRN(14,6)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v13, v5); int32x4_t t1 = vtrn2q_s32(v13, v5); v13 = t0; v5 = t1; } // TRN(13,5)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v4); int32x4_t t1 = vtrn2q_s32(v12, v4); v12 = t0; v4 = t1; } // TRN(12,4)
    v4 = vrev64q_s32(v4); // REV64(4)
    v11 = vrev64q_s32(v11); // REV64(11)
    v5 = vrev64q_s32(v5); // REV64(5)
    v10 = vrev64q_s32(v10); // REV64(10)
    v6 = vrev64q_s32(v6); // REV64(6)
    v9 = vrev64q_s32(v9); // REV64(9)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vrev64q_s32(v8); // REV64(8)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v15, v11); int32x4_t hi = vmaxq_s32(v15, v11); v15 = lo; v11 = hi; } // CAS(15,11)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v14, v10); int32x4_t hi = vmaxq_s32(v14, v10); v14 = lo; v10 = hi; } // CAS(14,10)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v13, v9); int32x4_t hi = vmaxq_s32(v13, v9); v13 = lo; v9 = hi; } // CAS(13,9)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v12, v8); int32x4_t hi = vmaxq_s32(v12, v8); v12 = lo; v8 = hi; } // CAS(12,8)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v15, v13); int32x4_t hi = vmaxq_s32(v15, v13); v15 = lo; v13 = hi; } // CAS(15,13)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v11, v9); int32x4_t hi = vmaxq_s32(v11, v9); v11 = lo; v9 = hi; } // CAS(11,9)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v13, v12); int32x4_t hi = vmaxq_s32(v13, v12); v13 = lo; v12 = hi; } // CAS(13,12)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v11, v10); int32x4_t hi = vmaxq_s32(v11, v10); v11 = lo; v10 = hi; } // CAS(11,10)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v9, v8); int32x4_t hi = vmaxq_s32(v9, v8); v9 = lo; v8 = hi; } // CAS(9,8)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t t0 = vtrn1q_s32(v0, v15); int32x4_t t1 = vtrn2q_s32(v0, v15); v0 = t0; v15 = t1; } // TRN(0,15)
    { int32x4_t t0 = vtrn1q_s32(v1, v14); int32x4_t t1 = vtrn2q_s32(v1, v14); v1 = t0; v14 = t1; } // TRN(1,14)
    { int32x4_t t0 = vtrn1q_s32(v2, v13); int32x4_t t1 = vtrn2q_s32(v2, v13); v2 = t0; v13 = t1; } // TRN(2,13)
    { int32x4_t t0 = vtrn1q_s32(v3, v12); int32x4_t t1 = vtrn2q_s32(v3, v12); v3 = t0; v12 = t1; } // TRN(3,12)
    { int32x4_t t0 = vtrn1q_s32(v4, v11); int32x4_t t1 = vtrn2q_s32(v4, v11); v4 = t0; v11 = t1; } // TRN(4,11)
    { int32x4_t t0 = vtrn1q_s32(v5, v10); int32x4_t t1 = vtrn2q_s32(v5, v10); v5 = t0; v10 = t1; } // TRN(5,10)
    { int32x4_t t0 = vtrn1q_s32(v6, v9); int32x4_t t1 = vtrn2q_s32(v6, v9); v6 = t0; v9 = t1; } // TRN(6,9)
    { int32x4_t t0 = vtrn1q_s32(v7, v8); int32x4_t t1 = vtrn2q_s32(v7, v8); v7 = t0; v8 = t1; } // TRN(7,8)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t t0 = vzip1q_s32(v0, v15); int32x4_t t1 = vzip2q_s32(v0, v15); v0 = t0; v15 = t1; } // ZIP(0,15)
    { int32x4_t t0 = vzip1q_s32(v1, v14); int32x4_t t1 = vzip2q_s32(v1, v14); v1 = t0; v14 = t1; } // ZIP(1,14)
    { int32x4_t t0 = vzip1q_s32(v2, v13); int32x4_t t1 = vzip2q_s32(v2, v13); v2 = t0; v13 = t1; } // ZIP(2,13)
    { int32x4_t t0 = vzip1q_s32(v3, v12); int32x4_t t1 = vzip2q_s32(v3, v12); v3 = t0; v12 = t1; } // ZIP(3,12)
    { int32x4_t t0 = vzip1q_s32(v4, v11); int32x4_t t1 = vzip2q_s32(v4, v11); v4 = t0; v11 = t1; } // ZIP(4,11)
    { int32x4_t t0 = vzip1q_s32(v5, v10); int32x4_t t1 = vzip2q_s32(v5, v10); v5 = t0; v10 = t1; } // ZIP(5,10)
    { int32x4_t t0 = vzip1q_s32(v6, v9); int32x4_t t1 = vzip2q_s32(v6, v9); v6 = t0; v9 = t1; } // ZIP(6,9)
    { int32x4_t t0 = vzip1q_s32(v7, v8); int32x4_t t1 = vzip2q_s32(v7, v8); v7 = t0; v8 = t1; } // ZIP(7,8)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t t0 = vzip1q_s32(v2, v3); int32x4_t t1 = vzip2q_s32(v2, v3); v2 = t0; v3 = t1; } // ZIP(2,3)
    { int32x4_t t0 = vzip1q_s32(v4, v5); int32x4_t t1 = vzip2q_s32(v4, v5); v4 = t0; v5 = t1; } // ZIP(4,5)
    { int32x4_t t0 = vzip1q_s32(v6, v7); int32x4_t t1 = vzip2q_s32(v6, v7); v6 = t0; v7 = t1; } // ZIP(6,7)
    { int32x4_t t0 = vzip1q_s32(v8, v9); int32x4_t t1 = vzip2q_s32(v8, v9); v8 = t0; v9 = t1; } // ZIP(8,9)
    { int32x4_t t0 = vzip1q_s32(v10, v11); int32x4_t t1 = vzip2q_s32(v10, v11); v10 = t0; v11 = t1; } // ZIP(10,11)
    { int32x4_t t0 = vzip1q_s32(v12, v13); int32x4_t t1 = vzip2q_s32(v12, v13); v12 = t0; v13 = t1; } // ZIP(12,13)
    { int32x4_t t0 = vzip1q_s32(v14, v15); int32x4_t t1 = vzip2q_s32(v14, v15); v14 = t0; v15 = t1; } // ZIP(14,15)
}

__attribute__((always_inline)) static inline void sort64_hand_408ops_58c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_hand_408ops_58c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_hand_408ops_58c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_hand_408ops_58c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Hand-tuned 128-bit NEON baseline (Green 60 + non-fused bitonic, 0c)
// SAT64 UNSAT (127.193 ms): ops=416, cyc=60, cmps=592 (CAS=148), consts=0
// Generated ARM64 NEON sorting network: sort64_hand_416ops_60c_0c (N=64, type=int32_t, asc, exact_neon_ops=416, m2_latency_cycles=60, const_tables=0, comparators=592)
__attribute__((always_inline)) static inline void sort64_hand_416ops_60c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v15, v7); int32x4_t hi = vmaxq_s32(v15, v7); v15 = lo; v7 = hi; } // CAS(15,7)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v14, v6); int32x4_t hi = vmaxq_s32(v14, v6); v14 = lo; v6 = hi; } // CAS(14,6)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v13, v5); int32x4_t hi = vmaxq_s32(v13, v5); v13 = lo; v5 = hi; } // CAS(13,5)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v12, v4); int32x4_t hi = vmaxq_s32(v12, v4); v12 = lo; v4 = hi; } // CAS(12,4)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v13, v12); int32x4_t hi = vmaxq_s32(v13, v12); v13 = lo; v12 = hi; } // CAS(13,12)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v15, v13); int32x4_t hi = vmaxq_s32(v15, v13); v15 = lo; v13 = hi; } // CAS(15,13)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v6, v4); int32x4_t hi = vmaxq_s32(v6, v4); v6 = lo; v4 = hi; } // CAS(6,4)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v14, v10); int32x4_t hi = vmaxq_s32(v14, v10); v14 = lo; v10 = hi; } // CAS(14,10)
    { int32x4_t lo = vminq_s32(v7, v3); int32x4_t hi = vmaxq_s32(v7, v3); v7 = lo; v3 = hi; } // CAS(7,3)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v6, v11); int32x4_t hi = vmaxq_s32(v6, v11); v6 = lo; v11 = hi; } // CAS(6,11)
    { int32x4_t lo = vminq_s32(v15, v2); int32x4_t hi = vmaxq_s32(v15, v2); v15 = lo; v2 = hi; } // CAS(15,2)
    { int32x4_t lo = vminq_s32(v5, v12); int32x4_t hi = vmaxq_s32(v5, v12); v5 = lo; v12 = hi; } // CAS(5,12)
    { int32x4_t lo = vminq_s32(v15, v1); int32x4_t hi = vmaxq_s32(v15, v1); v15 = lo; v1 = hi; } // CAS(15,1)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v5, v11); int32x4_t hi = vmaxq_s32(v5, v11); v5 = lo; v11 = hi; } // CAS(5,11)
    { int32x4_t lo = vminq_s32(v7, v2); int32x4_t hi = vmaxq_s32(v7, v2); v7 = lo; v2 = hi; } // CAS(7,2)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t lo = vminq_s32(v14, v2); int32x4_t hi = vmaxq_s32(v14, v2); v14 = lo; v2 = hi; } // CAS(14,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v1); int32x4_t hi = vmaxq_s32(v7, v1); v7 = lo; v1 = hi; } // CAS(7,1)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v6, v2); int32x4_t hi = vmaxq_s32(v6, v2); v6 = lo; v2 = hi; } // CAS(6,2)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v5, v3); int32x4_t hi = vmaxq_s32(v5, v3); v5 = lo; v3 = hi; } // CAS(5,3)
    { int32x4_t lo = vminq_s32(v14, v6); int32x4_t hi = vmaxq_s32(v14, v6); v14 = lo; v6 = hi; } // CAS(14,6)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v15, v7); int32x4_t t1 = vtrn2q_s32(v15, v7); v15 = t0; v7 = t1; } // TRN(15,7)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v14, v6); int32x4_t t1 = vtrn2q_s32(v14, v6); v14 = t0; v6 = t1; } // TRN(14,6)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v13, v5); int32x4_t t1 = vtrn2q_s32(v13, v5); v13 = t0; v5 = t1; } // TRN(13,5)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v4); int32x4_t t1 = vtrn2q_s32(v12, v4); v12 = t0; v4 = t1; } // TRN(12,4)
    v4 = vrev64q_s32(v4); // REV64(4)
    v11 = vrev64q_s32(v11); // REV64(11)
    v5 = vrev64q_s32(v5); // REV64(5)
    v10 = vrev64q_s32(v10); // REV64(10)
    v6 = vrev64q_s32(v6); // REV64(6)
    v9 = vrev64q_s32(v9); // REV64(9)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vrev64q_s32(v8); // REV64(8)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v15, v11); int32x4_t hi = vmaxq_s32(v15, v11); v15 = lo; v11 = hi; } // CAS(15,11)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v14, v10); int32x4_t hi = vmaxq_s32(v14, v10); v14 = lo; v10 = hi; } // CAS(14,10)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v13, v9); int32x4_t hi = vmaxq_s32(v13, v9); v13 = lo; v9 = hi; } // CAS(13,9)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v12, v8); int32x4_t hi = vmaxq_s32(v12, v8); v12 = lo; v8 = hi; } // CAS(12,8)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v15, v13); int32x4_t hi = vmaxq_s32(v15, v13); v15 = lo; v13 = hi; } // CAS(15,13)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v11, v9); int32x4_t hi = vmaxq_s32(v11, v9); v11 = lo; v9 = hi; } // CAS(11,9)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v13, v12); int32x4_t hi = vmaxq_s32(v13, v12); v13 = lo; v12 = hi; } // CAS(13,12)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v11, v10); int32x4_t hi = vmaxq_s32(v11, v10); v11 = lo; v10 = hi; } // CAS(11,10)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v9, v8); int32x4_t hi = vmaxq_s32(v9, v8); v9 = lo; v8 = hi; } // CAS(9,8)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t t0 = vtrn1q_s32(v0, v15); int32x4_t t1 = vtrn2q_s32(v0, v15); v0 = t0; v15 = t1; } // TRN(0,15)
    { int32x4_t t0 = vtrn1q_s32(v1, v14); int32x4_t t1 = vtrn2q_s32(v1, v14); v1 = t0; v14 = t1; } // TRN(1,14)
    { int32x4_t t0 = vtrn1q_s32(v2, v13); int32x4_t t1 = vtrn2q_s32(v2, v13); v2 = t0; v13 = t1; } // TRN(2,13)
    { int32x4_t t0 = vtrn1q_s32(v3, v12); int32x4_t t1 = vtrn2q_s32(v3, v12); v3 = t0; v12 = t1; } // TRN(3,12)
    { int32x4_t t0 = vtrn1q_s32(v4, v11); int32x4_t t1 = vtrn2q_s32(v4, v11); v4 = t0; v11 = t1; } // TRN(4,11)
    { int32x4_t t0 = vtrn1q_s32(v5, v10); int32x4_t t1 = vtrn2q_s32(v5, v10); v5 = t0; v10 = t1; } // TRN(5,10)
    { int32x4_t t0 = vtrn1q_s32(v6, v9); int32x4_t t1 = vtrn2q_s32(v6, v9); v6 = t0; v9 = t1; } // TRN(6,9)
    { int32x4_t t0 = vtrn1q_s32(v7, v8); int32x4_t t1 = vtrn2q_s32(v7, v8); v7 = t0; v8 = t1; } // TRN(7,8)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t t0 = vzip1q_s32(v0, v15); int32x4_t t1 = vzip2q_s32(v0, v15); v0 = t0; v15 = t1; } // ZIP(0,15)
    { int32x4_t t0 = vzip1q_s32(v1, v14); int32x4_t t1 = vzip2q_s32(v1, v14); v1 = t0; v14 = t1; } // ZIP(1,14)
    { int32x4_t t0 = vzip1q_s32(v2, v13); int32x4_t t1 = vzip2q_s32(v2, v13); v2 = t0; v13 = t1; } // ZIP(2,13)
    { int32x4_t t0 = vzip1q_s32(v3, v12); int32x4_t t1 = vzip2q_s32(v3, v12); v3 = t0; v12 = t1; } // ZIP(3,12)
    { int32x4_t t0 = vzip1q_s32(v4, v11); int32x4_t t1 = vzip2q_s32(v4, v11); v4 = t0; v11 = t1; } // ZIP(4,11)
    { int32x4_t t0 = vzip1q_s32(v5, v10); int32x4_t t1 = vzip2q_s32(v5, v10); v5 = t0; v10 = t1; } // ZIP(5,10)
    { int32x4_t t0 = vzip1q_s32(v6, v9); int32x4_t t1 = vzip2q_s32(v6, v9); v6 = t0; v9 = t1; } // ZIP(6,9)
    { int32x4_t t0 = vzip1q_s32(v7, v8); int32x4_t t1 = vzip2q_s32(v7, v8); v7 = t0; v8 = t1; } // ZIP(7,8)
    v8 = vextq_s32(v8, v8, 2); // EXT2(8)
    v8 = vrev64q_s32(v8); // REV64(8)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v9 = vrev64q_s32(v9); // REV64(9)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v10 = vrev64q_s32(v10); // REV64(10)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v11 = vrev64q_s32(v11); // REV64(11)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v12 = vrev64q_s32(v12); // REV64(12)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v13 = vrev64q_s32(v13); // REV64(13)
    v14 = vextq_s32(v14, v14, 2); // EXT2(14)
    v14 = vrev64q_s32(v14); // REV64(14)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t t0 = vzip1q_s32(v2, v3); int32x4_t t1 = vzip2q_s32(v2, v3); v2 = t0; v3 = t1; } // ZIP(2,3)
    { int32x4_t t0 = vzip1q_s32(v4, v5); int32x4_t t1 = vzip2q_s32(v4, v5); v4 = t0; v5 = t1; } // ZIP(4,5)
    { int32x4_t t0 = vzip1q_s32(v6, v7); int32x4_t t1 = vzip2q_s32(v6, v7); v6 = t0; v7 = t1; } // ZIP(6,7)
    { int32x4_t t0 = vzip1q_s32(v8, v9); int32x4_t t1 = vzip2q_s32(v8, v9); v8 = t0; v9 = t1; } // ZIP(8,9)
    { int32x4_t t0 = vzip1q_s32(v10, v11); int32x4_t t1 = vzip2q_s32(v10, v11); v10 = t0; v11 = t1; } // ZIP(10,11)
    { int32x4_t t0 = vzip1q_s32(v12, v13); int32x4_t t1 = vzip2q_s32(v12, v13); v12 = t0; v13 = t1; } // ZIP(12,13)
    { int32x4_t t0 = vzip1q_s32(v14, v15); int32x4_t t1 = vzip2q_s32(v14, v15); v14 = t0; v15 = t1; } // ZIP(14,15)
}

__attribute__((always_inline)) static inline void sort64_hand_416ops_60c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_hand_416ops_60c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_hand_416ops_60c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_hand_416ops_60c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Fused-reversal bitonic (Green 60, 592 cmps, 1c)
// SAT64 UNSAT (133.073 ms): ops=376, cyc=54, cmps=592 (CAS=148), consts=1
// Generated ARM64 NEON sorting network: sort64_fused_376ops_54c_1c (N=64, type=int32_t, asc, exact_neon_ops=376, m2_latency_cycles=54, const_tables=1, comparators=592)
__attribute__((always_inline)) static inline void sort64_fused_376ops_54c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v7, v13); int32x4_t hi = vmaxq_s32(v7, v13); v7 = lo; v13 = hi; } // CAS(7,13)
    { int32x4_t lo = vminq_s32(v2, v8); int32x4_t hi = vmaxq_s32(v2, v8); v2 = lo; v8 = hi; } // CAS(2,8)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v3, v8); int32x4_t hi = vmaxq_s32(v3, v8); v3 = lo; v8 = hi; } // CAS(3,8)
    { int32x4_t lo = vminq_s32(v7, v12); int32x4_t hi = vmaxq_s32(v7, v12); v7 = lo; v12 = hi; } // CAS(7,12)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    v1 = vrev64q_s32(v1); // REV64(1)
    v3 = vrev64q_s32(v3); // REV64(3)
    v5 = vrev64q_s32(v5); // REV64(5)
    v7 = vrev64q_s32(v7); // REV64(7)
    v9 = vrev64q_s32(v9); // REV64(9)
    v11 = vrev64q_s32(v11); // REV64(11)
    v13 = vrev64q_s32(v13); // REV64(13)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    v1 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v1), tbl_k83)); // TBL1(1,23)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v7 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v7), tbl_k83)); // TBL1(7,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_fused_376ops_54c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_fused_376ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_fused_376ops_54c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_fused_376ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Fused-reversal bitonic (Green 60, 592 cmps, 0c)
// SAT64 UNSAT (131.338 ms): ops=384, cyc=54, cmps=592 (CAS=148), consts=0
// Generated ARM64 NEON sorting network: sort64_fused_384ops_54c_0c (N=64, type=int32_t, asc, exact_neon_ops=384, m2_latency_cycles=54, const_tables=0, comparators=592)
__attribute__((always_inline)) static inline void sort64_fused_384ops_54c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v7, v13); int32x4_t hi = vmaxq_s32(v7, v13); v7 = lo; v13 = hi; } // CAS(7,13)
    { int32x4_t lo = vminq_s32(v2, v8); int32x4_t hi = vmaxq_s32(v2, v8); v2 = lo; v8 = hi; } // CAS(2,8)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v3, v8); int32x4_t hi = vmaxq_s32(v3, v8); v3 = lo; v8 = hi; } // CAS(3,8)
    { int32x4_t lo = vminq_s32(v7, v12); int32x4_t hi = vmaxq_s32(v7, v12); v7 = lo; v12 = hi; } // CAS(7,12)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    v1 = vrev64q_s32(v1); // REV64(1)
    v3 = vrev64q_s32(v3); // REV64(3)
    v5 = vrev64q_s32(v5); // REV64(5)
    v7 = vrev64q_s32(v7); // REV64(7)
    v9 = vrev64q_s32(v9); // REV64(9)
    v11 = vrev64q_s32(v11); // REV64(11)
    v13 = vrev64q_s32(v13); // REV64(13)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v2 = vrev64q_s32(v2); // REV64(2)
    v4 = vrev64q_s32(v4); // REV64(4)
    v6 = vrev64q_s32(v6); // REV64(6)
    v8 = vrev64q_s32(v8); // REV64(8)
    v10 = vrev64q_s32(v10); // REV64(10)
    v12 = vrev64q_s32(v12); // REV64(12)
    v14 = vrev64q_s32(v14); // REV64(14)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    v5 = vextq_s32(v5, v5, 2); // EXT2(5)
    v7 = vextq_s32(v7, v7, 2); // EXT2(7)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_fused_384ops_54c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_fused_384ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_fused_384ops_54c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_fused_384ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Deterministic 52c fused-reversal bitonic (Depth-9 61, 596 cmps, 1c)
// SAT64 UNSAT (131.411 ms): ops=378, cyc=52, cmps=596 (CAS=149), consts=1
// Generated ARM64 NEON sorting network: sort64_det_378ops_52c_1c (N=64, type=int32_t, asc, exact_neon_ops=378, m2_latency_cycles=52, const_tables=1, comparators=596)
__attribute__((always_inline)) static inline void sort64_det_378ops_52c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v7, v14); int32x4_t hi = vmaxq_s32(v7, v14); v7 = lo; v14 = hi; } // CAS(7,14)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v1, v8); int32x4_t hi = vmaxq_s32(v1, v8); v1 = lo; v8 = hi; } // CAS(1,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v12); int32x4_t hi = vmaxq_s32(v6, v12); v6 = lo; v12 = hi; } // CAS(6,12)
    { int32x4_t lo = vminq_s32(v3, v10); int32x4_t hi = vmaxq_s32(v3, v10); v3 = lo; v10 = hi; } // CAS(3,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v3, v8); int32x4_t hi = vmaxq_s32(v3, v8); v3 = lo; v8 = hi; } // CAS(3,8)
    { int32x4_t lo = vminq_s32(v7, v12); int32x4_t hi = vmaxq_s32(v7, v12); v7 = lo; v12 = hi; } // CAS(7,12)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    v1 = vrev64q_s32(v1); // REV64(1)
    v3 = vrev64q_s32(v3); // REV64(3)
    v5 = vrev64q_s32(v5); // REV64(5)
    v7 = vrev64q_s32(v7); // REV64(7)
    v9 = vrev64q_s32(v9); // REV64(9)
    v11 = vrev64q_s32(v11); // REV64(11)
    v13 = vrev64q_s32(v13); // REV64(13)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    v1 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v1), tbl_k83)); // TBL1(1,23)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v7 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v7), tbl_k83)); // TBL1(7,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_det_378ops_52c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_det_378ops_52c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_det_378ops_52c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_det_378ops_52c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Deterministic 52c fused-reversal bitonic (Depth-9 61, 596 cmps, 0c)
// SAT64 UNSAT (109.972 ms): ops=386, cyc=52, cmps=596 (CAS=149), consts=0
// Generated ARM64 NEON sorting network: sort64_det_386ops_52c_0c (N=64, type=int32_t, asc, exact_neon_ops=386, m2_latency_cycles=52, const_tables=0, comparators=596)
__attribute__((always_inline)) static inline void sort64_det_386ops_52c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v7, v14); int32x4_t hi = vmaxq_s32(v7, v14); v7 = lo; v14 = hi; } // CAS(7,14)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v1, v8); int32x4_t hi = vmaxq_s32(v1, v8); v1 = lo; v8 = hi; } // CAS(1,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v12); int32x4_t hi = vmaxq_s32(v6, v12); v6 = lo; v12 = hi; } // CAS(6,12)
    { int32x4_t lo = vminq_s32(v3, v10); int32x4_t hi = vmaxq_s32(v3, v10); v3 = lo; v10 = hi; } // CAS(3,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v3, v8); int32x4_t hi = vmaxq_s32(v3, v8); v3 = lo; v8 = hi; } // CAS(3,8)
    { int32x4_t lo = vminq_s32(v7, v12); int32x4_t hi = vmaxq_s32(v7, v12); v7 = lo; v12 = hi; } // CAS(7,12)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    v1 = vrev64q_s32(v1); // REV64(1)
    v3 = vrev64q_s32(v3); // REV64(3)
    v5 = vrev64q_s32(v5); // REV64(5)
    v7 = vrev64q_s32(v7); // REV64(7)
    v9 = vrev64q_s32(v9); // REV64(9)
    v11 = vrev64q_s32(v11); // REV64(11)
    v13 = vrev64q_s32(v13); // REV64(13)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v2 = vrev64q_s32(v2); // REV64(2)
    v4 = vrev64q_s32(v4); // REV64(4)
    v6 = vrev64q_s32(v6); // REV64(6)
    v8 = vrev64q_s32(v8); // REV64(8)
    v10 = vrev64q_s32(v10); // REV64(10)
    v12 = vrev64q_s32(v12); // REV64(12)
    v14 = vrev64q_s32(v14); // REV64(14)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    v5 = vextq_s32(v5, v5, 2); // EXT2(5)
    v7 = vextq_s32(v7, v7, 2); // EXT2(7)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v4, v11); int32x4_t hi = vmaxq_s32(v4, v11); v4 = lo; v11 = hi; } // CAS(4,11)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v6, v9); int32x4_t hi = vmaxq_s32(v6, v9); v6 = lo; v9 = hi; } // CAS(6,9)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_det_386ops_52c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_det_386ops_52c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_det_386ops_52c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_det_386ops_52c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Hybrid Odd-Even (Green 60 + Fused M1 + 25-CAS OE M2, 1c)
// SAT64 UNSAT (91.284 ms): ops=362, cyc=54, cmps=564 (CAS=141), consts=1
// Generated ARM64 NEON sorting network: sort64_oe_hyb_362ops_54c_1c (N=64, type=int32_t, asc, exact_neon_ops=362, m2_latency_cycles=54, const_tables=1, comparators=564)
__attribute__((always_inline)) static inline void sort64_oe_hyb_362ops_54c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v8, v2); int32x4_t hi = vmaxq_s32(v8, v2); v8 = lo; v2 = hi; } // CAS(8,2)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v13, v7); int32x4_t hi = vmaxq_s32(v13, v7); v13 = lo; v7 = hi; } // CAS(13,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v9, v4); int32x4_t hi = vmaxq_s32(v9, v4); v9 = lo; v4 = hi; } // CAS(9,4)
    { int32x4_t lo = vminq_s32(v11, v6); int32x4_t hi = vmaxq_s32(v11, v6); v11 = lo; v6 = hi; } // CAS(11,6)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    v8 = vrev64q_s32(v8); // REV64(8)
    v9 = vrev64q_s32(v9); // REV64(9)
    v10 = vrev64q_s32(v10); // REV64(10)
    v11 = vrev64q_s32(v11); // REV64(11)
    v12 = vrev64q_s32(v12); // REV64(12)
    v13 = vrev64q_s32(v13); // REV64(13)
    v14 = vrev64q_s32(v14); // REV64(14)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v11); int32x4_t hi = vmaxq_s32(v0, v11); v0 = lo; v11 = hi; } // CAS(0,11)
    { int32x4_t lo = vminq_s32(v8, v3); int32x4_t hi = vmaxq_s32(v8, v3); v8 = lo; v3 = hi; } // CAS(8,3)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v4, v15); int32x4_t hi = vmaxq_s32(v4, v15); v4 = lo; v15 = hi; } // CAS(4,15)
    { int32x4_t lo = vminq_s32(v12, v7); int32x4_t hi = vmaxq_s32(v12, v7); v12 = lo; v7 = hi; } // CAS(12,7)
    { int32x4_t lo = vminq_s32(v5, v14); int32x4_t hi = vmaxq_s32(v5, v14); v5 = lo; v14 = hi; } // CAS(5,14)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v0, v9); int32x4_t hi = vmaxq_s32(v0, v9); v0 = lo; v9 = hi; } // CAS(0,9)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v11); int32x4_t hi = vmaxq_s32(v2, v11); v2 = lo; v11 = hi; } // CAS(2,11)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v4, v13); int32x4_t hi = vmaxq_s32(v4, v13); v4 = lo; v13 = hi; } // CAS(4,13)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_hyb_362ops_54c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_362ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_hyb_362ops_54c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_362ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Hybrid Odd-Even (Green 60 + Fused M1 + 25-CAS OE M2, 0c)
// SAT64 UNSAT (82.966 ms): ops=370, cyc=54, cmps=564 (CAS=141), consts=0
// Generated ARM64 NEON sorting network: sort64_oe_hyb_370ops_54c_0c (N=64, type=int32_t, asc, exact_neon_ops=370, m2_latency_cycles=54, const_tables=0, comparators=564)
__attribute__((always_inline)) static inline void sort64_oe_hyb_370ops_54c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v8, v2); int32x4_t hi = vmaxq_s32(v8, v2); v8 = lo; v2 = hi; } // CAS(8,2)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v13, v7); int32x4_t hi = vmaxq_s32(v13, v7); v13 = lo; v7 = hi; } // CAS(13,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v9, v4); int32x4_t hi = vmaxq_s32(v9, v4); v9 = lo; v4 = hi; } // CAS(9,4)
    { int32x4_t lo = vminq_s32(v11, v6); int32x4_t hi = vmaxq_s32(v11, v6); v11 = lo; v6 = hi; } // CAS(11,6)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    v8 = vrev64q_s32(v8); // REV64(8)
    v9 = vrev64q_s32(v9); // REV64(9)
    v10 = vrev64q_s32(v10); // REV64(10)
    v11 = vrev64q_s32(v11); // REV64(11)
    v12 = vrev64q_s32(v12); // REV64(12)
    v13 = vrev64q_s32(v13); // REV64(13)
    v14 = vrev64q_s32(v14); // REV64(14)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v11); int32x4_t hi = vmaxq_s32(v0, v11); v0 = lo; v11 = hi; } // CAS(0,11)
    { int32x4_t lo = vminq_s32(v8, v3); int32x4_t hi = vmaxq_s32(v8, v3); v8 = lo; v3 = hi; } // CAS(8,3)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v4, v15); int32x4_t hi = vmaxq_s32(v4, v15); v4 = lo; v15 = hi; } // CAS(4,15)
    { int32x4_t lo = vminq_s32(v12, v7); int32x4_t hi = vmaxq_s32(v12, v7); v12 = lo; v7 = hi; } // CAS(12,7)
    { int32x4_t lo = vminq_s32(v5, v14); int32x4_t hi = vmaxq_s32(v5, v14); v5 = lo; v14 = hi; } // CAS(5,14)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v0, v9); int32x4_t hi = vmaxq_s32(v0, v9); v0 = lo; v9 = hi; } // CAS(0,9)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v11); int32x4_t hi = vmaxq_s32(v2, v11); v2 = lo; v11 = hi; } // CAS(2,11)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v4, v13); int32x4_t hi = vmaxq_s32(v4, v13); v4 = lo; v13 = hi; } // CAS(4,13)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v1 = vrev64q_s32(v1); // REV64(1)
    v2 = vrev64q_s32(v2); // REV64(2)
    v3 = vrev64q_s32(v3); // REV64(3)
    v4 = vrev64q_s32(v4); // REV64(4)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vextq_s32(v8, v8, 2); // EXT2(8)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v14 = vextq_s32(v14, v14, 2); // EXT2(14)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_hyb_370ops_54c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_370ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_hyb_370ops_54c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_370ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Hybrid Odd-Even 52c (Depth-9 61 + Fused M1 + 25-CAS OE M2, 1c)
// SAT64 UNSAT (125.185 ms): ops=364, cyc=52, cmps=568 (CAS=142), consts=1
// Generated ARM64 NEON sorting network: sort64_oe_hyb_364ops_52c_1c (N=64, type=int32_t, asc, exact_neon_ops=364, m2_latency_cycles=52, const_tables=1, comparators=568)
__attribute__((always_inline)) static inline void sort64_oe_hyb_364ops_52c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v11, v7); int32x4_t hi = vmaxq_s32(v11, v7); v11 = lo; v7 = hi; } // CAS(11,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v8, v4); int32x4_t hi = vmaxq_s32(v8, v4); v8 = lo; v4 = hi; } // CAS(8,4)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v6); int32x4_t hi = vmaxq_s32(v3, v6); v3 = lo; v6 = hi; } // CAS(3,6)
    { int32x4_t lo = vminq_s32(v9, v5); int32x4_t hi = vmaxq_s32(v9, v5); v9 = lo; v5 = hi; } // CAS(9,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v9, v4); int32x4_t hi = vmaxq_s32(v9, v4); v9 = lo; v4 = hi; } // CAS(9,4)
    { int32x4_t lo = vminq_s32(v11, v6); int32x4_t hi = vmaxq_s32(v11, v6); v11 = lo; v6 = hi; } // CAS(11,6)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    v8 = vrev64q_s32(v8); // REV64(8)
    v9 = vrev64q_s32(v9); // REV64(9)
    v10 = vrev64q_s32(v10); // REV64(10)
    v11 = vrev64q_s32(v11); // REV64(11)
    v12 = vrev64q_s32(v12); // REV64(12)
    v13 = vrev64q_s32(v13); // REV64(13)
    v14 = vrev64q_s32(v14); // REV64(14)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v11); int32x4_t hi = vmaxq_s32(v0, v11); v0 = lo; v11 = hi; } // CAS(0,11)
    { int32x4_t lo = vminq_s32(v8, v3); int32x4_t hi = vmaxq_s32(v8, v3); v8 = lo; v3 = hi; } // CAS(8,3)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v4, v15); int32x4_t hi = vmaxq_s32(v4, v15); v4 = lo; v15 = hi; } // CAS(4,15)
    { int32x4_t lo = vminq_s32(v12, v7); int32x4_t hi = vmaxq_s32(v12, v7); v12 = lo; v7 = hi; } // CAS(12,7)
    { int32x4_t lo = vminq_s32(v5, v14); int32x4_t hi = vmaxq_s32(v5, v14); v5 = lo; v14 = hi; } // CAS(5,14)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v0, v9); int32x4_t hi = vmaxq_s32(v0, v9); v0 = lo; v9 = hi; } // CAS(0,9)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v11); int32x4_t hi = vmaxq_s32(v2, v11); v2 = lo; v11 = hi; } // CAS(2,11)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v4, v13); int32x4_t hi = vmaxq_s32(v4, v13); v4 = lo; v13 = hi; } // CAS(4,13)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_hyb_364ops_52c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_364ops_52c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_hyb_364ops_52c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_364ops_52c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Hybrid Odd-Even 52c (Depth-9 61 + Fused M1 + 25-CAS OE M2, 0c)
// SAT64 UNSAT (117.346 ms): ops=372, cyc=52, cmps=568 (CAS=142), consts=0
// Generated ARM64 NEON sorting network: sort64_oe_hyb_372ops_52c_0c (N=64, type=int32_t, asc, exact_neon_ops=372, m2_latency_cycles=52, const_tables=0, comparators=568)
__attribute__((always_inline)) static inline void sort64_oe_hyb_372ops_52c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v11, v7); int32x4_t hi = vmaxq_s32(v11, v7); v11 = lo; v7 = hi; } // CAS(11,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v8, v4); int32x4_t hi = vmaxq_s32(v8, v4); v8 = lo; v4 = hi; } // CAS(8,4)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v6); int32x4_t hi = vmaxq_s32(v3, v6); v3 = lo; v6 = hi; } // CAS(3,6)
    { int32x4_t lo = vminq_s32(v9, v5); int32x4_t hi = vmaxq_s32(v9, v5); v9 = lo; v5 = hi; } // CAS(9,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v9, v4); int32x4_t hi = vmaxq_s32(v9, v4); v9 = lo; v4 = hi; } // CAS(9,4)
    { int32x4_t lo = vminq_s32(v11, v6); int32x4_t hi = vmaxq_s32(v11, v6); v11 = lo; v6 = hi; } // CAS(11,6)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    v8 = vrev64q_s32(v8); // REV64(8)
    v9 = vrev64q_s32(v9); // REV64(9)
    v10 = vrev64q_s32(v10); // REV64(10)
    v11 = vrev64q_s32(v11); // REV64(11)
    v12 = vrev64q_s32(v12); // REV64(12)
    v13 = vrev64q_s32(v13); // REV64(13)
    v14 = vrev64q_s32(v14); // REV64(14)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v15); int32x4_t hi = vmaxq_s32(v0, v15); v0 = lo; v15 = hi; } // CAS(0,15)
    { int32x4_t lo = vminq_s32(v8, v7); int32x4_t hi = vmaxq_s32(v8, v7); v8 = lo; v7 = hi; } // CAS(8,7)
    { int32x4_t lo = vminq_s32(v1, v14); int32x4_t hi = vmaxq_s32(v1, v14); v1 = lo; v14 = hi; } // CAS(1,14)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v2, v13); int32x4_t hi = vmaxq_s32(v2, v13); v2 = lo; v13 = hi; } // CAS(2,13)
    { int32x4_t lo = vminq_s32(v10, v5); int32x4_t hi = vmaxq_s32(v10, v5); v10 = lo; v5 = hi; } // CAS(10,5)
    { int32x4_t lo = vminq_s32(v3, v12); int32x4_t hi = vmaxq_s32(v3, v12); v3 = lo; v12 = hi; } // CAS(3,12)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v0, v11); int32x4_t hi = vmaxq_s32(v0, v11); v0 = lo; v11 = hi; } // CAS(0,11)
    { int32x4_t lo = vminq_s32(v8, v3); int32x4_t hi = vmaxq_s32(v8, v3); v8 = lo; v3 = hi; } // CAS(8,3)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v4, v15); int32x4_t hi = vmaxq_s32(v4, v15); v4 = lo; v15 = hi; } // CAS(4,15)
    { int32x4_t lo = vminq_s32(v12, v7); int32x4_t hi = vmaxq_s32(v12, v7); v12 = lo; v7 = hi; } // CAS(12,7)
    { int32x4_t lo = vminq_s32(v5, v14); int32x4_t hi = vmaxq_s32(v5, v14); v5 = lo; v14 = hi; } // CAS(5,14)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v0, v9); int32x4_t hi = vmaxq_s32(v0, v9); v0 = lo; v9 = hi; } // CAS(0,9)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v2, v11); int32x4_t hi = vmaxq_s32(v2, v11); v2 = lo; v11 = hi; } // CAS(2,11)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v4, v13); int32x4_t hi = vmaxq_s32(v4, v13); v4 = lo; v13 = hi; } // CAS(4,13)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v1 = vrev64q_s32(v1); // REV64(1)
    v2 = vrev64q_s32(v2); // REV64(2)
    v3 = vrev64q_s32(v3); // REV64(3)
    v4 = vrev64q_s32(v4); // REV64(4)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vextq_s32(v8, v8, 2); // EXT2(8)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v14 = vextq_s32(v14, v14, 2); // EXT2(14)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_hyb_372ops_52c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_372ops_52c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_hyb_372ops_52c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_hyb_372ops_52c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Double Odd-Even (Green 60 + 25-CAS OE M1 & M2, 536 cmps, 1c)
// SAT64 UNSAT (88.983 ms): ops=364, cyc=56, cmps=536 (CAS=134), consts=1
// Generated ARM64 NEON sorting network: sort64_oe_dbl_364ops_56c_1c (N=64, type=int32_t, asc, exact_neon_ops=364, m2_latency_cycles=56, const_tables=1, comparators=536)
__attribute__((always_inline)) static inline void sort64_oe_dbl_364ops_56c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v13, v7); int32x4_t hi = vmaxq_s32(v13, v7); v13 = lo; v7 = hi; } // CAS(13,7)
    { int32x4_t lo = vminq_s32(v8, v2); int32x4_t hi = vmaxq_s32(v8, v2); v8 = lo; v2 = hi; } // CAS(8,2)
    { int32x4_t lo = vminq_s32(v14, v11); int32x4_t hi = vmaxq_s32(v14, v11); v14 = lo; v11 = hi; } // CAS(14,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v8, v12); int32x4_t t1 = vtrn2q_s32(v8, v12); v8 = t0; v12 = t1; } // TRN(8,12)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v9, v13); int32x4_t t1 = vtrn2q_s32(v9, v13); v9 = t0; v13 = t1; } // TRN(9,13)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v10, v14); int32x4_t t1 = vtrn2q_s32(v10, v14); v10 = t0; v14 = t1; } // TRN(10,14)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t t0 = vtrn1q_s32(v11, v15); int32x4_t t1 = vtrn2q_s32(v11, v15); v11 = t0; v15 = t1; } // TRN(11,15)
    v4 = vrev64q_s32(v4); // REV64(4)
    v12 = vrev64q_s32(v12); // REV64(12)
    v5 = vrev64q_s32(v5); // REV64(5)
    v13 = vrev64q_s32(v13); // REV64(13)
    v6 = vrev64q_s32(v6); // REV64(6)
    v14 = vrev64q_s32(v14); // REV64(14)
    v7 = vrev64q_s32(v7); // REV64(7)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_dbl_364ops_56c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_364ops_56c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_dbl_364ops_56c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_364ops_56c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Double Odd-Even (Green 60 + 25-CAS OE M1 & M2, 536 cmps, 0c)
// SAT64 UNSAT (112.534 ms): ops=372, cyc=56, cmps=536 (CAS=134), consts=0
// Generated ARM64 NEON sorting network: sort64_oe_dbl_372ops_56c_0c (N=64, type=int32_t, asc, exact_neon_ops=372, m2_latency_cycles=56, const_tables=0, comparators=536)
__attribute__((always_inline)) static inline void sort64_oe_dbl_372ops_56c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v13, v7); int32x4_t hi = vmaxq_s32(v13, v7); v13 = lo; v7 = hi; } // CAS(13,7)
    { int32x4_t lo = vminq_s32(v8, v2); int32x4_t hi = vmaxq_s32(v8, v2); v8 = lo; v2 = hi; } // CAS(8,2)
    { int32x4_t lo = vminq_s32(v14, v11); int32x4_t hi = vmaxq_s32(v14, v11); v14 = lo; v11 = hi; } // CAS(14,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v8, v12); int32x4_t t1 = vtrn2q_s32(v8, v12); v8 = t0; v12 = t1; } // TRN(8,12)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v9, v13); int32x4_t t1 = vtrn2q_s32(v9, v13); v9 = t0; v13 = t1; } // TRN(9,13)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v10, v14); int32x4_t t1 = vtrn2q_s32(v10, v14); v10 = t0; v14 = t1; } // TRN(10,14)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t t0 = vtrn1q_s32(v11, v15); int32x4_t t1 = vtrn2q_s32(v11, v15); v11 = t0; v15 = t1; } // TRN(11,15)
    v4 = vrev64q_s32(v4); // REV64(4)
    v12 = vrev64q_s32(v12); // REV64(12)
    v5 = vrev64q_s32(v5); // REV64(5)
    v13 = vrev64q_s32(v13); // REV64(13)
    v6 = vrev64q_s32(v6); // REV64(6)
    v14 = vrev64q_s32(v14); // REV64(14)
    v7 = vrev64q_s32(v7); // REV64(7)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v1 = vrev64q_s32(v1); // REV64(1)
    v2 = vrev64q_s32(v2); // REV64(2)
    v3 = vrev64q_s32(v3); // REV64(3)
    v4 = vrev64q_s32(v4); // REV64(4)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vextq_s32(v8, v8, 2); // EXT2(8)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v14 = vextq_s32(v14, v14, 2); // EXT2(14)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_dbl_372ops_56c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_372ops_56c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_dbl_372ops_56c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_372ops_56c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Double Odd-Even (Depth-9 61 + 25-CAS OE M1 & M2, 540 cmps, 1c)
// SAT64 UNSAT (145.983 ms): ops=366, cyc=54, cmps=540 (CAS=135), consts=1
// Generated ARM64 NEON sorting network: sort64_oe_dbl_366ops_54c_1c (N=64, type=int32_t, asc, exact_neon_ops=366, m2_latency_cycles=54, const_tables=1, comparators=540)
__attribute__((always_inline)) static inline void sort64_oe_dbl_366ops_54c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v13, v11); int32x4_t hi = vmaxq_s32(v13, v11); v13 = lo; v11 = hi; } // CAS(13,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v4, v2); int32x4_t hi = vmaxq_s32(v4, v2); v4 = lo; v2 = hi; } // CAS(4,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v3); int32x4_t hi = vmaxq_s32(v9, v3); v9 = lo; v3 = hi; } // CAS(9,3)
    { int32x4_t lo = vminq_s32(v12, v10); int32x4_t hi = vmaxq_s32(v12, v10); v12 = lo; v10 = hi; } // CAS(12,10)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v8, v12); int32x4_t t1 = vtrn2q_s32(v8, v12); v8 = t0; v12 = t1; } // TRN(8,12)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v9, v13); int32x4_t t1 = vtrn2q_s32(v9, v13); v9 = t0; v13 = t1; } // TRN(9,13)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v10, v14); int32x4_t t1 = vtrn2q_s32(v10, v14); v10 = t0; v14 = t1; } // TRN(10,14)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t t0 = vtrn1q_s32(v11, v15); int32x4_t t1 = vtrn2q_s32(v11, v15); v11 = t0; v15 = t1; } // TRN(11,15)
    v4 = vrev64q_s32(v4); // REV64(4)
    v12 = vrev64q_s32(v12); // REV64(12)
    v5 = vrev64q_s32(v5); // REV64(5)
    v13 = vrev64q_s32(v13); // REV64(13)
    v6 = vrev64q_s32(v6); // REV64(6)
    v14 = vrev64q_s32(v14); // REV64(14)
    v7 = vrev64q_s32(v7); // REV64(7)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_dbl_366ops_54c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_366ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_dbl_366ops_54c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_366ops_54c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// Zero-Shuffle Double Odd-Even (Depth-9 61 + 25-CAS OE M1 & M2, 540 cmps, 0c)
// SAT64 UNSAT (139.695 ms): ops=374, cyc=54, cmps=540 (CAS=135), consts=0
// Generated ARM64 NEON sorting network: sort64_oe_dbl_374ops_54c_0c (N=64, type=int32_t, asc, exact_neon_ops=374, m2_latency_cycles=54, const_tables=0, comparators=540)
__attribute__((always_inline)) static inline void sort64_oe_dbl_374ops_54c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v13, v11); int32x4_t hi = vmaxq_s32(v13, v11); v13 = lo; v11 = hi; } // CAS(13,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v4, v2); int32x4_t hi = vmaxq_s32(v4, v2); v4 = lo; v2 = hi; } // CAS(4,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v3); int32x4_t hi = vmaxq_s32(v9, v3); v9 = lo; v3 = hi; } // CAS(9,3)
    { int32x4_t lo = vminq_s32(v12, v10); int32x4_t hi = vmaxq_s32(v12, v10); v12 = lo; v10 = hi; } // CAS(12,10)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v8, v12); int32x4_t t1 = vtrn2q_s32(v8, v12); v8 = t0; v12 = t1; } // TRN(8,12)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v9, v13); int32x4_t t1 = vtrn2q_s32(v9, v13); v9 = t0; v13 = t1; } // TRN(9,13)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v10, v14); int32x4_t t1 = vtrn2q_s32(v10, v14); v10 = t0; v14 = t1; } // TRN(10,14)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t t0 = vtrn1q_s32(v11, v15); int32x4_t t1 = vtrn2q_s32(v11, v15); v11 = t0; v15 = t1; } // TRN(11,15)
    v4 = vrev64q_s32(v4); // REV64(4)
    v12 = vrev64q_s32(v12); // REV64(12)
    v5 = vrev64q_s32(v5); // REV64(5)
    v13 = vrev64q_s32(v13); // REV64(13)
    v6 = vrev64q_s32(v6); // REV64(6)
    v14 = vrev64q_s32(v14); // REV64(14)
    v7 = vrev64q_s32(v7); // REV64(7)
    v15 = vrev64q_s32(v15); // REV64(15)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v0 = vrev64q_s32(v0); // REV64(0)
    v1 = vrev64q_s32(v1); // REV64(1)
    v2 = vrev64q_s32(v2); // REV64(2)
    v3 = vrev64q_s32(v3); // REV64(3)
    v4 = vrev64q_s32(v4); // REV64(4)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v7 = vrev64q_s32(v7); // REV64(7)
    v8 = vextq_s32(v8, v8, 2); // EXT2(8)
    v9 = vextq_s32(v9, v9, 2); // EXT2(9)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v14 = vextq_s32(v14, v14, 2); // EXT2(14)
    v15 = vextq_s32(v15, v15, 2); // EXT2(15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_dbl_374ops_54c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_374ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_dbl_374ops_54c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_dbl_374ops_54c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// TBL2-Fused Double Odd-Even (Green 60, 356 ops, 536 cmps, 3c)
// SAT64 UNSAT (88.387 ms): ops=356, cyc=54, cmps=536 (CAS=134), consts=3
// Generated ARM64 NEON sorting network: sort64_oe_tbl2_356ops_54c_3c (N=64, type=int32_t, asc, exact_neon_ops=356, m2_latency_cycles=54, const_tables=3, comparators=536)
__attribute__((always_inline)) static inline void sort64_oe_tbl2_356ops_54c_3c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    alignas(16) static constexpr uint8_t kPermBytes_1997[16] = {20,21,22,23, 4,5,6,7, 28,29,30,31, 12,13,14,15};
    const uint8x16_t tbl_k1997 = vld1q_u8(kPermBytes_1997);
    alignas(16) static constexpr uint8_t kPermBytes_3232[16] = {0,1,2,3, 16,17,18,19, 8,9,10,11, 24,25,26,27};
    const uint8x16_t tbl_k3232 = vld1q_u8(kPermBytes_3232);
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v13, v7); int32x4_t hi = vmaxq_s32(v13, v7); v13 = lo; v7 = hi; } // CAS(13,7)
    { int32x4_t lo = vminq_s32(v8, v2); int32x4_t hi = vmaxq_s32(v8, v2); v8 = lo; v2 = hi; } // CAS(8,2)
    { int32x4_t lo = vminq_s32(v14, v11); int32x4_t hi = vmaxq_s32(v14, v11); v14 = lo; v11 = hi; } // CAS(14,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v0), vreinterpretq_s8_s32(v4)}; v0 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v4 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(0,4,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v8), vreinterpretq_s8_s32(v12)}; v8 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v12 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(8,12,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v1), vreinterpretq_s8_s32(v5)}; v1 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v5 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(1,5,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v9), vreinterpretq_s8_s32(v13)}; v9 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v13 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(9,13,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v2), vreinterpretq_s8_s32(v6)}; v2 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v6 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(2,6,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v10), vreinterpretq_s8_s32(v14)}; v10 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v14 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(10,14,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v3), vreinterpretq_s8_s32(v7)}; v3 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v7 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(3,7,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v11), vreinterpretq_s8_s32(v15)}; v11 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v15 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(11,15,2365)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_tbl2_356ops_54c_3c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_tbl2_356ops_54c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_tbl2_356ops_54c_3c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_tbl2_356ops_54c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

// TBL2-Fused Double Odd-Even 52c (Depth-9 61, 358 ops, 52c, 540 cmps, 3c)
// SAT64 UNSAT (146.758 ms): ops=358, cyc=52, cmps=540 (CAS=135), consts=3
// Generated ARM64 NEON sorting network: sort64_oe_tbl2_358ops_52c_3c (N=64, type=int32_t, asc, exact_neon_ops=358, m2_latency_cycles=52, const_tables=3, comparators=540)
__attribute__((always_inline)) static inline void sort64_oe_tbl2_358ops_52c_3c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    (void)v8;
    (void)v9;
    (void)v10;
    (void)v11;
    (void)v12;
    (void)v13;
    (void)v14;
    (void)v15;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    alignas(16) static constexpr uint8_t kPermBytes_1997[16] = {20,21,22,23, 4,5,6,7, 28,29,30,31, 12,13,14,15};
    const uint8x16_t tbl_k1997 = vld1q_u8(kPermBytes_1997);
    alignas(16) static constexpr uint8_t kPermBytes_3232[16] = {0,1,2,3, 16,17,18,19, 8,9,10,11, 24,25,26,27};
    const uint8x16_t tbl_k3232 = vld1q_u8(kPermBytes_3232);
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v12, v3); int32x4_t hi = vmaxq_s32(v12, v3); v12 = lo; v3 = hi; } // CAS(12,3)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v5, v10); int32x4_t hi = vmaxq_s32(v5, v10); v5 = lo; v10 = hi; } // CAS(5,10)
    { int32x4_t lo = vminq_s32(v13, v11); int32x4_t hi = vmaxq_s32(v13, v11); v13 = lo; v11 = hi; } // CAS(13,11)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v6); int32x4_t hi = vmaxq_s32(v9, v6); v9 = lo; v6 = hi; } // CAS(9,6)
    { int32x4_t lo = vminq_s32(v4, v2); int32x4_t hi = vmaxq_s32(v4, v2); v4 = lo; v2 = hi; } // CAS(4,2)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v9, v3); int32x4_t hi = vmaxq_s32(v9, v3); v9 = lo; v3 = hi; } // CAS(9,3)
    { int32x4_t lo = vminq_s32(v12, v10); int32x4_t hi = vmaxq_s32(v12, v10); v12 = lo; v10 = hi; } // CAS(12,10)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v12, v2); int32x4_t hi = vmaxq_s32(v12, v2); v12 = lo; v2 = hi; } // CAS(12,2)
    { int32x4_t lo = vminq_s32(v13, v3); int32x4_t hi = vmaxq_s32(v13, v3); v13 = lo; v3 = hi; } // CAS(13,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v14, v3); int32x4_t hi = vmaxq_s32(v14, v3); v14 = lo; v3 = hi; } // CAS(14,3)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v13, v2); int32x4_t hi = vmaxq_s32(v13, v2); v13 = lo; v2 = hi; } // CAS(13,2)
    { int32x4_t lo = vminq_s32(v12, v1); int32x4_t hi = vmaxq_s32(v12, v1); v12 = lo; v1 = hi; } // CAS(12,1)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v0), vreinterpretq_s8_s32(v4)}; v0 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v4 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(0,4,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v8), vreinterpretq_s8_s32(v12)}; v8 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v12 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(8,12,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v1), vreinterpretq_s8_s32(v5)}; v1 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v5 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(1,5,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v9), vreinterpretq_s8_s32(v13)}; v9 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v13 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(9,13,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v2), vreinterpretq_s8_s32(v6)}; v2 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v6 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(2,6,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v10), vreinterpretq_s8_s32(v14)}; v10 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v14 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(10,14,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v3), vreinterpretq_s8_s32(v7)}; v3 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v7 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(3,7,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v11), vreinterpretq_s8_s32(v15)}; v11 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v15 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(11,15,2365)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v8, v1); int32x4_t hi = vmaxq_s32(v8, v1); v8 = lo; v1 = hi; } // CAS(8,1)
    { int32x4_t lo = vminq_s32(v9, v2); int32x4_t hi = vmaxq_s32(v9, v2); v9 = lo; v2 = hi; } // CAS(9,2)
    { int32x4_t lo = vminq_s32(v10, v3); int32x4_t hi = vmaxq_s32(v10, v3); v10 = lo; v3 = hi; } // CAS(10,3)
    { int32x4_t lo = vminq_s32(v11, v4); int32x4_t hi = vmaxq_s32(v11, v4); v11 = lo; v4 = hi; } // CAS(11,4)
    { int32x4_t lo = vminq_s32(v12, v5); int32x4_t hi = vmaxq_s32(v12, v5); v12 = lo; v5 = hi; } // CAS(12,5)
    { int32x4_t lo = vminq_s32(v13, v6); int32x4_t hi = vmaxq_s32(v13, v6); v13 = lo; v6 = hi; } // CAS(13,6)
    { int32x4_t lo = vminq_s32(v14, v7); int32x4_t hi = vmaxq_s32(v14, v7); v14 = lo; v7 = hi; } // CAS(14,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v8); int32x4_t t1 = vtrn2q_s32(v0, v8); v0 = t0; v8 = t1; } // TRN(0,8)
    { int32x4_t t0 = vtrn1q_s32(v1, v9); int32x4_t t1 = vtrn2q_s32(v1, v9); v1 = t0; v9 = t1; } // TRN(1,9)
    { int32x4_t t0 = vtrn1q_s32(v2, v10); int32x4_t t1 = vtrn2q_s32(v2, v10); v2 = t0; v10 = t1; } // TRN(2,10)
    { int32x4_t t0 = vtrn1q_s32(v3, v11); int32x4_t t1 = vtrn2q_s32(v3, v11); v3 = t0; v11 = t1; } // TRN(3,11)
    { int32x4_t t0 = vtrn1q_s32(v4, v12); int32x4_t t1 = vtrn2q_s32(v4, v12); v4 = t0; v12 = t1; } // TRN(4,12)
    { int32x4_t t0 = vtrn1q_s32(v5, v13); int32x4_t t1 = vtrn2q_s32(v5, v13); v5 = t0; v13 = t1; } // TRN(5,13)
    { int32x4_t t0 = vtrn1q_s32(v6, v14); int32x4_t t1 = vtrn2q_s32(v6, v14); v6 = t0; v14 = t1; } // TRN(6,14)
    { int32x4_t t0 = vtrn1q_s32(v7, v15); int32x4_t t1 = vtrn2q_s32(v7, v15); v7 = t0; v15 = t1; } // TRN(7,15)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v10 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v10), tbl_k83)); // TBL1(10,23)
    v11 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v11), tbl_k83)); // TBL1(11,23)
    v12 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v12), tbl_k83)); // TBL1(12,23)
    v13 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v13), tbl_k83)); // TBL1(13,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v7, v9); int32x4_t hi = vmaxq_s32(v7, v9); v7 = lo; v9 = hi; } // CAS(7,9)
    { int32x4_t lo = vminq_s32(v10, v12); int32x4_t hi = vmaxq_s32(v10, v12); v10 = lo; v12 = hi; } // CAS(10,12)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v8); int32x4_t hi = vmaxq_s32(v7, v8); v7 = lo; v8 = hi; } // CAS(7,8)
    { int32x4_t lo = vminq_s32(v9, v10); int32x4_t hi = vmaxq_s32(v9, v10); v9 = lo; v10 = hi; } // CAS(9,10)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v8); int64x2_t lb = vreinterpretq_s64_s32(v9); v8 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v9 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(8,9)
    { int64x2_t la = vreinterpretq_s64_s32(v10); int64x2_t lb = vreinterpretq_s64_s32(v11); v10 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v11 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(10,11)
    { int64x2_t la = vreinterpretq_s64_s32(v12); int64x2_t lb = vreinterpretq_s64_s32(v13); v12 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v13 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(12,13)
    { int64x2_t la = vreinterpretq_s64_s32(v14); int64x2_t lb = vreinterpretq_s64_s32(v15); v14 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v15 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(14,15)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v14, v15); int32x4_t hi = vmaxq_s32(v14, v15); v14 = lo; v15 = hi; } // CAS(14,15)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v8, v9); int32x4_t t1 = vtrn2q_s32(v8, v9); v8 = t0; v9 = t1; } // TRN(8,9)
    { int32x4_t t0 = vtrn1q_s32(v10, v11); int32x4_t t1 = vtrn2q_s32(v10, v11); v10 = t0; v11 = t1; } // TRN(10,11)
    { int32x4_t t0 = vtrn1q_s32(v12, v13); int32x4_t t1 = vtrn2q_s32(v12, v13); v12 = t0; v13 = t1; } // TRN(12,13)
    { int32x4_t t0 = vtrn1q_s32(v14, v15); int32x4_t t1 = vtrn2q_s32(v14, v15); v14 = t0; v15 = t1; } // TRN(14,15)
}

__attribute__((always_inline)) static inline void sort64_oe_tbl2_358ops_52c_3c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_tbl2_358ops_52c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

__attribute__((noinline)) void sort64_oe_tbl2_358ops_52c_3c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    int32x4_t v8 = vld1q_s32(p + 32);
    int32x4_t v9 = vld1q_s32(p + 36);
    int32x4_t v10 = vld1q_s32(p + 40);
    int32x4_t v11 = vld1q_s32(p + 44);
    int32x4_t v12 = vld1q_s32(p + 48);
    int32x4_t v13 = vld1q_s32(p + 52);
    int32x4_t v14 = vld1q_s32(p + 56);
    int32x4_t v15 = vld1q_s32(p + 60);
    sort64_oe_tbl2_358ops_52c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    asm volatile("" : "+w"(v8), "+w"(v9), "+w"(v10), "+w"(v11), "+w"(v12), "+w"(v13), "+w"(v14), "+w"(v15));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
    vst1q_s32(p + 32, v8);
    vst1q_s32(p + 36, v9);
    vst1q_s32(p + 40, v10);
    vst1q_s32(p + 44, v11);
    vst1q_s32(p + 48, v12);
    vst1q_s32(p + 52, v13);
    vst1q_s32(p + 56, v14);
    vst1q_s32(p + 60, v15);
}

} // namespace sort64_cmp
