#pragma once
// Auto-generated CaDiCaL SAT32-proven (UNSAT over all 2^32 inputs) ARM64 NEON sort32 breakthrough variants
#include <arm_neon.h>
#include <cstdint>

namespace sort32_cmp {

// Double Zero-Shuffle OE Merge (49 CAS = 196 cmps, 1c)
// SAT32 UNSAT (6.989 ms): ops=146, cyc=46, cmps=196 (CAS=49), consts=1
// Generated ARM64 NEON sorting network: sort32_oe_dbl_146ops_46c_1c (N=32, type=int32_t, asc, exact_neon_ops=146, m2_latency_cycles=46, const_tables=1, comparators=196)
__attribute__((always_inline)) static inline void sort32_oe_dbl_146ops_46c_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t lo = vminq_s32(v6, v1); int32x4_t hi = vmaxq_s32(v6, v1); v6 = lo; v1 = hi; } // CAS(6,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v2); int32x4_t t1 = vtrn2q_s32(v0, v2); v0 = t0; v2 = t1; } // TRN(0,2)
    { int32x4_t t0 = vtrn1q_s32(v4, v6); int32x4_t t1 = vtrn2q_s32(v4, v6); v4 = t0; v6 = t1; } // TRN(4,6)
    { int32x4_t t0 = vtrn1q_s32(v1, v3); int32x4_t t1 = vtrn2q_s32(v1, v3); v1 = t0; v3 = t1; } // TRN(1,3)
    { int32x4_t t0 = vtrn1q_s32(v5, v7); int32x4_t t1 = vtrn2q_s32(v5, v7); v5 = t0; v7 = t1; } // TRN(5,7)
    v2 = vrev64q_s32(v2); // REV64(2)
    v6 = vrev64q_s32(v6); // REV64(6)
    v3 = vrev64q_s32(v3); // REV64(3)
    v7 = vrev64q_s32(v7); // REV64(7)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v5, v2); int32x4_t hi = vmaxq_s32(v5, v2); v5 = lo; v2 = hi; } // CAS(5,2)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    v4 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v4), tbl_k83)); // TBL1(4,23)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v6 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v6), tbl_k83)); // TBL1(6,23)
    v7 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v7), tbl_k83)); // TBL1(7,23)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
}

__attribute__((always_inline)) static inline void sort32_oe_dbl_146ops_46c_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_dbl_146ops_46c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

__attribute__((noinline)) void sort32_oe_dbl_146ops_46c_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_dbl_146ops_46c_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

// Double Zero-Shuffle OE Merge (49 CAS = 196 cmps, 0c)
// SAT32 UNSAT (7.431 ms): ops=150, cyc=46, cmps=196 (CAS=49), consts=0
// Generated ARM64 NEON sorting network: sort32_oe_dbl_150ops_46c_0c (N=32, type=int32_t, asc, exact_neon_ops=150, m2_latency_cycles=46, const_tables=0, comparators=196)
__attribute__((always_inline)) static inline void sort32_oe_dbl_150ops_46c_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t lo = vminq_s32(v6, v1); int32x4_t hi = vmaxq_s32(v6, v1); v6 = lo; v1 = hi; } // CAS(6,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v2); int32x4_t t1 = vtrn2q_s32(v0, v2); v0 = t0; v2 = t1; } // TRN(0,2)
    { int32x4_t t0 = vtrn1q_s32(v4, v6); int32x4_t t1 = vtrn2q_s32(v4, v6); v4 = t0; v6 = t1; } // TRN(4,6)
    { int32x4_t t0 = vtrn1q_s32(v1, v3); int32x4_t t1 = vtrn2q_s32(v1, v3); v1 = t0; v3 = t1; } // TRN(1,3)
    { int32x4_t t0 = vtrn1q_s32(v5, v7); int32x4_t t1 = vtrn2q_s32(v5, v7); v5 = t0; v7 = t1; } // TRN(5,7)
    v2 = vrev64q_s32(v2); // REV64(2)
    v6 = vrev64q_s32(v6); // REV64(6)
    v3 = vrev64q_s32(v3); // REV64(3)
    v7 = vrev64q_s32(v7); // REV64(7)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v5, v2); int32x4_t hi = vmaxq_s32(v5, v2); v5 = lo; v2 = hi; } // CAS(5,2)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    v0 = vrev64q_s32(v0); // REV64(0)
    v1 = vrev64q_s32(v1); // REV64(1)
    v2 = vrev64q_s32(v2); // REV64(2)
    v3 = vrev64q_s32(v3); // REV64(3)
    v4 = vextq_s32(v4, v4, 2); // EXT2(4)
    v5 = vextq_s32(v5, v5, 2); // EXT2(5)
    v6 = vextq_s32(v6, v6, 2); // EXT2(6)
    v7 = vextq_s32(v7, v7, 2); // EXT2(7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
}

