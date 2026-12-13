import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith

namespace QEDCore.RectangleCurve

/-- The graph meets every rectangle iff the bottom right of every rectangle
is compatible with the top left of every other one. W can take negative
values on negative arguments, imposing a positive lower slope as well.
For example W t = max (m*t) (M*t) with 0 ≤ m ≤ M bounds every secant. -/
theorem feasible {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (a b c d : ι → ℝ) (hab : ∀ i ∈ s, a i ≤ b i) (hcd : ∀ i ∈ s, c i ≤ d i)
    (W : ℝ → ℝ) (zero : W 0 = 0) (mono : Monotone W) (cont : Continuous W)
    (sub : ∀ u v, W (u + v) ≤ W u + W v) :
    (∃ f : ℝ → ℝ, Continuous f ∧ (∀ x y, f y - f x ≤ W (y - x)) ∧
      ∀ i ∈ s, ∃ x ∈ Set.Icc (a i) (b i), f x ∈ Set.Icc (c i) (d i)) ↔
      ∀ i ∈ s, ∀ j ∈ s, c j - d i ≤ W (b j - a i) := by
  constructor
  · rintro ⟨f, _, slope, hit⟩ i hi j hj
    obtain ⟨x, hx, fx⟩ := hit i hi
    obtain ⟨y, hy, fy⟩ := hit j hj
    exact (sub_le_sub fy.1 fx.2).trans
      ((slope x y).trans (mono (sub_le_sub hy.2 hx.1)))
  intro pairs
  let cone := fun (i : ι) (x : ℝ) => c i - W (b i - x)
  let f := fun x => s.sup' hs (fun i => cone i x)
  have below (i : ι) (hi : i ∈ s) (x : ℝ) : cone i x ≤ f x :=
    Finset.le_sup' (fun j => cone j x) hi
  have fc : Continuous f := by
    apply Continuous.finset_sup'_apply (f := cone) hs
    exact fun i _ => continuous_const.sub (cont.comp (continuous_const.sub continuous_id))
  have slope (x y : ℝ) : f y - f x ≤ W (y - x) := by
    rw [sub_le_iff_le_add]
    apply Finset.sup'_le
    intro i hi
    have h := sub (b i - y) (y - x)
    rw [sub_add_sub_cancel] at h
    have l := below i hi x
    dsimp [cone] at l ⊢
    linarith
  refine ⟨f, fc, slope, fun i hi => ?_⟩
  have left : f (a i) ≤ d i := by
    apply Finset.sup'_le
    intro j hj
    dsimp [cone]
    linarith [pairs i hi j hj]
  have right := below i hi (b i)
  simp only [cone, sub_self, zero, sub_zero] at right
  have order : f (a i) ≤ f (b i) := by
    have h := mono (sub_nonpos.mpr (hab i hi))
    linarith [slope (b i) (a i)]
  obtain ⟨x, hx, val⟩ := intermediate_value_Icc (hab i hi) fc.continuousOn
    (show max (f (a i)) (c i) ∈ Set.Icc (f (a i)) (f (b i)) from
      ⟨le_max_left _ _, max_le order right⟩)
  exact ⟨x, hx, val.symm ▸ (show max (f (a i)) (c i) ∈ Set.Icc (c i) (d i)
    from ⟨le_max_right _ _, max_le left (hcd i hi)⟩)⟩

/-- A certificate against one change of direction, allowing flat pieces.
Apply to the measured curve divided by a fixed power. Two continuous
power pieces would give monotone residuals on each side of their join. -/
theorem two_turns {α β : Type*} [LinearOrder α] [LinearOrder β]
    {a b c d : α} (ab : a < b) (bc : b < c) (cd : c < d) (f : α → β)
    (fall : f b < f a) (rise : f b < f c) (drop : f d < f c) (t : α)
    (left : MonotoneOn f (Set.Iic t) ∨ AntitoneOn f (Set.Iic t))
    (right : MonotoneOn f (Set.Ici t) ∨ AntitoneOn f (Set.Ici t)) : False := by
  by_cases h : t ≤ b
  · rcases right with r | r
    · exact drop.not_ge (r (h.trans bc.le) (h.trans (bc.trans cd).le) cd.le)
    · exact rise.not_ge (r h (h.trans bc.le) bc.le)
  have bt := (lt_of_not_ge h).le
  rcases left with l | l
  · exact fall.not_ge (l (ab.le.trans bt) bt ab.le)
  rcases le_total c t with ct | tc
  · exact rise.not_ge (l bt ct bc.le)
  rcases right with r | r
  · exact drop.not_ge (r tc (tc.trans cd.le) cd.le)
  exact rise.not_ge ((r le_rfl tc tc).trans (l bt le_rfl bt))

end QEDCore.RectangleCurve
