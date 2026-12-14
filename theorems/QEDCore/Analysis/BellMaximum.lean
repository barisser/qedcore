import QEDCore.Analysis.BellDynamics
import QEDCore.Analysis.BellScalar
import Mathlib.Analysis.Matrix.Order

import Mathlib.Tactic.LinearCombination

/-! Exact stationary Φ± fidelity under independent local spontaneous decay.
See Sauer, Gneiting and Buchleitner, Phys. Rev. A 89 (2014), after Eq. (29).
The two trace constraints are derived here for arbitrary stationary states.
The bound, rigidity and matching physical witnesses are proved separately. -/

noncomputable section
namespace QEDCore.BellFidelity
open Matrix
open scoped ComplexConjugate ComplexOrder
set_option maxHeartbeats 2500000
/-- Extract the real scalar constraints directly from the two trace identities.
The complex phase is retained via the real inner product of a v and Jv. -/
theorem physical_moments (b d t : ℝ) (a f : ℂ) (u v : Row) {H : Op}
    (hb : 0 ≤ b) (hd : 0 ≤ d) (ha : 0 < ‖a‖) (st : Stationary H (state b d t a f u v)) :
    Moments b d ‖a‖ (Real.sqrt (t^2+‖f‖^2)) (len u) (len v)
      (dot (times a v) (flip v)/‖a‖) (dot u (flip v)) (dot u (times a v)) := by
  let ρ := state b d t a f u v
  have h2 := zero_trace st ρ rfl
  have h3 := zero_trace st (ρ*ρ) (mul_assoc ρ ρ ρ)
  unfold ρ at h2 h3
  rw [jump_formula] at h2 h3
  have pure := trace_two b d t a f u v
  have cube := trace_three b d t a f u v
  rw [h2,Complex.zero_re] at pure
  have zero : purityPoly b d t a f u v = 0 := by linarith only [pure]
  rw [h3,Complex.zero_re,zero,mul_zero,add_zero] at cube
  obtain ⟨ju,jl⟩ := cs u (flip v)
  obtain ⟨wu,wl⟩ := cs (times a v) (flip v)
  rw [fliplen] at ju jl wu wl
  rw [timeslen] at wu wl
  have cancel : ‖a‖*(dot (times a v) (flip v)/‖a‖) = dot (times a v) (flip v) :=
    mul_div_cancel₀ _ ha.ne'
  refine ⟨hb,hd,ha.le,Real.sqrt_nonneg _,Real.sqrt_nonneg _,Real.sqrt_nonneg _,
    (div_le_iff₀ ha).mpr (by linarith only [wu]),ju,jl,
    (le_div_iff₀ ha).mpr (by linarith only [wl]),?_,?_,?_⟩
  · rw [Real.sq_sqrt (by positivity),len2,len2]
    unfold purityPoly loss at zero
    linarith only [zero]
  · have p := (cs (byT t f u) u).1
    have q := (cs (byT t f v) v).1
    have r := (cs (byT t f u) (flip v)).2
    rw [tlen] at p q r
    rw [fliplen] at r
    rw [Real.sq_sqrt (by positivity)]
    unfold cubicPoly loss at cube
    rw [← len2 u,← len2 v] at cube
    linarith only [cube,p,q,r,cancel]
  · intro h
    refine ⟨len (mix a h v),?_,?_⟩
    · rw [mixsq]
      linarith only [congrArg (fun y : ℝ => h*y) cancel]
    · rw [← mixdot]
      exact (cs _ _).1

