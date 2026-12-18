#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Generated ARM64 NEON sorting network: sort16_ml_54ops_32cyc_1c (N=16, exact_neon_ops=54, m2_latency_cycles=32, const_tables=1, comparators=68)
__attribute__((always_inline)) static inline void sort16_ml_54ops_32cyc_1c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    alignas(16) static constexpr uint8_t kPermBytes_23[16] = {12,13,14,15, 8,9,10,11, 4,5,6,7, 0,1,2,3};
    const uint8x16_t tbl_23 = vld1q_u8(kPermBytes_23);
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v2, v0); int32x4_t hi = vmaxq_s32(v2, v0); v2 = lo; v0 = hi; } // CAS(2,0)
    v3 = vrev64q_s32(v3); // REV64(3)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    v1 = vrev64q_s32(v1); // REV64(1)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v3, v2); int32x4_t t1 = vtrn2q_s32(v3, v2); v3 = t0; v2 = t1; } // TRN(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v1 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v1), tbl_23)); // TBL1(1,23)
    v2 = vreinterpretq_s32_s8(vqtbl1q_s8(vreinterpretq_s8_s32(v2), tbl_23)); // TBL1(2,23)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
}

__attribute__((always_inline)) static inline void sort16_ml_54ops_32cyc_1c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    sort16_ml_54ops_32cyc_1c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t sort16_ml_54ops_32cyc_1c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    sort16_ml_54ops_32cyc_1c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

// Generated ARM64 NEON sorting network: sort16_ml_56ops_32cyc_0c (N=16, exact_neon_ops=56, m2_latency_cycles=32, const_tables=0, comparators=68)
__attribute__((always_inline)) static inline void sort16_ml_56ops_32cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v2, v0); int32x4_t hi = vmaxq_s32(v2, v0); v2 = lo; v0 = hi; } // CAS(2,0)
    v3 = vrev64q_s32(v3); // REV64(3)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    v1 = vrev64q_s32(v1); // REV64(1)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t lo = vminq_s32(v0, v3); int32x4_t hi = vmaxq_s32(v0, v3); v0 = lo; v3 = hi; } // CAS(0,3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v3, v2); int32x4_t t1 = vtrn2q_s32(v3, v2); v3 = t0; v2 = t1; } // TRN(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v1 = vrev64q_s32(v1); // REV64(1)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    v2 = vrev64q_s32(v2); // REV64(2)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v1, v2); int32x4_t hi = vmaxq_s32(v1, v2); v1 = lo; v2 = hi; } // CAS(1,2)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int64x2_t la = vreinterpretq_s64_s32(v2); int64x2_t lb = vreinterpretq_s64_s32(v3); v2 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v3 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int64x2_t la = vreinterpretq_s64_s32(v0); int64x2_t lb = vreinterpretq_s64_s32(v1); v0 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v1 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(0,1)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t t0 = vtrn1q_s32(v2, v3); int32x4_t t1 = vtrn2q_s32(v2, v3); v2 = t0; v3 = t1; } // TRN(2,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
}

__attribute__((always_inline)) static inline void sort16_ml_56ops_32cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    sort16_ml_56ops_32cyc_0c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t sort16_ml_56ops_32cyc_0c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    sort16_ml_56ops_32cyc_0c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

} // namespace discovered
