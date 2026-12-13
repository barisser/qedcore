import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A binary report for mixtures of the densities 3x² and
k + (1-k)3x² on [0,1], where 1 ≤ k ≤ 3/2.
For a randomized bit b let m be its uniform probability and p its
probability under 3x². Complementing the bit if necessary gives p ≤ m.
The other endpoint probability q then satisfies q-p = k(m-p).
-/

namespace QEDCore.BinaryMixture
open MeasureTheory
open scoped Interval
set_option maxHeartbeats 1200000

/-- Among binary reports of a given uniform mass, taking the left
interval minimizes the mass seen by a quadratic density. -/
theorem quadratic_mass
    (b : ℝ → ℝ) (hb : ∀ x ∈ Set.Icc (0:ℝ) 1, b x ∈ Set.Icc (0:ℝ) 1)
    (hi : IntervalIntegrable b volume 0 1) :
    (∫ x in (0:ℝ)..1, b x) ^ 3 ≤ ∫ x in (0:ℝ)..1, 3 * x ^ 2 * b x := by
  let m := ∫ x in (0:ℝ)..1, b x
  have hm : 0 ≤ m := intervalIntegral.integral_nonneg zero_le_one fun x hx => (hb x hx).1
  have hu : m ≤ 1 := by
    have h := intervalIntegral.integral_mono_on zero_le_one hi
      (intervalIntegrable_const (c := (1:ℝ))) (fun x hx => (hb x hx).2)
    simpa [m] using h
  have left : IntervalIntegrable b volume 0 m := by
    apply hi.mono_set
    rw [Set.uIcc_of_le hm, Set.uIcc_of_le zero_le_one]
    exact Set.Icc_subset_Icc le_rfl hu
  have right : IntervalIntegrable b volume m 1 := by
    apply hi.mono_set
    rw [Set.uIcc_of_le hu, Set.uIcc_of_le zero_le_one]
    exact Set.Icc_subset_Icc hm le_rfl
  let g := fun x : ℝ => 3 * x ^ 2
  have hg : Continuous g := by unfold g; fun_prop
  have il := left.continuousOn_mul hg.continuousOn
  have ir := right.continuousOn_mul hg.continuousOn
  have h1 := intervalIntegral.integral_mono_on hm
    ((hg.intervalIntegrable 0 m).sub (intervalIntegrable_const (c := g m)))
    (il.sub (left.const_mul (g m))) (by
      intro x hx
      have hbx := hb x ⟨hx.1,hx.2.trans hu⟩
      have hxm : g x ≤ g m := by unfold g; nlinarith [hx.1,hx.2]
      linarith only [mul_nonneg (sub_nonneg.mpr hxm) (sub_nonneg.mpr hbx.2)])
  have h2 := intervalIntegral.integral_mono_on hu (right.const_mul (g m)) ir (by
    intro x hx
    have hxm : g m ≤ g x := by unfold g; nlinarith [hx.1]
    exact mul_le_mul_of_nonneg_right hxm (hb x ⟨hm.trans hx.1,hx.2⟩).1)
  have h3 : (∫ x in (0:ℝ)..m, g x) = m^3 := by
    unfold g
    rw [intervalIntegral.integral_const_mul, integral_pow]
    norm_num
    ring
  rw [intervalIntegral.integral_sub (hg.intervalIntegrable 0 m) intervalIntegrable_const,
      intervalIntegral.integral_sub il (left.const_mul (g m)),
      intervalIntegral.integral_const, smul_eq_mul, sub_zero,
      h3, intervalIntegral.integral_const_mul] at h1
  rw [intervalIntegral.integral_const_mul] at h2
  have mass := intervalIntegral.integral_add_adjacent_intervals left right
  change _ + _ = m at mass
  change m ^ 3 ≤ ∫ x in (0:ℝ)..1, g x * b x
  rw [← intervalIntegral.integral_add_adjacent_intervals il ir]
  linarith only [h1, h2, congrArg (fun t => g m * t) mass]

