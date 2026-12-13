import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.Convex.Jensen
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

namespace QEDCore.RatioMixture
open Finset

variable {ι : Type*} [Fintype ι] [Nonempty ι]

/-- The largest local ratio dominates the aggregate one. Cross multiplication
lets a common power and scale pass through without extracting roots. -/
private theorem sum_power (f g : ι → ℝ) (hf : ∀ i, 0 < f i)
    (hg : ∀ i, 0 < g i) (d : ℕ) {A B : ℝ} (ha : 0 ≤ A)
    (h : ∀ i, A * f i ^ d ≤ B * g i ^ d) :
    A * (∑ i, f i) ^ d ≤ B * (∑ i, g i) ^ d := by
  have e : ∃ i, (∑ j, f j) * g i ≤ (∑ j, g j) * f i := by
    by_contra! bad
    have v := sum_lt_sum_of_nonempty univ_nonempty (fun i _ => bad i)
    rw [← mul_sum, ← mul_sum, mul_comm] at v
    exact (lt_irrefl _ v)
  obtain ⟨i, hi⟩ := e
  have hs : 0 ≤ ∑ j, g j := sum_nonneg (fun j _ => (hg j).le)
  apply le_of_mul_le_mul_right _ (pow_pos (hg i) d)
  calc
    _ = A * ((∑ j, f j) * g i) ^ d := by rw [mul_pow, mul_assoc]
    _ ≤ A * ((∑ j, g j) * f i) ^ d :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀
        (mul_nonneg (sum_nonneg fun j _ => (hf j).le) (hg i).le) hi d) ha
    _ = A * f i ^ d * (∑ j, g j) ^ d := by rw [mul_comm _ (f i), mul_pow, mul_assoc]
    _ ≤ B * g i ^ d * (∑ j, g j) ^ d :=
      mul_le_mul_of_nonneg_right (h i) (pow_nonneg hs d)
    _ = _ := by ring

/-- For exponent a/(a+d), proton shares are u and v across the two
charges. Kaon shares are u*r^d and v*s^d. P and K denote the two
aggregate antiparticle ratios. A local bound Kᵢ^(a+d) ≤ L Pᵢ^a
transfers with a ratio of moments. Equality follows by reversing charges
when the local bound is equality and L=1. Normalization is unnecessary. -/
theorem transfer (a d : ℕ) (u v r s : ι → ℝ)
    (hu : ∀ i, 0 < u i) (hv : ∀ i, 0 < v i)
    (hr : ∀ i, 0 < r i) (hs : ∀ i, 0 < s i)
    {K P L : ℝ} (hk : 0 < K)
    (localBound : ∀ i, (K * (v i * s i ^ d)) ^ (a+d) * u i ^ a ≤
      L * (P * v i) ^ a * (u i * r i ^ d) ^ (a+d)) :
    K ^ (a+d) * (∑ i, v i * s i ^ (a+d)) ^ d ≤
      L * P ^ a * (∑ i, u i * r i ^ (a+d)) ^ d := by
  apply sum_power _ _ (fun i => mul_pos (hv i) (pow_pos (hs i) _))
    (fun i => mul_pos (hu i) (pow_pos (hr i) _)) _ (pow_pos hk _).le
  intro i
  apply le_of_mul_le_mul_right _ (mul_pos (pow_pos (hv i) a) (pow_pos (hu i) a))
  have h := localBound i
  simp only [mul_pow, ← pow_mul] at h ⊢
  rw [pow_add (v i), pow_add (u i), Nat.mul_comm d (a+d)] at h
  convert h using 1 <;> ring

