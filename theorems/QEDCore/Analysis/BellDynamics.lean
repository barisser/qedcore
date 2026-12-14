import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

noncomputable section
namespace QEDCore.BellFidelity
open scoped ComplexConjugate
set_option maxHeartbeats 4000000

abbrev Row := ℂ × ℂ
def dot (u v : Row) : ℝ := (u.1 * conj v.1 + u.2 * conj v.2).re
def len (u : Row) := Real.sqrt (dot u u)
def flip (v : Row) : Row := (conj v.2, conj v.1)
def times (a : ℂ) (v : Row) : Row := (a*v.1,a*v.2)
def byT (t : ℝ) (f : ℂ) (u : Row) : Row :=
  (t*u.1+conj f*u.2, f*u.1-t*u.2)
def mix (a : ℂ) (H : ℝ) (v : Row) : Row :=
  (6*a*v.1+H*conj v.2,6*a*v.2+H*conj v.1)

theorem dotpos (u : Row) : 0 ≤ dot u u := by
  simp [dot]
  nlinarith [sq_nonneg u.1.re,sq_nonneg u.1.im,sq_nonneg u.2.re,sq_nonneg u.2.im]

theorem len2 (u : Row) : len u ^ 2 = dot u u := Real.sq_sqrt (dotpos u)

theorem len_zero {u : Row} (h : len u = 0) : u = 0 := by
  have e := len2 u
  rw [h] at e
  simp [dot] at e
  apply Prod.ext <;> apply Complex.ext <;> simp <;>
    nlinarith [sq_nonneg u.1.re,sq_nonneg u.1.im,sq_nonneg u.2.re,sq_nonneg u.2.im]

theorem cs (u v : Row) : dot u v ≤ len u * len v ∧ -(len u*len v) ≤ dot u v := by
  by_cases h : len v = 0
  · rw [len_zero h]; simp [dot,len]
  have vp : 0 < len v := lt_of_le_of_ne (Real.sqrt_nonneg _) (Ne.symm h)
  have q (a b : ℝ) : 0 ≤ a^2*dot u u+b^2*dot v v-2*a*b*dot u v := by
    convert dotpos (a*u.1-b*v.1,a*u.2-b*v.2) using 1
    simp [dot]; ring
  have l := q (len v) (len u)
  have r := q (len v) (-len u)
  rw [← len2,← len2] at l r
  by_cases hu : len u = 0
  · rw [len_zero hu]; simp [dot,len]
  have up : 0 < len u := lt_of_le_of_ne (Real.sqrt_nonneg _) (Ne.symm hu)
  constructor <;> apply le_of_mul_le_mul_left _ (mul_pos up vp) <;> linarith

theorem fliplen (v : Row) : len (flip v) = len v := by
  unfold len
  congr 1
  simp [dot,flip]; ring

theorem tlen (t : ℝ) (f : ℂ) (u : Row) :
    len (byT t f u) = Real.sqrt (t^2+‖f‖^2)*len u := by
  unfold len
  rw [← Real.sqrt_mul (by positivity : 0 ≤ t^2+‖f‖^2)]
  congr 1
  simp [dot,byT,Complex.sq_norm,Complex.normSq_apply]; ring

theorem mixsq (a : ℂ) (H : ℝ) (v : Row) :
    len (mix a H v)^2 = (36*‖a‖^2+H^2)*len v^2+12*H*dot (times a v) (flip v) := by
  rw [len2,len2]
  simp [dot,mix,times,flip,Complex.sq_norm,Complex.normSq_apply]; ring

theorem mixdot (a : ℂ) (H : ℝ) (u v : Row) :
    dot u (mix a H v) = 6*dot u (times a v)+H*dot u (flip v) := by
  simp [dot,mix,times,flip]; ring

open Matrix
set_option maxHeartbeats 5000000

abbrev Op := Matrix (Fin 4) (Fin 4) ℂ

/-- Coordinates in the order |00>, |11>, |01>, |10>. -/
def state (b d t : ℝ) (a f : ℂ) (u v : Row) : Op :=
  !![1-2*(b:ℂ)-d, a, u.1, u.2;
    conj a, d, v.1, v.2;
    conj u.1, conj v.1, (b:ℂ)+t, f;
    conj u.2, conj v.2, conj f, (b:ℂ)-t]