__attribute__((always_inline)) static inline void sort32_oe_dbl_150ops_46c_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_dbl_150ops_46c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

__attribute__((noinline)) void sort32_oe_dbl_150ops_46c_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_dbl_150ops_46c_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

// TBL2-Fused Double OE Merge (49 CAS = 196 cmps, 3c)
// SAT32 UNSAT (6.813 ms): ops=142, cyc=44, cmps=196 (CAS=49), consts=3
// Generated ARM64 NEON sorting network: sort32_oe_tbl2_142ops_44c_3c (N=32, type=int32_t, asc, exact_neon_ops=142, m2_latency_cycles=44, const_tables=3, comparators=196)
__attribute__((always_inline)) static inline void sort32_oe_tbl2_142ops_44c_3c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    alignas(16) static constexpr uint8_t kPermBytes_1997[16] = {20,21,22,23, 4,5,6,7, 28,29,30,31, 12,13,14,15};
    const uint8x16_t tbl_k1997 = vld1q_u8(kPermBytes_1997);
    alignas(16) static constexpr uint8_t kPermBytes_3232[16] = {0,1,2,3, 16,17,18,19, 8,9,10,11, 24,25,26,27};
    const uint8x16_t tbl_k3232 = vld1q_u8(kPermBytes_3232);
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t lo = vminq_s32(v6, v1); int32x4_t hi = vmaxq_s32(v6, v1); v6 = lo; v1 = hi; } // CAS(6,1)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v0), vreinterpretq_s8_s32(v2)}; v0 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v2 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(0,2,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v4), vreinterpretq_s8_s32(v6)}; v4 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v6 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(4,6,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v1), vreinterpretq_s8_s32(v3)}; v1 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v3 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(1,3,2365)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v5), vreinterpretq_s8_s32(v7)}; v5 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3232)); v7 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k1997)); } // TBL2(5,7,2365)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v4, v1); int32x4_t hi = vmaxq_s32(v4, v1); v4 = lo; v1 = hi; } // CAS(4,1)
    { int32x4_t lo = vminq_s32(v5, v2); int32x4_t hi = vmaxq_s32(v5, v2); v5 = lo; v2 = hi; } // CAS(5,2)
    { int32x4_t lo = vminq_s32(v6, v3); int32x4_t hi = vmaxq_s32(v6, v3); v6 = lo; v3 = hi; } // CAS(6,3)
    { int32x4_t t0 = vtrn1q_s32(v0, v4); int32x4_t t1 = vtrn2q_s32(v0, v4); v0 = t0; v4 = t1; } // TRN(0,4)
    { int32x4_t t0 = vtrn1q_s32(v1, v5); int32x4_t t1 = vtrn2q_s32(v1, v5); v1 = t0; v5 = t1; } // TRN(1,5)
    { int32x4_t t0 = vtrn1q_s32(v2, v6); int32x4_t t1 = vtrn2q_s32(v2, v6); v2 = t0; v6 = t1; } // TRN(2,6)
    { int32x4_t t0 = vtrn1q_s32(v3, v7); int32x4_t t1 = vtrn2q_s32(v3, v7); v3 = t0; v7 = t1; } // TRN(3,7)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    v4 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v4), tbl_k83)); // TBL1(4,23)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v6 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v6), tbl_k83)); // TBL1(6,23)
    v7 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v7), tbl_k83)); // TBL1(7,23)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
}

__attribute__((always_inline)) static inline void sort32_oe_tbl2_142ops_44c_3c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_tbl2_142ops_44c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

__attribute__((noinline)) void sort32_oe_tbl2_142ops_44c_3c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_oe_tbl2_142ops_44c_3c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3), "+w"(v4), "+w"(v5), "+w"(v6), "+w"(v7));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
    vst1q_s32(p + 16, v4);
    vst1q_s32(p + 20, v5);
    vst1q_s32(p + 24, v6);
    vst1q_s32(p + 28, v7);
}

} // namespace sort32_cmp
