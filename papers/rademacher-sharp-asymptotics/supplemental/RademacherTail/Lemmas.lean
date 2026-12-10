import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic

/-!
# Machine-Verified Analytic Foundations for Sharp Rademacher–Gaussian Tail Asymptotics

Standalone Mathlib-only Lean 4 (`v4.36.0`) formalization of the core real-variable
hyperbolic inequalities, exponential contractions, Graham–Vaaler bounds, finite-sum
Esscher parameter estimates, and lower-bound convexity identities underlying:

  Andrew Barisser,
  "Exact Second-Order Asymptotics and Non-Asymptotic O(1/x^2) Gaussian Tail Bounds
   for Weighted Rademacher Sums" (2026).

Zero `sorry`, zero `native_decide`, standard Lean 4 kernel axioms only.
-/

namespace RademacherTail

open Real Finset BigOperators

/-! ## Part I: Exponential Contractions, Envelopes & Graham–Vaaler Bernoulli Bound -/

/-- **Lemma 1 (One-Line AM–GM Exponential Contraction):**
For all `D ≥ 0` and `α ∈ ℝ`, `exp (-D) * (1 + α * √D) ≤ 1 + α^2 / 4`. -/
theorem amgm_exp_contraction {D α : ℝ} (hD : 0 ≤ D) :
    Real.exp (-D) * (1 + α * Real.sqrt D) ≤ 1 + α ^ 2 / 4 := by
  have hsq : 0 ≤ (Real.sqrt D - α / 2) ^ 2 := sq_nonneg _
  have ham : α * Real.sqrt D ≤ D + α ^ 2 / 4 := by
    have hDsq : Real.sqrt D ^ 2 = D := Real.sq_sqrt hD
    nlinarith
  have h1 : 1 + α * Real.sqrt D ≤ (1 + D) + α ^ 2 / 4 := by linarith
  have hexp_pos : 0 < Real.exp (-D) := Real.exp_pos (-D)
  have hexp_le_one : Real.exp (-D) ≤ 1 := by
    rw [Real.exp_le_one_iff]
    linarith
  have h_add_le : 1 + D ≤ Real.exp D := by
    linarith [Real.add_one_le_exp D]
  have hprod : Real.exp (-D) * (1 + D) ≤ 1 := by
    have hmul := mul_le_mul_of_nonneg_left h_add_le (le_of_lt hexp_pos)
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero] at hmul
    exact hmul
  calc
    Real.exp (-D) * (1 + α * Real.sqrt D)
        ≤ Real.exp (-D) * ((1 + D) + α ^ 2 / 4) :=
          mul_le_mul_of_nonneg_left h1 (le_of_lt hexp_pos)
    _ = Real.exp (-D) * (1 + D) + Real.exp (-D) * (α ^ 2 / 4) := by ring
    _ ≤ 1 + 1 * (α ^ 2 / 4) := by gcongr
    _ = 1 + α ^ 2 / 4 := by ring

/-- **Scaled AM–GM Contraction:**
For `D ≥ 0`, `c < 1`, and `B ∈ ℝ`, `exp (-(1 - c) * D) * (1 + B * √D) ≤ 1 + B^2 / (4 * (1 - c))`. -/
theorem amgm_exp_contraction_scaled {D c B : ℝ} (hD : 0 ≤ D) (hc : c < 1) :
    Real.exp (-(1 - c) * D) * (1 + B * Real.sqrt D) ≤ 1 + B ^ 2 / (4 * (1 - c)) := by
  have h1c : 0 < 1 - c := by linarith
  have hD' : 0 ≤ (1 - c) * D := mul_nonneg (le_of_lt h1c) hD
  have h := amgm_exp_contraction (α := B / Real.sqrt (1 - c)) hD'
  have hsqrt_pos : 0 < Real.sqrt (1 - c) := Real.sqrt_pos.mpr h1c
  have hmul_sqrt : B / Real.sqrt (1 - c) * Real.sqrt ((1 - c) * D) = B * Real.sqrt D := by
    rw [Real.sqrt_mul (le_of_lt h1c)]
    field_simp [ne_of_gt hsqrt_pos]
  have hsq_term : (B / Real.sqrt (1 - c)) ^ 2 / 4 = B ^ 2 / (4 * (1 - c)) := by
    rw [div_pow, Real.sq_sqrt (le_of_lt h1c)]
    field_simp [ne_of_gt h1c]
  rw [hmul_sqrt, hsq_term] at h
  have hneg : -((1 - c) * D) = -(1 - c) * D := by ring
  rw [hneg] at h
  exact h

/-- **Mills-Argument Algebraic Inequality:**
For all `y < 1`, `1 ≤ (1 - y / 2) / √(1 - y)`. -/
theorem one_sub_half_div_sqrt_ge_one {y : ℝ} (hy1 : y < 1) :
    1 ≤ (1 - y / 2) / Real.sqrt (1 - y) := by
  have hpos : 0 < 1 - y := by linarith
  have hsqrt_pos : 0 < Real.sqrt (1 - y) := Real.sqrt_pos.mpr hpos
  rw [le_div_iff₀ hsqrt_pos, one_mul]
  have hnonneg : 0 ≤ 1 - y / 2 := by linarith
  rw [Real.sqrt_le_left hnonneg]
  nlinarith [sq_nonneg y]

/-- **Lemma 4b Cubic Envelope:**
For all `s ≤ 1`, `s * (2 - s)^2 ≤ 32 / 27`. -/
theorem cubic_envelope_32_27 {s : ℝ} (hs1 : s ≤ 1) :
    s * (2 - s) ^ 2 ≤ 32 / 27 := by
  have hfac : 32 / 27 - s * (2 - s) ^ 2 = (3 * s - 2) ^ 2 * (8 - 3 * s) / 27 := by ring
  have h8 : 0 ≤ 8 - 3 * s := by linarith
  have hsq : 0 ≤ (3 * s - 2) ^ 2 := sq_nonneg _
  linarith [mul_nonneg hsq h8]

/-- **Sharp Constant Identity (`3 = 12 / 4`):** -/
theorem sharp_constant_three {x : ℝ} (hx : x ≠ 0) :
    (Real.sqrt 12 / x) ^ 2 / 4 = 3 / x ^ 2 := by
  rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 12)]
  field_simp
  ring

/-- **Optimal Lower-Bound Balance:**
For `x > 0` and all `u ∈ ℝ`, `x * u - (x^4 / 12) * u^2 ≤ 3 / x^2`, with equality at `u = 6 / x^3`. -/
theorem optimal_n_balance {x u : ℝ} (hx : 0 < x) :
    x * u - x ^ 4 / 12 * u ^ 2 ≤ 3 / x ^ 2 := by
  have hne : x ≠ 0 := ne_of_gt hx
  have hsq : 0 ≤ (x ^ 2 * u - 6 / x) ^ 2 / 12 := by positivity
  have hid : 3 / x ^ 2 - (x * u - x ^ 4 / 12 * u ^ 2) = (x ^ 2 * u - 6 / x) ^ 2 / 12 := by
    field_simp [hne]
    ring
  linarith

theorem optimal_n_balance_eq {x : ℝ} (hx : 0 < x) :
    x * (6 / x ^ 3) - x ^ 4 / 12 * (6 / x ^ 3) ^ 2 = 3 / x ^ 2 := by
  have hne : x ≠ 0 := ne_of_gt hx
  field_simp [hne]
  ring

/-- **Graham–Vaaler Bernoulli Generating-Function Bound:**
For all `z > 0`, `z / (1 - exp (-z)) ≤ 1 + z / 2 + z^2 / 12`. -/
theorem graham_vaaler_bernoulli_bound {z : ℝ} (hz : 0 < z) :
    z / (1 - Real.exp (-z)) ≤ 1 + z / 2 + z ^ 2 / 12 := by
  have h1 : 0 < 1 - Real.exp (-z) := by
    have : Real.exp (-z) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    linarith
  rw [div_le_iff₀ h1]
  let g : ℝ → ℝ := fun t => Real.exp t * (1 - t / 2 + t ^ 2 / 12) - (1 + t / 2 + t ^ 2 / 12)
  let g1 : ℝ → ℝ := fun t => Real.exp t * (1 / 2 - t / 3 + t ^ 2 / 12) - (1 / 2 + t / 6)
  let g2 : ℝ → ℝ := fun t => Real.exp t * (1 / 6 - t / 6 + t ^ 2 / 12) - 1 / 6
  have hg2_deriv : ∀ t, HasDerivAt g2 (Real.exp t * (t ^ 2 / 12)) t := by
    intro t
    have hd1 : HasDerivAt (fun s => 1 / 6 - s / 6 + s ^ 2 / 12) (-1 / 6 + 2 * t / 12) t := by
      have ha : HasDerivAt (fun _ : ℝ => (1 : ℝ) / 6) 0 t := hasDerivAt_const t _
      have hb : HasDerivAt (fun s : ℝ => s / 6) (1 / 6) t := by
        simpa using (hasDerivAt_id t).div_const (6 : ℝ)
      have hc : HasDerivAt (fun s : ℝ => s ^ 2 / 12) (2 * t ^ 1 / 12) t := by
        simpa using (hasDerivAt_pow 2 t).div_const (12 : ℝ)
      convert (ha.sub hb).add hc using 1; ring
    have hd := ((Real.hasDerivAt_exp t).mul hd1).sub (hasDerivAt_const t ((1 : ℝ) / 6))
    convert hd using 1; ring
  have hg1_deriv : ∀ t, HasDerivAt g1 (g2 t) t := by
    intro t
    have hd1 : HasDerivAt (fun s => 1 / 2 - s / 3 + s ^ 2 / 12) (-1 / 3 + 2 * t / 12) t := by
      have ha : HasDerivAt (fun _ : ℝ => (1 : ℝ) / 2) 0 t := hasDerivAt_const t _
      have hb : HasDerivAt (fun s : ℝ => s / 3) (1 / 3) t := by
        simpa using (hasDerivAt_id t).div_const (3 : ℝ)
      have hc : HasDerivAt (fun s : ℝ => s ^ 2 / 12) (2 * t ^ 1 / 12) t := by
        simpa using (hasDerivAt_pow 2 t).div_const (12 : ℝ)
      convert (ha.sub hb).add hc using 1; ring
    have hd2 : HasDerivAt (fun s : ℝ => 1 / 2 + s / 6) (1 / 6) t := by
      have ha : HasDerivAt (fun _ : ℝ => (1 : ℝ) / 2) 0 t := hasDerivAt_const t _
      have hb : HasDerivAt (fun s : ℝ => s / 6) (1 / 6) t := by
        simpa using (hasDerivAt_id t).div_const (6 : ℝ)
      convert ha.add hb using 1; ring
    have hd := ((Real.hasDerivAt_exp t).mul hd1).sub hd2
    convert hd using 1; simp only [g2]; ring
  have hg_deriv : ∀ t, HasDerivAt g (g1 t) t := by
    intro t
    have hd1 : HasDerivAt (fun s => 1 - s / 2 + s ^ 2 / 12) (-1 / 2 + 2 * t / 12) t := by
      have ha : HasDerivAt (fun _ : ℝ => (1 : ℝ)) 0 t := hasDerivAt_const t _
      have hb : HasDerivAt (fun s : ℝ => s / 2) (1 / 2) t := by
        simpa using (hasDerivAt_id t).div_const (2 : ℝ)
      have hc : HasDerivAt (fun s : ℝ => s ^ 2 / 12) (2 * t ^ 1 / 12) t := by
        simpa using (hasDerivAt_pow 2 t).div_const (12 : ℝ)
      convert (ha.sub hb).add hc using 1; ring
    have hd2 : HasDerivAt (fun s : ℝ => 1 + s / 2 + s ^ 2 / 12) (1 / 2 + 2 * t / 12) t := by
      have ha : HasDerivAt (fun _ : ℝ => (1 : ℝ)) 0 t := hasDerivAt_const t _
      have hb : HasDerivAt (fun s : ℝ => s / 2) (1 / 2) t := by
        simpa using (hasDerivAt_id t).div_const (2 : ℝ)
      have hc : HasDerivAt (fun s : ℝ => s ^ 2 / 12) (2 * t ^ 1 / 12) t := by
        simpa using (hasDerivAt_pow 2 t).div_const (12 : ℝ)
      convert (ha.add hb).add hc using 1; ring
    have hd := ((Real.hasDerivAt_exp t).mul hd1).sub hd2
    convert hd using 1; simp only [g1]; ring
  have h0_mem : (0 : ℝ) ∈ Set.Ici (0 : ℝ) := Set.mem_Ici.mpr (le_refl 0)
  have hg2_mono : MonotoneOn g2 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hg2_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hg2_deriv t).differentiableAt.differentiableWithinAt)
      (fun t _ => by rw [(hg2_deriv t).deriv]; positivity)
  have hg2_nonneg : ∀ t ∈ Set.Ici (0 : ℝ), 0 ≤ g2 t := fun t ht => by
    have := hg2_mono h0_mem ht ht
    simpa [g2] using this
  have hg1_mono : MonotoneOn g1 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hg1_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hg1_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by rw [(hg1_deriv t).deriv]; exact hg2_nonneg t (interior_subset ht))
  have hg1_nonneg : ∀ t ∈ Set.Ici (0 : ℝ), 0 ≤ g1 t := fun t ht => by
    have := hg1_mono h0_mem ht ht
    simpa [g1] using this
  have hg_mono : MonotoneOn g (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hg_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hg_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by rw [(hg_deriv t).deriv]; exact hg1_nonneg t (interior_subset ht))
  have hgz : 0 ≤ g z := by
    have := hg_mono h0_mem (le_of_lt hz) (le_of_lt hz)
    simpa [g] using this
  have hexp_pos : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hmul : 0 ≤ Real.exp (-z) * g z := mul_nonneg (le_of_lt hexp_pos) hgz
  have hid : Real.exp (-z) * g z = (1 + z / 2 + z ^ 2 / 12) * (1 - Real.exp (-z)) - z := by
    simp only [g]
    have hcancel : Real.exp (-z) * Real.exp z = 1 := by
      rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
    linear_combination (1 - z / 2 + z ^ 2 / 12) * hcancel
  linarith

