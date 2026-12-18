#pragma once
#include <immintrin.h>
#include <cstdint>

// Auto-generated x86-64 AVX-512 merge16 header
// Exhaustively verified over all 81 (merge16) / 625 (merge4x4_16) 0-1 inputs + 200k int32!

__attribute__((noinline))
__m512i merge16_avx512_bitonic_4stage(__m512i v) {
    // Stage 1: vpermd (8 comps, lat=5c, zmm_const=1)
    {
        const __m512i idx = _mm512_setr_epi32(15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0);
        __m512i p = _mm512_permutexvar_epi32(idx, v);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xFF00u, v, p);
    }
    // Stage 2: vshufi32x4 (8 comps, lat=5c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_i32x4(v, v, 0xB1);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xF0F0u, v, p);
    }
    // Stage 3: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0x4E));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xCCCCu, v, p);
    }
    // Stage 4: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0xB1));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xAAAAu, v, p);
    }
    return v;
}

__attribute__((noinline))
__m512i merge16_avx512_oddeven_4stage(__m512i v) {
    // Stage 1: vshufi32x4 (8 comps, lat=5c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_i32x4(v, v, 0x4E);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xFF00u, v, p);
    }
    // Stage 2: vshufi32x4 (4 comps, lat=5c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_i32x4(v, v, 0xD8);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0x0F00u, v, p);
    }
    // Stage 3: vpermd (6 comps, lat=5c, zmm_const=1)
    {
        const __m512i idx = _mm512_setr_epi32(0,1,4,5,2,3,8,9,6,7,12,13,10,11,14,15);
        __m512i p = _mm512_permutexvar_epi32(idx, v);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0x3330u, v, p);
    }
    // Stage 4: vpermd (7 comps, lat=5c, zmm_const=1)
    {
        const __m512i idx = _mm512_setr_epi32(0,2,1,4,3,6,5,8,7,10,9,12,11,14,13,15);
        __m512i p = _mm512_permutexvar_epi32(idx, v);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0x5554u, v, p);
    }
    return v;
}

__attribute__((noinline))
__m512i merge4x4_16_avx512_bitonic_7stage(__m512i v) {
    // Stage 1: vpermd (8 comps, lat=5c, zmm_const=1)
    {
        const __m512i idx = _mm512_setr_epi32(7,6,5,4,3,2,1,0,15,14,13,12,11,10,9,8);
        __m512i p = _mm512_permutexvar_epi32(idx, v);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xF0F0u, v, p);
    }
    // Stage 2: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0x4E));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xCCCCu, v, p);
    }
    // Stage 3: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0xB1));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xAAAAu, v, p);
    }
    // Stage 4: vpermd (8 comps, lat=5c, zmm_const=1)
    {
        const __m512i idx = _mm512_setr_epi32(15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0);
        __m512i p = _mm512_permutexvar_epi32(idx, v);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xFF00u, v, p);
    }
    // Stage 5: vshufi32x4 (8 comps, lat=5c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_i32x4(v, v, 0xB1);
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xF0F0u, v, p);
    }
    // Stage 6: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0x4E));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xCCCCu, v, p);
    }
    // Stage 7: vpshufd (8 comps, lat=3c, zmm_const=0)
    {
        __m512i p = _mm512_shuffle_epi32(v, static_cast<_MM_PERM_ENUM>(0xB1));
        __m512i lo = _mm512_min_epi32(v, p);
        v = _mm512_mask_max_epi32(lo, 0xAAAAu, v, p);
    }
    return v;
}

