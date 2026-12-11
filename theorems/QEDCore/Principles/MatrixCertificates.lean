import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Generic Matrix Positivity & Certificate-Lifting Primitives
(`QEDCore.Principles.MatrixCertificates`)

Provides reusable Hilbert-space matrix-positivity theorems for PEP, Lyapunov SOS, and spectral
certificates (`0 sorry`, `0 native_decide`):
1. **Symmetric Diagonally Dominant ⇒ Hilbert-Space PSD (`sdd_quad_nonneg`):**
   For any `n : ℕ`, symmetric `M : Fin n → Fin n → ℝ` with `∑ j ≠ i, |M i j| ≤ M i i`,
   and any vectors `v : Fin n → E` in a real inner product space `E`,
   `0 ≤ ∑ i, ∑ j, M i j * ⟪v i, v j⟫`.
2. **Shifted Cholesky + SDD ⇒ Hilbert-Space PSD (`cholesky_sdd_quad_nonneg`):**
   If `S = Rᵀ R + Δ` where `Δ` is symmetric diagonally dominant, then `S` is Hilbert-space PSD.
3. **Nullspace-Quotient PSD Reduction (`nullspace_quotient_quad_nonneg`):**
   If `S` is symmetric and `v = u + w` with `u` in the kernel of `S` (`∀ i, ∑ j, S i j • u j = 0`),
   then the quadratic form at `v` equals the quadratic form at `w`.
-/

namespace QEDCore.Principles.MatrixCertificates

open Finset BigOperators
open scoped RealInnerProductSpace

section HilbertSpace

variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Pairwise Cauchy–Schwarz bound: `-|a| * (‖x‖² + ‖y‖²) / 2 ≤ a * ⟪x, y⟫`. -/
lemma abs_inner_ge (a : ℝ) (x y : E) :
    -(|a| * (‖x‖ ^ 2 + ‖y‖ ^ 2) / 2) ≤ a * ⟪x, y⟫ := by
  by_cases ha : 0 ≤ a
  · rw [abs_of_nonneg ha]
    have hsq : 0 ≤ ‖x + y‖ ^ 2 := sq_nonneg _
    have hexp : ‖x + y‖ ^ 2 = ‖x‖ ^ 2 + 2 * ⟪x, y⟫ + ‖y‖ ^ 2 := by
      simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, real_inner_comm y x]
      ring
    nlinarith
  · push_neg at ha
    rw [abs_of_neg ha]
    have hsq : 0 ≤ ‖x - y‖ ^ 2 := sq_nonneg _
    have hexp : ‖x - y‖ ^ 2 = ‖x‖ ^ 2 - 2 * ⟪x, y⟫ + ‖y‖ ^ 2 := by
      simp only [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, real_inner_comm y x]
      ring
    nlinarith

/-- **Generic Symmetric Diagonally Dominant ⇒ Hilbert-Space PSD (`sdd_quad_nonneg`):**
    If `M` is symmetric and `∑ j ∈ univ.erase i, |M i j| ≤ M i i` for all `i`, then
    `0 ≤ ∑ i, ∑ j, M i j * ⟪v i, v j⟫` in any real inner product space `E`. -/
