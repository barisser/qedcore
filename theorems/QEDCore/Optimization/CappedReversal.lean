import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

namespace QEDCore.ObservableCertificate

/-- A failed sign test forces a minimum quadratic cost and constrains the
direction of the perturbation. Each source with amplitude at most `cap i`
can reduce the margin by at most `loss i * x i`. Choose any positive scale
`t`. The extra squared distances quantify how much it costs to depart
from the clipped adverse direction. No independence hypothesis is needed. -/
theorem capped_reversal {I : Type*} [Fintype I]
    (loss cap x : I → ℝ) (t margin : ℝ) (ht : 0 < t)
    (box : ∀ i, x i ≤ cap i) (flip : margin ≤ ∑ i, loss i * x i) :
    let y := fun i => min (loss i) (t * cap i)
    2 * t * margin + ∑ i, (t * x i - y i) ^ 2 ≤
      t ^ 2 * (∑ i, x i ^ 2) +
        ∑ i, (y i ^ 2 + 2 * t * (loss i - y i) * cap i) := by
  intro y
  have localBound (i : I) :
      2 * t * (loss i * x i) + (t * x i - y i) ^ 2 ≤
      t ^ 2 * x i ^ 2 + (y i ^ 2 + 2 * t * (loss i - y i) * cap i) := by
    have h : 0 ≤ loss i - y i := sub_nonneg.mpr (min_le_left _ _)
    have ht' : 0 ≤ 2 * t := by linarith
    have bound := mul_le_mul_of_nonneg_left (box i) (mul_nonneg ht' h)
    linarith only [bound]
  have total := Finset.sum_le_sum (s := Finset.univ) (fun i _ => localBound i)
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.mul_sum] at total
  exact le_trans (add_le_add_left (mul_le_mul_of_nonneg_left flip (by linarith : 0 ≤ 2 * t)) _) total

end QEDCore.ObservableCertificate
