# Standalone Verification Supplement — Heavy-Ball Acceleration Beyond Silver Stepsizes

Accompanies:  
**Andrew Barisser** (`barisser@alum.mit.edu`), *"Machine-Verified Deterministic Heavy-Ball Acceleration Beyond Silver Stepsizes on Smooth Convex Functions"* (2026)

---

## Scope

This archive is a minimal, self-contained **certificate verification package** with zero external SDP solver dependencies. It independently verifies the six exact rational Heavy-Ball certificates ($N = 2$ full PEP and $B_2, B_4, B_8, B_{12}, B_{16}$), all 25 audited Lean 4 declarations covering Hilbert-space operator gluing and all-integer $N \ge 2$ dominance over balanced Silver/`OBS-S`, the exact rational interval all-$N$ ($N \in [2, 200]$) DP comparison against full-DP `OBS-S`, and the 5,000-curvature 1D quadratic sanity check. It does not ship the SDP search scripts underlying the secondary numerical benchmarks in Section 6 or Remark 2.2.

---

## Contents

1. **Standalone Exact Rational Verification Script (`verify_certificates.py` + `certificates_data.json`):**
   Uses Python's standard library (`fractions.Fraction`, `json`, `math`) with zero external dependencies and zero floating-point rounding on all rational certificates.
   - Exact $\mathbb{Q}$ verification of the $N = 2$ full-PEP Heavy-Ball certificate ($\tau_2 = 64931/1048576 < 31/500$).
   - Exact $\mathbb{Q}$ verification of all five $\star$-sparse `UnivSComposable` base blocks ($B_2, B_4, B_8, B_{12}, B_{16}$): non-negativity of all multipliers, exact function-value balance, exact $(x_0 - z)$ and $g(z)$ cancellation, exact Huber nullspace $S_{\mathrm{grad}}\mathbf{1} = 0$, and strict diagonal dominance ($\Delta_{ii} > \sum_{j \ne i}|\Delta_{ij}|$) of $\Delta_{\mathrm{SDD}} = \tilde{S} - R_{\mathbb{Q}}^\top R_{\mathbb{Q}}$.
   - All-integer horizon $N = 2\dots 200$ asymmetric $s$-Join DP dominance over Grimmer–Shu–Wang `OBS-S`.
   - Supplementary 5,000-curvature 1D quadratic adversarial check ($0$ violations).

2. **Standalone Mathlib-Only Lean 4 Verification Package (`HeavyBallPEP`):**
   Imports only standard Mathlib (`v4.36.0`) with zero external project dependencies, zero `sorry`, and zero `native_decide`:
   - `HeavyBallPEP/RecursiveGluing.lean`: Symmetric and asymmetric $(\alpha, \beta)$ zero-remainder Hilbert-space `s-Join` identities and golden-ratio two-square `f-Join` theorem.
   - `HeavyBallPEP/Verifier.lean`: Pure-`Bool` rational PEP / shifted dyadic-Cholesky + SDD soundness verifier.
   - `HeavyBallPEP/CertData.lean`: Exact rational certificate data for $N = 2$ and $B_2, B_4, B_8, B_{12}, B_{16}$.
   - `HeavyBallPEP/Theorems.lean`: Pure-kernel `decide +kernel` proofs of $N = 2$, $B_2\dots B_{16}$, all-$k$ $B_{16}$ fractal theorems, and all-integer $N \in \mathbb{N}$ operator certification and strict $N \ge 2$ dominance (`hb_all_N_strictly_beats_gsw_balanced`).
   - `HeavyBallPEP/Audit.lean` + `LEAN_AUDIT_LOG.txt`: Executable `#print axioms` audit and captured clean build output confirming exclusively `[propext, Classical.choice, Quot.sound]` across all 25 audited declarations.
   - `SHA256SUMS.txt`: SHA-256 checksums for all Lean source files, certificate data, verification script, and figure `.dat` files.

---

## Quick Verification Commands

```bash
# 1. Verify archive integrity
shasum -a 256 -c SHA256SUMS.txt

# 2. Independently build and axiom-audit all Lean 4 proofs (requires Lean 4 / elan)
lake build HeavyBallPEP
lake env lean HeavyBallPEP/Audit.lean

# 3. Independently verify all exact rational certificates & all-N DP dominance (Python 3.9+ stdlib only)
python3 verify_certificates.py
```
