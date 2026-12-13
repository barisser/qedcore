import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

namespace QEDCore.RepeatedPhase
open MeasureTheory Real
noncomputable section

/-- Phases of two readings of a common latent variable. -/
def score (r a b : ℝ) := r * cos (a+b) - (1-r) * cos (a-b)

private lemma cos_int (ν : Measure ℝ) [IsFiniteMeasure ν] (a : ℝ) :
    Integrable (fun z => cos (a+z)) ν :=
  Integrable.of_bound (by fun_prop) 1
    (Filter.Eventually.of_forall fun z => by
      simpa only [Real.norm_eq_abs] using abs_cos_le_one (a+z))

private lemma average (ν : Measure ℝ) [IsFiniteMeasure ν]
    (hs : (∫ z, sin z ∂ν) = 0) (a : ℝ) :
    (∫ z, cos (a+z) ∂ν) = cos a * (∫ z, cos z ∂ν) := by
  have hc : Integrable cos ν := by simpa using cos_int ν 0
  have hi : Integrable sin ν :=
    Integrable.of_bound (by fun_prop) 1
      (Filter.Eventually.of_forall fun z => by
        simpa only [Real.norm_eq_abs] using abs_sin_le_one z)
  simp_rw [cos_add]
  rw [integral_sub (hc.const_mul _) (hi.const_mul _), integral_const_mul,
      integral_const_mul, hs, mul_zero, sub_zero]

private lemma contrast (ν : Measure ℝ) [IsFiniteMeasure ν]
    (hs : (∫ z, sin z ∂ν) = 0) (r a b : ℝ) :
    (∫ z, r * cos (a+z) - (1-r) * cos (b+z) ∂ν) =
      (r * cos a - (1-r) * cos b) * (∫ z, cos z ∂ν) := by
  rw [integral_sub ((cos_int ν a).const_mul _) ((cos_int ν b).const_mul _),
      integral_const_mul, integral_const_mul, average ν hs, average ν hs]
  ring

/-- Recover the side of a threshold on the doubled phase by the sign of
a bounded score. The signal law can be arbitrary. Independent errors of
the same law need only have zero sine moment at this frequency. The
squared gain makes the formula valid even for negative cosine response. -/
theorem repeated_score
    (μ ν : Measure ℝ) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (hs : (∫ z, sin z ∂ν) = 0) (r : ℝ) :
    (∫ x, ∫ a, ∫ b, score r (x+a) (x+b) ∂ν ∂ν ∂μ) =
      (∫ z, cos z ∂ν)^2 * (r * (∫ x, cos (2*x) ∂μ) - (1-r)) := by
  have first (x a : ℝ) :
      (∫ b, score r (x+a) (x+b) ∂ν) =
        (r * cos (2*x+a) - (1-r) * cos (0+a)) * (∫ z, cos z ∂ν) := by
    simp_rw [score, show ∀ b, x+a+(x+b) = 2*x+a+b by intro b; ring,
      show ∀ b, x+a-(x+b) = -(-a+b) by intro b; ring, cos_neg]
    rw [contrast ν hs, cos_neg, zero_add]
  have hc : Integrable (fun x : ℝ => cos (2*x)) μ :=
    Integrable.of_bound (by fun_prop) 1
      (Filter.Eventually.of_forall fun x => by
        simpa only [Real.norm_eq_abs] using abs_cos_le_one (2*x))
  simp_rw [first]
  simp_rw [integral_mul_const, contrast ν hs, cos_zero, mul_one]
  rw [integral_mul_const, integral_sub (hc.const_mul _) (integrable_const _),
    integral_const_mul, integral_const]
  simp only [probReal_univ, one_smul]
  ring

open scoped RealInnerProductSpace
open Finset

/-- A common component of orthogonal errors cannot exceed the variance
of their average. The identity tracks all residual slack. In L² take
centered random variables, with the shared term uncorrelated with each
remainder. This does not assume independence of the remainders. -/
theorem shared_component {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] {ι : Type*} (s : Finset ι) (e : ι → H) (z : H) (v : ℝ)
    (size : ∀ i ∈ s, ‖e i‖ ^ 2 = v)
    (uncorr : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → ⟪e i, e j⟫ = 0)
    (common : ∀ i ∈ s, ⟪e i - z, z⟫ = 0) :
    ‖∑ i ∈ s, (e i - z)‖^2 =
      (s.card : ℝ) * (v - (s.card : ℝ) * ‖z‖^2) := by
  classical
  have cross (i : ι) (hi : i ∈ s) : ⟪e i, z⟫ = ‖z‖^2 := by
    have h := common i hi
    rwa [inner_sub_left, real_inner_self_eq_norm_sq, sub_eq_zero] at h
  have row (i : ι) (hi : i ∈ s) :
      (∑ j ∈ s, ⟪e i - z, e j - z⟫) = v - s.card * ‖z‖^2 := by
    have diag : ∑ j ∈ s, ⟪e i, e j⟫ = v := by
      rw [sum_eq_single_of_mem i hi, real_inner_self_eq_norm_sq, size i hi]
      exact fun j hj h => uncorr i hi j hj (Ne.symm h)
    calc
      _ = ∑ j ∈ s, (⟪e i, e j⟫ - ‖z‖^2) := by
        refine sum_congr rfl fun j hj => ?_
        rw [inner_sub_right, common i hi, sub_zero, inner_sub_left,
          real_inner_comm (e j) z, cross j hj]
      _ = _ := by rw [sum_sub_distrib, diag, sum_const, nsmul_eq_mul]
  rw [← real_inner_self_eq_norm_sq, sum_inner]
  simp_rw [inner_sum]
  rw [sum_congr rfl row, sum_const, nsmul_eq_mul]