theorem graham_vaaler_integral_bound {lam h : ℝ} (hlam : 0 < lam) (hh : 0 < h) :
    h / (1 - Real.exp (-(lam * h))) ≤ 1 / lam + h / 2 + lam * h ^ 2 / 12 := by
  have hz : 0 < lam * h := mul_pos hlam hh
  have hb := graham_vaaler_bernoulli_bound hz
  have h1 : 0 < 1 - Real.exp (-(lam * h)) := by
    have : Real.exp (-(lam * h)) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    linarith
  have hdiv := div_le_div_of_nonneg_right hb (le_of_lt hlam)
  have hlhs : lam * h / (1 - Real.exp (-(lam * h))) / lam = h / (1 - Real.exp (-(lam * h))) := by
    field_simp [ne_of_gt hlam, ne_of_gt h1]
  have hrhs : (1 + lam * h / 2 + (lam * h) ^ 2 / 12) / lam = 1 / lam + h / 2 + lam * h ^ 2 / 12 := by
    field_simp [ne_of_gt hlam]
  linarith

/-! ## Part II: Cumulant Gap `ψ(u)` & Full Real-Variable Hyperbolic Lemmas 2–5 -/

/-- The Rademacher cumulant-gap function `ψ(u) = u^2 / 2 - log (cosh u)`. -/
noncomputable def psi (u : ℝ) : ℝ := u ^ 2 / 2 - Real.log (Real.cosh u)

@[simp] theorem psi_zero : psi 0 = 0 := by simp [psi]

theorem psi_even (u : ℝ) : psi (-u) = psi u := by
  simp [psi, Real.cosh_neg]

theorem cosh_three_mul (t : ℝ) : Real.cosh (3 * t) = 4 * Real.cosh t ^ 3 - 3 * Real.cosh t := by
  rw [Real.cosh_eq, Real.cosh_eq]
  have h1 : Real.exp (3 * t) = Real.exp t ^ 3 := by rw [← Real.exp_nat_mul]; norm_num
  have h2 : Real.exp (-(3 * t)) = Real.exp (-t) ^ 3 := by
    rw [show -(3 * t) = (3 : ℕ) * (-t) by push_cast; ring, Real.exp_nat_mul]
  have h3 : Real.exp t * Real.exp (-t) = 1 := by rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  rw [h1, h2]
  linear_combination -(3 / 2) * (Real.exp t + Real.exp (-t)) * h3

theorem sinh_three_mul (t : ℝ) :
    Real.sinh (3 * t) = 4 * Real.sinh t * Real.cosh t ^ 2 - Real.sinh t := by
  rw [Real.sinh_eq, Real.sinh_eq, Real.cosh_eq]
  have h1 : Real.exp (3 * t) = Real.exp t ^ 3 := by rw [← Real.exp_nat_mul]; norm_num
  have h2 : Real.exp (-(3 * t)) = Real.exp (-t) ^ 3 := by
    rw [show -(3 * t) = (3 : ℕ) * (-t) by push_cast; ring, Real.exp_nat_mul]
  have h3 : Real.exp t * Real.exp (-t) = 1 := by rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  rw [h1, h2]
  linear_combination -(1 / 2) * (Real.exp t - Real.exp (-t)) * h3

theorem hasDerivAt_tanh' (u : ℝ) : HasDerivAt Real.tanh (1 / Real.cosh u ^ 2) u := by
  have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
  have h1 : HasDerivAt (fun x => Real.sinh x / Real.cosh x)
      ((Real.cosh u * Real.cosh u - Real.sinh u * Real.sinh u) / Real.cosh u ^ 2) u :=
    (Real.hasDerivAt_sinh u).div (Real.hasDerivAt_cosh u) hc
  have hcs : Real.cosh u * Real.cosh u - Real.sinh u * Real.sinh u = 1 := by
    have := Real.cosh_sq_sub_sinh_sq u
    nlinarith
  rw [hcs] at h1
  convert h1 using 1
  ext x
  exact Real.tanh_eq_sinh_div_cosh x

theorem hasDerivAt_psi (u : ℝ) : HasDerivAt psi (u - Real.tanh u) u := by
  have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
  have h1 : HasDerivAt (fun x => x ^ 2 / 2) u u := by
    have := (hasDerivAt_pow 2 u).div_const (2 : ℝ)
    convert this using 1; ring
  have h2 : HasDerivAt (fun x => Real.log (Real.cosh x)) (Real.sinh u / Real.cosh u) u :=
    (Real.hasDerivAt_cosh u).log hc
  have h3 := h1.sub h2
  rw [← Real.tanh_eq_sinh_div_cosh] at h3
  exact h3

/-- Elementary inequality: `u ≤ sinh u` for all `u ≥ 0`. -/
theorem self_le_sinh {u : ℝ} (hu : 0 ≤ u) : u ≤ Real.sinh u := by
  have hd : ∀ t : ℝ, HasDerivAt (fun x => Real.sinh x - x) (Real.cosh t - 1) t :=
    fun t => (Real.hasDerivAt_sinh t).sub (hasDerivAt_id t)
  have hmono : MonotoneOn (fun t => Real.sinh t - t) (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hd t).continuousAt.continuousWithinAt)
      (fun t _ => (hd t).differentiableAt.differentiableWithinAt)
      (fun t _ => by rw [(hd t).deriv]; linarith [Real.one_le_cosh t])
  have := hmono (Set.mem_Ici.mpr (le_refl 0)) hu hu
  simpa using this

/-- Elementary inequality: `tanh u ≤ u` for all `u ≥ 0`. -/
theorem tanh_le_self {u : ℝ} (hu : 0 ≤ u) : Real.tanh u ≤ u := by
  have hd : ∀ t : ℝ, HasDerivAt (fun x => x - Real.tanh x) (1 - 1 / Real.cosh t ^ 2) t :=
    fun t => (hasDerivAt_id t).sub (hasDerivAt_tanh' t)
  have hmono : MonotoneOn (fun t => t - Real.tanh t) (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hd t).continuousAt.continuousWithinAt)
      (fun t _ => (hd t).differentiableAt.differentiableWithinAt)
      (fun t _ => by
        rw [(hd t).deriv]
        have hc : 1 ≤ Real.cosh t := Real.one_le_cosh t
        have hc2 : 1 ≤ Real.cosh t ^ 2 := by nlinarith
        have hdiv : 1 / Real.cosh t ^ 2 ≤ 1 := by
          rw [div_le_one (by positivity)]; exact hc2
        linarith)
  have := hmono (Set.mem_Ici.mpr (le_refl 0)) hu hu
  simpa using this

/-- Nonnegativity of the cumulant gap `ψ(u) ≥ 0` for all `u ∈ ℝ`. -/
theorem psi_nonneg (u : ℝ) : 0 ≤ psi u := by
  suffices h : ∀ v : ℝ, 0 ≤ v → 0 ≤ psi v by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · rw [← psi_even]; exact h (-u) (by linarith)
  intro v hv
  have hmono : MonotoneOn psi (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hasDerivAt_psi t).continuousAt.continuousWithinAt)
      (fun t _ => (hasDerivAt_psi t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hasDerivAt_psi t).deriv]
        linarith [tanh_le_self (interior_subset ht)])
  have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
  simpa [psi_zero] using this

/-- **Lemma 5 (Full Real-Variable Mean-Shift Lower Bound — Exact Constant `2`):**
For all `u ∈ ℝ`, `2 * ψ(u) ≤ u * (u - tanh u)`. -/
theorem lemma5_mean_shift (u : ℝ) : 2 * psi u ≤ u * (u - Real.tanh u) := by
  suffices h : ∀ v : ℝ, 0 ≤ v → 2 * psi v ≤ v * (v - Real.tanh v) by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · have := h (-u) (by linarith)
      rw [psi_even, Real.tanh_neg] at this
      linarith
  intro v hv
  let f5 : ℝ → ℝ := fun t => 2 * Real.log (Real.cosh t) - t * Real.tanh t
  have hf5_deriv : ∀ t, HasDerivAt f5 ((Real.sinh (2 * t) - 2 * t) / (2 * Real.cosh t ^ 2)) t := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have hlog : HasDerivAt (fun x => 2 * Real.log (Real.cosh x)) (2 * (Real.sinh t / Real.cosh t)) t :=
      ((Real.hasDerivAt_cosh t).log hc).const_mul 2
    have hmul : HasDerivAt (fun x => x * Real.tanh x)
        (1 * Real.tanh t + t * (1 / Real.cosh t ^ 2)) t :=
      (hasDerivAt_id t).mul (hasDerivAt_tanh' t)
    have hd := hlog.sub hmul
    convert hd using 1
    rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_two_mul]
    field_simp [hc]
    ring
  have hmono : MonotoneOn f5 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hf5_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hf5_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hf5_deriv t).deriv]
        have ht0 : 0 ≤ t := interior_subset ht
        have hnum : 0 ≤ Real.sinh (2 * t) - 2 * t := by
          linarith [self_le_sinh (by linarith : 0 ≤ 2 * t)]
        exact div_nonneg hnum (by positivity))
  have hge : 0 ≤ f5 v := by
    have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
    simpa [f5] using this
  simp only [f5, psi] at hge ⊢
  linarith

/-! ### Power-Series Infrastructure for `cosh(a u)` and `sinh(a u)` -/

theorem hasSum_real_exp (z : ℝ) :
    HasSum (fun n : ℕ => z ^ n / (Nat.factorial n : ℝ)) (Real.exp z) := by
  rw [Real.exp_eq_exp_ℝ]
  exact NormedSpace.expSeries_div_hasSum_exp z

theorem hasSum_cosh_even (z : ℝ) :
    HasSum (fun k : ℕ => z ^ (2 * k) / (Nat.factorial (2 * k) : ℝ)) (Real.cosh z) := by
  have hpos := hasSum_real_exp z
  have hneg := hasSum_real_exp (-z)
  have havg : HasSum (fun n : ℕ => (z ^ n + (-z) ^ n) / (2 * (Nat.factorial n : ℝ))) (Real.cosh z) := by
    have hsum := (hpos.add hneg).div_const (2 : ℝ)
    rw [← Real.cosh_eq] at hsum
    convert hsum using 1
    ext n; ring
  have hzero : ∀ n : ℕ, n ∉ Set.range (fun k : ℕ => 2 * k) →
      (z ^ n + (-z) ^ n) / (2 * (Nat.factorial n : ℝ)) = 0 := by
    intro n hn
    have hodd : Odd n := by
      rcases Nat.even_or_odd n with ⟨k, hk⟩ | hodd
      · exact False.elim (hn ⟨k, by dsimp only; omega⟩)
      · exact hodd
    rw [hodd.neg_pow]
    ring
  have hinj : Function.Injective (fun k : ℕ => 2 * k) := fun a b h => by dsimp only at h; omega
  have hpull : HasSum (fun k : ℕ => (z ^ (2 * k) + (-z) ^ (2 * k)) / (2 * (Nat.factorial (2 * k) : ℝ))) (Real.cosh z) :=
    (hinj.hasSum_iff hzero).mpr havg
  convert hpull using 1
  ext k
  have hev : Even (2 * k) := even_two_mul k
  rw [hev.neg_pow]
  ring

