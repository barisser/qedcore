import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.ComputeDegree
import Mathlib.Tactic.Ring

namespace QEDCore.IsotopeCalibration
open Polynomial

/-- Exact readings except for at most k arbitrary replacements. -/
def Fits (S : Finset ℝ) (k : ℕ) (y : ℝ → ℝ) (p : ℝ[X]) : Prop :=
  ∃ E : Finset ℝ, E.card ≤ k ∧ ∀ x ∈ S, x ∉ E → y x = p.eval x

private theorem recovery {β : Type*} (S : Finset ℝ) (k d : ℕ)
    (g : ℝ[X] → β) (obstruction : ∀ R : Finset ℝ, R ⊆ S → R.card ≤ d →
      ∃ p : ℝ[X], p.natDegree ≤ d ∧ (∀ x ∈ R, p.eval x = 0) ∧ g p ≠ g 0) :
    (∃ A : (ℝ → ℝ) → β, ∀ y p, p.natDegree ≤ d → Fits S k y p → A y = g p) ↔
      d + 2*k < S.card := by
  classical
  constructor
  · rintro ⟨A,hA⟩
    by_contra h
    obtain ⟨E,hE,e⟩ := Finset.exists_subset_card_eq
      (show min k S.card ≤ S.card from min_le_right _ _)
    obtain ⟨F,hF,f⟩ := Finset.exists_subset_card_eq
      (show min k (S \ E).card ≤ (S \ E).card from min_le_right _ _)
    let R := (S \ E) \ F
    have small : R.card ≤ d := by
      have h₁ := Finset.card_sdiff_add_card_eq_card hE
      have h₂ := Finset.card_sdiff_add_card_eq_card hF
      unfold R
      omega
    obtain ⟨p,dp,roots,diff⟩ := obstruction R
      (fun _ hx => (Finset.mem_sdiff.mp (Finset.mem_sdiff.mp hx).1).1) small
    let y := fun x => if x ∈ E then (0 : ℝ) else p.eval x
    have hp : Fits S k y p :=
      ⟨E, by omega, fun x _ he => by simp [y,he]⟩
    have hz : Fits S k y 0 := by
      refine ⟨F, by omega, ?_⟩
      intro x hx hf
      by_cases he : x ∈ E
      · simp [y,he]
      have hr : x ∈ R := Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr ⟨hx,he⟩,hf⟩
      simp [y,he,roots x hr]
    exact diff ((hA y p dp hp).symm.trans (hA y 0 (by simp) hz))
  · intro large
    let P (y : ℝ → ℝ) (p : ℝ[X]) := p.natDegree ≤ d ∧ Fits S k y p
    refine ⟨fun y => if h : ∃ p, P y p then g h.choose else g 0, ?_⟩
    intro y p dp hp
    have h : ∃ q, P y q := ⟨p,dp,hp⟩
    simp only [dite_eq_left h]
    congr 1
    obtain ⟨dq,E,e,he⟩ := h.choose_spec
    obtain ⟨F,f,hf⟩ := hp
    by_contra ne
    let R := S \ (E ∪ F)
    have bound : R.card ≤ (h.choose - p).natDegree := by
      apply card_le_degree_of_subset_roots
      intro x hx
      obtain ⟨hs,hn⟩ := Finset.mem_sdiff.mp (show x ∈ R from hx)
      rw [mem_roots (sub_ne_zero.mpr ne), IsRoot.def, eval_sub]
      exact sub_eq_zero.mpr ((he x hs fun a => hn (Finset.mem_union_left _ a)).symm.trans
        (hf x hs fun a => hn (Finset.mem_union_right _ a)))
    have := bound.trans (natDegree_sub_le _ _)
    have count := Finset.card_union_le E F
    have size := Finset.le_card_sdiff (E ∪ F) S
    unfold R at this
    omega

