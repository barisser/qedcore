#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Generated ARM64 NEON sorting network: sort8_ml_22ops_24cyc_0c (N=8, exact_neon_ops=22, m2_latency_cycles=24, const_tables=0, comparators=24)
__attribute__((always_inline)) static inline void sort8_ml_22ops_24cyc_0c_regs(int32x4_t& v0, int32x4_t& v1) {
    (void)v0;
    (void)v1;
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    v0 = vextq_s32(v0, v0, 3); // EXT3(0)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    { int64x2_t la = vreinterpretq_s64_s32(v1); int64x2_t lb = vreinterpretq_s64_s32(v0); v1 = vreinterpretq_s32_s64(vtrn1q_s64(la, lb)); v0 = vreinterpretq_s32_s64(vtrn2q_s64(la, lb)); } // TRN64(1,0)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vtrn1q_s32(v0, v1); int32x4_t t1 = vtrn2q_s32(v0, v1); v0 = t0; v1 = t1; } // TRN(0,1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    v0 = vextq_s32(v0, v0, 1); // EXT1(0)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    { int32x4_t na = vextq_s32(v1, v0, 3); int32x4_t nb = vcopyq_laneq_s32(v1, 3, v0, 3); v1 = na; v0 = nb; } // SHIFT_JOIN_HI(1,0)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
}

__attribute__((always_inline)) static inline void sort8_ml_22ops_24cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    sort8_ml_22ops_24cyc_0c_regs(v0, v1);
    asm volatile("" : "+w"(v0), "+w"(v1)); // prevent clang InterleavedAccess st2.2s regression
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
}

__attribute__((noinline)) int32x4x2_t sort8_ml_22ops_24cyc_0c_abi(int32x4x2_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    sort8_ml_22ops_24cyc_0c_regs(v0, v1);
    return {v0, v1};
}

} // namespace discovered
