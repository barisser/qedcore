import Mathlib.Basic.Real.Basic
import Mathlib.LinearAlgebra.Basis.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

/-!
# Observable bounds from approximate moment constraints

A dual witness proposes coefficients for a finite collection of constraint observables.
Bound the corrected observable in the ambient order (pointwise for functions, or in
a suitable operator order). Each moment tolerance costs its coefficient's absolute
value times the tolerance. The expectation can represent any feasible state.
-/

namespace QEDCore.ObservableCertificate

open Finset

variable {V ι : Type*} [AddCommGroup V] [Module ℝ V] [Preorder V]

/-- A two-sided dual certificate for an observable under noisy moment constraints.
The reference observable has expectation one. Only the listed constraints are used. -/
@[trunk_theorem] theorem moment_interval (E : V →ₗ[ℝ] ℝ) (hE : Monotone E)
    (unit obs : V) (hu : E unit = 1) (s : Finset ι) (g : ι → V)
    (a target tol : ι → ℝ) (lo hi : ℝ)
    (hm : ∀ i ∈ s, |E (g i) - target i| ≤ tol i)
    (hl : lo • unit ≤ obs - ∑ i ∈ s, a i • g i)
    (hh : obs - ∑ i ∈ s, a i • g i ≤ hi • unit) :
    lo + ∑ i ∈ s, a i * target i - ∑ i ∈ s, |a i| * tol i ≤ E obs ∧
    E obs ≤ hi + ∑ i ∈ s, a i * target i + ∑ i ∈ s, |a i| * tol i := by
  have lower := hE hl
  have upper := hE hh
  simp only [map_sub, map_sum, map_smul, smul_eq_mul, hu, mul_one] at lower upper
  have err : |∑ i ∈ s, a i * E (g i) - ∑ i ∈ s, a i * target i| ≤
      ∑ i ∈ s, |a i| * tol i := by
    rw [← sum_sub_distrib]
    calc
      _ ≤ ∑ i ∈ s, |a i * E (g i) - a i * target i| := abs_sum_le_sum_abs _ _
      _ ≤ _ := sum_le_sum fun i hi' => by
        rw [← mul_sub, abs_mul]
        exact mul_le_mul_of_nonneg_left (hm i hi') (abs_nonneg _)
  obtain ⟨el, eu⟩ := abs_le.mp err
  constructor <;> linarith

end QEDCore.ObservableCertificate