theorem hasSum_sinh_odd (z : ℝ) :
    HasSum (fun k : ℕ => z ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ)) (Real.sinh z) := by
  have hpos := hasSum_real_exp z
  have hneg := hasSum_real_exp (-z)
  have havg : HasSum (fun n : ℕ => (z ^ n - (-z) ^ n) / (2 * (Nat.factorial n : ℝ))) (Real.sinh z) := by
    have hsum := (hpos.sub hneg).div_const (2 : ℝ)
    rw [← Real.sinh_eq] at hsum
    convert hsum using 1
    ext n; ring
  have hzero : ∀ n : ℕ, n ∉ Set.range (fun k : ℕ => 2 * k + 1) →
      (z ^ n - (-z) ^ n) / (2 * (Nat.factorial n : ℝ)) = 0 := by
    intro n hn
    have hev : Even n := by
      rcases Nat.even_or_odd n with hev | ⟨k, hk⟩
      · exact hev
      · exact False.elim (hn ⟨k, by dsimp only; omega⟩)
    rw [hev.neg_pow]
    ring
  have hinj : Function.Injective (fun k : ℕ => 2 * k + 1) := fun a b h => by dsimp only at h; omega
  have hpull : HasSum (fun k : ℕ => (z ^ (2 * k + 1) - (-z) ^ (2 * k + 1)) / (2 * (Nat.factorial (2 * k + 1) : ℝ))) (Real.sinh z) :=
    (hinj.hasSum_iff hzero).mpr havg
  convert hpull using 1
  ext k
  have hodd : Odd (2 * k + 1) := odd_two_mul_add_one k
  rw [hodd.neg_pow]
  ring

