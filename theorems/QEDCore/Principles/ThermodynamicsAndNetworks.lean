import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import QEDCore.Principles.ConservationAndSymmetry

/-!
# Mathematical Principle Module: Irreversible Thermodynamics, Onsager Transport & Reaction Networks
(`QEDCore.Principles.ThermodynamicsAndNetworks`)

Domain-agnostic formal theorems for coupled irreversible transport, thermoelectric energy
conversion, and mass-action / Markov chemical reaction networks:

1. **Coupled 2×2 Onsager Reciprocity PSD & Open-Circuit Schur-Complement Bounds:**
   - Non-negativity of coupled entropy production `σ_S = L₁₁ X₁² + 2 L₁₂ X₁ X₂ + L₂₂ X₂² ≥ 0`.
   - Non-negativity of the open-circuit (`J₁ = 0`) Schur-complement transport coefficient
     `L₂₂ - L₁₂² / L₁₁ ≥ 0` (establishing thermodynamic positivity of open-circuit lattice +
     electronic thermal conductivity `κ_{J=0} = κ_{closed} - T σ S² ≥ 0`).
   - Exact Carnot upper bound (`0 ≤ η_red(zT, τ) < 1`) and strict monotonicity in `zT` for
     coupled thermoelectric conversion efficiency.
2. **Wegscheider Detailed-Balance Closed-Cycle Rate-Ratio Product Theorem:**
   Instantiates `ConservationAndSymmetry.potentialDelta_closed_cycle_zero` on chemical
   potentials `μ(s)` (`k_{u→v} / k_{v→u} = exp(μ(v) - μ(u))`) to prove that around ANY
   closed reaction or Markov transition cycle, the product of forward-to-reverse rate
   ratios is identically `1`.
3. **Boltzmann–Gibbs / Horn–Jackson–Feinberg Relative-Entropy Lyapunov Convexity:**
   Proves `0 ≤ c (ln(c / c*) - 1) + c*` for all `c, c* > 0` with equality if and only if
   `c = c*` — the universal Bregman / Kullback–Leibler free-energy functional governing
   detailed- and complex-balanced mass-action chemical kinetics and ideal-gas mixtures.
-/

namespace QEDCore.Principles.ThermodynamicsAndNetworks

open Real
open QEDCore.Principles.ConservationAndSymmetry

/-- **Coupled 2×2 Onsager Entropy-Production Non-Negativity:**
    For any symmetric coupled Onsager kinetic matrix `[[L₁₁, L₁₂], [L₁₂, L₂₂]]` with `L₁₁ > 0`
    and `L₁₁ L₂₂ - L₁₂² ≥ 0`, the quadratic entropy-production rate is non-negative for all
    thermodynamic driving forces `(X₁, X₂)`. -/
theorem onsager_entropy_production_nonneg (L11 L12 L22 X1 X2 : ℝ)
    (h11 : 0 < L11) (hdet : 0 ≤ L11 * L22 - L12 ^ 2) :
    0 ≤ L11 * X1 ^ 2 + 2 * L12 * X1 * X2 + L22 * X2 ^ 2 := by
  have hid : L11 * (L11 * X1 ^ 2 + 2 * L12 * X1 * X2 + L22 * X2 ^ 2) =
      (L11 * X1 + L12 * X2) ^ 2 + (L11 * L22 - L12 ^ 2) * X2 ^ 2 := by ring
  have hnn : 0 ≤ L11 * (L11 * X1 ^ 2 + 2 * L12 * X1 * X2 + L22 * X2 ^ 2) := by
    rw [hid]
    exact add_nonneg (sq_nonneg _) (mul_nonneg hdet (sq_nonneg X2))
  have hdiv : 0 ≤ L11 * (L11 * X1 ^ 2 + 2 * L12 * X1 * X2 + L22 * X2 ^ 2) / L11 :=
    div_nonneg hnn (le_of_lt h11)
  rw [mul_div_cancel_left₀ _ (ne_of_gt h11)] at hdiv
  exact hdiv

/-- **Open-Circuit Onsager Schur-Complement Non-Negativity:**
    Eliminating primary flux `J₁ = L₁₁ X₁ + L₁₂ X₂ = 0` yields effective open-circuit transport
    coefficient `L₂₂ - L₁₂² / L₁₁ ≥ 0` (governing open-circuit thermal conductivity `κ_{J=0} ≥ 0`). -/
