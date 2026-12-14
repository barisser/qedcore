import QEDCore.Analysis.BellFidelity
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

noncomputable section
namespace QEDCore.BellFidelity

set_option maxHeartbeats 2000000

/-- Multipliers and outward bounds used in phase elimination. -/
def Feasible (b d c r L : ℝ) : Prop :=
  ∃ q A B R C K : ℝ,
    q*L ≤ 2*(b-d)*(b*(1-4*b)+(b-d)*(1-2*b)-L) ∧
    3*b ≤ q ∧ 0 < A ∧ A ≤ 2*d+q/2-2*r ∧ B ≤ 3-14*b+4*(b-d)+3*q/2-4*r ∧
    r ≤ R ∧ c ≤ C ∧ q-2*(b-d) ≤ K ∧
    (6*C+K+2*R)^2 < 4*A*(B+2*C)

/-- A box for b and z = (b-d)/b. The interval for β encloses the
unique tangent point of the quadratic bound. -/
def Covers (l u m n : ℝ) : Prop :=
  ∀ b d c r L z β : ℝ,
    l ≤ b → b ≤ u → m ≤ z → z ≤ n → 0 ≤ b → b ≤ 1/7 → 0 ≤ z → z ≤ 1 →
    6909/100000 ≤ β → β ≤ 691/10000 →
    b-d = b*z → 0 < L → r^2 ≤ L →
    L ≤ (b-d)*(b+d)-5*(b-β)^2 → c^2 ≤ b-3*b^2-d^2 → Feasible b d c r L

theorem splitB {l u m n : ℝ} (t : ℝ) (a : Covers l t m n) (b : Covers t u m n) :
    Covers l u m n := by
  intro x d c r L z β hl hu
  rcases le_total x t with h|h
  · exact a x d c r L z β hl h
  · exact b x d c r L z β h hu

theorem splitZ {l u m n : ℝ} (t : ℝ) (a : Covers l u m t) (b : Covers l u t n) :
    Covers l u m n := by
  intro x d c r L z β hl hu hm hn
  rcases le_total z t with h|h
  · exact a x d c r L z β hl hu hm h
  · exact b x d c r L z β hl hu h hn

