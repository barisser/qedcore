#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Formally SAT-proven UNSAT over ALL 2^64 inputs in 214.2 ms (CaDiCaL 1.9.5)
// Generated ARM64 NEON sorting network: sort64_ml_376ops_54cyc_1c (N=64, type=int32_t, asc, exact_neon_ops=376, m2_latency_cycles=54, const_tables=1, comparators=592)
__attribute__((always_inline)) static inline void sort64_ml_376ops_54cyc_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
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
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v15, v12); int32x4_t hi = vmaxq_s32(v15, v12); v15 = lo; v12 = hi; } // CAS(15,12)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v10); int32x4_t hi = vmaxq_s32(v0, v10); v0 = lo; v10 = hi; } // CAS(0,10)
    { int32x4_t lo = vminq_s32(v2, v8); int32x4_t hi = vmaxq_s32(v2, v8); v2 = lo; v8 = hi; } // CAS(2,8)
    { int32x4_t lo = vminq_s32(v3, v9); int32x4_t hi = vmaxq_s32(v3, v9); v3 = lo; v9 = hi; } // CAS(3,9)
    { int32x4_t lo = vminq_s32(v1, v11); int32x4_t hi = vmaxq_s32(v1, v11); v1 = lo; v11 = hi; } // CAS(1,11)
    { int32x4_t lo = vminq_s32(v7, v13); int32x4_t hi = vmaxq_s32(v7, v13); v7 = lo; v13 = hi; } // CAS(7,13)
    { int32x4_t lo = vminq_s32(v5, v15); int32x4_t hi = vmaxq_s32(v5, v15); v5 = lo; v15 = hi; } // CAS(5,15)
    { int32x4_t lo = vminq_s32(v4, v14); int32x4_t hi = vmaxq_s32(v4, v14); v4 = lo; v14 = hi; } // CAS(4,14)
    { int32x4_t lo = vminq_s32(v6, v12); int32x4_t hi = vmaxq_s32(v6, v12); v6 = lo; v12 = hi; } // CAS(6,12)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v13); int32x4_t hi = vmaxq_s32(v1, v13); v1 = lo; v13 = hi; } // CAS(1,13)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v6, v11); int32x4_t hi = vmaxq_s32(v6, v11); v6 = lo; v11 = hi; } // CAS(6,11)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v7, v10); int32x4_t hi = vmaxq_s32(v7, v10); v7 = lo; v10 = hi; } // CAS(7,10)
    { int32x4_t lo = vminq_s32(v2, v7); int32x4_t hi = vmaxq_s32(v2, v7); v2 = lo; v7 = hi; } // CAS(2,7)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v3, v10); int32x4_t hi = vmaxq_s32(v3, v10); v3 = lo; v10 = hi; } // CAS(3,10)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v6, v13); int32x4_t hi = vmaxq_s32(v6, v13); v6 = lo; v13 = hi; } // CAS(6,13)
    { int32x4_t lo = vminq_s32(v4, v10); int32x4_t hi = vmaxq_s32(v4, v10); v4 = lo; v10 = hi; } // CAS(4,10)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    v2 = vrev64q_s32(v2); // REV64(2)
    v1 = vrev64q_s32(v1); // REV64(1)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v8 = vrev64q_s32(v8); // REV64(8)
    v11 = vrev64q_s32(v11); // REV64(11)
    v15 = vrev64q_s32(v15); // REV64(15)
    v12 = vrev64q_s32(v12); // REV64(12)
    { int32x4_t lo = vminq_s32(v0, v12); int32x4_t hi = vmaxq_s32(v0, v12); v0 = lo; v12 = hi; } // CAS(0,12)
    { int32x4_t lo = vminq_s32(v2, v14); int32x4_t hi = vmaxq_s32(v2, v14); v2 = lo; v14 = hi; } // CAS(2,14)
    { int32x4_t lo = vminq_s32(v3, v15); int32x4_t hi = vmaxq_s32(v3, v15); v3 = lo; v15 = hi; } // CAS(3,15)
    { int32x4_t lo = vminq_s32(v1, v13); int32x4_t hi = vmaxq_s32(v1, v13); v1 = lo; v13 = hi; } // CAS(1,13)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v0, v6); int32x4_t hi = vmaxq_s32(v0, v6); v0 = lo; v6 = hi; } // CAS(0,6)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v12, v10); int32x4_t hi = vmaxq_s32(v12, v10); v12 = lo; v10 = hi; } // CAS(12,10)
    { int32x4_t lo = vminq_s32(v14, v8); int32x4_t hi = vmaxq_s32(v14, v8); v14 = lo; v8 = hi; } // CAS(14,8)
    { int32x4_t lo = vminq_s32(v15, v9); int32x4_t hi = vmaxq_s32(v15, v9); v15 = lo; v9 = hi; } // CAS(15,9)
    { int32x4_t lo = vminq_s32(v13, v11); int32x4_t hi = vmaxq_s32(v13, v11); v13 = lo; v11 = hi; } // CAS(13,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v9, v8); int32x4_t hi = vmaxq_s32(v9, v8); v9 = lo; v8 = hi; } // CAS(9,8)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v11, v8); int32x4_t hi = vmaxq_s32(v11, v8); v11 = lo; v8 = hi; } // CAS(11,8)
    { int32x4_t t0 = vtrn1q_s32(v0, v3); int32x4_t t1 = vtrn2q_s32(v0, v3); v0 = t0; v3 = t1; } // TRN(0,3)
    { int32x4_t t0 = vtrn1q_s32(v1, v2); int32x4_t t1 = vtrn2q_s32(v1, v2); v1 = t0; v2 = t1; } // TRN(1,2)
    { int32x4_t t0 = vtrn1q_s32(v6, v5); int32x4_t t1 = vtrn2q_s32(v6, v5); v6 = t0; v5 = t1; } // TRN(6,5)
    { int32x4_t t0 = vtrn1q_s32(v7, v4); int32x4_t t1 = vtrn2q_s32(v7, v4); v7 = t0; v4 = t1; } // TRN(7,4)
    { int32x4_t t0 = vtrn1q_s32(v12, v15); int32x4_t t1 = vtrn2q_s32(v12, v15); v12 = t0; v15 = t1; } // TRN(12,15)
    { int32x4_t t0 = vtrn1q_s32(v13, v14); int32x4_t t1 = vtrn2q_s32(v13, v14); v13 = t0; v14 = t1; } // TRN(13,14)
    { int32x4_t t0 = vtrn1q_s32(v10, v9); int32x4_t t1 = vtrn2q_s32(v10, v9); v10 = t0; v9 = t1; } // TRN(10,9)
    { int32x4_t t0 = vtrn1q_s32(v11, v8); int32x4_t t1 = vtrn2q_s32(v11, v8); v11 = t0; v8 = t1; } // TRN(11,8)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v11, v8); int32x4_t hi = vmaxq_s32(v11, v8); v11 = lo; v8 = hi; } // CAS(11,8)
    v3 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v3), tbl_k83)); // TBL1(3,23)
    v2 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v2), tbl_k83)); // TBL1(2,23)
    v5 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v5), tbl_k83)); // TBL1(5,23)
    v4 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v4), tbl_k83)); // TBL1(4,23)
    v15 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v15), tbl_k83)); // TBL1(15,23)
    v14 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v14), tbl_k83)); // TBL1(14,23)
    v9 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v9), tbl_k83)); // TBL1(9,23)
    v8 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v8), tbl_k83)); // TBL1(8,23)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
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

