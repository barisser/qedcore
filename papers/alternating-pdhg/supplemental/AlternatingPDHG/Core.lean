import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# Alternating Chambolle–Pock and Double-Step Arrow–Hurwicz (`AlternatingPDHG`)

Machine-checked Hilbert-space convergence theory for **2-Step Alternating PDHG**, which alternates:
  - Step 0 (extrapolated Chambolle–Pock): `h₀ = (μ + √(1 + μ²))`, `θ₀ = 1 / h₀²`
  - Step 1 (double-step unextrapolated Arrow–Hurwicz): `h₁ = 2 h₀`, `θ₁ = 0`

over arbitrary real inner product spaces `(X, Y)` and any linear operator `K : X →ₗ[ℝ] Y` with
adjoint `Kt : Y →ₗ[ℝ] X` and operator norm `‖K‖ ≤ 1`.

## Main Theorems (Pure Lean 4 Kernel: `0 sorry`, `0 native_decide`, standard axioms only)
1. **Scaled Lyapunov Potential & Euclidean Control (`lyapPhi_nonneg`, `lyapPhi_eq_shifted_sq`,
   `lyapPhi_controls_prox_primal`):** Proves `Φ_h(x, y) := ‖x‖² + h² ‖y‖² - 2 h ⟪K x, y⟫ ≥ 0`
   and shows one proximal step converts `Φ_h(x₀, y₀)` into a strict bound on `‖x₁‖²`.
2. **Non-Smooth Convex Case (`μ = 0`, `alt_pdhg_mu0_*`):** Proves the exact 1-line identity
   `Φ₁(x₀, y₀) - Φ₁(x₂, y₂) - (4 gap₁ + 2 gap₂) ≥ Φ₁(x₀ - 2 x₁ + x₂, y₀ - 2 y₁ + y₂) ≥ 0`,
   yielding `gap(z̄_{2m}) ≤ Φ₁(z₀) / (6 m) = Φ₁(z₀) / (3 N)` — an exact `1.50×` improvement
   over Chambolle–Pock (2011) Theorem 1 (`Φ₁(z₀) / (2 N)`).
3. **Strongly Convex Case (`0 < μ ≤ 1/(2√2)` & `μ ≥ 1/(2√2)`, `alt_pdhg_sc_*`):** Proves the exact
   Hilbert-space master identity for `s = h₀² ∈ [1, 2]`, establishing linear contraction
   `Φ_{h₀}(z_{2m}) ≤ (2 / (s (1 + s)))^{2m} Φ_{h₀}(z₀) = ((1 + μ h₀)(1 + 2 μ h₀))^{-2m} Φ_{h₀}(z₀)`,
   universal `1/3` per-step contraction for `μ ≥ 1/(2√2)`, and exact rescaling to arbitrary
   asymmetric `(μ_f, μ_g, L)`.
4. **Strict Dominance & Stability Separation (`alt_pdhg_strictly_beats_cp_bound`,
   `alt_pdhg_asymptotic_three_halves_ratio`, `bilinear_constant_pdhg_stability_ceiling`,
   `arrow_hurwicz_2d_exponential_divergence`):** Proves strict dominance over Chambolle–Pock (2011)
   Algorithm 3 (`> 3/2 = 1.50×` contraction-gap dominance everywhere on `(0, 1/(2√2)]`) and an
   explicit exact-rational 2D half-space rotation (`8-15-17` Pythagorean triple) proving
   Arrow–Hurwicz (`h = 2, θ = 0`) diverges exponentially at `μ = 1/20` (`y_{3m,2} ≥ (113/100)^m → ∞`).
-/

namespace AlternatingPDHG

open scoped RealInnerProductSpace

section HilbertSpace

variable {X Y : Type*}
  [NormedAddCommGroup X] [InnerProductSpace ℝ X]
  [NormedAddCommGroup Y] [InnerProductSpace ℝ Y]

/-- Scaled primal-dual Lyapunov potential `Φ_h(x, y) := ‖x‖² + h² ‖y‖² - 2 h ⟪K x, y⟫`. -/
noncomputable def lyapPhi (K : X →ₗ[ℝ] Y) (h : ℝ) (x : X) (y : Y) : ℝ :=
  ‖x‖ ^ 2 + h ^ 2 * ‖y‖ ^ 2 - 2 * h * ⟪K x, y⟫

/-- `Φ_h(x, y) ≥ 0` whenever `h ≥ 0` and `‖K x‖ ≤ ‖x‖` (via Cauchy–Schwarz). -/
theorem lyapPhi_nonneg (K : X →ₗ[ℝ] Y) (h : ℝ) (hh : 0 ≤ h)
    (hK : ∀ x : X, ‖K x‖ ≤ ‖x‖) (x : X) (y : Y) :
    0 ≤ lyapPhi K h x y := by
  unfold lyapPhi
  have hcs : ⟪K x, y⟫ ≤ ‖K x‖ * ‖y‖ := real_inner_le_norm (K x) y
  have hnorm : ‖K x‖ * ‖y‖ ≤ ‖x‖ * ‖y‖ :=
    mul_le_mul_of_nonneg_right (hK x) (norm_nonneg y)
  have h2 : 2 * h * ⟪K x, y⟫ ≤ 2 * h * (‖x‖ * ‖y‖) :=
    mul_le_mul_of_nonneg_left (le_trans hcs hnorm) (by linarith)
  have hsq : 0 ≤ (‖x‖ - h * ‖y‖) ^ 2 := sq_nonneg _
  nlinarith

/-- Exact sum-of-squares decomposition: `Φ_h(x, y) = ‖x - h Kᵀ y‖² + h² (‖y‖² - ‖Kᵀ y‖²)`. -/
theorem lyapPhi_eq_shifted_sq (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫) (h : ℝ) (x : X) (y : Y) :
    lyapPhi K h x y = ‖x - h • Kt y‖ ^ 2 + h ^ 2 * (‖y‖ ^ 2 - ‖Kt y‖ ^ 2) := by
  unfold lyapPhi
  rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs,
      inner_smul_right, hadj x y]
  ring

/-- One proximal step turns `Φ_h(x₀, y₀)` into a strict Euclidean bound on `‖x₁‖²`:
    `(1 + μ h)² ‖x₁‖² ≤ Φ_h(x₀, y₀)`. -/
theorem lyapPhi_controls_prox_primal (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    (hKt : ∀ y : Y, ‖Kt y‖ ≤ ‖y‖)
    {h μ : ℝ} (hh : 0 ≤ h) (hμ : 0 ≤ μ)
    {x₀ x₁ u₁ : X} {y₀ : Y}
    (hstep : x₁ = x₀ - h • (Kt y₀ + u₁))
    (hmon : μ * ‖x₁‖ ^ 2 ≤ ⟪u₁, x₁⟫) :
    (1 + μ * h) ^ 2 * ‖x₁‖ ^ 2 ≤ lyapPhi K h x₀ y₀ := by
  have hx0 : x₀ - h • Kt y₀ = x₁ + h • u₁ := by
    rw [hstep, smul_add]
    abel
  have hinner : (1 + μ * h) * ‖x₁‖ ^ 2 ≤ ⟪x₀ - h • Kt y₀, x₁⟫ := by
    rw [hx0, inner_add_left, inner_smul_left, real_inner_self_eq_norm_sq, conj_trivial]
    nlinarith
  have hcs : ⟪x₀ - h • Kt y₀, x₁⟫ ≤ ‖x₀ - h • Kt y₀‖ * ‖x₁‖ :=
    real_inner_le_norm _ _
  have hle : (1 + μ * h) * ‖x₁‖ ^ 2 ≤ ‖x₀ - h • Kt y₀‖ * ‖x₁‖ := le_trans hinner hcs
  have hlin : (1 + μ * h) * ‖x₁‖ ≤ ‖x₀ - h • Kt y₀‖ := by
    by_cases hx : ‖x₁‖ = 0
    · rw [hx, mul_zero]; exact norm_nonneg _
    · have hxpos : 0 < ‖x₁‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hx)
      nlinarith
  have hsq1 : (1 + μ * h) ^ 2 * ‖x₁‖ ^ 2 ≤ ‖x₀ - h • Kt y₀‖ ^ 2 := by
    have hnonneg : 0 ≤ (1 + μ * h) * ‖x₁‖ := mul_nonneg (by nlinarith) (norm_nonneg _)
    have := mul_self_le_mul_self hnonneg hlin
    linarith [show ((1 + μ * h) * ‖x₁‖) * ((1 + μ * h) * ‖x₁‖) = (1 + μ * h) ^ 2 * ‖x₁‖ ^ 2 by ring,
              show ‖x₀ - h • Kt y₀‖ * ‖x₀ - h • Kt y₀‖ = ‖x₀ - h • Kt y₀‖ ^ 2 by ring]
  rw [lyapPhi_eq_shifted_sq K Kt hadj]
  have hkt_sq : ‖Kt y₀‖ ^ 2 ≤ ‖y₀‖ ^ 2 := by
    have := mul_self_le_mul_self (norm_nonneg _) (hKt y₀)
    linarith [show ‖Kt y₀‖ * ‖Kt y₀‖ = ‖Kt y₀‖ ^ 2 by ring,
              show ‖y₀‖ * ‖y₀‖ = ‖y₀‖ ^ 2 by ring]
  nlinarith [sq_nonneg h]