/-- e bounds the distance to β from below. M bounds the loss from above.
Empty boxes are discharged by M ≤ 0. Otherwise the certificate supplies
square root bounds R,C and a feasible multiplier q. -/
theorem tile {l u m n : ℝ} (e M R C q : ℝ)
    (cert : 0 ≤ l ∧ u ≤ 1/7 ∧ 0 ≤ m ∧ n ≤ 1 ∧
      (e = 0 ∨ u+e ≤ 6909/100000 ∧ 0 ≤ e ∨ 691/10000+e ≤ l ∧ 0 ≤ e) ∧
      M = u^2*n*(2-n)-5*e^2 ∧
      (M ≤ 0 ∨
       (0 ≤ R ∧ M ≤ R^2 ∧ 0 ≤ C ∧ u-3*u^2-(l*(1-n))^2 ≤ C^2 ∧
        3*u ≤ q ∧ q*(2-m)*M ≤ 2*(1-4*u)*(1+m)*(M+5*e^2) ∧
        0 < 2*l*(1-n)+q/2-2*R ∧
        (6*C+(q-2*l*m)+2*R)^2 <
          4*(2*l*(1-n)+q/2-2*R)*(3-14*u+4*l*m+3*q/2-4*R+2*C)))) :
    Covers l u m n := by
  rintro b d c r L z β hl hu hm hn hb hb' hz hz' hβ hβ' hs hL hr hgap hc
  obtain ⟨hl0,hu1,hm0,hn1,he,hM,hrest⟩ := cert
  have he2 : e^2 ≤ (b-β)^2 := by
    rcases he with h|⟨h,he⟩|⟨h,he⟩
    · rw [h]; simpa using sq_nonneg (b-β)
    · nlinarith [show e ≤ β-b by linarith]
    · nlinarith [show e ≤ b-β by linarith]
  have hd : l*(1-n) ≤ d := by
    nlinarith only [hs,mul_le_mul hl (sub_le_sub_left hn 1) (sub_nonneg.mpr hn1) hb]
  have hbound : L+5*e^2 ≤ b^2*z*(2-z) := by
    have id : (b-d)*(b+d) = b^2*z*(2-z) := by
      rw [show d = b-b*z by linarith]; ring
    linarith
  have hLM : L ≤ M := by
    have p : z*(2-z) ≤ n*(2-n) := by nlinarith
    nlinarith only [hM,hbound,mul_le_mul (pow_le_pow_left₀ hb hu 2) p
      (mul_nonneg hz (by linarith : 0 ≤ 2-z)) (sq_nonneg u)]
  rcases hrest with bad|⟨hR,hR',hC,hC',hq,hq',ha,det⟩
  · exact False.elim (by linarith)
  have hrR : r ≤ R := by nlinarith
  have hcC : c ≤ C := by
    have hdd := pow_le_pow_left₀ (mul_nonneg hl0 (sub_nonneg.mpr hn1)) hd 2
    have hbu : b-3*b^2 ≤ u-3*u^2 := by
      nlinarith only [mul_nonneg (sub_nonneg.mpr hu) (show 0 ≤ 1-3*(b+u) by linarith)]
    nlinarith
  have hsm := mul_le_mul hl hm hm0 hb
  refine ⟨q,2*l*(1-n)+q/2-2*R,3-14*u+4*l*m+3*q/2-4*R,R,C,q-2*l*m,
    ?_,by linarith,ha,by linarith,by linarith,hrR,hcC,by linarith,det⟩
  have P : 0 ≤ 2*(1-4*u)*(1+m) := by
    have : 0 ≤ 1-4*u := by linarith
    positivity
  have g : q*(2-m)*L ≤ 2*(1-4*u)*(1+m)*(L+5*e^2) := by
    apply le_of_mul_le_mul_left _ (show 0 < M by linarith)
    nlinarith only [mul_le_mul_of_nonneg_right hq' hL.le,
      mul_nonneg (mul_nonneg P (sq_nonneg e)) (sub_nonneg.mpr hLM)]
  have g' : q*(2-z)*L ≤ 2*(1-4*b)*(1+z)*(b^2*z*(2-z)) := by
    have p := mul_le_mul (show 2*(1-4*u) ≤ 2*(1-4*b) by linarith)
      (show 1+m ≤ 1+z by linarith) (by linarith) (by linarith)
    exact le_trans (by nlinarith only [mul_nonneg (mul_nonneg (show 0 ≤ q by linarith)
      (sub_nonneg.mpr hm)) hL.le] : q*(2-z)*L ≤ q*(2-m)*L)
      (g.trans (mul_le_mul p hbound (by positivity) (P.trans p)))
  have w : b*(1-4*b)*(1+z) ≤ b*(1-4*b)+(b-d)*(1-2*b)-L := by
    nlinarith only [hgap,sq_nonneg (b-β),sq_nonneg (b-d),
      congrArg (fun x : ℝ => x*(1-4*b)) hs]
  have id : q*L ≤ 2*(b-d)*(b*(1-4*b)*(1+z)) := by
    apply le_of_mul_le_mul_left _ (show 0 < 2-z by linarith)
    rw [hs]
    linarith only [g']
  exact id.trans (mul_le_mul_of_nonneg_left w (by rw [hs]; positivity))

set_option maxHeartbeats 12000000
set_option maxRecDepth 4096

/-- Rational subdivision certificate. Every leaf is checked by the kernel. -/
theorem cover : Covers 0 (1/7) 0 1 := by
  apply splitB (1/14)
  apply splitZ (1/2)
  apply splitB (1/28)
  exact tile (23363/700000) (-452079769/98000000000) (0) (0) (0) (by norm_num)
  apply splitZ (1/4)
  apply splitB (3/56)
  exact tile (10863/700000) (2521053/49000000000) (7173/1000000) (26293/125000) (21484375/1120468) (by norm_num)
  apply splitZ (1/8)
  exact tile (0) (15/12544) (34581/1000000) (116109/500000) (5/7) (by norm_num)
  exact tile (0) (1/448) (23623/500000) (23347/100000) (6/7) (by norm_num)
  apply splitB (3/56)
  exact tile (10863/700000) (92932731/98000000000) (6159/200000) (211289/1000000) (429687500/168655697) (by norm_num)
  exact tile (0) (3/784) (61859/1000000) (235383/1000000) (50/49) (by norm_num)
  exact tile (0) (1/196) (71429/1000000) (118451/500000) (10/7) (by norm_num)
  apply splitZ (1/2)
  apply splitB (3/28)
  apply splitZ (1/4)
  apply splitB (5/56)
  apply splitZ (1/8)
  apply splitB (9/112)
  exact tile (163/70000) (93221459/62720000000) (38553/1000000) (238913/1000000) (1803515625/2610200852) (by norm_num)
  exact tile (197/17500) (19361771/15680000000) (1757/50000) (122909/500000) (263671875/271064794) (by norm_num)
  apply splitB (9/112)
  exact tile (163/70000) (43871771/15680000000) (1653/31250) (15067/62500) (72140625/87743542) (by norm_num)
  exact tile (197/17500) (11188099/3920000000) (3339/62500) (248471/1000000) (10546875/11188099) (by norm_num)
  apply splitZ (1/8)
  exact tile (1413/70000) (2560599/3920000000) (25559/1000000) (258071/1000000) (1562500/663859) (by norm_num)
  exact tile (1413/70000) (1462653/490000000) (13659/250000) (26119/100000) (187500/162517) (by norm_num)
  apply splitB (5/56)
  apply splitZ (3/8)
  apply splitB (9/112)
  exact tile (163/70000) (245096459/62720000000) (62513/1000000) (60721/250000) (23445703125/24019452982) (by norm_num)
  exact tile (197/17500) (66236771/15680000000) (12999/200000) (50139/200000) (3427734375/3245601779) (by norm_num)
  apply splitB (9/112)
  exact tile (163/70000) (18878099/3920000000) (69397/1000000) (61089/250000) (3967734375/3435814018) (by norm_num)
  exact tile (197/17500) (5238431/980000000) (9139/125000) (252499/1000000) (52734375/43336111) (by norm_num)
  apply splitZ (3/8)
  apply splitB (11/112)
  exact tile (1413/70000) (240891459/62720000000) (30987/500000) (12861/50000) (10445703125/7869120994) (by norm_num)
  exact tile (1019/35000) (10808099/3920000000) (52509/1000000) (262557/1000000) (1096875000/529596851) (by norm_num)
  apply splitB (11/112)
  exact tile (1413/70000) (20373099/3920000000) (18023/250000) (25939/100000) (1767734375/1235968006) (by norm_num)
  exact tile (1019/35000) (76501/17500000) (33059/500000) (33141/125000) (92812500/48731137) (by norm_num)
  apply splitZ (1/4)
  exact tile (2663/70000) (1658431/980000000) (20569/500000) (137091/500000) (3750000/1658431) (by norm_num)
  apply splitB (1/8)
  exact tile (2663/70000) (2196403/490000000) (8369/125000) (274327/1000000) (8203125/4392806) (by norm_num)
  exact tile (559/10000) (-311569/980000000) (0) (0) (0) (by norm_num)
  apply splitB (3/28)
  apply splitZ (3/4)
  apply splitB (5/56)
  apply splitZ (5/8)
  exact tile (163/70000) (15285253/2240000000) (82607/1000000) (254269/1000000) (966796875/748977397) (by norm_num)
  exact tile (163/70000) (29190599/3920000000) (43147/500000) (63763/250000) (3427734375/2247676123) (by norm_num)
  apply splitZ (5/8)
  apply splitB (11/112)
  exact tile (1413/70000) (392141459/62720000000) (2471/31250) (130533/500000) (8838671875/5489980426) (by norm_num)
  exact tile (1019/35000) (3151157/560000000) (37507/500000) (26711/100000) (309375000/154406693) (by norm_num)
  exact tile (1413/70000) (4275153/490000000) (93407/1000000) (33589/125000) (20312500/12192103) (by norm_num)
  apply splitB (5/56)
  exact tile (163/70000) (7785931/980000000) (44567/500000) (63919/250000) (14062500/7785931) (by norm_num)
  exact tile (1413/70000) (9253431/980000000) (24293/250000) (269637/1000000) (2000000/1028159) (by norm_num)
  apply splitZ (3/4)
  apply splitB (1/8)
  exact tile (2663/70000) (29055599/3920000000) (43047/500000) (278223/1000000) (57421875/29055599) (by norm_num)
  exact tile (559/10000) (3438431/980000000) (29617/500000) (284001/1000000) (112500000/24069017) (by norm_num)
  apply splitB (1/8)
  exact tile (2663/70000) (8220931/980000000) (9159/100000) (279509/1000000) (21437500/8220931) (by norm_num)
  exact tile (559/10000) (4688431/980000000) (4323/62500) (57143/200000) (24000000/4688431) (by norm_num)

end QEDCore.BellFidelity