theorem onsager_open_circuit_schur_nonneg (L11 L12 L22 : ℝ)
    (h11 : 0 < L11) (hdet : 0 ≤ L11 * L22 - L12 ^ 2) :
    0 ≤ L22 - (L12 ^ 2) / L11 := by
  have hne : L11 ≠ 0 := ne_of_gt h11
  have heq : L22 - (L12 ^ 2) / L11 = (L11 * L22 - L12 ^ 2) / L11 := by
    field_simp
  rw [heq]
  exact div_nonneg hdet (le_of_lt h11)

/-- Maximum Carnot-reduced thermoelectric conversion efficiency
    `η / η_Carnot = (√(1 + zT) - 1) / (√(1 + zT) + T_C / T_H)`. -/
noncomputable def thermoelectricReducedEff (zT tau : ℝ) : ℝ :=
  (Real.sqrt (1 + zT) - 1) / (Real.sqrt (1 + zT) + tau)

/-- **Thermoelectric Sub-Carnot Efficiency Bound (`0 ≤ η / η_Carnot < 1`):**
    For all `zT ≥ 0` and temperature ratio `tau = T_C / T_H > 0`, reduced efficiency is
    non-negative and strictly bounded below the Carnot limit `1`. -/
theorem thermoelectric_reduced_efficiency_bounds (zT tau : ℝ) (hz : 0 ≤ zT) (htau : 0 < tau) :
    0 ≤ thermoelectricReducedEff zT tau ∧ thermoelectricReducedEff zT tau < 1 := by
  unfold thermoelectricReducedEff
  have hs1 : (1 : ℝ) ≤ Real.sqrt (1 + zT) := by
    have h1 : Real.sqrt 1 ≤ Real.sqrt (1 + zT) := Real.sqrt_le_sqrt (by linarith)
    simpa using h1
  have hden : 0 < Real.sqrt (1 + zT) + tau := by linarith
  constructor
  · exact div_nonneg (by linarith) (le_of_lt hden)
  · rw [div_lt_one hden]
    linarith

/-- **Strict Monotonicity of Thermoelectric Efficiency in Figure of Merit `zT`:**
    Increasing `zT` on `[0, ∞)` strictly increases maximum thermodynamic conversion efficiency. -/
theorem thermoelectric_reduced_efficiency_strictMono (zT1 zT2 tau : ℝ)
    (hz1 : 0 ≤ zT1) (hlt : zT1 < zT2) (htau : 0 < tau) :
    thermoelectricReducedEff zT1 tau < thermoelectricReducedEff zT2 tau := by
  unfold thermoelectricReducedEff
  set s1 := Real.sqrt (1 + zT1)
  set s2 := Real.sqrt (1 + zT2)
  have hs1_ge : 1 ≤ s1 := by
    have h := Real.sqrt_le_sqrt (show (1 : ℝ) ≤ 1 + zT1 by linarith)
    simpa [s1] using h
  have hs_lt : s1 < s2 := Real.sqrt_lt_sqrt (by linarith) (by linarith)
  have hd1 : 0 < s1 + tau := by linarith
  have hd2 : 0 < s2 + tau := by linarith
  have hdiff : (s2 - 1) / (s2 + tau) - (s1 - 1) / (s1 + tau) =
      ((1 + tau) * (s2 - s1)) / ((s2 + tau) * (s1 + tau)) := by
    have h1ne : s1 + tau ≠ 0 := ne_of_gt hd1
    have h2ne : s2 + tau ≠ 0 := ne_of_gt hd2
    field_simp
    ring
  have hpos : 0 < ((1 + tau) * (s2 - s1)) / ((s2 + tau) * (s1 + tau)) :=
    div_pos (mul_pos (by linarith) (by linarith)) (mul_pos hd2 hd1)
  linarith

/-- Product of forward-to-reverse detailed-balance rate ratios `exp(μ(v) - μ(u))` along a
    reaction or Markov transition path `u :: vs`. -/
noncomputable def pathRateRatioProd {α : Type*} (μ : α → ℝ) : α → List α → ℝ
  | _, [] => 1
  | u, v :: vs => Real.exp (potentialDelta μ u v) * pathRateRatioProd μ v vs

/-- Path rate-ratio product equals the exponential of `ConservationAndSymmetry.pathDeltaSum`. -/
theorem pathRateRatioProd_eq_exp_pathDeltaSum {α : Type*} (μ : α → ℝ) (u : α) (vs : List α) :
    pathRateRatioProd μ u vs = Real.exp (pathDeltaSum μ u vs) := by
  induction vs generalizing u with
  | nil => simp [pathRateRatioProd, pathDeltaSum]
  | cons v rest ih =>
    simp only [pathRateRatioProd, pathDeltaSum, ih v, Real.exp_add]

