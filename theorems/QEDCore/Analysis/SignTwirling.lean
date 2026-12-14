import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic

/-! Independent sign averaging of arbitrary bilinear cross terms. -/
namespace QEDCore.SignTwirling
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def character (s : Finset ι) (x : ι → Bool) : ℝ :=
  ∏ i ∈ s, if x i then (-1 : ℝ) else 1

def flip (i : ι) (x : ι → Bool) : ι → Bool :=
  fun j => if j = i then !(x j) else x j

omit [Fintype ι] in
private theorem flip_char (s : Finset ι) (x : ι → Bool) (i : ι) :
    character s (flip i x) = if i ∈ s then -character s x else character s x := by
  unfold character
  by_cases h : i ∈ s
  · rw [ite_eq_left h, ← mul_prod_erase _ _ h, ← mul_prod_erase s (fun j => if x j then (-1 : ℝ) else 1) h]
    have he : (∏ j ∈ s.erase i, if flip i x j then (-1 : ℝ) else 1) =
        ∏ j ∈ s.erase i, if x j then (-1 : ℝ) else 1 := by
      apply prod_congr rfl
      intro j hj
      simp [flip, (mem_erase.mp hj).1]
    rw [he]
    cases hx : x i <;> simp [flip,hx]
  · rw [ite_eq_right h]
    apply prod_congr rfl
    intro j hj
    have hj' : j ≠ i := fun e => h (e ▸ hj)
    simp [flip,hj']

private theorem off_diag (s t : Finset ι) (i : ι) (hs : i ∈ s) (ht : i ∉ t) :
    ∑ x : ι → Bool, character s x * character t x = 0 := by
  have inv : Function.Involutive (flip i) := by
    intro x
    funext j
    by_cases h : j = i <;> simp [flip,h]
  have eq := Equiv.sum_comp (inv.toPerm) (fun x => character s x * character t x)
  change (∑ x, character s (flip i x) * character t (flip i x)) = _ at eq
  simp only [flip_char, hs, ht, ite_true, ite_false, neg_mul, sum_neg_distrib] at eq
  exact neg_eq_self.mp eq

theorem orthogonality (s t : Finset ι) :
    ∑ x : ι → Bool, character s x * character t x =
      if s = t then (Fintype.card (ι → Bool) : ℝ) else 0 := by
  by_cases h : s = t
  · subst t
    simp only [ite_true]
    have sq (x : ι → Bool) : character s x * character s x = 1 := by
      unfold character
      rw [← prod_mul_distrib]
      apply prod_eq_one
      intro j _
      cases x j <;> simp
    simp [sq]
  · rw [ite_eq_right h]
    by_cases sub : s ⊆ t
    · obtain ⟨i, hi, hn⟩ := not_subset.mp (show ¬t ⊆ s from fun k => h (Subset.antisymm sub k))
      simpa only [mul_comm] using off_diag t s i hi hn
    · obtain ⟨i, hi, hn⟩ := not_subset.mp sub
      exact off_diag s t i hi hn

/-- The coefficients can encode any real component of an operator block.
There is no symmetry or positivity condition on them. -/
theorem diagonal_average (terms : Finset (Finset ι))
    (a : Finset ι → Finset ι → ℝ) :
    (∑ x : ι → Bool, ∑ s ∈ terms, ∑ t ∈ terms, character s x * character t x * a s t) =
      (Fintype.card (ι → Bool) : ℝ) * ∑ s ∈ terms, a s s := by
  rw [sum_comm, mul_sum]
  apply sum_congr rfl
  intro s hs
  rw [sum_comm]
  simp_rw [← sum_mul, orthogonality]
  simp [ite_mul, hs]

end QEDCore.SignTwirling
