#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Formally SAT-proven UNSAT over all 2^32 binary inputs in 7.71 ms (CaDiCaL 1.9.5)
// Generated ARM64 NEON sorting network: sort32_ml_142ops_42cyc_1c (N=32, exact_neon_ops=142, m2_latency_cycles=42, const_tables=1, comparators=204)
__attribute__((always_inline)) static inline void sort32_ml_142ops_42cyc_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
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
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v2, v7); int32x4_t hi = vmaxq_s32(v2, v7); v2 = lo; v7 = hi; } // CAS(2,7)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    v6 = vrev64q_s32(v6); // REV64(6)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    v5 = vrev64q_s32(v5); // REV64(5)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    v2 = vrev64q_s32(v2); // REV64(2)
    v1 = vrev64q_s32(v1); // REV64(1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t t0 = vtrn1q_s32(v7, v4); int32x4_t t1 = vtrn2q_s32(v7, v4); v7 = t0; v4 = t1; } // TRN(7,4)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t t0 = vtrn1q_s32(v1, v2); int32x4_t t1 = vtrn2q_s32(v1, v2); v1 = t0; v2 = t1; } // TRN(1,2)
    { int32x4_t t0 = vtrn1q_s32(v6, v5); int32x4_t t1 = vtrn2q_s32(v6, v5); v6 = t0; v5 = t1; } // TRN(6,5)
    { int32x4_t t0 = vtrn1q_s32(v0, v3); int32x4_t t1 = vtrn2q_s32(v0, v3); v0 = t0; v3 = t1; } // TRN(0,3)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    v4 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v4), tbl_k83)); // TBL1(4,23)
    v2 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v2), tbl_k83)); // TBL1(2,23)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
}

__attribute__((always_inline)) static inline void sort32_ml_142ops_42cyc_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_ml_142ops_42cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

__attribute__((noinline)) void sort32_ml_142ops_42cyc_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_ml_142ops_42cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

// Formally SAT-proven UNSAT over all 2^32 binary inputs in 7.04 ms (CaDiCaL 1.9.5)
// Generated ARM64 NEON sorting network: sort32_ml_146ops_44cyc_0c (N=32, exact_neon_ops=146, m2_latency_cycles=44, const_tables=0, comparators=204)
__attribute__((always_inline)) static inline void sort32_ml_146ops_44cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v1, v4); int32x4_t hi = vmaxq_s32(v1, v4); v1 = lo; v4 = hi; } // CAS(1,4)
    { int32x4_t lo = vminq_s32(v2, v7); int32x4_t hi = vmaxq_s32(v2, v7); v2 = lo; v7 = hi; } // CAS(2,7)
    v6 = vrev64q_s32(v6); // REV64(6)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    v1 = vrev64q_s32(v1); // REV64(1)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    v2 = vrev64q_s32(v2); // REV64(2)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v5 = vrev64q_s32(v5); // REV64(5)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t t0 = vtrn1q_s32(v0, v3); int32x4_t t1 = vtrn2q_s32(v0, v3); v0 = t0; v3 = t1; } // TRN(0,3)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    { int32x4_t lo = vminq_s32(v4, v7); int32x4_t hi = vmaxq_s32(v4, v7); v4 = lo; v7 = hi; } // CAS(4,7)
    { int32x4_t t0 = vtrn1q_s32(v4, v7); int32x4_t t1 = vtrn2q_s32(v4, v7); v4 = t0; v7 = t1; } // TRN(4,7)
    { int32x4_t t0 = vtrn1q_s32(v1, v2); int32x4_t t1 = vtrn2q_s32(v1, v2); v1 = t0; v2 = t1; } // TRN(1,2)
    { int32x4_t t0 = vtrn1q_s32(v6, v5); int32x4_t t1 = vtrn2q_s32(v6, v5); v6 = t0; v5 = t1; } // TRN(6,5)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    v3 = vrev64q_s32(v3); // REV64(3)
    v5 = vextq_s32(v5, v5, 2); // EXT2(5)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    v2 = vrev64q_s32(v2); // REV64(2)
    v5 = vrev64q_s32(v5); // REV64(5)
    v4 = vextq_s32(v4, v4, 2); // EXT2(4)
    v2 = vextq_s32(v2, v2, 2); // EXT2(2)
    v4 = vrev64q_s32(v4); // REV64(4)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v6); int64x2_t lb = vreinterpretq_s64_s32(v7); v6 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v7 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(6,7)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v4); int64x2_t lb = vreinterpretq_s64_s32(v5); v4 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v5 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(4,5)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t t0 = vtrn1q_s32(v4, v5); int32x4_t t1 = vtrn2q_s32(v4, v5); v4 = t0; v5 = t1; } // TRN(4,5)
    { int32x4_t t0 = vtrn1q_s32(v6, v7); int32x4_t t1 = vtrn2q_s32(v6, v7); v6 = t0; v7 = t1; } // TRN(6,7)
}

__attribute__((always_inline)) static inline void sort32_ml_146ops_44cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_ml_146ops_44cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

__attribute__((noinline)) void sort32_ml_146ops_44cyc_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    sort32_ml_146ops_44cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

} // namespace discovered
