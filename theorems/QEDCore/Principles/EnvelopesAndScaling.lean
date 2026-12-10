import Mathlib.Basic.Real.Basic
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Topology.Instances.Real.Lemmas

/-!
# Mathematical Principle Module: Envelopes, Two-Channel Floors & Scale-Invariant Transport (`QEDCore.Principles.EnvelopesAndScaling`)

Domain-agnostic theorems governing:
1. **Scale-Invariant Inverse-Temperature Transport & Activation (`y(T) = a + b g(T_ref / T)`):**
   Cooling monotonicity, finite high-temperature collision/melt asymptotes, global non-singularity,
   and formal pathology proofs ruling out parabolic high-`T` turnovers and VFT finite-`T` poles —
   unifying glass-forming melts, organic molecular liquids, and Arrhenius/Eyring chemical kinetics.
2. **Additive Two-Channel Floor & Strict Upper-Envelope Tightening:**
   Universal lower-bound guarantees for parallel floor + excess channels (Ioffe–Regel + Peierls
   phonon transport, BCS-locked softplus gap laws, parallel catalytic pathways) and transitive
   strict upper-bound sharpening (superconducting `Tc/ω₂` bounds, nuclear drip corridors).
-/

namespace QEDCore.Principles.EnvelopesAndScaling

open Real Filter Topology

/-- Universal affine inverse-temperature transport/activation law `y(T) = a + b * g(T_ref / T)`. -/
noncomputable def affineTransportT (a b T_ref : ℝ) (g : ℝ → ℝ) (T : ℝ) : ℝ :=
  a + b * g (T_ref / T)

/-- **Strict Cooling Monotonicity Theorem:**
    If `b > 0`, `T_ref > 0`, and `g` is strictly increasing on `(0, ∞)`, then
    `T ↦ a + b * g(T_ref / T)` is strictly decreasing on `(0, ∞)`. -/
theorem transport_strictAnti_in_T (a b T_ref : ℝ) (g : ℝ → ℝ)
    (hb : 0 < b) (hTr : 0 < T_ref) (hg : StrictMonoOn g (Set.Ioi 0)) :
    StrictAntiOn (affineTransportT a b T_ref g) (Set.Ioi 0) := by
  intro T₁ hT₁ T₂ hT₂ hlt
  unfold affineTransportT
  have hx₂ : 0 < T_ref / T₂ := div_pos hTr hT₂
  have hx₁ : 0 < T_ref / T₁ := div_pos hTr hT₁
  have hdiv : T_ref / T₂ < T_ref / T₁ := div_lt_div_of_pos_left hTr hT₁ hlt
  have hglt : g (T_ref / T₂) < g (T_ref / T₁) := hg hx₂ hx₁ hdiv
  nlinarith

/-- **Finite High-Temperature Melt / Collision Limit Theorem (`T → ∞`):**
    If `g(x) → L₀` as `x → 0⁺`, then `a + b * g(T_ref / T) → a + b * L₀` as `T → ∞`. -/
theorem transport_high_T_limit (a b T_ref L₀ : ℝ) (g : ℝ → ℝ)
    (hTr : 0 < T_ref) (hg : Tendsto g (nhdsWithin 0 (Set.Ioi 0)) (nhds L₀)) :
    Tendsto (affineTransportT a b T_ref g) atTop (nhds (a + b * L₀)) := by
  unfold affineTransportT
  have hratio : Tendsto (fun T : ℝ => T_ref / T) atTop (nhdsWithin 0 (Set.Ioi 0)) := by
    rw [tendsto_nhdsWithin_iff]
    refine ⟨?_, ?_⟩
    · simpa [div_eq_mul_inv] using tendsto_inv_atTop_zero.const_mul T_ref
    · filter_upwards [eventually_gt_atTop (0 : ℝ)] with T hT
      exact div_pos hTr hT
  have hcomp : Tendsto (fun T : ℝ => g (T_ref / T)) atTop (nhds L₀) := hg.comp hratio
  exact tendsto_const_nhds.add (hcomp.const_mul b)

/-- **Global Non-Singularity Theorem (`T > 0`):**
    If `g` is continuous on `(0, ∞)`, then `T ↦ a + b * g(T_ref / T)` has zero finite-`T` poles. -/
theorem transport_continuous_no_finite_T_pole (a b T_ref : ℝ) (g : ℝ → ℝ)
    (hTr : 0 < T_ref) (hg : ContinuousOn g (Set.Ioi 0)) :
    ContinuousOn (affineTransportT a b T_ref g) (Set.Ioi 0) := by
  unfold affineTransportT
  have hdiv_cont : ContinuousOn (fun T : ℝ => T_ref / T) (Set.Ioi 0) :=
    continuousOn_const.div continuousOn_id (fun T hT => ne_of_gt hT)
  have hmaps : Set.MapsTo (fun T : ℝ => T_ref / T) (Set.Ioi 0) (Set.Ioi 0) :=
    fun T hT => div_pos hTr hT
  exact continuousOn_const.add (continuousOn_const.mul (hg.comp hdiv_cont hmaps))

