# Supplemental Verification Materials

Accompanies:  
**Andrew Barisser**, *"Exact Second-Order Asymptotics and Non-Asymptotic $O(1/x^2)$ Gaussian Tail Bounds for Weighted Rademacher Sums"* (2026)  
Affiliation: QEDCore (`qedcore.com`) · Email: `barisser@alum.mit.edu` · ORCID: [0009-0000-5614-7894](https://orcid.org/0009-0000-5614-7894)

---

## Contents

- `RademacherTail.lean`, `RademacherTail/Lemmas.lean` (+ `lean-toolchain`, `lakefile.toml`): Standalone Lean 4 (`v4.36.0` + Mathlib) formalization of the **48 public theorems** (plus 1 private helper theorem and 1 public definition `psi`) establishing all core real-variable analytic inequalities, hyperbolic cumulant-gap bounds, explicit-rate bounds, exterior origin and unbounded-tail certificates for $K_3 = 12.2$, Graham–Vaaler generating-function and variance-split bounds, finite-sum Esscher parameter estimates, and lower-bound convexity kernel underlying Theorems 1–3, with **zero `sorry`s**, **zero `native_decide`**, and standard Lean 4 kernel axioms only (`propext`, `Classical.choice`, `Quot.sound`):
  - **Lemma 1 & Peak Envelopes (`amgm_exp_contraction`, `amgm_exp_contraction_scaled`, `exp_neg_mul_sqrt_le`):** One-line AM–GM exponential contraction $e^{-D}(1 + \alpha\sqrt{D}) \le 1 + \alpha^2/4$, its scaled counterpart, and global $(2e)^{-1/2}$ bound on $e^{-D}\sqrt{D}$;
  - **Algebraic & Graham–Vaaler Bounds (`one_sub_half_div_sqrt_ge_one`, `cubic_envelope_32_27`, `sharp_constant_three`, `optimal_n_balance`, `optimal_n_balance_eq`, `graham_vaaler_bernoulli_bound`, `graham_vaaler_integral_bound`):** Exact Mills-shift algebra, $32/27$ cubic envelope, optimal $u = 6/x^3$ balance yielding $3/x^2$, and exact Bernoulli upper bound on $\widehat{M_T}(0) = h/(1 - e^{-\lambda h})$;
  - **Full Real-Variable Hyperbolic Lemmas 2–5 (`psi_nonneg`, `lemma2_variance_deficit`, `lemma3_mills_shift`, `lemma4a_tilted_var`, `lemma4b_third_moment`, `lemma5_mean_shift`):** Complete real-variable ($\forall u \in \mathbb{R}$) proofs of all five hyperbolic cumulant-gap inequalities via all-positive convergent hyperbolic power series (`hasSum_cosh_even`, `hasSum_sinh_odd`, `hasSum_u2_sinh`, `hasSum_u3_cosh`, `hasSum_u4_sinh`, `hasSum_u5_cosh`);
  - **Exterior Certificates for Sharpened $K_3 = 12.2$ (`cosh_ge_quartic`, `lemma4b_sharp_small_u`, `lemma4b_sharp_large_u`):** Machine-checked proofs of $u^4(1 - \tanh^4 u)^2 \le \frac{61}{5}\psi(u)$ on $|u| \le 0.24$ (resolving the $0/0$ singularity at $u = 0$) and $|u| \ge 1.1$;
  - **Explicit-Rate Lemma 7 (`psi_lower_bound_quartic_sextic`, `exp_add_linear_le_exp_sum`, `gv_outer_decay_lower`):** Full real-variable quartic-sextic cumulant-gap lower bound $\psi(u) \ge u^4/12 - u^6/45$, exponential linear-remainder absorption $e^{aD} + bD \le e^{(a+b)D}$, and trigonometric outer-decay lower bound $c_{\mathrm{out}} \ge \frac{1}{2}\varepsilon^3$ powering the explicit $O(x^{-3}(\ln x)^{1/3})$ Theorem 1 bound;
  - **Finite-Sum Esscher Aggregate Theorems & Lower-Bound Convexity (`esscher_variance_lower_bound`, `esscher_mean_shift_lower_bound`, `esscher_mills_arg_lower_bound`, `esscher_lyapunov_rho3_bound`, `graham_vaaler_markov_variance_split`, `lower_bound_kernel_second_deriv_nonneg`):** Exact finite-sum tilted variance deficit, mean shift, Mills-argument shift, Cauchy–Schwarz Lyapunov $\rho_3$ bound, Graham–Vaaler outer-Fourier Markov variance split, and convexity of the discrete binomial tail kernel $K(t)$.
- `verify_bounds.py`: Standalone Python verification script powered by **35-digit FLINT/Arb C-level directed-rounding ball arithmetic (`python-flint 0.9.0`, `ctx.dps = 35`, zero `float` comparisons inside any bound evaluation)** (plus `mpmath` for 50-digit lemma diagnostics and high-precision plotting) that independently certifies:
  1. 50-digit checks of Hyperbolic Lemmas 2–5 plus raw FLINT/Arb union-ball certification of Lemma 4(c) ($K_3 = 12.2$) on $[0.24, 1.1]$ (`27,083` Arb balls, `0.38 s`);
  2. Pointwise nonnegativity and exact integral of the Graham–Vaaler (1981) bandlimited majorant $M(z;\eta)$;
  3. The three-case closed-form analytical proof of Theorem 2 for all $x \ge 30$ (FLINT/Arb);
  4. Strict 35-digit FLINT/Arb ball-arithmetic certifications of Theorem 2 on $[6.5, 30]$ ($C = 28.5$ with pure-analytic $K_3 = 128/9$ [`4,401` Arb balls], and $C = 24.5$ with certified $K_3 = 12.2$ [`4,597` Arb balls]) via Appendix A Lemma 8;
  5. Strict 35-digit FLINT/Arb ball-arithmetic certifications of Theorem 3 on $[x_{\mathrm{cross}}, 6.5]$ ($C = 36$, $\tau_0 = 3.05/x^2$ with $K_3 = 128/9$ [`103,893` + `157` Arb balls], and $C = 35$, $\tau_0 = 3.1/x^2$ with $K_3 = 12.2$ [`67,724` + `103` Arb balls]) via Appendix A Lemma 9, plus the analytic $\tau \in [0.95, 1)$ tail check ($A > 9.6336$, $F_C(A)/F_C(6.5) < 1.25 \times 10^{-11}$) and raw union-ball certification of strict dominance over Pinelis (2012) across all of $(0, \infty) \setminus \{1\}$ (`1` + `267` raw Arb balls);
  6. Strict 35-digit FLINT/Arb certification of the explicit all-positive power-series majorant for Theorem 1: $C_1 = 89.2243 < 90$ for all $x \ge 50$ and $C_1 = 70.0909 < 71$ for all $x \ge 100$;
  7. Exact equal-weight binomial tail lower bounds, head-to-head comparison table up to $x = 10^5$, and optional regeneration of plotting `.dat` files (`--write-figures`).

---

## Quick Verification Commands

### 1. Independently Verify All Formal Lean 4 Proofs
Requires [Lean 4 / elan](https://lean-lang.org/) (`leanprover/lean4:v4.36.0`):
```bash
lake exe cache get   # optional: fetch prebuilt Mathlib oleans
lake build RademacherTail
```
Expected result: builds cleanly with **0 errors**, **0 `sorry`s**, and **0 `native_decide`**.

### 2. Independently Verify FLINT/Arb Certifications, Analytic Tails & Numerical Tables
Requires Python 3.10+, `python-flint` (`0.9.0` tested), and `mpmath` (`1.4.1` tested) (`pip install python-flint mpmath`):
```bash
python3 verify_bounds.py
```
Expected result: `ALL STANDALONE FLINT-ARB VERIFICATION CHECKS PASSED.`
