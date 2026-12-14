import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.FiniteTransport
open Finset
variable {ι : Type*} [Fintype ι]

/-- Threshold mass domination implies expectation domination even for
unnormalized truncated vectors. Apply with g the ball maximum of f. -/
theorem layer (p q : ι → ℝ)
    (hq : ∀ i, 0 ≤ q i) (f g : ι → ℝ)
    (hf : ∀ i, 0 ≤ f i) (hg : ∀ i, 0 ≤ g i)
    (dom : ∀ t : ℝ, 0 < t →
      (∑ i with t ≤ f i, p i) ≤ ∑ i with t ≤ g i, q i) :
    (∑ i, p i * f i) ≤ ∑ i, q i * g i := by
  classical
  suffices aux : ∀ s : Finset ℝ, (∀ i, f i ∈ s) → (∀ i, g i ∈ s) →
      (∑ i, p i * f i) ≤ ∑ i, q i * g i by
    exact aux (univ.image f ∪ univ.image g) (by intro i; simp) (by intro i; simp)
  intro s
  induction s using Finset.strongInductionOn generalizing f g with
  | _ s ih =>
    intro fs gs
    by_cases h : ∃ a ∈ s, 0 < a
    · obtain ⟨a, ha, pos⟩ := h
      let b := s.sup' ⟨a, ha⟩ id
      have hb : b ∈ s := max'_mem s ⟨a, ha⟩
      have ub : ∀ x ∈ s, x ≤ b := fun x hx => le_max' s x hx
      have bp := pos.trans_le (ub a ha)
      let r := s.erase b
      let c := (insert (0 : ℝ) r).max' (by simp)
      have cp : 0 ≤ c := le_max' _ _ (by simp)
      have cb : c < b := by
        suffices h : ∀ x ∈ insert (0 : ℝ) r, x < b from h c (max'_mem _ _)
        intro x hx
        rcases mem_insert.mp hx with h0 | hr
        · rwa [h0]
        exact lt_of_le_of_ne (ub x (mem_erase.mp hr).2) (mem_erase.mp hr).1
      have split (x : ℝ) (hx : x ∈ s) :
          x = min x c + (if b ≤ x then b - c else 0) := by
        split
        · have := ub x hx
          rw [min_eq_right (by linarith)]
          linarith
        · have xr : x ∈ r := mem_erase.mpr ⟨by linarith, hx⟩
          rw [min_eq_left (show x ≤ c from le_max' _ _ (mem_insert_of_mem xr)), add_zero]
      have cut (u : ι → ℝ) (us : ∀ i, u i ∈ s) (w : ι → ℝ) :
          (∑ i, w i * u i) = (∑ i, w i * min (u i) c) +
            (∑ i with b ≤ u i, w i) * (b - c) := by
        rw [sum_mul, sum_filter, ← sum_add_distrib]
        apply sum_congr rfl
        intro i _
        conv => lhs; rw [split _ (us i), mul_add, mul_ite, mul_zero]
      rw [cut f fs p, cut g gs q]
      apply add_le_add _ (mul_le_mul_of_nonneg_right (dom b bp) (sub_nonneg.mpr cb.le))
      by_cases hc : c = 0
      · simp [hc, min_eq_right (hf _), min_eq_right (hg _)]
      have cr : c ∈ r := (mem_insert.mp (max'_mem _ _)).resolve_left hc
      have closed (x : ℝ) (hx : x ∈ s) : min x c ∈ r := by
        rcases le_total c x with h | h
        · rwa [min_eq_right h]
        rw [min_eq_left h]
        exact mem_erase.mpr ⟨by linarith, hx⟩
      apply ih r (erase_ssubset hb) (fun i => min (f i) c) (fun i => min (g i) c)
        (fun i => le_min (hf i) cp) (fun i => le_min (hg i) cp) _
        (fun i => closed _ (fs i)) (fun i => closed _ (gs i))
      intro t ht
      by_cases ht' : t ≤ c
      · simpa [le_min_iff, ht'] using dom t ht
      simp [le_min_iff, ht']
    push Not at h
    have z (i : ι) := le_antisymm (h _ (fs i)) (hf i)
    simp only [z, mul_zero, sum_const_zero]
    exact sum_nonneg fun i _ => mul_nonneg (hq i) (hg i)
end QEDCore.FiniteTransport
