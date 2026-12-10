# Standalone Verification Supplement — Heavy-Ball Acceleration Beyond Silver Stepsizes

Accompanies:  
**Andrew Barisser** (`barisser@alum.mit.edu`), *"Machine-Verified Deterministic Heavy-Ball Acceleration Beyond Silver Stepsizes on Smooth Convex and Strongly Convex Functions"* (2026)

---

## Scope

This archive is a minimal, self-contained **certificate verification package** with zero external SDP solver dependencies. It independently verifies:
- All **35 audited Lean 4 declarations** (`HeavyBallPEP`, zero `sorry`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only) covering both smooth convex ($\mu = 0$) and smooth strongly convex ($\mu > 0$) Hilbert-space operator gluing, closing, exact rational base-block certificates, all-$N \ge 2$ smooth convex dominance over balanced Silver/`OBS-S`, exact $N = 2$ ITEM-matching Heavy-Ball, 2-step over-momentum closing $C_2(q, t)$, and all-$\kappa > 1$, all-$k \in \mathbb{N}$ per-cycle strongly convex dominance over the $t_{\mathrm{Sil},2}(q)$-seeded symmetric Silver GD recurrence.
- All **six $\mu = 0$ exact rational certificates** ($N = 2$ full PEP and $B_2, B_4, B_8, B_{12}, B_{16}$) and exact rational interval all-$N$ ($N \in [2, 200]$) DP dominance over full-DP `OBS-S`.
- All **seven $\mu > 0$ exact rational certificates** ($B_4, B_8$ across $\kappa \in \{10, 10^2, 10^3, 10^4\}$) via exact 3D structural nullspace elimination and exact `Fraction` $LDL^\top$, exact rational bisection of $B_2(q)$, the restarted effective rate constant $c_{\mathrm{eff}}$ table ($\kappa = 10\dots 10^6$), and $N = 2$ ITEM / $C_2(q, t)$ checks.

It does not ship the SDP search scripts underlying the secondary numerical benchmarks in Section 6 or Remark 2.2.

---

## Contents

1. **Standalone Exact Rational Verification Script (`verify_certificates.py` + `certificates_data.json` + `sc_certificates_data.json`):**
   Uses Python's standard library (`fractions.Fraction`, `json`, `math`) with zero external dependencies and zero floating-point rounding on all rational certificates and interval dominance bounds:
   - **Stage 1 ($\mu = 0$):** Exact $\mathbb{Q}$ verification of the $N = 2$ full-PEP Heavy-Ball certificate ($\tau_2 = 64931/1048576 < 31/500$).
   - **Stage 2 ($\mu = 0$):** Exact $\mathbb{Q}$ verification of all five $\star$-sparse `UnivSComposable` base blocks ($B_2, B_4, B_8, B_{12}, B_{16}$): non-negativity of all multipliers, exact function-value balance, exact $(x_0 - z)$ and $g(z)$ cancellation, exact Huber nullspace $S_{\mathrm{grad}}\mathbf{1} = 0$, and strict diagonal dominance ($\Delta_{ii} > \sum_{j \ne i}|\Delta_{ij}|$) of $\Delta_{\mathrm{SDD}} = \tilde{S} - R_{\mathbb{Q}}^\top R_{\mathbb{Q}}$.
   - **Stage 3 ($\mu = 0$):** Exact `Fraction` interval-arithmetic certification of all-integer horizon $N = 2\dots 200$ asymmetric $s$-Join DP and balanced dominance over Grimmer–Shu–Wang `OBS-S`.
   - **Stage 4 ($\mu = 0$):** Supplementary 5,000-curvature 1D quadratic adversarial check ($0$ violations).
   - **Stage 5 ($\mu > 0$):** Exact $\mathbb{Q}$ (zero-float) verification of all seven strongly convex Heavy-Ball blocks ($B_4, B_8$ across $\kappa \in \{10, 10^2, 10^3, 10^4\}$): exact spectral identity $p_m(q) = (1-t)/(1-q)$, exact function-value balance, exact 3D structural nullspace $S v_1 = S v_2 = S v_3 = 0$ ($\det = -q(1-q)$), exact `Fraction` $LDL^\top$ strict positive definiteness on $S_{\{2,\dots,m+1\},\{2,\dots,m+1\}}$, and exact `Fraction` interval dominance $t_{\mathrm{HB}} > t_{\mathrm{Sil,DP}}$; exact-$\mathbb{Q}$ polynomial verification of the all-$q$ $N = 2$ ITEM algebraic identity in $\mathbb{Q}[q][s]/(s^2 - (5 - 2q + q^2))$; exact rational bisection of $B_2(q)$; and a cancellation-free ($\epsilon_k = 1 - t_k$) floating-point restarted $c_{\mathrm{eff}}$ table ($\kappa = 10\dots 10^6$) against constant GD, Hernanz's exact log-rate ceiling $-\kappa\log(1 - 8/\kappa)$, and Altschuler–Parrilo Silver GD. *(Dual key convention: `"i,j"` in `certificates_data.json` indexes $I(x_i, x_j)$, whereas `"i,j"` in `sc_certificates_data.json` indexes $I_{q,1}(x_j, x_i)$ so reference-point constraints appear as `"m+1,k"`.)*

