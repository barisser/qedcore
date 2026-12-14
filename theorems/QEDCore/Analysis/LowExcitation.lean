import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Data.Finset.Powerset

/-! Excitation-restricted matrix elements in the computational basis.
A word is the set of occupied spins. -/
namespace QEDCore.LowExcitation
noncomputable section
open Finset
variable {ι : Type*} [DecidableEq ι]

def mass (L : Finset (Finset ι)) (x : Finset ι → ℂ) (S : Finset ι) :=
  ∑ w ∈ L with S ⊆ w, ‖x w‖ ^ 2

private theorem count (Ω : Finset ι) (L : Finset (Finset ι))
    (x : Finset ι → ℂ) (d r : ℕ) (low : ∀ w ∈ L, w.card ≤ d) :
    ∑ S ∈ powersetCard r Ω, mass L x S ≤
      (d.choose r : ℝ) * ∑ w ∈ L, ‖x w‖^2 := by
  unfold mass
  simp_rw [sum_filter]
  rw [sum_comm, mul_sum]
  apply sum_le_sum
  intro w hw
  rw [← sum_filter, sum_const, nsmul_eq_mul]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  have sub : {S ∈ powersetCard r Ω | S ⊆ w} ⊆ powersetCard r w := by
    intro S hs
    exact mem_powersetCard.mpr ⟨(mem_filter.mp hs).2,
      (mem_powersetCard.mp (mem_filter.mp hs).1).2⟩
  have le := card_le_card sub
  rw [card_powersetCard] at le
  exact_mod_cast le.trans (Nat.choose_le_choose r (low w hw))

/-- Require B occupied and S vacant, then clear B, restore U ⊆ B,
and raise S. The sets L and R restrict input and output words. -/
def step (S B U w : Finset ι) := (w \ B) ∪ U ∪ S

def domain (L R : Finset (Finset ι)) (S B U : Finset ι) :=
  L.filter fun w => B ⊆ w ∧ Disjoint S w ∧ step S B U w ∈ R

def entry (L R : Finset (Finset ι)) (x y : Finset ι → ℂ) (S B U : Finset ι) :=
  ∑ w ∈ domain L R S B U, star (y (step S B U w)) * x w

private theorem single (L R : Finset (Finset ι)) (x y : Finset ι → ℂ)
    (S B U : Finset ι) (hu : U ⊆ B) :
    ‖entry L R x y S B U‖^2 ≤ mass R y S * mass L x B := by
  let D := domain L R S B U
  let f := step S B U
  have recover (w : Finset ι) (hw : w ∈ D) : (f w \ S) ∪ B = w := by
    obtain ⟨_, hb, hd, _⟩ := mem_filter.mp hw
    rw [Finset.disjoint_left] at hd
    ext i
    simp only [f, step, mem_union, mem_sdiff]
    grind
  have inj : Set.InjOn f (D : Set (Finset ι)) := by
    intro u hu' v hv e
    rw [← recover u hu', e, recover v hv]
  have dom : D ⊆ L.filter (fun w => B ⊆ w) := by
    intro w hw
    exact mem_filter.mpr ⟨(mem_filter.mp hw).1,(mem_filter.mp hw).2.1⟩
  have ran : D.image f ⊆ R.filter (fun w => S ⊆ w) := by
    intro v hv
    obtain ⟨w, hw, rfl⟩ := mem_image.mp hv
    exact mem_filter.mpr ⟨(mem_filter.mp hw).2.2.2, subset_union_right⟩
  unfold entry
  apply le_trans (pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le _ _) 2)
  simp only [norm_mul, norm_star]
  apply (sum_mul_sq_le_sq_mul_sq D (fun w => ‖y (f w)‖) (fun w => ‖x w‖)).trans
  refine mul_le_mul ?_ ?_ (sum_nonneg fun _ _ => sq_nonneg _) (sum_nonneg fun _ _ => sq_nonneg _)
  · rw [← sum_image (f := fun w => ‖y w‖^2) inj]
    exact sum_le_sum_of_subset_of_nonneg ran (fun _ _ _ => sq_nonneg _)
  · exact sum_le_sum_of_subset_of_nonneg dom (fun _ _ _ => sq_nonneg _)

