import Mathlib.Data.Finset.Max

namespace QEDCore.Algebra.SharedScale

/-- Finite observations permit a shared value exactly when no two bounds
conflict. The value type only needs a linear order. No physical law is assumed. -/
theorem feasible_iff {ι α : Type*} [LinearOrder α] (s : Finset ι)
    (hs : s.Nonempty) (lo hi : ι → α) :
    (∃ c, ∀ i ∈ s, lo i ≤ c ∧ c ≤ hi i) ↔
    ∀ i ∈ s, ∀ j ∈ s, lo i ≤ hi j := by
  constructor
  · rintro ⟨c, hc⟩ i hᵢ j hⱼ
    exact (hc i hᵢ).1.trans (hc j hⱼ).2
  · intro h
    obtain ⟨m, hm, top⟩ := s.exists_max_image lo hs
    exact ⟨lo m, fun i hi' => ⟨top i hi', h m hm i hi'⟩⟩

end QEDCore.Algebra.SharedScale
