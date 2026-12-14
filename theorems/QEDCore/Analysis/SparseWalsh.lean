import Mathlib.Algebra.Group.AddChar
import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset

namespace QEDCore.SparseWalsh
open Finset

/-- Sample the same positive number of representatives per frequency.
Every address character trivial on the projection kernel is integrated
exactly, even if the chosen representatives are unrelated across rows. -/
theorem exactFilter {G F J : Type*}
    [AddCommGroup G] [AddCommGroup F] [Fintype F] [Fintype J] [Nonempty J]
    (π : G →+ F) (pick : F → J → G)
    (rep : ∀ a j, π (pick a j) = a)
    (χ : AddChar G ℝ) [Decidable (χ = 0)]
    (flat : ∀ g, π g = 0 → χ g = 1) :
    (∑ a, ∑ j, χ (pick a j)) / ((Fintype.card F : ℝ) * Fintype.card J) =
      if χ = 0 then 1 else 0 := by
  classical
  split
  · next h =>
    subst χ
    have hf : (Fintype.card F : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
    have hj : (Fintype.card J : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
    simp [hf, hj]
  · next h =>
    obtain ⟨x, hx⟩ : ∃ x, χ x ≠ 1 := by
      by_contra! he
      apply h
      ext x
      exact he x
    have shift (a : F) (j : J) :
        χ (pick (a + π x) j) = χ (pick a j) * χ x := by
      let y := pick (a + π x) j - (pick a j + x)
      have hy : π y = 0 := by simp [y, rep]
      calc
        _ = χ (y + (pick a j + x)) := by rw [sub_add_cancel]
        _ = _ := by rw [AddChar.map_add_eq_mul, flat _ hy, one_mul, AddChar.map_add_eq_mul]
    let S := ∑ a, ∑ j, χ (pick a j)
    have eq : S * χ x = S := by
      unfold S
      simp_rw [sum_mul, ← shift]
      exact Equiv.sum_comp (Equiv.addRight (π x)) (fun a => ∑ j, χ (pick a j))
    have hz : S = 0 := (mul_eq_zero.mp (show S * (χ x - 1) = 0 by
      rw [mul_sub, eq, mul_one, sub_self])).resolve_right (sub_ne_zero.mpr hx)
    exact (congrArg (fun t => t / ((Fintype.card F : ℝ) * Fintype.card J)) hz).trans
      (zero_div _)

end QEDCore.SparseWalsh
