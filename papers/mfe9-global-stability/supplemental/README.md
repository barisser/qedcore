# Supplemental Verification Materials

Accompanies:  
**Andrew Barisser** (QEDCore, `qedcore.com`), *"Global Stability of Nine-Mode Shear Flow for All Reynolds Numbers up to 75 via Exponential-Energy Lifting"* (2026)  
Email: `barisser@alum.mit.edu` · ORCID: [0009-0000-5614-7894](https://orcid.org/0009-0000-5614-7894)

---

## Scope

This archive is a minimal, self-contained **certificate verification package** with zero SDP solver dependencies. It independently verifies the exact stability certificates covering $0 < \mathrm{Re} \le 75$, the Lean 4 formal proofs and axiom inventory for $\mathrm{Re} \in [64/9, 64]$, and the supplementary numerical structural/trajectory checks reported in the manuscript. It does not ship the SDP search generator scripts underlying the comparative numerical benchmarks in Section 4.

---

## Contents

- `MFE9Stability.lean`, `MFE9Stability/IntGramCert.lean`, `MFE9Stability/CertData.lean`, `MFE9Stability/Theorems.lean`, `MFE9Stability/ExactODE.lean`, `MFE9Stability/IntervalCertData.lean`, `MFE9Stability/Interval.lean`, `MFE9Stability/Audit.lean` (+ `lean-toolchain`, `lakefile.toml`): Standalone Lean 4 (`v4.36.0` + Mathlib) formalization containing all **13** core non-vacuous machine-checked theorems proving trajectory-wise exponential decay for every global differentiable solution of the exact irrational MFE-9 equations at $\mathrm{Re} = 64$ and across $\mathrm{Re} \in [64/9, 64]$ (with global existence and uniqueness proved analytically in Theorem 1(1)), with **zero `sorry`s**, **zero `native_decide`**, and **zero external numerical hypotheses**.
- `LEAN_AUDIT_LOG.txt`: Captured clean build and executable `#print axioms` audit output from `lake build MFE9Stability` and `lake env lean MFE9Stability/Audit.lean`, confirming that all 13 core theorems depend exclusively on `[propext, Classical.choice, Quot.sound]`.
- `SHA256SUMS.txt`: SHA-256 checksums for `v6_re64_75_interval_cert.json.gz`, `verify_certificates.py`, all Lean 4 source files, and data files for tamper-evident archival verification.
- `v6_re64_75_interval_cert.json.gz`: Standalone exact-integer Cholesky + diagonal-dominance certificate archive for one shared degree-6 functional $V_6 e^{10 E}$ (`1,285` dyadic terms over $2^{28}$, degrees $2$–$6$, ODE surrogates at $2^{-50}$, Gram scale $2^{94}$, $B_{\mathrm{chol}} = 47$) covering **every $\mathrm{Re} \in [64, 75]$** across all 12 symmetry blocks ($P_V$ `[57,52,52,58]`, $P_D(75)$ and $P_D(64)$ `[192,172,172,178]`). Stitched with the Lean-4-checked $[64/9, 64]$ range and the exact rational interval $LDL^T$ energy-method proof on $(0, 64/9)$, this certifies global asymptotic stability with trajectory-wise exponential decay (uniform on bounded sets) of the exact irrational MFE-9 equations for **every $0 < \mathrm{Re} \le 75$** (`93.1%` of $\mathrm{Re}_{\mathrm{UPO}} = 80.54$).
- `verify_certificates.py`: Minimal standalone Python verification script (`numpy`, `scipy`) that self-verifies its 35-digit $\pi$ bracket via Machin's formula in exact `Fraction` arithmetic and independently verifies (in ~25 s with zero solver dependencies and zero floats on all certificate and ODE enclosure checks):
  - (a) all 8 blocks of `CertData.lean` ($\mathrm{Re} = 64$), all 12 blocks of `IntervalCertData.lean` ($\mathrm{Re} \in [64/9, 64]$), exact `Fraction` interval $LDL^T$ positive definiteness of $-\mathrm{sym}\,A(64/9)$ covering $\mathrm{Re} < 64/9$, exact `Fraction` monomialwise perturbation margins at $\mathrm{Re} = 64$ (`181,951×` / `28.5×`), and exact `Fraction` monomialwise perturbation margins for the shared $[64/9, 64]$ interval quartic (`395,233×` quadratic / `176.4×` sextic);
  - (b) all 12 blocks of `v6_re64_75_interval_cert.json.gz` ($\mathrm{Re} \in [64, 75]$, exact $\mathbb{Z}[x]$ residual `0`, carry-free base-16 `< 8` nibbles, $\ge 99.92\%$ integer diagonal-dominance margin [min `99.928%`], certified exact `Fraction` interval $2^{-50}$ ODE enclosures with verified support subset and term counts, and exact `Fraction` Young perturbation margins `55,731×` quadratic and `12.3×` octic); and
  - (c) supplementary numerical checks: 200-sample random invariance checks, numerical degree-$\le 4$ polynomial invariant-algebra SVD observation, numerical KKT trapping-ellipsoid bounds with 9D-to-2D reduction check, and 26 DOP853 numerical integrations of the irrational-coefficient MFE-9 ODE.
- `data/re64_roll_liftup.dat`, `data/re64_large_burst.dat`: Numerical trajectory data plotted in Figure 2(a).

---

## Quick Verification Commands

### 1. Independently Build and Audit All 13 Core Formal Lean 4 Proofs
Requires [Lean 4 / elan](https://lean-lang.org/):
```bash
lake build MFE9Stability
lake env lean MFE9Stability/Audit.lean
```
Expected result: builds cleanly with **0 errors**, **0 `sorry`s**, and **0 `native_decide`**, and `Audit.lean` prints exclusively `[propext, Classical.choice, Quot.sound]` for all 13 core theorems (matching `LEAN_AUDIT_LOG.txt`).

### 2. Independently Verify Exact Integer Certificates, Rational Enclosures & Supplementary Checks
Requires Python 3.10+, `numpy`, `scipy` (verified on Python `3.12.13`, `numpy 2.5.5`, `scipy 1.18.1`; Lean `leanprover/lean4:v4.36.0` + Mathlib `v4.36.0`):
```bash
shasum -a 256 -c SHA256SUMS.txt
python3 verify_certificates.py
```
Expected result: all checksums `OK` and `ALL STANDALONE VERIFICATION CHECKS PASSED.`
