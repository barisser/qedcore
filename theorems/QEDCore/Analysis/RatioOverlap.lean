import Mathlib.Analysis.MeanInequalities
import Mathlib.Analysis.SpecialFunctions.Pow.Continuity
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.RatioOverlap
open Finset Filter Topology

variable {ι : Type*} [Fintype ι]

noncomputable def tv (x y : ι → ℝ) := (∑ i, |x i - y i|) / 2

/-- Four distributions on the same sites. On the good sites suppose
x^a y^b ≤ H v^a w^b, where a+b=1. For K = P^q take a=1/(1+q),
b=1-a, H=K^a/P^b, x=K+, y=antiprotons, v=K-, w=protons
(all normalized separately). Swap signs when H > 1. -/
theorem separation [DecidableEq ι] (x y v w : ι → ℝ) (good : Finset ι)
    {a b H : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a+b = 1) (hH : 0 ≤ H)
    (hx : ∀ i, 0 ≤ x i) (hy : ∀ i, 0 ≤ y i)
    (hv : ∀ i, 0 ≤ v i) (hw : ∀ i, 0 ≤ w i)
    (mx : ∑ i, x i = 1) (my : ∑ i, y i = 1)
    (mv : ∑ i, v i = 1) (mw : ∑ i, w i = 1)
    (law : ∀ i ∈ good, x i ^ a * y i ^ b ≤ H * (v i ^ a * w i ^ b)) :
    1 - H ≤ tv x y + ∑ i ∈ univ \ good, min (x i) (y i) := by
  have common : (∑ i, min (x i) (y i)) = 1 - tv x y := by
    have hmin (p q : ℝ) : min p q = (p+q-|p-q|)/2 := by
      rcases le_total p q with h|h
      · rw [min_eq_left h, abs_of_nonpos (sub_nonpos.mpr h)]; ring
      rw [min_eq_right h, abs_of_nonneg (sub_nonneg.mpr h)]; ring
    simp only [hmin, ← sum_div, sum_sub_distrib, sum_add_distrib, mx, my, tv]
    ring
  have h : (∑ i ∈ good, min (x i) (y i)) ≤ H := by
    calc
      _ ≤ ∑ i ∈ good, H * (a * v i + b * w i) := by
        refine sum_le_sum fun i hi => ?_
        let t := min (x i) (y i)
        have ht : 0 ≤ t := le_min (hx i) (hy i)
        calc
          t = t ^ a * t ^ b := by
            rw [← Real.rpow_add_of_nonneg ht ha hb, hab, Real.rpow_one]
          _ ≤ x i ^ a * y i ^ b := mul_le_mul
            (Real.rpow_le_rpow ht (min_le_left _ _) ha)
            (Real.rpow_le_rpow ht (min_le_right _ _) hb)
            (Real.rpow_nonneg ht _) (Real.rpow_nonneg (hx i) _)
          _ ≤ _ := (law i hi).trans (mul_le_mul_of_nonneg_left
            (Real.geom_mean_le_arith_mean2_weighted ha hb (hv i) (hw i) hab) hH)
      _ ≤ ∑ i, H * (a * v i + b * w i) := sum_le_sum_of_subset_of_nonneg
        (subset_univ _) (fun i _ _ => mul_nonneg hH
          (add_nonneg (mul_nonneg ha (hv i)) (mul_nonneg hb (hw i))))
      _ = H := by rw [← mul_sum, sum_add_distrib, ← mul_sum, ← mul_sum, mv, mw,
        mul_one, mul_one, hab, mul_one]
  linarith [sum_sdiff (f := fun i => min (x i) (y i)) (subset_univ good)]

