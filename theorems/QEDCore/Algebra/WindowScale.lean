import Mathlib.Basic.Real.Basic
import Mathlib.Logic.Relation
import Mathlib.Tactic.FieldSimp

/-! Identifiability of arbitrary vectors observed through unknown column scales.
Only rows with a nonzero component propagate relative calibration. -/
namespace QEDCore.Algebra.MomentBalance

variable {I J K : Type*}

/-- Two windows see at least one shared nonzero row. -/
def overlap (sees : I → J → Prop) (v : I → K → ℝ) (j l : J) : Prop :=
  ∃ i k, sees i j ∧ sees i l ∧ v i k ≠ 0

/-- An alternative set of nonzero efficiencies fits the same population
observations exactly when its relative change is constant on each connected
component. This allows missing cells, invisible rows and signed components. -/
@[trunk_theorem] theorem compatible_iff (sees : I → J → Prop)
    (v : I → K → ℝ) (e f : J → ℝ) (hf : ∀ j, f j ≠ 0) :
    (∃ w : I → K → ℝ, ∀ i j k, sees i j → e j * v i k = f j * w i k) ↔
    ∀ j l, Relation.ReflTransGen (overlap sees v) j l → e j / f j = e l / f l := by
  have fit (j : J) (x y : ℝ) : e j * x = f j * y ↔ e j / f j * x = y := by
    field_simp [hf j]
  constructor
  · rintro ⟨w, hw⟩ j l path
    induction path with
    | refl => rfl
    | @tail a b _ edge ih =>
      obtain ⟨i, k, ha, hb, hv⟩ := edge
      apply ih.trans
      exact mul_right_cancel₀ hv (((fit a _ _).mp (hw i a k ha)).trans
        ((fit b _ _).mp (hw i b k hb)).symm)
  · intro h
    classical
    have row (i : I) : ∃ z : K → ℝ, ∀ j k, sees i j → e j * v i k = f j * z k := by
      by_cases exists_j : ∃ j, sees i j
      · obtain ⟨l, hl⟩ := exists_j
        refine ⟨fun k => e l / f l * v i k, ?_⟩
        intro j k hj
        apply (fit j _ _).mpr
        by_cases hv : v i k = 0
        · simp [hv]
        · rw [h j l (.single ⟨i, k, hj, hl, hv⟩)]
      · exact ⟨fun _ => 0, fun j _ hj => (exists_j ⟨j, hj⟩).elim⟩
    exact ⟨fun i => (row i).choose, fun i => (row i).choose_spec⟩

end QEDCore.Algebra.MomentBalance
