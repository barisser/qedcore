# Standalone Verification Supplement — Deterministic Heavy-Ball Lower Bound and Symplectic Stability Boundary

Accompanies:  
**Andrew Barisser** (`barisser@alum.mit.edu`), *"An $\widetilde{\Omega}(T^{-4/3})$ Lower Bound and Exact Symplectic Stability Boundary for Deterministic Heavy-Ball on Smooth Convex Functions"* (December 2026)

---

## Scope

This archive is a minimal, self-contained verification package with **zero external Python dependencies** and **zero external project dependencies**. It independently verifies:

- All **20 audited Lean 4 core theorems** (`HeavyBallLowerBound`, Lean 4 `v4.36.0` + Mathlib, zero `sorry`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only):
  1. **Symplectic Modified Energy & Trapezoidal Bound** over arbitrary real inner product spaces `(E, ⟪·, ·⟫)`: `symplectic_modified_energy_identity`, `trapezoidal_residual_le_eighth`, `symplectic_energy_step_bound`, and `bare_max_growth_rate_optimal` ($c_\star = (\sqrt{2}-1)^2 = 3 - 2\sqrt{2}$).
  2. **Asymmetric Super-Elastic Newton's Cradle Algebra:** `cradle_zero_recoil_and_gain`, `cradle_link_one_smooth_bound`, `cradle_chain_one_smooth`, and `cradle_telescoping_rho`.
  3. **Self-Adjoint Retention-Time Sturm–Liouville Core Identities:** `discrete_picone_identity`, `discrete_picone_nonneg`, `discrete_picone_interior_sum`, `sturm_wronskian_invariant`, `sturm_wronskian_const`, and `sturm_greens_symmetry`.
  4. **Sharp General-$c$ Capacity Inequality (`lem:capacity`):** `strictMonoOn_mul_coth`, `capacity_nu_general_c`, and `capacity_c2_and_c54_corollaries` ($\nu(2) = 1/\log_2(1+\sqrt{3})$ and $\nu(5/4) = 1/\log_2(5/2)$ with $\frac{4}{3}\nu(5/4) > 1$).
  5. **Heavy-Ball 2D Bending Turning-Slope Induction & Discrete Telescoping:** `hb_turning_slope_step`, `hb_turning_sigma_monotone`, and `hb_discrete_bernoulli_telescoping`.
- **Zero-dependency Python 3 verification (`verify_lower_bound.py`, Stages 1–4):**
  - **Stage 1:** Exact `fractions.Fraction` bending constants ($c = 6/5, \delta = 1/25, c_{\mathrm{eff}} = 5/4, p^\star = 1 + \log_2(5/2) < 7/3$), general-$c$ `sinh` capacity check, $C_{\sup} = 3.746067$, Double-Retained Block partition ($\sum d_I/T \le 320/9$), Discrete Picone, Wronskian–Concavity, and Green's symmetry.
  - **Stage 2:** Exact 2D Moreau envelope $\Phi_{\rho, \ell, z_0}$ smoothness/cocoercivity/decoupling checks, 200/200 adversarial nonuniform single-link Poincaré–Miranda roots and turning-slope induction checks, and multi-link decoupled bending chains beating Huber chains by $13.36\times$–$132.09\times$ with zero prefix/decoupling error.
  - **Stage 3:** Full constructive static witness execution across 15 diverse schedules ($T = 250$) plus horizon scaling ($T = 100\dots 1000$) verifying exact $1$-smoothness ($\lambda_{\max}(\nabla^2 f) \le 1$), machine-zero recoil, zero re-activation, and exact $f(x_T)$ matching theoretical lower bounds.
  - **Stage 4:** Explicit $C^{1,1}(\mathbb{R}^2)$ 2D Sawtooth Bowl Hessian bounds ($\subseteq [0, 1]$), exact closed-form eigen-spiral trajectory verification ($\le 6.85 \times 10^{-13}$), bare rate $\to 1/8$, exact stability boundary $\eta_{\mathrm{crit}}(\delta)/\delta \to 8.0000$, and deterministic ($3.59 \times 10^{10}\times$ quadratic at $N = 8000$) vs. 20-seed randomized ($0.965\times$ median) He–Zhang `fixed-4/3` contrast.

It does not ship external SDP solver scripts underlying the secondary Clarabel PEP curves in Figures 1 and 2 (whose tab-delimited plot data are included in `data/`).

---

## Contents

- `lakefile.toml`, `lean-toolchain`, `HeavyBallLowerBound.lean`, `HeavyBallLowerBound/Core.lean`, `HeavyBallLowerBound/Audit.lean`: Standalone Mathlib-only Lean 4 formalization and executable `#print axioms` audit.
- `LEAN_AUDIT_LOG.txt`: Captured clean axiom audit output across all 20 theorems.
- `verify_lower_bound.py`: Zero-dependency Python 3.9+ verification script (Stages 1–4).
- `data/pep_hb_scaling.dat`, `data/sawtooth_8delta.dat`, `data/hz_det_vs_rand.dat`: Publication PGFPlots data tables.
- `SHA256SUMS.txt`: SHA-256 integrity manifest for all files in this archive.

---

## Quick Verification Commands

```bash
# 1. Verify archive integrity
shasum -a 256 -c SHA256SUMS.txt

# 2. Independently build and axiom-audit all 20 Lean 4 theorems (requires Lean 4 / elan)
lake build HeavyBallLowerBound
lake env lean HeavyBallLowerBound/Audit.lean

# 3. Run all 4 constructive verification stages (Python 3.9+ stdlib only, ~10s)
python3 verify_lower_bound.py
```
