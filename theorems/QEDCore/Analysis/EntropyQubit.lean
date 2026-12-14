import QEDCore.Analysis.EntropyMarginal
import QEDCore.Analysis.PolarizationStability

open MeasureTheory intervalIntegral Matrix
open scoped Kronecker Matrix
namespace QEDCore.EntropyCompression
noncomputable section

def gain (s t : ℝ) := 1 / (1-(2*t-1)^2*s)
def factor (s : ℝ) := ∫ t in (0:ℝ)..1, gain s t

private theorem gi {s : ℝ} (hs : s < 1) :
    IntervalIntegrable (gain s) volume 0 1 := by
  apply ContinuousOn.intervalIntegrable
  rw [Set.uIcc_of_le zero_le_one]
  unfold gain
  apply ContinuousOn.div continuousOn_const (show ContinuousOn (fun t : ℝ => 1-(2*t-1)^2*s) _ by fun_prop)
  intro x hx
  have hx' : (2*x-1)^2 ≤ 1 := by nlinarith [hx.1,hx.2]
  by_cases h : s ≤ 0
  · nlinarith [mul_nonpos_of_nonneg_of_nonpos (sq_nonneg (2*x-1)) h]
  · nlinarith [mul_le_mul_of_nonneg_right hx' (lt_of_not_ge h).le]

private theorem formula (r : ℝ) (hr : 0 < r) (hr' : r < 1) :
    2*r*factor (r^2) = Real.log (1+r) - Real.log (1-r) := by
  let f := fun t : ℝ => (2*r*t+(1-r))⁻¹
  have hh (t : ℝ) (ht : t ∈ Set.Icc (0:ℝ) 1) : 0 < 2*r*t+(1-r) := by
    nlinarith [mul_nonneg hr.le ht.1]
  have hf : ContinuousOn f (Set.Icc 0 1) :=
    ContinuousOn.inv₀ (show ContinuousOn (fun t : ℝ => 2*r*t+(1-r)) _ by fun_prop) (fun t ht => (hh t ht).ne')
  have hb (t : ℝ) (ht : t ∈ Set.Icc (0:ℝ) 1) : 1-t ∈ Set.Icc (0:ℝ) 1 :=
    ⟨by linarith [ht.2],by linarith [ht.1]⟩
  have hf' : ContinuousOn (fun t => f (1-t)) (Set.Icc 0 1) :=
    hf.comp (by fun_prop) hb
  have aux : 2 * factor (r^2) = (∫ t in (0:ℝ)..1, f t) + ∫ t in (0:ℝ)..1, f (1-t) := by
    rw [factor, ← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_add]
    · apply intervalIntegral.integral_congr
      rw [Set.uIcc_of_le zero_le_one]
      intro t ht
      have hp := hh t ht
      have hq := hh (1-t) (hb t ht)
      have hd : 0 < 1-(2*t-1)^2*r^2 := by nlinarith [mul_pos hp hq]
      change 2 * (1/(1-(2*t-1)^2*r^2)) = (2*r*t+(1-r))⁻¹+(2*r*(1-t)+(1-r))⁻¹
      rw [← one_div (2*r*t+(1-r)),← one_div (2*r*(1-t)+(1-r)), div_add_div _ _ hp.ne' hq.ne', ← mul_div_assoc,
        div_eq_div_iff hd.ne' (mul_pos hp hq).ne']
      ring
    · apply ContinuousOn.intervalIntegrable
      rwa [Set.uIcc_of_le zero_le_one]
    · apply ContinuousOn.intervalIntegrable
      rwa [Set.uIcc_of_le zero_le_one]
  rw [integral_comp_sub_left f 1,sub_self,sub_zero] at aux
  have hi : factor (r^2) = ∫ t in (0:ℝ)..1, f t := by linarith
  rw [hi]
  unfold f
  rw [mul_integral_comp_mul_add (f := fun t : ℝ => t⁻¹)]
  rw [show 2*r*0+(1-r)=1-r by ring,show 2*r*1+(1-r)=1+r by ring,
    integral_inv_of_pos (by linarith) (by linarith),Real.log_div (by linarith) (by linarith)]

private theorem plane (r m v : ℝ) (hr : r^2 < 1) (hv : 0 < v) :
    factor (1-v^2) * (r^2-1+2*(1-m)*v-v^2) ≤ factor (r^2) * ((1-m)^2+r^2-1) := by
  have h : 1-v^2 < 1 := by nlinarith
  unfold factor
  rw [← intervalIntegral.integral_mul_const, ← intervalIntegral.integral_mul_const]
  apply intervalIntegral.integral_mono_on_of_le_Ioo zero_le_one
    ((gi h).mul_const _) ((gi hr).mul_const _)
  intro t ht
  have ht' : (2*t-1)^2 < 1 := by nlinarith [ht.1,ht.2]
  simpa only [gain,one_div,inv_mul_eq_div] using
    QEDCore.PolarizationStability.support (1-m) v (r^2) ((2*t-1)^2) (sq_nonneg _) ht' hr.le

def qubit (r : ℝ) (i : Bool) := if i then (1+r)/2 else (1-r)/2

private theorem qubit_rate (r : ℝ) (A : Matrix Bool Bool ℂ) :
    rate (src (qubit r)) (dst (qubit r)) (flat A) =
    ((1+r)/2 * Complex.normSq (A false true) - (1-r)/2 * Complex.normSq (A true false)) *
    (Real.log ((1+r)/2) - Real.log ((1-r)/2)) := by
  simp [rate,Idx,Fintype.sum_prod_type,src,dst,flat,qubit,Complex.normSq_apply]
  ring

/-- Qubit spectral entropy rate supports the network plane. The two
transition magnitudes are those of the lowering operator in a marginal
eigenbasis. For pure marginals the finite-rate case is ground only. -/
theorem qubit_plane (r m v : ℝ) (A : Matrix Bool Bool ℂ)
    (hr : 0 ≤ r) (hr' : r ≤ 1) (hv : 0 < v)
    (h0 : r = 0 → m = 0) (h1 : r = 1 → m = 1)
    (ha : 4*r^2 * Complex.normSq (A false true) = (r-m)^2)
    (hb : 4*r^2 * Complex.normSq (A true false) = (r+m)^2) :
    factor (1-v^2) * (r^2-1+2*(1-m)*v-v^2) ≤
      2 * rate (src (qubit r)) (dst (qubit r)) (flat A) := by
  rw [qubit_rate]
  rcases hr'.eq_or_lt with h|h
  · subst r
    rw [h1 rfl] at ha ⊢
    have hz : Complex.normSq (A false true) = 0 := by linarith
    have hpos : 0 ≤ factor (1-v^2) := by
      apply intervalIntegral.integral_nonneg zero_le_one
      intro t ht
      have ht' : (2*t-1)^2 ≤ 1 := by nlinarith [ht.1,ht.2]
      apply one_div_nonneg.mpr
      nlinarith [mul_nonneg (sq_nonneg (2*t-1)) (sq_nonneg v)]
    simp [hz, mul_nonneg hpos (sq_nonneg v)]
  apply le_trans (plane r m v (by nlinarith) hv)
  rcases hr.eq_or_lt with hr0|hp
  · rw [← hr0,h0 hr0.symm]
    simp
  have hl : Real.log ((1+r)/2) - Real.log ((1-r)/2) = 2*r*factor (r^2) := by
    rw [formula r hp h,Real.log_div (by linarith) (by norm_num),
      Real.log_div (by linarith) (by norm_num)]
    ring
  rw [hl]
  apply le_of_mul_le_mul_left _ hp
  have hh := congrArg (fun x : ℝ => x * ((1+r)*factor (r^2))) ha
  have hk := congrArg (fun x : ℝ => x * ((1-r)*factor (r^2))) hb
  linarith only [hh,hk]

/-- Real rotation into the eigenbasis of the aligned marginal. -/
def turn (s t : ℝ) : Matrix Bool Bool ℂ :=
  fun i j => if i = j then s else if i then -t else t

def lowering : Matrix Bool Bool ℂ :=
  fun i j => if i && !j then 1 else 0

def jump (s t : ℝ) := (turn s t)ᴴ * lowering * turn s t

private lemma weights (s t : ℝ) :
    Complex.normSq (jump s t false true) = (t^2)^2 ∧
    Complex.normSq (jump s t true false) = (s^2)^2 := by
  simp [jump,Matrix.mul_apply,turn,lowering,Complex.normSq_apply]
  constructor <;> ring

/-- Entropy-rate lower bound in the joint eigenbasis, with a diagonal
marginal after rotation. The rotation fixes polarization m=r(s²-t²)
and aligned coherence 2rst. -/
theorem joint_plane {e : Type} [Fintype e] [DecidableEq e]
    (p : Bool × e → ℝ) (V : Joint Bool e) (U : Matrix e e ℂ)
    (hv : V * Vᴴ = 1) (hu : U * Uᴴ = 1) (hu' : Uᴴ * U = 1)
    (r s t m v : ℝ) (hr : 0 ≤ r) (hr' : r ≤ 1) (hpos : 0 < v)
    (hn : s^2+t^2=1) (hm : m=r*(s^2-t^2)) (hpure : r=1 → m=1)
    (hmarg : ∀ A : Matrix Bool Bool ℂ,
      trace ((V * pop p * Vᴴ) * (A ⊗ₖ (1 : Matrix e e ℂ))) = trace (pop (qubit r) * A))
    (hf : ∀ i, Valid (src p i) (dst p i) (flat (embed V U (jump s t)) i)) :
    factor (1-v^2) * (m^2+(2*r*s*t)^2-1+2*(1-m)*v-v^2) ≤
      2 * rate (src p) (dst p) (flat (embed V U (jump s t))) := by
  have h0 : r = 0 → m = 0 := by intro h; rw [hm,h,zero_mul]
  have hminus : r-m = 2*r*t^2 := by nlinarith [congrArg (fun a : ℝ => r*a) hn]
  have hplus : r+m = 2*r*s^2 := by nlinarith [congrArg (fun a : ℝ => r*a) hn]
  have hc : ∀ i, Valid (src (qubit r) i) (dst (qubit r) i) (flat (jump s t) i) := by
    rintro ⟨⟨i,j⟩,b⟩
    rcases hr'.eq_or_lt with he|he
    · have hz : t=0 := by nlinarith [hpure he]
      subst r
      subst t
      cases i <;> cases j <;> cases b <;>
        norm_num [Valid,src,dst,flat,qubit,jump,turn,lowering,Matrix.mul_apply]
    · cases i <;> cases j <;> simp [Valid,src,dst,qubit] <;> grind
  have hlo := marginal p (qubit r) V U hv hu hu' hmarg (jump s t) hf hc
  have ha : 4*r^2 * Complex.normSq (jump s t false true) = (r-m)^2 := by
    rw [(weights s t).1,hminus]; ring
  have hb : 4*r^2 * Complex.normSq (jump s t true false) = (r+m)^2 := by
    rw [(weights s t).2,hplus]; ring
  have hq : m^2+(2*r*s*t)^2 = r^2 := by
    rw [hm]
    calc
      _ = r^2*(s^2+t^2)^2 := by ring
      _ = r^2 := by rw [hn]; ring
  rw [hq]
  exact (qubit_plane r m v _ hr hr' hpos h0 hpure ha hb).trans (by linarith)

/-- Integrate the plane under any probability measure (e.g., sites
weighted by decay rate times normalized time). S is squared effective
length and u is one minus polarization. No discretization is required. -/
theorem integrated {Ω : Type} [MeasurableSpace Ω]
    (μ : Measure Ω) [IsProbabilityMeasure μ] (u S F : Ω → ℝ) (v : ℝ)
    (hu : Integrable u μ) (hs : Integrable S μ) (hf : Integrable F μ)
    (mean : ∫ i, u i ∂μ = v)
    (supporting : ∀ᵐ i ∂μ, factor (1-v^2) * (S i - 1 + 2*u i*v - v^2) ≤ 2 * F i) :
    factor (1-v^2) * ((∫ i, S i ∂μ) - 1 + v^2) ≤ 2 * ∫ i, F i ∂μ := by
  have h1 : Integrable (fun i => S i - 1) μ := hs.sub (integrable_const (1:ℝ))
  have h2 := (hu.const_mul 2).mul_const v
  have h12 : Integrable (fun i => S i - 1 + 2*u i*v) μ := h1.add h2
  have h3 : Integrable (fun i => S i - 1 + 2*u i*v - v^2) μ := h12.sub (integrable_const (v^2))
  have h := MeasureTheory.integral_mono_ae
    (h3.const_mul (factor (1-v^2))) (hf.const_mul 2) supporting
  rw [MeasureTheory.integral_const_mul,MeasureTheory.integral_const_mul,
    MeasureTheory.integral_sub h12 (integrable_const (v^2)),
    MeasureTheory.integral_add h1 h2,
    MeasureTheory.integral_sub hs (integrable_const (1:ℝ)),
    MeasureTheory.integral_mul_const,MeasureTheory.integral_const_mul,mean] at h
  simp only [MeasureTheory.integral_const,probReal_univ,one_smul] at h
  linarith only [h]

end
end QEDCore.EntropyCompression
