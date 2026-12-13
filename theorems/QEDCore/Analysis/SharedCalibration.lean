import Mathlib.Data.Finset.Card

namespace QEDCore.SharedCalibration
open Finset

/-- A row may pay for an extra observation. Keep a subset of paid rows
as anchors. If their allowed calibrations and those of all unpaid rows
are pairwise disjoint, each of these rows needs a separate calibration.
The sum of distinct calibrations and paid rows therefore covers the
whole sample plus the anchor count. Taking all rows as paid also gives
the usual packing bound on the number of calibrations alone. -/
theorem cost {ι α : Type*} [DecidableEq ι] [DecidableEq α]
    (rows paid anchors : Finset ι) (f : ι → α) (allowed : ι → Set α)
    (sub : paid ⊆ rows) (forced : anchors ⊆ paid)
    (fits : ∀ i ∈ rows, f i ∈ allowed i)
    (sep : ∀ i ∈ anchors ∪ (rows \ paid), ∀ j ∈ anchors ∪ (rows \ paid),
      i ≠ j → Disjoint (allowed i) (allowed j)) :
    rows.card + anchors.card ≤ (rows.image f).card + paid.card := by
  have incl : anchors ∪ (rows \ paid) ⊆ rows :=
    union_subset (forced.trans sub) sdiff_subset
  have inj : Set.InjOn f (↑(anchors ∪ (rows \ paid)) : Set ι) := by
    intro i hi j hj eq
    by_contra ne
    exact Set.disjoint_left.mp (sep i hi j hj ne) (fits i (incl hi))
      (eq.symm ▸ fits j (incl hj))
  have dis : Disjoint anchors (rows \ paid) :=
    disjoint_of_subset_left forced sdiff_disjoint.symm
  have bound := card_le_card (image_subset_image (f := f) incl)
  rw [card_image_iff.mpr inj, card_union_of_disjoint dis] at bound
  have total := card_sdiff_add_card_eq_card sub
  omega

end QEDCore.SharedCalibration