omit [Nonempty ι] in
/-- Sharp endpoint bound for a normalized density z between lo and hi.
Use t=(a+d)/d and z=r^d for the moment in transfer. -/
theorem moment (w z : ι → ℝ) {lo hi t : ℝ}
    (hw : ∀ i, 0 ≤ w i) (mass : ∑ i, w i = 1) (mean : ∑ i, w i * z i = 1)
    (hl : 0 ≤ lo) (span : lo < hi) (hz : ∀ i, lo ≤ z i ∧ z i ≤ hi)
    (ht : 1 ≤ t) :
    1 ≤ ∑ i, w i * (z i ^ t) ∧
    (hi - lo) * (∑ i, w i * (z i ^ t)) ≤
      (hi - 1) * lo ^ t + (1 - lo) * hi ^ t := by
  have cv := convexOn_rpow ht
  constructor
  · have h := cv.map_sum_le (fun i _ => hw i) mass
      (fun i _ => show z i ∈ Set.Ici (0:ℝ) from hl.trans (hz i).1)
    simpa only [smul_eq_mul, mean, Real.one_rpow] using h
  have hd := sub_pos.mpr span
  have chord (i : ι) : (hi-lo) * z i ^ t ≤ (hi-z i) * lo ^ t + (z i-lo) * hi ^ t := by
    have h := cv.2 (show lo ∈ Set.Ici (0:ℝ) from hl)
      (show hi ∈ Set.Ici (0:ℝ) from hl.trans span.le)
      (div_nonneg (sub_nonneg.mpr (hz i).2) hd.le)
      (div_nonneg (sub_nonneg.mpr (hz i).1) hd.le)
      (by field_simp; ring)
    simp only [smul_eq_mul] at h
    rw [show (hi-z i)/(hi-lo)*lo+(z i-lo)/(hi-lo)*hi = z i by field_simp; ring] at h
    field_simp at h
    linarith
  calc
    _ ≤ ∑ i, ((hi * w i - w i * z i) * lo ^ t + (w i * z i - lo * w i) * hi ^ t) := by
      rw [mul_sum]
      refine sum_le_sum fun i _ => ?_
      linarith [mul_le_mul_of_nonneg_left (chord i) (hw i)]
    _ = _ := by
      rw [sum_add_distrib, ← sum_mul, ← sum_mul, sum_sub_distrib, sum_sub_distrib,
        ← mul_sum, ← mul_sum, mean, mass, mul_one, mul_one]

private theorem optimize {a b c w m : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hc : 0 < c) (hw : 0 < w) (hm : 0 ≤ m)
    (bound : c * m ≤ w * (a - b * w^4)) :
    3125 * b * c^4 * m^4 ≤ 256 * a^5 := by
  let y := a - b * w^4
  have hy : 0 ≤ y := nonneg_of_mul_nonneg_right
    ((mul_nonneg hc.le hm).trans bound) hw
  calc
    _ = 3125 * b * (c * m)^4 := by ring
    _ ≤ 3125 * b * (w * y)^4 := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (mul_nonneg hc.le hm) bound 4) (by positivity)
    _ = 3125 * (a - y) * y^4 := by unfold y; ring
    _ ≤ _ := by
      rw [← sub_nonneg, show 256 * a^5 - 3125 * (a-y) * y^4 =
        (5*y - 4*a)^2 * (125*y^3 + 75*a*y^2 + 40*a^2*y + 16*a^3) by ring]
      positivity

