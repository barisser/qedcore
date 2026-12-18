# Supplemental Verification Materials

Standalone verification archive for:

**Hardware-Aware SIMD and GPU Warp Sorting Networks via Exact 0--1 Inversion-Matrix Search, Zero-Shuffle Odd-Even Reduction, and SAT-Verified CEGAR**  
Andrew Barisser (`barisser@alum.mit.edu`)

This archive contains strictly the evidence-only artifacts needed to independently verify every formal proof, emitted SIMD/SIMT sorting and merging network, disassembly/SASS audit, and real silicon benchmark table reported in the manuscript.

## Directory Layout

- `verify_networks.py`: Standalone Python verifier running:
  - **Stage 1:** Exact bit-parallel 0--1 Principle verification for all ARM64 NEON `sort8` ($2^8 = 256$), `sort16` ($2^{16} = 65{,}536$), `merge16` ($81$), and `merge32` ($289$) IR schedules, plus op/cycle/constant accounting and backward `SWAP_REG` rename-elimination invariance.
  - **Stage 2:** Formal Tseitin CNF SAT (`UNSAT`) verification via CaDiCaL 1.9.5 (`python-sat`) across 17 schedules covering all $2^{32}$ (NEON `sort32` incl. 1c/0c 196-cmp Double Odd-Even, GPU warp `sort32`), $2^{64}$ (NEON `sort64` incl. all four 1c/0c 536/540-cmp Double Odd-Even, 564-cmp hybrid, and 596-cmp deterministic schedules), and $2^{16}$ (AVX-512 `sort16`, GPU warp `sort16`) binary inputs.
  - **Stage 3:** Automated parity check against all four archived disassembly summaries including `disasm_sort64_deep.txt` (`0` hidden vector moves, `0` stack spills across all shipped kernels), structural C++ header CAS counts across 20 emitted kernels, 5-seed ablation JSON, unified 15-trial IQR logs, and cloud silicon logs (Intel Xeon Sapphire Rapids, NVIDIA A100, NVIDIA H200).
  - **Stage 4 (`--silicon`, optional on ARM64):** Compiles and executes all 20 primary discovered `int32` NEON C++ headers plus all `uint32` and NaN-free `float32` kernels in `discovered_multitype.hpp` natively across exhaustive 0--1 inputs, randomized 32-bit arrays, and IEEE-754 `float32` signed-zero (`-0.0f`/`+0.0f`), `+/-inf`, and subnormal preservation.
- `networks/`: Closed-form IR schedules (`.ir.txt`, `.json`), standalone header-only C++/CUDA implementations (`discovered_*.hpp`, `sort32_breakthrough_variants.hpp`, `sort64_comparison_variants.hpp`, `generated_avx512_*.hpp`, `generated_gpu_warp_sort.cuh`), cross-compiled Ice Lake AVX-512 assembly (`avx512_sort16_icl.s`, `avx512_merge16_icl.s`), and single-command cloud silicon verification/benchmark kits (`bench_cloud_avx512.cpp`, `bench_cloud_cuda.cu`, `README_CLOUD.md`).
- `data/`: Archived raw benchmark logs (`bench_results.txt`, `bench_v2_results.txt`, `bench_v3_results.txt`, `vqsort_scaling_results.txt`, `bench_sota_results.txt`, `bench_sort64_deep_results.txt`), real cloud silicon logs (`cloud_avx512_intel.txt`, `cloud_avx512_upstream_x86simdsort.txt`, `cloud_a100_cuda.txt`, `cloud_h200_cuda.txt`), disassembly audit tables (`disasm_*_summary.txt`, `disasm_sort64_deep.txt`), and 5-seed ablation records (`ablation_5seed.json`, `ablation_5seed.csv`).
- `SHA256SUMS.txt`: SHA-256 manifest covering every file in this archive.

## Quick Reproduction

```bash
# 1. Verify file integrity
shasum -a 256 -c SHA256SUMS.txt

# 2. Full formal verification (requires python-sat for CaDiCaL 1.9.5 SAT proofs)
pip install python-sat
python3 verify_networks.py

# 3. On ARM64 hosts, also compile and test all shipped NEON headers natively
python3 verify_networks.py --silicon

# 4. Zero-dependency check (runs exhaustive 2^16 proofs, parity, and optional --silicon without python-sat)
python3 verify_networks.py --no-sat
```

For native execution on x86-64 AVX-512 CPUs or NVIDIA GPUs, see `networks/README_CLOUD.md`.