theorem hasSum_u2_sinh (u : ℝ) :
    HasSum (fun k : ℕ => ((2 * k + 1) * (2 * k) : ℝ) * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ))
      (u ^ 2 * Real.sinh u) := by
  have hs := (hasSum_sinh_odd u).mul_left (u ^ 2)
  rw [← hasSum_nat_add_iff' 1]
  simp only [Finset.sum_range_one, Nat.cast_zero, mul_zero, zero_mul, zero_div, sub_zero]
  convert hs using 1
  ext k
  have hfac1 : (Nat.factorial (2 * (k + 1) + 1) : ℝ) =
      ((2 * (k + 1) + 1 : ℕ) : ℝ) * ((2 * (k + 1) : ℕ) : ℝ) * (Nat.factorial (2 * k + 1) : ℝ) := by
    have h1 : 2 * (k + 1) + 1 = (2 * k + 2) + 1 := by omega
    have h2 : 2 * (k + 1) = (2 * k + 1) + 1 := by omega
    rw [h1, Nat.factorial_succ, h2, Nat.factorial_succ]
    push_cast
    ring
  rw [hfac1]
  have hpow : u ^ (2 * (k + 1) + 1) = u ^ 2 * u ^ (2 * k + 1) := by
    rw [show 2 * (k + 1) + 1 = 2 + (2 * k + 1) by omega, pow_add]
  rw [hpow]
  have hne1 : ((2 * (k + 1) + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne2 : ((2 * (k + 1) : ℕ) : ℝ) ≠ 0 := by positivity
  have hne3 : (Nat.factorial (2 * k + 1) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp

theorem hasSum_u3_cosh (u : ℝ) :
    HasSum (fun k : ℕ =>
      (if k = 0 then (0 : ℝ) else ((2 * k + 1) * (2 * k) * (2 * k - 1) : ℝ) * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ)))
      (u ^ 3 * Real.cosh u) := by
  have hc := (hasSum_cosh_even u).mul_left (u ^ 3)
  rw [← hasSum_nat_add_iff' 1]
  simp only [Finset.sum_range_one, ↓reduceIte, sub_zero]
  convert hc using 1
  ext k
  simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte]
  have hfac : (Nat.factorial (2 * (k + 1) + 1) : ℝ) =
      ((2 * k + 3 : ℕ) : ℝ) * ((2 * k + 2 : ℕ) : ℝ) * ((2 * k + 1 : ℕ) : ℝ) * (Nat.factorial (2 * k) : ℝ) := by
    have h1 : 2 * (k + 1) + 1 = (2 * k + 2) + 1 := by omega
    rw [h1, Nat.factorial_succ, show 2 * k + 2 = (2 * k + 1) + 1 by omega,
        Nat.factorial_succ, Nat.factorial_succ]
    push_cast
    ring
  rw [hfac]
  have hpow : u ^ (2 * (k + 1) + 1) = u ^ 3 * u ^ (2 * k) := by
    rw [show 2 * (k + 1) + 1 = 3 + 2 * k by omega, pow_add]
  rw [hpow]
  have hne1 : ((2 * k + 3 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne2 : ((2 * k + 2 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne3 : ((2 * k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne4 : (Nat.factorial (2 * k) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp
  ring

theorem hasSum_u4_sinh (u : ℝ) :
    HasSum (fun k : ℕ =>
      (if k < 2 then (0 : ℝ) else
        ((2 * k + 1) * (2 * k) * (2 * k - 1) * (2 * k - 2) : ℝ) * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ)))
      (u ^ 4 * Real.sinh u) := by
  have hs := (hasSum_sinh_odd u).mul_left (u ^ 4)
  rw [← hasSum_nat_add_iff' 2]
  rw [Finset.sum_range_succ, Finset.sum_range_one]; simp
  convert hs using 1
  ext k
  have hfac : (Nat.factorial (2 * (k + 2) + 1) : ℝ) =
      ((2 * k + 5 : ℕ) : ℝ) * ((2 * k + 4 : ℕ) : ℝ) * ((2 * k + 3 : ℕ) : ℝ) * ((2 * k + 2 : ℕ) : ℝ) *
        (Nat.factorial (2 * k + 1) : ℝ) := by
    have h1 : 2 * (k + 2) + 1 = (2 * k + 4) + 1 := by omega
    rw [h1, Nat.factorial_succ, show 2 * k + 4 = (2 * k + 3) + 1 by omega,
        Nat.factorial_succ, show 2 * k + 3 = (2 * k + 2) + 1 by omega,
        Nat.factorial_succ, show 2 * k + 2 = (2 * k + 1) + 1 by omega, Nat.factorial_succ]
    push_cast
    ring
  rw [hfac]
  have hpow : u ^ (2 * (k + 2) + 1) = u ^ 4 * u ^ (2 * k + 1) := by
    rw [show 2 * (k + 2) + 1 = 4 + (2 * k + 1) by omega, pow_add]
  rw [hpow]
  have hne1 : ((2 * k + 5 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne2 : ((2 * k + 4 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne3 : ((2 * k + 3 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne4 : ((2 * k + 2 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne5 : (Nat.factorial (2 * k + 1) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp
  ring

theorem hasSum_u_cosh_mul (a u : ℝ) :
    HasSum (fun k : ℕ => ((2 * k + 1 : ℕ) : ℝ) * a ^ (2 * k) * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ))
      (u * Real.cosh (a * u)) := by
  have hc := (hasSum_cosh_even (a * u)).mul_left u
  convert hc using 1
  ext k
  rw [Nat.factorial_succ, mul_pow, pow_succ]
  have hne1 : ((2 * k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne2 : (Nat.factorial (2 * k) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp

theorem hasSum_sinh_mul (a u : ℝ) :
    HasSum (fun k : ℕ => a ^ (2 * k + 1) * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ))
      (Real.sinh (a * u)) := by
  have hs := hasSum_sinh_odd (a * u)
  convert hs using 1
  ext k
  rw [mul_pow]

/-! ### Exact Power-Series Coefficient Positivity & Full Real-Variable Lemmas 2, 3, 4a, 4b -/

/-- **Lemma 2 Power-Series Positivity (`4 cosh^3(u) f₂'(u)`):** -/
theorem lemma2_taylor_coeff_pos (k : ℕ) (hk : 2 ≤ k) :
    (32 * k ^ 2 : ℤ) < (20 * (k : ℤ) - 26) * (3 : ℤ) ^ (2 * k) + 60 * (k : ℤ) + 26 := by
  have hpow : ∀ n : ℕ, 2 ≤ n → 3 * (n : ℤ) ^ 2 < (3 : ℤ) ^ (2 * n) := by
    intro n hn
    induction n, hn using Nat.le_induction with
    | base => norm_num
    | succ m hm ih =>
      have hm2 : (2 : ℤ) ≤ m := by exact_mod_cast hm
      have hpow_step : (3 : ℤ) ^ (2 * (m + 1)) = 9 * (3 : ℤ) ^ (2 * m) := by
        rw [show 2 * (m + 1) = 2 * m + 2 by omega, pow_add]
        ring
      rw [hpow_step]
      push_cast
      nlinarith
  have hk_int : (2 : ℤ) ≤ k := by exact_mod_cast hk
  have h1 : 3 * (k : ℤ) ^ 2 < (3 : ℤ) ^ (2 * k) := hpow k hk
  have h2 : (14 : ℤ) ≤ 20 * (k : ℤ) - 26 := by linarith
  have h3 : 14 * (3 * (k : ℤ) ^ 2) ≤ (20 * (k : ℤ) - 26) * (3 : ℤ) ^ (2 * k) := by nlinarith
  nlinarith

/-- **Lemma 2 (Full Real-Variable Variance-Deficit Bound — Exact Constant `12`):**
For all `u ∈ ℝ`, `u^2 * tanh(u)^2 ≤ 12 * ψ(u)`. -/
theorem lemma2_variance_deficit (u : ℝ) : u ^ 2 * Real.tanh u ^ 2 ≤ 12 * psi u := by
  suffices h : ∀ v : ℝ, 0 ≤ v → v ^ 2 * Real.tanh v ^ 2 ≤ 12 * psi v by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · have := h (-u) (by linarith)
      rw [psi_even, Real.tanh_neg] at this
      simpa using this
  intro v hv
  let f2 : ℝ → ℝ := fun t => 12 * psi t - t ^ 2 * Real.tanh t ^ 2
  have hf2_deriv : ∀ t, HasDerivAt f2
      ((10 * t * Real.cosh (3 * t) + 38 * t * Real.cosh t - 12 * Real.sinh (3 * t)
        - 12 * Real.sinh t - 8 * t ^ 2 * Real.sinh t) / (4 * Real.cosh t ^ 3)) t := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have h1 : HasDerivAt (fun x => 12 * psi x) (12 * (t - Real.tanh t)) t :=
      (hasDerivAt_psi t).const_mul 12
    have h2 : HasDerivAt (fun x => x ^ 2 * Real.tanh x ^ 2)
        (2 * t * Real.tanh t ^ 2 + t ^ 2 * (2 * Real.tanh t * (1 / Real.cosh t ^ 2))) t := by
      have ha : HasDerivAt (fun x : ℝ => x ^ 2) (2 * t) t := by
        simpa using hasDerivAt_pow 2 t
      have hb : HasDerivAt (fun x : ℝ => Real.tanh x ^ 2) (2 * Real.tanh t * (1 / Real.cosh t ^ 2)) t := by
        have hp := (hasDerivAt_tanh' t).mul (hasDerivAt_tanh' t)
        convert hp using 1
        · ext x; simp only [Pi.mul_apply]; ring
        · ring
      exact ha.mul hb
    have hd := h1.sub h2
    convert hd using 1
    rw [Real.tanh_eq_sinh_div_cosh, cosh_three_mul, sinh_three_mul]
    have hcs : Real.cosh t ^ 2 - Real.sinh t ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq t
    field_simp [hc]
    linear_combination (-8 * t * Real.cosh t) * hcs
  have hnum_nonneg : ∀ t : ℝ, 0 ≤ t →
      0 ≤ 10 * t * Real.cosh (3 * t) + 38 * t * Real.cosh t - 12 * Real.sinh (3 * t)
        - 12 * Real.sinh t - 8 * t ^ 2 * Real.sinh t := by
    intro t ht
    have hs1 := (hasSum_u_cosh_mul 3 t).mul_left 10
    have hs2 := (hasSum_u_cosh_mul 1 t).mul_left 38
    have hs3 := (hasSum_sinh_mul 3 t).mul_left 12
    have hs4 := (hasSum_sinh_mul 1 t).mul_left 12
    have hs5 := (hasSum_u2_sinh t).mul_left 8
    have hcomb := (((hs1.add hs2).sub hs3).sub hs4).sub hs5
    have hcomb_eq : HasSum (fun k : ℕ =>
        (((20 * (k : ℤ) - 26) * (3 : ℤ) ^ (2 * k) - 32 * (k : ℤ) ^ 2 + 60 * (k : ℤ) + 26 : ℤ) : ℝ)
          * t ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ))
        (10 * t * Real.cosh (3 * t) + 38 * t * Real.cosh t - 12 * Real.sinh (3 * t)
          - 12 * Real.sinh t - 8 * t ^ 2 * Real.sinh t) := by
      convert hcomb using 1
      · ext k
        have h3pow : (3 : ℝ) ^ (2 * k + 1) = 3 * (3 : ℝ) ^ (2 * k) := by rw [pow_succ]; ring
        rw [h3pow]
        push_cast
        ring
      · simp only [one_mul]; ring
    apply hcomb_eq.nonneg
    intro k
    have hc_nonneg : (0 : ℝ) ≤ (((20 * (k : ℤ) - 26) * (3 : ℤ) ^ (2 * k) - 32 * (k : ℤ) ^ 2 + 60 * (k : ℤ) + 26 : ℤ) : ℝ) := by
      by_cases hk0 : k = 0
      · subst hk0; norm_num
      · by_cases hk1 : k = 1
        · subst hk1; norm_num
        · have hk2 : 2 ≤ k := by omega
          have hpos := lemma2_taylor_coeff_pos k hk2
          have hint : (0 : ℤ) ≤ (20 * (k : ℤ) - 26) * (3 : ℤ) ^ (2 * k) - 32 * (k : ℤ) ^ 2 + 60 * (k : ℤ) + 26 := by
            linarith
          exact_mod_cast hint
    positivity
  have hmono : MonotoneOn f2 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hf2_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hf2_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hf2_deriv t).deriv]
        exact div_nonneg (hnum_nonneg t (interior_subset ht)) (by have := Real.cosh_pos t; positivity))
  have hge : 0 ≤ f2 v := by
    have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
    simpa [f2] using this
  simp only [f2] at hge
  linarith

/-- **Lemma 3 Power-Series Positivity (`4 cosh^3(u) f₃'(u)`):** -/
theorem lemma3_taylor_coeff_pos (k : ℕ) (hk : 2 ≤ k) :
    (16 * k ^ 2 : ℤ) < 6 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) + 10 * (k : ℤ) + 6 := by
  have hpow : ∀ n : ℕ, 2 ≤ n → 3 * (n : ℤ) ^ 2 < (3 : ℤ) ^ (2 * n) := by
    intro n hn
    induction n, hn using Nat.le_induction with
    | base => norm_num
    | succ m hm ih =>
      have hm2 : (2 : ℤ) ≤ m := by exact_mod_cast hm
      have hpow_step : (3 : ℤ) ^ (2 * (m + 1)) = 9 * (3 : ℤ) ^ (2 * m) := by
        rw [show 2 * (m + 1) = 2 * m + 2 by omega, pow_add]
        ring
      rw [hpow_step]
      push_cast
      nlinarith
  have hk_int : (2 : ℤ) ≤ k := by exact_mod_cast hk
  have h1 : 3 * (k : ℤ) ^ 2 < (3 : ℤ) ^ (2 * k) := hpow k hk
  have h2 : (6 : ℤ) ≤ 6 * ((k : ℤ) - 1) := by linarith
  have h3 : 6 * (3 * (k : ℤ) ^ 2) ≤ 6 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) := by nlinarith
  nlinarith

/-- **Lemma 3 (Full Real-Variable Mills-Argument Shift Bound — Exact Constant `2`):**
For all `u ∈ ℝ`, `u * tanh u - u^2 / cosh(u)^2 - (1/2) * u^2 * tanh(u)^2 ≤ 2 * ψ(u)`. -/
theorem lemma3_mills_shift (u : ℝ) :
    u * Real.tanh u - u ^ 2 / Real.cosh u ^ 2 - (1 / 2) * u ^ 2 * Real.tanh u ^ 2 ≤ 2 * psi u := by
  suffices h : ∀ v : ℝ, 0 ≤ v →
      v * Real.tanh v - v ^ 2 / Real.cosh v ^ 2 - (1 / 2) * v ^ 2 * Real.tanh v ^ 2 ≤ 2 * psi v by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · have := h (-u) (by linarith)
      rw [psi_even, Real.tanh_neg, Real.cosh_neg] at this
      have hneg_sq : (-u) ^ 2 = u ^ 2 := by ring
      have hneg_t : (-u) * (-Real.tanh u) = u * Real.tanh u := by ring
      have hneg_tsq : (-Real.tanh u) ^ 2 = Real.tanh u ^ 2 := by ring
      rw [hneg_sq, hneg_t, hneg_tsq] at this
      exact this
  intro v hv
  let f3 : ℝ → ℝ := fun t => 2 * t ^ 2 - 2 * Real.log (Real.cosh t) - t * Real.tanh t - (1 / 2) * t ^ 2 * Real.tanh t ^ 2
  have hf3_eq : ∀ t, f3 t = 2 * psi t - (t * Real.tanh t - t ^ 2 / Real.cosh t ^ 2 - (1 / 2) * t ^ 2 * Real.tanh t ^ 2) := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have hcs : Real.cosh t ^ 2 - Real.sinh t ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq t
    simp only [f3, psi, Real.tanh_eq_sinh_div_cosh]
    field_simp [hc]
    linear_combination (2 * t ^ 2) * hcs
  have hf3_deriv : ∀ t, HasDerivAt f3
      ((3 * t * Real.cosh (3 * t) + 9 * t * Real.cosh t - 3 * Real.sinh (3 * t)
        - 3 * Real.sinh t - 4 * t ^ 2 * Real.sinh t) / (4 * Real.cosh t ^ 3)) t := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have h1 : HasDerivAt (fun x : ℝ => 2 * x ^ 2) (4 * t) t := by
      convert (hasDerivAt_pow 2 t).const_mul 2 using 1; ring
    have h2 : HasDerivAt (fun x => 2 * Real.log (Real.cosh x)) (2 * (Real.sinh t / Real.cosh t)) t :=
      ((Real.hasDerivAt_cosh t).log hc).const_mul 2
    have h3 : HasDerivAt (fun x => x * Real.tanh x)
        (1 * Real.tanh t + t * (1 / Real.cosh t ^ 2)) t :=
      (hasDerivAt_id t).mul (hasDerivAt_tanh' t)
    have h4 : HasDerivAt (fun x => (1 / 2) * x ^ 2 * Real.tanh x ^ 2)
        ((1 / 2) * (2 * t * Real.tanh t ^ 2 + t ^ 2 * (2 * Real.tanh t * (1 / Real.cosh t ^ 2)))) t := by
      have ha : HasDerivAt (fun x : ℝ => x ^ 2) (2 * t) t := by simpa using hasDerivAt_pow 2 t
      have hb : HasDerivAt (fun x : ℝ => Real.tanh x ^ 2) (2 * Real.tanh t * (1 / Real.cosh t ^ 2)) t := by
        have hp := (hasDerivAt_tanh' t).mul (hasDerivAt_tanh' t)
        convert hp using 1
        · ext x; simp only [Pi.mul_apply]; ring
        · ring
      have hmul := (ha.mul hb).const_mul (1 / 2 : ℝ)
      convert hmul using 1
      ext x; simp only [Pi.mul_apply]; ring
    have hd := ((h1.sub h2).sub h3).sub h4
    convert hd using 1
    rw [Real.tanh_eq_sinh_div_cosh, cosh_three_mul, sinh_three_mul]
    have hcs : Real.cosh t ^ 2 - Real.sinh t ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq t
    field_simp [hc]
    linear_combination (-4 * t * Real.cosh t) * hcs
  have hnum_nonneg : ∀ t : ℝ, 0 ≤ t →
      0 ≤ 3 * t * Real.cosh (3 * t) + 9 * t * Real.cosh t - 3 * Real.sinh (3 * t)
        - 3 * Real.sinh t - 4 * t ^ 2 * Real.sinh t := by
    intro t ht
    have hs1 := (hasSum_u_cosh_mul 3 t).mul_left 3
    have hs2 := (hasSum_u_cosh_mul 1 t).mul_left 9
    have hs3 := (hasSum_sinh_mul 3 t).mul_left 3
    have hs4 := (hasSum_sinh_mul 1 t).mul_left 3
    have hs5 := (hasSum_u2_sinh t).mul_left 4
    have hcomb := (((hs1.add hs2).sub hs3).sub hs4).sub hs5
    have hcomb_eq : HasSum (fun k : ℕ =>
        ((6 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) - 16 * (k : ℤ) ^ 2 + 10 * (k : ℤ) + 6 : ℤ) : ℝ)
          * t ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ))
        (3 * t * Real.cosh (3 * t) + 9 * t * Real.cosh t - 3 * Real.sinh (3 * t)
          - 3 * Real.sinh t - 4 * t ^ 2 * Real.sinh t) := by
      convert hcomb using 1
      · ext k
        have h3pow : (3 : ℝ) ^ (2 * k + 1) = 3 * (3 : ℝ) ^ (2 * k) := by rw [pow_succ]; ring
        rw [h3pow]
        push_cast
        ring
      · simp only [one_mul]; ring
    apply hcomb_eq.nonneg
    intro k
    have hc_nonneg : (0 : ℝ) ≤ ((6 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) - 16 * (k : ℤ) ^ 2 + 10 * (k : ℤ) + 6 : ℤ) : ℝ) := by
      by_cases hk0 : k = 0
      · subst hk0; norm_num
      · by_cases hk1 : k = 1
        · subst hk1; norm_num
        · have hk2 : 2 ≤ k := by omega
          have hpos := lemma3_taylor_coeff_pos k hk2
          have hint : (0 : ℤ) ≤ 6 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) - 16 * (k : ℤ) ^ 2 + 10 * (k : ℤ) + 6 := by
            linarith
          exact_mod_cast hint
    positivity
  have hmono : MonotoneOn f3 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hf3_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hf3_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hf3_deriv t).deriv]
        exact div_nonneg (hnum_nonneg t (interior_subset ht)) (by have := Real.cosh_pos t; positivity))
  have hge : 0 ≤ f3 v := by
    have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
    simpa [f3] using this
  rw [hf3_eq v] at hge
  linarith

/-- **Lemma 4a Power-Series Positivity (`4 cosh^3(u) f₄ₐ'(u)`):** -/
theorem lemma4a_taylor_coeff_pos (k : ℕ) (hk : 2 ≤ k) :
    let m : ℤ := 2 * (k : ℤ) + 1
    (0 : ℤ) < 24 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k)
      + 8 * m * (m - 1) * (m - 2) * (m - 5) + 36 * m - 12 := by
  intro m
  have hk_int : (2 : ℤ) ≤ k := by exact_mod_cast hk
  have hm5 : 5 ≤ m := by dsimp [m]; linarith
  have hpow : (0 : ℤ) < (3 : ℤ) ^ (2 * k) := by positivity
  have hterm1 : (0 : ℤ) < 24 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k) := by nlinarith
  have hterm2 : (0 : ℤ) ≤ 8 * m * (m - 1) * (m - 2) * (m - 5) := by
    have a : 0 ≤ m := by linarith
    have b : 0 ≤ m - 1 := by linarith
    have c : 0 ≤ m - 2 := by linarith
    have d : 0 ≤ m - 5 := by linarith
    positivity
  linarith

private theorem lemma4a_num_nonneg (t : ℝ) (ht : 0 ≤ t) :
    0 ≤ 12 * t * Real.cosh (3 * t) + 36 * t * Real.cosh t - 12 * Real.sinh (3 * t)
      - 12 * Real.sinh t - 16 * t ^ 3 * Real.cosh t + 8 * t ^ 4 * Real.sinh t := by
  have hs1 := (hasSum_u_cosh_mul 3 t).mul_left 12
  have hs2 := (hasSum_u_cosh_mul 1 t).mul_left 36
  have hs3 := (hasSum_sinh_mul 3 t).mul_left 12
  have hs4 := (hasSum_sinh_mul 1 t).mul_left 12
  have hs5 := (hasSum_u3_cosh t).mul_left 16
  have hs6 := (hasSum_u4_sinh t).mul_left 8
  have hcomb := ((((hs1.add hs2).sub hs3).sub hs4).sub hs5).add hs6
  have hsum_eq :
      12 * (t * Real.cosh (3 * t)) + 36 * (t * Real.cosh (1 * t)) - 12 * Real.sinh (3 * t)
      - 12 * Real.sinh (1 * t) - 16 * (t ^ 3 * Real.cosh t) + 8 * (t ^ 4 * Real.sinh t) =
      12 * t * Real.cosh (3 * t) + 36 * t * Real.cosh t - 12 * Real.sinh (3 * t)
      - 12 * Real.sinh t - 16 * t ^ 3 * Real.cosh t + 8 * t ^ 4 * Real.sinh t := by
    simp only [one_mul]; ring
  rw [← hsum_eq]
  apply hcomb.nonneg
  intro k
  by_cases hk0 : k = 0
  · subst hk0; simp; linarith
  · by_cases hk1 : k = 1
    · subst hk1; simp; ring_nf; norm_num
    · have hk2 : 2 ≤ k := by omega
      have hnot2 : ¬ (k < 2) := by omega
      simp only [hk0, hnot2, ↓reduceIte]
      set F := (Nat.factorial (2 * k + 1) : ℝ)
      set P := t ^ (2 * k + 1)
      have hF : 0 < F := by positivity
      have hP : 0 ≤ P := by positivity
      have h3pow : (3 : ℝ) ^ (2 * k + 1) = 3 * (3 : ℝ) ^ (2 * k) := by rw [pow_succ]; ring
      have hpos := lemma4a_taylor_coeff_pos k hk2
      dsimp only at hpos
      have hint : (0 : ℤ) ≤ 24 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k)
          + 8 * (2 * (k : ℤ) + 1) * (2 * (k : ℤ)) * (2 * (k : ℤ) - 1) * (2 * (k : ℤ) - 4)
          + 36 * (2 * (k : ℤ) + 1) - 12 := by
        have : (2 * (k : ℤ) + 1) - 1 = 2 * (k : ℤ) := by ring
        have : (2 * (k : ℤ) + 1) - 2 = 2 * (k : ℤ) - 1 := by ring
        have : (2 * (k : ℤ) + 1) - 5 = 2 * (k : ℤ) - 4 := by ring
        linarith
      have hreal : (0 : ℝ) ≤ (((24 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k)
          + 8 * (2 * (k : ℤ) + 1) * (2 * (k : ℤ)) * (2 * (k : ℤ) - 1) * (2 * (k : ℤ) - 4)
          + 36 * (2 * (k : ℤ) + 1) - 12 : ℤ) : ℝ)) := by exact_mod_cast hint
      have hcoeff :
          12 * (((2 * k + 1 : ℕ) : ℝ) * (3 : ℝ) ^ (2 * k) * P / F)
          + 36 * (((2 * k + 1 : ℕ) : ℝ) * (1 : ℝ) ^ (2 * k) * P / F)
          - 12 * ((3 : ℝ) ^ (2 * k + 1) * P / F)
          - 12 * ((1 : ℝ) ^ (2 * k + 1) * P / F)
          - 16 * (((2 * k + 1) * (2 * k) * (2 * k - 1) : ℝ) * P / F)
          + 8 * (((2 * k + 1) * (2 * k) * (2 * k - 1) * (2 * k - 2) : ℝ) * P / F)
          = (((24 * ((k : ℤ) - 1) * (3 : ℤ) ^ (2 * k)
              + 8 * (2 * (k : ℤ) + 1) * (2 * (k : ℤ)) * (2 * (k : ℤ) - 1) * (2 * (k : ℤ) - 4)
              + 36 * (2 * (k : ℤ) + 1) - 12 : ℤ) : ℝ)) * (P / F) := by
        rw [h3pow]
        push_cast
        ring
      rw [hcoeff]
      exact mul_nonneg hreal (div_nonneg hP (le_of_lt hF))

/-- **Lemma 4a (Full Real-Variable Tilted-Variance Bound — Exact Constant `12`):**
For all `u ∈ ℝ`, `u^4 / cosh(u)^2 ≤ 12 * ψ(u)`. -/
theorem lemma4a_tilted_var (u : ℝ) : u ^ 4 / Real.cosh u ^ 2 ≤ 12 * psi u := by
  suffices h : ∀ v : ℝ, 0 ≤ v → v ^ 4 / Real.cosh v ^ 2 ≤ 12 * psi v by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · have := h (-u) (by linarith)
      rw [psi_even, Real.cosh_neg] at this
      have h4 : (-u) ^ 4 = u ^ 4 := by ring
      rw [h4] at this
      exact this
  intro v hv
  let f4 : ℝ → ℝ := fun t => 12 * psi t - t ^ 4 / Real.cosh t ^ 2
  have hf4_deriv : ∀ t, HasDerivAt f4
      ((12 * t * Real.cosh (3 * t) + 36 * t * Real.cosh t - 12 * Real.sinh (3 * t)
        - 12 * Real.sinh t - 16 * t ^ 3 * Real.cosh t + 8 * t ^ 4 * Real.sinh t)
        / (4 * Real.cosh t ^ 3)) t := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have h1 : HasDerivAt (fun x => 12 * psi x) (12 * (t - Real.tanh t)) t :=
      (hasDerivAt_psi t).const_mul 12
    have h2 : HasDerivAt (fun x => x ^ 4 / Real.cosh x ^ 2)
        ((4 * t ^ 3 * Real.cosh t ^ 2 - t ^ 4 * (2 * Real.cosh t * Real.sinh t)) / (Real.cosh t ^ 2) ^ 2) t := by
      have ha : HasDerivAt (fun x : ℝ => x ^ 4) (4 * t ^ 3) t := by simpa using hasDerivAt_pow 4 t
      have hb : HasDerivAt (fun x : ℝ => Real.cosh x ^ 2) (2 * Real.cosh t * Real.sinh t) t := by
        have hp := (Real.hasDerivAt_cosh t).mul (Real.hasDerivAt_cosh t)
        convert hp using 1
        · ext x; simp only [Pi.mul_apply]; ring
        · ring
      exact ha.div hb (pow_ne_zero 2 hc)
    have hd := h1.sub h2
    convert hd using 1
    rw [Real.tanh_eq_sinh_div_cosh, cosh_three_mul, sinh_three_mul]
    field_simp [hc]
    ring
  have hmono : MonotoneOn f4 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hf4_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hf4_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hf4_deriv t).deriv]
        exact div_nonneg (lemma4a_num_nonneg t (interior_subset ht)) (by have := Real.cosh_pos t; positivity))
  have hge : 0 ≤ f4 v := by
    have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
    simpa [f4] using this
  simp only [f4] at hge
  linarith

/-- **Lemma 4b (Full Real-Variable Third-Moment Bound — Exact Constant `128/9`):**
For all `u ∈ ℝ`, `u^4 * (1 - tanh(u)^4)^2 ≤ (128 / 9) * ψ(u)`. -/
theorem lemma4b_third_moment (u : ℝ) :
    u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 ≤ (128 / 9) * psi u := by
  set s := 1 / Real.cosh u ^ 2
  have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
  have hs_le : s ≤ 1 := by
    rw [div_le_one (by positivity)]
    have := Real.one_le_cosh u
    nlinarith
  have hs_nonneg : 0 ≤ s := by positivity
  have ht2 : Real.tanh u ^ 2 = 1 - s := by
    rw [Real.tanh_eq_sinh_div_cosh]
    have hcs : Real.cosh u ^ 2 - Real.sinh u ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq u
    simp only [s]
    field_simp [hc]
    linarith
  have hfac : 1 - Real.tanh u ^ 4 = s * (2 - s) := by
    have : Real.tanh u ^ 4 = (Real.tanh u ^ 2) ^ 2 := by ring
    rw [this, ht2]
    ring
  have hrewrite : u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 = (u ^ 4 / Real.cosh u ^ 2) * (s * (2 - s) ^ 2) := by
    rw [hfac]
    simp only [s]
    field_simp [hc]
  rw [hrewrite]
  have h4a := lemma4a_tilted_var u
  have hcub := cubic_envelope_32_27 hs_le
  have hcub_nn : 0 ≤ s * (2 - s) ^ 2 := mul_nonneg hs_nonneg (sq_nonneg _)
  calc
    (u ^ 4 / Real.cosh u ^ 2) * (s * (2 - s) ^ 2)
        ≤ (12 * psi u) * (32 / 27) :=
          mul_le_mul h4a hcub hcub_nn (by linarith [psi_nonneg u])
    _ = (128 / 9) * psi u := by ring

/-! ## Part III: Finite-Sum Esscher Parameter Bounds & Theorem 1 Structural Lemmas -/

/-- **Aggregate Esscher Variance Deficit:**
Given weights `a : ι → ℝ` with `∑ a_i^2 = 1`, `x > 0`, `u_i = x a_i`, `D = ∑ ψ(u_i)`,
the tilted variance `σ^2 = ∑ a_i^2 / cosh(u_i)^2` satisfies `σ^2 ≥ 1 - 12 D / x^2`. -/
theorem esscher_variance_lower_bound {ι : Type*} (s : Finset ι) (a : ι → ℝ) {x : ℝ}
    (hx : 0 < x) (hnorm : ∑ i ∈ s, a i ^ 2 = 1) :
    1 - 12 * (∑ i ∈ s, psi (x * a i)) / x ^ 2 ≤ ∑ i ∈ s, a i ^ 2 / Real.cosh (x * a i) ^ 2 := by
  have hxne : x ≠ 0 := ne_of_gt hx
  have hsum_tanh : ∑ i ∈ s, (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2 ≤
      12 * ∑ i ∈ s, psi (x * a i) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun i _ => lemma2_variance_deficit (x * a i))
  have hid : ∑ i ∈ s, a i ^ 2 / Real.cosh (x * a i) ^ 2 =
      1 - (∑ i ∈ s, (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2) / x ^ 2 := by
    have hterm : ∀ i ∈ s, a i ^ 2 / Real.cosh (x * a i) ^ 2 =
        a i ^ 2 - (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2 / x ^ 2 := by
      intro i _
      set u := x * a i
      have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
      have hcs : Real.cosh u ^ 2 - Real.sinh u ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq u
      have hu2 : u ^ 2 / x ^ 2 = a i ^ 2 := by simp only [u]; field_simp [hxne]
      rw [Real.tanh_eq_sinh_div_cosh]
      have h1 : a i ^ 2 / Real.cosh u ^ 2 = a i ^ 2 * (1 / Real.cosh u ^ 2) := by ring
      have h2 : u ^ 2 * (Real.sinh u / Real.cosh u) ^ 2 / x ^ 2 =
          (u ^ 2 / x ^ 2) * (Real.sinh u ^ 2 / Real.cosh u ^ 2) := by ring
      rw [h1, h2, hu2]
      field_simp [hc]
      linear_combination (-a i ^ 2) * hcs
    rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, hnorm, ← Finset.sum_div]
  rw [hid]
  have hdiv := div_le_div_of_nonneg_right hsum_tanh (by positivity : (0 : ℝ) ≤ x ^ 2)
  linarith

/-- **Aggregate Esscher Mean-Shift Bound:**
`x - ∑ a_i tanh(x a_i) ≥ 2 D / x`. -/
theorem esscher_mean_shift_lower_bound {ι : Type*} (s : Finset ι) (a : ι → ℝ) {x : ℝ}
    (hx : 0 < x) (hnorm : ∑ i ∈ s, a i ^ 2 = 1) :
    2 * (∑ i ∈ s, psi (x * a i)) / x ≤ x - ∑ i ∈ s, a i * Real.tanh (x * a i) := by
  have hsum : 2 * ∑ i ∈ s, psi (x * a i) ≤
      ∑ i ∈ s, (x * a i) * (x * a i - Real.tanh (x * a i)) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun i _ => lemma5_mean_shift (x * a i))
  have hid : ∑ i ∈ s, (x * a i) * (x * a i - Real.tanh (x * a i)) =
      x * (x - ∑ i ∈ s, a i * Real.tanh (x * a i)) := by
    have h1 : ∀ i ∈ s, (x * a i) * (x * a i - Real.tanh (x * a i)) =
        x ^ 2 * a i ^ 2 - x * (a i * Real.tanh (x * a i)) := fun i _ => by ring
    rw [Finset.sum_congr rfl h1, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hnorm]
    ring
  rw [hid] at hsum
  rw [div_le_iff₀ hx]
  linarith

/-- **Aggregate Esscher Mills-Argument Shift Bound:**
Whenever `σ > 0` with `σ^2 = ∑ a_i^2 / cosh(x a_i)^2`,
we have `x * σ + (x - μ) / σ ≥ x - 2 D / (x * σ)`. -/
theorem esscher_mills_arg_lower_bound {ι : Type*} (s : Finset ι) (a : ι → ℝ) {x σ : ℝ}
    (hx : 0 < x) (hσ : 0 < σ) (hnorm : ∑ i ∈ s, a i ^ 2 = 1)
    (hσ2 : σ ^ 2 = ∑ i ∈ s, a i ^ 2 / Real.cosh (x * a i) ^ 2) :
    x - 2 * (∑ i ∈ s, psi (x * a i)) / (x * σ) ≤
      x * σ + (x - ∑ i ∈ s, a i * Real.tanh (x * a i)) / σ := by
  have hxne : x ≠ 0 := ne_of_gt hx
  have hσne : σ ≠ 0 := ne_of_gt hσ
  set V := ∑ i ∈ s, (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2
  set D := ∑ i ∈ s, psi (x * a i)
  have hV_eq : σ ^ 2 = 1 - V / x ^ 2 := by
    rw [hσ2]
    have hterm : ∀ i ∈ s, a i ^ 2 / Real.cosh (x * a i) ^ 2 =
        a i ^ 2 - (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2 / x ^ 2 := by
      intro i _
      set u := x * a i
      have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
      have hcs : Real.cosh u ^ 2 - Real.sinh u ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq u
      have hu2 : u ^ 2 / x ^ 2 = a i ^ 2 := by simp only [u]; field_simp [hxne]
      rw [Real.tanh_eq_sinh_div_cosh]
      have h1 : a i ^ 2 / Real.cosh u ^ 2 = a i ^ 2 * (1 / Real.cosh u ^ 2) := by ring
      have h2 : u ^ 2 * (Real.sinh u / Real.cosh u) ^ 2 / x ^ 2 =
          (u ^ 2 / x ^ 2) * (Real.sinh u ^ 2 / Real.cosh u ^ 2) := by ring
      rw [h1, h2, hu2]
      field_simp [hc]
      linear_combination (-a i ^ 2) * hcs
    rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, hnorm, ← Finset.sum_div]
  have hy_lt : V / x ^ 2 < 1 := by nlinarith
  have h1 : 1 ≤ (1 - (V / x ^ 2) / 2) / Real.sqrt (1 - V / x ^ 2) :=
    one_sub_half_div_sqrt_ge_one hy_lt
  have hsqrt : Real.sqrt (1 - V / x ^ 2) = σ := by
    rw [← hV_eq, Real.sqrt_sq (le_of_lt hσ)]
  rw [hsqrt] at h1
  have hsum3 : ∑ i ∈ s, ((x * a i) * Real.tanh (x * a i) - (x * a i) ^ 2 / Real.cosh (x * a i) ^ 2
      - (1 / 2) * (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2) ≤ 2 * D := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun i _ => lemma3_mills_shift (x * a i))
  have hnum_id : x * σ * (x * σ) + x * (x - ∑ i ∈ s, a i * Real.tanh (x * a i)) =
      x ^ 2 * (1 - (V / x ^ 2) / 2) -
        ∑ i ∈ s, ((x * a i) * Real.tanh (x * a i) - (x * a i) ^ 2 / Real.cosh (x * a i) ^ 2
          - (1 / 2) * (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2) := by
    have hsplit : ∑ i ∈ s, ((x * a i) * Real.tanh (x * a i) - (x * a i) ^ 2 / Real.cosh (x * a i) ^ 2
        - (1 / 2) * (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2) =
        x * (∑ i ∈ s, a i * Real.tanh (x * a i)) - x ^ 2 * σ ^ 2 - (1 / 2) * V := by
      simp only [Finset.sum_sub_distrib]
      have ha : ∑ i ∈ s, (x * a i) * Real.tanh (x * a i) = x * ∑ i ∈ s, a i * Real.tanh (x * a i) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl (fun i _ => by ring)
      have hb : ∑ i ∈ s, (x * a i) ^ 2 / Real.cosh (x * a i) ^ 2 = x ^ 2 * σ ^ 2 := by
        rw [hσ2, Finset.mul_sum]; exact Finset.sum_congr rfl (fun i _ => by ring)
      have hc : ∑ i ∈ s, (1 / 2) * (x * a i) ^ 2 * Real.tanh (x * a i) ^ 2 = (1 / 2) * V := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl (fun i _ => by ring)
      rw [ha, hb, hc]
    rw [hsplit]
    have hxV : x ^ 2 * (V / x ^ 2) = V := by field_simp [hxne]
    linear_combination (1 / 2) * hxV
  have h1mul : x ^ 2 * σ ≤ x ^ 2 * (1 - (V / x ^ 2) / 2) := by
    rw [le_div_iff₀ hσ] at h1
    nlinarith
  have hfinal_num : x ^ 2 * σ - 2 * D ≤
      x * σ * (x * σ) + x * (x - ∑ i ∈ s, a i * Real.tanh (x * a i)) := by
    linarith
  have hdiv := div_le_div_of_nonneg_right hfinal_num (by positivity : (0 : ℝ) ≤ x * σ)
  have hlhs : (x ^ 2 * σ - 2 * D) / (x * σ) = x - 2 * D / (x * σ) := by
    field_simp [hxne, hσne]
  have hrhs : (x * σ * (x * σ) + x * (x - ∑ i ∈ s, a i * Real.tanh (x * a i))) / (x * σ) =
      x * σ + (x - ∑ i ∈ s, a i * Real.tanh (x * a i)) / σ := by
    field_simp [hxne, hσne]
  linarith

/-- **Aggregate Esscher Lyapunov Third-Moment Bound (Cauchy–Schwarz + Lemma 4b):**
For `a_i ≥ 0`, `∑ a_i^2 = 1`, `x > 0`, `∑ a_i^3 (1 - tanh(x a_i)^4) ≤ √((128/9) D) / x^2`. -/
theorem esscher_lyapunov_rho3_bound {ι : Type*} (s : Finset ι) (a : ι → ℝ) {x : ℝ}
    (hx : 0 < x) (hnorm : ∑ i ∈ s, a i ^ 2 = 1) :
    ∑ i ∈ s, a i ^ 3 * (1 - Real.tanh (x * a i) ^ 4) ≤
      Real.sqrt ((128 / 9) * ∑ i ∈ s, psi (x * a i)) / x ^ 2 := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq s (fun i => a i)
    (fun i => (x * a i) ^ 2 * (1 - Real.tanh (x * a i) ^ 4))
  have hlhs_eq : ∑ i ∈ s, a i * ((x * a i) ^ 2 * (1 - Real.tanh (x * a i) ^ 4)) =
      x ^ 2 * ∑ i ∈ s, a i ^ 3 * (1 - Real.tanh (x * a i) ^ 4) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl (fun i _ => by ring)
  have hsum4b : ∑ i ∈ s, ((x * a i) ^ 2 * (1 - Real.tanh (x * a i) ^ 4)) ^ 2 ≤
      (128 / 9) * ∑ i ∈ s, psi (x * a i) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum (fun i _ => ?_)
    have hpow : ((x * a i) ^ 2 * (1 - Real.tanh (x * a i) ^ 4)) ^ 2 =
        (x * a i) ^ 4 * (1 - Real.tanh (x * a i) ^ 4) ^ 2 := by ring
    rw [hpow]
    exact lemma4b_third_moment (x * a i)
  rw [hlhs_eq, hnorm, one_mul] at hcs
  have hsq : (x ^ 2 * ∑ i ∈ s, a i ^ 3 * (1 - Real.tanh (x * a i) ^ 4)) ^ 2 ≤
      (128 / 9) * ∑ i ∈ s, psi (x * a i) := le_trans hcs hsum4b
  have hsqrt_le : x ^ 2 * ∑ i ∈ s, a i ^ 3 * (1 - Real.tanh (x * a i) ^ 4) ≤
      Real.sqrt ((128 / 9) * ∑ i ∈ s, psi (x * a i)) :=
    Real.le_sqrt_of_sq_le hsq
  rw [le_div_iff₀ (by positivity : (0 : ℝ) < x ^ 2)]
  linarith

/-- **Graham–Vaaler Outer-Fourier Markov Variance-Split Bound (Lemma 4a Aggregate):**
For `B = {i ∈ s | a_i > γ π σ / T}`, the tilted variance carried by large weights satisfies
`∑_{i ∈ B} a_i^2 / (σ^2 cosh(x a_i)^2) ≤ 12 D T^2 / (γ^2 π^2 σ^4 x^4)`. -/
theorem graham_vaaler_markov_variance_split {ι : Type*} [DecidableEq ι] (s : Finset ι)
    (a : ι → ℝ) {x T γ σ : ℝ} (hx : 0 < x) (hT : 0 < T) (hγ : 0 < γ) (hσ : 0 < σ)
    (B : Finset ι) (hBs : B ⊆ s) (hB : ∀ i ∈ B, γ * Real.pi * σ / T < a i) :
    ∑ i ∈ B, a i ^ 2 / (σ ^ 2 * Real.cosh (x * a i) ^ 2) ≤
      12 * (∑ i ∈ s, psi (x * a i)) * T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4) := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hthresh_pos : 0 < γ * Real.pi * σ / T := by positivity
  have hstep1 : ∑ i ∈ B, a i ^ 2 / (σ ^ 2 * Real.cosh (x * a i) ^ 2) ≤
      ∑ i ∈ B, (T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4)) * ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) := by
    refine Finset.sum_le_sum (fun i hi => ?_)
    have hai : γ * Real.pi * σ / T < a i := hB i hi
    have hai_pos : 0 < a i := lt_trans hthresh_pos hai
    have hsq : (γ * Real.pi * σ / T) ^ 2 ≤ a i ^ 2 := by nlinarith
    have hrat : 1 ≤ T ^ 2 * a i ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 2) := by
      rw [one_le_div (by positivity)]
      rw [div_pow, div_le_iff₀ (by positivity)] at hsq
      nlinarith
    have hmul := mul_le_mul_of_nonneg_left hrat
      (by positivity : (0 : ℝ) ≤ a i ^ 2 / (σ ^ 2 * Real.cosh (x * a i) ^ 2))
    have hne_c : Real.cosh (x * a i) ≠ 0 := ne_of_gt (Real.cosh_pos _)
    have hrhs : a i ^ 2 / (σ ^ 2 * Real.cosh (x * a i) ^ 2) * (T ^ 2 * a i ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 2)) =
        (T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4)) * ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) := by
      field_simp [ne_of_gt hx, ne_of_gt hT, ne_of_gt hγ, ne_of_gt hσ, ne_of_gt hpi, hne_c]
    linarith
  have hstep2 : ∑ i ∈ B, ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) ≤
      ∑ i ∈ s, ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) :=
    Finset.sum_le_sum_of_subset_of_nonneg hBs (fun i _ _ => by positivity)
  have hstep3 : ∑ i ∈ s, ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) ≤
      12 * ∑ i ∈ s, psi (x * a i) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun i _ => lemma4a_tilted_var (x * a i))
  calc
    ∑ i ∈ B, a i ^ 2 / (σ ^ 2 * Real.cosh (x * a i) ^ 2)
        ≤ (T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4)) *
            ∑ i ∈ B, ((x * a i) ^ 4 / Real.cosh (x * a i) ^ 2) := by
          rw [Finset.mul_sum]; exact hstep1
    _ ≤ (T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4)) * (12 * ∑ i ∈ s, psi (x * a i)) :=
          mul_le_mul_of_nonneg_left (le_trans hstep2 hstep3) (by positivity)
    _ = 12 * (∑ i ∈ s, psi (x * a i)) * T ^ 2 / (γ ^ 2 * Real.pi ^ 2 * σ ^ 4 * x ^ 4) := by ring

