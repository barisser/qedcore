# Standalone Verification Archive — 2-Step Alternating PDHG

This archive accompanies the manuscript:

> **A 2-Step Alternating Primal-Dual Hybrid Gradient Method with Exact 1.5x Accelerated Worst-Case Convergence**  
> Andrew Barisser (`barisser@alum.mit.edu`) · December 2026  
> Hosted at: `https://qedcore.com/papers/alternating-pdhg/`

---

## Contents & Three-Tier Verification Architecture

| File | Tier | Dependencies | Purpose |
| :--- | :---: | :--- | :--- |
| `lakefile.toml`, `lean-toolchain` | Tier 1 | Lean 4 `v4.36.0` + Mathlib | Standalone Mathlib-only Lean 4 project configuration |
| `AlternatingPDHG.lean`, `AlternatingPDHG/Core.lean` | Tier 1 | Lean 4 `v4.36.0` + Mathlib | **19 pure-kernel Hilbert-space & $\mathbb{R}^4$ theorems** (`0 sorry`, `0 native_decide`) |
| `AlternatingPDHG/Audit.lean` | Tier 1 | Lean 4 `v4.36.0` + Mathlib | `#print axioms` audit across all 19 core theorems |
| `LEAN_AUDIT_LOG.txt` | Tier 1 | — | Captured `lake build AlternatingPDHG` log confirming `[propext, Classical.choice, Quot.sound]` only |
| `verify_exact_identities.py` | Tier 2 | Python 3 stdlib only | Zero-dependency exact `Fraction` + 45-digit `Decimal` verifier |
| `EXACT_VERIFICATION_LOG.txt` | Tier 2 | — | Captured zero-residual exact arithmetic log |
| `benchmark_pdhg_suite.py` | Tier 3 | Python 3 + NumPy | Reproducible 6-problem benchmark suite (B1–B6, deterministic seeds) |
| `BENCHMARK_LOG.txt` | Tier 3 | — | Captured benchmark log matching Table 3 and Figure 2 |
| `SHA256SUMS.txt` | Integrity | `shasum` / `sha256sum` | Cryptographic checksums for every file in this archive |

---

## Quick Independent Reproduction

### 1. Check file integrity
```bash
shasum -a 256 -c SHA256SUMS.txt
```

### 2. Tier 1 — Rebuild & audit all 19 Lean 4 pure-kernel theorems
Requires [elan / Lean 4](https://github.com/leanprover/elan) (`leanprover/lean4:v4.36.0`):
```bash
lake exe cache get   # fetches prebuilt Mathlib oleans (optional, speeds up build)
lake build AlternatingPDHG
```
Every `#print axioms` line emitted by `AlternatingPDHG/Audit.lean` must show only `[propext, Classical.choice, Quot.sound]` (zero `sorryAx`, zero `Lean.ofReduceBool`).

### 3. Tier 2 — Run zero-dependency exact arithmetic verifier
```bash
python3 verify_exact_identities.py
```

### 4. Tier 3 — Run 6-problem reproducible benchmark suite
Requires NumPy (`pip install numpy`):
```bash
python3 benchmark_pdhg_suite.py
```
Runs all six benchmarks (Elastic-Net, asymmetric Elastic-Net, 2D Huber-TV denoising, box-constrained bilinear game, 2D 8-15-17 Arrow–Hurwicz divergence witness, and $\mu = 0$ constrained LPs with PDLP restarts) in ~10 seconds on a standard CPU.