theorem sdd_quad_nonneg {n : ℕ} (M : Fin n → Fin n → ℝ)
    (hsym : ∀ i j, M i j = M j i)
    (hsdd : ∀ i, ∑ j ∈ Finset.univ.erase i, |M i j| ≤ M i i)
    (v : Fin n → E) :
    0 ≤ ∑ i : Fin n, ∑ j : Fin n, M i j * ⟪v i, v j⟫ := by
  have hsplit :
      ∑ i : Fin n, ∑ j : Fin n, M i j * ⟪v i, v j⟫ =
      ∑ i : Fin n, (M i i * ‖v i‖ ^ 2 +
        ∑ j ∈ Finset.univ.erase i, M i j * ⟪v i, v j⟫) := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i), real_inner_self_eq_norm_sq]
  rw [hsplit, Finset.sum_add_distrib]
  have h_off :
      ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, -(|M i j| * (‖v i‖ ^ 2 + ‖v j‖ ^ 2) / 2) ≤
      ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, M i j * ⟪v i, v j⟫ := by
    refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => abs_inner_ge (M i j) (v i) (v j)
  have h_sym_sum :
      ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, |M i j| * ‖v j‖ ^ 2 =
      ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, |M i j| * ‖v i‖ ^ 2 := by
    have h1 : ∀ f : Fin n → Fin n → ℝ,
        ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, f i j =
        ∑ i : Fin n, ∑ j : Fin n, if j = i then 0 else f i j := by
      intro f
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
      simp only [↓reduceIte, zero_add]
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i := (Finset.mem_erase.mp hj).1
      simp [hne]
    rw [h1, h1, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij; simp
    · simp [hij, Ne.symm hij, hsym i j]
  have h_half :
      ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, -(|M i j| * (‖v i‖ ^ 2 + ‖v j‖ ^ 2) / 2) =
      -(∑ i : Fin n, (∑ j ∈ Finset.univ.erase i, |M i j|) * ‖v i‖ ^ 2) := by
    have hexp :
        ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, -(|M i j| * (‖v i‖ ^ 2 + ‖v j‖ ^ 2) / 2) =
        -( (∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, |M i j| * ‖v i‖ ^ 2) +
           (∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, |M i j| * ‖v j‖ ^ 2) ) / 2 := by
      simp only [Finset.sum_neg_distrib, ← Finset.sum_div, ← Finset.sum_add_distrib]
      rw [neg_div]
      congr 1; congr 1
      refine Finset.sum_congr rfl fun i _ => ?_
      refine Finset.sum_congr rfl fun j _ => by ring
    rw [hexp, h_sym_sum]
    have hmul : ∑ i : Fin n, ∑ j ∈ Finset.univ.erase i, |M i j| * ‖v i‖ ^ 2 =
        ∑ i : Fin n, (∑ j ∈ Finset.univ.erase i, |M i j|) * ‖v i‖ ^ 2 := by
      refine Finset.sum_congr rfl fun i _ => (Finset.sum_mul _ _ _).symm
    rw [hmul]; ring
  have h_diag :
      ∑ i : Fin n, (∑ j ∈ Finset.univ.erase i, |M i j|) * ‖v i‖ ^ 2 ≤
      ∑ i : Fin n, M i i * ‖v i‖ ^ 2 := by
    refine Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hsdd i) (sq_nonneg _)
  linarith

/-- **Shifted Cholesky + SDD ⇒ Hilbert-Space PSD (`cholesky_sdd_quad_nonneg`):**
    If `S i j = (∑ k, R k i * R k j) + Δ i j` where `Δ` is symmetric diagonally dominant,
    then `0 ≤ ∑ i, ∑ j, S i j * ⟪v i, v j⟫` in any real inner product space `E`. -/
