import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

namespace QEDCore.ObservableCertificate

/-- Aggregate a common allocation before taking extrema. Rows of K describe
the average output per unit input, including mixtures within an input bin.
A signed price w bounds each remaining unit from below. Only the unassigned
part of each output needs that price bound. -/
theorem residual_price {I J : Type*} [Fintype I] [Fintype J]
    (p upper : I → ℝ) (d residual w actual : J → ℝ) (K : I → J → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hr : ∀ j, 0 ≤ residual j)
    (balance : ∀ j, d j = residual j + ∑ i, p i * K i j)
    (cost : ∀ i, ∑ j, K i j * w j ≤ upper i)
    (price : ∀ j, w j ≤ actual j) :
    ∑ j, d j * w j - ∑ i, p i * upper i ≤ ∑ j, residual j * actual j := by
  have h : ∑ j, d j * w j =
      (∑ j, residual j * w j) + ∑ i, p i * ∑ j, K i j * w j := by
    simp_rw [balance, add_mul, Finset.sum_mul, mul_assoc]
    rw [Finset.sum_add_distrib, Finset.sum_comm (s := Finset.univ) (t := Finset.univ)
      (f := fun j i => p i * (K i j * w j))]
    simp_rw [Finset.mul_sum]
  rw [h]
  have a := Finset.sum_le_sum (s := Finset.univ)
    (fun i _ => mul_le_mul_of_nonneg_left (cost i) (hp i))
  have b := Finset.sum_le_sum (s := Finset.univ)
    (fun j _ => mul_le_mul_of_nonneg_left (price j) (hr j))
  linarith

end QEDCore.ObservableCertificate
