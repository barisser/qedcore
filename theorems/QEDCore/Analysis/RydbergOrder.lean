import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.RydbergOrder

private theorem project {ι : Type} (I : Finset ι) (w g a : ι → ℝ) (B D : ℝ)
    (hw : ∀ i ∈ I, 0 ≤ w i) (hd : 0 < D)
    (hg : ∑ i ∈ I, w i * g i ^ 2 = D)
    (ha : ∑ i ∈ I, w i * (g i * a i) = B) :
    B^2 ≤ D * ∑ i ∈ I, w i * a i ^ 2 := by
  have h : 0 ≤ ∑ i ∈ I, (D^2 * (w i * a i ^ 2) -
      2*D*B * (w i * (g i * a i)) + B^2 * (w i * g i ^ 2)) := by
    apply Finset.sum_nonneg
    intro i hi
    convert mul_nonneg (hw i hi) (sq_nonneg (D*a i - B*g i)) using 1
    ring
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
      ← Finset.mul_sum, ← Finset.mul_sum, ha, hg] at h
  apply le_of_mul_le_mul_left _ hd
  linarith

/-- Population and current have the same projection on the spectator statistic.
The inputs a and b are centered, and the entropy budget is a hypothesis. -/
theorem order_bound {ι : Type} (I : Finset ι)
    (w g a b : ι → ℝ) (P p N M : ℝ)
    (hw : ∀ i ∈ I, 0 ≤ w i) (hp : 0 ≤ P)
    (hd : 0 < N*(N-2)*M+p*(1-p))
    (hg : ∑ i ∈ I, w i * g i ^ 2 = N*(N-2)*M+p*(1-p))
    (ha : ∑ i ∈ I, w i * (g i * a i) = N*M-p*(1-p))
    (hb : ∑ i ∈ I, w i * (g i * b i) = N*M-p*(1-p))
    (budget : P*(∑ i ∈ I, w i * a i ^ 2) + (∑ i ∈ I, w i * b i ^ 2) + p^2
      ≤ P*p*(1-2*p)) :
    (1+P)*(N*M-p*(1-p))^2 ≤ (N*(N-2)*M+p*(1-p))*(P*p*(1-2*p)-p^2) := by
  linarith only [mul_le_mul_of_nonneg_left (project I w g a _ _ hw hd hg ha) hp,
    project I w g b _ _ hw hd hg hb, mul_le_mul_of_nonneg_left budget hd.le]

end QEDCore.RydbergOrder