/-- **Lower-Bound Binomial-Tail Kernel Convexity:**
For `y ≥ 1`, `n > 0`, and all `t ≥ 0`, the second derivative of
`h(t) = exp(-2*(y/√n)*t - 2*t^2/n)` is nonnegative, validating the exact
convex-trapezoidal lower bound `∑_{j=0}^∞ h(j) ≥ 1/2 + ∫_0^∞ h(t) dt = 1/2 + (√n/2) R(y)`. -/
theorem lower_bound_kernel_second_deriv_nonneg {y n t : ℝ} (hy : 1 ≤ y) (hn : 0 < n) (ht : 0 ≤ t) :
    0 ≤ ((2 * (y / Real.sqrt n) + 4 * t / n) ^ 2 - 4 / n) *
      Real.exp (-2 * (y / Real.sqrt n) * t - 2 * t ^ 2 / n) := by
  have hsq : Real.sqrt n ^ 2 = n := Real.sq_sqrt (le_of_lt hn)
  have hfac : (2 * (y / Real.sqrt n) + 4 * t / n) ^ 2 - 4 / n ≥ 0 := by
    have h1 : 2 * (y / Real.sqrt n) ≤ 2 * (y / Real.sqrt n) + 4 * t / n := by
      have : 0 ≤ 4 * t / n := by positivity
      linarith
    have h2 : 0 ≤ 2 * (y / Real.sqrt n) := by positivity
    have h3 : (2 * (y / Real.sqrt n)) ^ 2 ≤ (2 * (y / Real.sqrt n) + 4 * t / n) ^ 2 := by nlinarith
    have h4 : (2 * (y / Real.sqrt n)) ^ 2 = 4 * y ^ 2 / n := by
      rw [mul_pow, div_pow, hsq]; ring
    have h5 : 4 / n ≤ 4 * y ^ 2 / n := by
      rw [div_le_div_iff_of_pos_right hn]
      nlinarith
    linarith
  exact mul_nonneg hfac (le_of_lt (Real.exp_pos _))