/-- A projected polynomial response retains the entire sampling cost
if it can distinguish every monic highest-degree perturbation from zero. -/
theorem projected_iff {β : Type*} (S : Finset ℝ) (k d : ℕ)
    (g : ℝ[X] → β) (sep : ∀ p : ℝ[X], p.natDegree = d → p.Monic → g p ≠ g 0) :
    (∃ A : (ℝ → ℝ) → β, ∀ y p, p.natDegree ≤ d → Fits S k y p → A y = g p) ↔
      d + 2*k < S.card := by
  apply recovery S k d g
  intro R _ small
  let q : ℝ[X] := ∏ x ∈ R, (X - C x)
  have mon : q.Monic := monic_prod_X_sub_C id R
  have deg : q.natDegree = R.card := by
    unfold q
    rw [natDegree_prod_of_monic _ _ (fun x _ => monic_X_sub_C x)]
    simp
  let p := q * X ^ (d - R.card)
  have mp : p.Monic := mon.mul (monic_X_pow _)
  have dp : p.natDegree = d := by
    unfold p
    rw [natDegree_mul mon.ne_zero (monic_X_pow _).ne_zero, deg, natDegree_X_pow]
    omega
  refine ⟨p,dp.le,?_,sep p dp mp⟩
  intro x hx
  have hq : q.eval x = 0 := by
    unfold q
    rw [eval_prod]
    exact Finset.prod_eq_zero hx (by simp)
  simp [p,hq]

/-- A local quadratic sampled only at positive h needs three readings
to recover its linear coefficient, plus two per arbitrary replacement. -/
theorem local_iff (S : Finset ℝ) (k : ℕ) (pos : ∀ x ∈ S, 0 < x) :
    (∃ A : (ℝ → ℝ) → ℝ, ∀ y p, p.natDegree ≤ 2 → Fits S k y p → A y = p.coeff 1) ↔
      2 + 2*k < S.card := by
  apply recovery S k 2 (fun p => p.coeff 1)
  intro R sub small
  have pair : ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ ∀ x ∈ R, x = a ∨ x = b := by
    rcases (show R.card = 0 ∨ R.card = 1 ∨ R.card = 2 by omega) with h|h|h
    · exact ⟨1,1,one_pos,one_pos,by simp [Finset.card_eq_zero.mp h]⟩
    · obtain ⟨a,rfl⟩ := Finset.card_eq_one.mp h
      exact ⟨a,1,pos a (sub (by simp)),one_pos,by simp⟩
    · obtain ⟨a,b,_,rfl⟩ := Finset.card_eq_two.mp h
      exact ⟨a,b,pos a (sub (by simp)),pos b (sub (by simp)),by simp⟩
  obtain ⟨a,b,ha,hb,h⟩ := pair
  refine ⟨X^2 - C (a+b)*X + C (a*b), by compute_degree, ?_, ?_⟩
  · intro x hx
    rcases h x hx with rfl|rfl <;> simp <;> ring
  · simp [coeff_X_pow]
    linarith

/-- At two vibrational levels the rectangle gives a linear combination
of the first and third coefficients. An invertible pair needs 4+2k
samples, even though the constant and quadratic coefficients disappear. -/
theorem mixed_iff (S : Finset ℝ) (k : ℕ) (a b c e : ℝ)
    (det : a*e ≠ b*c) :
    let g := fun p : ℝ[X] => (a*p.coeff 1 + b*p.coeff 3, c*p.coeff 1 + e*p.coeff 3)
    (∃ A : (ℝ → ℝ) → ℝ × ℝ, ∀ y p, p.natDegree ≤ 3 → Fits S k y p → A y = g p) ↔
      3 + 2*k < S.card := by
  intro g
  apply projected_iff S k 3 g
  intro p dp mp heq
  have h3 : p.coeff 3 = 1 := by
    rw [← dp]
    exact mp
  have h₁ := congrArg Prod.fst heq
  have h₂ := congrArg Prod.snd heq
  simp [g,h3] at h₁ h₂
  apply det
  linarith [congrArg (fun t => c*t) h₁, congrArg (fun t => a*t) h₂]

end QEDCore.IsotopeCalibration