2. **Standalone Mathlib-Only Lean 4 Verification Package (`HeavyBallPEP`):**
   Imports only standard Mathlib (`v4.36.0`) with zero external project dependencies, zero `sorry`, and zero `native_decide`:
   - `HeavyBallPEP/RecursiveGluing.lean`: Smooth convex ($\mu = 0$) symmetric and asymmetric $(\alpha, \beta)$ zero-remainder Hilbert-space `s-Join` identities and golden-ratio two-square `f-Join` theorem.
   - `HeavyBallPEP/Verifier.lean`: Pure-`Bool` rational PEP / shifted dyadic-Cholesky + SDD soundness verifier.
   - `HeavyBallPEP/CertData.lean`: Exact rational $\mu = 0$ certificate data for $N = 2$ and $B_2, B_4, B_8, B_{12}, B_{16}$.
   - `HeavyBallPEP/Theorems.lean`: Pure-kernel `decide +kernel` proofs of $N = 2$, $B_2\dots B_{16}$, all-$k$ $B_{16}$ fractal theorems, and all-integer $N \in \mathbb{N}$ operator certification and strict $N \ge 2$ dominance (`hb_all_N_strictly_beats_gsw_balanced`).
   - `HeavyBallPEP/StronglyConvexGluing.lean`: Strongly convex ($\mu > 0$) shift-covariant universal functional $U_{q, t}$, exact 7-weight asymmetric `s-Join` (`sc_univ_sjoin_asym`, `sc_univ_iterated`), 1-step Silver GD base block (`gd1_sc_univ_composable`), exact 3-weight 1-step closing (`sc_univ_closing`), unified 5-weight 2-step Heavy-Ball closing $C_2(q, t)$ (`sc_univ_c2_closing`), and exact $N = 2$ ITEM-matching Heavy-Ball (`hb_n2_item_matching`).
   - `HeavyBallPEP/StronglyConvexHB.lean`: All-$\kappa$ closed-form quintic base block $B_2(q)$ via Weierstrass rationalization, IVT, and shifted-Bernstein SOS (`exists_b2_root_gt_sil2`, `b2_params_and_duals_pos`, `hb_b2_sc_univ_composable`) and all-$\kappa > 1$, all-$k \in \mathbb{N}$ per-cycle strict contraction dominance over the $t_{\mathrm{Sil},2}(q)$-seeded symmetric Silver GD recurrence (`hb_b2_all_kappa_all_k_dominates_silver`).
   - `HeavyBallPEP/Audit.lean` + `LEAN_AUDIT_LOG.txt`: Executable `#print axioms` audit and captured clean build output confirming exclusively `[propext, Classical.choice, Quot.sound]` across all 35 audited declarations.
   - `SHA256SUMS.txt`: SHA-256 checksums for all Lean source files, certificate data, verification script, and figure `.dat` files.

---

## Quick Verification Commands

```bash
# 1. Verify archive integrity
shasum -a 256 -c SHA256SUMS.txt

# 2. Independently build and axiom-audit all Lean 4 proofs (requires Lean 4 / elan)
lake build HeavyBallPEP
lake env lean HeavyBallPEP/Audit.lean

# 3. Independently verify all exact rational certificates & dominance tables (Python 3.9+ stdlib only)
python3 verify_certificates.py
```
