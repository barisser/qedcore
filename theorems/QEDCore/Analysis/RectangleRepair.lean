import QEDCore.Analysis.RectangleCurve
import Mathlib.Data.Finset.Card
import Mathlib.Order.Bounds.Basic

namespace QEDCore.RectangleRepair

/-- Finitely many closed rectangles can be hit by one continuous
nondecreasing graph precisely when there is no forced reversal.
Touching horizontal endpoints count as ordered. -/
theorem thread {ι : Type*} [Fintype ι] (s : Finset ι) (hs : s.Nonempty)
    (a b c d : ι → ℝ) (hab : ∀ i ∈ s, a i ≤ b i) (hcd : ∀ i ∈ s, c i ≤ d i) :
    (∃ f : ℝ → ℝ, Continuous f ∧ Monotone f ∧
      ∀ i ∈ s, ∃ x ∈ Set.Icc (a i) (b i), f x ∈ Set.Icc (c i) (d i)) ↔
      ∀ i ∈ s, ∀ j ∈ s, b j ≤ a i → c j ≤ d i := by
  constructor
  · rintro ⟨f, _, mono, hit⟩ i hi j hj h
    obtain ⟨x,hx,fx⟩ := hit i hi
    obtain ⟨y,hy,fy⟩ := hit j hj
    exact fy.1.trans ((mono (hy.2.trans (h.trans hx.1))).trans fx.2)
  intro pairs
  let rate := fun ij : ι × ι => (c ij.2 - d ij.1) / (b ij.2 - a ij.1)
  obtain ⟨m, hm⟩ := (Set.finite_range rate).bddAbove
  let M := max 0 m
  have hM : 0 ≤ M := le_max_left _ _
  let W := fun t : ℝ => M * max t 0
  have zero : W 0 = 0 := by simp [W]
  have mono : Monotone W := fun _ _ h =>
    mul_le_mul_of_nonneg_left (max_le_max h le_rfl) hM
  have cont : Continuous W := continuous_const.mul (continuous_id.max continuous_const)
  have sub (u v : ℝ) : W (u+v) ≤ W u + W v := by
    unfold W
    rw [← mul_add]
    exact mul_le_mul_of_nonneg_left (max_le
      (add_le_add (le_max_left _ _) (le_max_left _ _))
      (add_nonneg (le_max_right _ _) (le_max_right _ _))) hM
  have cond (i) (hi : i ∈ s) (j) (hj : j ∈ s) : c j - d i ≤ W (b j - a i) := by
    rcases le_or_gt (b j) (a i) with h|h
    · exact (sub_nonpos.mpr (pairs i hi j hj h)).trans (mul_nonneg hM (le_max_right _ _))
    unfold W
    rw [max_eq_left (sub_nonneg.mpr h.le)]
    exact (div_le_iff₀ (sub_pos.mpr h)).mp
      ((hm (Set.mem_range_self (f := rate) (i,j))).trans (le_max_right _ _))
  obtain ⟨f,fc,slope,hit⟩ := (QEDCore.RectangleCurve.feasible s hs a b c d hab hcd W
    zero mono cont sub).mpr cond
  refine ⟨f,fc,?_,hit⟩
  intro x y h
  exact sub_nonpos.mp ((slope y x).trans ((mono (sub_nonpos.mpr h)).trans zero.le))

/-- A disjoint family of incompatible pairs certifies the exact repair
cost whenever a model fits after removing that many entries. Applies
also to parameter intervals and other model classes. -/
theorem minimum {ι α β : Type*} [Fintype β]
    (fits : α → ι → Prop) (u v : β → ι)
    (hu : Function.Injective u) (hv : Function.Injective v)
    (disj : ∀ i j, u i ≠ v j) (bad : ∀ f i, fits f (u i) → ¬ fits f (v i))
    (S : Finset ι) (inside : ∀ i, u i ∈ S ∧ v i ∈ S)
    (D : Finset ι) (size : D.card = Fintype.card β)
    (hit : ∃ f, ∀ i ∈ S, i ∉ D → fits f i) :
    IsLeast {n | ∃ T : Finset ι, T.card = n ∧ ∃ f, ∀ i ∈ S, i ∉ T → fits f i} D.card := by
  classical
  refine ⟨⟨D,rfl,hit⟩, ?_⟩
  rintro n ⟨T,rfl,f,hf⟩
  let pick := fun i => if u i ∈ T then u i else v i
  rw [size, ← Finset.card_univ]
  apply Finset.card_le_card_of_injOn pick
  · intro i _
    by_cases h : u i ∈ T
    · simp [pick,h]
    simp [pick,h]
    by_contra g
    exact bad f i (hf _ (inside i).1 h) (hf _ (inside i).2 g)
  · intro i _ j _ eq
    unfold pick at eq
    split_ifs at eq
    · exact hu eq
    · exact (disj i j eq).elim
    · exact (disj j i eq.symm).elim
    · exact hv eq

end QEDCore.RectangleRepair
