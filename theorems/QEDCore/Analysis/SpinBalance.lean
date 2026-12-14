import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.SpinBalance

/-- Directed spectral transitions weighted by squared jump amplitudes.
The variables u and v are the square roots of the source and target
populations. Zero sources need no logarithm. -/
theorem flow {ι : Type} (E : Finset ι)
    (u v w s : ι → ℝ) (hw : ∀ i ∈ E, 0 ≤ w i)
    (ratio : ∀ i ∈ E, u i = 0 ∨ v i = u i * Real.exp (-s i))
    (stationary : ∑ i ∈ E, w i * (2 * u i ^ 2 * s i) = 0) :
    (∑ i ∈ E, w i * (u i - v i)^2) ≤ ∑ i ∈ E, w i * (v i ^ 2 - u i ^ 2) := by
  have h : (∑ i ∈ E, w i * (u i - v i)^2) ≤
      ∑ i ∈ E, (w i * (v i ^ 2 - u i ^ 2) + w i * (2 * u i ^ 2 * s i)) := by
    apply Finset.sum_le_sum
    intro i hi
    rw [← mul_add]
    apply mul_le_mul_of_nonneg_left _ (hw i hi)
    rcases ratio i hi with hz|hr
    · simp [hz]
    · rw [hr]
      nlinarith [mul_le_mul_of_nonneg_left (Real.add_one_le_exp (-s i)) (sq_nonneg (u i))]
  rwa [Finset.sum_add_distrib, stationary, add_zero] at h

/-- Scalar endpoint after the spin commutator estimates, in units with
field and coupling difference both equal to one. -/
theorem spin_bound (d m y t a b : ℝ)
    (balance : d * (1-m) = y - 2*t)
    (budget : a + b ≤ 4*m) (hy : y^2 ≤ a) (ht : t^2 ≤ a) (hu : t^2 ≤ b) :
    (d * (1-m))^2 ≤ 18*m := by
  rw [balance]
  nlinarith [sq_nonneg (y+t)]

end QEDCore.SpinBalance
