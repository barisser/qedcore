import QEDCore.Analysis.BellCertificate
import Mathlib.Analysis.Real.Sqrt

noncomputable section
namespace QEDCore.BellFidelity
set_option maxHeartbeats 600000

def k : ℝ := (Real.sqrt 5-1)/8
def beta : ℝ := (1-2*k)/10

theorem constants : 3/20 < k ∧ 6909/100000 ≤ beta ∧ beta ≤ 691/10000 ∧
    16*k^2+4*k-1 = 0 := by
  have sq := Real.sq_sqrt (show (0:ℝ) ≤ 5 by norm_num)
  have l : (223606:ℝ)/100000 ≤ Real.sqrt 5 := by nlinarith [Real.sqrt_nonneg 5]
  have u : Real.sqrt 5 ≤ (223607:ℝ)/100000 := by nlinarith
  unfold beta k
  refine ⟨by linarith, by linarith, by linarith, by linarith⟩

/-- Scalar consequences of the two trace equations. The last inequality
retains the phase of the off-diagonal rows for every multiplier H. -/
structure Moments (b d c r x y w j p : ℝ) : Prop where
  hb : 0 ≤ b
  hd : 0 ≤ d
  hc : 0 ≤ c
  hr : 0 ≤ r
  hx : 0 ≤ x
  hy : 0 ≤ y
  hw : w ≤ y^2
  hj : j ≤ x*y
  hjl : -(x*y) ≤ j
  hwl : -(y^2) ≤ w
  purity : c^2 = b-3*b^2-d^2-(r^2+(x^2+3*y^2)/2-j)
  cubic : 2*(b-d)*(b*(1-4*b)+(b-d)*(1-2*b)-(r^2+(x^2+3*y^2)/2-j)) +
    2*(1+d-5*b)*r^2 + (2*d-2*r)*x^2 + (3-10*b-4*d-4*r)*y^2 -
    6*p + 2*c*w + 2*(b-d)*j - 2*r*x*y ≤ 0
  cross : ∀ H : ℝ, ∃ z : ℝ, z^2 = (36*c^2+H^2)*y^2+12*c*H*w ∧ 6*p+H*j ≤ x*z