/-- **Wegscheider Detailed-Balance Closed-Cycle Theorem:**
    On ANY closed chemical reaction cycle (`pathEnd u vs = u`) with dimensionless species/complex
    chemical potentials `μ`, the product of forward-to-reverse equilibrium rate ratios is `1`. -/
theorem wegscheider_closed_cycle_prod_one {α : Type*} (μ : α → ℝ) (u : α) (vs : List α)
    (hclosed : pathEnd u vs = u) :
    pathRateRatioProd μ u vs = 1 := by
  rw [pathRateRatioProd_eq_exp_pathDeltaSum, potentialDelta_closed_cycle_zero μ u vs hclosed, Real.exp_zero]

/-- Single-species Boltzmann–Gibbs / Horn–Jackson–Feinberg relative-entropy density
    `g(c ‖ c*) = c (ln(c / c*) - 1) + c*`. -/
noncomputable def boltzmannRelEntropy (c c_star : ℝ) : ℝ :=
  c * (Real.log (c / c_star) - 1) + c_star

/-- **Global Non-Negativity of Boltzmann–Gibbs Relative Entropy:**
    For all positive concentrations `c, c* > 0`, `0 ≤ c (ln(c / c*) - 1) + c*`. -/
theorem boltzmannRelEntropy_nonneg {c c_star : ℝ} (hc : 0 < c) (hcs : 0 < c_star) :
    0 ≤ boltzmannRelEntropy c c_star := by
  unfold boltzmannRelEntropy
  have hr : 0 < c_star / c := div_pos hcs hc
  have hlog : Real.log (c_star / c) ≤ c_star / c - 1 := Real.log_le_sub_one_of_pos hr
  have hinv : Real.log (c / c_star) = -Real.log (c_star / c) := by
    have heq : c / c_star = (c_star / c)⁻¹ := (inv_div c_star c).symm
    rw [heq, Real.log_inv]
  have hmul : c * Real.log (c_star / c) ≤ c * (c_star / c - 1) :=
    mul_le_mul_of_nonneg_left hlog (le_of_lt hc)
  have hsimp : c * (c_star / c - 1) = c_star - c := by
    rw [mul_sub, mul_div_cancel₀ c_star (ne_of_gt hc), mul_one]
  have hmul2 : c * Real.log (c / c_star) = -(c * Real.log (c_star / c)) := by
    rw [hinv]; ring
  linarith

/-- **Exact Equilibrium Uniqueness of Boltzmann–Gibbs Relative Entropy:**
    For `c, c* > 0`, `c (ln(c / c*) - 1) + c* = 0` holds if and only if `c = c*`. -/
theorem boltzmannRelEntropy_eq_zero_iff {c c_star : ℝ} (hc : 0 < c) (hcs : 0 < c_star) :
    boltzmannRelEntropy c c_star = 0 ↔ c = c_star := by
  constructor
  · intro hzero
    by_contra hne
    have hr : 0 < c_star / c := div_pos hcs hc
    have hr_ne : c_star / c ≠ 1 := by
      intro h1
      have := (div_eq_one_iff_eq (ne_of_gt hc)).mp h1
      exact hne this.symm
    have hlog : Real.log (c_star / c) < c_star / c - 1 := Real.log_lt_sub_one_of_pos hr hr_ne
    have hinv : Real.log (c / c_star) = -Real.log (c_star / c) := by
      have heq : c / c_star = (c_star / c)⁻¹ := (inv_div c_star c).symm
      rw [heq, Real.log_inv]
    have hmul : c * Real.log (c_star / c) < c * (c_star / c - 1) :=
      mul_lt_mul_of_pos_left hlog hc
    have hsimp : c * (c_star / c - 1) = c_star - c := by
      rw [mul_sub, mul_div_cancel₀ c_star (ne_of_gt hc), mul_one]
    have hmul2 : c * Real.log (c / c_star) = -(c * Real.log (c_star / c)) := by
      rw [hinv]; ring
    unfold boltzmannRelEntropy at hzero
    linarith
  · intro heq
    subst heq
    unfold boltzmannRelEntropy
    rw [div_self (ne_of_gt hc), Real.log_one]
    ring

end QEDCore.Principles.ThermodynamicsAndNetworks