/-! ## Part IV: Explicit $O(x^{-3}(\ln x)^{1/3})$ Graham–Vaaler Rate Lemmas -/

/-- Shifted odd-power series for `u^5 * cosh u`:
`u^5 * cosh u = ∑_{k=0}^∞ m(m-1)(m-2)(m-3)(m-4) * u^m / m!` where `m = 2k + 1` (zero for `k < 2`). -/
theorem hasSum_u5_cosh (u : ℝ) :
    HasSum (fun k : ℕ =>
      (if k < 2 then (0 : ℝ) else
        ((2 * k + 1) * (2 * k) * (2 * k - 1) * (2 * k - 2) * (2 * k - 3) : ℝ)
          * u ^ (2 * k + 1) / (Nat.factorial (2 * k + 1) : ℝ)))
      (u ^ 5 * Real.cosh u) := by
  have hc := (hasSum_cosh_even u).mul_left (u ^ 5)
  rw [← hasSum_nat_add_iff' 2]
  rw [Finset.sum_range_succ, Finset.sum_range_one]; simp
  convert hc using 1
  ext k
  have hfac : (Nat.factorial (2 * (k + 2) + 1) : ℝ) =
      ((2 * k + 5 : ℕ) : ℝ) * ((2 * k + 4 : ℕ) : ℝ) * ((2 * k + 3 : ℕ) : ℝ)
        * ((2 * k + 2 : ℕ) : ℝ) * ((2 * k + 1 : ℕ) : ℝ) * (Nat.factorial (2 * k) : ℝ) := by
    have h1 : 2 * (k + 2) + 1 = (2 * k + 4) + 1 := by omega
    rw [h1, Nat.factorial_succ, show 2 * k + 4 = (2 * k + 3) + 1 by omega,
        Nat.factorial_succ, show 2 * k + 3 = (2 * k + 2) + 1 by omega,
        Nat.factorial_succ, show 2 * k + 2 = (2 * k + 1) + 1 by omega,
        Nat.factorial_succ, Nat.factorial_succ]
    push_cast
    ring
  rw [hfac]
  have hpow : u ^ (2 * (k + 2) + 1) = u ^ 5 * u ^ (2 * k) := by
    rw [show 2 * (k + 2) + 1 = 5 + 2 * k by omega, pow_add]
  rw [hpow]
  have hne1 : ((2 * k + 5 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne2 : ((2 * k + 4 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne3 : ((2 * k + 3 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne4 : ((2 * k + 2 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne5 : ((2 * k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  have hne6 : (Nat.factorial (2 * k) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp
  ring

/-- **Global Quartic-Sextic Lower Bound on `ψ(u)`:**
For all `u ∈ ℝ`, `u^4 / 12 - u^6 / 45 ≤ ψ(u)`.
Used to bound `u_max = O(x^{-1/2})` with explicit constant in Theorem 1 (Regime 2). -/
theorem psi_lower_bound_quartic_sextic (u : ℝ) : u ^ 4 / 12 - u ^ 6 / 45 ≤ psi u := by
  suffices h : ∀ v : ℝ, 0 ≤ v → v ^ 4 / 12 - v ^ 6 / 45 ≤ psi v by
    rcases le_total 0 u with hu | hu
    · exact h u hu
    · have := h (-u) (by linarith)
      rw [psi_even] at this
      have h4 : (-u) ^ 4 = u ^ 4 := by ring
      have h6 : (-u) ^ 6 = u ^ 6 := by ring
      rw [h4, h6] at this
      exact this
  intro v hv
  let g : ℝ → ℝ := fun t => psi t - t ^ 4 / 12 + t ^ 6 / 45
  have hg_deriv : ∀ t, HasDerivAt g
      (((t - t ^ 3 / 3 + 2 * t ^ 5 / 15) * Real.cosh t - Real.sinh t) / Real.cosh t) t := by
    intro t
    have hc : Real.cosh t ≠ 0 := ne_of_gt (Real.cosh_pos t)
    have h1 := hasDerivAt_psi t
    have h2 : HasDerivAt (fun x : ℝ => x ^ 4 / 12) (4 * t ^ 3 / 12) t := by
      simpa using (hasDerivAt_pow 4 t).div_const (12 : ℝ)
    have h3 : HasDerivAt (fun x : ℝ => x ^ 6 / 45) (6 * t ^ 5 / 45) t := by
      simpa using (hasDerivAt_pow 6 t).div_const (45 : ℝ)
    have hd := (h1.sub h2).add h3
    convert hd using 1
    rw [Real.tanh_eq_sinh_div_cosh]
    field_simp [hc]
    ring
  have hnum_nonneg : ∀ t : ℝ, 0 ≤ t →
      0 ≤ (t - t ^ 3 / 3 + 2 * t ^ 5 / 15) * Real.cosh t - Real.sinh t := by
    intro t ht
    have hs1 := hasSum_u_cosh_mul 1 t
    have hs2 := (hasSum_u3_cosh t).mul_left (1 / 3 : ℝ)
    have hs3 := (hasSum_u5_cosh t).mul_left (2 / 15 : ℝ)
    have hs4 := hasSum_sinh_odd t
    have hcomb := ((hs1.sub hs2).add hs3).sub hs4
    have hsum_eq :
        t * Real.cosh (1 * t) - (1 / 3 : ℝ) * (t ^ 3 * Real.cosh t)
        + (2 / 15 : ℝ) * (t ^ 5 * Real.cosh t) - Real.sinh t =
        (t - t ^ 3 / 3 + 2 * t ^ 5 / 15) * Real.cosh t - Real.sinh t := by
      simp only [one_mul]; ring
    rw [← hsum_eq]
    apply hcomb.nonneg
    intro k
    by_cases hk0 : k = 0
    · subst hk0; simp
    · by_cases hk1 : k = 1
      · subst hk1; simp; ring_nf; norm_num
      · by_cases hk2 : k = 2
        · subst hk2; simp; ring_nf; norm_num
        · have hk3 : 3 ≤ k := by omega
          have hnot2 : ¬ (k < 2) := by omega
          simp only [hk0, hnot2, ↓reduceIte]
          set F := (Nat.factorial (2 * k + 1) : ℝ)
          set P := t ^ (2 * k + 1)
          have hF : 0 < F := by positivity
          have hP : 0 ≤ P := by positivity
          set m : ℝ := 2 * (k : ℝ) + 1
          have hm7 : 7 ≤ m := by
            have hk3r : (3 : ℝ) ≤ k := by exact_mod_cast hk3
            dsimp only [m]; linarith
          have hfac_eq :
              ((2 * k + 1 : ℕ) : ℝ) * (1 : ℝ) ^ (2 * k) * P / F
              - (1 / 3 : ℝ) * (((2 * k + 1) * (2 * k) * (2 * k - 1) : ℝ) * P / F)
              + (2 / 15 : ℝ) * (((2 * k + 1) * (2 * k) * (2 * k - 1) * (2 * k - 2) * (2 * k - 3) : ℝ) * P / F)
              - P / F =
              ((m - 1) * (1 + m * (m - 2) * (2 * (m - 3) * (m - 4) - 5) / 15)) * (P / F) := by
            dsimp only [m]
            push_cast
            ring
          rw [hfac_eq]
          have h1 : 0 ≤ m - 1 := by linarith
          have h2 : 0 ≤ m := by linarith
          have h3 : 0 ≤ m - 2 := by linarith
          have h4 : 0 ≤ 2 * (m - 3) * (m - 4) - 5 := by nlinarith
          have h5 : 0 ≤ 1 + m * (m - 2) * (2 * (m - 3) * (m - 4) - 5) / 15 := by positivity
          exact mul_nonneg (mul_nonneg h1 h5) (div_nonneg hP (le_of_lt hF))
  have hmono : MonotoneOn g (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun t _ => (hg_deriv t).continuousAt.continuousWithinAt)
      (fun t _ => (hg_deriv t).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        rw [(hg_deriv t).deriv]
        exact div_nonneg (hnum_nonneg t (interior_subset ht)) (le_of_lt (Real.cosh_pos t)))
  have hge : 0 ≤ g v := by
    have := hmono (Set.mem_Ici.mpr (le_refl 0)) hv hv
    simpa [g] using this
  simp only [g] at hge
  linarith

/-- **One-Line Exponential Absorption Inequality:**
For all `a ≥ 0`, `b ≥ 0`, and `D ≥ 0`, `exp (a * D) + b * D ≤ exp ((a + b) * D)`.
Absorbs the quadratic Bernoulli term `λ h^2 / 12` of Term A cleanly into the exponential factor. -/
theorem exp_add_linear_le_exp_sum {a b D : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hD : 0 ≤ D) :
    Real.exp (a * D) + b * D ≤ Real.exp ((a + b) * D) := by
  have haD : 1 ≤ Real.exp (a * D) := Real.one_le_exp (mul_nonneg ha hD)
  have hbD : 1 + b * D ≤ Real.exp (b * D) := by linarith [Real.add_one_le_exp (b * D)]
  have hmul : Real.exp (a * D) * (1 + b * D) ≤ Real.exp (a * D) * Real.exp (b * D) :=
    mul_le_mul_of_nonneg_left hbD (le_of_lt (Real.exp_pos _))
  rw [← Real.exp_add, show a * D + b * D = (a + b) * D by ring] at hmul
  have hlin : Real.exp (a * D) + b * D ≤ Real.exp (a * D) * (1 + b * D) := by
    have : 0 ≤ (Real.exp (a * D) - 1) * (b * D) := mul_nonneg (by linarith) (mul_nonneg hb hD)
    nlinarith
  exact le_trans hlin hmul

/-- **Graham–Vaaler Outer-Decay Trigonometric Lower Bound:**
For `0 ≤ ε ≤ 1/2`, `ε ≤ sin ((1 - ε) * π) / ((1 - ε) * π)`,
immediately yielding `c_out = (1/2) * ε * (sin((1-ε)π)/((1-ε)π))^2 ≥ (1/2) * ε^3`. -/
theorem gv_outer_decay_lower {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1 / 2) :
    (1 / 2) * ε ^ 3 ≤ (1 / 2) * ε * (Real.sin ((1 - ε) * Real.pi) / ((1 - ε) * Real.pi)) ^ 2 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hpi_lt : Real.pi < 3.15 := by linarith [Real.pi_lt_d2]
  have hsin_eq : Real.sin ((1 - ε) * Real.pi) = Real.sin (ε * Real.pi) := by
    rw [show (1 - ε) * Real.pi = Real.pi - ε * Real.pi by ring, Real.sin_pi_sub]
  rw [hsin_eq]
  have hden_pos : 0 < (1 - ε) * Real.pi := by nlinarith
  have hrat : ε ≤ Real.sin (ε * Real.pi) / ((1 - ε) * Real.pi) := by
    rw [le_div_iff₀ hden_pos]
    rcases eq_or_lt_of_le h0 with rfl | hε_pos
    · simp
    · have hz_pos : 0 < ε * Real.pi := mul_pos hε_pos hpi
      have hsin_lb : ε * Real.pi - (ε * Real.pi) ^ 3 / 6 < Real.sin (ε * Real.pi) :=
        Real.sin_gt_sub_cube hz_pos
      have hpi2 : Real.pi ^ 2 < 10 := by nlinarith
      have hcube : (ε * Real.pi) ^ 3 / 6 ≤ ε ^ 2 * Real.pi := by
        have hfac : ε ^ 2 * Real.pi - (ε * Real.pi) ^ 3 / 6 =
            ε ^ 2 * Real.pi * (1 - ε * Real.pi ^ 2 / 6) := by ring
        have hbr : 0 ≤ 1 - ε * Real.pi ^ 2 / 6 := by nlinarith
        have hprod : 0 ≤ ε ^ 2 * Real.pi * (1 - ε * Real.pi ^ 2 / 6) := by positivity
        linarith
      have hring : ε * ((1 - ε) * Real.pi) = ε * Real.pi - ε ^ 2 * Real.pi := by ring
      linarith
  have hsq : ε ^ 2 ≤ (Real.sin (ε * Real.pi) / ((1 - ε) * Real.pi)) ^ 2 := by nlinarith
  have hmul := mul_le_mul_of_nonneg_left hsq (by positivity : (0 : ℝ) ≤ (1 / 2) * ε)
  linarith

/-! ## Part V: Exterior Algebraic Certificates for Sharpened Constant `K₃ = 61/5 = 12.2` -/

/-- **Global Peak of `exp(-D) * √D`:**
For all `D ≥ 0`, `exp (-D) * √D ≤ exp (-1/2) * √(1/2)`. -/
theorem exp_neg_mul_sqrt_le {D : ℝ} (hD : 0 ≤ D) :
    Real.exp (-D) * Real.sqrt D ≤ Real.exp (-(1 / 2 : ℝ)) * Real.sqrt (1 / 2) := by
  have hhalf : (0 : ℝ) < 1 / 2 := by norm_num
  have hsq : 0 ≤ (Real.sqrt D - Real.sqrt (1 / 2)) ^ 2 := sq_nonneg _
  have hDsq : Real.sqrt D ^ 2 = D := Real.sq_sqrt hD
  have h2sq : Real.sqrt (1 / 2 : ℝ) ^ 2 = 1 / 2 := Real.sq_sqrt (le_of_lt hhalf)
  have hsqrt_pos : 0 < Real.sqrt (1 / 2 : ℝ) := Real.sqrt_pos.mpr hhalf
  have ham : 2 * Real.sqrt (1 / 2 : ℝ) * Real.sqrt D ≤ D + 1 / 2 := by nlinarith
  have hdiv : Real.sqrt D / Real.sqrt (1 / 2 : ℝ) ≤ 1 + (D - 1 / 2) := by
    rw [div_le_iff₀ hsqrt_pos]
    have hmul : (1 + (D - 1 / 2)) * Real.sqrt (1 / 2 : ℝ) * Real.sqrt (1 / 2 : ℝ) =
        (D + 1 / 2) * (1 / 2) := by nlinarith [h2sq]
    nlinarith
  have hexp_lb : 1 + (D - 1 / 2) ≤ Real.exp (D - 1 / 2) := by
    linarith [Real.add_one_le_exp (D - 1 / 2)]
  have hstep : Real.sqrt D ≤ Real.exp (D - 1 / 2) * Real.sqrt (1 / 2 : ℝ) := by
    have hle := le_trans hdiv hexp_lb
    exact (div_le_iff₀ hsqrt_pos).mp hle
  have hexp_pos : 0 < Real.exp (-D) := Real.exp_pos (-D)
  have hmul := mul_le_mul_of_nonneg_left hstep (le_of_lt hexp_pos)
  have hexp_id : Real.exp (-D) * (Real.exp (D - 1 / 2) * Real.sqrt (1 / 2 : ℝ)) =
      Real.exp (-(1 / 2 : ℝ)) * Real.sqrt (1 / 2 : ℝ) := by
    rw [← mul_assoc, ← Real.exp_add]
    have : -D + (D - 1 / 2) = -(1 / 2 : ℝ) := by ring
    rw [this]
  linarith

/-- **Quartic Partial-Sum Lower Bound on `cosh u`:**
For all `u ∈ ℝ`, `1 + u^2 / 2 + u^4 / 24 ≤ cosh u`. -/
theorem cosh_ge_quartic (u : ℝ) : 1 + u ^ 2 / 2 + u ^ 4 / 24 ≤ Real.cosh u := by
  have hs3 : HasSum (fun k : ℕ => u ^ (2 * (k + 3)) / (Nat.factorial (2 * (k + 3)) : ℝ))
      (Real.cosh u - ∑ i ∈ Finset.range 3, u ^ (2 * i) / (Nat.factorial (2 * i) : ℝ)) :=
    (hasSum_nat_add_iff' 3).mpr (hasSum_cosh_even u)
  have hrem : 0 ≤ Real.cosh u - ∑ i ∈ Finset.range 3, u ^ (2 * i) / (Nat.factorial (2 * i) : ℝ) := by
    apply hs3.nonneg
    intro k
    have hpow : u ^ (2 * (k + 3)) = (u ^ (k + 3)) ^ 2 := by rw [← pow_mul]; ring_nf
    rw [hpow]
    positivity
  rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_one] at hrem
  norm_num [Nat.factorial] at hrem
  linarith

/-- **Origin-Neighborhood Certificate for `K₃ = 61/5 = 12.2` (`|u| ≤ 0.24`):**
Resolves the `0/0` ratio singularity analytically on `[-6/25, 6/25]` via Lemma 7(a). -/
theorem lemma4b_sharp_small_u {u : ℝ} (hu : |u| ≤ 6 / 25) :
    u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 ≤ (61 / 5) * psi u := by
  have hc : Real.cosh u ≠ 0 := ne_of_gt (Real.cosh_pos u)
  have ht2 : Real.tanh u ^ 2 = 1 - 1 / Real.cosh u ^ 2 := by
    rw [Real.tanh_eq_sinh_div_cosh]
    have hcs : Real.cosh u ^ 2 - Real.sinh u ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq u
    field_simp [hc]; linarith
  have ht2_nn : 0 ≤ Real.tanh u ^ 2 := sq_nonneg _
  have ht2_le : Real.tanh u ^ 2 ≤ 1 := by
    rw [ht2]
    have : 0 ≤ 1 / Real.cosh u ^ 2 := by positivity
    linarith
  have ht4_nn : 0 ≤ Real.tanh u ^ 4 := by
    have : Real.tanh u ^ 4 = (Real.tanh u ^ 2) ^ 2 := by ring
    rw [this]; exact sq_nonneg _
  have ht4_le : Real.tanh u ^ 4 ≤ 1 := by
    have : Real.tanh u ^ 4 = (Real.tanh u ^ 2) ^ 2 := by ring
    rw [this]; nlinarith
  have h1_le : (1 - Real.tanh u ^ 4) ^ 2 ≤ 1 := by nlinarith
  have hu4_nn : 0 ≤ u ^ 4 := by
    have : u ^ 4 = (u ^ 2) ^ 2 := by ring
    rw [this]; exact sq_nonneg _
  have hlhs : u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 ≤ u ^ 4 := by nlinarith
  have hu2 : u ^ 2 ≤ (6 / 25 : ℝ) ^ 2 := by
    have habs : |u| ^ 2 ≤ (6 / 25 : ℝ) ^ 2 := by nlinarith [abs_nonneg u]
    simpa [sq_abs] using habs
  have hu6 : u ^ 6 ≤ (36 / 625 : ℝ) * u ^ 4 := by
    have : u ^ 6 = u ^ 4 * u ^ 2 := by ring
    rw [this]; nlinarith
  have hpsi := psi_lower_bound_quartic_sextic u
  linarith

/-- **Unbounded-Tail Certificate for `K₃ = 61/5 = 12.2` (`|u| ≥ 1.1`):**
Proves `u^4 * (1 - tanh^4 u)^2 ≤ 12.2 * ψ(u)` for all `|u| ≥ 11/10` via Lemma 4(a). -/
theorem lemma4b_sharp_large_u {u : ℝ} (hu : 11 / 10 ≤ |u|) :
    u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 ≤ (61 / 5) * psi u := by
  set s := 1 / Real.cosh u ^ 2
  have hc_pos : 0 < Real.cosh u := Real.cosh_pos u
  have hc : Real.cosh u ≠ 0 := ne_of_gt hc_pos
  have hu2 : (121 / 100 : ℝ) ≤ u ^ 2 := by
    have habs : (11 / 10 : ℝ) ^ 2 ≤ |u| ^ 2 := by nlinarith
    have : |u| ^ 2 = u ^ 2 := sq_abs u
    nlinarith
  have hu4 : (121 / 100 : ℝ) ^ 2 ≤ u ^ 4 := by
    have : u ^ 4 = (u ^ 2) ^ 2 := by ring
    rw [this]; nlinarith
  have hcosh_lb : (333 / 200 : ℝ) ≤ Real.cosh u := by
    have hq := cosh_ge_quartic u
    linarith
  have hs_nn : 0 ≤ s := by positivity
  have hs_ub : s ≤ 37 / 100 := by
    simp only [s]
    rw [div_le_iff₀ (by positivity)]
    nlinarith
  have ht2 : Real.tanh u ^ 2 = 1 - s := by
    rw [Real.tanh_eq_sinh_div_cosh]
    have hcs : Real.cosh u ^ 2 - Real.sinh u ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq u
    simp only [s]; field_simp [hc]; linarith
  have hfac : 1 - Real.tanh u ^ 4 = s * (2 - s) := by
    have : Real.tanh u ^ 4 = (Real.tanh u ^ 2) ^ 2 := by ring
    rw [this, ht2]; ring
  have hrewrite : u ^ 4 * (1 - Real.tanh u ^ 4) ^ 2 = (u ^ 4 / Real.cosh u ^ 2) * (s * (2 - s) ^ 2) := by
    rw [hfac]; simp only [s]; field_simp [hc]
  rw [hrewrite]
  have hcub : s * (2 - s) ^ 2 ≤ 61 / 60 := by
    have hid : 61 / 60 - s * (2 - s) ^ 2 =
        (37 / 100 - s) * (4 - 4 * (37 / 100 + s) + (37 / 100) ^ 2 + (37 / 100) * s + s ^ 2)
        + 100841 / 3000000 := by ring
    have h1 : 0 ≤ 37 / 100 - s := by linarith
    have h2 : 0 ≤ 4 - 4 * (37 / 100 + s) + (37 / 100) ^ 2 + (37 / 100) * s + s ^ 2 := by
      nlinarith [sq_nonneg s]
    nlinarith [mul_nonneg h1 h2]
  have h4a := lemma4a_tilted_var u
  have hcub_nn : 0 ≤ s * (2 - s) ^ 2 := mul_nonneg hs_nn (sq_nonneg _)
  calc
    (u ^ 4 / Real.cosh u ^ 2) * (s * (2 - s) ^ 2)
        ≤ (12 * psi u) * (61 / 60) :=
          mul_le_mul h4a hcub hcub_nn (by linarith [psi_nonneg u])
    _ = (61 / 5) * psi u := by ring

end RademacherTail