/-- No restriction beyond trace and positivity is used to obtain coordinates. -/
theorem coordinates (ρ : Op) (ps : ρ.PosSemidef) (tr : trace ρ = 1) :
    ∃ (b d t : ℝ) (a f : ℂ) (u v : Row), 0 ≤ b ∧ 0 ≤ d ∧ ρ = state b d t a f u v := by
  have pos (i : Fin 4) := (Complex.nonneg_iff.mp (ps.diag_nonneg (i:=i))).1
  have im (i : Fin 4) := (Complex.nonneg_iff.mp (ps.diag_nonneg (i:=i))).2
  have sym (i j : Fin 4) : conj (ρ i j) = ρ j i := ps.isHermitian.apply j i
  have sum := congrArg Complex.re tr
  simp [Matrix.trace,Matrix.diag,Fin.sum_univ_four] at sum
  refine ⟨((ρ 2 2).re+(ρ 3 3).re)/2,(ρ 1 1).re,((ρ 2 2).re-(ρ 3 3).re)/2,
    ρ 0 1,ρ 2 3,(ρ 0 2,ρ 0 3),(ρ 1 2,ρ 1 3),by linarith [pos 2,pos 3],pos 1,?_⟩
  ext i j : 1
  fin_cases i <;> fin_cases j <;> simp [state, sym 0 1,sym 0 2,sym 0 3,sym 1 2,sym 1 3,sym 2 3]
  all_goals apply Complex.ext <;> simp <;> linarith [im 0,im 1,im 2,im 3]

def maximizer (σ : ℝ) : Op :=
  state beta beta 0 (σ*(beta+k) : ℝ) 0 0 0

/-- Overlap with the projector onto (|00> + σ |11>)/√2 for σ = ±1. -/
def fidelity (σ : ℝ) (ρ : Op) : ℝ :=
  ((ρ 0 0).re + (ρ 1 1).re + σ*((ρ 0 1).re + (ρ 1 0).re))/2

theorem overlap (σ b d t : ℝ) (a f : ℂ) (u v : Row) :
    fidelity σ (state b d t a f u v) = 1/2-b+σ*a.re := by
  simp [fidelity,state]; ring

/-- All stationary density matrices reaching the threshold coincide with
the indicated optimizer. Hermiticity of H is not needed for this direction. -/
theorem unique_at_threshold {H ρ : Op} {σ : ℝ} (hs : σ^2 = 1)
    (ps : ρ.PosSemidef) (tr : trace ρ = 1) (st : Stationary H ρ)
    (high : (3+Real.sqrt 5)/8 ≤ fidelity σ ρ) : ρ = maximizer σ := by
  obtain ⟨b,d,t,a,f,u,v,hb,hd,rfl⟩ := coordinates ρ ps tr
  rw [overlap] at high
  have target : b+k ≤ σ*a.re := by unfold k; linarith
  have re : σ*a.re ≤ ‖a‖ := by
    have := Complex.abs_re_le_norm a
    rcases sq_eq_one_iff.mp hs with h|h
    · rw [h,one_mul]; exact (le_abs_self _).trans this
    · rw [h,neg_one_mul]; exact (neg_le_abs _).trans this
  have pos : 0 < ‖a‖ := by linarith [constants.1]
  obtain ⟨eb,ed,ea,er,eu,ev⟩ := rigidity (physical_moments b d t a f u v hb hd pos st)
    (target.trans re)
  have z := Real.sq_sqrt (show 0 ≤ t^2+‖f‖^2 by positivity)
  rw [er] at z
  have et : t = 0 := by nlinarith only [z,sq_nonneg ‖f‖]
  have ef : f = 0 := norm_eq_zero.mp (by nlinarith only [z,sq_nonneg t])
  have e : σ*a.re = beta+k := by linarith
  have are : a.re = σ*(beta+k) := by rw [← e,← mul_assoc,← sq,hs,one_mul]
  have ai : a.im = 0 := by
    have hn := Complex.sq_norm a
    rw [Complex.normSq_apply,ea] at hn
    have he : a.re^2 = (beta+k)^2 := by rw [are,mul_pow,hs,one_mul]
    nlinarith only [hn,he]
  have ac : a = (↑(σ*(beta+k)) : ℂ) := by apply Complex.ext <;> simp [are,ai]
  rw [eb,ed,et,ef,ac,len_zero eu,len_zero ev]
  rfl

theorem optimal_value {σ : ℝ} (hs : σ^2 = 1) :
    fidelity σ (maximizer σ) = (3+Real.sqrt 5)/8 := by
  unfold maximizer
  rw [overlap,Complex.ofReal_re,← mul_assoc,← sq,hs]
  unfold k
  ring