__attribute__((always_inline)) static inline void sort64_ml_376ops_54cyc_1c(int32_t* __restrict p) {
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
    sort64_ml_376ops_54cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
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

__attribute__((noinline)) void sort64_ml_376ops_54cyc_1c_abi(int32_t* __restrict p) {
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
    sort64_ml_376ops_54cyc_1c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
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

// Formally SAT-proven UNSAT over ALL 2^64 inputs in 172.8 ms (CaDiCaL 1.9.5)
// Generated ARM64 NEON sorting network: sort64_ml_384ops_54cyc_0c (N=64, type=int32_t, asc, exact_neon_ops=384, m2_latency_cycles=54, const_tables=0, comparators=592)
__attribute__((always_inline)) static inline void sort64_ml_384ops_54cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3, int32x4_t& v4, int32x4_t& v5, int32x4_t& v6, int32x4_t& v7, int32x4_t& v8, int32x4_t& v9, int32x4_t& v10, int32x4_t& v11, int32x4_t& v12, int32x4_t& v13, int32x4_t& v14, int32x4_t& v15) {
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
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v7, v5); int32x4_t hi = vmaxq_s32(v7, v5); v7 = lo; v5 = hi; } // CAS(7,5)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
    { int32x4_t lo = vminq_s32(v14, v12); int32x4_t hi = vmaxq_s32(v14, v12); v14 = lo; v12 = hi; } // CAS(14,12)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v5, v6); int32x4_t hi = vmaxq_s32(v5, v6); v5 = lo; v6 = hi; } // CAS(5,6)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v8, v11); int32x4_t hi = vmaxq_s32(v8, v11); v8 = lo; v11 = hi; } // CAS(8,11)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v15, v12); int32x4_t hi = vmaxq_s32(v15, v12); v15 = lo; v12 = hi; } // CAS(15,12)
    { int32x4_t lo = vminq_s32(v0, v7); int32x4_t hi = vmaxq_s32(v0, v7); v0 = lo; v7 = hi; } // CAS(0,7)
    { int32x4_t lo = vminq_s32(v2, v5); int32x4_t hi = vmaxq_s32(v2, v5); v2 = lo; v5 = hi; } // CAS(2,5)
    { int32x4_t lo = vminq_s32(v3, v4); int32x4_t hi = vmaxq_s32(v3, v4); v3 = lo; v4 = hi; } // CAS(3,4)
    { int32x4_t lo = vminq_s32(v1, v6); int32x4_t hi = vmaxq_s32(v1, v6); v1 = lo; v6 = hi; } // CAS(1,6)
    { int32x4_t lo = vminq_s32(v10, v13); int32x4_t hi = vmaxq_s32(v10, v13); v10 = lo; v13 = hi; } // CAS(10,13)
    { int32x4_t lo = vminq_s32(v8, v15); int32x4_t hi = vmaxq_s32(v8, v15); v8 = lo; v15 = hi; } // CAS(8,15)
    { int32x4_t lo = vminq_s32(v9, v14); int32x4_t hi = vmaxq_s32(v9, v14); v9 = lo; v14 = hi; } // CAS(9,14)
    { int32x4_t lo = vminq_s32(v11, v12); int32x4_t hi = vmaxq_s32(v11, v12); v11 = lo; v12 = hi; } // CAS(11,12)
    { int32x4_t lo = vminq_s32(v0, v10); int32x4_t hi = vmaxq_s32(v0, v10); v0 = lo; v10 = hi; } // CAS(0,10)
    { int32x4_t lo = vminq_s32(v2, v8); int32x4_t hi = vmaxq_s32(v2, v8); v2 = lo; v8 = hi; } // CAS(2,8)
    { int32x4_t lo = vminq_s32(v3, v9); int32x4_t hi = vmaxq_s32(v3, v9); v3 = lo; v9 = hi; } // CAS(3,9)
    { int32x4_t lo = vminq_s32(v1, v11); int32x4_t hi = vmaxq_s32(v1, v11); v1 = lo; v11 = hi; } // CAS(1,11)
    { int32x4_t lo = vminq_s32(v7, v13); int32x4_t hi = vmaxq_s32(v7, v13); v7 = lo; v13 = hi; } // CAS(7,13)
    { int32x4_t lo = vminq_s32(v5, v15); int32x4_t hi = vmaxq_s32(v5, v15); v5 = lo; v15 = hi; } // CAS(5,15)
    { int32x4_t lo = vminq_s32(v4, v14); int32x4_t hi = vmaxq_s32(v4, v14); v4 = lo; v14 = hi; } // CAS(4,14)
    { int32x4_t lo = vminq_s32(v6, v12); int32x4_t hi = vmaxq_s32(v6, v12); v6 = lo; v12 = hi; } // CAS(6,12)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v1, v13); int32x4_t hi = vmaxq_s32(v1, v13); v1 = lo; v13 = hi; } // CAS(1,13)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v6, v11); int32x4_t hi = vmaxq_s32(v6, v11); v6 = lo; v11 = hi; } // CAS(6,11)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v7, v10); int32x4_t hi = vmaxq_s32(v7, v10); v7 = lo; v10 = hi; } // CAS(7,10)
    { int32x4_t lo = vminq_s32(v2, v7); int32x4_t hi = vmaxq_s32(v2, v7); v2 = lo; v7 = hi; } // CAS(2,7)
    { int32x4_t lo = vminq_s32(v6, v15); int32x4_t hi = vmaxq_s32(v6, v15); v6 = lo; v15 = hi; } // CAS(6,15)
    { int32x4_t lo = vminq_s32(v3, v10); int32x4_t hi = vmaxq_s32(v3, v10); v3 = lo; v10 = hi; } // CAS(3,10)
    { int32x4_t lo = vminq_s32(v11, v14); int32x4_t hi = vmaxq_s32(v11, v14); v11 = lo; v14 = hi; } // CAS(11,14)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v1, v10); int32x4_t hi = vmaxq_s32(v1, v10); v1 = lo; v10 = hi; } // CAS(1,10)
    { int32x4_t lo = vminq_s32(v6, v13); int32x4_t hi = vmaxq_s32(v6, v13); v6 = lo; v13 = hi; } // CAS(6,13)
    { int32x4_t lo = vminq_s32(v4, v10); int32x4_t hi = vmaxq_s32(v4, v10); v4 = lo; v10 = hi; } // CAS(4,10)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v6, v8); int32x4_t hi = vmaxq_s32(v6, v8); v6 = lo; v8 = hi; } // CAS(6,8)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v8, v9); int32x4_t hi = vmaxq_s32(v8, v9); v8 = lo; v9 = hi; } // CAS(8,9)
    { int32x4_t lo = vminq_s32(v11, v13); int32x4_t hi = vmaxq_s32(v11, v13); v11 = lo; v13 = hi; } // CAS(11,13)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v10, v8); int32x4_t hi = vmaxq_s32(v10, v8); v10 = lo; v8 = hi; } // CAS(10,8)
    v2 = vrev64q_s32(v2); // REV64(2)
    v1 = vrev64q_s32(v1); // REV64(1)
    v5 = vrev64q_s32(v5); // REV64(5)
    v6 = vrev64q_s32(v6); // REV64(6)
    v8 = vrev64q_s32(v8); // REV64(8)
    v11 = vrev64q_s32(v11); // REV64(11)
    v15 = vrev64q_s32(v15); // REV64(15)
    v12 = vrev64q_s32(v12); // REV64(12)
    { int32x4_t lo = vminq_s32(v0, v12); int32x4_t hi = vmaxq_s32(v0, v12); v0 = lo; v12 = hi; } // CAS(0,12)
    { int32x4_t lo = vminq_s32(v2, v14); int32x4_t hi = vmaxq_s32(v2, v14); v2 = lo; v14 = hi; } // CAS(2,14)
    { int32x4_t lo = vminq_s32(v3, v15); int32x4_t hi = vmaxq_s32(v3, v15); v3 = lo; v15 = hi; } // CAS(3,15)
    { int32x4_t lo = vminq_s32(v1, v13); int32x4_t hi = vmaxq_s32(v1, v13); v1 = lo; v13 = hi; } // CAS(1,13)
    { int32x4_t lo = vminq_s32(v7, v11); int32x4_t hi = vmaxq_s32(v7, v11); v7 = lo; v11 = hi; } // CAS(7,11)
    { int32x4_t lo = vminq_s32(v5, v9); int32x4_t hi = vmaxq_s32(v5, v9); v5 = lo; v9 = hi; } // CAS(5,9)
    { int32x4_t lo = vminq_s32(v4, v8); int32x4_t hi = vmaxq_s32(v4, v8); v4 = lo; v8 = hi; } // CAS(4,8)
    { int32x4_t lo = vminq_s32(v6, v10); int32x4_t hi = vmaxq_s32(v6, v10); v6 = lo; v10 = hi; } // CAS(6,10)
    { int32x4_t lo = vminq_s32(v0, v6); int32x4_t hi = vmaxq_s32(v0, v6); v0 = lo; v6 = hi; } // CAS(0,6)
    { int32x4_t lo = vminq_s32(v2, v4); int32x4_t hi = vmaxq_s32(v2, v4); v2 = lo; v4 = hi; } // CAS(2,4)
    { int32x4_t lo = vminq_s32(v3, v5); int32x4_t hi = vmaxq_s32(v3, v5); v3 = lo; v5 = hi; } // CAS(3,5)
    { int32x4_t lo = vminq_s32(v1, v7); int32x4_t hi = vmaxq_s32(v1, v7); v1 = lo; v7 = hi; } // CAS(1,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v5, v4); int32x4_t hi = vmaxq_s32(v5, v4); v5 = lo; v4 = hi; } // CAS(5,4)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v12, v10); int32x4_t hi = vmaxq_s32(v12, v10); v12 = lo; v10 = hi; } // CAS(12,10)
    { int32x4_t lo = vminq_s32(v14, v8); int32x4_t hi = vmaxq_s32(v14, v8); v14 = lo; v8 = hi; } // CAS(14,8)
    { int32x4_t lo = vminq_s32(v15, v9); int32x4_t hi = vmaxq_s32(v15, v9); v15 = lo; v9 = hi; } // CAS(15,9)
    { int32x4_t lo = vminq_s32(v13, v11); int32x4_t hi = vmaxq_s32(v13, v11); v13 = lo; v11 = hi; } // CAS(13,11)
    { int32x4_t lo = vminq_s32(v12, v13); int32x4_t hi = vmaxq_s32(v12, v13); v12 = lo; v13 = hi; } // CAS(12,13)
    { int32x4_t lo = vminq_s32(v15, v14); int32x4_t hi = vmaxq_s32(v15, v14); v15 = lo; v14 = hi; } // CAS(15,14)
    { int32x4_t lo = vminq_s32(v10, v11); int32x4_t hi = vmaxq_s32(v10, v11); v10 = lo; v11 = hi; } // CAS(10,11)
    { int32x4_t lo = vminq_s32(v9, v8); int32x4_t hi = vmaxq_s32(v9, v8); v9 = lo; v8 = hi; } // CAS(9,8)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v11, v8); int32x4_t hi = vmaxq_s32(v11, v8); v11 = lo; v8 = hi; } // CAS(11,8)
    { int32x4_t t0 = vtrn1q_s32(v0, v3); int32x4_t t1 = vtrn2q_s32(v0, v3); v0 = t0; v3 = t1; } // TRN(0,3)
    { int32x4_t t0 = vtrn1q_s32(v1, v2); int32x4_t t1 = vtrn2q_s32(v1, v2); v1 = t0; v2 = t1; } // TRN(1,2)
    { int32x4_t t0 = vtrn1q_s32(v6, v5); int32x4_t t1 = vtrn2q_s32(v6, v5); v6 = t0; v5 = t1; } // TRN(6,5)
    { int32x4_t t0 = vtrn1q_s32(v7, v4); int32x4_t t1 = vtrn2q_s32(v7, v4); v7 = t0; v4 = t1; } // TRN(7,4)
    { int32x4_t t0 = vtrn1q_s32(v12, v15); int32x4_t t1 = vtrn2q_s32(v12, v15); v12 = t0; v15 = t1; } // TRN(12,15)
    { int32x4_t t0 = vtrn1q_s32(v13, v14); int32x4_t t1 = vtrn2q_s32(v13, v14); v13 = t0; v14 = t1; } // TRN(13,14)
    { int32x4_t t0 = vtrn1q_s32(v10, v9); int32x4_t t1 = vtrn2q_s32(v10, v9); v10 = t0; v9 = t1; } // TRN(10,9)
    { int32x4_t t0 = vtrn1q_s32(v11, v8); int32x4_t t1 = vtrn2q_s32(v11, v8); v11 = t0; v8 = t1; } // TRN(11,8)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v6, v5); int32x4_t hi = vmaxq_s32(v6, v5); v6 = lo; v5 = hi; } // CAS(6,5)
    { int32x4_t lo = vminq_s32(v7, v4); int32x4_t hi = vmaxq_s32(v7, v4); v7 = lo; v4 = hi; } // CAS(7,4)
    { int32x4_t lo = vminq_s32(v12, v15); int32x4_t hi = vmaxq_s32(v12, v15); v12 = lo; v15 = hi; } // CAS(12,15)
    { int32x4_t lo = vminq_s32(v13, v14); int32x4_t hi = vmaxq_s32(v13, v14); v13 = lo; v14 = hi; } // CAS(13,14)
    { int32x4_t lo = vminq_s32(v10, v9); int32x4_t hi = vmaxq_s32(v10, v9); v10 = lo; v9 = hi; } // CAS(10,9)
    { int32x4_t lo = vminq_s32(v11, v8); int32x4_t hi = vmaxq_s32(v11, v8); v11 = lo; v8 = hi; } // CAS(11,8)
    v3 = vrev64q_s32(v3); // REV64(3)
    v11 = vextq_s32(v11, v11, 2); // EXT2(11)
    v2 = vrev64q_s32(v2); // REV64(2)
    v10 = vextq_s32(v10, v10, 2); // EXT2(10)
    v5 = vrev64q_s32(v5); // REV64(5)
    v13 = vextq_s32(v13, v13, 2); // EXT2(13)
    v4 = vrev64q_s32(v4); // REV64(4)
    v12 = vextq_s32(v12, v12, 2); // EXT2(12)
    v15 = vrev64q_s32(v15); // REV64(15)
    v7 = vextq_s32(v7, v7, 2); // EXT2(7)
    v14 = vrev64q_s32(v14); // REV64(14)
    v6 = vextq_s32(v6, v6, 2); // EXT2(6)
    v9 = vrev64q_s32(v9); // REV64(9)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    v8 = vrev64q_s32(v8); // REV64(8)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    { int32x4_t lo = vminq_s32(v0, v8); int32x4_t hi = vmaxq_s32(v0, v8); v0 = lo; v8 = hi; } // CAS(0,8)
    { int32x4_t lo = vminq_s32(v3, v11); int32x4_t hi = vmaxq_s32(v3, v11); v3 = lo; v11 = hi; } // CAS(3,11)
    { int32x4_t lo = vminq_s32(v1, v9); int32x4_t hi = vmaxq_s32(v1, v9); v1 = lo; v9 = hi; } // CAS(1,9)
    { int32x4_t lo = vminq_s32(v2, v10); int32x4_t hi = vmaxq_s32(v2, v10); v2 = lo; v10 = hi; } // CAS(2,10)
    { int32x4_t lo = vminq_s32(v6, v14); int32x4_t hi = vmaxq_s32(v6, v14); v6 = lo; v14 = hi; } // CAS(6,14)
    { int32x4_t lo = vminq_s32(v5, v13); int32x4_t hi = vmaxq_s32(v5, v13); v5 = lo; v13 = hi; } // CAS(5,13)
    { int32x4_t lo = vminq_s32(v7, v15); int32x4_t hi = vmaxq_s32(v7, v15); v7 = lo; v15 = hi; } // CAS(7,15)
    { int32x4_t lo = vminq_s32(v4, v12); int32x4_t hi = vmaxq_s32(v4, v12); v4 = lo; v12 = hi; } // CAS(4,12)
    { int32x4_t lo = vminq_s32(v0, v4); int32x4_t hi = vmaxq_s32(v0, v4); v0 = lo; v4 = hi; } // CAS(0,4)
    { int32x4_t lo = vminq_s32(v3, v7); int32x4_t hi = vmaxq_s32(v3, v7); v3 = lo; v7 = hi; } // CAS(3,7)
    { int32x4_t lo = vminq_s32(v1, v5); int32x4_t hi = vmaxq_s32(v1, v5); v1 = lo; v5 = hi; } // CAS(1,5)
    { int32x4_t lo = vminq_s32(v2, v6); int32x4_t hi = vmaxq_s32(v2, v6); v2 = lo; v6 = hi; } // CAS(2,6)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v4, v6); int32x4_t hi = vmaxq_s32(v4, v6); v4 = lo; v6 = hi; } // CAS(4,6)
    { int32x4_t lo = vminq_s32(v5, v7); int32x4_t hi = vmaxq_s32(v5, v7); v5 = lo; v7 = hi; } // CAS(5,7)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v4, v5); int32x4_t hi = vmaxq_s32(v4, v5); v4 = lo; v5 = hi; } // CAS(4,5)
    { int32x4_t lo = vminq_s32(v6, v7); int32x4_t hi = vmaxq_s32(v6, v7); v6 = lo; v7 = hi; } // CAS(6,7)
    { int32x4_t lo = vminq_s32(v8, v12); int32x4_t hi = vmaxq_s32(v8, v12); v8 = lo; v12 = hi; } // CAS(8,12)
    { int32x4_t lo = vminq_s32(v11, v15); int32x4_t hi = vmaxq_s32(v11, v15); v11 = lo; v15 = hi; } // CAS(11,15)
    { int32x4_t lo = vminq_s32(v9, v13); int32x4_t hi = vmaxq_s32(v9, v13); v9 = lo; v13 = hi; } // CAS(9,13)
    { int32x4_t lo = vminq_s32(v10, v14); int32x4_t hi = vmaxq_s32(v10, v14); v10 = lo; v14 = hi; } // CAS(10,14)
    { int32x4_t lo = vminq_s32(v8, v10); int32x4_t hi = vmaxq_s32(v8, v10); v8 = lo; v10 = hi; } // CAS(8,10)
    { int32x4_t lo = vminq_s32(v9, v11); int32x4_t hi = vmaxq_s32(v9, v11); v9 = lo; v11 = hi; } // CAS(9,11)
    { int32x4_t lo = vminq_s32(v12, v14); int32x4_t hi = vmaxq_s32(v12, v14); v12 = lo; v14 = hi; } // CAS(12,14)
    { int32x4_t lo = vminq_s32(v13, v15); int32x4_t hi = vmaxq_s32(v13, v15); v13 = lo; v15 = hi; } // CAS(13,15)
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

__attribute__((always_inline)) static inline void sort64_ml_384ops_54cyc_0c(int32_t* __restrict p) {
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
    sort64_ml_384ops_54cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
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

__attribute__((noinline)) void sort64_ml_384ops_54cyc_0c_abi(int32_t* __restrict p) {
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
    sort64_ml_384ops_54cyc_0c_regs(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15);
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

} // namespace discovered