/-- Some mixture has variance at least 27/(16k²) times the squared
endpoint contrast, for any unbiased two-output estimator with output
difference s. The conclusion also covers unbalanced bits which can
never have probability one half. -/
theorem binary_risk
    (p m q k s : ℝ) (h0 : 0 ≤ m) (h1 : m ≤ 1) (order : p ≤ m)
    (mass : m ^ 3 ≤ p) (hmq : m ≤ q) (step : q - p = k * (m - p)) :
    ∃ r ∈ Set.Icc p q,
      27 * ((q-p)*s)^2 ≤ 16 * k^2 * (r*(1-r)*s^2) := by
  suffices h : ∃ r ∈ Set.Icc p m, 27 * (m-p)^2 ≤ 16 * r * (1-r) by
    obtain ⟨r,hr,bound⟩ := h
    refine ⟨r, ⟨hr.1,hr.2.trans hmq⟩, ?_⟩
    rw [step]
    linarith only [mul_le_mul_of_nonneg_left bound (sq_nonneg (k*s))]
  have e : 0 ≤ m-p := sub_nonneg.mpr order
  have a : (m-p)^2 ≤ (m-m^3)^2 := by nlinarith
  by_cases small : m ≤ 1/2
  · refine ⟨m, ⟨order,le_rfl⟩, ?_⟩
    have h : m*(1-m)*(1+m)^2 ≤ 9/16 := by
      have u : m*(1-m) ≤ 1/4 := by nlinarith [sq_nonneg (m-1/2)]
      have v : (1+m)^2 ≤ 9/4 := by nlinarith
      nlinarith [mul_le_mul_of_nonneg_right u (sq_nonneg (1+m))]
    nlinarith only [a, mul_le_mul_of_nonneg_left h (show 0 ≤ m*(1-m) by nlinarith),
      show 0 ≤ m*(1-m) by nlinarith]
  by_cases large : 1/2 ≤ p
  · refine ⟨p, ⟨le_rfl,order⟩, ?_⟩
    have b : 3*(m-p) ≤ 2*(1-p) := by
      nlinarith [mul_nonneg (sq_nonneg (m-1)) (show 0 ≤ m+2 by linarith)]
    nlinarith [mul_le_mul_of_nonneg_right b e,
      mul_le_mul_of_nonneg_right b (show 0 ≤ 1-p by linarith)]
  refine ⟨1/2, ⟨by linarith,by linarith⟩, ?_⟩
  have u : 0 ≤ 4-3*m^2 := by nlinarith
  nlinarith only [a, mul_nonneg u (sq_nonneg (1-3*m^2))]

/-- The left interval of length 1/√3 attains the bound. Its two
probabilities bracket one half, and its endpoint gap is maximal.
The variance inequality is tight at the attainable value r = 1/2. -/
theorem central_bit
    (c k : ℝ) (pos : 0 ≤ c) (root : 3*c^2 = 1)
    (lo : 1 ≤ k) (hi : k ≤ 3/2) :
    let p := c^3
    let q := p + k * (c-p)
    0 ≤ p ∧ p ≤ 1/2 ∧ 1/2 ≤ q ∧ q ≤ 1 ∧ 27 * (q-p)^2 = 4 * k^2 ∧
    ∀ r s : ℝ, 16 * k^2 * (r*(1-r)*s^2) ≤ 27 * ((q-p)*s)^2 := by
  intro p q
  have hc : 1/2 ≤ c := by nlinarith
  have hu : c ≤ 3/4 := by nlinarith
  have hp : 3*p = c := by unfold p; linarith only [congrArg (fun t => t*c) root]
  have step : q-p = k*(c-p) := by unfold q; ring
  have exactGap : 27 * (q-p)^2 = 4 * k^2 := by
    rw [step, show c-p = 2*c/3 by linarith]
    linarith only [congrArg (fun t => k^2 * t) root]
  refine ⟨by linarith, by linarith, ?_, ?_, exactGap, ?_⟩
  · linarith only [hc,step,mul_nonneg (sub_nonneg.mpr lo) (show 0 ≤ c-p by linarith)]
  · linarith only [hp,hu,step,
      mul_nonneg (sub_nonneg.mpr hi) (show 0 ≤ c-p by linarith)]
  · intro r s
    linarith only [congrArg (fun t => t*s^2) exactGap, sq_nonneg (k*s*(4*r-2))]

end QEDCore.BinaryMixture
