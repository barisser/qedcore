import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

namespace QEDCore.IsotopeCut

/-- For a zero-sum contrast, every bounded-range correction to many
observables can be replaced by a single binary isotope pattern.
All row projections are preserved and no row range increases beyond
its assigned budget. The same cut works for every row. -/
theorem common_cut {I J : Type*} [Fintype J] [Nonempty J]
    (w : J → ℝ) (R : I → J → ℝ) (b : I → ℝ)
    (hw : ∑ j, w j = 0) (hr : ∀ i j k, R i j - R i k ≤ b i) :
    ∃ (f : J → ℝ) (a : I → ℝ), (∀ j, f j = 0 ∨ f j = 1) ∧
      ∀ i, |a i| ≤ b i ∧ ∑ j, w j * R i j = a i * ∑ j, w j * f j := by
  let f := fun j => if 0 ≤ w j then (1 : ℝ) else 0
  let t := ∑ j, w j * f j
  let d := fun i => ∑ j, w j * R i j
  have ht : 0 ≤ t := by
    refine Finset.sum_nonneg fun j _ => ?_
    unfold f
    split <;> simp [*]
  refine ⟨f, fun i => d i / t, ?_, ?_⟩
  · intro j
    unfold f
    split <;> simp
  intro i
  obtain ⟨l,_,hl⟩ := Finset.exists_min_image Finset.univ (R i) Finset.univ_nonempty
  have hb : 0 ≤ b i := by linarith [hr i l l]
  have bound (g : J → ℝ) (hg : ∀ j, 0 ≤ g j ∧ g j ≤ b i) :
      ∑ j, w j * g j ≤ b i * t := by
    unfold t
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun j _ => ?_
    unfold f
    split
    · rename_i h
      rw [mul_one, mul_comm (b i)]
      exact mul_le_mul_of_nonneg_left (hg j).2 h
    · rename_i h
      simpa using mul_nonpos_of_nonpos_of_nonneg (le_of_not_ge h) (hg j).1
  have low (j) : R i l ≤ R i j := hl j (Finset.mem_univ j)
  have up := bound (fun j => R i j - R i l)
    (fun j => ⟨sub_nonneg.mpr (low j), hr i j l⟩)
  have dn := bound (fun j => R i l + b i - R i j)
    (fun j => ⟨by linarith [hr i j l], by linarith [low j]⟩)
  simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hw, zero_mul,
    sub_zero, zero_sub] at up dn
  have h : |d i| ≤ b i * t := abs_le.mpr ⟨by unfold d; linarith, up⟩
  change |d i / t| ≤ b i ∧ d i = d i / t * t
  rcases ht.eq_or_lt with hz | hp
  · rw [← hz, mul_zero] at h
    simp [abs_nonpos_iff.mp h, hb]
  · rw [abs_div, abs_of_pos hp]
    exact ⟨(div_le_iff₀ hp).mpr h, (div_mul_cancel₀ _ hp.ne').symm⟩

end QEDCore.IsotopeCut