theorem cholesky_sdd_quad_nonneg {n m : ℕ} (S Δ : Fin n → Fin n → ℝ) (R : Fin m → Fin n → ℝ)
    (hdecomp : ∀ i j, S i j = (∑ k : Fin m, R k i * R k j) + Δ i j)
    (hsym : ∀ i j, Δ i j = Δ j i)
    (hsdd : ∀ i, ∑ j ∈ Finset.univ.erase i, |Δ i j| ≤ Δ i i)
    (v : Fin n → E) :
    0 ≤ ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪v i, v j⟫ := by
  have hsplit :
      ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪v i, v j⟫ =
      (∑ k : Fin m, ‖∑ i : Fin n, R k i • v i‖ ^ 2) +
      (∑ i : Fin n, ∑ j : Fin n, Δ i j * ⟪v i, v j⟫) := by
    have hnorm : ∀ k : Fin m,
        ‖∑ i : Fin n, R k i • v i‖ ^ 2 =
        ∑ i : Fin n, ∑ j : Fin n, (R k i * R k j) * ⟪v i, v j⟫ := by
      intro k
      rw [← real_inner_self_eq_norm_sq, sum_inner]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [inner_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [real_inner_smul_left, real_inner_smul_right]; ring
    simp_rw [hnorm]
    have hswap :
        ∑ k : Fin m, ∑ i : Fin n, ∑ j : Fin n, (R k i * R k j) * ⟪v i, v j⟫ =
        ∑ i : Fin n, ∑ j : Fin n, (∑ k : Fin m, R k i * R k j) * ⟪v i, v j⟫ := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm
    rw [hswap, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hdecomp i j]; ring
  rw [hsplit]
  have h1 : 0 ≤ ∑ k : Fin m, ‖∑ i : Fin n, R k i • v i‖ ^ 2 :=
    Finset.sum_nonneg fun k _ => sq_nonneg _
  have h2 : 0 ≤ ∑ i : Fin n, ∑ j : Fin n, Δ i j * ⟪v i, v j⟫ :=
    sdd_quad_nonneg Δ hsym hsdd v
  linarith

/-- **Nullspace-Quotient Quadratic Form Reduction (`nullspace_quotient_quad_eq`):**
    If `S` is symmetric and `u : Fin n → E` satisfies `∑ j, S i j • u j = 0` for every `i`,
    then shifting `w` by `u` leaves the Hilbert-space quadratic form unchanged:
    `∑ i, ∑ j, S i j * ⟪u i + w i, u j + w j⟫ = ∑ i, ∑ j, S i j * ⟪w i, w j⟫`. -/
theorem nullspace_quotient_quad_eq {n : ℕ} (S : Fin n → Fin n → ℝ)
    (hsym : ∀ i j, S i j = S j i)
    (u w : Fin n → E)
    (hker : ∀ i : Fin n, ∑ j : Fin n, S i j • u j = 0) :
    ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪u i + w i, u j + w j⟫ =
    ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪w i, w j⟫ := by
  have hzero_right : ∀ z : Fin n → E,
      ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪z i, u j⟫ = 0 := by
    intro z
    have h1 : ∀ i : Fin n, ∑ j : Fin n, S i j * ⟪z i, u j⟫ = ⟪z i, ∑ j : Fin n, S i j • u j⟫ := by
      intro i
      rw [inner_sum]
      refine Finset.sum_congr rfl fun j _ => (real_inner_smul_right (z i) (u j) (S i j)).symm
    simp_rw [h1, hker, inner_zero_right, Finset.sum_const_zero]
  have hzero_left : ∀ z : Fin n → E,
      ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪u i, z j⟫ = 0 := by
    intro z
    rw [Finset.sum_comm]
    have h1 : ∑ j : Fin n, ∑ i : Fin n, S i j * ⟪u i, z j⟫ =
        ∑ j : Fin n, ∑ i : Fin n, S j i * ⟪z j, u i⟫ := by
      refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => ?_
      rw [hsym i j, real_inner_comm]
    rw [h1]
    exact hzero_right z
  have hexp :
      ∑ i : Fin n, ∑ j : Fin n, S i j * ⟪u i + w i, u j + w j⟫ =
      (∑ i : Fin n, ∑ j : Fin n, S i j * ⟪u i, u j⟫) +
      (∑ i : Fin n, ∑ j : Fin n, S i j * ⟪u i, w j⟫) +
      (∑ i : Fin n, ∑ j : Fin n, S i j * ⟪w i, u j⟫) +
      (∑ i : Fin n, ∑ j : Fin n, S i j * ⟪w i, w j⟫) := by
    simp only [inner_add_left, inner_add_right, mul_add, Finset.sum_add_distrib]
    ring
  rw [hexp, hzero_right u, hzero_left w, hzero_right w]
  ring

end HilbertSpace

end QEDCore.Principles.MatrixCertificates