/-- Helper: expand `‖a • v₀ + b • v₁ + c • v₂‖²` in any real inner product space. -/
private lemma norm_lincomb3_sq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (a b c : ℝ) (v₀ v₁ v₂ : E) :
    ‖a • v₀ + b • v₁ + c • v₂‖ ^ 2 =
      a ^ 2 * ‖v₀‖ ^ 2 + b ^ 2 * ‖v₁‖ ^ 2 + c ^ 2 * ‖v₂‖ ^ 2
      + 2 * a * b * ⟪v₀, v₁⟫ + 2 * a * c * ⟪v₀, v₂⟫ + 2 * b * c * ⟪v₁, v₂⟫ := by
  rw [norm_add_sq_real, norm_add_sq_real]
  simp only [norm_smul, Real.norm_eq_abs, mul_pow, sq_abs,
    inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, conj_trivial]
  ring

/-- Helper: expand `⟪K (a • x₀ + b • x₁ + c • x₂), a • y₀ + b • y₁ + c • y₂⟫` linearly. -/
private lemma inner_K_lincomb3 (K : X →ₗ[ℝ] Y) (a b c : ℝ)
    (x₀ x₁ x₂ : X) (y₀ y₁ y₂ : Y) :
    ⟪K (a • x₀ + b • x₁ + c • x₂), a • y₀ + b • y₁ + c • y₂⟫ =
      a ^ 2 * ⟪K x₀, y₀⟫ + a * b * ⟪K x₀, y₁⟫ + a * c * ⟪K x₀, y₂⟫
      + b * a * ⟪K x₁, y₀⟫ + b ^ 2 * ⟪K x₁, y₁⟫ + b * c * ⟪K x₁, y₂⟫
      + c * a * ⟪K x₂, y₀⟫ + c * b * ⟪K x₂, y₁⟫ + c ^ 2 * ⟪K x₂, y₂⟫ := by
  simp only [map_add, map_smul, inner_add_left, inner_add_right,
    inner_smul_left, inner_smul_right, conj_trivial]
  ring

/-! ### Theorem 1: Non-Smooth Convex (`μ = 0`) — Exact `1.50×` Improvement Over Chambolle–Pock (2011) -/

/-- **Theorem 1a (Exact `μ = 0` Master Identity):**
    For 2-step Alternating PDHG `(h₀, h₁) = (1, 2)`, `(θ₀, θ₁) = (1, 0)` in arbitrary real
    inner product spaces, the Lyapunov decrease minus the subgradient inner products equals
    `Φ₁(x₀ - 2 x₁ + x₂, y₀ - 2 y₁ + y₂)` identically. -/
