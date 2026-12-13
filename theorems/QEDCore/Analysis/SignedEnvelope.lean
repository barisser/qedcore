import Mathlib.Basic.Real.Basic

namespace QEDCore.SignedEnvelope

/-- Feasible lower and upper endpoints of an envelope containing a
fixed reference c and one value per interval [l i, h i]. If distinct
indices attain the outermost endpoints, the separate tests are jointly
sufficient. Without distinctness, one moving value in [-1,1] around
zero cannot simultaneously attain both -1 and 1. -/
theorem feasible {ι : Type*} (l h : ι → ℝ) (p q : ι)
    (distinct : p ≠ q) (ordered : ∀ i, l i ≤ h i)
    (bottom : ∀ i, l p ≤ l i) (top : ∀ i, h i ≤ h q)
    {a c b : ℝ} (left : a ≤ c) (right : c ≤ b) :
    (∃ x : ι → ℝ, (∀ i, l i ≤ x i ∧ x i ≤ h i ∧ a ≤ x i ∧ x i ≤ b) ∧
      (a = c ∨ ∃ i, x i = a) ∧ (b = c ∨ ∃ i, x i = b)) ↔
    (∀ i, l i ≤ b ∧ a ≤ h i) ∧ (a = c ∨ l p ≤ a) ∧ (b = c ∨ b ≤ h q) := by
  classical
  constructor
  · rintro ⟨x, hx, ha, hb⟩
    refine ⟨fun i => ⟨(hx i).1.trans (hx i).2.2.2,
      (hx i).2.2.1.trans (hx i).2.1⟩, ?_, ?_⟩
    · rcases ha with e | ⟨i, e⟩
      · exact Or.inl e
      · exact Or.inr (((bottom i).trans (hx i).1).trans_eq e)
    · rcases hb with e | ⟨i, e⟩
      · exact Or.inl e
      · exact Or.inr (e ▸ ((hx i).2.1.trans (top i)))
  · rintro ⟨meet, ha, hb⟩
    have ab := left.trans right
    let x := fun i => if i = q then min b (h i) else max a (l i)
    refine ⟨x, ?_, ?_, ?_⟩
    · intro i
      dsimp [x]
      split
      · exact ⟨le_min (meet i).1 (ordered i), min_le_right _ _,
          le_min ab (meet i).2, min_le_left _ _⟩
      · exact ⟨le_max_right _ _, max_le (meet i).2 (ordered i),
          le_max_left _ _, max_le ab (meet i).1⟩
    · exact ha.imp_right fun hp => ⟨p, by simp [x, distinct, max_eq_left hp]⟩
    · exact hb.imp_right fun hq => ⟨q, by simp [x, min_eq_left hq]⟩

end QEDCore.SignedEnvelope
