# Standalone Verification Supplement — Certified Heavy-Ball Improvements over Silver Gradient Schedules

Accompanies:  
**Andrew Barisser** (`barisser@alum.mit.edu`), *"Certified Constant-Factor Improvements over Silver Gradient Schedules Using Time-Varying Heavy-Ball"* (2026)

---

## Scope

This archive is a minimal, self-contained **certificate verification package** with zero external SDP solver dependencies. It independently verifies:
- All **53 audited Lean 4 declarations** (`HeavyBallPEP`, zero `sorry`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only) covering both smooth convex ($\mu = 0$) and smooth strongly convex ($\mu > 0$) Hilbert-space operator gluing, sharp last-iterate objective conversion $\tau(\eta) = \frac{\eta}{2(2-\eta)}$, the recursive objective witness $F_D$, asymmetric objective $f$-Join (`objWitness_fjoin`), and exact witness reduction (`objWitness_from_univ_s`, `objWitness_of_univSComposable`), the compact hand-checkable 2-step certificate (`hb_b2_compact_worked_certified`), six exact rational $\mu = 0$ base-block certificates, all-$N \ge 2$ smooth convex sharp objective dominance over balanced `OBS-S` (`hb_all_N_sharp_obj_beats_gsw_balanced`), the pole-free scaled strongly convex functional $V_t = (t-q)U_{q,t}$ and identity-child regular $s$-Join (`sc_scaled_sjoin`), exact $N = 2$ ITEM-matching Heavy-Ball and strict dominance over 2-step GD (`hb_n2_item_matching`, `sc_n2_item_beats_gd2`), 2-step over-momentum closing $C_2(q, t)$, the all-$\kappa$ algebraically specified quintic block $B_2(q)$ with uniform shifted coefficients and formal root uniqueness above $\psi(q)$ (`b2_descartes_coeffs`, `existsUnique_b2_root_gt_psi`), and all-$\kappa > 1$, all-$k \in \mathbb{N}$ per-cycle strongly convex dominance (`hb_b2_all_kappa_all_k_dominates_silver`).
- All **six $\mu = 0$ exact rational certificates** ($N = 2$ full PEP with SDD diagonal excess and $B_2, B_4, B_8, B_{12}, B_{16}$), Huber displacement $S = 1/\eta - 1$, every displayed entry of Table 3, the compact Eq. (17) qualitative base cases, and exact integer-interval bases proving uniform $\ge 21.1\%$ objective reduction vs. `OBS-F` ($N \ge 31$, max at $N = 34$), $B_{16}$-only $< 0.79$ `OBS-F` ratio ($N \ge 80$), `< 0.7777` open-parameter ratio vs. `OBS-S` ($N \ge 33$), and discrete $\ge 17\%$ call reduction ($M = \lfloor 0.83 N \rfloor$, $N \ge 55$).
- All **seven $\mu > 0$ exact rational certificates** ($B_4, B_8$ across $\kappa \in \{10, 10^2, 10^3, 10^4\}$) via exact 3D structural nullspace elimination and exact `Fraction` $LDL^\top$, exact Sylvester resultant verification $\operatorname{Res}_c(R, M) = -2^{20} u^{14}(u-1)^{13} U^{20} F(u)$ plus exact $\mathbb{Q}[\sqrt{5}]$ anchor evaluation at $q = 1/4$ proving $P_{B_2}(q, d) < 0$ (hence all-$N \ge 2$, all-$\kappa > 1$ dominance and limiting rate $\nu(t^*(q))/3 > \nu(q)$ over Zhang–Jiang's `O-ConPPr`), exact rational bisection of $B_2(q)$, the limiting effective rate constant $c_{\mathrm{eff}}$ table (Table 5, $\kappa = 10\dots 10^6$) in 100-digit `Decimal` arithmetic with proven quadratic truncation error bounds $< 10^{-12} \ll 5\times 10^{-5}$, and $N = 2$ ITEM / $C_2(q, t)$ checks.

It does not ship the outer SDP search scripts underlying the numerical $B_{24}$ curve point or Remark A.2.

---

## Contents

1. **Standalone Exact Rational Verification Script (`verify_certificates.py` + `certificates_data.json` + `sc_certificates_data.json`):**
   Uses Python's standard library (`fractions.Fraction`, `decimal.Decimal`, `json`, `math`) with zero external dependencies; all certificate decisions, algebraic identities, resultant proofs, and interval dominance bounds use exact arithmetic (Stage 4 runs a floating-point 1D quadratic sanity sweep, and Stage 5 computes Table 5 in 100-digit `Decimal` arithmetic with certified quadratic error $< 10^{-12}$):
   - **Stage 1 ($\mu = 0$):** Exact $\mathbb{Q}$ verification of the $N = 2$ full-PEP Heavy-Ball certificate ($\tau_2 = 64931/1048576 < 31/500$).
   - **Stage 2 ($\mu = 0$):** Exact $\mathbb{Q}$ verification of all five $\star$-sparse `UnivSComposable` base blocks ($B_2, B_4, B_8, B_{12}, B_{16}$): non-negativity of all multipliers, exact function-value balance, exact $(x_0 - z)$ and $g(z)$ cancellation, exact Huber nullspace $S_{\mathrm{grad}}\mathbf{1} = 0$, and strict diagonal dominance ($\Delta_{ii} > \sum_{j \ne i}|\Delta_{ij}|$) of $\Delta_{\mathrm{SDD}} = \tilde{S} - R_{\mathbb{Q}}^\top R_{\mathbb{Q}}$.
   - **Stage 3 ($\mu = 0$):** Exact `Fraction` interval-arithmetic certification of all-integer horizon $N = 2\dots 200$ asymmetric $s$-Join DP and balanced dominance over Grimmer–Shu–Wang `OBS-S`.
   - **Stage 4 ($\mu = 0$):** Supplementary 5,000-curvature 1D quadratic adversarial check against the sharp threshold $\tau(\eta_{B_{16}}) \approx 0.0051340$ ($0$ violations).
   - **Stage 5 ($\mu > 0$):** Exact $\mathbb{Q}$ verification of all seven strongly convex Heavy-Ball blocks ($B_4, B_8$ across $\kappa \in \{10, 10^2, 10^3, 10^4\}$): exact spectral identity $p_m(q) = (1-t)/(1-q)$, parameter admissibility ($\gamma_k > 0, 0 \le \beta_k < 1$), exact function-value balance, exact 3D structural nullspace $S v_1 = S v_2 = S v_3 = 0$ ($\det = -q(1-q)$), exact `Fraction` $LDL^\top$ strict positive definiteness on $S_{\{2,\dots,m+1\},\{2,\dots,m+1\}}$, and exact `Fraction` interval dominance $t_{\mathrm{HB}} > t_{\mathrm{Sil,DP}}$; exact-$\mathbb{Q}$ polynomial verification of the all-$q$ $N = 2$ ITEM algebraic identity in $\mathbb{Q}[q][s]/(s^2 - (5 - 2q + q^2))$; 120-bit exact rational bisection of $B_2(q)$; and the limiting $c_{\mathrm{eff}}$ table (Table 5, $\kappa = 10\dots 10^6$) in 100-digit `Decimal` arithmetic with proven quadratic truncation error bounds $< 10^{-12} \ll 5\times 10^{-5}$ against constant GD, Hernanz's upper bound $-\kappa\log(1 - 8/\kappa)$, and Altschuler–Parrilo Silver GD. *(Dual key convention: `"i,j"` in `certificates_data.json` indexes $I(x_i, x_j)$, whereas `"i,j"` in `sc_certificates_data.json` indexes $I_{q,1}(x_j, x_i)$ so reference-point constraints appear as `"m+1,k"`.)*
   - **Stage 6 (Exact Table 3, Uniform/Budget Bases, & Resultant Checks):** Verifies Huber displacement $S = 1/\eta - 1$ on $B_2\dots B_{16}$, the $N = 2$ SDD diagonal excess, every displayed Table 3 entry ($N = 2, 3, 4, 16$), the compact Eq. (17) qualitative base cases, the uniform $\ge 21.1\%$ `OBS-F` ($N \ge 31$, max at $N = 34$), $B_{16}$-only $< 0.79$ `OBS-F` ($N \ge 80$), `< 0.7777` `OBS-S` ($N \ge 33$), and discrete $\lfloor 0.83 N \rfloor$ call-budget ($N \ge 55$) induction bases in exact integer intervals (`math.isqrt`), the exact $12\times 12$ Sylvester resultant $\operatorname{Res}_c(R, M) = -2^{20} u^{14}(u-1)^{13} U^{20} F(u)$ over $\mathbb{Z}[u]$ via Bareiss elimination and positivity of $-(5+y)^{13} F(\frac{2+y}{5+y})$ with exact $\mathbb{Q}[\sqrt{5}]$ anchor evaluation $P_{B_2}(\frac{1}{4}, \frac{5-\sqrt{5}}{4}) = \frac{11043 - 4939\sqrt{5}}{2048} < 0$ ($11043^2 < 5\cdot 4939^2$, proving $P_{B_2}(q, d) < 0$ for all $q \in (0, 1)$), $J(\frac{2}{5} + y) > 0$, and the $N=6, q=1/4$ Zhang–Jiang comparison.

2. **Standalone Mathlib-Only Lean 4 Verification Package (`HeavyBallPEP`):**
   Imports only standard Mathlib (`v4.36.0`) with zero external project dependencies, zero `sorry`, and zero `native_decide`:
   - `HeavyBallPEP/RecursiveGluing.lean`: Smooth convex ($\mu = 0$) symmetric and asymmetric $(\alpha, \beta)$ zero-remainder Hilbert-space `s-Join` identities, sharp last-iterate objective conversion $\tau(\eta) = \frac{\eta}{2(2-\eta)}$, golden-ratio two-square `f-Join`, recursive objective witness $F_D$, asymmetric objective $f$-Join (`objWitness_fjoin`), exact witness reduction (`objWitness_from_univ_s`, `objWitness_of_univSComposable`), and compact hand-checkable 2-step certificate (`hb_b2_compact_worked_certified`).
   - `HeavyBallPEP/Verifier.lean`: Pure-`Bool` rational PEP / shifted dyadic-Cholesky + SDD soundness verifier.
   - `HeavyBallPEP/CertData.lean`: Exact rational $\mu = 0$ certificate data for $N = 2$ and $B_2, B_4, B_8, B_{12}, B_{16}$.
   - `HeavyBallPEP/Theorems.lean`: Pure-kernel `decide +kernel` proofs of $N = 2$, $B_2\dots B_{16}$, all-$k$ $B_{16}$ fractal theorems, and all-integer $N \in \mathbb{N}$ operator certification and strict $N \ge 2$ sharp objective dominance (`hb_all_N_sharp_obj_beats_gsw_balanced`).
   - `HeavyBallPEP/StronglyConvexGluing.lean`: Strongly convex ($\mu > 0$) shift-covariant universal functional $U_{q, t}$ and pole-free scaled functional $V_t = (t-q)U_{q, t}$, exact 7-weight asymmetric `s-Join` (`sc_univ_sjoin_asym`, `sc_scaled_sjoin`, `sc_univ_iterated`), 1-step Silver GD base block (`gd1_sc_univ_composable`), exact 3-weight 1-step closing (`sc_univ_closing`), unified 5-weight 2-step Heavy-Ball closing $C_2(q, t)$ (`sc_univ_c2_closing`), and exact $N = 2$ ITEM-matching Heavy-Ball and strict dominance over 2-step GD (`hb_n2_item_matching`, `sc_n2_item_beats_gd2`).
   - `HeavyBallPEP/StronglyConvexHB.lean`: All-$\kappa$ algebraically specified quintic base block $B_2(q)$ via Weierstrass rationalization, IVT, shifted-Bernstein SOS, uniform shifted coefficient factorizations (`b2_descartes_coeffs`), formal root uniqueness above $\psi(q)$ (`existsUnique_b2_root_gt_psi`), positivity (`b2_params_and_duals_pos`), Hilbert-space certification (`hb_b2_sc_univ_composable`), and all-$\kappa > 1$, all-$k \in \mathbb{N}$ per-cycle strict contraction dominance (`hb_b2_all_kappa_all_k_dominates_silver`).
   - `HeavyBallPEP/Audit.lean` + `LEAN_AUDIT_LOG.txt`: Executable `#print axioms` audit and captured clean build output confirming exclusively `[propext, Classical.choice, Quot.sound]` across all 53 audited declarations.
   - `SHA256SUMS.txt`: SHA-256 checksums for all Lean source files, certificate data, verification script, and figure `.dat` files.

---

## Quick Verification Commands

```bash
# 1. Verify archive integrity
shasum -a 256 -c SHA256SUMS.txt

# 2. Independently build and axiom-audit all Lean 4 proofs (requires Lean 4 / elan)
lake build HeavyBallPEP
lake env lean HeavyBallPEP/Audit.lean

# 3. Independently verify all exact rational certificates, full-DP dominance, & resultant proofs (Python 3.9+ stdlib only)
python3 verify_certificates.py
```
