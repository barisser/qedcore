# Standalone Verification Supplement — Heavy-Ball Lower Bound with Predetermined Bounded Momentum

Accompanies:  
**Andrew Barisser** (`barisser@alum.mit.edu`), *"An $\widetilde{\Omega}(T^{-4/3})$ Last-Iterate Lower Bound for Heavy-Ball with Predetermined Bounded Momentum"* (December 2026)

---

## Scope

This archive is a minimal, self-contained verification package with **zero external Python dependencies** and **zero external project dependencies**. It independently verifies:

- All **20 audited Lean 4 supporting lemmas** (`HeavyBallLowerBound`, Lean 4 `v4.36.0` + Mathlib, zero `sorry`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only; 16 support Sections 2–4 and 4 support Appendix A — these formalize supporting algebraic identities, inequalities, and induction steps rather than end-to-end Theorems 1.1–1.2):
  1. **Appendix A Symplectic Modified Energy & Heuristic Bare-Rate Calculus (4 lemmas):** `symplectic_modified_energy_identity`, `trapezoidal_residual_le_eighth`, `symplectic_energy_step_bound` over arbitrary real inner product spaces `(E, ⟪·, ·⟫)`, and the 1D maximization `bare_max_growth_rate_optimal` ($c_\star = (\sqrt{2}-1)^2 = 3 - 2\sqrt{2}$).
  2. **Asymmetric Zero-Recoil Cradle Algebra (4 lemmas):** `cradle_zero_recoil_and_gain` ($2\times 2$ solve), `cradle_link_one_smooth_bound`, `cradle_chain_one_smooth` (all-active quadratic-form bound $\le \|z\|_2^2$), and `cradle_telescoping_rho`.
  3. **Self-Adjoint Retention-Time Sturm–Liouville Identities (6 lemmas):** `discrete_picone_identity`, `discrete_picone_nonneg`, `discrete_picone_interior_sum`, `sturm_wronskian_invariant`, `sturm_wronskian_const`, and `sturm_greens_symmetry`.
  4. **General-$c$ Weighted-Capacity Transcendental $\sinh$ Inequality (3 lemmas):** `strictMonoOn_mul_coth`, `capacity_nu_general_c`, and `capacity_c2_and_c54_corollaries` ($\nu(2) = 1/\log_2(1+\sqrt{3})$ and $\nu(5/4) = 1/\log_2(5/2)$ with $\frac{4}{3}\nu(5/4) > 1$).
  5. **Heavy-Ball 2D Bending 1-Step Turning-Slope & Bernoulli Inequalities (3 lemmas):** `hb_turning_slope_step`, `hb_turning_sigma_monotone`, and `hb_discrete_bernoulli_telescoping`.
- **Zero-dependency Python 3 verification (`verify_lower_bound.py`, Stages 1–4):**
  - **Stage 1:** Exact `fractions.Fraction` bending constants ($c = 6/5, \delta = 1/25, c_{\mathrm{eff}} = 5/4, p^\star = 1 + \log_2(5/2) < 7/3$), general-$c$ `sinh` capacity check, $C_{\sup} = 3.746067$, Double-Retained Block partition ($\sum d_I/T \le 320/9$), Discrete Picone, Wronskian–Concavity, and Green's symmetry.
  - **Stage 2:** Exact 2D Moreau envelope $\Phi_{\rho, \ell, z_0}$ smoothness/cocoercivity/decoupling checks, 200/200 adversarial nonuniform single-link Poincaré–Miranda roots and turning-slope induction checks, multi-link decoupled bending chains beating Huber chains by $13.36\times$–$132.09\times$ with zero prefix/decoupling error, and the final-step checkpoint boundary regression ($t_{\mathrm{last}} = T - 1$).
  - **Stage 3:** Constructive static witness execution across 15 diverse schedules ($T = 250$) plus horizon scaling ($T = 100\dots 1000$) using practical subset selection ($C_{0,\mathrm{prac}} = 10$) alongside separate theoretical capacity verification ($C_0 \approx 5.78 \times 10^{10}$), exact tridiagonal Hessian eigenvalue checks (`tridiag_eig <= 1`) for Cradle/Huber witnesses, empirical sampled Lipschitz ratios (`samp_lip <= 1`) for $k \ge 1$ bending chains (whose global $1$-smoothness is proved analytically by Lemma 4.1(3)), and numerical recoil $\le 3.4 \times 10^{-17}$.
  - **Stage 4 (Appendix A):** Explicit $C^{1,1}(\mathbb{R}^2)$ 2D Sawtooth Bowl Hessian bounds ($\subseteq [0, 1]$), exact closed-form eigen-spiral trajectory verification ($\le 6.85 \times 10^{-13}$), undamped per-iterate log ratio $\to 1/8$, eigen-spiral boundary $\eta_{\mathrm{crit}}(\delta)/\delta \to 8.0000$, and the He–Zhang `fixed-4/3` ($c_{\mathrm{div}} = 0.5$) suffix resonance stress test with prescribed initial velocity alongside rest-start controls (`suf_rest` and `full_rest`).

It does not ship external SDP solver scripts underlying the secondary best-found Clarabel PEP curves in Figures 1 and 2 (whose tab-delimited plot data are included in `data/`).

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

# 3. Run all 4 constructive verification stages (Python 3.9+ stdlib only, ~5-10s)
python3 verify_lower_bound.py
```
