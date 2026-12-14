import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Hadamard addressing, including sectors outside the address code. -/
namespace QEDCore.SquaredSelector
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

noncomputable def weight (W : ι → ι → ℝ) (x : ι → ℝ) (i : ι) : ℝ :=
  ((∑ j, W i j * x j) / (Fintype.card ι : ℝ))^2

theorem partition (W : ι → ι → ℝ)
    (col : ∀ j k, ∑ i, W i j * W i k = if j = k then (Fintype.card ι : ℝ) else 0)
    (x : ι → ℝ) (sign : ∀ j, x j ^ 2 = 1) :
    ∑ i, weight W x i = 1 := by
  have expand (i : ι) : (∑ j, W i j * x j)^2 =
      ∑ j, ∑ k, W i j * W i k * (x j * x k) := by
    rw [sq, sum_mul]
    apply sum_congr rfl
    intro j _
    rw [mul_sum]
    apply sum_congr rfl
    intro k _
    ring
  have diag (j : ι) : (∑ i, ∑ k, W i j * W i k * (x j * x k)) =
      (Fintype.card ι : ℝ) := by
    rw [sum_comm]
    simp_rw [← sum_mul, col]
    simp [ite_mul, ← sq, sign]
  have nz : (Fintype.card ι : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  unfold weight
  simp_rw [div_pow, expand, div_eq_mul_inv]
  rw [← sum_mul, sum_comm]
  simp_rw [diag]
  simp [sq]
  field_simp

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Simultaneous exact routing and full-space contractivity. The vectors
can be values of different noncommuting contractions on the same input. -/
theorem select (W : ι → ι → ℝ)
    (row : ∀ j k, ∑ i, W j i * W k i = if j = k then (Fintype.card ι : ℝ) else 0)
    (col : ∀ j k, ∑ i, W i j * W i k = if j = k then (Fintype.card ι : ℝ) else 0)
    (v : ι → E) (R : ℝ) (bound : ∀ i, ‖v i‖ ≤ R) :
    (∀ j, ∑ i, weight W (W j) i • v i = v j) ∧
    (∀ x : ι → ℝ, (∀ j, x j ^ 2 = 1) → ‖∑ i, weight W x i • v i‖ ≤ R) := by
  constructor
  · intro j
    have nz : (Fintype.card ι : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
    simp [weight, row, ite_div, nz, apply_ite (fun z : ℝ => z^2), ite_smul]
  · intro x hx
    apply (norm_sum_le _ _).trans
    calc
      _ ≤ ∑ i, weight W x i * R := by
        apply sum_le_sum
        intro i _
        have pos : 0 ≤ weight W x i := sq_nonneg _
        rw [norm_smul, Real.norm_of_nonneg pos]
        exact mul_le_mul_of_nonneg_left (bound i) pos
      _ = R := by rw [← sum_mul, partition W col x hx, one_mul]

end QEDCore.SquaredSelector
