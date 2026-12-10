import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Topology.Instances.Real.Lemmas

/-!
# Mathematical Principle Module: Asymptotic Regression & Crossover (`QEDCore.Principles.AsymptoticRegression`)

Domain-agnostic theorems governing limiting-regime reduction (`L(x) / L₀(x) → 1`),
sharp power-law perturbative crossover thresholds (`x_* = (η / c)^(1/p)`), and
algebraic square-root rationalization identities bridging non-perturbative laws to
leading-order asymptotic expansions.
-/

namespace QEDCore.Principles.AsymptoticRegression

open Real Filter Topology

/-- **General Multiplicative Perturbative Regression:**
    If `L(x) = L₀(x) * h(x)` with `L₀(x) ≠ 0` eventually along filter `F`, and the
    dimensionless correction factor `h(x) → 1`, then `L(x) / L₀(x) → 1`. -/
theorem multiplicative_perturbative_regression {α : Type*} {F : Filter α}
    (L₀ h : α → ℝ) (hL₀ : ∀ᶠ x in F, L₀ x ≠ 0) (hh : Tendsto h F (nhds 1)) :
    Tendsto (fun x => (L₀ x * h x) / L₀ x) F (nhds 1) := by
  refine hh.congr' ?_
  filter_upwards [hL₀] with x hx
  exact (mul_div_cancel_left₀ (h x) hx).symm

/-- **Sharp Perturbative Crossover Scale Theorem:**
    For any leading power-law relative departure `δ(x) = c * x^p` (`c > 0, p > 0`) and
    any threshold `η > 0`, beyond `x_* = (η / c)^(1 / p)` we have `δ(x) ≥ η` for all `x ≥ x_*`. -/
theorem perturbative_crossover_exists (c p η : ℝ) (hc : 0 < c) (hp : 0 < p) (hη : 0 < η) :
    ∃ xStar : ℝ, 0 < xStar ∧ ∀ x : ℝ, xStar ≤ x → η ≤ c * (x ^ p) := by
  refine ⟨(η / c) ^ (1 / p), rpow_pos_of_pos (div_pos hη hc) _, fun x hx => ?_⟩
  have hbase_pos : 0 < η / c := div_pos hη hc
  have hxStar_nonneg : 0 ≤ (η / c) ^ (1 / p) := le_of_lt (rpow_pos_of_pos hbase_pos _)
  have hpow : ((η / c) ^ (1 / p)) ^ p ≤ x ^ p := rpow_le_rpow hxStar_nonneg hx (le_of_lt hp)
  have hcancel : ((η / c) ^ (1 / p)) ^ p = η / c := by
    rw [← rpow_mul (le_of_lt hbase_pos)]
    have hpne : p ≠ 0 := ne_of_gt hp
    rw [one_div_mul_cancel hpne, rpow_one]
  rw [hcancel] at hpow
  have hmul := mul_le_mul_of_nonneg_left hpow (le_of_lt hc)
  have hleft : c * (η / c) = η := mul_div_cancel₀ η (ne_of_gt hc)
  linarith

/-- **Exact Rationalized Square-Root / Dirac–Bohr Perturbative Identity:**
    Proves that the non-perturbative square-root law `m * (1 - √(1 - κ * x²))` is
    algebraically identical to the leading quadratic law `(½ m κ x²)` multiplied by
    `2 / (1 + √(1 - κ * x²))` whenever `κ * x² ≤ 1`. -/
