import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Choose
import Mathlib.Tactic.Ring

namespace QEDCore.IsotopeDrift

private theorem between {a b : ℝ} (h : a ≤ b) {t : ℝ} (ht : 0 ≤ t) (hu : t ≤ 1) :
    a ≤ (1-t)*a+t*b ∧ (1-t)*a+t*b ≤ b := by
  constructor <;> nlinarith

/-- Realize any value in the projected interval, including coincident endpoints. -/
private theorem realize {a b l m n u v w c : ℝ} (h : l ≤ u) (k : m ≤ v) (j : n ≤ w)
    (le : m-a*u-b*w ≤ c) (ge : c ≤ v-a*l-b*n) :
    ∃ x y z, (l ≤ x ∧ x ≤ u) ∧ (m ≤ y ∧ y ≤ v) ∧ (n ≤ z ∧ z ≤ w) ∧ y-a*x-b*z=c := by
  let L := m-a*u-b*w
  let H := v-a*l-b*n
  change L ≤ c at le
  change c ≤ H at ge
  obtain ⟨t,ht,hu,eq⟩ : ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ (1-t)*L+t*H=c := by
    rcases (le.trans ge).eq_or_lt with rfl' | lt
    · exact ⟨0, le_rfl, zero_le_one, by linarith⟩
    · have pos : 0 < H-L := by linarith
      refine ⟨(c-L)/(H-L), div_nonneg (by linarith) pos.le, (div_le_one pos).mpr (by linarith), ?_⟩
      field_simp
      ring
  unfold L H at eq
  refine ⟨_,_,_,between h (t:=1-t) (by linarith) (by linarith),
    between k ht hu, between j (t:=1-t) (by linarith) (by linarith), ?_⟩
  linarith

/-- Exact feasibility of three interval-valued series on any common index set.
Rescale the three mass coordinates to 0, t, 1. The two outer curves may vary
arbitrarily. A constant offset absorbs any fixed isotope-specific biases.
The middle series has an additional free deviation of radius d at each site.
Pairwise testing is complete for these marginal bands. -/
theorem affine_bands_iff {ι : Type*} [Nonempty ι]
    (l m n u v w : ι → ℝ) (t d : ℝ)
    (ht : 0 ≤ t) (hu : t ≤ 1) (hd : 0 ≤ d)
    (h : ∀ i, l i ≤ u i) (k : ∀ i, m i ≤ v i) (j : ∀ i, n i ≤ w i) :
    (∃ (c : ℝ) (x y z : ι → ℝ), ∀ i,
      (l i ≤ x i ∧ x i ≤ u i) ∧ (m i ≤ y i ∧ y i ≤ v i) ∧
      (n i ≤ z i ∧ z i ≤ w i) ∧ |y i-(1-t)*x i-t*z i-c| ≤ d) ↔
    ∀ i r, m i-(1-t)*u i-t*w i - (v r-(1-t)*l r-t*n r) ≤ 2*d := by
  let L := fun i => m i-(1-t)*u i-t*w i
  let H := fun i => v i-(1-t)*l i-t*n i
  have ha : 0 ≤ 1-t := by linarith
  constructor
  · rintro ⟨c,x,y,z,ok⟩ i r
    obtain ⟨xi,yi,zi,ei⟩ := ok i
    obtain ⟨xr,yr,zr,er⟩ := ok r
    linarith [(abs_le.mp ei).2, (abs_le.mp er).1, yi.1, yr.2,
      mul_le_mul_of_nonneg_left xi.2 ha, mul_le_mul_of_nonneg_left xr.1 ha,
      mul_le_mul_of_nonneg_left zi.2 ht, mul_le_mul_of_nonneg_left zr.1 ht]
  · intro pairs
    change ∀ i r, L i - H r ≤ 2*d at pairs
    let c := sSup (Set.range L) - d
    have bound (r : ι) : ∀ x ∈ Set.range L, x ≤ H r + 2*d := by
      rintro _ ⟨i,rfl⟩
      linarith [pairs i r]
    have ok (i : ι) : ∃ x y z, (l i ≤ x ∧ x ≤ u i) ∧ (m i ≤ y ∧ y ≤ v i) ∧
        (n i ≤ z ∧ z ≤ w i) ∧ |y-(1-t)*x-t*z-c| ≤ d := by
      have lc : L i ≤ c+d := by
        have ub : BddAbove (Set.range L) := ⟨_,bound i⟩
        unfold c
        linarith [le_csSup ub (Set.mem_range_self (f:=L) i)]
      have ch : c-d ≤ H i := by
        unfold c
        linarith [csSup_le (Set.range_nonempty L) (bound i)]
      have lh : L i ≤ H i := by
        unfold L H
        linarith [k i,mul_le_mul_of_nonneg_left (h i) ha,mul_le_mul_of_nonneg_left (j i) ht]
      obtain ⟨x,y,z,hx,hy,hz,eq⟩ := realize (a:=1-t) (b:=t) (h i) (k i) (j i)
        (le_max_left (L i) (c-d)) (max_le lh ch)
      refine ⟨x,y,z,hx,hy,hz,?_⟩
      rw [eq, abs_le]
      constructor
      · linarith [le_max_right (L i) (c-d)]
      · linarith [show max (L i) (c-d) ≤ c+d from max_le lc (by linarith)]
    choose x y z hz using ok
    exact ⟨c,x,y,z,hz⟩

end QEDCore.IsotopeDrift
