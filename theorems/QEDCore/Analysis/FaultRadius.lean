import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Linarith

namespace QEDCore.FaultRadius

variable {ι : Type*}

/-- Bounded errors on S with up to k arbitrary replacements.
Readings elsewhere are completely unconstrained. -/
def Consistent (S : Finset ι) (k : ℕ) (u y f : ι → ℝ) : Prop :=
  ∃ E : Finset ι, E.card ≤ k ∧ ∀ i ∈ S, i ∉ E → |y i - f i| ≤ u i

/-- A predictor for one requested coordinate exists iff every signal
inside the noise box after two allowed deletions is small at that
coordinate. The predictor may be nonlinear. A half-difference closed,
symmetric model suffices. -/
theorem radius_iff (S : Finset ι) (k : ℕ) (u : ι → ℝ)
    (M : (ι → ℝ) → Prop) (j : ι) (r : ℝ)
    (hu : ∀ i ∈ S, 0 ≤ u i)
    (neg : ∀ f, M f → M (fun i => -f i))
    (half : ∀ f g, M f → M g → M (fun i => (f i - g i) / 2)) :
    (∃ A : (ι → ℝ) → ℝ, ∀ y f, M f → Consistent S k u y f → |A y - f j| ≤ r) ↔
    (∀ (E F : Finset ι), E.card ≤ k → F.card ≤ k →
      ∀ f, M f → (∀ i ∈ S, i ∉ E → i ∉ F → |f i| ≤ u i) → |f j| ≤ r) := by
  classical
  constructor
  · rintro ⟨A, hA⟩ E F he hf f hm hb
    let y : ι → ℝ := fun i => if i ∈ E then -f i else if i ∈ F then f i else 0
    have pos := hA y f hm (by
      refine ⟨E, he, ?_⟩
      intro i hi hie
      by_cases hif : i ∈ F
      · simpa [y, hie, hif] using hu i hi
      · simpa [y, hie, hif] using hb i hi hie hif)
    have minus := hA y _ (neg f hm) (by
      refine ⟨F, hf, ?_⟩
      intro i hi hif
      by_cases hie : i ∈ E
      · simpa [y, hie] using hu i hi
      · simpa [y, hie, hif] using hb i hi hie hif)
    rw [abs_le] at pos minus ⊢
    constructor <;> linarith
  · intro bound
    let values (y : ι → ℝ) : Set ℝ :=
      {t | ∃ f, M f ∧ Consistent S k u y f ∧ f j = t}
    refine ⟨fun y => sSup (values y) - r, ?_⟩
    intro y f hm hc
    have mem : f j ∈ values y := ⟨f, hm, hc, rfl⟩
    obtain ⟨E, he, hf⟩ := hc
    have upper : ∀ t ∈ values y, t ≤ f j + 2 * r := by
      rintro _ ⟨g, hg, ⟨F, hF, hy⟩, rfl⟩
      have h := bound E F he hF _ (half g f hg hm) (by
        intro i hi hie hif
        have p := abs_le.mp (hf i hi hie)
        have q := abs_le.mp (hy i hi hif)
        rw [abs_le]
        constructor <;> linarith)
      have h' := (abs_le.mp h).2
      linarith
    have lo : f j ≤ sSup (values y) := le_csSup ⟨_, upper⟩ mem
    have hi := csSup_le (show (values y).Nonempty from ⟨_, mem⟩) upper
    rw [abs_le]
    constructor <;> linarith

end QEDCore.FaultRadius
