import QEDCore.Algebra.SharedScale
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.PredictionOverlap
open Finset

variable {ι : Type*}

/-- A common observation after one relative shift of the second prediction.
The two models may choose different points inside their prediction intervals. -/
def Overlap (s : Finset ι) (a b c d ε : ι → ℝ) : Prop :=
  ∃ (t : ℝ) (y : ι → ℝ), ∀ i ∈ s,
    (a i - ε i ≤ y i ∧ y i ≤ b i + ε i) ∧
    (c i + t - ε i ≤ y i ∧ y i ≤ d i + t + ε i)

/-- Exact discrimination test for two interval predictions with unknown
relative offset and row-specific error allowances. A pair that breaks
the inequality separates the entire families of possible observations. -/
theorem pairwise_iff (s : Finset ι) (hs : s.Nonempty)
    (a b c d ε : ι → ℝ) (ab : ∀ i ∈ s, a i ≤ b i)
    (cd : ∀ i ∈ s, c i ≤ d i) (hε : ∀ i ∈ s, 0 ≤ ε i) :
    Overlap s a b c d ε ↔ ∀ i ∈ s, ∀ j ∈ s,
      (a i - d i) - (b j - c j) ≤ 2 * (ε i + ε j) := by
  constructor
  · rintro ⟨t, y, hy⟩ i hi j hj
    linarith [(hy i hi).1.1, (hy i hi).2.2, (hy j hj).1.2, (hy j hj).2.1]
  · intro h
    obtain ⟨t, ht⟩ := (_root_.QEDCore.Algebra.SharedScale.feasible_iff s hs
      (fun i => a i - d i - 2 * ε i) (fun i => b i - c i + 2 * ε i)).mpr
      (fun i hi j hj => by linarith [h i hi j hj])
    refine ⟨t, fun i => max (a i - ε i) (c i + t - ε i), ?_⟩
    intro i hi
    obtain ⟨lo, up⟩ := ht i hi
    exact ⟨⟨le_max_left _ _, max_le (by linarith [ab i hi, hε i hi]) (by linarith)⟩,
      ⟨le_max_right _ _, max_le (by linarith) (by linarith [cd i hi, hε i hi])⟩⟩

/-- One pair attains the full design's discrimination limit simultaneously
at every uniform measurement precision, even when all intervals differ. -/
theorem optimal_pair (s : Finset ι) (hs : s.Nonempty)
    (a b c d : ι → ℝ) (ab : ∀ i ∈ s, a i ≤ b i)
    (cd : ∀ i ∈ s, c i ≤ d i) :
    ∃ i ∈ s, ∃ j ∈ s, ∀ e : ℝ, 0 ≤ e →
      (Overlap s a b c d (fun _ => e) ↔ (a i - d i) - (b j - c j) ≤ 4 * e) := by
  obtain ⟨i, hi, top⟩ := s.exists_max_image (fun k => a k - d k) hs
  obtain ⟨j, hj, bot⟩ := s.exists_min_image (fun k => b k - c k) hs
  refine ⟨i, hi, j, hj, ?_⟩
  intro e he
  rw [pairwise_iff s hs a b c d _ ab cd (fun _ _ => he)]
  constructor
  · intro h
    linarith [h i hi j hj]
  · intro h k hk l hl
    linarith [top k hk, bot l hl]

end QEDCore.PredictionOverlap
