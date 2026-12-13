import Mathlib.Algebra.Group.ForwardDiff
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.NormNum

namespace QEDCore.ObservableCertificate

open Finset
open scoped fwdDiff

/-- A difference of two moment-matched mixtures obstructs approximation by
low-degree polynomials. Here the coordinate is the grid index, so a change
of physical origin and spacing can be absorbed into the polynomial. The
tolerances can vary from node to node. -/
theorem difference_obstruction
    (n : ℕ) (f err : ℝ → ℝ) (p : Polynomial ℝ)
    (deg : p.natDegree < n)
    (approx : ∀ k ∈ range (n + 1), |f k - p.eval (k : ℝ)| ≤ err k) :
    |Δ_[(1 : ℝ)]^[n] f 0| ≤
      ∑ k ∈ range (n + 1), (n.choose k : ℝ) * err k := by
  have gone := congrFun (Polynomial.fwdDiff_iter_eq_zero_of_degree_lt deg) (0 : ℝ)
  change Δ_[(1 : ℝ)]^[n] p.eval 0 = 0 at gone
  have expand : Δ_[(1 : ℝ)]^[n] f 0 = Δ_[(1 : ℝ)]^[n] f 0 - Δ_[(1 : ℝ)]^[n] p.eval 0 := by rw [gone, sub_zero]
  rw [expand, fwdDiff_iter_eq_sum_shift,
    fwdDiff_iter_eq_sum_shift, ← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun k hk => ?_)
  simp only [nsmul_eq_mul, mul_one, zero_add, zsmul_eq_mul, ← mul_sub]
  push_cast
  rw [abs_mul, abs_mul]
  simpa using mul_le_mul_of_nonneg_left (approx k hk) (Nat.cast_nonneg (α := ℝ) (n.choose k))

open Polynomial

/-- An algebraic response on an infinite set admits a finite signed contrast
annihilating every polynomial below the chosen order. The test uses a
polynomial identity at zero, which need not lie in the observation set.
Choose the nodes in the set to keep every evaluation in range. -/
theorem algebraic_moment_contrast
    (D : Set ℝ) (hD : D.Infinite) (f : ℝ → ℝ) (a : ℝ) (P : Polynomial ℝ)
    (law : ∀ x ∈ D, (a + x * f x) ^ 2 = P.eval x)
    (gap : a ^ 2 ≠ P.eval 0) (s : Finset ℝ) :
    ∃ y ∈ D, ∃ w : ℝ → ℝ,
      (∀ p : Polynomial ℝ, p.degree < s.card →
        p.eval y = ∑ i ∈ s, p.eval i * w i) ∧
      f y ≠ ∑ i ∈ s, f i * w i := by
  let q := Lagrange.interpolate s id f
  have diff : ∃ y ∈ D, f y ≠ q.eval y := by
    by_contra! agree
    have same : (C a + X * q) ^ 2 = P := by
      apply Polynomial.eq_of_infinite_eval_eq
      apply hD.mono
      intro x hx
      change eval x ((C a + X * q) ^ 2) = P.eval x
      rw [eval_pow, eval_add, eval_C, eval_mul, eval_X, ← agree x hx, law x hx]
    apply gap
    have h := congrArg (eval (0 : ℝ)) same
    simpa using h
  obtain ⟨y, hy, hneq⟩ := diff
  refine ⟨y, hy, fun i => (Lagrange.basis s id i).eval y, ?_, ?_⟩
  · intro p hp
    have h := congrArg (eval y) (Lagrange.eq_interpolate (s := s) (v := id)
      (f := p) (Set.injOn_id _) hp)
    simpa only [Lagrange.interpolate_apply, eval_finsetSum, eval_mul, eval_C, id_eq] using h
  · simpa only [q, Lagrange.interpolate_apply, eval_finsetSum, eval_mul, eval_C] using hneq

end QEDCore.ObservableCertificate
