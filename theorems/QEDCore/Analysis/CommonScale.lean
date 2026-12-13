import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.CommonScale

/-- Normalized observations lie in [l i, h i]. The numerator and denominator
can each be rescaled independently within [a,b]. Two extremal observations
decide whether all observations can share one positive scale. -/
theorem feasible {ι : Type*} (l h : ι → ℝ) (p q : ι)
    (pos : ∀ i, 0 < l i) (order : ∀ i, l i ≤ h i)
    (high : ∀ i, l i ≤ l p) (low : ∀ i, h q ≤ h i)
    {a b : ℝ} (ha : 0 < a) (ab : a ≤ b) :
    (∃ c : ℝ, 0 < c ∧ ∀ i, ∃ s x y : ℝ, l i ≤ s ∧ s ≤ h i ∧
      a ≤ x ∧ x ≤ b ∧ a ≤ y ∧ y ≤ b ∧ s*x = c*y) ↔
    l p * a^2 ≤ h q * b^2 := by
  have hb := ha.trans_le ab
  constructor
  · rintro ⟨c, hc, ok⟩
    obtain ⟨s,x,y,ls,_,ax,_,_,yb,eq⟩ := ok p
    obtain ⟨t,u,v,lt,th,_,ub,av,_,eq'⟩ := ok q
    have left : l p*a ≤ c*b := calc
      _ ≤ s*x := mul_le_mul ls ax ha.le ((pos p).le.trans ls)
      _ = c*y := eq
      _ ≤ _ := mul_le_mul_of_nonneg_left yb hc.le
    have right : c*a ≤ h q*b := calc
      _ ≤ c*v := mul_le_mul_of_nonneg_left av hc.le
      _ = t*u := eq'.symm
      _ ≤ t*b := mul_le_mul_of_nonneg_left ub ((pos q).le.trans lt)
      _ ≤ _ := mul_le_mul_of_nonneg_right th hb.le
    linarith only [mul_le_mul_of_nonneg_right left ha.le,
      mul_le_mul_of_nonneg_right right hb.le]
  · intro test
    let c := l p*a/b
    have hc : 0 < c := div_pos (mul_pos (pos p) ha) hb
    refine ⟨c, hc, fun i => ?_⟩
    have left : l i*a ≤ c*b := by
      unfold c
      rw [div_mul_cancel₀ _ hb.ne']
      exact mul_le_mul_of_nonneg_right (high i) ha.le
    have right : c*a ≤ h i*b := by
      unfold c
      rw [div_mul_eq_mul_div, div_le_iff₀ hb]
      linarith only [test, mul_le_mul_of_nonneg_right (low i) (sq_nonneg b)]
    rcases le_total c (l i) with cl | lc
    · refine ⟨l i, a, l i*a/c, le_rfl, order i, le_rfl, ab,
        (le_div_iff₀ hc).2 ?_, (div_le_iff₀ hc).2 ?_, ?_⟩
      · rw [mul_comm a]
        exact mul_le_mul_of_nonneg_right cl ha.le
      · rwa [mul_comm b]
      · rw [mul_div_cancel₀ _ hc.ne']
    rcases le_total c (h i) with ch | hle
    · exact ⟨c, a, a, lc, ch, le_rfl, ab, le_rfl, ab, rfl⟩
    have hh := (pos i).trans_le (order i)
    refine ⟨h i, c*a/h i, a, order i, le_rfl, (le_div_iff₀ hh).2 ?_,
      (div_le_iff₀ hh).2 ?_, le_rfl, ab, ?_⟩
    · rw [mul_comm a]
      exact mul_le_mul_of_nonneg_right hle ha.le
    · rwa [mul_comm b]
    · rw [mul_div_cancel₀ _ hh.ne']

end QEDCore.CommonScale