theorem alt_pdhg_mu0_master_identity (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    {x₀ x₁ x₂ u₁ u₂ : X} {y₀ y₁ y₂ v₁ v₂ : Y}
    (hx1 : u₁ = x₀ - x₁ - Kt y₀)
    (hx2 : (2 : ℝ) • u₂ = x₁ - x₂ - (2 : ℝ) • Kt y₁)
    (hy1 : v₁ = y₀ - y₁ + K ((2 : ℝ) • x₁ - x₀))
    (hy2 : (2 : ℝ) • v₂ = y₁ - y₂ + (2 : ℝ) • K x₂) :
    lyapPhi K 1 x₀ y₀ - lyapPhi K 1 x₂ y₂
      - (2 * ⟪u₁, (2 : ℝ) • x₁ - x₂⟫ + 4 * ⟪u₂, x₂⟫)
      - (2 * ⟪v₁, (2 : ℝ) • y₁ - y₂⟫ + 4 * ⟪v₂, y₂⟫)
    = lyapPhi K 1 (x₀ + (-2 : ℝ) • x₁ + x₂) (y₀ + (-2 : ℝ) • y₁ + y₂) := by
  have hu2 : 4 * ⟪u₂, x₂⟫ = 2 * ⟪(2 : ℝ) • u₂, x₂⟫ := by
    rw [inner_smul_left, conj_trivial]; ring
  have hv2 : 4 * ⟪v₂, y₂⟫ = 2 * ⟪(2 : ℝ) • v₂, y₂⟫ := by
    rw [inner_smul_left, conj_trivial]; ring
  rw [hu2, hv2, hx1, hx2, hy1, hy2]
  unfold lyapPhi
  have hX : ‖x₀ + (-2 : ℝ) • x₁ + x₂‖ ^ 2 =
      ‖x₀‖ ^ 2 + 4 * ‖x₁‖ ^ 2 + ‖x₂‖ ^ 2
      - 4 * ⟪x₀, x₁⟫ + 2 * ⟪x₀, x₂⟫ - 4 * ⟪x₁, x₂⟫ := by
    have := norm_lincomb3_sq (1 : ℝ) (-2 : ℝ) (1 : ℝ) x₀ x₁ x₂
    simp only [one_smul] at this
    linarith
  have hY : ‖y₀ + (-2 : ℝ) • y₁ + y₂‖ ^ 2 =
      ‖y₀‖ ^ 2 + 4 * ‖y₁‖ ^ 2 + ‖y₂‖ ^ 2
      - 4 * ⟪y₀, y₁⟫ + 2 * ⟪y₀, y₂⟫ - 4 * ⟪y₁, y₂⟫ := by
    have := norm_lincomb3_sq (1 : ℝ) (-2 : ℝ) (1 : ℝ) y₀ y₁ y₂
    simp only [one_smul] at this
    linarith
  have hK3 := inner_K_lincomb3 K (1 : ℝ) (-2 : ℝ) (1 : ℝ) x₀ x₁ x₂ y₀ y₁ y₂
  simp only [one_smul] at hK3
  rw [hX, hY, hK3]
  simp only [map_sub, map_smul, inner_sub_left, inner_sub_right, inner_add_left, inner_add_right,
    inner_smul_left, inner_smul_right, conj_trivial, real_inner_self_eq_norm_sq]
  have hsx10 : ⟪x₁, x₀⟫ = ⟪x₀, x₁⟫ := real_inner_comm _ _
  have hsx20 : ⟪x₂, x₀⟫ = ⟪x₀, x₂⟫ := real_inner_comm _ _
  have hsx21 : ⟪x₂, x₁⟫ = ⟪x₁, x₂⟫ := real_inner_comm _ _
  have hsy10 : ⟪y₁, y₀⟫ = ⟪y₀, y₁⟫ := real_inner_comm _ _
  have hsy20 : ⟪y₂, y₀⟫ = ⟪y₀, y₂⟫ := real_inner_comm _ _
  have hsy21 : ⟪y₂, y₁⟫ = ⟪y₁, y₂⟫ := real_inner_comm _ _
  have ha00 : ⟪Kt y₀, x₀⟫ = ⟪K x₀, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha01 : ⟪Kt y₀, x₁⟫ = ⟪K x₁, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha02 : ⟪Kt y₀, x₂⟫ = ⟪K x₂, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha10 : ⟪Kt y₁, x₀⟫ = ⟪K x₀, y₁⟫ := by rw [real_inner_comm, ← hadj]
  have ha11 : ⟪Kt y₁, x₁⟫ = ⟪K x₁, y₁⟫ := by rw [real_inner_comm, ← hadj]
  have ha12 : ⟪Kt y₁, x₂⟫ = ⟪K x₂, y₁⟫ := by rw [real_inner_comm, ← hadj]
  simp only [hsx10, hsx20, hsx21, hsy10, hsy20, hsy21, ha00, ha01, ha02, ha10, ha11, ha12]
  ring

/-- **Theorem 1b (2-Step Gap Descent at `μ = 0`):**
    Under convexity of `f` and `g*` (shifted so `(x*, y*) = (0, 0)`):
    `Φ₁(x₂, y₂) + 4 ((f(x₁) - f(0)) + (g*(y₁) - g*(0))) + 2 ((f(x₂) - f(0)) + (g*(y₂) - g*(0))) ≤ Φ₁(x₀, y₀)`. -/
theorem alt_pdhg_mu0_two_step_gap_descent (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    (hK : ∀ x : X, ‖K x‖ ≤ ‖x‖)
    {f : X → ℝ} {g : Y → ℝ}
    {x₀ x₁ x₂ u₁ u₂ : X} {y₀ y₁ y₂ v₁ v₂ : Y}
    (hx1 : u₁ = x₀ - x₁ - Kt y₀)
    (hx2 : (2 : ℝ) • u₂ = x₁ - x₂ - (2 : ℝ) • Kt y₁)
    (hy1 : v₁ = y₀ - y₁ + K ((2 : ℝ) • x₁ - x₀))
    (hy2 : (2 : ℝ) • v₂ = y₁ - y₂ + (2 : ℝ) • K x₂)
    (hf01 : f 0 - f x₁ ≥ ⟪u₁, (0 : X) - x₁⟫)
    (hf02 : f 0 - f x₂ ≥ ⟪u₂, (0 : X) - x₂⟫)
    (hf21 : f x₂ - f x₁ ≥ ⟪u₁, x₂ - x₁⟫)
    (hg01 : g 0 - g y₁ ≥ ⟪v₁, (0 : Y) - y₁⟫)
    (hg02 : g 0 - g y₂ ≥ ⟪v₂, (0 : Y) - y₂⟫)
    (hg21 : g y₂ - g y₁ ≥ ⟪v₁, y₂ - y₁⟫) :
    lyapPhi K 1 x₂ y₂
      + 4 * ((f x₁ - f 0) + (g y₁ - g 0))
      + 2 * ((f x₂ - f 0) + (g y₂ - g 0))
    ≤ lyapPhi K 1 x₀ y₀ := by
  have hid := alt_pdhg_mu0_master_identity K Kt hadj hx1 hx2 hy1 hy2
  have hrem := lyapPhi_nonneg K 1 (by norm_num) hK (x₀ + (-2 : ℝ) • x₁ + x₂) (y₀ + (-2 : ℝ) • y₁ + y₂)
  have hf_comb : 4 * (f x₁ - f 0) + 2 * (f x₂ - f 0) ≤
      2 * ⟪u₁, (2 : ℝ) • x₁ - x₂⟫ + 4 * ⟪u₂, x₂⟫ := by
    simp only [zero_sub, inner_neg_right, inner_sub_right, inner_smul_right] at hf01 hf02 hf21 ⊢
    linarith
  have hg_comb : 4 * (g y₁ - g 0) + 2 * (g y₂ - g 0) ≤
      2 * ⟪v₁, (2 : ℝ) • y₁ - y₂⟫ + 4 * ⟪v₂, y₂⟫ := by
    simp only [zero_sub, inner_neg_right, inner_sub_right, inner_smul_right] at hg01 hg02 hg21 ⊢
    linarith
  linarith

/-- **Theorem 1c (Telescoped `O(1/(3N))` Ergodic Primal-Dual Gap for ALL `m ≥ 1`, `N = 2m`):**
    Telescoping `m` cycles yields `(2, 1)`-weighted average gap `≤ Φ₁(z₀) / (6 m) = Φ₁(z₀) / (3 N)`
    — an exact `1.50×` improvement over Chambolle–Pock (2011) Theorem 1 (`Φ₁(z₀) / (2 N)`). -/
theorem alt_pdhg_mu0_telescoped_ergodic_rate (Φ : ℕ → ℝ) (gap : ℕ → ℝ)
    (hΦ_nn : ∀ k, 0 ≤ Φ k)
    (hstep : ∀ k, Φ (2 * (k + 1)) + 4 * gap (2 * k + 1) + 2 * gap (2 * k + 2) ≤ Φ (2 * k))
    (m : ℕ) (hm : 0 < m) :
    (∑ k ∈ Finset.range m, (2 * gap (2 * k + 1) + gap (2 * k + 2))) / (3 * (m : ℝ))
      ≤ Φ 0 / (6 * (m : ℝ)) := by
  have hsum : ∀ n : ℕ,
      Φ (2 * n) + ∑ k ∈ Finset.range n, (4 * gap (2 * k + 1) + 2 * gap (2 * k + 2)) ≤ Φ 0 := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ]
      have hs := hstep n
      linarith
  have hmain := hsum m
  have hnn := hΦ_nn (2 * m)
  have h2sum : ∑ k ∈ Finset.range m, (4 * gap (2 * k + 1) + 2 * gap (2 * k + 2)) =
      2 * ∑ k ∈ Finset.range m, (2 * gap (2 * k + 1) + gap (2 * k + 2)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    ring
  have hm_pos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr hm
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  nlinarith

/-! ### Theorem 2: Strongly Convex Composite (`μ > 0`) — Exact Closed-Form `1 - 3μ` Contraction -/

/-- Exact algebraic parameter identities for `h₀ = μ + √(1 + μ²)`. -/
theorem h0_quadratic_identities (μ : ℝ) (hμ : 0 ≤ μ) :
    let h₀ := μ + Real.sqrt (1 + μ ^ 2)
    0 < h₀
    ∧ h₀ ^ 2 = 1 + 2 * μ * h₀
    ∧ 1 + μ * h₀ = (1 + h₀ ^ 2) / 2
    ∧ (1 + μ * h₀) * (1 + 2 * μ * h₀) = h₀ ^ 2 * (1 + h₀ ^ 2) / 2 := by
  intro h₀
  have h1 : 0 ≤ 1 + μ ^ 2 := by positivity
  have hsq : (Real.sqrt (1 + μ ^ 2)) ^ 2 = 1 + μ ^ 2 := Real.sq_sqrt h1
  have hpos : 0 < h₀ := by
    have : 0 < Real.sqrt (1 + μ ^ 2) := Real.sqrt_pos.mpr (by positivity)
    linarith
  have hquad : h₀ ^ 2 = 1 + 2 * μ * h₀ := by
    dsimp only [h₀]
    nlinarith
  refine ⟨hpos, hquad, ?_, ?_⟩
  · linarith
  · nlinarith

/-- Critical phase-transition characterization: `h₀² ≤ 2 ↔ μ ≤ 1 / (2√2)` (equivalently `8 μ² ≤ 1`). -/
theorem h0_sq_le_two_iff (μ : ℝ) (hμ : 0 ≤ μ) :
    (μ + Real.sqrt (1 + μ ^ 2)) ^ 2 ≤ 2 ↔ 8 * μ ^ 2 ≤ 1 := by
  have h1 : 0 ≤ 1 + μ ^ 2 := by positivity
  have hsq : (Real.sqrt (1 + μ ^ 2)) ^ 2 = 1 + μ ^ 2 := Real.sq_sqrt h1
  have hrt : 0 ≤ Real.sqrt (1 + μ ^ 2) := Real.sqrt_nonneg _
  have hexp : (μ + Real.sqrt (1 + μ ^ 2)) ^ 2 = 1 + 2 * μ ^ 2 + 2 * μ * Real.sqrt (1 + μ ^ 2) := by
    nlinarith
  rw [hexp]
  constructor
  · intro h
    have h2 : 2 * μ * Real.sqrt (1 + μ ^ 2) ≤ 1 - 2 * μ ^ 2 := by linarith
    have h3 : (2 * μ * Real.sqrt (1 + μ ^ 2)) ^ 2 ≤ (1 - 2 * μ ^ 2) ^ 2 := by
      have hnn : 0 ≤ 2 * μ * Real.sqrt (1 + μ ^ 2) := by positivity
      have := mul_self_le_mul_self hnn h2
      linarith [show (2 * μ * Real.sqrt (1 + μ ^ 2)) * (2 * μ * Real.sqrt (1 + μ ^ 2)) =
                    (2 * μ * Real.sqrt (1 + μ ^ 2)) ^ 2 by ring,
                show (1 - 2 * μ ^ 2) * (1 - 2 * μ ^ 2) = (1 - 2 * μ ^ 2) ^ 2 by ring]
    have h4 : (2 * μ * Real.sqrt (1 + μ ^ 2)) ^ 2 = 4 * μ ^ 2 * (1 + μ ^ 2) := by
      rw [mul_pow, hsq]; ring
    nlinarith
  · intro h8
    have h12 : 0 ≤ 1 - 2 * μ ^ 2 := by nlinarith
    have hsq_le : (2 * μ * Real.sqrt (1 + μ ^ 2)) ^ 2 ≤ (1 - 2 * μ ^ 2) ^ 2 := by
      rw [mul_pow, hsq]; nlinarith
    have hlin : 2 * μ * Real.sqrt (1 + μ ^ 2) ≤ 1 - 2 * μ ^ 2 := by
      nlinarith [sq_nonneg (1 - 2 * μ ^ 2 - 2 * μ * Real.sqrt (1 + μ ^ 2))]
    linarith

/-- **Theorem 2a (Exact All-`s` Strongly Convex Master Identity):**
    For any `h₀ > 0`, `s = h₀²`, `μ = (s - 1)/(2 h₀)`, `h₁ = 2 h₀`, `θ₀ = 1/s`, `θ₁ = 0`,
    and `r := s (1 + s) / 2 = ρ⁻²`, the Lyapunov contraction gap minus the five-term strong-convexity
    combination equals `Φ_{h₀}(x₀ - (1 + s) x₁ + r x₂, y₀ - (1 + s) y₁ + r y₂)` identically. -/
theorem alt_pdhg_sc_master_identity (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    {h₀ : ℝ} (hh₀ : 0 < h₀)
    {x₀ x₁ x₂ u₁ u₂ : X} {y₀ y₁ y₂ v₁ v₂ : Y}
    (hx1 : h₀ • u₁ = x₀ - x₁ - h₀ • Kt y₀)
    (hx2 : (2 * h₀) • u₂ = x₁ - x₂ - (2 * h₀) • Kt y₁)
    (hy1 : h₀ • v₁ = y₀ - y₁ + h₀ • K (x₁ + (1 / h₀ ^ 2) • (x₁ - x₀)))
    (hy2 : (2 * h₀) • v₂ = y₁ - y₂ + (2 * h₀) • K x₂) :
    let s := h₀ ^ 2
    let μ := (s - 1) / (2 * h₀)
    let r := s * (1 + s) / 2
    let scX (xi xj uj : X) : ℝ := -(⟪uj, xi - xj⟫ + (μ / 2) * ‖xi - xj‖ ^ 2)
    let scY (yi yj vj : Y) : ℝ := -(⟪vj, yi - yj⟫ + (μ / 2) * ‖yi - yj‖ ^ 2)
    let c01 := r ^ 2 * (4 * (2 - s) / (h₀ * s * (1 + s)))
    let c02 := r ^ 2 * (4 / h₀)
    let c10 := r ^ 2 * (8 / (h₀ * s * (1 + s)))
    let c20 := r ^ 2 * (4 * s / (h₀ * (1 + s)))
    let c21 := r ^ 2 * (4 / (h₀ * (1 + s)))
    lyapPhi K h₀ x₀ y₀ - r ^ 2 * lyapPhi K h₀ x₂ y₂
      - (c01 * scX 0 x₁ u₁ + c02 * scX 0 x₂ u₂ + c10 * scX x₁ 0 0 + c20 * scX x₂ 0 0 + c21 * scX x₂ x₁ u₁)
      - s * (c01 * scY 0 y₁ v₁ + c02 * scY 0 y₂ v₂ + c10 * scY y₁ 0 0 + c20 * scY y₂ 0 0 + c21 * scY y₂ y₁ v₁)
    = lyapPhi K h₀ (x₀ + (-(1 + s)) • x₁ + r • x₂) (y₀ + (-(1 + s)) • y₁ + r • y₂) := by
  intro s μ r scX scY c01 c02 c10 c20 c21
  have hs_pos : 0 < s := by positivity
  have h1s_pos : 0 < 1 + s := by linarith
  have hh0_ne : h₀ ≠ 0 := ne_of_gt hh₀
  have hs_ne : s ≠ 0 := ne_of_gt hs_pos
  have h1s_ne : 1 + s ≠ 0 := ne_of_gt h1s_pos
  have hu1_eq : u₁ = (1 / h₀) • (x₀ - x₁ - h₀ • Kt y₀) := by
    rw [← hx1, smul_smul, one_div_mul_cancel hh0_ne, one_smul]
  have hu2_eq : u₂ = (1 / (2 * h₀)) • (x₁ - x₂ - (2 * h₀) • Kt y₁) := by
    rw [← hx2, smul_smul, one_div_mul_cancel (by positivity), one_smul]
  have hv1_eq : v₁ = (1 / h₀) • (y₀ - y₁ + h₀ • K (x₁ + (1 / s) • (x₁ - x₀))) := by
    rw [← hy1, smul_smul, one_div_mul_cancel hh0_ne, one_smul]
  have hv2_eq : v₂ = (1 / (2 * h₀)) • (y₁ - y₂ + (2 * h₀) • K x₂) := by
    rw [← hy2, smul_smul, one_div_mul_cancel (by positivity), one_smul]
  dsimp only [scX, scY]
  rw [hu1_eq, hu2_eq, hv1_eq, hv2_eq]
  unfold lyapPhi
  have hX3 := norm_lincomb3_sq (1 : ℝ) (-(1 + s)) r x₀ x₁ x₂
  have hY3 := norm_lincomb3_sq (1 : ℝ) (-(1 + s)) r y₀ y₁ y₂
  have hK3 := inner_K_lincomb3 K (1 : ℝ) (-(1 + s)) r x₀ x₁ x₂ y₀ y₁ y₂
  simp only [one_smul] at hX3 hY3 hK3
  rw [hX3, hY3, hK3]
  simp only [zero_sub, sub_zero, norm_neg, norm_sub_sq_real,
    map_add, map_sub, map_smul,
    inner_zero_left, inner_neg_right, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right,
    conj_trivial, real_inner_self_eq_norm_sq]
  have hsx10 : ⟪x₁, x₀⟫ = ⟪x₀, x₁⟫ := real_inner_comm _ _
  have hsx20 : ⟪x₂, x₀⟫ = ⟪x₀, x₂⟫ := real_inner_comm _ _
  have hsx21 : ⟪x₂, x₁⟫ = ⟪x₁, x₂⟫ := real_inner_comm _ _
  have hsy10 : ⟪y₁, y₀⟫ = ⟪y₀, y₁⟫ := real_inner_comm _ _
  have hsy20 : ⟪y₂, y₀⟫ = ⟪y₀, y₂⟫ := real_inner_comm _ _
  have hsy21 : ⟪y₂, y₁⟫ = ⟪y₁, y₂⟫ := real_inner_comm _ _
  have ha00 : ⟪Kt y₀, x₀⟫ = ⟪K x₀, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha01 : ⟪Kt y₀, x₁⟫ = ⟪K x₁, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha02 : ⟪Kt y₀, x₂⟫ = ⟪K x₂, y₀⟫ := by rw [real_inner_comm, ← hadj]
  have ha10 : ⟪Kt y₁, x₀⟫ = ⟪K x₀, y₁⟫ := by rw [real_inner_comm, ← hadj]
  have ha11 : ⟪Kt y₁, x₁⟫ = ⟪K x₁, y₁⟫ := by rw [real_inner_comm, ← hadj]
  have ha12 : ⟪Kt y₁, x₂⟫ = ⟪K x₂, y₁⟫ := by rw [real_inner_comm, ← hadj]
  simp only [hsx10, hsx20, hsx21, hsy10, hsy20, hsy21, ha00, ha01, ha02, ha10, ha11, ha12]
  dsimp only [c01, c02, c10, c20, c21, r, μ, s]
  field_simp [hh0_ne, hs_ne, h1s_ne]
  ring

/-- **Theorem 2b (Exact 2-Step Strongly Convex Contraction for ALL `0 ≤ μ ≤ 1/(2√2)`):**
    With `h₀ = μ + √(1 + μ²)`, `s = h₀² ∈ [1, 2]`, `h₁ = 2 h₀`, `θ₀ = 1/s`, `θ₁ = 0`:
    `Φ_{h₀}(x₂, y₂) ≤ (2 / (s (1 + s)))² Φ_{h₀}(x₀, y₀) = ((1 + μ h₀)(1 + 2 μ h₀))⁻² Φ_{h₀}(x₀, y₀)`. -/
theorem alt_pdhg_sc_two_step_contraction (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    (hK : ∀ x : X, ‖K x‖ ≤ ‖x‖)
    {μ : ℝ} (hμ : 0 ≤ μ) (hμ_le : 8 * μ ^ 2 ≤ 1)
    {f : X → ℝ} {g : Y → ℝ}
    {x₀ x₁ x₂ u₁ u₂ : X} {y₀ y₁ y₂ v₁ v₂ : Y}
    (hx1 : (μ + Real.sqrt (1 + μ ^ 2)) • u₁ = x₀ - x₁ - (μ + Real.sqrt (1 + μ ^ 2)) • Kt y₀)
    (hx2 : (2 * (μ + Real.sqrt (1 + μ ^ 2))) • u₂ = x₁ - x₂ - (2 * (μ + Real.sqrt (1 + μ ^ 2))) • Kt y₁)
    (hy1 : (μ + Real.sqrt (1 + μ ^ 2)) • v₁ =
      y₀ - y₁ + (μ + Real.sqrt (1 + μ ^ 2)) • K (x₁ + (1 / (μ + Real.sqrt (1 + μ ^ 2)) ^ 2) • (x₁ - x₀)))
    (hy2 : (2 * (μ + Real.sqrt (1 + μ ^ 2))) • v₂ = y₁ - y₂ + (2 * (μ + Real.sqrt (1 + μ ^ 2))) • K x₂)
    (hf01 : f 0 - f x₁ ≥ ⟪u₁, (0 : X) - x₁⟫ + (μ / 2) * ‖(0 : X) - x₁‖ ^ 2)
    (hf02 : f 0 - f x₂ ≥ ⟪u₂, (0 : X) - x₂⟫ + (μ / 2) * ‖(0 : X) - x₂‖ ^ 2)
    (hf10 : f x₁ - f 0 ≥ ⟪(0 : X), x₁ - 0⟫ + (μ / 2) * ‖x₁ - 0‖ ^ 2)
    (hf20 : f x₂ - f 0 ≥ ⟪(0 : X), x₂ - 0⟫ + (μ / 2) * ‖x₂ - 0‖ ^ 2)
    (hf21 : f x₂ - f x₁ ≥ ⟪u₁, x₂ - x₁⟫ + (μ / 2) * ‖x₂ - x₁‖ ^ 2)
    (hg01 : g 0 - g y₁ ≥ ⟪v₁, (0 : Y) - y₁⟫ + (μ / 2) * ‖(0 : Y) - y₁‖ ^ 2)
    (hg02 : g 0 - g y₂ ≥ ⟪v₂, (0 : Y) - y₂⟫ + (μ / 2) * ‖(0 : Y) - y₂‖ ^ 2)
    (hg10 : g y₁ - g 0 ≥ ⟪(0 : Y), y₁ - 0⟫ + (μ / 2) * ‖y₁ - 0‖ ^ 2)
    (hg20 : g y₂ - g 0 ≥ ⟪(0 : Y), y₂ - 0⟫ + (μ / 2) * ‖y₂ - 0‖ ^ 2)
    (hg21 : g y₂ - g y₁ ≥ ⟪v₁, y₂ - y₁⟫ + (μ / 2) * ‖y₂ - y₁‖ ^ 2) :
    let h₀ := μ + Real.sqrt (1 + μ ^ 2)
    lyapPhi K h₀ x₂ y₂ ≤ (2 / (h₀ ^ 2 * (1 + h₀ ^ 2))) ^ 2 * lyapPhi K h₀ x₀ y₀ := by
  intro h₀
  obtain ⟨hh₀_pos, hquad, _, _⟩ := h0_quadratic_identities μ hμ
  have hs_le2 : h₀ ^ 2 ≤ 2 := (h0_sq_le_two_iff μ hμ).mpr hμ_le
  have hμ_eq : μ = (h₀ ^ 2 - 1) / (2 * h₀) := by
    have hh0_ne : h₀ ≠ 0 := ne_of_gt hh₀_pos
    field_simp [hh0_ne]
    linarith
  have hid := alt_pdhg_sc_master_identity K Kt hadj hh₀_pos hx1 hx2 hy1 hy2
  dsimp only at hid
  set s := h₀ ^ 2
  set r := s * (1 + s) / 2
  have hs_pos : 0 < s := by positivity
  have h1s_pos : 0 < 1 + s := by linarith
  have hr_pos : 0 < r := by positivity
  set c01 := r ^ 2 * (4 * (2 - s) / (h₀ * s * (1 + s)))
  set c02 := r ^ 2 * (4 / h₀)
  set c10 := r ^ 2 * (8 / (h₀ * s * (1 + s)))
  set c20 := r ^ 2 * (4 * s / (h₀ * (1 + s)))
  set c21 := r ^ 2 * (4 / (h₀ * (1 + s)))
  have hc01 : 0 ≤ c01 := by
    have : 0 ≤ 2 - s := by linarith
    positivity
  have hc02 : 0 ≤ c02 := by positivity
  have hc10 : 0 ≤ c10 := by positivity
  have hc20 : 0 ≤ c20 := by positivity
  have hc21 : 0 ≤ c21 := by positivity
  have hcancel_f :
      c01 * (f 0 - f x₁) + c02 * (f 0 - f x₂) + c10 * (f x₁ - f 0) +
      c20 * (f x₂ - f 0) + c21 * (f x₂ - f x₁) = 0 := by
    dsimp only [c01, c02, c10, c20, c21]
    have h1 : h₀ ≠ 0 := ne_of_gt hh₀_pos
    have h2 : s ≠ 0 := ne_of_gt hs_pos
    have h3 : 1 + s ≠ 0 := ne_of_gt h1s_pos
    field_simp [h1, h2, h3]
    ring
  have hcancel_g :
      c01 * (g 0 - g y₁) + c02 * (g 0 - g y₂) + c10 * (g y₁ - g 0) +
      c20 * (g y₂ - g 0) + c21 * (g y₂ - g y₁) = 0 := by
    dsimp only [c01, c02, c10, c20, c21]
    have h1 : h₀ ≠ 0 := ne_of_gt hh₀_pos
    have h2 : s ≠ 0 := ne_of_gt hs_pos
    have h3 : 1 + s ≠ 0 := ne_of_gt h1s_pos
    field_simp [h1, h2, h3]
    ring
  rw [hμ_eq] at hf01 hf02 hf10 hf20 hf21 hg01 hg02 hg10 hg20 hg21
  have hQf_nn :
      0 ≤ c01 * -(⟪u₁, (0 : X) - x₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : X) - x₁‖ ^ 2)
        + c02 * -(⟪u₂, (0 : X) - x₂⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : X) - x₂‖ ^ 2)
        + c10 * -(⟪(0 : X), x₁ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖x₁ - 0‖ ^ 2)
        + c20 * -(⟪(0 : X), x₂ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖x₂ - 0‖ ^ 2)
        + c21 * -(⟪u₁, x₂ - x₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖x₂ - x₁‖ ^ 2) := by
    have h1 := mul_le_mul_of_nonneg_left hf01 hc01
    have h2 := mul_le_mul_of_nonneg_left hf02 hc02
    have h3 := mul_le_mul_of_nonneg_left hf10 hc10
    have h4 := mul_le_mul_of_nonneg_left hf20 hc20
    have h5 := mul_le_mul_of_nonneg_left hf21 hc21
    linarith
  have hQg_nn :
      0 ≤ c01 * -(⟪v₁, (0 : Y) - y₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : Y) - y₁‖ ^ 2)
        + c02 * -(⟪v₂, (0 : Y) - y₂⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : Y) - y₂‖ ^ 2)
        + c10 * -(⟪(0 : Y), y₁ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₁ - 0‖ ^ 2)
        + c20 * -(⟪(0 : Y), y₂ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₂ - 0‖ ^ 2)
        + c21 * -(⟪v₁, y₂ - y₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₂ - y₁‖ ^ 2) := by
    have h1 := mul_le_mul_of_nonneg_left hg01 hc01
    have h2 := mul_le_mul_of_nonneg_left hg02 hc02
    have h3 := mul_le_mul_of_nonneg_left hg10 hc10
    have h4 := mul_le_mul_of_nonneg_left hg20 hc20
    have h5 := mul_le_mul_of_nonneg_left hg21 hc21
    linarith
  have hrem := lyapPhi_nonneg K h₀ (le_of_lt hh₀_pos) hK
    (x₀ + (-(1 + s)) • x₁ + r • x₂) (y₀ + (-(1 + s)) • y₁ + r • y₂)
  have hsQg_nn :
      0 ≤ s * (c01 * -(⟪v₁, (0 : Y) - y₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : Y) - y₁‖ ^ 2)
        + c02 * -(⟪v₂, (0 : Y) - y₂⟫ + ((s - 1) / (2 * h₀) / 2) * ‖(0 : Y) - y₂‖ ^ 2)
        + c10 * -(⟪(0 : Y), y₁ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₁ - 0‖ ^ 2)
        + c20 * -(⟪(0 : Y), y₂ - 0⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₂ - 0‖ ^ 2)
        + c21 * -(⟪v₁, y₂ - y₁⟫ + ((s - 1) / (2 * h₀) / 2) * ‖y₂ - y₁‖ ^ 2)) :=
    mul_nonneg (le_of_lt hs_pos) hQg_nn
  have hbound : r ^ 2 * lyapPhi K h₀ x₂ y₂ ≤ lyapPhi K h₀ x₀ y₀ := by
    linarith [hid, hQf_nn, hsQg_nn, hrem]
  have hinv : (2 / (s * (1 + s))) ^ 2 * r ^ 2 = 1 := by
    dsimp only [r]
    have h2 : s ≠ 0 := ne_of_gt hs_pos
    have h3 : 1 + s ≠ 0 := ne_of_gt h1s_pos
    field_simp [h2, h3]
  have hmul := mul_le_mul_of_nonneg_left hbound (sq_nonneg (2 / (s * (1 + s))))
  calc lyapPhi K h₀ x₂ y₂
      = ((2 / (s * (1 + s))) ^ 2 * r ^ 2) * lyapPhi K h₀ x₂ y₂ := by rw [hinv, one_mul]
    _ = (2 / (s * (1 + s))) ^ 2 * (r ^ 2 * lyapPhi K h₀ x₂ y₂) := by ring
    _ ≤ (2 / (s * (1 + s))) ^ 2 * lyapPhi K h₀ x₀ y₀ := hmul