omit [Nonempty ι] in
/-- A fifth-power specialization of the generalized Kantorovich inequality.
Only the relative spread of the density matters. The lower end w^4 is
eliminated. The bound is in polynomial form for rational comparison. -/
theorem spread (u r : ι → ℝ) {w c : ℝ}
    (hu : ∀ i, 0 ≤ u i) (mass : ∑ i, u i = 1)
    (mean : ∑ i, u i * (r i)^4 = 1)
    (hw : 0 < w) (hc : 1 < c)
    (hr : ∀ i, w ≤ r i ∧ r i ≤ w*c) :
    3125 * (c^5 - c^4) * (c^4-1)^4 * (∑ i, u i * r i^5)^4 ≤
    256 * (c^5-1)^5 := by
  have hcp : 0 < c := by linarith
  have h4 : 1 < c^4 := one_lt_pow₀ hc (by decide)
  have h5 : c^4 < c^5 := by rw [pow_succ]; nlinarith
  have idPow (x : ℝ) (hx : 0 ≤ x) : (x^4) ^ ((5:ℝ)/4) = x^5 := by
    rw [← Real.rpow_natCast_mul hx]
    norm_num
  have hp (i : ι) := hw.trans_le (hr i).1
  have h := (moment u (fun i => (r i)^4) hu mass mean (pow_pos hw 4).le
    (show w^4 < (w*c)^4 by rw [mul_pow]; nlinarith [pow_pos hw 4])
    (fun i => ⟨pow_le_pow_left₀ hw.le (hr i).1 4,
      pow_le_pow_left₀ (hp i).le (hr i).2 4⟩)
    (show (1:ℝ) ≤ 5/4 by norm_num)).2
  simp only [idPow w hw.le, idPow (w*c) (mul_pos hw hcp).le,
    fun i => idPow (r i) (hp i).le] at h
  apply optimize (w := w) (by linarith) (sub_pos.mpr h5)
    (sub_pos.mpr h4) hw (sum_nonneg fun i _ => mul_nonneg (hu i) (pow_pos (hp i) 5).le)
  apply le_of_mul_le_mul_left _ (pow_pos hw 4)
  convert h using 1 <;> ring

/-- All local powers together with the positive-charge composition bound
imply this observable inequality. u,v are the normalized proton and
antiproton weights. No absolute yield scale or bin count enters the bound. -/
theorem fifth (u v r s : ι → ℝ) {w c P K L : ℝ}
    (hu : ∀ i, 0 < u i) (hv : ∀ i, 0 < v i)
    (hw : 0 < w) (hc : 1 < c) (hs : ∀ i, 0 < s i)
    (hr : ∀ i, w ≤ r i ∧ r i ≤ w*c)
    (mu : ∑ i, u i = 1) (mv : ∑ i, v i = 1)
    (nu : ∑ i, u i * (r i)^4 = 1) (nv : ∑ i, v i * (s i)^4 = 1)
    (hp : 0 < P) (hk : 0 < K) (hl : 0 < L)
    (bound : ∀ i, (K * (v i * s i ^ 4)) ^ 5 * u i ≤
      L * (P * v i) * (u i * r i ^ 4) ^ 5) :
    3125 * (c^5 - c^4) * (c^4-1)^4 * K^5 ≤ L * P * (256 * (c^5-1)^5) := by
  have cv := convexOn_rpow (show (1:ℝ) ≤ 5/4 by norm_num)
  have lo := cv.map_sum_le (fun i _ => (hv i).le) mv
    (fun i _ => show (s i)^4 ∈ Set.Ici (0:ℝ) from (pow_pos (hs i) 4).le)
  simp only [smul_eq_mul, nv, Real.one_rpow] at lo
  have idPow (i : ι) : ((s i)^4) ^ ((5:ℝ)/4) = (s i)^5 := by
    rw [← Real.rpow_natCast_mul (hs i).le]
    norm_num
  simp only [idPow] at lo
  have tr := transfer 1 4 u v r s hu hv (fun i => hw.trans_le (hr i).1)
    hs (P := P) (L := L) hk (by simpa using bound)
  norm_num at tr
  have upper := spread u r (fun i => (hu i).le) mu nu hw hc hr
  have h4 : 1 < c^4 := one_lt_pow₀ hc (by decide)
  have h5 : c^4 < c^5 := by rw [pow_succ]; nlinarith
  let D := 3125 * (c^5-c^4) * (c^4-1)^4
  have hd : 0 ≤ D := by unfold D; have := sub_pos.mpr h5; positivity
  have h := le_trans (le_mul_of_one_le_right (pow_pos hk 5).le (one_le_pow₀ lo)) tr
  calc
    D * K^5 ≤ D * (L * P * (∑ i, u i * r i^5)^4) := mul_le_mul_of_nonneg_left h hd
    _ = L * P * (D * (∑ i, u i * r i^5)^4) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left upper (mul_pos hl hp).le

end QEDCore.RatioMixture
