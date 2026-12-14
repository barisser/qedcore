import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.PolarizationStability

/-- A supporting plane at (v,1-v²) for the entropy-rate integrand in
excitation u and squared length s. No interior assumption on s at t<1. -/
theorem support (u v s t : ℝ)
    (ht : 0 ≤ t) (ht' : t < 1) (hs : s ≤ 1) :
    (s - 1 + 2*u*v - v^2)/(1-t*(1-v^2)) ≤
    (u^2+s-1)/(1-t*s) := by
  have hd : 0 < 1-t*s := by nlinarith
  have he : 0 < 1-t*(1-v^2) := by nlinarith [mul_nonneg ht (sq_nonneg v)]
  have hn := add_nonneg (sq_nonneg (u*(1-t*(1-v^2))-v*(1-t*s)))
    (mul_nonneg (mul_nonneg ht (sub_nonneg.mpr ht'.le)) (sq_nonneg (s-(1-v^2))))
  rw [div_le_div_iff₀ he hd]
  apply le_of_mul_le_mul_left _ he
  linarith only [hn]

/-- Finite weighted form of the integrated supporting-plane argument.
S is the squared effective Bloch length, including the squared transverse
block coherence. H is any upper bound on the integrated entropy rate. -/
theorem average {ι : Type} (I : Finset ι)
    (w u S F : ι → ℝ) (g v H : ℝ)
    (hw : ∀ i ∈ I, 0 ≤ w i) (norm : ∑ i ∈ I, w i = 1)
    (mean : ∑ i ∈ I, w i * u i = v)
    (plane : ∀ i ∈ I, g * (S i - 1 + 2*u i*v - v^2) ≤ 2 * F i)
    (entropy : ∑ i ∈ I, w i * F i ≤ H) :
    g * ((∑ i ∈ I, w i * S i) - 1 + v^2) ≤ 2 * H := by
  have h := Finset.sum_le_sum (s := I) fun i hi =>
    mul_le_mul_of_nonneg_left (plane i hi) (hw i hi)
  simp only [mul_add, mul_sub, mul_one, Finset.sum_sub_distrib, Finset.sum_add_distrib] at h
  have h1 : ∀ i, w i * (g * S i) = g * (w i * S i) := by intro; ring
  have h2 : ∀ i, w i * (g * (2 * u i * v)) = (g * 2 * v) * (w i * u i) := by intro; ring
  have h3 : ∀ i, w i * (2 * F i) = 2 * (w i * F i) := by intro; ring
  simp only [h1,h2,h3,← Finset.mul_sum,← Finset.sum_mul,mean,norm] at h
  linarith

/-- Mean-square power P, mean-square coherence C and polarization variance V. -/
theorem penalty (m C P V : ℝ)
    (hp : 0 ≤ P)
    (h : C + V ≤ 2*m*(1-m)) (balance : (1-m)^2 ≤ P*C) :
    (1-m) + P*V ≤ (1-m)*(1+2*P)*m := by
  linarith only [mul_le_mul_of_nonneg_left h hp, balance]

end QEDCore.PolarizationStability