/-- Rigidity at and above the conjectured fidelity. -/
theorem rigidity {b d c r x y w j p : ℝ}
    (M : Moments b d c r x y w j p) (target : b+k ≤ c) :
    b = beta ∧ d = beta ∧ c = beta+k ∧ r = 0 ∧ x = 0 ∧ y = 0 := by
  obtain ⟨hb,hd,hc,hr,hx,hy,hw,hj,hjl,hwl,purity,cubic,cross⟩ := M
  obtain ⟨hk,hl,hu,hk2⟩ := constants
  let L := r^2+(x^2+3*y^2)/2-j
  have hL : r^2+(x-y)^2/2+y^2 ≤ L := by unfold L; linarith
  have hR : r^2 ≤ L := by nlinarith only [hL,sq_nonneg (x-y),sq_nonneg y]
  have hl0 : 0 ≤ L := (sq_nonneg r).trans hR
  have hc2 : c^2 = b-3*b^2-d^2-L := purity
  have ht := pow_le_pow_left₀ (show 0 ≤ b+k by linarith) target 2
  have id : b-4*b^2-(b+k)^2 = -5*(b-beta)^2 := by
    unfold beta
    linarith only [hk2]
  have gap : L ≤ (b-d)*(b+d)-5*(b-beta)^2 := by linarith only [hc2,ht,id]
  have bpos : 0 < b := by linarith only [hc2,hl0,sq_nonneg d,sq_nonneg b,pow_pos (show 0 < c by linarith) 2]
  have bmax : b ≤ 1/7 := by
    by_contra! bad
    have big := pow_le_pow_left₀ (show 0 ≤ b+3/20 by linarith)
      (show b+3/20 ≤ c by linarith) 2
    nlinarith only [big,hc2,hl0,sq_nonneg d,bad,sq_nonneg (b-1/7)]
  have sd : d ≤ b := by
    by_contra! bad
    nlinarith only [gap,hl0,sq_nonneg (b-beta),
      mul_neg_of_neg_of_pos (sub_neg.mpr bad) (show 0 < b+d by linarith)]
  rcases sd.eq_or_lt with eq|lt
  · have he : b = beta := by nlinarith only [gap,hl0,congrArg (fun z : ℝ => z^2) eq]
    have zero : L = 0 := by rw [eq] at gap; nlinarith only [gap,hl0,sq_nonneg (b-beta)]
    have ce : c = b+k := by
      nlinarith only [id,hc2,zero,congrArg (fun z : ℝ => z^2) eq,
        show (b-beta)^2 = 0 by rw [he]; ring,hc,show 0 ≤ b+k by linarith]
    exact ⟨he,eq.trans he,by rw [ce,he],by nlinarith only [zero,hR],
      by nlinarith only [zero,hL,sq_nonneg r,sq_nonneg (x-2*y),sq_nonneg y],
      by nlinarith only [zero,hL,sq_nonneg r,sq_nonneg (x-y)]⟩
  have gpos : 0 < 2*(b-d)*(b*(1-4*b)+(b-d)*(1-2*b)-L) := by
    have h : 0 < 1-4*b := by linarith
    apply mul_pos (by linarith)
    nlinarith only [gap, sq_nonneg (b-beta), mul_pos bpos h,
      mul_pos (sub_pos.mpr lt) (show 0 < 1-3*b-d by linarith)]
  have lp : 0 < L := by
    by_contra! h
    have xr : x = 0 := by nlinarith only [h,hL,sq_nonneg r,sq_nonneg (x-y),sq_nonneg y,sq_nonneg (x-2*y)]
    have yr : y = 0 := by nlinarith only [h,hL,sq_nonneg r,sq_nonneg (x-y)]
    have rr : r = 0 := by nlinarith only [hR,h]
    have jj : j = 0 := by unfold L at hl0 h; rw [xr,yr,rr] at hl0 h; linarith
    obtain ⟨z,_,pz⟩ := cross 0
    unfold L at gpos
    rw [xr,yr,rr,jj] at cubic gpos
    rw [xr] at pz
    rw [yr] at hw
    rw [yr] at hwl
    have ww : w = 0 := by linarith
    rw [ww] at cubic
    linarith
  obtain ⟨q,A,B,R,C,K,hq,qb,ha,aa,bb,rr,cc,kk,det⟩ :=
    cover b d c r L ((b-d)/b) beta hb bmax (div_nonneg (by linarith) hb)
      ((div_le_one bpos).mpr (by linarith)) hb bmax (div_nonneg (by linarith) hb)
      ((div_le_one bpos).mpr (by linarith)) hl hu (by field_simp) lp hR gap (by linarith)
  obtain ⟨z,hz,hcross⟩ := cross (q-2*(b-d))
  have lower : (2*(1+d-5*b)+q)*r^2 + (A*x^2+B*y^2+2*c*w-x*(z+2*R*y)) ≤ 0 := by
    unfold L at hq
    linarith only [cubic,hcross,hq,mul_le_mul_of_nonneg_right aa (sq_nonneg x),
      mul_le_mul_of_nonneg_right bb (sq_nonneg y),mul_le_mul_of_nonneg_right rr (mul_nonneg hx hy)]
  have coef : 0 < 2*(1+d-5*b)+q := by linarith
  by_cases nz : 0 < x ∨ 0 < y
  · have pos := phase_elimination A B c (q-2*(b-d)) R C K x y w z ha hc (by linarith)
      (by linarith) cc kk hy hw hz (by linarith) det nz
    linarith only [pos,lower,mul_nonneg coef.le (sq_nonneg r)]
  push Not at nz
  have xx : x = 0 := by linarith [nz.1]
  have yy : y = 0 := by linarith [nz.2]
  rw [yy] at hw hwl
  have ww : w = 0 := by linarith
  rw [xx,yy,ww] at lower
  have rz : r = 0 := by
    by_contra! ne
    linarith only [lower,mul_pos coef (sq_pos_of_ne_zero ne)]
  rw [xx] at hj hjl
  have jz : j = 0 := by linarith
  unfold L at lp
  rw [xx,yy,rz,jz] at lp
  linarith

end QEDCore.BellFidelity
