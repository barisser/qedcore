import Mathlib.Analysis.Convex.Radon

namespace QEDCore.RepeatDesign
open Finset Module

variable {ι T : Type*} [LinearOrder T]

/-- Among finitely many upper sets in a chain, one is contained in all
the others. No least feasible level or continuity is required. -/
private theorem tightest (C : Finset ι) (hc : C.Nonempty) (S : ι → Set T)
    (up : ∀ i, ∀ {t u}, t ≤ u → t ∈ S i → u ∈ S i) :
    ∃ i ∈ C, ∀ j ∈ C, S i ⊆ S j := by
  classical
  induction C using Finset.induction_on with
  | empty => simp at hc
  | @insert a C ha ih =>
    by_cases h : C.Nonempty
    · obtain ⟨b, hb, small⟩ := ih h
      by_cases sub : S a ⊆ S b
      · refine ⟨a, mem_insert_self _ _, ?_⟩
        intro j hj
        rcases mem_insert.mp hj with rfl | hj
        · exact Set.Subset.rfl
        · exact sub.trans (small j hj)
      obtain ⟨t, ht, hn⟩ := Set.not_subset.mp sub
      refine ⟨b, mem_insert_of_mem hb, ?_⟩
      intro j hj
      rcases mem_insert.mp hj with rfl | hj
      · intro u hu
        exact up _ (le_of_not_ge fun h' => hn (up _ h' hu)) ht
      · exact small j hj
    · rw [not_nonempty_iff_eq_empty.mp h]
      exact ⟨a, by simp, by simp⟩

/-- A fixed choice of at most d+1 constraints has the same feasibility
as the entire finite family at every tolerance. The d-dimensional
parameter regions must be convex and nested in one ordered tolerance.
A fixed convex background may be intersected into every region.
Only existence of a fit is preserved, not the set of fitted parameters. -/
theorem uniform_helly {𝕜 E : Type*}
    [Field 𝕜] [LinearOrder 𝕜] [IsStrictOrderedRing 𝕜]
    [AddCommGroup E] [Module 𝕜 E] [FiniteDimensional 𝕜 E]
    (s : Finset ι) (F : ι → T → Set E)
    (cv : ∀ i ∈ s, ∀ t, Convex 𝕜 (F i t))
    (grow : ∀ i ∈ s, Monotone (F i)) :
    ∃ I ⊆ s, I.card ≤ finrank 𝕜 E + 1 ∧ ∀ t,
      ((⋂ i ∈ I, F i t).Nonempty ↔ (⋂ i ∈ s, F i t).Nonempty) := by
  classical
  let C := s.powerset.filter (fun I => I.card ≤ finrank 𝕜 E + 1)
  let S := fun I : Finset ι => {t | (⋂ i ∈ I ∩ s, F i t).Nonempty}
  have up : ∀ I, ∀ {t u}, t ≤ u → t ∈ S I → u ∈ S I := by
    rintro I t u h ⟨x, hx⟩
    refine ⟨x, Set.mem_iInter₂.mpr ?_⟩
    intro i hi
    exact grow i (mem_inter.mp hi).2 h (Set.mem_iInter₂.mp hx i hi)
  obtain ⟨I, hI, best⟩ := tightest C ⟨∅, by simp [C]⟩ S up
  obtain ⟨sub, size⟩ := mem_filter.mp hI
  have hs := mem_powerset.mp sub
  refine ⟨I, hs, size, ?_⟩
  intro t
  constructor
  · intro fit
    apply Convex.helly_theorem' (𝕜 := 𝕜) (F := fun i => F i t) (fun i hi => cv i hi t)
    intro J hj card
    have h : t ∈ S I := by simpa only [S, Set.mem_ofPred_eq, inter_eq_left.mpr hs] using fit
    have g := best J (mem_filter.mpr ⟨mem_powerset.mpr hj, card⟩) h
    simpa only [S, Set.mem_ofPred_eq, inter_eq_left.mpr hj] using g
  · rintro ⟨x, hx⟩
    exact ⟨x, Set.mem_iInter₂.mpr fun i hi => Set.mem_iInter₂.mp hx i (hs hi)⟩

end QEDCore.RepeatDesign
