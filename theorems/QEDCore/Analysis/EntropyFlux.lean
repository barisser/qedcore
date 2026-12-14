import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A directed cut certificate for entropy production. The index can include
both the state and the transition label, so parallel edges are allowed. -/
namespace QEDCore.EntropyFlux
open Finset

private theorem tilt (x y a : ℝ) (hx : 0 < x) (hy : 0 < y) (ha : 0 < a) :
    Real.log a * x - (a - 1) * y + (x - y) ≤ x * Real.log (x / y) := by
  have h := Real.log_le_sub_one_of_pos (div_pos (mul_pos ha hy) hx)
  rw [Real.log_div (mul_pos ha hy).ne' hx.ne', Real.log_mul ha.ne' hy.ne'] at h
  have h' := (le_div_iff₀ hx).mp (show Real.log a + Real.log y - Real.log x + 1 ≤
      a * y / x by linarith)
  rw [Real.log_div hx.ne' hy.ne']
  linarith

/-- Bound the entire entropy production using only forward and reverse
mass on a selected set of directed edges. No reversibility is needed. -/
theorem directed_cut {ι : Type*} (s : Finset ι)
    (cut : ι → Prop) [DecidablePred cut] (x y : ι → ℝ)
    (hx : ∀ i ∈ s, 0 < x i) (hy : ∀ i ∈ s, 0 < y i)
    (balance : ∑ i ∈ s, x i = ∑ i ∈ s, y i)
    (a : ℝ) (ha : 0 < a) :
    Real.log a * (∑ i ∈ s with cut i, x i) - (a - 1) * (∑ i ∈ s with cut i, y i)
      ≤ ∑ i ∈ s, x i * Real.log (x i / y i) := by
  rw [sum_filter, sum_filter, mul_sum, mul_sum, ← sum_sub_distrib]
  have zero : ∑ i ∈ s, (x i - y i) = 0 := by rw [sum_sub_distrib, balance, sub_self]
  conv_lhs => rw [← add_zero (∑ i ∈ s, _)]
  conv_lhs => rhs; rw [← zero]
  rw [← sum_add_distrib]
  apply sum_le_sum
  intro i hi
  by_cases h : cut i
  · simpa [h] using tilt (x i) (y i) a (hx i hi) (hy i hi) ha
  · simpa [h] using tilt (x i) (y i) 1 (hx i hi) (hy i hi) one_pos

end QEDCore.EntropyFlux
