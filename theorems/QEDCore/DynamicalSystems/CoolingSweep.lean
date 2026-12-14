import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A complete schedule contracts even if no individual pulse does. -/
namespace QEDCore.CoolingSweep
open Finset

variable {ι : Type*} [Fintype ι]

structure Pulse (V : ι → ℝ) (r : ℝ) where
  p : ι → ι → ℝ
  nonneg : ∀ i j, 0 ≤ p i j
  mass : ∀ i, ∑ j, p i j = 1
  drop : ∀ i j, i ≠ j → p i j ≠ 0 → V j ≤ V i / 2
  active : ∀ i, p i i ≠ 1 → p i i ≤ r

variable {V : ι → ℝ} {r : ℝ}

noncomputable def run : List (Pulse V r) → (ι → ℝ) → ι → ℝ
  | [], f => f
  | a :: l, f => fun i => ∑ j, a.p i j * run l f j

private theorem idle (a : Pulse V r) (i : ι) (h : a.p i i = 1) (f : ι → ℝ) :
    ∑ j, a.p i j * f j = f i := by
  classical
  have hz : ∑ j ∈ univ.erase i, a.p i j = 0 := by
    have eq := sum_erase_add _ (a.p i) (mem_univ i)
    rw [a.mass, h] at eq
    linarith
  rw [sum_eq_single_of_mem i (mem_univ i), h, one_mul]
  intro j hj hn
  have h0 := (sum_eq_zero_iff_of_nonneg (fun k _ => a.nonneg i k)).mp hz j
    (mem_erase.mpr ⟨hn,hj⟩)
  rw [h0, zero_mul]

private theorem hit (a : Pulse V r) (i : ι) (h : a.p i i ≠ 1)
    (hv : 0 ≤ V i) (f : ι → ℝ) (hf : ∀ j, f j ≤ V j) :
    ∑ j, a.p i j * f j ≤ (1+r)/2 * V i := by
  classical
  calc
    _ ≤ ∑ j, (a.p i j * (V i / 2) + if j = i then a.p i i * (V i / 2) else 0) := by
      apply sum_le_sum
      intro j _
      by_cases hji : j = i
      · subst j
        simp only [ite_true]
        linarith [mul_le_mul_of_nonneg_left (hf i) (a.nonneg i i)]
      · simp only [ite_eq_right hji, add_zero]
        by_cases hp : a.p i j = 0
        · simp [hp]
        exact mul_le_mul_of_nonneg_left ((hf j).trans (a.drop i j (Ne.symm hji) hp))
          (a.nonneg i j)
    _ ≤ _ := by
      rw [sum_add_distrib, ← sum_mul, a.mass]
      simp
      linarith [mul_le_mul_of_nonneg_right (a.active i h) hv]

private theorem stable (l : List (Pulse V r)) (hv : ∀ i, 0 ≤ V i) (hr : r ≤ 1)
    (i : ι) : run l V i ≤ V i := by
  induction l generalizing i with
  | nil => exact le_rfl
  | cons a l ih =>
    simp only [run]
    by_cases h : a.p i i = 1
    · rw [idle a i h]
      exact ih i
    · apply (hit a i h (hv i) _ ih).trans
      linarith [mul_le_mul_of_nonneg_right hr (hv i)]

/-- Every positive label must encounter at least one active pulse.
The order may be arbitrary and the kernels need not commute. -/
theorem sweep (l : List (Pulse V r)) (hv : ∀ i, 0 ≤ V i)
    (hr : r ≤ 1) (i : ι)
    (cover : 0 < V i → ∃ a ∈ l, a.p i i ≠ 1) :
    run l V i ≤ (1+r)/2 * V i := by
  by_cases hi : 0 < V i
  · specialize cover hi
    induction l with
    | nil => simp at cover
    | cons a l ih =>
      simp only [run]
      by_cases h : a.p i i = 1
      · rw [idle a i h]
        apply ih
        obtain ⟨b,hb,hn⟩ := cover
        rcases List.mem_cons.mp hb with e|e
        · subst b; exact False.elim (hn h)
        exact ⟨b,e,hn⟩
      · exact hit a i h (hv i) _ (stable l hv hr)
  · have hz := le_antisymm (le_of_not_gt hi) (hv i)
    simpa [hz] using stable l hv hr i

end QEDCore.CoolingSweep
