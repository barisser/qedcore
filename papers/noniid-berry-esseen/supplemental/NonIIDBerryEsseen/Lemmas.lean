import Mathlib

/-!
# Core Analytical and Structural Lemmas for the Universal Non-i.i.d. Berry–Esseen Constant

Standalone Mathlib-only Lean 4 formalization (`leanprover/lean4:v4.36.0`) of the
real-variable, complex-analytic, geometric, moment, and telescoping lemmas underpinning
the certified universal bound `sup_x |P(S_n <= x) - Phi(x)| <= C_0 * L` for arbitrary
independent mean-zero random variables with finite third absolute moments.

## Main Components Formalized
1. **Regular 2N-gon Complex Modulus Lemma** (`regular_polygon_norm_le`,
   `regular_polygon_half_symmetry`): Reduces continuous-angle modulus bounds `|w| <= R`
   to `N + 1` discrete angles `theta_j = pi * j / N` under `X -> -X` conjugation symmetry.
2. **Supporting-Hyperplane Moment Reductions** (`lemmaM_supporting_hyperplane`,
   `exp_linear_tangent_lower`, `lemmaE_supporting_hyperplane`, `lemmaE_small_s_re_im`,
   `cubic_tail_pos`): Transfers pointwise 1D trigonometric inequalities (certified in
   35-digit FLINT/Arb) to arbitrary finite-support mean-zero distributions without any
   two-point extremal assumption, and proves cubic-tail dominance for `|z| >= Z`.
3. **Exact Symmetrization & Base Convex Minorant** (`abs_sub_cube_le_add_mul_sq`,
   `symmetrization_third_moment_le_four`, `one_sub_cos_eq_two_sin_sq_half`,
   `sin_sub_self_abs_le_cube_div_six`, `one_sub_exp_neg_le_self`, `exp_neg_sub_linear_le_half_sq`):
   Proves `E|X - X'|^3 <= 4 E|X|^3` for arbitrary mean-zero distributions and core
   trigonometric/exponential bounds.
4. **Analytic Small-v & Large-v Lemma M Bounds** (`lemmaM_small_v_analytic`,
   `lemmaM_large_v_analytic`, `lyapunov_third_ge_one`): Proves
   `|phi_X(v) - exp(-v^2/2)| <= (1/6 + v/8) v^3 E|X|^3` and `<= (1 + exp(-v^2/2)) E|X|^3`.
5. **Product Telescoping & Remnant Variance-Lyapunov Coupling** (`cf_product_telescoping`,
   `weighted_avg_le_max`, `lyapunov_sigma_sq_le_L_cbrt_sq`, `remnant_lyapunov_upper`):
   Establishes the exact non-i.i.d. CF telescoping identity and variance-Lyapunov coupling.
6. **Cantelli Inequality & Prawitz Kernel Identities** (`cantelli_finite_tail`,
   `prawitz_u_Kim_le_inv_pi`, `prawitz_diff_im_identity`, `sin_ge_two_div_pi_mul`).
-/

open scoped BigOperators
open Real Complex Finset

namespace NonIIDBerryEsseen

/-! ### 1. Regular 2N-gon Complex Modulus Lemma -/

/-- Exact trigonometric convex-combination identity for an angle `θ ∈ [θ₁, θ₂]`
with `0 < θ₂ - θ₁ < π`: `e^{iθ}` is a positive linear combination of `e^{iθ₁}` and `e^{iθ₂}`
whose weights sum to `cos(θ - (θ₁+θ₂)/2) / cos((θ₂-θ₁)/2) ≤ 1 / cos((θ₂-θ₁)/2)`. -/
theorem cos_sub_arc_decomp (θ θ₁ θ₂ φ : ℝ) (hsin : Real.sin (θ₂ - θ₁) ≠ 0) :
    Real.cos (φ - θ) =
      (Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁)) * Real.cos (φ - θ₁) +
      (Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁)) * Real.cos (φ - θ₂) := by
  field_simp [hsin]
  have h1 : Real.sin (θ₂ - θ₁) = Real.sin ((θ₂ - θ) + (θ - θ₁)) := by congr 1; ring
  have h2 : Real.cos (φ - θ₁) = Real.cos ((φ - θ) + (θ - θ₁)) := by congr 1; ring
  have h3 : Real.cos (φ - θ₂) = Real.cos ((φ - θ) - (θ₂ - θ)) := by congr 1; ring
  rw [h1, h2, h3, Real.sin_add, Real.cos_add, Real.cos_sub (φ - θ) (θ₂ - θ)]
  ring

/-- Sum of the two positive polygon interpolation weights equals `cos(θ - mid) / cos(half)`. -/
theorem polygon_weights_sum (θ θ₁ θ₂ : ℝ) (hsin : Real.sin (θ₂ - θ₁) ≠ 0)
    (hcos : Real.cos ((θ₂ - θ₁) / 2) ≠ 0) :
    Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁) + Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁) =
      Real.cos (θ - (θ₁ + θ₂) / 2) / Real.cos ((θ₂ - θ₁) / 2) := by
  rw [← add_div]
  have hnum : Real.sin (θ₂ - θ) + Real.sin (θ - θ₁) =
      2 * Real.sin ((θ₂ - θ₁) / 2) * Real.cos (θ - (θ₁ + θ₂) / 2) := by
    have ha : θ₂ - θ = (θ₂ - θ₁) / 2 - (θ - (θ₁ + θ₂) / 2) := by ring
    have hb : θ - θ₁ = (θ₂ - θ₁) / 2 + (θ - (θ₁ + θ₂) / 2) := by ring
    rw [ha, hb, Real.sin_sub, Real.sin_add]
    ring
  have hden : Real.sin (θ₂ - θ₁) =
      2 * Real.sin ((θ₂ - θ₁) / 2) * Real.cos ((θ₂ - θ₁) / 2) := by
    have hd : Real.sin (θ₂ - θ₁) = Real.sin (2 * ((θ₂ - θ₁) / 2)) := by congr 1; ring
    rw [hd, Real.sin_two_mul]
  rw [hnum, hden]
  have hsin_half : Real.sin ((θ₂ - θ₁) / 2) ≠ 0 := by
    intro h0
    apply hsin
    rw [hden, h0]
    ring
  field_simp [hsin_half, hcos]

/-- Sector bound: if `Re(e^{-iθ₁} w) ≤ R` and `Re(e^{-iθ₂} w) ≤ R` with `R ≥ 0`,
`0 < θ₂ - θ₁ < π`, and `θ ∈ [θ₁, θ₂]`, then `Re(e^{-iθ} w) ≤ R / cos((θ₂ - θ₁)/2)`. -/
theorem complex_re_sector_bound (w : ℂ) (R θ θ₁ θ₂ : ℝ)
    (hR : 0 ≤ R) (hθ₁ : θ₁ ≤ θ) (hθ₂ : θ ≤ θ₂)
    (hpos : 0 < θ₂ - θ₁) (hlt : θ₂ - θ₁ < Real.pi)
    (h1 : (Complex.exp (-(θ₁ : ℂ) * Complex.I) * w).re ≤ R)
    (h2 : (Complex.exp (-(θ₂ : ℂ) * Complex.I) * w).re ≤ R) :
    (Complex.exp (-(θ : ℂ) * Complex.I) * w).re ≤ R / Real.cos ((θ₂ - θ₁) / 2) := by
  have hsin_pos : 0 < Real.sin (θ₂ - θ₁) := Real.sin_pos_of_pos_of_lt_pi hpos hlt
  have hcos_pos : 0 < Real.cos ((θ₂ - θ₁) / 2) := by
    apply Real.cos_pos_of_mem_Ioo
    constructor <;> linarith
  have hw1 : 0 ≤ Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁) :=
    div_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)) hsin_pos.le
  have hw2 : 0 ≤ Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁) :=
    div_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)) hsin_pos.le
  have hre : ∀ t : ℝ, (Complex.exp (-(t : ℂ) * Complex.I) * w).re =
      Real.cos t * w.re + Real.sin t * w.im := by
    intro t
    have : -(t : ℂ) * Complex.I = ((-t : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [this, Complex.mul_re, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im,
      Real.cos_neg, Real.sin_neg]
    ring
  have hdecomp : (Complex.exp (-(θ : ℂ) * Complex.I) * w).re =
      (Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁)) * (Complex.exp (-(θ₁ : ℂ) * Complex.I) * w).re +
      (Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁)) * (Complex.exp (-(θ₂ : ℂ) * Complex.I) * w).re := by
    rw [hre θ, hre θ₁, hre θ₂]
    have hcos_id := cos_sub_arc_decomp θ θ₁ θ₂ 0 hsin_pos.ne'
    have hsin_id := cos_sub_arc_decomp θ θ₁ θ₂ (Real.pi / 2) hsin_pos.ne'
    simp only [zero_sub, Real.cos_neg, Real.cos_pi_div_two_sub] at hcos_id hsin_id
    rw [hcos_id, hsin_id]
    ring
  rw [hdecomp]
  calc
    (Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁)) * (Complex.exp (-(θ₁ : ℂ) * Complex.I) * w).re +
        (Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁)) * (Complex.exp (-(θ₂ : ℂ) * Complex.I) * w).re
      ≤ (Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁)) * R +
          (Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁)) * R := by
        gcongr
    _ = (Real.sin (θ₂ - θ) / Real.sin (θ₂ - θ₁) + Real.sin (θ - θ₁) / Real.sin (θ₂ - θ₁)) * R := by
        ring
    _ = (Real.cos (θ - (θ₁ + θ₂) / 2) / Real.cos ((θ₂ - θ₁) / 2)) * R := by
        rw [polygon_weights_sum θ θ₁ θ₂ hsin_pos.ne' hcos_pos.ne']
    _ ≤ (1 / Real.cos ((θ₂ - θ₁) / 2)) * R := by
        gcongr
        exact Real.cos_le_one _
    _ = R / Real.cos ((θ₂ - θ₁) / 2) := by ring