def decay (b d t : ℝ) (a f : ℂ) (u v : Row) : Op :=
  !![2*(b:ℂ), -a, conj v.2-u.1/2, conj v.1-u.2/2;
    -conj a, -2*(d:ℂ), -3*v.1/2, -3*v.2/2;
    v.2-conj u.1/2, -3*conj v.1/2, (d:ℂ)-b-t, -f;
    v.1-conj u.2/2, -3*conj v.2/2, -conj f, (d:ℂ)-b+t]

def loss (t : ℝ) (f : ℂ) (u v : Row) :=
  t^2+‖f‖^2+(dot u u+3*dot v v)/2-dot u (flip v)

def purityPoly (b d t : ℝ) (a f : ℂ) (u v : Row) :=
  b-3*b^2-d^2-loss t f u v-‖a‖^2

def cubicPoly (b d t : ℝ) (a f : ℂ) (u v : Row) :=
  2*(b-d)*(b*(1-4*b)+(b-d)*(1-2*b)-loss t f u v)+
    2*(1+d-5*b)*(t^2+‖f‖^2)+2*d*dot u u+(3-10*b-4*d)*dot v v-
    6*dot u (times a v)+2*dot (times a v) (flip v)+2*(b-d)*dot u (flip v)-
    2*dot (byT t f u) u-4*dot (byT t f v) v+2*dot (byT t f u) (flip v)

variable (b d t : ℝ) (a f : ℂ) (u v : Row)

theorem trace_two :
    (trace (state b d t a f u v * decay b d t a f u v)).re = 2*purityPoly b d t a f u v := by
  simp [Matrix.trace,Matrix.diag,Matrix.mul_apply,Fin.sum_univ_four,
    state,decay,purityPoly,loss,dot,flip,
    Complex.sq_norm,Complex.normSq_apply, div_eq_mul_inv]
  ring

theorem trace_three :
    (trace (state b d t a f u v * state b d t a f u v * decay b d t a f u v)).re =
    cubicPoly b d t a f u v + 2*(1-2*b-(b-d))*purityPoly b d t a f u v := by
  simp [Matrix.trace,Matrix.diag,Matrix.mul_apply,Fin.sum_univ_four,
    state,decay,purityPoly,cubicPoly,loss,dot,flip,times,byT,
    Complex.sq_norm,Complex.normSq_apply, div_eq_mul_inv]
  ring

/-- Independent lowering operators in the parity basis 00,11,01,10.
Time is in units of the common inverse decay rate. -/
def jump₁ : Op := !![0,0,0,1; 0,0,0,0; 0,1,0,0; 0,0,0,0]
def jump₂ : Op := !![0,0,1,0; 0,0,0,0; 0,0,0,0; 0,1,0,0]
def dissipator (J ρ : Op) :=
  J * ρ * Jᴴ - (2:ℂ)⁻¹ • (Jᴴ * J * ρ + ρ * (Jᴴ * J))

def Stationary (H ρ : Op) : Prop :=
  dissipator jump₁ ρ + dissipator jump₂ ρ = Complex.I • (H * ρ - ρ * H)

theorem jump_formula (b d t : ℝ) (a f : ℂ) (u v : Row) :
    dissipator jump₁ (state b d t a f u v) + dissipator jump₂ (state b d t a f u v)
      = decay b d t a f u v := by
  ext i j : 1
  fin_cases i <;> fin_cases j <;>
    simp only [dissipator,Matrix.add_apply,Matrix.sub_apply,Matrix.smul_apply,
      Matrix.mul_apply,Matrix.conjTranspose_apply,Fin.sum_univ_four] <;>
    simp [jump₁,jump₂,state,decay,div_eq_mul_inv] <;> ring

theorem zero_trace {H ρ : Op} (st : Stationary H ρ) (P : Op) (comm : P*ρ = ρ*P) :
    trace (P * (dissipator jump₁ ρ + dissipator jump₂ ρ)) = 0 := by
  rw [show dissipator jump₁ ρ + dissipator jump₂ ρ = _ from st,
    Matrix.mul_smul,trace_smul,mul_sub,trace_sub,← mul_assoc,← mul_assoc,
    trace_mul_cycle P H ρ,comm,sub_self,smul_zero]

theorem timeslen (a : ℂ) (v : Row) : len (times a v) = ‖a‖ * len v := by
  have id : len (times a v)^2 = (‖a‖ * len v)^2 := by
    rw [len2,mul_pow,len2]
    simp [dot,times,Complex.sq_norm,Complex.normSq_apply]; ring
  exact (sq_eq_sq₀ (Real.sqrt_nonneg _) (mul_nonneg (norm_nonneg _) (Real.sqrt_nonneg _))).mp id

end QEDCore.BellFidelity