/-- Sharp with strictly positive shares. Three sites suffice to approach
the bound while satisfying equality everywhere and v=w. -/
theorem sharp {a b H ε : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hab : a+b = 1) (hH : 0 < H) (hlt : H < 1) (he : 0 < ε) :
    ∃ x y v : Fin 3 → ℝ, (∀ i, 0 < x i ∧ 0 < y i ∧ 0 < v i) ∧
    (∑ i, x i) = 1 ∧ (∑ i, y i) = 1 ∧ (∑ i, v i) = 1 ∧
    (∀ i, x i ^ a * y i ^ b = H * (v i ^ a * v i ^ b)) ∧
    tv x y < 1 - H + ε := by
  obtain ⟨e, ep, e1, small⟩ : ∃ e : ℝ, 0 < e ∧ e < 1 ∧ e^a + e^b < min H ε := by
    have h : Continuous (fun t : ℝ => t^a + t^b) :=
      (Real.continuous_rpow_const ha.le).add (Real.continuous_rpow_const hb.le)
    have h0 : (0:ℝ)^a + (0:ℝ)^b < min H ε := by
      rw [Real.zero_rpow ha.ne', Real.zero_rpow hb.ne', add_zero]
      exact lt_min hH he
    have hp : ∀ᶠ t : ℝ in 𝓝[>] 0, 0 < t := self_mem_nhdsWithin
    have h1 : ∀ᶠ t : ℝ in 𝓝 0, t < 1 := gt_mem_nhds zero_lt_one
    have h2 : ∀ᶠ t : ℝ in 𝓝 0, t^a + t^b < min H ε :=
      h.continuousAt.eventually (gt_mem_nhds h0)
    exact (hp.and ((h1.and h2).filter_mono nhdsWithin_le_nhds)).exists
  let D := 1 + e - (e^a + e^b)
  have d0 : 0 < D := by unfold D; linarith [(lt_min_iff.mp small).1]
  let t := (1-H)/D
  have tp : 0 < t := div_pos (sub_pos.mpr hlt) d0
  have size : (1+e)*t < 1 := by
    unfold t
    rw [← mul_div_assoc, div_lt_iff₀ d0]
    unfold D
    nlinarith [(lt_min_iff.mp small).1]
  let c := 1 - (1+e)*t
  have cp : 0 < c := sub_pos.mpr size
  have norm : c + t*(e^a + e^b) = H := by
    have eq : t*D = 1-H := div_mul_cancel₀ _ d0.ne'
    unfold D at eq
    unfold c
    linarith
  let x : Fin 3 → ℝ := ![c,t,e*t]
  let y : Fin 3 → ℝ := ![c,e*t,t]
  let v := fun i => x i^a * y i^b / H
  have xp (i) : 0 < x i := by fin_cases i <;> simp [x] <;> positivity
  have yp (i) : 0 < y i := by fin_cases i <;> simp [y] <;> positivity
  have vp (i) : 0 < v i := div_pos
    (mul_pos (Real.rpow_pos_of_pos (xp i) _) (Real.rpow_pos_of_pos (yp i) _)) hH
  have same (z : ℝ) (hz : 0 < z) : z^a * z^b = z := by
    rw [← Real.rpow_add hz, hab, Real.rpow_one]
  refine ⟨x,y,v, fun i => ⟨xp i,yp i,vp i⟩, ?_, ?_, ?_, ?_, ?_⟩
  · simp [Fin.sum_univ_succ, x, c]; ring
  · simp [Fin.sum_univ_succ, y, c]; ring
  · simp only [v, ← sum_div]
    apply (div_eq_iff hH.ne').mpr
    simp [Fin.sum_univ_succ, x, y, Real.mul_rpow ep.le tp.le, same c cp]
    linear_combination norm + (e^a + e^b) * same t tp
  · intro i
    rw [same _ (vp i)]
    exact (mul_div_cancel₀ _ hH.ne').symm
  · have et : e*t < t := mul_lt_of_lt_one_left tp e1
    simp [tv, Fin.sum_univ_succ, x, y, abs_of_pos (sub_pos.mpr et),
      abs_of_neg (sub_neg.mpr et)]
    have t1 : t < 1 := by nlinarith
    have h := mul_lt_mul_of_pos_left (lt_min_iff.mp small).2 tp
    unfold c at norm
    nlinarith

end QEDCore.RatioOverlap
