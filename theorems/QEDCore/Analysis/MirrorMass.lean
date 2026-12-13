import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.MirrorMass

/-! A square indexed by the same three counts on each axis, in opposite order:
    x a b
    c d e
    f g h
Exchange of the axes' physical counts reflects across the anti-diagonal.
After removing arbitrary row and column effects, bound the difference of
each reflected pair. The three fixed points have unrestricted values. -/

def Fits (x a c e g h u v w : ℝ) : Prop :=
  ∃ p q r s t l : ℝ,
    |(x - p - s) - (h - r - l)| ≤ u ∧
    |(a - p - t) - (e - q - l)| ≤ v ∧
    |(c - q - s) - (g - r - t)| ≤ w

def center (a c e g h : ℝ) := h + (a - e) + (c - g)

/-- Every point of the interval is attainable for every assignment of
the observed entries. In particular zero budgets force a unique answer. -/
theorem attainable (x a c e g h u v w : ℝ)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w) :
    Fits x a c e g h u v w ↔ |x - center a c e g h| ≤ u + v + w := by
  unfold center
  constructor
  · rintro ⟨p, q, r, s, t, l, hx, ha, hc⟩
    rw [abs_le] at hx ha hc ⊢
    constructor <;> linarith
  · intro bound
    rw [abs_le] at bound
    let z := x - (h + (a - e) + (c - g))
    have split : ∃ i j : ℝ, |i| ≤ v ∧ |j| ≤ w ∧ |z - i - j| ≤ u := by
      have hz : -(u + v + w) ≤ z ∧ z ≤ u + v + w := bound
      obtain ⟨i, hi, rem⟩ : ∃ i : ℝ, |i| ≤ v ∧ |z - i| ≤ u + w := by
        refine ⟨max (-v) (z - (u + w)), ?_, ?_⟩ <;>
          rw [abs_le, max_def] <;> split <;> constructor <;> linarith
      rw [abs_le] at rem
      refine ⟨i, max (-w) (z - i - u), hi, ?_, ?_⟩ <;>
        rw [abs_le, max_def] <;> split <;> constructor <;> linarith
    obtain ⟨i, j, hi, hj, hz⟩ := split
    refine ⟨a - e + i + (c - g + j), c - g + j, 0, 0, 0, 0, ?_, ?_, ?_⟩
    all_goals
      dsimp [z] at hz
      rw [abs_le] at hi hj hz ⊢
      constructor <;> linarith

/-- Pointwise guarantee for any predicted value y, regardless of the
algorithm that supplied it or its use of the three fixed points. -/
theorem guarantee (y a c e g h u v w radius : ℝ)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w) :
    (∀ x, Fits x a c e g h u v w → |x - y| ≤ radius) ↔
    |y - center a c e g h| + (u + v + w) ≤ radius := by
  simp only [attainable _ _ _ _ _ _ _ _ _ hu hv hw]
  constructor
  · intro H
    have lo := H (center a c e g h - (u + v + w)) (by
      rw [abs_le]; constructor <;> linarith)
    have hi := H (center a c e g h + (u + v + w)) (by
      rw [abs_le]; constructor <;> linarith)
    rw [abs_le] at lo hi
    rcases le_total y (center a c e g h) with h₁ | h₁
    · rw [abs_of_nonpos (by linarith : y - center a c e g h ≤ 0)]
      linarith
    · rw [abs_of_nonneg (by linarith : 0 ≤ y - center a c e g h)]
      linarith
  · intro H x hx
    rw [abs_le] at hx ⊢
    have hy := abs_le.mp (le_refl |y - center a c e g h|)
    constructor <;> linarith

end QEDCore.MirrorMass