theorem dirac_bohr_rationalized_identity (m κ x : ℝ) (hdom : κ * x ^ 2 ≤ 1) :
    m * (1 - Real.sqrt (1 - κ * x ^ 2)) =
      ((1 / 2) * m * κ * x ^ 2) * (2 / (1 + Real.sqrt (1 - κ * x ^ 2))) := by
  have h1 : 0 ≤ 1 - κ * x ^ 2 := by linarith
  have hsq : (Real.sqrt (1 - κ * x ^ 2)) ^ 2 = 1 - κ * x ^ 2 := Real.sq_sqrt h1
  have hpos : 0 < 1 + Real.sqrt (1 - κ * x ^ 2) := by
    linarith [Real.sqrt_nonneg (1 - κ * x ^ 2)]
  have hne : 1 + Real.sqrt (1 - κ * x ^ 2) ≠ 0 := ne_of_gt hpos
  field_simp [hne]
  have hdiff : (1 - Real.sqrt (1 - κ * x ^ 2)) * (1 + Real.sqrt (1 - κ * x ^ 2)) =
      1 - (Real.sqrt (1 - κ * x ^ 2)) ^ 2 := by ring
  calc m * (1 - Real.sqrt (1 - κ * x ^ 2)) * (1 + Real.sqrt (1 - κ * x ^ 2))
      = m * ((1 - Real.sqrt (1 - κ * x ^ 2)) * (1 + Real.sqrt (1 - κ * x ^ 2))) := by ring
    _ = m * (1 - (Real.sqrt (1 - κ * x ^ 2)) ^ 2) := by rw [hdiff]
    _ = m * (1 - (1 - κ * x ^ 2)) := by rw [hsq]
    _ = m * κ * x ^ 2 := by ring

/-- **Strict Non-Perturbative Square-Root Enhancement Theorem:**
    Whenever `m > 0` and `0 < κ * x² ≤ 1`, `m * (1 - √(1 - κ * x²))` strictly exceeds
    its leading quadratic approximation `½ m κ x²`. -/
theorem dirac_exceeds_bohr_strictly (m κ x : ℝ) (hm : 0 < m)
    (hpos : 0 < κ * x ^ 2) (hdom : κ * x ^ 2 ≤ 1) :
    (1 / 2) * m * κ * x ^ 2 < m * (1 - Real.sqrt (1 - κ * x ^ 2)) := by
  rw [dirac_bohr_rationalized_identity m κ x hdom]
  have hlt1 : 1 - κ * x ^ 2 < 1 := by linarith
  have hsq_lt : Real.sqrt (1 - κ * x ^ 2) < 1 := by
    have h := Real.sqrt_lt_sqrt (by linarith : 0 ≤ 1 - κ * x ^ 2) hlt1
    simpa [Real.sqrt_one] using h
  have hden_pos : 0 < 1 + Real.sqrt (1 - κ * x ^ 2) := by
    linarith [Real.sqrt_nonneg (1 - κ * x ^ 2)]
  have hfac_gt : 1 < 2 / (1 + Real.sqrt (1 - κ * x ^ 2)) := by
    rw [one_lt_div hden_pos]
    linarith
  have hlead_pos : 0 < (1 / 2) * m * κ * x ^ 2 := by nlinarith
  nlinarith

/-- **Exact Low-Coupling Enhancement Regression (`x → 0`):**
    Proves `2 / (1 + √(1 - κ x²)) → 1` as `x → 0` for every coupling `κ : ℝ`. -/
theorem dirac_low_coupling_factor_tendsto_one (κ : ℝ) :
    Tendsto (fun x : ℝ => 2 / (1 + Real.sqrt (1 - κ * x ^ 2))) (nhds 0) (nhds 1) := by
  have hinner : Tendsto (fun x : ℝ => 1 - κ * x ^ 2) (nhds 0) (nhds 1) := by
    have hsq : Tendsto (fun x : ℝ => x ^ 2) (nhds 0) (nhds (0 ^ 2)) :=
      (continuous_pow 2).tendsto 0
    have hmul : Tendsto (fun x : ℝ => κ * x ^ 2) (nhds 0) (nhds (κ * 0 ^ 2)) :=
      hsq.const_mul κ
    simpa using tendsto_const_nhds.sub hmul
  have hsqrt : Tendsto (fun x : ℝ => Real.sqrt (1 - κ * x ^ 2)) (nhds 0) (nhds (Real.sqrt 1)) :=
    (Real.continuous_sqrt.tendsto 1).comp hinner
  have hden : Tendsto (fun x : ℝ => 1 + Real.sqrt (1 - κ * x ^ 2)) (nhds 0) (nhds 2) := by
    have h1 := tendsto_const_nhds (x := (1 : ℝ)).add hsqrt
    simpa [Real.sqrt_one, one_add_one_eq_two] using h1
  have hdiv : Tendsto (fun x : ℝ => 2 / (1 + Real.sqrt (1 - κ * x ^ 2))) (nhds 0) (nhds (2 / 2)) :=
    tendsto_const_nhds.div hden (by norm_num)
  simpa using hdiv

end QEDCore.Principles.AsymptoticRegression
