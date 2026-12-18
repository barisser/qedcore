#pragma once
#include <arm_neon.h>
#include <cstdint>

namespace discovered {

// Generated ARM64 NEON sorting network: sort16_ml_53ops_30cyc_2c (N=16, exact_neon_ops=53, m2_latency_cycles=30, const_tables=2, comparators=72)
__attribute__((always_inline)) static inline void sort16_ml_53ops_30cyc_2c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    alignas(16) static constexpr uint8_t kPermBytes_2107[16] = {12,13,14,15, 28,29,30,31, 0,1,2,3, 16,17,18,19};
    const uint8x16_t tbl_k2107 = vld1q_u8(kPermBytes_2107);
    alignas(16) static constexpr uint8_t kPermBytes_3241[16] = {4,5,6,7, 20,21,22,23, 8,9,10,11, 24,25,26,27};
    const uint8x16_t tbl_k3241 = vld1q_u8(kPermBytes_3241);
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v3, v0); int32x4_t hi = vmaxq_s32(v3, v0); v3 = lo; v0 = hi; } // CAS(3,0)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    { int32x4_t lo = vminq_s32(v2, v0); int32x4_t hi = vmaxq_s32(v2, v0); v2 = lo; v0 = hi; } // CAS(2,0)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    { int8x16x2_t pair = {vreinterpretq_s8_s32(v0), vreinterpretq_s8_s32(v2)}; v0 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k3241)); v2 = vreinterpretq_s32_s8(vqtbl2q_s8(pair, tbl_k2107)); } // TBL2(0,2,8122)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t t0 = vzip1q_s32(v3, v1); int32x4_t t1 = vzip2q_s32(v3, v1); v3 = t0; v1 = t1; } // ZIP(3,1)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    v0 = vextq_s32(v0, v0, 1); // EXT1(0)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v3 = vextq_s32(v3, v3, 3); // EXT3(3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
}

__attribute__((always_inline)) static inline void sort16_ml_53ops_30cyc_2c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    sort16_ml_53ops_30cyc_2c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t sort16_ml_53ops_30cyc_2c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    sort16_ml_53ops_30cyc_2c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

// Generated ARM64 NEON sorting network: sort16_ml_54ops_32cyc_0c (N=16, exact_neon_ops=54, m2_latency_cycles=32, const_tables=0, comparators=72)
__attribute__((always_inline)) static inline void sort16_ml_54ops_32cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v3, v0); int32x4_t hi = vmaxq_s32(v3, v0); v3 = lo; v0 = hi; } // CAS(3,0)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v2, v0); int32x4_t hi = vmaxq_s32(v2, v0); v2 = lo; v0 = hi; } // CAS(2,0)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    { int32x4_t t0 = vzip1q_s32(v0, v2); int32x4_t t1 = vzip2q_s32(v0, v2); v0 = t0; v2 = t1; } // ZIP(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t t0 = vzip1q_s32(v3, v1); int32x4_t t1 = vzip2q_s32(v3, v1); v3 = t0; v1 = t1; } // ZIP(3,1)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    v2 = vextq_s32(v2, v2, 2); // EXT2(2)
    v0 = vextq_s32(v0, v0, 3); // EXT3(0)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v3 = vextq_s32(v3, v3, 3); // EXT3(3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
}

__attribute__((always_inline)) static inline void sort16_ml_54ops_32cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    sort16_ml_54ops_32cyc_0c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t sort16_ml_54ops_32cyc_0c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    sort16_ml_54ops_32cyc_0c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