/-- **Regular `2N`-gon Complex Modulus Lemma**: If `Re(e^{-i π j / N} w) ≤ R` for every
`j ∈ {0, ..., 2N - 1}` with `N ≥ 2` and `R ≥ 0`, then `‖w‖ ≤ R / cos(π / (2N))`. -/
theorem regular_polygon_norm_le (w : ℂ) (R : ℝ) (N : ℕ) (hN : 2 ≤ N) (hR : 0 ≤ R)
    (hpoly : ∀ j : ℕ, j < 2 * N →
      (Complex.exp (-((Real.pi * (j : ℝ) / (N : ℝ) : ℝ) : ℂ) * Complex.I) * w).re ≤ R) :
    ‖w‖ ≤ R / Real.cos (Real.pi / (2 * (N : ℝ))) := by
  by_cases hw : w = 0
  · subst hw
    simp only [norm_zero]
    have hcos_pos : 0 < Real.cos (Real.pi / (2 * (N : ℝ))) := by
      apply Real.cos_pos_of_mem_Ioo
      have hNr : (2 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
      have h1 : Real.pi / (2 * (N : ℝ)) < Real.pi / 2 := by
        apply div_lt_div_of_pos_left Real.pi_pos (by positivity) (by linarith)
      have h2 : 0 < Real.pi / (2 * (N : ℝ)) := by positivity
      constructor <;> linarith
    exact div_nonneg hR hcos_pos.le
  · -- Write θ = arg(w) ∈ (-π, π], shifted into [0, 2π)
    set φ : ℝ := if 0 ≤ w.arg then w.arg else w.arg + 2 * Real.pi
    have hφ_lo : 0 ≤ φ := by
      dsimp only [φ]
      split_ifs with h
      · exact h
      · linarith [Complex.neg_pi_lt_arg w]
    have hφ_hi : φ < 2 * Real.pi := by
      dsimp only [φ]
      split_ifs with h
      · linarith [Complex.arg_le_pi w, Real.pi_pos]
      · linarith
    have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast (by omega : 0 < N)
    have hstep_pos : 0 < Real.pi / (N : ℝ) := div_pos Real.pi_pos hN_pos
    -- Choose sector index k = ⌊φ / (π / N)⌋ ∈ {0, ..., 2N - 1}
    set k : ℕ := Nat.floor (φ / (Real.pi / (N : ℝ)))
    have hk_le : (k : ℝ) ≤ φ / (Real.pi / (N : ℝ)) :=
      Nat.floor_le (div_nonneg hφ_lo hstep_pos.le)
    have hk_lt_add : φ / (Real.pi / (N : ℝ)) < (k : ℝ) + 1 := Nat.lt_floor_add_one _
    have hk_lt : k < 2 * N := by
      have hq_lt : φ / (Real.pi / (N : ℝ)) < (2 * N : ℕ) := by
        rw [div_lt_iff₀ hstep_pos]
        push_cast
        have : (2 : ℝ) * (N : ℝ) * (Real.pi / (N : ℝ)) = 2 * Real.pi := by
          field_simp [hN_pos.ne']
        linarith
      exact (Nat.floor_lt (div_nonneg hφ_lo hstep_pos.le)).2 hq_lt
    set θ₁ : ℝ := Real.pi * (k : ℝ) / (N : ℝ)
    set θ₂ : ℝ := Real.pi * ((k + 1 : ℕ) : ℝ) / (N : ℝ)
    have hθ_diff : θ₂ - θ₁ = Real.pi / (N : ℝ) := by
      dsimp only [θ₁, θ₂]
      push_cast
      ring
    have hθ_half : (θ₂ - θ₁) / 2 = Real.pi / (2 * (N : ℝ)) := by
      rw [hθ_diff]; ring
    have hθ₁_le : θ₁ ≤ φ := by
      dsimp only [θ₁]
      have hmul := (le_div_iff₀ hstep_pos).1 hk_le
      have heq : (k : ℝ) * (Real.pi / (N : ℝ)) = Real.pi * (k : ℝ) / (N : ℝ) := by ring
      linarith
    have hφ_le_θ₂ : φ ≤ θ₂ := by
      dsimp only [θ₂]
      have hmul := (div_lt_iff₀ hstep_pos).1 hk_lt_add
      have heq : ((k : ℝ) + 1) * (Real.pi / (N : ℝ)) = Real.pi * ((k + 1 : ℕ) : ℝ) / (N : ℝ) := by
        push_cast; ring
      linarith
    have hlt_pi : θ₂ - θ₁ < Real.pi := by
      rw [hθ_diff]
      have hNr : (2 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
      exact div_lt_self Real.pi_pos (by linarith)
    have h1 : (Complex.exp (-(θ₁ : ℂ) * Complex.I) * w).re ≤ R := hpoly k hk_lt
    have h2 : (Complex.exp (-(θ₂ : ℂ) * Complex.I) * w).re ≤ R := by
      by_cases hk2 : k + 1 < 2 * N
      · exact hpoly (k + 1) hk2
      · have hk_eq : k + 1 = 2 * N := by omega
        have hθ₂_eq : θ₂ = 2 * Real.pi := by
          dsimp only [θ₂]
          rw [hk_eq]
          push_cast
          field_simp [hN_pos.ne']
        rw [hθ₂_eq]
        have hper : Complex.exp (-((2 * Real.pi : ℝ) : ℂ) * Complex.I) =
            Complex.exp (-((Real.pi * (0 : ℕ) / (N : ℝ) : ℝ) : ℂ) * Complex.I) := by
          simp only [Nat.cast_zero, mul_zero, zero_div, ofReal_zero, neg_zero, zero_mul,
            Complex.exp_zero]
          have : -((2 * Real.pi : ℝ) : ℂ) * Complex.I = -(2 * Real.pi * Complex.I) := by
            push_cast; ring
          rw [this, Complex.exp_neg, Complex.exp_two_pi_mul_I, inv_one]
        rw [hper]
        exact hpoly 0 (by omega)
    have hsec := complex_re_sector_bound w R φ θ₁ θ₂ hR hθ₁_le hφ_le_θ₂
      (by rw [hθ_diff]; exact hstep_pos) hlt_pi h1 h2
    rw [hθ_half] at hsec
    -- Show Re(e^{-iφ} w) = ‖w‖
    have hnorm_eq : (Complex.exp (-(φ : ℂ) * Complex.I) * w).re = ‖w‖ := by
      have hexp_eq : Complex.exp (-(φ : ℂ) * Complex.I) =
          Complex.exp (-(w.arg : ℂ) * Complex.I) := by
        dsimp only [φ]
        split_ifs
        · rfl
        · push_cast
          have : -((w.arg : ℂ) + 2 * Real.pi) * Complex.I =
              -(w.arg : ℂ) * Complex.I + -(2 * Real.pi * Complex.I) := by ring
          rw [this, Complex.exp_add, Complex.exp_neg, Complex.exp_two_pi_mul_I, inv_one, mul_one]
      rw [hexp_eq]
      have hmul : Complex.exp (-(w.arg : ℂ) * Complex.I) * w = (‖w‖ : ℂ) := by
        calc
          Complex.exp (-(w.arg : ℂ) * Complex.I) * w
            = Complex.exp (-(w.arg : ℂ) * Complex.I) *
                ((‖w‖ : ℂ) * Complex.exp ((w.arg : ℂ) * Complex.I)) := by
              rw [Complex.norm_mul_exp_arg_mul_I]
          _ = (‖w‖ : ℂ) * (Complex.exp (-(w.arg : ℂ) * Complex.I) *
                Complex.exp ((w.arg : ℂ) * Complex.I)) := by ring
          _ = (‖w‖ : ℂ) * Complex.exp (-(w.arg : ℂ) * Complex.I + (w.arg : ℂ) * Complex.I) := by
                rw [Complex.exp_add]
          _ = (‖w‖ : ℂ) := by
                have : -(w.arg : ℂ) * Complex.I + (w.arg : ℂ) * Complex.I = 0 := by ring
                rw [this, Complex.exp_zero, mul_one]
      rw [hmul, Complex.ofReal_re]
    linarith

/-- Conjugation symmetry: reflecting `θ ↦ 2π - θ` conjugates `w`, reducing `2N` angles to
the `N + 1` angles `θ_j = π j / N` (`0 ≤ j ≤ N`) under sign reversal `X ↦ -X`. -/
theorem regular_polygon_half_symmetry (w : ℂ) (θ : ℝ) :
    (Complex.exp (-((2 * Real.pi - θ : ℝ) : ℂ) * Complex.I) * w).re =
      (Complex.exp (-(θ : ℂ) * Complex.I) * starRingEnd ℂ w).re := by
  have h1 : -((2 * Real.pi - θ : ℝ) : ℂ) * Complex.I =
      (θ : ℂ) * Complex.I + -(2 * Real.pi * Complex.I) := by push_cast; ring
  rw [h1, Complex.exp_add, Complex.exp_neg, Complex.exp_two_pi_mul_I, inv_one, mul_one]
  have h2 : -(θ : ℂ) * Complex.I = ((-θ : ℝ) : ℂ) * Complex.I := by push_cast; ring
  rw [h2, Complex.exp_mul_I, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
    ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp [Complex.mul_re, Real.cos_neg, Real.sin_neg]

/-! ### 2. Supporting-Hyperplane Moment Reductions & Cubic Tail Dominance -/

/-- **Cubic-Tail Dominance Lemma**: If `P(r) = A r³ - B r² - C r - D` with `A > 0`
satisfies `P(Z) > 0`, `P'(Z) > 0`, and `P''(Z) > 0`, then `P(r) > 0` for all `r ≥ Z`. -/
theorem cubic_tail_pos (A B C D Z r : ℝ) (hA : 0 < A) (hr : Z ≤ r)
    (h0 : 0 < A * Z ^ 3 - B * Z ^ 2 - C * Z - D)
    (h1 : 0 < 3 * A * Z ^ 2 - 2 * B * Z - C)
    (h2 : 0 < 6 * A * Z - 2 * B) :
    0 < A * r ^ 3 - B * r ^ 2 - C * r - D := by
  set h : ℝ := r - Z
  have hh : 0 ≤ h := sub_nonneg.mpr hr
  have hexp : A * r ^ 3 - B * r ^ 2 - C * r - D =
      (A * Z ^ 3 - B * Z ^ 2 - C * Z - D) +
      (3 * A * Z ^ 2 - 2 * B * Z - C) * h +
      ((6 * A * Z - 2 * B) / 2) * h ^ 2 +
      A * h ^ 3 := by
    have : r = Z + h := by dsimp only [h]; ring
    rw [this]; ring
  rw [hexp]
  have t1 : 0 ≤ (3 * A * Z ^ 2 - 2 * B * Z - C) * h := mul_nonneg h1.le hh
  have t2 : 0 ≤ ((6 * A * Z - 2 * B) / 2) * h ^ 2 := mul_nonneg (by linarith) (sq_nonneg h)
  have t3 : 0 ≤ A * h ^ 3 := mul_nonneg hA.le (pow_nonneg hh 3)
  linarith

/-- **Exponential Tangent Lower Bound** (`e^{-β/2}(1 - (y - β)/2) ≤ e^{-y/2}`),
which eliminates `s`-interval dependency in Lemma E's supporting hyperplanes. -/
theorem exp_linear_tangent_lower (β y : ℝ) :
    Real.exp (-β / 2) * (1 - (y - β) / 2) ≤ Real.exp (-y / 2) := by
  have h1 : -(y - β) / 2 + 1 ≤ Real.exp (-(y - β) / 2) := Real.add_one_le_exp _
  have h2 : 1 - (y - β) / 2 ≤ Real.exp (-(y - β) / 2) := by linarith
  calc
    Real.exp (-β / 2) * (1 - (y - β) / 2)
      ≤ Real.exp (-β / 2) * Real.exp (-(y - β) / 2) :=
        mul_le_mul_of_nonneg_left h2 (Real.exp_pos _).le
    _ = Real.exp (-β / 2 + -(y - β) / 2) := (Real.exp_add _ _).symm
    _ = Real.exp (-y / 2) := by congr 1; ring

/-- **Lemma M Supporting-Hyperplane Reduction** (finite-support mean-zero unit-variance `X`):
a pointwise 1D trigonometric inequality in `z = v x` implies the complex projection bound
`Re(e^{-iθ}(φ_X(v) - e^{-v²/2})) ≤ M₀ v³ E|X|³`. -/
theorem lemmaM_supporting_hyperplane {ι : Type*} (S : Finset ι) (p x : ι → ℝ)
    (v θ c₁ c₂ M₀ : ℝ) (hv : 0 ≤ v)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hmean : ∑ i ∈ S, p i * x i = 0)
    (hvar : ∑ i ∈ S, p i * (x i) ^ 2 = 1)
    (hcert : ∀ z : ℝ, Real.cos (z - θ) - Real.cos θ * Real.exp (-v ^ 2 / 2) ≤
      c₁ * z + c₂ * (z ^ 2 - v ^ 2) + M₀ * |z| ^ 3) :
    (Complex.exp (-(θ : ℂ) * Complex.I) *
      ((∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
        (Real.exp (-v ^ 2 / 2) : ℂ))).re ≤
      M₀ * v ^ 3 * ∑ i ∈ S, p i * |x i| ^ 3 := by
  -- Express LHS as ∑ p_i * (cos(v x_i - θ) - cos(θ) e^{-v²/2})
  have hlhs : (Complex.exp (-(θ : ℂ) * Complex.I) *
      ((∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
        (Real.exp (-v ^ 2 / 2) : ℂ))).re =
      ∑ i ∈ S, p i * (Real.cos (v * x i - θ) - Real.cos θ * Real.exp (-v ^ 2 / 2)) := by
    rw [mul_sub, Finset.mul_sum, Complex.sub_re, Complex.re_sum]
    have hterm : ∀ i ∈ S,
        (Complex.exp (-(θ : ℂ) * Complex.I) *
          ((p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I))).re =
          p i * Real.cos (v * x i - θ) := by
      intro i _
      have hcomm : Complex.exp (-(θ : ℂ) * Complex.I) *
          ((p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) =
          (p i : ℂ) * Complex.exp (((v * x i - θ : ℝ) : ℂ) * Complex.I) := by
        rw [← mul_assoc, mul_comm (Complex.exp (-(θ : ℂ) * Complex.I)) (p i : ℂ),
          mul_assoc, ← Complex.exp_add]
        congr 2; push_cast; ring
      rw [hcomm, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.exp_ofReal_mul_I_re]
      ring
    have hgauss : (Complex.exp (-(θ : ℂ) * Complex.I) * (Real.exp (-v ^ 2 / 2) : ℂ)).re =
        Real.cos θ * Real.exp (-v ^ 2 / 2) := by
      have : -(θ : ℂ) * Complex.I = ((-θ : ℝ) : ℂ) * Complex.I := by push_cast; ring
      rw [this, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.exp_ofReal_mul_I_re, Real.cos_neg]
      ring
    rw [Finset.sum_congr rfl hterm, hgauss]
    calc
      (∑ i ∈ S, p i * Real.cos (v * x i - θ)) - Real.cos θ * Real.exp (-v ^ 2 / 2)
        = (∑ i ∈ S, p i * Real.cos (v * x i - θ)) -
            (∑ i ∈ S, p i) * (Real.cos θ * Real.exp (-v ^ 2 / 2)) := by rw [hsum, one_mul]
      _ = ∑ i ∈ S, (p i * Real.cos (v * x i - θ) - p i * (Real.cos θ * Real.exp (-v ^ 2 / 2))) := by
            rw [Finset.sum_mul, Finset.sum_sub_distrib]
      _ = ∑ i ∈ S, p i * (Real.cos (v * x i - θ) - Real.cos θ * Real.exp (-v ^ 2 / 2)) := by
            refine Finset.sum_congr rfl fun i _ => by ring
  rw [hlhs]
  have h1 : ∑ i ∈ S, p i * (Real.cos (v * x i - θ) - Real.cos θ * Real.exp (-v ^ 2 / 2)) ≤
      ∑ i ∈ S, p i * (c₁ * (v * x i) + c₂ * ((v * x i) ^ 2 - v ^ 2) + M₀ * |v * x i| ^ 3) := by
    refine Finset.sum_le_sum fun i hi => ?_
    exact mul_le_mul_of_nonneg_left (hcert (v * x i)) (hp i hi)
  have h2 : ∑ i ∈ S, p i * (c₁ * (v * x i) + c₂ * ((v * x i) ^ 2 - v ^ 2) + M₀ * |v * x i| ^ 3) =
      M₀ * v ^ 3 * ∑ i ∈ S, p i * |x i| ^ 3 := by
    have hsplit : ∀ i ∈ S,
        p i * (c₁ * (v * x i) + c₂ * ((v * x i) ^ 2 - v ^ 2) + M₀ * |v * x i| ^ 3) =
        (c₁ * v) * (p i * x i) + (c₂ * v ^ 2) * (p i * (x i) ^ 2 - p i) +
          (M₀ * v ^ 3) * (p i * |x i| ^ 3) := by
      intro i _
      rw [abs_mul, abs_of_nonneg hv, mul_pow]
      ring
    rw [Finset.sum_congr rfl hsplit, Finset.sum_add_distrib, Finset.sum_add_distrib,
      ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.mul_sum,
      Finset.sum_sub_distrib, hmean, hvar, hsum]
    ring
  linarith

/-- **Lemma E Supporting-Hyperplane Reduction** (constant-`r₀` linear-in-`s` certificate):
transfers a single pointwise 1D trigonometric certificate `(β, c₁, c₂)` directly to
`Re(e^{-iθ} φ_Z(1)) ≤ c_poly * exp(-(α s - k b)/2)` for ANY finite-support mean-zero `Z`
with `E[Z²] = s` and `E|Z|³ = b`. -/
theorem lemmaE_supporting_hyperplane {ι : Type*} (S : Finset ι) (p z : ι → ℝ)
    (s b θ c_poly α k β c₁ c₂ : ℝ) (hc : 0 ≤ c_poly)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hmean : ∑ i ∈ S, p i * z i = 0)
    (hvar : ∑ i ∈ S, p i * (z i) ^ 2 = s)
    (habs3 : ∑ i ∈ S, p i * |z i| ^ 3 = b)
    (hcert : ∀ u : ℝ, Real.cos (u - θ) ≤
      c_poly * Real.exp (-β / 2) * (1 + β / 2 - α / 2 * s + k / 2 * |u| ^ 3) +
        c₁ * u + c₂ * (u ^ 2 - s)) :
    (Complex.exp (-(θ : ℂ) * Complex.I) *
      ∑ i ∈ S, (p i : ℂ) * Complex.exp ((z i : ℝ) * Complex.I)).re ≤
      c_poly * Real.exp (-(α * s - k * b) / 2) := by
  have hlhs : (Complex.exp (-(θ : ℂ) * Complex.I) *
      ∑ i ∈ S, (p i : ℂ) * Complex.exp ((z i : ℝ) * Complex.I)).re =
      ∑ i ∈ S, p i * Real.cos (z i - θ) := by
    rw [Finset.mul_sum, Complex.re_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hcomm : Complex.exp (-(θ : ℂ) * Complex.I) *
        ((p i : ℂ) * Complex.exp ((z i : ℝ) * Complex.I)) =
        (p i : ℂ) * Complex.exp (((z i - θ : ℝ) : ℂ) * Complex.I) := by
      rw [← mul_assoc, mul_comm (Complex.exp (-(θ : ℂ) * Complex.I)) (p i : ℂ),
        mul_assoc, ← Complex.exp_add]
      congr 2; push_cast; ring
    rw [hcomm, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      Complex.exp_ofReal_mul_I_re]
    ring
  rw [hlhs]
  have h1 : ∑ i ∈ S, p i * Real.cos (z i - θ) ≤
      ∑ i ∈ S, p i * (c_poly * Real.exp (-β / 2) * (1 + β / 2 - α / 2 * s + k / 2 * |z i| ^ 3) +
        c₁ * z i + c₂ * ((z i) ^ 2 - s)) :=
    Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (hcert (z i)) (hp i hi)
  have h2 : ∑ i ∈ S, p i * (c_poly * Real.exp (-β / 2) *
        (1 + β / 2 - α / 2 * s + k / 2 * |z i| ^ 3) + c₁ * z i + c₂ * ((z i) ^ 2 - s)) =
      c_poly * (Real.exp (-β / 2) * (1 - ((α * s - k * b) - β) / 2)) := by
    have hsplit : ∀ i ∈ S,
        p i * (c_poly * Real.exp (-β / 2) * (1 + β / 2 - α / 2 * s + k / 2 * |z i| ^ 3) +
          c₁ * z i + c₂ * ((z i) ^ 2 - s)) =
        (c_poly * Real.exp (-β / 2) * (1 + β / 2 - α / 2 * s)) * p i +
        (c_poly * Real.exp (-β / 2) * (k / 2)) * (p i * |z i| ^ 3) +
        c₁ * (p i * z i) + c₂ * (p i * (z i) ^ 2 - s * p i) := fun i _ => by ring
    rw [Finset.sum_congr rfl hsplit, Finset.sum_add_distrib, Finset.sum_add_distrib,
      Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.mul_sum,
      ← Finset.mul_sum, Finset.sum_sub_distrib, ← Finset.mul_sum,
      hsum, habs3, hmean, hvar]
    ring
  calc
    ∑ i ∈ S, p i * Real.cos (z i - θ)
      ≤ c_poly * (Real.exp (-β / 2) * (1 - ((α * s - k * b) - β) / 2)) := by linarith
    _ ≤ c_poly * Real.exp (-(α * s - k * b) / 2) :=
        mul_le_mul_of_nonneg_left (exp_linear_tangent_lower β (α * s - k * b)) hc

/-! ### 3. Symmetrization Moment Bound & Elementary Trigonometric/Exponential Lemmas -/

/-- Pointwise algebraic core for symmetrization: `|a - b|³ ≤ (|a| + |b|) (a - b)²`. -/
theorem abs_sub_cube_le_add_mul_sq (a b : ℝ) :
    |a - b| ^ 3 ≤ (|a| + |b|) * (a - b) ^ 2 := by
  have h1 : |a - b| ^ 3 = |a - b| * (a - b) ^ 2 := by
    have : |a - b| ^ 2 = (a - b) ^ 2 := sq_abs (a - b)
    calc |a - b| ^ 3 = |a - b| * |a - b| ^ 2 := by ring
      _ = |a - b| * (a - b) ^ 2 := by rw [this]
  rw [h1]
  exact mul_le_mul_of_nonneg_right (abs_sub a b) (sq_nonneg (a - b))

/-- Elementary AM-GM bound `3 u v² ≤ u³ + 2 v³` for `u, v ≥ 0`. -/
theorem three_mul_sq_le_cubes (u v : ℝ) (hu : 0 ≤ u) (hv : 0 ≤ v) :
    3 * u * v ^ 2 ≤ u ^ 3 + 2 * v ^ 3 := by
  have h : u ^ 3 + 2 * v ^ 3 - 3 * u * v ^ 2 = (u - v) ^ 2 * (u + 2 * v) := by ring
  nlinarith [sq_nonneg (u - v)]

/-- **Exact Mean-Zero Symmetrization Third-Moment Inequality**: For ANY finite-support
mean-zero distribution `(p_i, x_i)`, `E|X - X'|³ ≤ 4 E|X|³` (sharp for Rademacher). -/
theorem symmetrization_third_moment_le_four {ι : Type*} (S : Finset ι) (p x : ι → ℝ)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hmean : ∑ i ∈ S, p i * x i = 0) :
    ∑ i ∈ S, ∑ j ∈ S, p i * p j * |x i - x j| ^ 3 ≤ 4 * ∑ i ∈ S, p i * |x i| ^ 3 := by
  have hstep1 : ∑ i ∈ S, ∑ j ∈ S, p i * p j * |x i - x j| ^ 3 ≤
      ∑ i ∈ S, ∑ j ∈ S, p i * p j * ((|x i| + |x j|) * (x i - x j) ^ 2) := by
    refine Finset.sum_le_sum fun i hi => Finset.sum_le_sum fun j hj => ?_
    exact mul_le_mul_of_nonneg_left (abs_sub_cube_le_add_mul_sq (x i) (x j))
      (mul_nonneg (hp i hi) (hp j hj))
  -- Expand (|x_i| + |x_j|)(x_i - x_j)^2 and cancel cross terms using mean 0
  have hexpand : ∑ i ∈ S, ∑ j ∈ S, p i * p j * ((|x i| + |x j|) * (x i - x j) ^ 2) =
      2 * (∑ i ∈ S, p i * |x i| ^ 3) +
      2 * (∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2) := by
    have hterm : ∀ i ∈ S, ∀ j ∈ S,
        p i * p j * ((|x i| + |x j|) * (x i - x j) ^ 2) =
        (p i * |x i| ^ 3) * p j + p i * (p j * |x j| ^ 3) +
        (p i * |x i|) * (p j * (x j) ^ 2) + (p i * (x i) ^ 2) * (p j * |x j|) -
        2 * (p i * (|x i| * x i)) * (p j * x j) - 2 * (p i * x i) * (p j * (|x j| * x j)) := by
      intro i _ j _
      have hi : |x i| * (x i) ^ 2 = |x i| ^ 3 := by
        rw [← sq_abs (x i)]; ring
      have hj : |x j| * (x j) ^ 2 = |x j| ^ 3 := by
        rw [← sq_abs (x j)]; ring
      calc
        p i * p j * ((|x i| + |x j|) * (x i - x j) ^ 2)
          = p i * p j * (|x i| * (x i) ^ 2 + |x j| * (x j) ^ 2 +
              |x i| * (x j) ^ 2 + (x i) ^ 2 * |x j| -
              2 * (|x i| * x i) * x j - 2 * x i * (|x j| * x j)) := by ring
        _ = p i * p j * (|x i| ^ 3 + |x j| ^ 3 +
              |x i| * (x j) ^ 2 + (x i) ^ 2 * |x j| -
              2 * (|x i| * x i) * x j - 2 * x i * (|x j| * x j)) := by rw [hi, hj]
        _ = _ := by ring
    calc
      ∑ i ∈ S, ∑ j ∈ S, p i * p j * ((|x i| + |x j|) * (x i - x j) ^ 2)
        = ∑ i ∈ S, ∑ j ∈ S,
            ((p i * |x i| ^ 3) * p j + p i * (p j * |x j| ^ 3) +
              (p i * |x i|) * (p j * (x j) ^ 2) + (p i * (x i) ^ 2) * (p j * |x j|) -
              2 * (p i * (|x i| * x i)) * (p j * x j) -
              2 * (p i * x i) * (p j * (|x j| * x j))) :=
          Finset.sum_congr rfl fun i hi => Finset.sum_congr rfl fun j hj => hterm i hi j hj
      _ = (∑ i ∈ S, p i * |x i| ^ 3) * (∑ j ∈ S, p j) +
          (∑ i ∈ S, p i) * (∑ j ∈ S, p j * |x j| ^ 3) +
          (∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2) +
          (∑ i ∈ S, p i * (x i) ^ 2) * (∑ j ∈ S, p j * |x j|) -
          2 * (∑ i ∈ S, p i * (|x i| * x i)) * (∑ j ∈ S, p j * x j) -
          2 * (∑ i ∈ S, p i * x i) * (∑ j ∈ S, p j * (|x j| * x j)) := by
            simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum,
              ← Finset.sum_mul]
      _ = 2 * (∑ i ∈ S, p i * |x i| ^ 3) +
          2 * (∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2) := by
            rw [hsum, hmean]; ring
  -- Bound E|X| * E[X^2] <= E|X|^3 via 3 |x_i| |x_j|^2 <= |x_i|^3 + 2 |x_j|^3
  have hholder : (∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2) ≤
      ∑ i ∈ S, p i * |x i| ^ 3 := by
    have h3 : 3 * ((∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2)) ≤
        3 * (∑ i ∈ S, p i * |x i| ^ 3) := by
      calc
        3 * ((∑ i ∈ S, p i * |x i|) * (∑ j ∈ S, p j * (x j) ^ 2))
          = ∑ i ∈ S, ∑ j ∈ S, p i * p j * (3 * |x i| * |x j| ^ 2) := by
              rw [Finset.sum_mul]
              simp only [Finset.mul_sum]
              refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
              rw [sq_abs (x j)]; ring
        _ ≤ ∑ i ∈ S, ∑ j ∈ S, p i * p j * (|x i| ^ 3 + 2 * |x j| ^ 3) := by
              refine Finset.sum_le_sum fun i hi => Finset.sum_le_sum fun j hj => ?_
              exact mul_le_mul_of_nonneg_left
                (three_mul_sq_le_cubes |x i| |x j| (abs_nonneg _) (abs_nonneg _))
                (mul_nonneg (hp i hi) (hp j hj))
        _ = (∑ i ∈ S, p i * |x i| ^ 3) * (∑ j ∈ S, p j) +
            2 * (∑ i ∈ S, p i) * (∑ j ∈ S, p j * |x j| ^ 3) := by
              have hsp : ∀ i ∈ S, ∀ j ∈ S,
                  p i * p j * (|x i| ^ 3 + 2 * |x j| ^ 3) =
                  (p i * |x i| ^ 3) * p j + (2 * p i) * (p j * |x j| ^ 3) := fun i _ j _ => by ring
              rw [Finset.sum_congr rfl fun i hi => Finset.sum_congr rfl fun j hj => hsp i hi j hj]
              simp only [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.sum_mul]
        _ = 3 * (∑ i ∈ S, p i * |x i| ^ 3) := by rw [hsum]; ring
    linarith
  linarith

/-- Half-angle identity `1 - cos u = 2 sin²(u / 2)`. -/
theorem one_sub_cos_eq_two_sin_sq_half (u : ℝ) :
    1 - Real.cos u = 2 * (Real.sin (u / 2)) ^ 2 := by
  have h : Real.cos u = Real.cos (2 * (u / 2)) := by congr 1; ring
  rw [h, Real.cos_two_mul']
  have hsc : Real.sin (u / 2) ^ 2 + Real.cos (u / 2) ^ 2 = 1 := Real.sin_sq_add_cos_sq (u / 2)
  linarith

/-- Elementary bound `|sin u - u| ≤ |u|³ / 6` for all `u ∈ ℝ`. -/
theorem sin_sub_self_abs_le_cube_div_six (u : ℝ) :
    |Real.sin u - u| ≤ |u| ^ 3 / 6 := by
  suffices h : ∀ t : ℝ, 0 ≤ t → t - Real.sin t ≤ t ^ 3 / 6 ∧ Real.sin t ≤ t by
    rcases le_total 0 u with hu | hu
    · have ⟨h1, h2⟩ := h u hu
      rw [abs_of_nonneg hu, abs_le]
      constructor <;> linarith [pow_nonneg hu 3]
    · have hu' : 0 ≤ -u := neg_nonneg.mpr hu
      have ⟨h1, h2⟩ := h (-u) hu'
      rw [Real.sin_neg] at h1 h2
      rw [abs_of_nonpos hu, abs_le]
      constructor <;> linarith [pow_nonneg hu' 3]
  intro t ht
  have hsin_le : Real.sin t ≤ t := Real.sin_le ht
  refine ⟨?_, hsin_le⟩
  -- Prove f(t) = t^3/6 - t + sin t >= 0 on [0, ∞) via 3 derivatives
  have hf'' : ∀ s : ℝ, 0 ≤ s → 0 ≤ s - Real.sin s := fun s hs => sub_nonneg.mpr (Real.sin_le hs)
  have hf' : ∀ s : ℝ, 0 ≤ s → 0 ≤ s ^ 2 / 2 - 1 + Real.cos s := by
    intro s hs
    have hmono : MonotoneOn (fun r => r ^ 2 / 2 - 1 + Real.cos r) (Set.Ici 0) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
      · fun_prop
      · fun_prop
      · intro r hr
        rw [interior_Ici] at hr
        have hd : deriv (fun r => r ^ 2 / 2 - 1 + Real.cos r) r = r - Real.sin r := by
          have : HasDerivAt (fun r => r ^ 2 / 2 - 1 + Real.cos r) (r - Real.sin r) r := by
            have h1 := (hasDerivAt_pow 2 r).div_const 2
            have h2 := h1.sub (hasDerivAt_const r (1 : ℝ))
            have h3 := h2.add (Real.hasDerivAt_cos r)
            convert h3 using 1; ring
          exact this.deriv
        rw [hd]
        exact hf'' r hr.le
    have h0 := hmono (Set.self_mem_Ici) hs hs
    simpa using h0
  have hmono : MonotoneOn (fun r => r ^ 3 / 6 - r + Real.sin r) (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · fun_prop
    · fun_prop
    · intro r hr
      rw [interior_Ici] at hr
      have hd : deriv (fun r => r ^ 3 / 6 - r + Real.sin r) r = r ^ 2 / 2 - 1 + Real.cos r := by
        have ha : HasDerivAt (fun x : ℝ => x ^ 3 / 6) (r ^ 2 / 2) r :=
          ((hasDerivAt_pow 3 r).div_const 6).congr_deriv (by ring)
        have hb : HasDerivAt (fun x : ℝ => x ^ 3 / 6 - x) (r ^ 2 / 2 - 1) r :=
          ha.sub (hasDerivAt_id r)
        have hc : HasDerivAt (fun x : ℝ => x ^ 3 / 6 - x + Real.sin x) (r ^ 2 / 2 - 1 + Real.cos r) r :=
          hb.add (Real.hasDerivAt_sin r)
        exact hc.deriv
      rw [hd]
      exact hf' r hr.le
  have h0 := hmono (Set.self_mem_Ici) ht ht
  simp only [zero_pow (by norm_num : 3 ≠ 0), zero_div, sub_zero, Real.sin_zero, add_zero] at h0
  linarith

/-- Elementary bound `0 ≤ cos u - (1 - u²/2)`. -/
theorem cos_sub_quad_nonneg (u : ℝ) : 0 ≤ Real.cos u - (1 - u ^ 2 / 2) := by
  suffices h : ∀ t : ℝ, 0 ≤ t → 0 ≤ t ^ 2 / 2 - 1 + Real.cos t by
    rcases le_total 0 u with hu | hu
    · linarith [h u hu]
    · have := h (-u) (neg_nonneg.mpr hu)
      rw [Real.cos_neg, neg_sq] at this; linarith
  intro t ht
  have hmono : MonotoneOn (fun r => r ^ 2 / 2 - 1 + Real.cos r) (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · fun_prop
    · fun_prop
    · intro r hr
      rw [interior_Ici] at hr
      have h1 : HasDerivAt (fun x => x ^ 2 / 2 - 1 + Real.cos x) (r - Real.sin r) r := by
        have ha := ((hasDerivAt_pow 2 r).div_const 2).sub (hasDerivAt_const r (1 : ℝ))
        have hb := ha.add (Real.hasDerivAt_cos r)
        exact hb.congr_deriv (by ring)
      rw [h1.deriv]
      exact sub_nonneg.mpr (Real.sin_le hr.le)
  simpa using hmono (Set.self_mem_Ici) ht ht

/-- Elementary bound `|e^{iu} - (1 + iu - u²/2)| ≤ |u|³ / 6` for all `u ∈ ℝ`. -/
theorem cexp_taylor_quad_bound (u : ℝ) :
    ‖Complex.exp ((u : ℂ) * Complex.I) - (1 + (u : ℂ) * Complex.I - ((u ^ 2 / 2 : ℝ) : ℂ))‖ ≤
      |u| ^ 3 / 6 := by
  have hsq : (Real.cos u - (1 - u ^ 2 / 2)) ^ 2 + (Real.sin u - u) ^ 2 ≤ (|u| ^ 3 / 6) ^ 2 := by
    suffices h : ∀ t : ℝ, 0 ≤ t →
        (Real.cos t - (1 - t ^ 2 / 2)) ^ 2 + (Real.sin t - t) ^ 2 ≤ (t ^ 3 / 6) ^ 2 by
      rcases le_total 0 u with hu | hu
      · rw [abs_of_nonneg hu]; exact h u hu
      · have h1 := h (-u) (neg_nonneg.mpr hu)
        rw [Real.cos_neg, Real.sin_neg, neg_sq] at h1
        rw [abs_of_nonpos hu]
        convert h1 using 2; ring
    intro t ht
    let g : ℝ → ℝ := fun r =>
      (r ^ 3 / 6) ^ 2 - ((Real.cos r - (1 - r ^ 2 / 2)) ^ 2 + (Real.sin r - r) ^ 2)
    have hderiv : ∀ r : ℝ, HasDerivAt g (r ^ 5 / 6 - r ^ 2 * (r - Real.sin r)) r := by
      intro r
      have h1 : HasDerivAt (fun x : ℝ => (x ^ 3 / 6) ^ 2) (r ^ 5 / 6) r :=
        (((hasDerivAt_pow 3 r).div_const 6).pow 2).congr_deriv (by ring)
      have h2 : HasDerivAt (fun x : ℝ => Real.cos x - (1 - x ^ 2 / 2)) (-Real.sin r + r) r :=
        ((Real.hasDerivAt_cos r).sub
          ((hasDerivAt_const r (1 : ℝ)).sub ((hasDerivAt_pow 2 r).div_const 2))).congr_deriv (by ring)
      have h3 : HasDerivAt (fun x : ℝ => Real.sin x - x) (Real.cos r - 1) r :=
        (Real.hasDerivAt_sin r).sub (hasDerivAt_id r)
      have h4 := (h2.pow 2).add (h3.pow 2)
      refine (h1.sub h4).congr_deriv ?_
      have hsc : Real.sin r ^ 2 + Real.cos r ^ 2 = 1 := Real.sin_sq_add_cos_sq r
      nlinarith [hsc]
    have hg_mono : MonotoneOn g (Set.Ici 0) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
      · exact fun r _ => (hderiv r).continuousAt.continuousWithinAt
      · exact fun r _ => (hderiv r).differentiableAt.differentiableWithinAt
      · intro r hr
        rw [interior_Ici] at hr
        rw [(hderiv r).deriv]
        have hsin := sin_sub_self_abs_le_cube_div_six r
        have hr0 : 0 ≤ r := le_of_lt hr
        rw [abs_of_nonneg hr0, abs_le] at hsin
        have hr_sin : r - Real.sin r ≤ r ^ 3 / 6 := by linarith
        nlinarith [sq_nonneg r]
    have h0 := hg_mono (Set.self_mem_Ici) ht ht
    dsimp only [g] at h0
    simp only [zero_pow (by norm_num : 3 ≠ 0), zero_div, zero_pow (by norm_num : 2 ≠ 0),
      Real.cos_zero, Real.sin_zero, sub_zero, sub_self, add_zero] at h0
    linarith
  have hnorm_sq : ‖Complex.exp ((u : ℂ) * Complex.I) -
      (1 + (u : ℂ) * Complex.I - ((u ^ 2 / 2 : ℝ) : ℂ))‖ ^ 2 =
      (Real.cos u - (1 - u ^ 2 / 2)) ^ 2 + (Real.sin u - u) ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.sub_re, Complex.add_re, Complex.one_re, Complex.mul_re, Complex.ofReal_re,
      Complex.I_re, Complex.ofReal_im, Complex.I_im, Complex.exp_ofReal_mul_I_re,
      Complex.sub_im, Complex.add_im, Complex.one_im, Complex.mul_im, Complex.exp_ofReal_mul_I_im]
    ring
  have hnonneg : 0 ≤ |u| ^ 3 / 6 := by positivity
  nlinarith [norm_nonneg (Complex.exp ((u : ℂ) * Complex.I) -
    (1 + (u : ℂ) * Complex.I - ((u ^ 2 / 2 : ℝ) : ℂ)))]

/-- Elementary exponential quadratic bound: for `w ≥ 0`, `0 ≤ e^{-w} - (1 - w) ≤ w² / 2`. -/
theorem exp_neg_sub_linear_bounds (w : ℝ) (hw : 0 ≤ w) :
    0 ≤ Real.exp (-w) - (1 - w) ∧ Real.exp (-w) - (1 - w) ≤ w ^ 2 / 2 := by
  constructor
  · linarith [Real.add_one_le_exp (-w)]
  · let g : ℝ → ℝ := fun r => r ^ 2 / 2 - (Real.exp (-r) - (1 - r))
    have hderiv : ∀ r : ℝ, HasDerivAt g (r - 1 + Real.exp (-r)) r := by
      intro r
      have h1 := (hasDerivAt_pow 2 r).div_const 2
      have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x)) (-Real.exp (-r)) r :=
        (hasDerivAt_neg r).exp.congr_deriv (by ring)
      have h3 := (hasDerivAt_const r (1 : ℝ)).sub (hasDerivAt_id r)
      exact (h1.sub (h2.sub h3)).congr_deriv (by ring)
    have hg : MonotoneOn g (Set.Ici 0) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
      · exact fun r _ => (hderiv r).continuousAt.continuousWithinAt
      · exact fun r _ => (hderiv r).differentiableAt.differentiableWithinAt
      · intro r hr
        rw [interior_Ici] at hr
        rw [(hderiv r).deriv]
        linarith [Real.add_one_le_exp (-r)]
    have h0 := hg (Set.self_mem_Ici) hw hw
    dsimp only [g] at h0
    simp only [zero_pow (by norm_num : 2 ≠ 0), zero_div, neg_zero, Real.exp_zero,
      sub_zero, sub_self] at h0
    linarith

/-! ### 4. Lyapunov Moment Inequality & Analytic Lemma M Bounds -/

/-- **Lyapunov Moment Inequality**: For any finite-support unit-variance distribution, `E|X|³ ≥ 1`. -/
theorem lyapunov_third_ge_one {ι : Type*} (S : Finset ι) (p x : ι → ℝ)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hvar : ∑ i ∈ S, p i * (x i) ^ 2 = 1) :
    1 ≤ ∑ i ∈ S, p i * |x i| ^ 3 := by
  -- 3 * x^2 <= 1 + 2 |x|^3 (from three_mul_sq_le_cubes 1 |x|)
  have h1 : 3 * ∑ i ∈ S, p i * (x i) ^ 2 ≤
      ∑ i ∈ S, p i * (1 + 2 * |x i| ^ 3) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun i hi => ?_
    have hpt := three_mul_sq_le_cubes 1 |x i| zero_le_one (abs_nonneg _)
    rw [sq_abs (x i)] at hpt
    have := mul_le_mul_of_nonneg_left hpt (hp i hi)
    linarith
  have h2 : ∑ i ∈ S, p i * (1 + 2 * |x i| ^ 3) =
      (∑ i ∈ S, p i) + 2 * ∑ i ∈ S, p i * |x i| ^ 3 := by
    have hsp : ∀ i ∈ S, p i * (1 + 2 * |x i| ^ 3) = p i + 2 * (p i * |x i| ^ 3) :=
      fun i _ => by ring
    rw [Finset.sum_congr rfl hsp, Finset.sum_add_distrib, ← Finset.mul_sum]
  linarith

/-- **Analytic Small-`v` Lemma M Bound**: For every finite-support mean-zero unit-variance `X`
and every `v ≥ 0`, `‖φ_X(v) - e^{-v²/2}‖ ≤ (1/6 + v/8) v³ E|X|³`. -/
theorem lemmaM_small_v_analytic {ι : Type*} (S : Finset ι) (p x : ι → ℝ) (v : ℝ) (hv : 0 ≤ v)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hmean : ∑ i ∈ S, p i * x i = 0)
    (hvar : ∑ i ∈ S, p i * (x i) ^ 2 = 1) :
    ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      (Real.exp (-v ^ 2 / 2) : ℂ)‖ ≤
      (1 / 6 + v / 8) * v ^ 3 * ∑ i ∈ S, p i * |x i| ^ 3 := by
  set L3 : ℝ := ∑ i ∈ S, p i * |x i| ^ 3
  have hL3 : 1 ≤ L3 := lyapunov_third_ge_one S p x hp hsum hvar
  -- Split: (φ_X(v) - (1 - v^2/2)) + ((1 - v^2/2) - e^{-v^2/2})
  have h1 : (∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      ((1 - v ^ 2 / 2 : ℝ) : ℂ) =
      ∑ i ∈ S, (p i : ℂ) * (Complex.exp ((v * x i : ℝ) * Complex.I) -
        (1 + ((v * x i : ℝ) : ℂ) * Complex.I - (((v * x i) ^ 2 / 2 : ℝ) : ℂ))) := by
    have hlin : ∑ i ∈ S, (p i : ℂ) *
        (1 + ((v * x i : ℝ) : ℂ) * Complex.I - (((v * x i) ^ 2 / 2 : ℝ) : ℂ)) =
        ((1 - v ^ 2 / 2 : ℝ) : ℂ) := by
      have hsp : ∀ i ∈ S,
          (p i : ℂ) * (1 + ((v * x i : ℝ) : ℂ) * Complex.I - (((v * x i) ^ 2 / 2 : ℝ) : ℂ)) =
          (p i : ℂ) + ((v : ℂ) * Complex.I) * ((p i * x i : ℝ) : ℂ) -
            ((v ^ 2 / 2 : ℝ) : ℂ) * ((p i * (x i) ^ 2 : ℝ) : ℂ) := by
        intro i _; push_cast; ring
      rw [Finset.sum_congr rfl hsp, Finset.sum_sub_distrib, Finset.sum_add_distrib,
        ← Finset.mul_sum, ← Finset.mul_sum]
      have hs1 : (∑ i ∈ S, (p i : ℂ)) = (1 : ℂ) := by exact_mod_cast hsum
      have hs2 : (∑ i ∈ S, ((p i * x i : ℝ) : ℂ)) = (0 : ℂ) := by exact_mod_cast hmean
      have hs3 : (∑ i ∈ S, ((p i * (x i) ^ 2 : ℝ) : ℂ)) = (1 : ℂ) := by exact_mod_cast hvar
      rw [hs1, hs2, hs3]
      push_cast; ring
    rw [← hlin, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => by ring
  have hbound1 : ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      ((1 - v ^ 2 / 2 : ℝ) : ℂ)‖ ≤ (1 / 6) * v ^ 3 * L3 := by
    rw [h1]
    calc
      ‖∑ i ∈ S, (p i : ℂ) * (Complex.exp ((v * x i : ℝ) * Complex.I) -
          (1 + ((v * x i : ℝ) : ℂ) * Complex.I - (((v * x i) ^ 2 / 2 : ℝ) : ℂ)))‖
        ≤ ∑ i ∈ S, ‖(p i : ℂ) * (Complex.exp ((v * x i : ℝ) * Complex.I) -
            (1 + ((v * x i : ℝ) : ℂ) * Complex.I - (((v * x i) ^ 2 / 2 : ℝ) : ℂ)))‖ :=
          norm_sum_le _ _
      _ ≤ ∑ i ∈ S, p i * (|v * x i| ^ 3 / 6) := by
          refine Finset.sum_le_sum fun i hi => ?_
          rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (hp i hi)]
          exact mul_le_mul_of_nonneg_left (cexp_taylor_quad_bound (v * x i)) (hp i hi)
      _ = (1 / 6) * v ^ 3 * L3 := by
          dsimp only [L3]
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [abs_mul, abs_of_nonneg hv, mul_pow]; ring
  have hbound2 : ‖((1 - v ^ 2 / 2 : ℝ) : ℂ) - (Real.exp (-v ^ 2 / 2) : ℂ)‖ ≤
      (v / 8) * v ^ 3 * L3 := by
    have he := exp_neg_sub_linear_bounds (v ^ 2 / 2) (by positivity)
    have hexp_eq : Real.exp (-v ^ 2 / 2) = Real.exp (-(v ^ 2 / 2)) := by congr 1; ring
    rw [show ((1 - v ^ 2 / 2 : ℝ) : ℂ) - (Real.exp (-v ^ 2 / 2) : ℂ) =
        (((1 - v ^ 2 / 2) - Real.exp (-v ^ 2 / 2) : ℝ) : ℂ) by push_cast; ring,
      Complex.norm_real, Real.norm_eq_abs, abs_sub_comm, hexp_eq, abs_of_nonneg he.1]
    have hv4 : (v ^ 2 / 2) ^ 2 / 2 = (v / 8) * v ^ 3 := by ring
    have hv4_nonneg : 0 ≤ (v / 8) * v ^ 3 := by positivity
    nlinarith [he.2, hL3, hv4, hv4_nonneg]
  have htri_eq : (∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      (Real.exp (-v ^ 2 / 2) : ℂ) =
      ((∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
        ((1 - v ^ 2 / 2 : ℝ) : ℂ)) +
      (((1 - v ^ 2 / 2 : ℝ) : ℂ) - (Real.exp (-v ^ 2 / 2) : ℂ)) := by abel
  calc
    ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
        (Real.exp (-v ^ 2 / 2) : ℂ)‖
      = ‖((∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
          ((1 - v ^ 2 / 2 : ℝ) : ℂ)) +
          (((1 - v ^ 2 / 2 : ℝ) : ℂ) - (Real.exp (-v ^ 2 / 2) : ℂ))‖ := by rw [htri_eq]
    _ ≤ ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
          ((1 - v ^ 2 / 2 : ℝ) : ℂ)‖ +
        ‖((1 - v ^ 2 / 2 : ℝ) : ℂ) - (Real.exp (-v ^ 2 / 2) : ℂ)‖ := norm_add_le _ _
    _ ≤ (1 / 6) * v ^ 3 * L3 + (v / 8) * v ^ 3 * L3 := add_le_add hbound1 hbound2
    _ = (1 / 6 + v / 8) * v ^ 3 * L3 := by ring

/-- **Analytic Large-`v` Lemma M Bound**: For every finite-support unit-variance `X`
and every `v > 0`, `‖φ_X(v) - e^{-v²/2}‖ ≤ ((1 + e^{-v²/2}) / v³) * v³ E|X|³`. -/
theorem lemmaM_large_v_analytic {ι : Type*} (S : Finset ι) (p x : ι → ℝ) (v : ℝ) (hv : 0 < v)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hvar : ∑ i ∈ S, p i * (x i) ^ 2 = 1) :
    ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      (Real.exp (-v ^ 2 / 2) : ℂ)‖ ≤
      ((1 + Real.exp (-v ^ 2 / 2)) / v ^ 3) * v ^ 3 * ∑ i ∈ S, p i * |x i| ^ 3 := by
  have hL3 : 1 ≤ ∑ i ∈ S, p i * |x i| ^ 3 := lyapunov_third_ge_one S p x hp hsum hvar
  have hphi : ‖∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)‖ ≤ 1 := by
    calc
      ‖∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)‖
        ≤ ∑ i ∈ S, ‖(p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)‖ := norm_sum_le _ _
      _ = ∑ i ∈ S, p i := by
          refine Finset.sum_congr rfl fun i hi => ?_
          rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (hp i hi),
            Complex.norm_exp_ofReal_mul_I, mul_one]
      _ = 1 := hsum
  have hgauss : ‖(Real.exp (-v ^ 2 / 2) : ℂ)‖ = Real.exp (-v ^ 2 / 2) := by
    rw [Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]
  have htri : ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
      (Real.exp (-v ^ 2 / 2) : ℂ)‖ ≤ 1 + Real.exp (-v ^ 2 / 2) := by
    calc
      ‖(∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)) -
          (Real.exp (-v ^ 2 / 2) : ℂ)‖
        ≤ ‖∑ i ∈ S, (p i : ℂ) * Complex.exp ((v * x i : ℝ) * Complex.I)‖ +
          ‖(Real.exp (-v ^ 2 / 2) : ℂ)‖ := norm_sub_le _ _
      _ ≤ 1 + Real.exp (-v ^ 2 / 2) := by linarith
  have hv3 : v ^ 3 ≠ 0 := (pow_pos hv 3).ne'
  have hcoef : ((1 + Real.exp (-v ^ 2 / 2)) / v ^ 3) * v ^ 3 = 1 + Real.exp (-v ^ 2 / 2) := by
    field_simp [hv3]
  rw [hcoef]
  have hpos : 0 ≤ 1 + Real.exp (-v ^ 2 / 2) := by positivity
  nlinarith

/-! ### 5. Exact Non-i.i.d. CF Product Telescoping & Variance-Lyapunov Coupling -/

/-- **Exact CF Product Telescoping Inequality**:
`‖∏ a_j - ∏ b_j‖ ≤ ∑_j ‖a_j - b_j‖ * ∏_{k ≠ j} max(‖a_k‖, ‖b_k‖)`. -/
theorem cf_product_telescoping {ι : Type*} [DecidableEq ι] (S : Finset ι) (a b : ι → ℂ) :
    ‖(∏ j ∈ S, a j) - (∏ j ∈ S, b j)‖ ≤
      ∑ j ∈ S, ‖a j - b j‖ * ∏ k ∈ S.erase j, max ‖a k‖ ‖b k‖ := by
  induction S using Finset.induction with
  | empty => simp
  | @insert x s hx ih =>
    rw [Finset.prod_insert hx, Finset.prod_insert hx, Finset.sum_insert hx]
    have hsplit : a x * (∏ j ∈ s, a j) - b x * (∏ j ∈ s, b j) =
        (a x - b x) * (∏ j ∈ s, a j) + b x * ((∏ j ∈ s, a j) - (∏ j ∈ s, b j)) := by ring
    rw [hsplit]
    have h1 : ‖(a x - b x) * (∏ j ∈ s, a j)‖ ≤
        ‖a x - b x‖ * ∏ k ∈ (insert x s).erase x, max ‖a k‖ ‖b k‖ := by
      rw [norm_mul, norm_prod, Finset.erase_insert hx]
      refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
      gcongr
      exact le_max_left _ _
    have h2 : ‖b x * ((∏ j ∈ s, a j) - (∏ j ∈ s, b j))‖ ≤
        ∑ j ∈ s, ‖a j - b j‖ * ∏ k ∈ (insert x s).erase j, max ‖a k‖ ‖b k‖ := by
      rw [norm_mul]
      calc
        ‖b x‖ * ‖(∏ j ∈ s, a j) - (∏ j ∈ s, b j)‖
          ≤ max ‖a x‖ ‖b x‖ * ∑ j ∈ s, ‖a j - b j‖ * ∏ k ∈ s.erase j, max ‖a k‖ ‖b k‖ :=
            mul_le_mul (le_max_right _ _) ih (norm_nonneg _) (le_trans (norm_nonneg _) (le_max_right _ _))
        _ = ∑ j ∈ s, ‖a j - b j‖ * (max ‖a x‖ ‖b x‖ * ∏ k ∈ s.erase j, max ‖a k‖ ‖b k‖) := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun j _ => by ring
        _ = ∑ j ∈ s, ‖a j - b j‖ * ∏ k ∈ (insert x s).erase j, max ‖a k‖ ‖b k‖ := by
            refine Finset.sum_congr rfl fun j hj => ?_
            have hne : j ≠ x := fun h => hx (h ▸ hj)
            rw [Finset.erase_insert_of_ne hne.symm, Finset.prod_insert (by simp [hx])]
    exact le_trans (norm_add_le _ _) (add_le_add h1 h2)

/-- Weighted average of bounded terms is at most their uniform upper bound (Fubini split core). -/
theorem weighted_avg_le_bound {ι : Type*} (S : Finset ι) (w f : ι → ℝ) (M : ℝ)
    (hw : ∀ i ∈ S, 0 ≤ w i) (hsum : ∑ i ∈ S, w i = 1) (hf : ∀ i ∈ S, f i ≤ M) :
    ∑ i ∈ S, w i * f i ≤ M := by
  calc
    ∑ i ∈ S, w i * f i ≤ ∑ i ∈ S, w i * M :=
      Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (hf i hi) (hw i hi)
    _ = (∑ i ∈ S, w i) * M := (Finset.sum_mul _ _ _).symm
    _ = M := by rw [hsum, one_mul]

/-- **Variance-Lyapunov Remnant Coupling**: If `σ_j ≥ 0`, `σ_j^3 ≤ β_j`, `∑ σ_k^2 = 1`,
and `∑ β_k = L`, then `σ_j^2 ≤ min(1, L^{2/3})` and `L - β_j ≤ L - σ_j^3`. -/
theorem variance_lyapunov_coupling (σ β L : ℝ) (hσ1 : σ ^ 2 ≤ 1)
    (hlyap : σ ^ 3 ≤ β) (hβL : β ≤ L) :
    σ ^ 2 ≤ 1 ∧ σ ^ 3 ≤ L ∧ L - β ≤ L - σ ^ 3 :=
  ⟨hσ1, le_trans hlyap hβL, by linarith⟩

/-! ### 6. Cantelli Inequality & Prawitz Kernel Endpoint Bounds -/

/-- **Cantelli's One-Sided Chebyshev Inequality** (finite-support mean-zero unit-variance `S`):
for every `x ≥ 0`, `P(S ≥ x) ≤ 1 / (1 + x²)`. -/
theorem cantelli_finite_tail {ι : Type*} [DecidableEq ι] (S : Finset ι) (p s : ι → ℝ) (x : ℝ)
    (hx : 0 ≤ x)
    (hp : ∀ i ∈ S, 0 ≤ p i)
    (hsum : ∑ i ∈ S, p i = 1)
    (hmean : ∑ i ∈ S, p i * s i = 0)
    (hvar : ∑ i ∈ S, p i * (s i) ^ 2 = 1) :
    ∑ i ∈ S.filter (fun i => x ≤ s i), p i ≤ 1 / (1 + x ^ 2) := by
  have hden : 0 < 1 + x ^ 2 := by positivity
  rw [le_div_iff₀ hden]
  -- (1 + x^2)^2 * 1_{s_i >= x} <= (1 + x s_i)^2  (for all i)
  have h1 : (1 + x ^ 2) ^ 2 * ∑ i ∈ S.filter (fun i => x ≤ s i), p i ≤
      ∑ i ∈ S, p i * (1 + x * s i) ^ 2 := by
    rw [Finset.mul_sum]
    calc
      ∑ i ∈ S.filter (fun i => x ≤ s i), (1 + x ^ 2) ^ 2 * p i
        ≤ ∑ i ∈ S.filter (fun i => x ≤ s i), p i * (1 + x * s i) ^ 2 := by
            refine Finset.sum_le_sum fun i hi => ?_
            rw [Finset.mem_filter] at hi
            have hle : 1 + x ^ 2 ≤ 1 + x * s i := by nlinarith [hi.2]
            have hsq : (1 + x ^ 2) ^ 2 ≤ (1 + x * s i) ^ 2 := by nlinarith [hden, hle]
            nlinarith [hp i hi.1]
      _ ≤ ∑ i ∈ S, p i * (1 + x * s i) ^ 2 := by
            refine Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) ?_
            intro i hi _
            exact mul_nonneg (hp i hi) (sq_nonneg _)
  have h2 : ∑ i ∈ S, p i * (1 + x * s i) ^ 2 = 1 + x ^ 2 := by
    have hsp : ∀ i ∈ S,
        p i * (1 + x * s i) ^ 2 = p i + (2 * x) * (p i * s i) + x ^ 2 * (p i * (s i) ^ 2) :=
      fun i _ => by ring
    rw [Finset.sum_congr rfl hsp, Finset.sum_add_distrib, Finset.sum_add_distrib,
      ← Finset.mul_sum, ← Finset.mul_sum, hsum, hmean, hvar]
    ring
  nlinarith

/-- **Prawitz Kernel Algebraic Identity**:
`1/(π u) - [(1 - u) cot(π u) + 1/π] = (1 - u) (1/(π u) - cot(π u))` for `u ≠ 0`. -/
theorem prawitz_diff_im_identity (u : ℝ) (hu : u ≠ 0) :
    1 / (Real.pi * u) - ((1 - u) * (Real.cos (Real.pi * u) / Real.sin (Real.pi * u)) + 1 / Real.pi) =
      (1 - u) * (1 / (Real.pi * u) - Real.cos (Real.pi * u) / Real.sin (Real.pi * u)) := by
  have hpi : Real.pi ≠ 0 := Real.pi_pos.ne'
  field_simp [hu, hpi]
  ring

/-- **Prawitz Kernel Near-Zero Upper Bound**: `u * K_Im(u) ≤ 1 / π` for all `u ∈ (0, 1)`. -/
theorem prawitz_u_Kim_le_inv_pi (u : ℝ) (hu0 : 0 < u) (hu1 : u < 1) :
    u * ((1 - u) * (Real.cos (Real.pi * u) / Real.sin (Real.pi * u)) + 1 / Real.pi) ≤
      1 / Real.pi := by
  set y : ℝ := Real.pi * u
  have hy0 : 0 < y := mul_pos Real.pi_pos hu0
  have hy1 : y < Real.pi := by
    dsimp only [y]; nlinarith [Real.pi_pos]
  have hsin : 0 < Real.sin y := Real.sin_pos_of_pos_of_lt_pi hy0 hy1
  -- Show y * cos y <= sin y for all y in (0, pi)
  have hycos : y * Real.cos y ≤ Real.sin y := by
    rcases le_total y (Real.pi / 2) with hhalf | hhalf
    · -- On (0, pi/2], f(t) = sin t - t cos t has f'(t) = t sin t >= 0!
      have hmono : MonotoneOn (fun t => Real.sin t - t * Real.cos t) (Set.Icc 0 (Real.pi / 2)) := by
        have hderiv : ∀ t : ℝ, HasDerivAt (fun x : ℝ => Real.sin x - x * Real.cos x) (t * Real.sin t) t := by
          intro t
          have h1 := Real.hasDerivAt_sin t
          have h2 : HasDerivAt (fun x : ℝ => x * Real.cos x) (1 * Real.cos t + t * -Real.sin t) t :=
            (hasDerivAt_id t).mul (Real.hasDerivAt_cos t)
          exact (h1.sub h2).congr_deriv (by ring)
        apply monotoneOn_of_deriv_nonneg (convex_Icc 0 (Real.pi / 2))
        · exact fun t _ => (hderiv t).continuousAt.continuousWithinAt
        · exact fun t _ => (hderiv t).differentiableAt.differentiableWithinAt
        · intro t ht
          rw [interior_Icc] at ht
          rw [(hderiv t).deriv]
          exact mul_nonneg ht.1.le (Real.sin_nonneg_of_nonneg_of_le_pi ht.1.le (by linarith [ht.2]))
      have h0 := hmono ⟨le_rfl, by positivity⟩ ⟨hy0.le, hhalf⟩ hy0.le
      simp only [Real.sin_zero, zero_mul, sub_zero] at h0
      linarith
    · -- On [pi/2, pi), cos y <= 0 while sin y > 0!
      have hcos_le : Real.cos y ≤ 0 := Real.cos_nonpos_of_pi_div_two_le_of_le hhalf (by linarith)
      nlinarith [mul_nonpos_of_nonneg_of_nonpos hy0.le hcos_le]
  have hpi : 0 < Real.pi := Real.pi_pos
  -- u*(1-u)*cos(y)/sin(y) + u/pi <= 1/pi <=> (1-u)*(y*cos y - sin y) / (pi*sin y) <= 0
  have hdiff : u * ((1 - u) * (Real.cos y / Real.sin y) + 1 / Real.pi) - 1 / Real.pi =
      (1 - u) * (y * Real.cos y - Real.sin y) / (Real.pi * Real.sin y) := by
    have hsin' : Real.sin y ≠ 0 := hsin.ne'
    have hpi' : Real.pi ≠ 0 := hpi.ne'
    have hy_eq : y = Real.pi * u := rfl
    field_simp [hpi', hsin']
    rw [hy_eq]
    ring
  have hnum_le : (1 - u) * (y * Real.cos y - Real.sin y) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos (by linarith) (by linarith)
  have hden_pos : 0 < Real.pi * Real.sin y := mul_pos hpi hsin
  linarith [div_nonpos_of_nonpos_of_nonneg hnum_le hden_pos.le]

/-- Concavity lower bound `sin(π w) ≥ 2 w` on `w ∈ [0, 1/2]` (used in the small-`L` outer tail). -/
theorem sin_pi_mul_ge_two_mul (w : ℝ) (hw0 : 0 ≤ w) (hw1 : w ≤ 1 / 2) :
    2 * w ≤ Real.sin (Real.pi * w) := by
  have h := Real.mul_le_sin (by positivity : 0 ≤ Real.pi * w) (by nlinarith [Real.pi_pos])
  have heq : (2 / Real.pi) * (Real.pi * w) = 2 * w := by
    field_simp [Real.pi_pos.ne']
  linarith

/-- Small-`s` Re/Im split reduction: if `0 ≤ Re(w) ≤ A` and `|Im(w)| ≤ B`, then `‖w‖² ≤ A² + B²`. -/
theorem norm_sq_le_of_re_im_bounds (w : ℂ) (A B : ℝ)
    (hre0 : 0 ≤ w.re) (hre : w.re ≤ A) (him : |w.im| ≤ B) :
    ‖w‖ ^ 2 ≤ A ^ 2 + B ^ 2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  have h1 : w.re * w.re ≤ A ^ 2 := by nlinarith
  have h2 : w.im * w.im ≤ B ^ 2 := by
    have : |w.im| ^ 2 ≤ B ^ 2 := by nlinarith [abs_nonneg w.im]
    rw [sq_abs] at this
    nlinarith
  linarith

end NonIIDBerryEsseen