/-- The conjectured upper bound for either sign, for any fixed Hamiltonian. -/
theorem upper_bound {H ρ : Op} {σ : ℝ} (hs : σ^2 = 1)
    (ps : ρ.PosSemidef) (tr : trace ρ = 1) (st : Stationary H ρ) :
    fidelity σ ρ ≤ (3+Real.sqrt 5)/8 := by
  by_contra! bad
  rw [unique_at_threshold hs ps tr st bad.le, optimal_value hs] at bad
  exact lt_irrefl _ bad

def drive (h : ℝ) : Op :=
  !![0,-Complex.I*h,0,0; Complex.I*h,0,0,0; 0,0,0,0; 0,0,0,0]

theorem drive_hermitian (h : ℝ) : (drive h).IsHermitian := by
  unfold Matrix.IsHermitian
  ext i j : 1
  fin_cases i <;> fin_cases j <;> simp [drive]

theorem driven (b h j : ℝ) (h₁ : h*j = b) (h₂ : h*(1-4*b) = j) :
    Stationary (drive h) (state b b 0 j 0 0 0) := by
  unfold Stationary
  rw [jump_formula]
  ext i j' : 1
  fin_cases i <;> fin_cases j' <;>
    simp only [Matrix.smul_apply,Matrix.sub_apply,Matrix.mul_apply,Fin.sum_univ_four] <;>
    simp [drive,state,decay]
  all_goals apply Complex.ext <;> simp; linarith

theorem gram (s t : ℝ) (ht : t^2 = 1-4*s^2) :
    (state (s^2) (s^2) 0 (↑(t*s) : ℂ) 0 0 0).PosSemidef := by
  let W : Op := !![t,s,0,0; s,0,0,0; 0,0,s,0; 0,0,0,s]
  have eq : state (s^2) (s^2) 0 (↑(t*s) : ℂ) 0 0 0 = W * Wᴴ := by
    ext i j : 1
    fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply,Matrix.conjTranspose_apply,Fin.sum_univ_four] <;>
      simp [state,W] <;> ring_nf
    have eqc : (t:ℂ)^2 = 1-4*(s:ℂ)^2 := by exact_mod_cast ht
    linear_combination -eqc
  rw [eq]
  exact posSemidef_self_mul_conjTranspose W

theorem optimizer_psd {σ : ℝ} (hs : σ^2 = 1) : (maximizer σ).PosSemidef := by
  let s := Real.sqrt beta
  have hb : 0 < beta := by linarith [constants.2.1]
  have sp : 0 < s := Real.sqrt_pos.mpr hb
  have ss : s^2 = beta := Real.sq_sqrt hb.le
  let t := σ*(beta+k)/s
  have ts : t*s = σ*(beta+k) := div_mul_cancel₀ _ sp.ne'
  have tk : (beta+k)^2 = beta*(1-4*beta) := by
    unfold beta
    linarith only [constants.2.2]
  have tt : t^2 = 1-4*s^2 := by
    apply mul_right_cancel₀ (pow_pos sp 2).ne'
    rw [← mul_pow,ts,mul_pow,hs,ss,tk]
    ring
  have p := gram s t tt
  rw [ss,ts] at p
  exact p

/-- Finite coherent drive attaining the bound for either Bell projector. -/
theorem attainment {σ : ℝ} (hs : σ^2 = 1) :
    (drive (σ*(2*k))).IsHermitian ∧ (maximizer σ).PosSemidef ∧
    trace (maximizer σ) = 1 ∧ Stationary (drive (σ*(2*k))) (maximizer σ) ∧
    fidelity σ (maximizer σ) = (3+Real.sqrt 5)/8 := by
  refine ⟨drive_hermitian _,optimizer_psd hs,?_,?_,optimal_value hs⟩
  · simp [maximizer,Matrix.trace,Matrix.diag,Fin.sum_univ_four,state]; ring
  · apply driven
    · rw [mul_mul_mul_comm,← sq,hs]
      unfold beta
      linarith only [constants.2.2]
    · rw [mul_assoc]
      congr 1
      unfold beta
      linarith only [constants.2.2]

end QEDCore.BellFidelity