// Generated ARM64 NEON sorting network: sort16_ml_55ops_30cyc_0c (N=16, exact_neon_ops=55, m2_latency_cycles=30, const_tables=0, comparators=72)
__attribute__((always_inline)) static inline void sort16_ml_55ops_30cyc_0c_regs(int32x4_t& v0, int32x4_t& v1, int32x4_t& v2, int32x4_t& v3) {
    (void)v0;
    (void)v1;
    (void)v2;
    (void)v3;
    { int32x4_t lo = vminq_s32(v2, v1); int32x4_t hi = vmaxq_s32(v2, v1); v2 = lo; v1 = hi; } // CAS(2,1)
    { int32x4_t lo = vminq_s32(v3, v0); int32x4_t hi = vmaxq_s32(v3, v0); v3 = lo; v0 = hi; } // CAS(3,0)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v3 = vextq_s32(v3, v3, 2); // EXT2(3)
    { int32x4_t lo = vminq_s32(v2, v0); int32x4_t hi = vmaxq_s32(v2, v0); v2 = lo; v0 = hi; } // CAS(2,0)
    v0 = vextq_s32(v0, v0, 2); // EXT2(0)
    { int32x4_t lo = vminq_s32(v2, v3); int32x4_t hi = vmaxq_s32(v2, v3); v2 = lo; v3 = hi; } // CAS(2,3)
    { int32x4_t lo = vminq_s32(v1, v0); int32x4_t hi = vmaxq_s32(v1, v0); v1 = lo; v0 = hi; } // CAS(1,0)
    { int32x4_t t0 = vzip1q_s32(v0, v2); int32x4_t t1 = vzip2q_s32(v0, v2); v0 = t0; v2 = t1; } // ZIP(0,2)
    { int32x4_t t0 = vextq_s32(v2, v0, 2); int32x4_t t1 = vextq_s32(v0, v2, 2); v2 = t0; v0 = t1; } // EXT_PAIR(2,0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t t0 = vzip1q_s32(v3, v1); int32x4_t t1 = vzip2q_s32(v3, v1); v3 = t0; v1 = t1; } // ZIP(3,1)
    { int32x4_t lo = vminq_s32(v3, v1); int32x4_t hi = vmaxq_s32(v3, v1); v3 = lo; v1 = hi; } // CAS(3,1)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    v1 = vextq_s32(v1, v1, 2); // EXT2(1)
    v0 = vextq_s32(v0, v0, 1); // EXT1(0)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    v3 = vextq_s32(v3, v3, 3); // EXT3(3)
    { int32x4_t lo = vminq_s32(v0, v2); int32x4_t hi = vmaxq_s32(v0, v2); v0 = lo; v2 = hi; } // CAS(0,2)
    { int32x4_t lo = vminq_s32(v1, v3); int32x4_t hi = vmaxq_s32(v1, v3); v1 = lo; v3 = hi; } // CAS(1,3)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
    { int32x4_t lo = vminq_s32(v3, v2); int32x4_t hi = vmaxq_s32(v3, v2); v3 = lo; v2 = hi; } // CAS(3,2)
    { int32x4_t lo = vminq_s32(v0, v1); int32x4_t hi = vmaxq_s32(v0, v1); v0 = lo; v1 = hi; } // CAS(0,1)
    { int32x4_t t0 = vzip1q_s32(v3, v2); int32x4_t t1 = vzip2q_s32(v3, v2); v3 = t0; v2 = t1; } // ZIP(3,2)
    { int32x4_t t0 = vzip1q_s32(v0, v1); int32x4_t t1 = vzip2q_s32(v0, v1); v0 = t0; v1 = t1; } // ZIP(0,1)
}

__attribute__((always_inline)) static inline void sort16_ml_55ops_30cyc_0c(int32_t* __restrict p) {
    int32x4_t v0 = vld1q_s32(p + 0);
    int32x4_t v1 = vld1q_s32(p + 4);
    int32x4_t v2 = vld1q_s32(p + 8);
    int32x4_t v3 = vld1q_s32(p + 12);
    sort16_ml_55ops_30cyc_0c_regs(v0, v1, v2, v3);
    asm volatile("" : "+w"(v0), "+w"(v1), "+w"(v2), "+w"(v3));
    vst1q_s32(p + 0, v0);
    vst1q_s32(p + 4, v1);
    vst1q_s32(p + 8, v2);
    vst1q_s32(p + 12, v3);
}

__attribute__((noinline)) int32x4x4_t sort16_ml_55ops_30cyc_0c_abi(int32x4x4_t in) {
    int32x4_t v0 = in.val[0];
    int32x4_t v1 = in.val[1];
    int32x4_t v2 = in.val[2];
    int32x4_t v3 = in.val[3];
    sort16_ml_55ops_30cyc_0c_regs(v0, v1, v2, v3);
    return {v0, v1, v2, v3};
}

} // namespace discovered
