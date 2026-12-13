import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith

namespace QEDCore.CovarianceBox
open Finset

noncomputable def form {ι : Type*} [Fintype ι] (c : ι → ι → ℝ) (v : ι → ℝ) :=
  ∑ i, ∑ j, c i j * (v i * v j)

/-- Exact maximum for a fixed contrast over an entrywise uncertainty box.
When the centers and radii are symmetric the exhibited maximizer is
symmetric as well. Zero radii can keep diagonal entries fixed. -/
theorem maximum {ι : Type*} [Fintype ι]
    (c r : ι → ι → ℝ) (v : ι → ℝ) (hr : ∀ i j, 0 ≤ r i j) :
    IsGreatest {t : ℝ | ∃ k : ι → ι → ℝ,
        (∀ i j, |k i j - c i j| ≤ r i j) ∧ t = form k v}
      (form c v + form r (fun i => |v i|)) := by
  constructor
  · let k := fun i j => c i j + if 0 ≤ v i * v j then r i j else -r i j
    refine ⟨k, ?_, ?_⟩
    · intro i j
      simp only [k, add_sub_cancel_left]
      split <;> simp [abs_of_nonneg (hr i j)]
    · unfold form
      rw [← sum_add_distrib]
      refine sum_congr rfl fun i _ => ?_
      rw [← sum_add_distrib]
      refine sum_congr rfl fun j _ => ?_
      rw [← abs_mul]
      dsimp [k]
      split
      next h => rw [abs_of_nonneg h, add_mul]
      next h => rw [abs_of_neg (lt_of_not_ge h), add_mul, neg_mul, mul_neg]
  · rintro _ ⟨k, hk, rfl⟩
    unfold form
    rw [← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    rw [← sum_add_distrib]
    refine sum_le_sum fun j _ => ?_
    rw [← abs_mul]
    have h := (le_abs_self ((k i j - c i j) * (v i * v j))).trans
      (by rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hk i j) (abs_nonneg _)
        : |(k i j - c i j) * (v i * v j)| ≤ r i j * |v i * v j|)
    rw [sub_mul] at h
    exact sub_le_iff_le_add'.mp h

end QEDCore.CovarianceBox
