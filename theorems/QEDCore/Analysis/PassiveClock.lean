import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

namespace QEDCore.PassiveClock
open NormedSpace

variable {A : Type*} [NormedRing A] [NormedAlgebra ℝ A] [CompleteSpace A] [NormedAlgebra ℚ A]

/-- At the half-turn the clock propagator exchanges opposite rank spaces.
K is the real skew generator after the phase change by rank. -/
theorem mirror (K Z X : A)
    (hz : K * Z - Z * K = (2 : ℝ) • X)
    (hx : K * X - X * K = (-2 : ℝ) • Z) :
    let U := exp ((Real.pi / 2) • K)
    U * Z = -(Z * U) := by
  let F := fun t : ℝ => Real.cos (2*t) • Z + Real.sin (2*t) • X
  have df (t : ℝ) : HasDerivAt F (K * F t - F t * K) t := by
    have ht : HasDerivAt (fun u : ℝ => 2*u) 2 t := by
      simpa using (hasDerivAt_id' t).const_mul 2
    have eq : K * F t - F t * K =
        (-Real.sin (2*t) * 2) • Z + (Real.cos (2*t) * 2) • X := by
      unfold F
      rw [mul_add, add_mul, mul_smul_comm, mul_smul_comm, smul_mul_assoc,
          smul_mul_assoc, add_sub_add_comm, ← smul_sub, ← smul_sub, hz, hx,
          smul_smul, smul_smul, mul_neg, neg_mul, add_comm]
    rw [eq]
    exact (ht.cos.smul_const Z).add (ht.sin.smul_const X)
  let G := fun t : ℝ => exp (t • (-K)) * F t * exp (t • K)
  have dg (t : ℝ) : HasDerivAt G 0 t := by
    have h := ((hasDerivAt_exp_smul_const (-K) t).mul (df t)).mul
      (hasDerivAt_exp_smul_const' K t)
    simp only [Pi.mul_apply, mul_neg, neg_mul, mul_sub, add_mul, sub_mul, mul_assoc] at h
    simp [sub_eq_add_neg, add_comm, add_left_comm] at h
    simp only [G, mul_assoc, smul_neg]
    exact h
  have h := is_const_of_deriv_eq_zero (fun t => (dg t).differentiableAt)
    (fun t => (dg t).deriv) (0 : ℝ) (Real.pi/2)
  have hp : 2 * (Real.pi/2) = Real.pi := by ring
  simp [G, F, hp, Real.cos_pi, Real.sin_pi] at h
  have e := congrArg (fun y => exp ((Real.pi/2) • K) * y) h
  dsimp at e ⊢
  rw [mul_neg, ← mul_assoc, ← mul_assoc, ← exp_add_of_commute
    (Commute.refl _).neg_right, add_neg_cancel, exp_zero, one_mul] at e
  exact e

open Finset

/-- Exact diagonal of the up/down commutator. At p=0 the creation
move contributes half the bulk weight and changes the first spin. -/
theorem balance (m : ℕ) (n : ℕ → ℝ) :
    (m:ℝ)*(m+1)/2 * (1 - 2*n 1) +
    (∑ p ∈ range m, ((m:ℝ)*(m+1) - (p+1)*(p+2)) * (n (p+1) - n (p+2))) =
    (m:ℝ)*(m+1)/2 - 2 * ∑ p ∈ range m, ((p:ℝ)+1)*n (p+1) := by
  suffices h : ∀ (j : ℕ) (c : ℝ), c/2 * (1 - 2*n 1) +
      (∑ p ∈ range j, (c - ((p:ℝ)+1)*(p+2)) * (n (p+1) - n (p+2))) =
      c/2 - 2 * (∑ p ∈ range j, ((p:ℝ)+1)*n (p+1)) -
      (c - (j:ℝ)*(j+1))*n (j+1) by
    simpa using h m ((m:ℝ)*(m+1))
  intro j c
  induction j with
  | zero => simp; ring
  | succ j ih =>
    rw [sum_range_succ, sum_range_succ, ← add_assoc, ih]
    push_cast
    ring

/-- Gibbs detailed balance for the transitions of a lowering operator.
w is the forward spectral weight, δ the dimensionless energy change.
A negative weighted mean gives an exponential occupancy bound. -/
theorem thermal {ι : Type*} (s : Finset ι)
    (w δ : ι → ℝ) (g : ℝ) (hw : ∀ i ∈ s, 0 ≤ w i)
    (reverse : ∑ i ∈ s, w i * Real.exp (-δ i) = 1 - ∑ i ∈ s, w i)
    (drift : (∑ i ∈ s, w i * δ i) ≤ -g * ∑ i ∈ s, w i) :
    (1 + Real.exp g) * (∑ i ∈ s, w i) ≤ 1 := by
  have term (i) (hi : i ∈ s) :
      w i * (Real.exp g * ((-δ i - g) + 1)) ≤ w i * Real.exp (-δ i) := by
    apply mul_le_mul_of_nonneg_left _ (hw i hi)
    have h := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (-δ i - g))
      (Real.exp_pos g).le
    rwa [← Real.exp_add, show g + (-δ i - g) = -δ i by ring] at h
  have h := sum_le_sum term
  rw [reverse] at h
  have e (i : ι) : w i * (Real.exp g * ((-δ i - g) + 1)) =
      Real.exp g * ((1-g) * w i - w i * δ i) := by ring
  simp_rw [e] at h
  rw [← mul_sum, sum_sub_distrib, ← mul_sum] at h
  nlinarith [mul_le_mul_of_nonneg_left drift (Real.exp_pos g).le]

end QEDCore.PassiveClock
