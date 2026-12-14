import Mathlib.Analysis.Complex.Basic
import Mathlib.Order.UpperLower.Basic

namespace QEDCore.ClockDiamond
open Set Finset
open scoped Classical

variable {α : Type*} [PartialOrder α]

def add (s : Set α) (x : α) := x ∉ s ∧ IsLowerSet (insert x s)
def drop (s : Set α) (x : α) := x ∈ s ∧ IsLowerSet (s \ {x})

private theorem diamond (s : Set α) (hs : IsLowerSet s)
    (x y : α) (ne : x ≠ y) :
    (add s x ∧ drop (insert x s) y) ↔
    (drop s y ∧ add (s \ {y}) x) := by
  have a : insert x s \ {y} = insert x (s \ {y}) := by
    ext z
    simp only [Set.mem_sdiff, Set.mem_insert_iff, Set.mem_singleton_iff]
    grind
  constructor
  · rintro ⟨⟨hx,_⟩,hy,h⟩
    have e : s \ {y} = s ∩ (insert x s \ {y}) := by
      ext z
      simp only [Set.mem_sdiff, Set.mem_insert_iff, Set.mem_inter_iff]
      tauto
    refine ⟨⟨(Set.mem_insert_iff.mp hy).resolve_left (Ne.symm ne),?_⟩,?_,a ▸ h⟩
    · rw [e]
      exact hs.inter h
    · exact fun h' => hx h'.1
  · rintro ⟨⟨hy,_⟩,hx,h⟩
    have e : insert x s = s ∪ insert x (s \ {y}) := by
      ext z
      simp only [Set.mem_sdiff, Set.mem_insert_iff, Set.mem_union]
      tauto
    refine ⟨⟨fun h' => hx ⟨h',ne⟩,?_⟩,Set.mem_insert_of_mem x hy,?_⟩
    · rw [e]
      exact hs.union h
    · rwa [a]

noncomputable def up (x : α) (f : Set α → ℝ) (s : Set α) :=
  if add s x then f (insert x s) else 0

noncomputable def down (x : α) (f : Set α → ℝ) (s : Set α) :=
  if drop s x then f (s \ {x}) else 0

/-- All different-tile terms cancel on order ideals, regardless of the
edge weights assigned to the tiles. -/
theorem cancel (s : Set α) (hs : IsLowerSet s)
    (x y : α) (ne : x ≠ y) (f : Set α → ℝ) :
    up x (down y f) s = down y (up x f) s := by
  have a : insert x s \ {y} = insert x (s \ {y}) := by
    ext z
    simp only [Set.mem_sdiff, Set.mem_insert_iff, Set.mem_singleton_iff]
    grind
  unfold up down
  rw [← ite_and, ← ite_and, a]
  simp only [diamond s hs x y ne]

/-- Full two-step action, including the diagonal boundary terms. -/
theorem commutator (s : Set α) (hs : IsLowerSet s)
    (tiles : Finset α) (w : α → ℝ) (f : Set α → ℝ) :
    (∑ x ∈ tiles, ∑ y ∈ tiles, w x * w y * up x (down y f) s) -
    (∑ y ∈ tiles, ∑ x ∈ tiles, w y * w x * down y (up x f) s) =
    (∑ x ∈ tiles, w x ^ 2 * ((if add s x then 1 else 0) -
      (if drop s x then 1 else 0))) * f s := by
  rw [Finset.sum_comm (f := fun y x => w y * w x * down y (up x f) s),
    ← Finset.sum_sub_distrib, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro x hx
  rw [← Finset.sum_sub_distrib, Finset.sum_eq_single_of_mem x hx]
  · have a : up x (down x f) s = if add s x then f s else 0 := by
      by_cases h : add s x
      · have e : insert x s \ {x} = s := by
          ext z
          have := h.1
          simp only [Set.mem_sdiff, Set.mem_singleton_iff, Set.mem_insert_iff]
          grind
        have d : drop (insert x s) x := ⟨Set.mem_insert x s, by rwa [e]⟩
        simp [up, down, h, d, e]
      · simp [up, h]
    have b : down x (up x f) s = if drop s x then f s else 0 := by
      by_cases h : drop s x
      · have e : insert x (s \ {x}) = s := by
          ext z
          have := h.1
          simp only [Set.mem_sdiff, Set.mem_singleton_iff, Set.mem_insert_iff]
          grind
        have d : add (s \ {x}) x := ⟨by simp, by rwa [e]⟩
        simp [up, down, h, d, e]
      · simp [down, h]
    rw [a,b]
    split_ifs <;> ring
  · intro y _ h
    rw [cancel s hs x y (Ne.symm h), mul_comm (w y), sub_self]

end QEDCore.ClockDiamond
