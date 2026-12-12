import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace QEDCore.Algebra.SparseCubic
noncomputable section

def minor3 (a b c : ℝ) := (b-a)*(c-b)*(c-a)*(a+b+c)
def value (A B C x : ℝ) := A + B*x + C*x^3

set_option maxHeartbeats 1200000

/-- Eliminate the three coefficients of a cubic with no quadratic term. -/
theorem balance (a b c d A B C : ℝ) :
    minor3 b c d * value A B C a + minor3 a b d * value A B C c =
    minor3 a c d * value A B C b + minor3 a b c * value A B C d := by
  unfold minor3 value
  ring

structure Box where
  l : ℝ
  u : ℝ
  low : ℝ
  high : ℝ

def Covers (s : Box) (x y : ℝ) :=
  0 ≤ s.l ∧ 0 ≤ s.low ∧ s.l ≤ x ∧ x ≤ s.u ∧ s.low ≤ y ∧ y ≤ s.high

def below (p q r s : Box) :=
  (q.l-p.u)*(r.l-q.u)*(r.l-p.u)*(p.l+q.l+r.l)*s.low

def above (p q r s : Box) :=
  (q.u-p.l)*(r.u-q.l)*(r.u-p.l)*(p.u+q.u+r.u)*s.high

theorem term_bounds {p q r s : Box} {a b c x y : ℝ}
    (hp : Covers p a x) (hq : ∃ v, Covers q b v) (hr : ∃ v, Covers r c v)
    (hs : ∃ t, Covers s t y) (pq : p.u ≤ q.l) (qr : q.u ≤ r.l) :
    below p q r s ≤ minor3 a b c * y ∧ minor3 a b c * y ≤ above p q r s := by
  obtain ⟨hp0,hp1,hp2,hp3,hp4,hp5⟩ := hp
  obtain ⟨v,hq0,hq1,hq2,hq3,hq4,hq5⟩ := hq
  obtain ⟨w,hr0,hr1,hr2,hr3,hr4,hr5⟩ := hr
  obtain ⟨t,hs0,hs1,hs2,hs3,hs4,hs5⟩ := hs
  have h1 : 0 ≤ q.l-p.u := by linarith
  have h2 : 0 ≤ r.l-q.u := by linarith
  have h3 : 0 ≤ r.l-p.u := by linarith
  have h4 : 0 ≤ b-a := by linarith
  have h5 : 0 ≤ c-b := by linarith
  have h6 : 0 ≤ c-a := by linarith
  have h7 : 0 ≤ a := by linarith
  have h8 : 0 ≤ b := by linarith
  have h9 : 0 ≤ c := by linarith
  have h10 : 0 ≤ q.u-p.l := by linarith
  have h11 : 0 ≤ r.u-q.l := by linarith
  have h12 : 0 ≤ r.u-p.l := by linarith
  have h13 : 0 ≤ p.u := by linarith
  have h14 : 0 ≤ q.u := by linarith
  have h15 : 0 ≤ r.u := by linarith
  have hy : 0 ≤ y := hs1.trans hs4
  unfold below minor3 above
  constructor <;> gcongr

/-- No real coefficients can meet the four boxes if the alternating
cofactor sums are separated even after worst-case endpoint variation. -/
theorem exclude (p q r s : Box)
    (pq : p.u ≤ q.l) (qr : q.u ≤ r.l) (rs : r.u ≤ s.l)
    (gap : above q r s p + above p q s r < below p r s q + below p q r s) :
    ¬ ∃ A B C a b c d : ℝ,
      Covers p a (value A B C a) ∧ Covers q b (value A B C b) ∧
      Covers r c (value A B C c) ∧ Covers s d (value A B C d) := by
  rintro ⟨A,B,C,a,b,c,d,hp,hq,hr,hs⟩
  have pr := pq.trans ((hq.2.2.1.trans hq.2.2.2.1).trans qr)
  have qs := qr.trans ((hr.2.2.1.trans hr.2.2.2.1).trans rs)
  have ha := (term_bounds hq ⟨_,hr⟩ ⟨_,hs⟩ ⟨_,hp⟩ qr rs).2
  have hb := (term_bounds hp ⟨_,hr⟩ ⟨_,hs⟩ ⟨_,hq⟩ pr rs).1
  have hc := (term_bounds hp ⟨_,hq⟩ ⟨_,hs⟩ ⟨_,hr⟩ pq qs).2
  have hd := (term_bounds hp ⟨_,hq⟩ ⟨_,hr⟩ ⟨_,hs⟩ pq qr).1
  have hu := add_le_add ha hc
  rw [balance] at hu
  exact gap.not_ge ((add_le_add hb hd).trans hu)

end
end QEDCore.Algebra.SparseCubic