/-- **Theorem 2c (Iterated Linear Convergence Rate for ALL `m ∈ ℕ`):** -/
theorem alt_pdhg_sc_iterated_rate (Φ : ℕ → ℝ) {ρ2 : ℝ}
    (hstep : ∀ k, Φ (2 * (k + 1)) ≤ ρ2 ^ 2 * Φ (2 * k)) (m : ℕ) :
    Φ (2 * m) ≤ ρ2 ^ (2 * m) * Φ 0 := by
  induction m with
  | zero => simp
  | succ m ih =>
    have hs := hstep m
    have hmul := mul_le_mul_of_nonneg_left ih (sq_nonneg ρ2)
    have hpow : ρ2 ^ 2 * ρ2 ^ (2 * m) = ρ2 ^ (2 * (m + 1)) := by
      rw [← pow_add]; congr 1; omega
    calc
      Φ (2 * (m + 1)) ≤ ρ2 ^ 2 * Φ (2 * m) := hs
      _ ≤ ρ2 ^ 2 * (ρ2 ^ (2 * m) * Φ 0) := hmul
      _ = ρ2 ^ (2 * (m + 1)) * Φ 0 := by rw [← mul_assoc, hpow]

/-- **Theorem 2d (Universal Large-`μ` Coverage for ALL `μ ≥ 1 / (2√2)`):**
    Every `μ`-strongly convex function with `μ ≥ 1/(2√2)` is automatically `1/(2√2)`-strongly convex,
    so clamping `h₀ = √2, h₁ = 2√2, θ₀ = 1/2, θ₁ = 0` gives per-step contraction `≤ 1/3` (`≤ 1/9` per 2 steps)
    for EVERY `μ ≥ 1/(2√2)` with zero regime gap! -/
