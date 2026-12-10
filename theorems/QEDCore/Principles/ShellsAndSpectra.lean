import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import QEDCore.Principles.ConservationAndSymmetry

/-!
# Mathematical Principle Module: Semiclassical Shells & Quantized Ladders (`QEDCore.Principles.ShellsAndSpectra`)

Domain-agnostic theorems unifying:
1. **Semiclassical Periodic-Orbit Shell Waves (`S(n) = A cos(Φ(n))`):**
   Uniform perturbation bound, sub-extensive bulk-limit preservation (`S(n)/n → 0`),
   and Intermediate-Value-Theorem existence & uniqueness of discrete shell closures
   across nuclear magic numbers, metallic clusters, and atomic/quantum-dot shells.
2. **Quantized Bound-State Ladders & Channel Defects (`E(n) = E_∞ - C / (n - δ)^p`):**
   Sub-continuum binding, strict level monotonicity, positive radiative emission,
   continuum convergence (`E(n) → E_∞`), and core-penetration defect ordering.
-/

namespace QEDCore.Principles.ShellsAndSpectra

open Real Filter Topology
open QEDCore.Principles.ConservationAndSymmetry

/-- Universal single-species semiclassical shell wave `S(n) = A * cos(Φ(n))`. -/
noncomputable def shellWave (A : ℝ) (Φ : ℝ → ℝ) (n : ℝ) : ℝ :=
  A * Real.cos (Φ n)

/-- **Uniform Shell Perturbation Bound:** `|A * cos(Φ(n))| ≤ |A|` for every phase `Φ` and `n ∈ ℝ`. -/
theorem shell_wave_uniform_bound (A : ℝ) (Φ : ℝ → ℝ) (n : ℝ) :
    |shellWave A Φ n| ≤ |A| := by
  unfold shellWave
  rw [abs_mul]
  have hc : |Real.cos (Φ n)| ≤ 1 := Real.abs_cos_le_one (Φ n)
  nlinarith [abs_nonneg A]

/-- **Universal Sub-Extensive Bulk-Preservation Theorem:**
    For any amplitude `A` and any phase function `Φ`, `S(n) / n → 0` as `n → ∞`,
    proving bounded shell oscillations preserve bulk extensive thermodynamic limits. -/
theorem shell_wave_subextensive_vanishing (A : ℝ) (Φ : ℝ → ℝ) :
    Tendsto (fun n : ℝ => shellWave A Φ n / n) atTop (nhds 0) := by
  have hlo : Tendsto (fun n : ℝ => -|A| / n) atTop (nhds 0) := by
    simpa [div_eq_mul_inv] using tendsto_inv_atTop_zero.const_mul (-|A|)
  have hhi : Tendsto (fun n : ℝ => |A| / n) atTop (nhds 0) := by
    simpa [div_eq_mul_inv] using tendsto_inv_atTop_zero.const_mul |A|
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' hlo hhi ?_ ?_
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with n hn
    have hb := (abs_le.mp (shell_wave_uniform_bound A Φ n)).1
    exact div_le_div_of_nonneg_right hb (le_of_lt hn)
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with n hn
    have hb := (abs_le.mp (shell_wave_uniform_bound A Φ n)).2
    exact div_le_div_of_nonneg_right hb (le_of_lt hn)

/-- **Universal Infinite Discrete Shell-Closure Existence & Uniqueness Theorem:**
    For any phase `Φ : ℝ → ℝ` continuous and strictly increasing on `[0, ∞)` with `Φ(n) → ∞`,
    every target closure phase `θ ≥ Φ(0)` is attained at a unique occupation `n_* ≥ 0`. -/
theorem shell_wave_unique_closure (Φ : ℝ → ℝ)
    (hcont : ContinuousOn Φ (Set.Ici 0))
    (hmono : StrictMonoOn Φ (Set.Ici 0))
    (hunb : Tendsto Φ atTop atTop)
    (θ : ℝ) (hθ : Φ 0 ≤ θ) :
    ∃! nStar : ℝ, 0 ≤ nStar ∧ Φ nStar = θ := by
  obtain ⟨b, hb_ge⟩ := (tendsto_atTop.mp hunb θ).exists_forall_of_atTop
  have hb0 : 0 ≤ max 0 b := le_max_left 0 b
  have hθ_ub : θ ≤ Φ (max 0 b) := hb_ge (max 0 b) (le_max_right 0 b)
  have hsub : Set.Icc (0 : ℝ) (max 0 b) ⊆ Set.Ici (0 : ℝ) := fun x hx => hx.1
  have hcont_cc : ContinuousOn Φ (Set.Icc 0 (max 0 b)) := hcont.mono hsub
  obtain ⟨nStar, hnStar_mem, hΦeq⟩ :=
    intermediate_value_Icc hb0 hcont_cc ⟨hθ, hθ_ub⟩
  refine ⟨nStar, ⟨hnStar_mem.1, hΦeq⟩, ?_⟩
  intro y ⟨hy0, hΦy⟩
  exact hmono.injOn hy0 hnStar_mem.1 (hΦy.trans hΦeq.symm)