/-- **Parabolic High-T Monotonicity Violation Pathology Theorem:**
    For any `b > 0` and onset `c > 0`, `a + b * (x - c)²` strictly violates cooling monotonicity on `0 < x₁ < x₂ < c`. -/
theorem parabolic_violates_high_T_monotonicity (a b c x₁ x₂ : ℝ)
    (hb : 0 < b) (h1 : x₁ < x₂) (h2 : x₂ < c) :
    a + b * (x₂ - c) ^ 2 < a + b * (x₁ - c) ^ 2 := by
  have hdiff : (x₁ - c) ^ 2 - (x₂ - c) ^ 2 = (x₂ - x₁) * ((c - x₁) + (c - x₂)) := by ring
  have hpos : 0 < (x₂ - x₁) * ((c - x₁) + (c - x₂)) := by
    have ha : 0 < x₂ - x₁ := by linarith
    have hb' : 0 < (c - x₁) + (c - x₂) := by linarith
    exact mul_pos ha hb'
  nlinarith

/-- **VFT Finite-Temperature Pole Pathology Theorem (`T → T₀⁺`):**
    For any `T_ref > 0, c > 0`, `(T_ref / T) / (1 - c * (T_ref / T)) → +∞` at finite `T₀ = c * T_ref > 0`. -/
theorem vft_diverges_at_finite_T0 (T_ref c : ℝ) (hTr : 0 < T_ref) (hc : 0 < c) :
    Tendsto (fun T : ℝ => (T_ref / T) / (1 - c * (T_ref / T)))
      (nhdsWithin (c * T_ref) (Set.Ioi (c * T_ref))) atTop := by
  have hT0 : 0 < c * T_ref := mul_pos hc hTr
  have hcongr : ∀ᶠ T in nhdsWithin (c * T_ref) (Set.Ioi (c * T_ref)),
      (T_ref / T) / (1 - c * (T_ref / T)) = T_ref / (T - c * T_ref) := by
    filter_upwards [self_mem_nhdsWithin] with T hT
    have hTpos : 0 < T := lt_trans hT0 hT
    have hTne : T ≠ 0 := ne_of_gt hTpos
    have hdne : T - c * T_ref ≠ 0 := ne_of_gt (sub_pos.mpr hT)
    field_simp [hTne, hdne]
  rw [tendsto_congr' hcongr]
  have hsub : Tendsto (fun T : ℝ => T - c * T_ref)
      (nhdsWithin (c * T_ref) (Set.Ioi (c * T_ref))) (nhdsWithin 0 (Set.Ioi 0)) := by
    rw [tendsto_nhdsWithin_iff]
    refine ⟨?_, ?_⟩
    · have h1 : Tendsto (fun T : ℝ => T - c * T_ref) (nhds (c * T_ref)) (nhds (c * T_ref - c * T_ref)) :=
        (continuous_id.sub continuous_const).tendsto (c * T_ref)
      simpa using h1.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with T hT
      exact sub_pos.mpr (Set.mem_Ioi.mp hT)
  have hinv : Tendsto (fun T : ℝ => (T - c * T_ref)⁻¹)
      (nhdsWithin (c * T_ref) (Set.Ioi (c * T_ref))) atTop :=
    tendsto_inv_nhdsGT_zero.comp hsub
  simpa [div_eq_mul_inv] using Tendsto.const_mul_atTop hTr hinv

/-- **Universal Two-Channel Additive Floor Guarantee:**
    Whenever a physical floor channel `f_min > 0` operates in parallel with a strictly positive
    propagating/activated channel `g_val > 0`, the total observable strictly exceeds `f_min`
    and can never underflow to zero or negative values. -/
theorem two_channel_strictly_above_floor (f_min g_val : ℝ) (hf : 0 < f_min) (hg : 0 < g_val) :
    f_min < f_min + g_val ∧ 0 < f_min + g_val := by
  constructor <;> linarith

/-- **Universal Strict Upper-Envelope Tightening Theorem:**
    If an observable `y(x)` is bounded by `E₁(x)` across regime `S` and `E₁(x) < E₂(x)` on `S`,
    then `E₁` strictly sharpens the classical ceiling `E₂` while preserving 100% coverage on `S`. -/
theorem strict_envelope_tightening {α : Type*} (y E₁ E₂ : α → ℝ) (S : Set α)
    (hcov : ∀ x ∈ S, y x ≤ E₁ x) (htight : ∀ x ∈ S, E₁ x < E₂ x) :
    ∀ x ∈ S, y x < E₂ x := by
  intro x hx
  exact lt_of_le_of_lt (hcov x hx) (htight x hx)

end QEDCore.Principles.EnvelopesAndScaling
