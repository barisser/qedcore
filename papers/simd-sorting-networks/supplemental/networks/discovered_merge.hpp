#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Generated ARM64 NEON sorting network: merge16_ml_28ops_16cyc_1c (N=16, type=int32_t, asc, exact_neon_ops=28, m2_latency_cycles=16, const_tables=1, comparators=28)
__attribute__((always_inline)) static inline void merge16_ml_28ops_16cyc_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    alignas(16) static constexpr uint8_t kPermBytes_83[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_k83 = vld1q_u8(kPermBytes_83);
    v2 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v2), tbl_k83)); // TBL1(2,23)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t t0 = vtrn1q_s32(v3, v2); int32x4_t t1 = vtrn2q_s32(v3, v2); v3 = t0; v2 = t1; } // TRN(3,2)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t t = v2; v2 = v3; v3 = t; } // SWAP_REG(2,3)
}

__attribute__((always_inline)) static inline void merge16_ml_28ops_16cyc_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    merge16_ml_28ops_16cyc_1c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t merge16_ml_28ops_16cyc_1c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    merge16_ml_28ops_16cyc_1c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

// Generated ARM64 NEON sorting network: merge16_ml_30ops_16cyc_0c (N=16, type=int32_t, asc, exact_neon_ops=30, m2_latency_cycles=16, const_tables=0, comparators=28)
__attribute__((always_inline)) static inline void merge16_ml_30ops_16cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    v2 = vextq_s32(v2, v2, 2); // EXT2(2)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    v0 = vrev64q_s32(v0); // REV64(0)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    v1 = vrev64q_s32(v1); // REV64(1)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t t0 = vtrn1q_s32(v3, v2); int32x4_t t1 = vtrn2q_s32(v3, v2); v3 = t0; v2 = t1; } // TRN(3,2)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t = v3; v3 = v2; v2 = t; } // SWAP_REG(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
}

__attribute__((always_inline)) static inline void merge16_ml_30ops_16cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    merge16_ml_30ops_16cyc_0c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t merge16_ml_30ops_16cyc_0c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    merge16_ml_30ops_16cyc_0c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

// Generated ARM64 NEON sorting network: merge32_ml_62ops_18cyc_1c (N=32, type=int32_t, asc, exact_neon_ops=62, m2_latency_cycles=18, const_tables=1, comparators=68)
__attribute__((always_inline)) static inline void merge32_ml_62ops_18cyc_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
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
    { int32x4_t t = v6; v6 = v5; v5 = t; } // SWAP_REG(6,5)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    v0 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v0), tbl_k83)); // TBL1(0,23)
    v1 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v1), tbl_k83)); // TBL1(1,23)
    { int32x4_t t = v4; v4 = v3; v3 = t; } // SWAP_REG(4,3)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    v2 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v2), tbl_k83)); // TBL1(2,23)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int64x2_t la = vreinterpretq_s64_s32(v5); int64x2_t lb = vreinterpretq_s64_s32(v4); v5 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v4 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(5,4)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v5, v4); int32x4_t t1 = vtrn2q_s32(v5, v4); v5 = t0; v4 = t1; } // TRN(5,4)
    { int64x2_t la = vreinterpretq_s64_s32(v7); int64x2_t lb = vreinterpretq_s64_s32(v6); v7 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v6 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(7,6)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t t0 = vzip1q_s32(v5, v4); int32x4_t t1 = vzip2q_s32(v5, v4); v5 = t0; v4 = t1; } // ZIP(5,4)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t t0 = vtrn1q_s32(v7, v6); int32x4_t t1 = vtrn2q_s32(v7, v6); v7 = t0; v6 = t1; } // TRN(7,6)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t t0 = vzip1q_s32(v7, v6); int32x4_t t1 = vzip2q_s32(v7, v6); v7 = t0; v6 = t1; } // ZIP(7,6)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t t = v7; v7 = v4; v4 = t; } // SWAP_REG(7,4)
    { int32x4_t t0 = vzip1q_s32(v2, v3); int32x4_t t1 = vzip2q_s32(v2, v3); v2 = t0; v3 = t1; } // ZIP(2,3)
    { int32x4_t t = v6; v6 = v5; v5 = t; } // SWAP_REG(6,5)
}

__attribute__((always_inline)) static inline void merge32_ml_62ops_18cyc_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    merge32_ml_62ops_18cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

__attribute__((noinline)) void merge32_ml_62ops_18cyc_1c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    merge32_ml_62ops_18cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

// Generated ARM64 NEON sorting network: merge32_ml_66ops_18cyc_0c (N=32, type=int32_t, asc, exact_neon_ops=66, m2_latency_cycles=18, const_tables=0, comparators=68)
__attribute__((always_inline)) static inline void merge32_ml_66ops_18cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    (void)v4;
    (void)v5;
    (void)v6;
    (void)v7;
    v7 = vrev64q_s32(v7); // REV64(7)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    v2 = vextq_s32(v2, v2, 2); // EXT2(2)
    { int32x4_t t = v3; v3 = v4; v4 = t; } // SWAP_REG(3,4)
    v3 = vrev64q_s32(v3); // REV64(3)
    v6 = vrev64q_s32(v6); // REV64(6)
    v5 = vrev64q_s32(v5); // REV64(5)
    { int32x4_t t = v5; v5 = v6; v6 = t; } // SWAP_REG(5,6)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v7); int64x2_t lb = vreinterpretq_s64_s32(v6); v7 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v6 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(7,6)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int64x2_t la = vreinterpretq_s64_s32(v5); int64x2_t lb = vreinterpretq_s64_s32(v4); v5 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v4 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(5,4)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t t0 = vtrn1q_s32(v7, v6); int32x4_t t1 = vtrn2q_s32(v7, v6); v7 = t0; v6 = t1; } // TRN(7,6)
    { int32x4_t lo = vminq_s32(v7, v6); int32x4_t hi = vmaxq_s32(v7, v6); v7 = lo; v6 = hi; } // CAS(7,6)
    { int32x4_t t0 = vtrn1q_s32(v5, v4); int32x4_t t1 = vtrn2q_s32(v5, v4); v5 = t0; v4 = t1; } // TRN(5,4)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t t0 = vzip1q_s32(v7, v6); int32x4_t t1 = vzip2q_s32(v7, v6); v7 = t0; v6 = t1; } // ZIP(7,6)
    { int32x4_t t0 = vzip1q_s32(v2, v3); int32x4_t t1 = vzip2q_s32(v2, v3); v2 = t0; v3 = t1; } // ZIP(2,3)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t t0 = vzip1q_s32(v5, v4); int32x4_t t1 = vzip2q_s32(v5, v4); v5 = t0; v4 = t1; } // ZIP(5,4)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t t = v4; v4 = v7; v7 = t; } // SWAP_REG(4,7)
    { int32x4_t t = v6; v6 = v5; v5 = t; } // SWAP_REG(6,5)
}

__attribute__((always_inline)) static inline void merge32_ml_66ops_18cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    merge32_ml_66ops_18cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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

__attribute__((noinline)) void merge32_ml_66ops_18cyc_0c_abi(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    int32x4_t v4 = vld1q_s32(p + 16);
    int32x4_t v5 = vld1q_s32(p + 20);
    int32x4_t v6 = vld1q_s32(p + 24);
    int32x4_t v7 = vld1q_s32(p + 28);
    merge32_ml_66ops_18cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7);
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