/-- Transfer a pointwise quadratic lower envelope to a bound on a
statistic of the average of uncorrelated errors. F is the expected
statistic after integrating out the independent signal at fixed shift.
The error law need not have a density or a bounded support. -/
theorem averaged_test {ι Ω : Type*}
    (s : Finset ι) (hs : 0 < s.card) [MeasurableSpace Ω]
    (μ : Measure Ω) [IsProbabilityMeasure μ] (e : ι → Ω → ℝ) (v : ℝ)
    (hi : ∀ i ∈ s, ∀ j ∈ s, Integrable (fun x => e i x * e j x) μ)
    (diag : ∀ i ∈ s, (∫ x, e i x * e i x ∂μ) = v)
    (off : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → (∫ x, e i x * e j x ∂μ) = 0)
    (F : ℝ → ℝ) (c : ℝ) (lower : ∀ z, c ≤ F z + z^2 / 2)
    (hf : Integrable (fun x => F ((∑ i ∈ s, e i x) / s.card)) μ) :
    c ≤ (∫ x, F ((∑ i ∈ s, e i x) / s.card) ∂μ) + v / (2 * s.card) := by
  classical
  let m : ℝ := s.card
  have pos : 0 < m := by unfold m; exact_mod_cast hs
  let avg : Ω → ℝ := fun x => (∑ i ∈ s, e i x) / m
  have expand : (fun x => avg x ^ 2 / 2) =
      (fun x => (1 / (2 * m^2)) * ∑ i ∈ s, ∑ j ∈ s, e i x * e j x) := by
    ext x
    unfold avg
    simp_rw [← mul_sum, ← sum_mul]
    ring
  have sums := fun i h => integrable_finsetSum s (hi i h)
  have h2 : Integrable (fun x => avg x ^ 2 / 2) μ := by
    rw [expand]
    exact (integrable_finsetSum s sums).const_mul _
  have moment : (∫ x, avg x ^ 2 / 2 ∂μ) = v / (2*m) := by
    rw [expand, integral_const_mul, integral_finsetSum s sums]
    have row (i : ι) (h : i ∈ s) :
        (∫ x, ∑ j ∈ s, e i x * e j x ∂μ) = v := by
      rw [integral_finsetSum s (hi i h), sum_eq_single_of_mem i h, diag i h]
      exact fun j hj hn => off i h j hj (Ne.symm hn)
    rw [sum_congr rfl row, sum_const, nsmul_eq_mul]
    change 1 / (2 * m^2) * (m*v) = _
    field_simp
  have h := integral_mono (integrable_const c) (hf.add h2)
    (fun x => lower (avg x))
  simp only [Pi.add_apply] at h
  rw [integral_add hf h2, moment, integral_const, probReal_univ, one_smul] at h
  exact h

/-- A scalar ambiguity of variance a² lifts to m uncorrelated readings
of variance m a² by adding an independent random permutation of a single
centered spike. The displayed second moment includes the shared variance
a². The common shift and the spike are independent. -/
theorem lift_covariance {ι : Type*} [Fintype ι]
    [DecidableEq ι] [Nonempty ι] (a : ℝ) (i j : ι) :
    let m : ℝ := Fintype.card ι
    let R : ι → ι → ℝ := fun p k => a * (m * (if k = p then 1 else 0) - 1)
    (∑ k, R i k) = 0 ∧
    a^2 + (∑ k, R i k * R j k) / m = if i = j then m*a^2 else 0 := by
  intro m R
  have pos : 0 < m := by
    unfold m
    exact_mod_cast Fintype.card_pos
  have center (p : ι) : ∑ k, R p k = 0 := by
    simp [R, ← mul_sum, sum_sub_distrib, m]
  refine ⟨center i, ?_⟩
  have expand (k : ι) : R i k * R j k =
      (if k = i then a*m*R j k else 0) - a * R j k := by
    by_cases h : k = i <;> simp [R, h]
    ring
  simp_rw [expand]
  rw [sum_sub_distrib, ← mul_sum, center j, mul_zero, sub_zero,
    sum_ite_eq', ite_eq_left (mem_univ i)]
  by_cases h : i = j
  · rw [ite_eq_left h]
    simp only [R, ite_eq_left h]
    field_simp
    ring
  · rw [ite_eq_right h]
    simp only [R, ite_eq_right h]
    field_simp
    ring

end
end QEDCore.RepeatedPhase
