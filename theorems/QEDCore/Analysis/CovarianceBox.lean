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

/-- The least multiplier bounding every squared residual contrast by
its variance. For positive definite covariance Q this equals rᵀ Q⁻¹ r:
Cauchy-Schwarz gives the bound, with equality in direction Q⁻¹ r.
The definition also allows restricted families of contrasts. -/
def DualLoss {α : Type*} (signal variance : α → ℝ) (loss : ℝ) : Prop :=
  IsLeast {t : ℝ | 0 ≤ t ∧ ∀ w, signal w ^ 2 ≤ t * variance w} loss

/-- A variance comparison on one source controls the inverse loss after
any common pullback (e.g. bin selection and rescaling) and addition of
any unchanged nonnegative variance. No invertibility of the map or
separate source is needed. The residual signal must be the same. -/
theorem transfer {α β : Type*} (signal noise : α → ℝ)
    (pull : α → β) (a b : β → ℝ) {lo hi x y : ℝ}
    (pos : 0 < lo) (lower : lo ≤ 1) (upper : 1 ≤ hi)
    (hn : ∀ w, 0 ≤ noise w)
    (bounds : ∀ v, lo * a v ≤ b v ∧ b v ≤ hi * a v)
    (old : DualLoss signal (fun w => a (pull w) + noise w) x)
    (new : DualLoss signal (fun w => b (pull w) + noise w) y) :
    lo * y ≤ x ∧ x ≤ hi * y := by
  have hx : 0 ≤ x := old.1.1
  have hy : 0 ≤ y := new.1.1
  constructor
  · rw [mul_comm, ← le_div_iff₀ pos]
    refine new.2 ⟨div_nonneg hx pos.le, fun w => ?_⟩
    have h := add_le_add (bounds (pull w)).1
      (mul_le_mul_of_nonneg_right lower (hn w))
    rw [one_mul, ← mul_add] at h
    have step := mul_le_mul_of_nonneg_left h (div_nonneg hx pos.le)
    rw [← mul_assoc, div_mul_cancel₀ _ pos.ne'] at step
    exact (old.1.2 w).trans step
  · refine old.2 ⟨mul_nonneg (zero_le_one.trans upper) hy, fun w => ?_⟩
    have h := add_le_add (bounds (pull w)).2
      (mul_le_mul_of_nonneg_right upper (hn w))
    rw [one_mul, ← mul_add] at h
    have step := mul_le_mul_of_nonneg_left h hy
    rw [← mul_assoc, mul_comm y hi] at step
    exact (new.1.2 w).trans step

end QEDCore.CovarianceBox
