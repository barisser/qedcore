import QEDCore.Analysis.EntropyCompression
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Analysis.Complex.Basic

open Matrix
open scoped Kronecker Matrix
noncomputable section
namespace QEDCore.EntropyCompression

variable {n e : Type} [Fintype n] [Fintype e] [DecidableEq n] [DecidableEq e]
abbrev Idx (m : Type) := (m × m) × Bool
def flat (A : Matrix n n ℂ) (i : Idx n) : ℝ :=
  if i.2 then (A i.1.1 i.1.2).im else (A i.1.1 i.1.2).re

def unflat (v : Idx n → ℝ) : Matrix n n ℂ :=
  fun i j => ⟨v ((i,j),false), v ((i,j),true)⟩

def pop (p : n → ℝ) := Matrix.diagonal (fun i => (p i : ℂ))
def src (p : n → ℝ) (i : Idx n) := p i.1.2
def dst (p : n → ℝ) (i : Idx n) := p i.1.1

omit [Fintype n] [DecidableEq n] in
private lemma unflat_flat (A : Matrix n n ℂ) : unflat (flat A) = A := by
  ext i j; simp [unflat,flat]

private lemma source (p : n → ℝ) (A B : Matrix n n ℂ) :
    form (src p) (flat A) (flat B) = (trace (pop p * (Aᴴ * B))).re := by
  simp only [form, Fintype.sum_prod_type, Fintype.sum_bool, flat, src, trace, diag_apply,
    pop, diagonal_mul]
  simp only [Matrix.mul_apply, conjTranspose_apply, Complex.re_sum,
    Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, Complex.star_def,
    Complex.conj_re, Complex.conj_im, zero_mul, sub_zero, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  simp; ring

private lemma target (p : n → ℝ) (A B : Matrix n n ℂ) :
    form (dst p) (flat A) (flat B) = (trace (pop p * (A * Bᴴ))).re := by
  simp only [form, Fintype.sum_prod_type, Fintype.sum_bool, flat, dst, trace, diag_apply,
    pop, diagonal_mul]
  simp only [Matrix.mul_apply, conjTranspose_apply, Complex.re_sum,
    Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, Complex.star_def,
    Complex.conj_re, Complex.conj_im, zero_mul, sub_zero, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  simp; ring

abbrev Joint (n e : Type) := Matrix (n × e) (n × e) ℂ
def embed (V : Joint n e) (U : Matrix e e ℂ) (A : Matrix n n ℂ) :=
  Vᴴ * (A ⊗ₖ U) * V

private lemma reduce (p : n × e → ℝ) (a : n → ℝ)
    (V : Joint n e) (U : Matrix e e ℂ)
    (hv : V * Vᴴ = 1) (hu : U * Uᴴ = 1)
    (hm : ∀ A : Matrix n n ℂ, trace ((V * pop p * Vᴴ) * (A ⊗ₖ (1 : Matrix e e ℂ))) =
      trace (pop a * A)) (A B : Matrix n n ℂ) :
    trace (pop p * (embed V U A * (embed V U B)ᴴ)) = trace (pop a * (A * Bᴴ)) := by
  unfold embed
  rw [conjTranspose_mul,conjTranspose_mul,conjTranspose_conjTranspose,conjTranspose_kronecker]
  have h (C D : Joint n e) : Vᴴ * C * V * (Vᴴ * (D * V)) = Vᴴ * (C * D) * V := by
    simp only [Matrix.mul_assoc, ← Matrix.mul_assoc V Vᴴ, hv, Matrix.one_mul]
  rw [h, ← mul_kronecker_mul,hu,trace_mul_cycle',← Matrix.mul_assoc,← Matrix.mul_assoc,hm]

omit [Fintype n] [DecidableEq n] in
private lemma flat_unflat (v : Idx n → ℝ) : flat (unflat v) = v := by
  funext ⟨⟨i,j⟩,b⟩
  cases b <;> rfl

/-- Directed spectral entropy flow decreases under removal of a unitary
spectator from a jump. V maps the joint eigenbasis into the tensor basis
in which the marginal is diagonal. The marginal hypothesis is tested
against all subsystem matrices. -/
theorem marginal (p : n × e → ℝ) (a : n → ℝ)
    (V : Joint n e) (U : Matrix e e ℂ)
    (hv : V * Vᴴ = 1) (hu : U * Uᴴ = 1) (hu' : Uᴴ * U = 1)
    (hm : ∀ A : Matrix n n ℂ, trace ((V * pop p * Vᴴ) * (A ⊗ₖ (1 : Matrix e e ℂ))) =
      trace (pop a * A)) (J : Matrix n n ℂ)
    (hf : ∀ i, Valid (src p i) (dst p i) (flat (embed V U J) i))
    (hc : ∀ j, Valid (src a j) (dst a j) (flat J j)) :
    rate (src a) (dst a) (flat J) ≤
    rate (src p) (dst p) (flat (embed V U J)) := by
  let T := fun v => flat (embed V U (unflat v))
  have ht : T (flat J) = flat (embed V U J) := by simp [T,unflat_flat]
  rw [← ht] at hf ⊢
  refine compression _ _ _ _ _ T ?_ ?_ hf hc
  · intro v w
    have h := reduce p a V Uᴴ hv (by simpa using hu') hm (unflat v)ᴴ (unflat w)ᴴ
    have he (A : Matrix n n ℂ) : embed V Uᴴ Aᴴ = (embed V U A)ᴴ := by
      simp [embed, conjTranspose_kronecker, Matrix.mul_assoc]
    rw [he,he,conjTranspose_conjTranspose,conjTranspose_conjTranspose] at h
    unfold T
    rw [source,h, ← source,flat_unflat,flat_unflat]
  · intro v w
    unfold T
    rw [target,reduce p a V U hv hu hm,← target,flat_unflat,flat_unflat]

/-- One jump acting on a diagonal state in the eigenbasis of that state. -/
def dissipator (p : n → ℝ) (J : Matrix n n ℂ) :=
  J * pop p * Jᴴ - (2:ℂ)⁻¹ • (Jᴴ * J * pop p + pop p * (Jᴴ * J))

private lemma diagonal_flow (p : n → ℝ) (J : Matrix n n ℂ) (i : n) :
    (dissipator p J i i).re =
      (∑ j, p j * Complex.normSq (J i j)) - ∑ j, p i * Complex.normSq (J j i) := by
  unfold dissipator pop
  simp only [Matrix.sub_apply,Matrix.smul_apply,smul_eq_mul,Matrix.add_apply,
    Matrix.mul_diagonal,Matrix.diagonal_mul]
  rw [Matrix.mul_apply]
  simp only [Matrix.mul_diagonal]
  simp only [Matrix.mul_apply, conjTranspose_apply]
  simp [Complex.mul_re,Complex.mul_im,Complex.re_sum,Complex.im_sum,
    Complex.normSq_apply, Finset.sum_mul,Finset.mul_sum]
  simp only [← Finset.sum_mul, ← Finset.mul_sum]
  ring_nf
  rw [sub_eq_add_neg, add_comm]
  congr 1
  apply Finset.sum_congr rfl
  intro j _
  ring

/-- Algebraic entropy balance for one Lindblad term. For entropy-rate
interpretation, positive jumps into the nullspace must be excluded. -/
theorem spectral_flow (p : n → ℝ) (J : Matrix n n ℂ) :
    rate (src p) (dst p) (flat J) =
      - ∑ i, Real.log (p i) * (dissipator p J i i).re := by
  simp_rw [diagonal_flow, mul_sub, Finset.mul_sum]
  rw [Finset.sum_sub_distrib,neg_sub]
  conv_rhs => lhs; rw [Finset.sum_comm]
  rw [← Finset.sum_sub_distrib]
  simp only [rate,Idx,Fintype.sum_prod_type,Fintype.sum_bool,flat,src,dst]
  apply Finset.sum_congr rfl
  intro i _
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  simp [Complex.normSq_apply]; ring

end QEDCore.EntropyCompression