/-- Universal Rydberg–Ritz quantized bound-state ladder `E(n) = E_∞ - C / (n - δ)^p`. -/
noncomputable def boundLadderEnergy (E_inf C p δ n : ℝ) : ℝ :=
  E_inf - C / ((n - δ) ^ p)

/-- **Strict Sub-Continuum Binding:** Every bound state (`n > δ`) lies strictly below `E_∞`. -/
theorem ladder_strictly_bound (E_inf C p δ n : ℝ) (hC : 0 < C) (hn : δ < n) :
    boundLadderEnergy E_inf C p δ n < E_inf := by
  unfold boundLadderEnergy
  have hpos : 0 < (n - δ) ^ p := rpow_pos_of_pos (by linarith) p
  have hdiv : 0 < C / ((n - δ) ^ p) := div_pos hC hpos
  linarith

/-- **Strict Monotonicity of Bound-State Ladder:** Higher `n` strictly raises energy toward `E_∞`. -/
theorem ladder_strictMono (E_inf C p δ : ℝ) (hC : 0 < C) (hp : 0 < p) :
    StrictMonoOn (boundLadderEnergy E_inf C p δ) (Set.Ioi δ) := by
  intro n₁ hn₁ n₂ hn₂ hlt
  unfold boundLadderEnergy
  have h1 : 0 < n₁ - δ := sub_pos.mpr hn₁
  have h2 : n₁ - δ < n₂ - δ := by linarith
  have hpow : (n₁ - δ) ^ p < (n₂ - δ) ^ p := rpow_lt_rpow (le_of_lt h1) h2 hp
  have hpos1 : 0 < (n₁ - δ) ^ p := rpow_pos_of_pos h1 p
  have hdiv : C / ((n₂ - δ) ^ p) < C / ((n₁ - δ) ^ p) :=
    div_lt_div_of_pos_left hC hpos1 hpow
  linarith

/-- **Strict Positivity of Downward Radiative Emission (`n_upper > n_lower > δ`):** -/
theorem ladder_emission_pos (E_inf C p δ n₁ n₂ : ℝ) (hC : 0 < C) (hp : 0 < p)
    (hn₁ : δ < n₁) (hlt : n₁ < n₂) :
    0 < potentialDelta (boundLadderEnergy E_inf C p δ) n₁ n₂ := by
  unfold potentialDelta
  have hltE := ladder_strictMono E_inf C p δ hC hp hn₁ (lt_trans hn₁ hlt) hlt
  linarith

/-- **Exact Continuum Convergence (`n → ∞`):** `E(n) → E_∞` for every `C, δ` and `p > 0`. -/
theorem ladder_converges_to_continuum (E_inf C p δ : ℝ) (hp : 0 < p) :
    Tendsto (boundLadderEnergy E_inf C p δ) atTop (nhds E_inf) := by
  unfold boundLadderEnergy
  have hshift : Tendsto (fun n : ℝ => n - δ) atTop atTop :=
    tendsto_atTop_add_const_right atTop (-δ) tendsto_id
  have hpow : Tendsto (fun n : ℝ => (n - δ) ^ p) atTop atTop :=
    (tendsto_rpow_atTop hp).comp hshift
  have hdiv : Tendsto (fun n : ℝ => C / ((n - δ) ^ p)) atTop (nhds 0) :=
    tendsto_const_nhds.div_atTop hpow
  simpa using tendsto_const_nhds.sub hdiv

/-- **Core-Penetration Quantum-Defect Ordering Theorem:**
    At fixed principal number `n > δ₁ > δ₂`, larger defect `δ₁ > δ₂` yields deeper binding. -/
theorem ladder_defect_shift_ordering (E_inf C p δ₁ δ₂ n : ℝ) (hC : 0 < C) (hp : 0 < p)
    (hδ : δ₂ < δ₁) (hn : δ₁ < n) :
    boundLadderEnergy E_inf C p δ₁ n < boundLadderEnergy E_inf C p δ₂ n := by
  unfold boundLadderEnergy
  have h1 : 0 < n - δ₁ := by linarith
  have h2 : n - δ₁ < n - δ₂ := by linarith
  have hpow : (n - δ₁) ^ p < (n - δ₂) ^ p := rpow_lt_rpow (le_of_lt h1) h2 hp
  have hpos1 : 0 < (n - δ₁) ^ p := rpow_pos_of_pos h1 p
  have hdiv : C / ((n - δ₂) ^ p) < C / ((n - δ₁) ^ p) :=
    div_lt_div_of_pos_left hC hpos1 hpow
  linarith

end QEDCore.Principles.ShellsAndSpectra