/-- Simultaneous squared overlaps, independent of total register size. -/
theorem overlap (Ω : Finset ι) (L R : Finset (Finset ι))
    (x y : Finset ι → ℂ) (d e a b : ℕ)
    (low : ∀ w ∈ L, w.card ≤ d) (high : ∀ w ∈ R, w.card ≤ e) :
    ∑ S ∈ powersetCard a Ω, ∑ B ∈ powersetCard b Ω, ∑ U ∈ B.powerset,
      ‖entry L R x y S B U‖^2 ≤
    (2:ℝ)^b * (((e.choose a : ℝ) * ∑ w ∈ R, ‖y w‖^2) *
      ((d.choose b : ℝ) * ∑ w ∈ L, ‖x w‖^2)) := by
  apply le_trans (b := (2:ℝ)^b * ((∑ S ∈ powersetCard a Ω, mass R y S) *
    (∑ B ∈ powersetCard b Ω, mass L x B)))
  · rw [sum_mul, mul_sum]
    apply sum_le_sum
    intro S _
    rw [mul_sum, mul_sum]
    apply sum_le_sum
    intro B hb
    apply le_trans (sum_le_sum (fun U hu => single L R x y S B U (mem_powerset.mp hu)))
    rw [sum_const, nsmul_eq_mul, card_powerset, (mem_powersetCard.mp hb).2]
    simp
  · apply mul_le_mul_of_nonneg_left _ (by positivity)
    exact mul_le_mul (count Ω R y e a high) (count Ω L x d b low)
      (sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _)
      (mul_nonneg (by positivity) (sum_nonneg fun _ _ => sq_nonneg _))

private theorem tripleCS {α : Type*} (s t : Finset α) (u : α → Finset α)
    (f g : α → α → α → ℂ) :
    ‖∑ i ∈ s, ∑ j ∈ t, ∑ k ∈ u j, f i j k * g i j k‖ ^ 2 ≤
      (∑ i ∈ s, ∑ j ∈ t, ∑ k ∈ u j, ‖f i j k‖^2) *
      (∑ i ∈ s, ∑ j ∈ t, ∑ k ∈ u j, ‖g i j k‖^2) := by
  let T : Finset (Σ _i : α, Σ _j : α, α) := s.sigma fun _ => t.sigma u
  let F := fun (i : Σ _i : α, Σ _j : α, α) => ‖f i.1 i.2.1 i.2.2‖
  let G := fun (i : Σ _i : α, Σ _j : α, α) => ‖g i.1 i.2.1 i.2.2‖
  have h := sum_mul_sq_le_sq_mul_sq T F G
  simp only [T, F, G, sum_sigma] at h
  refine le_trans (pow_le_pow_left₀ (norm_nonneg _) ?_ 2) h
  apply (norm_sum_le _ _).trans
  apply sum_le_sum
  intro i _
  apply (norm_sum_le _ _).trans
  apply sum_le_sum
  intro j _
  simpa only [norm_mul] using norm_sum_le (u j) (fun k => f i j k * g i j k)

/-- Complex matrix element of a superposition of all monomials with a
fixed number of raised sites and required occupied sites. -/
theorem compression (Ω : Finset ι) (L R : Finset (Finset ι))
    (x y : Finset ι → ℂ) (c : Finset ι → Finset ι → Finset ι → ℂ)
    (d e a b : ℕ) (low : ∀ w ∈ L, w.card ≤ d) (high : ∀ w ∈ R, w.card ≤ e) :
    ‖∑ S ∈ powersetCard a Ω, ∑ B ∈ powersetCard b Ω, ∑ U ∈ B.powerset,
      c S B U * entry L R x y S B U‖^2 ≤
    (∑ S ∈ powersetCard a Ω, ∑ B ∈ powersetCard b Ω, ∑ U ∈ B.powerset, ‖c S B U‖^2) *
    ((2:ℝ)^b * (((e.choose a : ℝ) * ∑ w ∈ R, ‖y w‖^2) *
      ((d.choose b : ℝ) * ∑ w ∈ L, ‖x w‖^2))) := by
  apply (tripleCS (powersetCard a Ω) (powersetCard b Ω) powerset c (entry L R x y)).trans
  exact mul_le_mul_of_nonneg_left (overlap Ω L R x y d e a b low high)
    (sum_nonneg fun _ _ => sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _)

end
end QEDCore.LowExcitation