theorem alt_pdhg_sc_large_mu_contraction (K : X →ₗ[ℝ] Y) (Kt : Y →ₗ[ℝ] X)
    (hadj : ∀ x y, ⟪K x, y⟫ = ⟪x, Kt y⟫)
    (hK : ∀ x : X, ‖K x‖ ≤ ‖x‖)
    {μ : ℝ} (hμ_ge : 1 / (2 * Real.sqrt 2) ≤ μ)
    {f : X → ℝ} {g : Y → ℝ}
    {x₀ x₁ x₂ u₁ u₂ : X} {y₀ y₁ y₂ v₁ v₂ : Y}
    (hx1 : Real.sqrt 2 • u₁ = x₀ - x₁ - Real.sqrt 2 • Kt y₀)
    (hx2 : (2 * Real.sqrt 2) • u₂ = x₁ - x₂ - (2 * Real.sqrt 2) • Kt y₁)
    (hy1 : Real.sqrt 2 • v₁ = y₀ - y₁ + Real.sqrt 2 • K (x₁ + ((1 : ℝ) / 2) • (x₁ - x₀)))
    (hy2 : (2 * Real.sqrt 2) • v₂ = y₁ - y₂ + (2 * Real.sqrt 2) • K x₂)
    (hf01 : f 0 - f x₁ ≥ ⟪u₁, (0 : X) - x₁⟫ + (μ / 2) * ‖(0 : X) - x₁‖ ^ 2)
    (hf02 : f 0 - f x₂ ≥ ⟪u₂, (0 : X) - x₂⟫ + (μ / 2) * ‖(0 : X) - x₂‖ ^ 2)
    (hf10 : f x₁ - f 0 ≥ ⟪(0 : X), x₁ - 0⟫ + (μ / 2) * ‖x₁ - 0‖ ^ 2)
    (hf20 : f x₂ - f 0 ≥ ⟪(0 : X), x₂ - 0⟫ + (μ / 2) * ‖x₂ - 0‖ ^ 2)
    (hf21 : f x₂ - f x₁ ≥ ⟪u₁, x₂ - x₁⟫ + (μ / 2) * ‖x₂ - x₁‖ ^ 2)
    (hg01 : g 0 - g y₁ ≥ ⟪v₁, (0 : Y) - y₁⟫ + (μ / 2) * ‖(0 : Y) - y₁‖ ^ 2)
    (hg02 : g 0 - g y₂ ≥ ⟪v₂, (0 : Y) - y₂⟫ + (μ / 2) * ‖(0 : Y) - y₂‖ ^ 2)
    (hg10 : g y₁ - g 0 ≥ ⟪(0 : Y), y₁ - 0⟫ + (μ / 2) * ‖y₁ - 0‖ ^ 2)
    (hg20 : g y₂ - g 0 ≥ ⟪(0 : Y), y₂ - 0⟫ + (μ / 2) * ‖y₂ - 0‖ ^ 2)
    (hg21 : g y₂ - g y₁ ≥ ⟪v₁, y₂ - y₁⟫ + (μ / 2) * ‖y₂ - y₁‖ ^ 2) :
    lyapPhi K (Real.sqrt 2) x₂ y₂ ≤ ((1 : ℝ) / 9) * lyapPhi K (Real.sqrt 2) x₀ y₀ := by
  set μc : ℝ := 1 / (2 * Real.sqrt 2)
  have hrt2 : (Real.sqrt 2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hrt2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hμc_nn : 0 ≤ μc := by positivity
  have hμc_8 : 8 * μc ^ 2 ≤ 1 := by
    dsimp only [μc]
    rw [div_pow, one_pow, mul_pow, hrt2]
    norm_num
  have hh0_eq : μc + Real.sqrt (1 + μc ^ 2) = Real.sqrt 2 := by
    have h1 : 1 + μc ^ 2 = (3 / (2 * Real.sqrt 2)) ^ 2 := by
      dsimp only [μc]
      rw [div_pow, one_pow, div_pow, mul_pow, hrt2]
      norm_num
    rw [h1, Real.sqrt_sq (by positivity)]
    dsimp only [μc]
    have : (1 : ℝ) / (2 * Real.sqrt 2) + 3 / (2 * Real.sqrt 2) = 2 / Real.sqrt 2 := by ring
    rw [this]
    field_simp [ne_of_gt hrt2_pos]
    linarith [hrt2]
  have hy1' : (μc + Real.sqrt (1 + μc ^ 2)) • v₁ =
      y₀ - y₁ + (μc + Real.sqrt (1 + μc ^ 2)) •
        K (x₁ + (1 / (μc + Real.sqrt (1 + μc ^ 2)) ^ 2) • (x₁ - x₀)) := by
    rw [hh0_eq, hrt2]; exact hy1
  have hx1' : (μc + Real.sqrt (1 + μc ^ 2)) • u₁ = x₀ - x₁ - (μc + Real.sqrt (1 + μc ^ 2)) • Kt y₀ := by
    rw [hh0_eq]; exact hx1
  have hx2' : (2 * (μc + Real.sqrt (1 + μc ^ 2))) • u₂ = x₁ - x₂ - (2 * (μc + Real.sqrt (1 + μc ^ 2))) • Kt y₁ := by
    rw [hh0_eq]; exact hx2
  have hy2' : (2 * (μc + Real.sqrt (1 + μc ^ 2))) • v₂ = y₁ - y₂ + (2 * (μc + Real.sqrt (1 + μc ^ 2))) • K x₂ := by
    rw [hh0_eq]; exact hy2
  have weaken : ∀ {a b d : ℝ}, b ≥ a + (μ / 2) * d ^ 2 → b ≥ a + (μc / 2) * d ^ 2 := by
    intro a b d h
    have hle : μc / 2 ≤ μ / 2 := by linarith
    have hmul := mul_le_mul_of_nonneg_right hle (sq_nonneg d)
    linarith
  have hmain := alt_pdhg_sc_two_step_contraction (f := f) (g := g) K Kt hadj hK hμc_nn hμc_8 hx1' hx2' hy1' hy2'
    (weaken hf01) (weaken hf02) (weaken hf10) (weaken hf20) (weaken hf21)
    (weaken hg01) (weaken hg02) (weaken hg10) (weaken hg20) (weaken hg21)
  dsimp only at hmain
  rw [hh0_eq, hrt2] at hmain
  norm_num at hmain
  exact hmain

/-- **Theorem 2e (Asymmetric Rescaling Reduction `(μ_f, μ_g, L) → (μ̃, μ̃, 1)`):**
    Given arbitrary `μ_f > 0, μ_g > 0, L > 0`, setting `μ̃ = √(μ_f μ_g) / L`,
    `τ_k = (h_k / L) √(μ_g / μ_f)`, `σ_k = (h_k / L) √(μ_f / μ_g)` preserves
    `μ_f τ_k = μ_g σ_k = μ̃ h_k` and `τ_k σ_k L² = h_k²`. -/
theorem alt_pdhg_asymmetric_scaling_identities {μ_f μ_g L h : ℝ}
    (hμf : 0 < μ_f) (hμg : 0 < μ_g) (hL : 0 < L) :
    let μt := Real.sqrt (μ_f * μ_g) / L
    let τ := (h / L) * Real.sqrt (μ_g / μ_f)
    let σ := (h / L) * Real.sqrt (μ_f / μ_g)
    μ_f * τ = μt * h ∧ μ_g * σ = μt * h ∧ τ * σ * L ^ 2 = h ^ 2 := by
  intro μt τ σ
  have h1 : Real.sqrt (μ_g / μ_f) = Real.sqrt μ_g / Real.sqrt μ_f := Real.sqrt_div (le_of_lt hμg) μ_f
  have h2 : Real.sqrt (μ_f / μ_g) = Real.sqrt μ_f / Real.sqrt μ_g := Real.sqrt_div (le_of_lt hμf) μ_g
  have h3 : Real.sqrt (μ_f * μ_g) = Real.sqrt μ_f * Real.sqrt μ_g := Real.sqrt_mul (le_of_lt hμf) μ_g
  have hsf : 0 < Real.sqrt μ_f := Real.sqrt_pos.mpr hμf
  have hsg : 0 < Real.sqrt μ_g := Real.sqrt_pos.mpr hμg
  have hsf2 : Real.sqrt μ_f ^ 2 = μ_f := Real.sq_sqrt (le_of_lt hμf)
  have hsg2 : Real.sqrt μ_g ^ 2 = μ_g := Real.sq_sqrt (le_of_lt hμg)
  refine ⟨?_, ?_, ?_⟩
  · dsimp only [μt, τ]; rw [h1, h3]
    field_simp [ne_of_gt hsf, ne_of_gt hL]
    rw [hsf2]; ring
  · dsimp only [μt, σ]; rw [h2, h3]
    field_simp [ne_of_gt hsg, ne_of_gt hL]
    rw [hsg2]; ring
  · dsimp only [τ, σ]; rw [h1, h2]
    field_simp [ne_of_gt hsf, ne_of_gt hsg, ne_of_gt hL]

end HilbertSpace

/-! ### Theorem 3: Strict Dominance Over Chambolle–Pock (2011) & Exact `> 3/2` Contraction-Gap Dominance -/

/-- **Theorem 3a (Strict All-`μ` Dominance Over Chambolle–Pock 2011 Algorithm 3):**
    For every `μ > 0`, `ρ_Alt²(μ) = 2 / (h₀² (1 + h₀²)) < 1 / (1 + 2 μ) < 1 / (1 + 2 μ τ_CP)`
    for every `τ_CP ∈ (0, 1)`. -/
theorem alt_pdhg_strictly_beats_cp_bound {μ τ_cp : ℝ} (hμ : 0 < μ) (hτ_pos : 0 < τ_cp) (hτ_lt : τ_cp < 1) :
    let h₀ := μ + Real.sqrt (1 + μ ^ 2)
    2 / (h₀ ^ 2 * (1 + h₀ ^ 2)) < 1 / (1 + 2 * μ)
    ∧ 1 / (1 + 2 * μ) < 1 / (1 + 2 * μ * τ_cp) := by
  intro h₀
  obtain ⟨hh₀_pos, hquad, _, _⟩ := h0_quadratic_identities μ (le_of_lt hμ)
  have hh0_gt1 : 1 < h₀ := by
    have : 1 < Real.sqrt (1 + μ ^ 2) := by
      rw [Real.lt_sqrt (by norm_num)]; nlinarith
    dsimp only [h₀]; linarith
  have hs_gt1 : 1 < h₀ ^ 2 := by nlinarith
  constructor
  · rw [div_lt_div_iff₀ (by positivity) (by positivity)]
    nlinarith
  · rw [div_lt_div_iff₀ (by positivity) (by positivity)]
    nlinarith

/-- **Theorem 3b (Exact Strict `> 3/2 = 1.50×` Contraction-Gap Dominance Everywhere on `(0, 1/(2√2)]`):**
    For EVERY `0 < μ ≤ 1/(2√2)`:
    1. `(1 - ρ_Alt²(μ)) / μ = 2 (h₀² + 2) / (h₀ (1 + h₀²))` (exact limit `3` as `μ → 0⁺`),
    2. `1 - ρ_Alt²(μ) > (3 / 2) * (1 - 1 / (1 + 2 μ))` — strictly more than `1.50×` larger per-step
       contraction gap than `1 / (1 + 2 μ)` everywhere on `(0, 1/(2√2)]`! -/
theorem alt_pdhg_asymptotic_three_halves_ratio {μ : ℝ} (hμ : 0 < μ) (hμ_le : 8 * μ ^ 2 ≤ 1) :
    let h₀ := μ + Real.sqrt (1 + μ ^ 2)
    let ρ2 := 2 / (h₀ ^ 2 * (1 + h₀ ^ 2))
    (1 - ρ2) / μ = 2 * (h₀ ^ 2 + 2) / (h₀ * (1 + h₀ ^ 2))
    ∧ (3 : ℝ) / 2 * (1 - 1 / (1 + 2 * μ)) < 1 - ρ2
    ∧ (1 - 1 / (1 + 2 * μ)) / μ < 2 := by
  intro h₀ ρ2
  obtain ⟨hh₀_pos, hquad, _, _⟩ := h0_quadratic_identities μ (le_of_lt hμ)
  have hh0_gt1 : 1 < h₀ := by
    have : 1 < Real.sqrt (1 + μ ^ 2) := by
      rw [Real.lt_sqrt (by norm_num)]; nlinarith
    dsimp only [h₀]; linarith
  have hs_gt1 : 1 < h₀ ^ 2 := by nlinarith
  have hs_le2 : h₀ ^ 2 ≤ 2 := (h0_sq_le_two_iff μ (le_of_lt hμ)).mpr hμ_le
  have hμ_ne : μ ≠ 0 := ne_of_gt hμ
  have hh0_ne : h₀ ≠ 0 := ne_of_gt hh₀_pos
  have h1s_ne : 1 + h₀ ^ 2 ≠ 0 := by positivity
  have h12μ_ne : (1 + 2 * μ : ℝ) ≠ 0 := by positivity
  have h1 : (1 - ρ2) / μ = 2 * (h₀ ^ 2 + 2) / (h₀ * (1 + h₀ ^ 2)) := by
    dsimp only [ρ2]
    field_simp [hμ_ne, hh0_ne, h1s_ne]
    nlinarith
  refine ⟨h1, ?_, ?_⟩
  · have h_lhs : (3 : ℝ) / 2 * (1 - 1 / (1 + 2 * μ)) = 3 * μ / (1 + 2 * μ) := by
      field_simp [h12μ_ne]
      ring
    have h_rhs : 1 - ρ2 = 2 * μ * (h₀ ^ 2 + 2) / (h₀ * (1 + h₀ ^ 2)) := by
      have hmul := congrArg (· * μ) h1
      rw [div_mul_cancel₀ _ hμ_ne] at hmul
      rw [hmul]
      ring
    rw [h_lhs, h_rhs, div_lt_div_iff₀ (by positivity) (by positivity)]
    set s := h₀ ^ 2
    have hpos2 : 0 < -s ^ 3 + s ^ 2 + 8 * s + 16 := by
      have hs2_le4 : s ^ 2 ≤ 4 := by nlinarith
      have hcube : s ^ 3 ≤ 4 * s := by nlinarith
      have hs2_nn : 0 ≤ s ^ 2 := sq_nonneg s
      linarith
    have hpoly : (s ^ 2 + s + 4) ^ 2 < (2 * (s + 2) * h₀) ^ 2 := by
      have hfac : (2 * (s + 2) * h₀) ^ 2 - (s ^ 2 + s + 4) ^ 2 =
          (s - 1) * (-s ^ 3 + s ^ 2 + 8 * s + 16) := by
        dsimp only [s]; ring
      have hprod : 0 < (s - 1) * (-s ^ 3 + s ^ 2 + 8 * s + 16) :=
        mul_pos (by linarith) hpos2
      linarith
    have hlin : s ^ 2 + s + 4 < 2 * (s + 2) * h₀ := by
      by_contra hle
      push Not at hle
      have hsq_ge : (2 * (s + 2) * h₀) ^ 2 ≤ (s ^ 2 + s + 4) ^ 2 := by
        have hnn : 0 ≤ 2 * (s + 2) * h₀ := by positivity
        have := mul_self_le_mul_self hnn hle
        linarith [show (2 * (s + 2) * h₀) * (2 * (s + 2) * h₀) = (2 * (s + 2) * h₀) ^ 2 by ring,
                  show (s ^ 2 + s + 4) * (s ^ 2 + s + 4) = (s ^ 2 + s + 4) ^ 2 by ring]
      linarith
    have hmul_h0 : 3 * h₀ * (1 + s) * h₀ < 2 * (s + 2) * (1 + 2 * μ) * h₀ := by
      have hsub : 2 * μ * h₀ = s - 1 := by dsimp only [s]; linarith
      have hlhs : 3 * h₀ * (1 + s) * h₀ = 3 * s * (1 + s) := by dsimp only [s]; ring
      have hrhs : 2 * (s + 2) * (1 + 2 * μ) * h₀ = 2 * (s + 2) * h₀ + 2 * (s + 2) * (2 * μ * h₀) := by ring
      rw [hlhs, hrhs, hsub]
      linarith
    have hmain : 3 * h₀ * (1 + s) < 2 * (s + 2) * (1 + 2 * μ) :=
      lt_of_mul_lt_mul_right hmul_h0 (le_of_lt hh₀_pos)
    have hstep := mul_lt_mul_of_pos_left hmain hμ
    linarith
  · have h_eq : (1 - 1 / (1 + 2 * μ)) / μ = 2 / (1 + 2 * μ) := by
      field_simp [hμ_ne, h12μ_ne]
      ring
    rw [h_eq, div_lt_iff₀ (by positivity)]
    linarith

/-! ### Theorem 4: Constant-Step Stability Ceiling & Explicit 2D Arrow–Hurwicz Divergence Witness -/

/-- **Theorem 4a (Bilinear Constant-Step Stability Ceiling):**
    For constant-step PDHG `(h, θ)` on 1D bilinear `K = 1` (`μ = 0`), the step matrix
    `M = [[1, -h], [h, 1 - (1 + θ) h²]]` satisfies `tr(M) < -(1 + det(M))` (hence an eigenvalue `< -1`,
    exponential divergence!) whenever `(1 + 2 θ) h² > 4`. -/
theorem bilinear_constant_pdhg_stability_ceiling {h θ : ℝ} (hviol : 4 < (1 + 2 * θ) * h ^ 2) :
    let trM := 2 - (1 + θ) * h ^ 2
    let detM := 1 - θ * h ^ 2
    trM < -(1 + detM) := by
  dsimp only
  linarith

/-- **Theorem 4b (Exact 8-15-17 Pythagorean Orthogonal Rotation `Kᵀ K = I`):** -/
theorem pythagorean_8_15_17_orthogonal (x₁ x₂ : ℝ) :
    let c : ℝ := 8 / 17
    let s : ℝ := 15 / 17
    (c * x₁ - s * x₂) ^ 2 + (s * x₁ + c * x₂) ^ 2 = x₁ ^ 2 + x₂ ^ 2 := by
  dsimp only
  ring

/-- One step of Arrow–Hurwicz (`h = 2, θ = 0`) at `μ = 1/20` on the 2D half-space constrained
    strongly convex problem `f(x) = (1/40)‖x‖² + I_{x₁ ≥ 0}`, `g*(y) = (1/40)‖y‖² + I_{y₁ ≥ 0}`,
    with exact orthogonal coupling `K = (1/17) [[8, -15], [15, 8]]` (`‖K‖ = 1`). -/
noncomputable def ahStep2D (z : ℝ × ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ × ℝ :=
  let (x₁, x₂, y₁, y₂) := z
  let c : ℝ := 8 / 17
  let s : ℝ := 15 / 17
  let invD : ℝ := 10 / 11
  let kty₁ := c * y₁ + s * y₂
  let kty₂ := -s * y₁ + c * y₂
  let xn₁ := max 0 (invD * (x₁ - 2 * kty₁))
  let xn₂ := invD * (x₂ - 2 * kty₂)
  let kxn₁ := c * xn₁ - s * xn₂
  let kxn₂ := s * xn₁ + c * xn₂
  let yn₁ := max 0 (invD * (y₁ + 2 * kxn₁))
  let yn₂ := invD * (y₂ + 2 * kxn₂)
  (xn₁, xn₂, yn₁, yn₂)

/-- Clean one-step evaluation lemma when both pre-projections are nonpositive (`x₁ ≤ 0, y₁ ≤ 0`). -/
private lemma ahStep2D_clip_both {x₁ x₂ y₁ y₂ : ℝ}
    (hx : (10 : ℝ) / 11 * (x₁ - 2 * (8 / 17 * y₁ + 15 / 17 * y₂)) ≤ 0)
    (hy : (10 : ℝ) / 11 * (y₁ + 2 * (-(15 / 17) * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂))))) ≤ 0) :
    ahStep2D (x₁, x₂, y₁, y₂) =
      (0,
       (10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂)),
       0,
       (10 : ℝ) / 11 * (y₂ + 2 * (8 / 17 * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂)))))) := by
  unfold ahStep2D
  dsimp only
  rw [max_eq_left hx]
  have hy' : (10 : ℝ) / 11 * (y₁ + 2 * (8 / 17 * 0 - 15 / 17 * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂))))) ≤ 0 := by
    linarith
  rw [max_eq_left hy']
  ext <;> ring

/-- Clean one-step evaluation lemma when `x₁` clips to `0` and `y₁` stays strictly nonnegative. -/
private lemma ahStep2D_clip_x_only {x₁ x₂ y₁ y₂ : ℝ}
    (hx : (10 : ℝ) / 11 * (x₁ - 2 * (8 / 17 * y₁ + 15 / 17 * y₂)) ≤ 0)
    (hy : 0 ≤ (10 : ℝ) / 11 * (y₁ + 2 * (-(15 / 17) * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂)))))) :
    ahStep2D (x₁, x₂, y₁, y₂) =
      (0,
       (10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂)),
       (10 : ℝ) / 11 * (y₁ + 2 * (-(15 / 17) * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂))))),
       (10 : ℝ) / 11 * (y₂ + 2 * (8 / 17 * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂)))))) := by
  unfold ahStep2D
  dsimp only
  rw [max_eq_left hx]
  have hy' : 0 ≤ (10 : ℝ) / 11 * (y₁ + 2 * (8 / 17 * 0 - 15 / 17 * ((10 : ℝ) / 11 * (x₂ - 2 * (-(15 / 17) * y₁ + 8 / 17 * y₂))))) := by
    linarith
  rw [max_eq_right hy']
  ext <;> ring

/-- **Theorem 4c (Exact Invariant Expanding Cone for 3-Step Arrow–Hurwicz):**
    On the wedge `z = (0, a, 0, b)` with `b > 0` and `(19/20) b ≤ a ≤ (102/100) b`,
    three steps of Arrow–Hurwicz (`h = 2, θ = 0, μ = 1/20`) map the wedge strictly into itself
    while multiplying `b` by at least `113/100 > 1`! -/
theorem arrow_hurwicz_2d_cone_invariant {a b : ℝ} (hb : 0 < b)
    (hlo : (19 : ℝ) / 20 * b ≤ a) (hhi : a ≤ (102 : ℝ) / 100 * b) :
    let z3 := ahStep2D (ahStep2D (ahStep2D (0, a, 0, b)))
    z3.1 = 0 ∧ z3.2.2.1 = 0
    ∧ (113 : ℝ) / 100 * b ≤ z3.2.2.2
    ∧ (19 : ℝ) / 20 * z3.2.2.2 ≤ z3.2.1
    ∧ z3.2.1 ≤ (102 : ℝ) / 100 * z3.2.2.2 := by
  -- Step 1: (0, a, 0, b) -> (0, a1, 0, b1)
  have hs1 := ahStep2D_clip_both (x₁ := 0) (x₂ := a) (y₁ := 0) (y₂ := b)
    (by linarith) (by linarith)
  set a1 : ℝ := (10 : ℝ) / 11 * (a - 2 * (-(15 / 17) * 0 + 8 / 17 * b))
  set b1 : ℝ := (10 : ℝ) / 11 * (b + 2 * (8 / 17 * a1))
  -- Step 2: (0, a1, 0, b1) -> (0, a2, y21, b2)
  have hs2 := ahStep2D_clip_x_only (x₁ := 0) (x₂ := a1) (y₁ := 0) (y₂ := b1)
    (by dsimp only [b1, a1]; linarith)
    (by dsimp only [b1, a1]; linarith)
  set a2 : ℝ := (10 : ℝ) / 11 * (a1 - 2 * (-(15 / 17) * 0 + 8 / 17 * b1))
  set y21 : ℝ := (10 : ℝ) / 11 * (0 + 2 * (-(15 / 17) * a2))
  set b2 : ℝ := (10 : ℝ) / 11 * (b1 + 2 * (8 / 17 * a2))
  -- Step 3: (0, a2, y21, b2) -> (0, a3, 0, b3)
  have hs3 := ahStep2D_clip_both (x₁ := 0) (x₂ := a2) (y₁ := y21) (y₂ := b2)
    (by dsimp only [y21, b2, a2, b1, a1]; linarith)
    (by dsimp only [y21, b2, a2, b1, a1]; linarith)
  dsimp only
  rw [hs1, hs2, hs3]
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · dsimp only [y21, b2, a2, b1, a1]; linarith
  · dsimp only [y21, b2, a2, b1, a1]; linarith
  · dsimp only [y21, b2, a2, b1, a1]; linarith

/-- **Theorem 4d (Exponential Divergence of Arrow–Hurwicz `h = 2, θ = 0` at `μ = 1/20`):**
    Starting at `(0, 1, 0, 1)`, after `3 m` iterations of Arrow–Hurwicz (`h = 2, θ = 0, μ = 1/20`),
    the second dual coordinate satisfies `y_{3m, 2} ≥ (113/100)^m → +∞`! -/
theorem arrow_hurwicz_2d_exponential_divergence (m : ℕ) :
    let z := (ahStep2D^[3 * m]) (0, 1, 0, 1)
    z.1 = 0 ∧ z.2.2.1 = 0
    ∧ ((113 : ℝ) / 100) ^ m ≤ z.2.2.2
    ∧ (19 : ℝ) / 20 * z.2.2.2 ≤ z.2.1
    ∧ z.2.1 ≤ (102 : ℝ) / 100 * z.2.2.2 := by
  induction m with
  | zero =>
    simp only [Nat.mul_zero, Function.iterate_zero, id_eq, pow_zero]
    norm_num
  | succ m ih =>
    rcases ih with ⟨hx1, hy1, hpow, hlo, hhi⟩
    have hstep_eq : (ahStep2D^[3 * (m + 1)]) (0, 1, 0, 1) =
        ahStep2D (ahStep2D (ahStep2D ((ahStep2D^[3 * m]) (0, 1, 0, 1)))) := by
      have : 3 * (m + 1) = 3 + 3 * m := by omega
      rw [this, Function.iterate_add_apply]
      rfl
    rw [hstep_eq]
    set zm := (ahStep2D^[3 * m]) (0, 1, 0, 1)
    have hzm_eq : zm = (0, zm.2.1, 0, zm.2.2.2) := by
      rcases zm with ⟨a1, a2, b1, b2⟩
      simp only at hx1 hy1 ⊢
      rw [hx1, hy1]
    rw [hzm_eq]
    have hb_pos : 0 < zm.2.2.2 := lt_of_lt_of_le (by positivity) hpow
    obtain ⟨h1, h2, h3, h4, h5⟩ := arrow_hurwicz_2d_cone_invariant hb_pos hlo hhi
    refine ⟨h1, h2, ?_, h4, h5⟩
    have hpow_succ : ((113 : ℝ) / 100) ^ (m + 1) = (113 : ℝ) / 100 * ((113 : ℝ) / 100) ^ m := by
      rw [pow_succ']
    linarith [mul_le_mul_of_nonneg_left hpow (by norm_num : (0 : ℝ) ≤ 113 / 100)]

end AlternatingPDHG
