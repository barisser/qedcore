import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Tactic.Ring

namespace QEDCore.GaussianContrast
open MeasureTheory ProbabilityTheory Finset
noncomputable section
set_option maxHeartbeats 800000

/-- Likelihood of a unit-variance location shift relative to the unshifted normal. -/
def tilt (u x : ℝ) := Real.exp (u * x - u ^ 2 / 2)

private lemma pair_eq (u v x : ℝ) :
    tilt u x * tilt v x =
    Real.exp (-(u ^ 2 + v ^ 2) / 2) * Real.exp ((u + v) * x) := by
  unfold tilt
  rw [← Real.exp_add, ← Real.exp_add]
  congr 1
  ring

private lemma pair_int (u v : ℝ) :
    Integrable (fun x => tilt u x * tilt v x) (gaussianReal 0 1) := by
  simp_rw [pair_eq]
  exact (integrable_exp_mul_gaussianReal _).const_mul _

private lemma pair_mean (u v : ℝ) :
    (∫ x, tilt u x * tilt v x ∂gaussianReal 0 1) = Real.exp (u * v) := by
  simp_rw [pair_eq]
  rw [integral_const_mul]
  have h := congrFun (mgf_fun_id_gaussianReal (μ := 0) (v := 1)) (u + v)
  unfold mgf at h
  simp only [zero_mul, zero_add, NNReal.coe_one, one_mul] at h
  rw [h, ← Real.exp_add]
  congr 1
  ring

/-- Exact squared likelihood contrast of two finite mixtures in a standard
Gaussian channel. Signed coefficients need no positivity or normalization.
The nonnegative series makes matched moments disappear before rounding. -/
theorem likelihood_series {ι : Type*} (s : Finset ι) (w u : ι → ℝ) :
    HasSum (fun n : ℕ => (∑ i ∈ s, w i * u i ^ n) ^ 2 / n.factorial)
      (∫ x, (∑ i ∈ s, w i * tilt (u i) x) ^ 2 ∂gaussianReal 0 1) := by
  have sq (f : ι → ℝ) :
      (∑ i ∈ s, w i * f i) ^ 2 =
        ∑ i ∈ s, ∑ j ∈ s, (w i * w j) * (f i * f j) := by
    rw [pow_two, sum_mul]
    refine sum_congr rfl fun i _ => ?_
    rw [mul_sum]
    exact sum_congr rfl fun j _ => by ring
  have int (i : ι) (_ : i ∈ s) (j : ι) (_ : j ∈ s) :
      Integrable (fun x => (w i * w j) * (tilt (u i) x * tilt (u j) x))
        (gaussianReal 0 1) := (pair_int _ _).const_mul _
  have gram : (∫ x, (∑ i ∈ s, w i * tilt (u i) x) ^ 2 ∂gaussianReal 0 1) =
      ∑ i ∈ s, ∑ j ∈ s, w i * w j * Real.exp (u i * u j) := by
    simp_rw [fun x => sq (fun i => tilt (u i) x)]
    rw [integral_finsetSum s (fun i hi => integrable_finsetSum s (int i hi))]
    refine sum_congr rfl fun i hi => ?_
    rw [integral_finsetSum s (int i hi)]
    simp_rw [integral_const_mul, pair_mean]
  rw [gram]
  have series (i j : ι) : HasSum
      (fun n : ℕ => w i * w j * (u i ^ n * u j ^ n) / n.factorial)
      (w i * w j * Real.exp (u i * u j)) := by
    rw [Real.exp_eq_exp_ℝ]
    simpa only [mul_pow, mul_div_assoc] using
      (NormedSpace.expSeries_div_hasSum_exp (u i * u j)).mul_left (w i * w j)
  simp_rw [fun n : ℕ => sq (fun i => u i ^ n), sum_div]
  exact hasSum_sum fun i _ => hasSum_sum fun j _ => series i j

end
end QEDCore.GaussianContrast
