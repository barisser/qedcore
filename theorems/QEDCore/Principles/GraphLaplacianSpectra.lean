import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Mathematical Principle Module: Graph-Laplacian Forms, Stieltjes Polarization & Fiedler Collapse
(`QEDCore.Principles.GraphLaplacianSpectra`)

Domain-agnostic operator and spectral inequalities for coupled multi-channel, network,
reaction-diffusion, Markov, and multi-band quantum systems:

1. **Graph-Laplacian Dirichlet Quadratic Form (`graphLaplacianQuadForm`):**
   Exact sum-of-squares representation `(1/2) ∑_{i,j} W_{ij} (u_i - u_j)²`, nonnegativity,
   consensus/isotropic nullspace, Kato reverse-triangle contraction `ℰ_W(|u|) ≤ ℰ_W(u)`,
   and signed-channel lower bound `ℰ_{|K|}(|u|) ≤ ∑ Z_{ij} u_i² - ∑ K_{ij} u_i u_j`.
2. **Stieltjes / M-Matrix Two-Sided Spectral Symmetry & Polarized Weighted AM–GM Bound
   (`stieltjes_rayleigh_polarized_amgm_bound`):**
   From a *one-sided* upper generalized Rayleigh bound `A(v, v) ≤ μ (‖v‖² + α ℰ_W(v))` for
   symmetric nonnegative `A, W ≥ 0`, proves *two-sided* Stieltjes spectral symmetry
   `|A(q, q)| ≤ μ (‖q‖² + α ℰ_W(q))` (via `|q|` contraction, even when `A` is indefinite!)
   and the exact polarized weighted AM–GM bilinear bound for arbitrary positive Schur weights.
3. **Rayleigh–Ritz Rank-1 Tensor-Product Galerkin Projection (`rayleigh_ritz_tensor_projection`):**
   Exact quadratic-form and norm preservation under rank-1 channel projection `u_{i,n} = q_i ϕ_n`.
4. **Non-Asymptotic Fiedler Algebraic-Connectivity Rayleigh Collapse (`fiedler_rayleigh_collapse_bound`):**
   Exact sum-of-squares proof that an inter-channel relaxation Laplacian `α L` with Fiedler gap `γ₂`
   collapses any symmetric bilinear form `A` onto its stationary isotropic projection `M₀ = u₀ᵀ A u₀`
   with explicit non-asymptotic remainder `(C₊ + V / M₀) / (1 + α γ₂)`.
-/

namespace QEDCore.Principles.GraphLaplacianSpectra

open Finset BigOperators

/-- Bilinear form `∑_{i,j} A_{ij} x_i y_j` on `Fin M → ℝ`. -/
def bilinForm {M : ℕ} (A : Fin M → Fin M → ℝ) (x y : Fin M → ℝ) : ℝ :=
  ∑ i : Fin M, ∑ j : Fin M, A i j * x i * y j

/-- Quadratic form `∑_{i,j} A_{ij} x_i x_j` on `Fin M → ℝ`. -/
def quadForm {M : ℕ} (A : Fin M → Fin M → ℝ) (x : Fin M → ℝ) : ℝ :=
  bilinForm A x x

/-- Euclidean squared norm `∑_i x_i²` on `Fin M → ℝ`. -/
def normSq {M : ℕ} (x : Fin M → ℝ) : ℝ :=
  ∑ i : Fin M, x i ^ 2

/-- Euclidean inner product `∑_i x_i y_i` on `Fin M → ℝ`. -/
def dotProd {M : ℕ} (x y : Fin M → ℝ) : ℝ :=
  ∑ i : Fin M, x i * y i

/-- Graph-Laplacian Dirichlet quadratic form `ℰ_W(u) = ∑_{i,j} W_{ij} u_i² - ∑_{i,j} W_{ij} u_i u_j`. -/
def graphLaplacianQuadForm {M : ℕ} (W : Fin M → Fin M → ℝ) (u : Fin M → ℝ) : ℝ :=
  (∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2) - quadForm W u

/-- **Exact Sum-of-Squares Dirichlet Identity:**
    For any symmetric weight matrix `W_{ij} = W_{ji}`,
    `ℰ_W(u) = (1/2) ∑_{i,j} W_{ij} (u_i - u_j)²`. -/
theorem graphLaplacian_quad_eq_half_sum_sq {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (u : Fin M → ℝ) :
    graphLaplacianQuadForm W u =
      (1 / 2 : ℝ) * ∑ i : Fin M, ∑ j : Fin M, W i j * (u i - u j) ^ 2 := by
  unfold graphLaplacianQuadForm quadForm bilinForm
  have hswap :
      (∑ i : Fin M, ∑ j : Fin M, W i j * u j ^ 2) =
        ∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2 := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [hSym j i]
  have hexp :
      (∑ i : Fin M, ∑ j : Fin M, W i j * (u i - u j) ^ 2) =
        (∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2)
        - 2 * (∑ i : Fin M, ∑ j : Fin M, W i j * u i * u j)
        + (∑ i : Fin M, ∑ j : Fin M, W i j * u j ^ 2) := by
    have h1 :
        (∑ i : Fin M, ∑ j : Fin M, W i j * (u i - u j) ^ 2) =
          ∑ i : Fin M, ∑ j : Fin M,
            ((W i j * u i ^ 2 - 2 * (W i j * u i * u j)) + W i j * u j ^ 2) := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    rw [h1]
    simp_rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [hexp, hswap]
  ring

/-- **Nonnegativity of Graph-Laplacian Dirichlet Energy:**
    `0 ≤ ℰ_W(u)` for every symmetric nonnegative weight matrix `W`. -/
theorem graphLaplacian_quad_nonneg {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (hNonneg : ∀ i j, 0 ≤ W i j) (u : Fin M → ℝ) :
    0 ≤ graphLaplacianQuadForm W u := by
  rw [graphLaplacian_quad_eq_half_sum_sq W hSym u]
  refine mul_nonneg (by norm_num) (Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_)
  exact mul_nonneg (hNonneg i j) (sq_nonneg _)

/-- **Consensus / Uniform Nullspace:** `ℰ_W(fun _ => c) = 0`. -/
theorem graphLaplacian_uniform_zero {M : ℕ} (W : Fin M → Fin M → ℝ) (c : ℝ) :
    graphLaplacianQuadForm W (fun _ => c) = 0 := by
  unfold graphLaplacianQuadForm quadForm bilinForm
  have h : (∑ i : Fin M, ∑ j : Fin M, W i j * c * c) =
      ∑ i : Fin M, ∑ j : Fin M, W i j * c ^ 2 := by
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  rw [h, sub_self]

/-- **Kato Reverse-Triangle Graph-Laplacian Contraction:**
    Passing from any signed vector `u` to `|u|` never increases Dirichlet energy:
    `ℰ_W(|u|) ≤ ℰ_W(u)`. -/
theorem graphLaplacian_abs_contraction {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (hNonneg : ∀ i j, 0 ≤ W i j) (u : Fin M → ℝ) :
    graphLaplacianQuadForm W (fun i => |u i|) ≤ graphLaplacianQuadForm W u := by
  rw [graphLaplacian_quad_eq_half_sum_sq W hSym (fun i => |u i|),
      graphLaplacian_quad_eq_half_sum_sq W hSym u]
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
  refine mul_le_mul_of_nonneg_left ?_ (hNonneg i j)
  have h1 : |u i| ^ 2 = u i ^ 2 := sq_abs (u i)
  have h2 : |u j| ^ 2 = u j ^ 2 := sq_abs (u j)
  have h3 : u i * u j ≤ |u i| * |u j| := by
    rw [← abs_mul]; exact le_abs_self (u i * u j)
  nlinarith

/-- **Signed-Channel Graph-Laplacian Lower Bound:**
    For any coupling matrix `K` (including sign-changing / repulsive channels) and
    mass-renormalization weights `Z` satisfying `|K_{ij}| ≤ Z_{ij}` and `|K_{ij}| = |K_{ji}|`,
    `ℰ_{|K|}(|u|) ≤ ∑_{i,j} Z_{ij} u_i² - ∑_{i,j} K_{ij} u_i u_j`. -/
theorem graphLaplacian_signed_channel_lower_bound {M : ℕ}
    (Z K : Fin M → Fin M → ℝ)
    (hDom : ∀ i j, |K i j| ≤ Z i j)
    (u : Fin M → ℝ) :
    graphLaplacianQuadForm (fun i j => |K i j|) (fun i => |u i|) ≤
      (∑ i : Fin M, ∑ j : Fin M, Z i j * u i ^ 2) - quadForm K u := by
  unfold graphLaplacianQuadForm quadForm bilinForm
  have hdiag :
      (∑ i : Fin M, ∑ j : Fin M, |K i j| * |u i| ^ 2) ≤
        ∑ i : Fin M, ∑ j : Fin M, Z i j * u i ^ 2 := by
    refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
    rw [sq_abs]
    exact mul_le_mul_of_nonneg_right (hDom i j) (sq_nonneg (u i))
  have hoff :
      (∑ i : Fin M, ∑ j : Fin M, K i j * u i * u j) ≤
        ∑ i : Fin M, ∑ j : Fin M, |K i j| * |u i| * |u j| := by
    refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
    have habs : K i j * u i * u j ≤ |K i j * u i * u j| := le_abs_self _
    rwa [abs_mul, abs_mul] at habs
  linarith

/-- Symmetry of `bilinForm` when `A` is symmetric. -/
lemma bilinForm_symm {M : ℕ} (A : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, A i j = A j i) (x y : Fin M → ℝ) :
    bilinForm A x y = bilinForm A y x := by
  unfold bilinForm
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [hSym j i]; ring

/-- Quadratic expansion `quadForm A (a • x + b • y) = a² A(x,x) + 2ab A(x,y) + b² A(y,y)`. -/
lemma quadForm_lin_comb {M : ℕ} (A : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, A i j = A j i) (a b : ℝ) (x y : Fin M → ℝ) :
    quadForm A (fun i => a * x i + b * y i) =
      a ^ 2 * quadForm A x + 2 * a * b * bilinForm A x y + b ^ 2 * quadForm A y := by
  unfold quadForm bilinForm
  have hexp :
      (∑ i : Fin M, ∑ j : Fin M, A i j * (a * x i + b * y i) * (a * x j + b * y j)) =
        a ^ 2 * (∑ i : Fin M, ∑ j : Fin M, A i j * x i * x j)
        + a * b * (∑ i : Fin M, ∑ j : Fin M, A i j * x i * y j)
        + a * b * (∑ i : Fin M, ∑ j : Fin M, A i j * y i * x j)
        + b ^ 2 * (∑ i : Fin M, ∑ j : Fin M, A i j * y i * y j) := by
    have h1 :
        (∑ i : Fin M, ∑ j : Fin M, A i j * (a * x i + b * y i) * (a * x j + b * y j)) =
          ∑ i : Fin M, ∑ j : Fin M,
            (((a ^ 2 * (A i j * x i * x j) + a * b * (A i j * x i * y j))
              + a * b * (A i j * y i * x j)) + b ^ 2 * (A i j * y i * y j)) := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    rw [h1]
    simp_rw [Finset.sum_add_distrib, ← Finset.mul_sum]
  have hsym_xy :
      (∑ i : Fin M, ∑ j : Fin M, A i j * y i * x j) =
        ∑ i : Fin M, ∑ j : Fin M, A i j * x i * y j :=
    bilinForm_symm A hSym y x
  rw [hexp, hsym_xy]; ring

/-- Parallelogram identity for `‖s x + s⁻¹ y‖² + ‖s x - s⁻¹ y‖²` and `ℰ_W`. -/
lemma stieltjes_parallelogram {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSymW : ∀ i j, W i j = W j i) (α s t : ℝ) (x y : Fin M → ℝ) :
    (normSq (fun i => s * x i + t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i + t * y i)) +
    (normSq (fun i => s * x i - t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i - t * y i)) =
      2 * s ^ 2 * (normSq x + α * graphLaplacianQuadForm W x) +
      2 * t ^ 2 * (normSq y + α * graphLaplacianQuadForm W y) := by
  have hn :
      normSq (fun i => s * x i + t * y i) + normSq (fun i => s * x i - t * y i) =
        2 * s ^ 2 * normSq x + 2 * t ^ 2 * normSq y := by
    unfold normSq
    rw [← Finset.sum_add_distrib]
    have h1 : (∑ i : Fin M, ((s * x i + t * y i) ^ 2 + (s * x i - t * y i) ^ 2)) =
        ∑ i : Fin M, (2 * s ^ 2 * x i ^ 2 + 2 * t ^ 2 * y i ^ 2) := by
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [h1, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
  have hL :
      graphLaplacianQuadForm W (fun i => s * x i + t * y i) +
      graphLaplacianQuadForm W (fun i => s * x i - t * y i) =
        2 * s ^ 2 * graphLaplacianQuadForm W x + 2 * t ^ 2 * graphLaplacianQuadForm W y := by
    rw [graphLaplacian_quad_eq_half_sum_sq W hSymW (fun i => s * x i + t * y i),
        graphLaplacian_quad_eq_half_sum_sq W hSymW (fun i => s * x i - t * y i),
        graphLaplacian_quad_eq_half_sum_sq W hSymW x,
        graphLaplacian_quad_eq_half_sum_sq W hSymW y]
    have h1 :
        (∑ i : Fin M, ∑ j : Fin M, W i j * ((s * x i + t * y i) - (s * x j + t * y j)) ^ 2) +
        (∑ i : Fin M, ∑ j : Fin M, W i j * ((s * x i - t * y i) - (s * x j - t * y j)) ^ 2) =
        2 * s ^ 2 * (∑ i : Fin M, ∑ j : Fin M, W i j * (x i - x j) ^ 2) +
        2 * t ^ 2 * (∑ i : Fin M, ∑ j : Fin M, W i j * (y i - y j) ^ 2) := by
      rw [← Finset.sum_add_distrib]
      have h2 :
          (∑ i : Fin M, ((∑ j : Fin M, W i j * ((s * x i + t * y i) - (s * x j + t * y j)) ^ 2) +
                         (∑ j : Fin M, W i j * ((s * x i - t * y i) - (s * x j - t * y j)) ^ 2))) =
          ∑ i : Fin M, ((2 * s ^ 2) * (∑ j : Fin M, W i j * (x i - x j) ^ 2) +
                        (2 * t ^ 2) * (∑ j : Fin M, W i j * (y i - y j) ^ 2)) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [← Finset.sum_add_distrib, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun j _ => by ring
      rw [h2, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
    linarith
  calc (normSq (fun i => s * x i + t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i + t * y i)) +
       (normSq (fun i => s * x i - t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i - t * y i))
      = (normSq (fun i => s * x i + t * y i) + normSq (fun i => s * x i - t * y i)) +
        α * (graphLaplacianQuadForm W (fun i => s * x i + t * y i) +
             graphLaplacianQuadForm W (fun i => s * x i - t * y i)) := by ring
    _ = (2 * s ^ 2 * normSq x + 2 * t ^ 2 * normSq y) +
        α * (2 * s ^ 2 * graphLaplacianQuadForm W x + 2 * t ^ 2 * graphLaplacianQuadForm W y) := by
          rw [hn, hL]
    _ = 2 * s ^ 2 * (normSq x + α * graphLaplacianQuadForm W x) +
        2 * t ^ 2 * (normSq y + α * graphLaplacianQuadForm W y) := by ring

/-- **Stieltjes Spectral Symmetry & Polarized Weighted AM–GM Bilinear Bound:**
    Suppose `A, W` are symmetric entrywise-nonnegative matrices (`A` may have negative eigenvalues!),
    `α ≥ 0`, `μ ≥ 0`, and the *one-sided* generalized Rayleigh bound
    `quadForm A v ≤ μ (normSq v + α * ℰ_W(v))` holds for all `v`.
    Then:
    1. *Two-sided Stieltjes spectral symmetry:* `|quadForm A q| ≤ μ (normSq q + α * ℰ_W(q))` for all `q`;
    2. *Polarized weighted AM–GM:* for all `x, y` and positive Schur weights `ψx, ψy > 0`,
       `bilinForm A x y ≤ (μ / 2) * ((ψy / ψx) * B_α(x) + (ψx / ψy) * B_α(y))`. -/
theorem stieltjes_rayleigh_polarized_amgm_bound {M : ℕ}
    (A W : Fin M → Fin M → ℝ)
    (hSymA : ∀ i j, A i j = A j i) (hNonnegA : ∀ i j, 0 ≤ A i j)
    (hSymW : ∀ i j, W i j = W j i) (hNonnegW : ∀ i j, 0 ≤ W i j)
    (α μ : ℝ) (hα : 0 ≤ α)
    (hRayleigh : ∀ v : Fin M → ℝ, quadForm A v ≤ μ * (normSq v + α * graphLaplacianQuadForm W v)) :
    (∀ q : Fin M → ℝ, |quadForm A q| ≤ μ * (normSq q + α * graphLaplacianQuadForm W q)) ∧
    (0 ≤ μ → ∀ (x y : Fin M → ℝ) (ψx ψy : ℝ), 0 < ψx → 0 < ψy →
      bilinForm A x y ≤
        (μ / 2) * ((ψy / ψx) * (normSq x + α * graphLaplacianQuadForm W x) +
                   (ψx / ψy) * (normSq y + α * graphLaplacianQuadForm W y))) := by
  have hTwoSided : ∀ q : Fin M → ℝ,
      |quadForm A q| ≤ μ * (normSq q + α * graphLaplacianQuadForm W q) := by
    intro q
    have hAbsA : |quadForm A q| ≤ quadForm A (fun i => |q i|) := by
      unfold quadForm bilinForm
      calc |∑ i : Fin M, ∑ j : Fin M, A i j * q i * q j|
          ≤ ∑ i : Fin M, |∑ j : Fin M, A i j * q i * q j| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin M, ∑ j : Fin M, |A i j * q i * q j| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ = ∑ i : Fin M, ∑ j : Fin M, A i j * |q i| * |q j| := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
            rw [abs_mul, abs_mul, abs_of_nonneg (hNonnegA i j)]
    have hNormEq : normSq (fun i => |q i|) = normSq q := by
      unfold normSq; refine Finset.sum_congr rfl fun i _ => sq_abs (q i)
    have hLapLe : graphLaplacianQuadForm W (fun i => |q i|) ≤ graphLaplacianQuadForm W q :=
      graphLaplacian_abs_contraction W hSymW hNonnegW q
    have hUpperAbs := hRayleigh (fun i => |q i|)
    have hMuNonneg_or_zero :
        quadForm A (fun i => |q i|) ≤ μ * (normSq q + α * graphLaplacianQuadForm W q) := by
      have h0A : 0 ≤ quadForm A (fun i => |q i|) := by
        unfold quadForm bilinForm
        refine Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_
        exact mul_nonneg (mul_nonneg (hNonnegA i j) (abs_nonneg _)) (abs_nonneg _)
      have hBpos : 0 ≤ normSq (fun i => |q i|) + α * graphLaplacianQuadForm W (fun i => |q i|) := by
        refine add_nonneg (Finset.sum_nonneg fun i _ => sq_nonneg _) ?_
        exact mul_nonneg hα (graphLaplacian_quad_nonneg W hSymW hNonnegW _)
      by_cases hμ : 0 ≤ μ
      · have hBle : normSq (fun i => |q i|) + α * graphLaplacianQuadForm W (fun i => |q i|) ≤
            normSq q + α * graphLaplacianQuadForm W q := by
          rw [hNormEq]; linarith [mul_le_mul_of_nonneg_left hLapLe hα]
        exact le_trans hUpperAbs (mul_le_mul_of_nonneg_left hBle hμ)
      · push Not at hμ
        have hneg : μ * (normSq (fun i => |q i|) + α * graphLaplacianQuadForm W (fun i => |q i|)) ≤ 0 :=
          mul_nonpos_of_nonpos_of_nonneg (le_of_lt hμ) hBpos
        have hzeroB : normSq q + α * graphLaplacianQuadForm W q = 0 := by
          have hq0 : ∀ i, q i = 0 := by
            intro i
            have hsum0 : normSq (fun k => |q k|) = 0 := by
              have hnn1 : 0 ≤ normSq (fun k => |q k|) := Finset.sum_nonneg fun k _ => sq_nonneg _
              have hnn2 : 0 ≤ α * graphLaplacianQuadForm W (fun k => |q k|) :=
                mul_nonneg hα (graphLaplacian_quad_nonneg W hSymW hNonnegW _)
              have hB0 : normSq (fun k => |q k|) + α * graphLaplacianQuadForm W (fun k => |q k|) = 0 := by
                by_contra hne
                have hgt : 0 < normSq (fun k => |q k|) + α * graphLaplacianQuadForm W (fun k => |q k|) :=
                  lt_of_le_of_ne hBpos (Ne.symm hne)
                have hlt0 : μ * (normSq (fun k => |q k|) + α * graphLaplacianQuadForm W (fun k => |q k|)) < 0 :=
                  mul_neg_of_neg_of_pos hμ hgt
                linarith
              linarith
            rw [hNormEq] at hsum0
            have hi0 : q i ^ 2 ≤ normSq q :=
              Finset.single_le_sum (fun k _ => sq_nonneg (q k)) (Finset.mem_univ i)
            have hqi2 : q i ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
            exact sq_eq_zero_iff.mp hqi2
          have hqe : q = fun _ => 0 := funext hq0
          rw [hqe, graphLaplacian_uniform_zero]
          unfold normSq; simp
        rw [hzeroB, mul_zero]; linarith
    exact le_trans hAbsA hMuNonneg_or_zero
  refine ⟨hTwoSided, ?_⟩
  intro _hμ x y ψx ψy hψx hψy
  set s : ℝ := Real.sqrt (ψy / ψx)
  set t : ℝ := Real.sqrt (ψx / ψy)
  have hs2 : s ^ 2 = ψy / ψx := Real.sq_sqrt (le_of_lt (div_pos hψy hψx))
  have ht2 : t ^ 2 = ψx / ψy := Real.sq_sqrt (le_of_lt (div_pos hψx hψy))
  have hst : s * t = 1 := by
    dsimp only [s, t]
    rw [← Real.sqrt_mul (le_of_lt (div_pos hψy hψx))]
    have hmul : (ψy / ψx) * (ψx / ψy) = 1 := by
      field_simp [ne_of_gt hψx, ne_of_gt hψy]
    rw [hmul, Real.sqrt_one]
  have hPlus : quadForm A (fun i => s * x i + t * y i) ≤
      μ * (normSq (fun i => s * x i + t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i + t * y i)) :=
    (abs_le.mp (hTwoSided (fun i => s * x i + t * y i))).2
  have hMinus : -(μ * (normSq (fun i => s * x i - t * y i) +
      α * graphLaplacianQuadForm W (fun i => s * x i - t * y i))) ≤
      quadForm A (fun i => s * x i - t * y i) :=
    (abs_le.mp (hTwoSided (fun i => s * x i - t * y i))).1
  have hPol : quadForm A (fun i => s * x i + t * y i) - quadForm A (fun i => s * x i - t * y i) =
      4 * bilinForm A x y := by
    have hp := quadForm_lin_comb A hSymA s t x y
    have hm : quadForm A (fun i => s * x i - t * y i) =
        quadForm A (fun i => s * x i + (-t) * y i) := by
      congr; ext i; ring
    rw [hm, quadForm_lin_comb A hSymA s (-t) x y, hp]
    calc (s ^ 2 * quadForm A x + 2 * s * t * bilinForm A x y + t ^ 2 * quadForm A y) -
         (s ^ 2 * quadForm A x + 2 * s * (-t) * bilinForm A x y + (-t) ^ 2 * quadForm A y)
        = 4 * (s * t) * bilinForm A x y := by ring
      _ = 4 * bilinForm A x y := by rw [hst]; ring
  have hPar := stieltjes_parallelogram W hSymW α s t x y
  have hComb : 4 * bilinForm A x y ≤
      μ * (2 * s ^ 2 * (normSq x + α * graphLaplacianQuadForm W x) +
           2 * t ^ 2 * (normSq y + α * graphLaplacianQuadForm W y)) := by
    have h1 : quadForm A (fun i => s * x i + t * y i) - quadForm A (fun i => s * x i - t * y i) ≤
        μ * ((normSq (fun i => s * x i + t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i + t * y i)) +
             (normSq (fun i => s * x i - t * y i) + α * graphLaplacianQuadForm W (fun i => s * x i - t * y i))) := by
      linarith
    rw [hPol, hPar] at h1
    exact h1
  rw [hs2, ht2] at hComb
  linarith

/-- **Rayleigh–Ritz Rank-1 Tensor-Product Galerkin Projection Identity:**
    Restricting any multi-channel operator `H_{(i,n),(j,m)}` to the separable rank-1
    subspace `u_{i,n} = q_i ϕ_n` with unit profile `∑_i q_i² = 1` preserves the Euclidean
    norm identically and projects `H` onto `H_q(n,m) = ∑_{i,j} q_i H_{(i,n),(j,m)} q_j`. -/
theorem rayleigh_ritz_tensor_projection {M N : ℕ}
    (H : Fin M → Fin N → Fin M → Fin N → ℝ)
    (q : Fin M → ℝ) (hq : normSq q = 1) (ϕ : Fin N → ℝ) :
    (∑ i : Fin M, ∑ n : Fin N, (q i * ϕ n) ^ 2 = normSq ϕ) ∧
    (∑ i : Fin M, ∑ n : Fin N, ∑ j : Fin M, ∑ m : Fin N,
        H i n j m * (q i * ϕ n) * (q j * ϕ m) =
      ∑ n : Fin N, ∑ m : Fin N,
        (∑ i : Fin M, ∑ j : Fin M, q i * H i n j m * q j) * ϕ n * ϕ m) := by
  constructor
  · unfold normSq at hq ⊢
    have h1 : (∑ i : Fin M, ∑ n : Fin N, (q i * ϕ n) ^ 2) =
        (∑ i : Fin M, q i ^ 2) * (∑ n : Fin N, ϕ n ^ 2) := by
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun n _ => by ring
    rw [h1, hq, one_mul]
  · have hswap1 :
        (∑ i : Fin M, ∑ n : Fin N, ∑ j : Fin M, ∑ m : Fin N,
            H i n j m * (q i * ϕ n) * (q j * ϕ m)) =
        ∑ n : Fin N, ∑ i : Fin M, ∑ m : Fin N, ∑ j : Fin M,
            (q i * H i n j m * q j) * ϕ n * ϕ m := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun n _ => Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun m _ => Finset.sum_congr rfl fun j _ => by ring
    rw [hswap1]
    refine Finset.sum_congr rfl fun n _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun m _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul]

/-- Elementary finite Cauchy–Schwarz inequality `(∑_i x_i y_i)² ≤ (∑_i x_i²)(∑_j y_j²)` via Lagrange's identity. -/
lemma fin_cauchy_schwarz_sq {M : ℕ} (x y : Fin M → ℝ) :
    dotProd x y ^ 2 ≤ normSq x * normSq y := by
  unfold dotProd normSq
  have hlag :
      0 ≤ ∑ i : Fin M, ∑ j : Fin M, (x i * y j - x j * y i) ^ 2 :=
    Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => sq_nonneg _
  have hexp :
      (∑ i : Fin M, ∑ j : Fin M, (x i * y j - x j * y i) ^ 2) =
        2 * (∑ i : Fin M, x i ^ 2) * (∑ j : Fin M, y j ^ 2) -
        2 * (∑ i : Fin M, x i * y i) ^ 2 := by
    have h1 :
        (∑ i : Fin M, ∑ j : Fin M, (x i * y j - x j * y i) ^ 2) =
          (∑ i : Fin M, ∑ j : Fin M, x i ^ 2 * y j ^ 2) -
          2 * (∑ i : Fin M, ∑ j : Fin M, (x i * y i) * (x j * y j)) +
          (∑ i : Fin M, ∑ j : Fin M, x j ^ 2 * y i ^ 2) := by
      have hr :
          (∑ i : Fin M, ∑ j : Fin M, (x i * y j - x j * y i) ^ 2) =
            ∑ i : Fin M, ∑ j : Fin M,
              ((x i ^ 2 * y j ^ 2 - 2 * ((x i * y i) * (x j * y j))) + x j ^ 2 * y i ^ 2) := by
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
      rw [hr]
      simp_rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
    have hp1 : (∑ i : Fin M, ∑ j : Fin M, x i ^ 2 * y j ^ 2) =
        (∑ i : Fin M, x i ^ 2) * (∑ j : Fin M, y j ^ 2) := by
      rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]
    have hp2 : (∑ i : Fin M, ∑ j : Fin M, x j ^ 2 * y i ^ 2) =
        (∑ i : Fin M, x i ^ 2) * (∑ j : Fin M, y j ^ 2) := by
      rw [Finset.sum_comm]
      have hcomm : (∑ j : Fin M, ∑ i : Fin M, x j ^ 2 * y i ^ 2) =
          ∑ i : Fin M, ∑ j : Fin M, x i ^ 2 * y j ^ 2 := rfl
      rw [hcomm, hp1]
    have hp3 : (∑ i : Fin M, ∑ j : Fin M, (x i * y i) * (x j * y j)) =
        (∑ i : Fin M, x i * y i) ^ 2 := by
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]
    rw [h1, hp1, hp2, hp3]; ring
  linarith

/-- **Non-Asymptotic Fiedler Algebraic-Connectivity Rayleigh Collapse Bound:**
    Let `A, L` be symmetric operators on `Fin M → ℝ`, and `u₀` a unit nullvector of `L`
    (`normSq u₀ = 1`, `bilinForm L u₀ v = 0` for all `v`) such that on the orthogonal
    subspace `dotProd u₀ v = 0`:
      `γ₂ * normSq v ≤ quadForm L v` and `quadForm A v ≤ C₊ * normSq v` (`γ₂, C₊ ≥ 0`).
    Let `M₀ = quadForm A u₀ > 0` and `V = normSq (fun i => (∑ j, A i j * u₀ j) - M₀ * u₀ i)`.
    Then for EVERY `α ≥ 0` and EVERY `q : Fin M → ℝ`:
      `quadForm A q ≤ (M₀ + (C₊ + V / M₀) / (1 + α * γ₂)) * (normSq q + α * quadForm L q)`. -/
theorem fiedler_rayleigh_collapse_bound {M : ℕ}
    (A L : Fin M → Fin M → ℝ)
    (hSymA : ∀ i j, A i j = A j i)
    (hSymL : ∀ i j, L i j = L j i)
    (u₀ : Fin M → ℝ) (hu₀ : normSq u₀ = 1)
    (hNullL : ∀ v : Fin M → ℝ, bilinForm L u₀ v = 0)
    (γ₂ Cplus : ℝ) (hγ₂ : 0 ≤ γ₂) (hCplus : 0 ≤ Cplus)
    (hFiedler : ∀ v : Fin M → ℝ, dotProd u₀ v = 0 → γ₂ * normSq v ≤ quadForm L v)
    (hPerpA : ∀ v : Fin M → ℝ, dotProd u₀ v = 0 → quadForm A v ≤ Cplus * normSq v)
    (hM₀ : 0 < quadForm A u₀)
    (α : ℝ) (hα : 0 ≤ α) (q : Fin M → ℝ) :
    let M₀ : ℝ := quadForm A u₀
    let V : ℝ := normSq (fun i => (∑ j : Fin M, A i j * u₀ j) - M₀ * u₀ i)
    quadForm A q ≤
      (M₀ + (Cplus + V / M₀) / (1 + α * γ₂)) * (normSq q + α * quadForm L q) := by
  dsimp only
  set M₀ : ℝ := quadForm A u₀
  set w_res : Fin M → ℝ := fun i => (∑ j : Fin M, A i j * u₀ j) - M₀ * u₀ i
  set V : ℝ := normSq w_res
  set c : ℝ := dotProd u₀ q
  set v : Fin M → ℝ := fun i => q i - c * u₀ i
  have hv_orth : dotProd u₀ v = 0 := by
    unfold normSq at hu₀
    unfold dotProd
    have h1 : (∑ i : Fin M, u₀ i * (q i - c * u₀ i)) =
        (∑ i : Fin M, u₀ i * q i) - c * (∑ i : Fin M, u₀ i ^ 2) := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [h1, hu₀]; dsimp only [c, dotProd]; ring
  have hq_decomp : q = fun i => c * u₀ i + 1 * v i := by
    ext i; dsimp only [v]; ring
  have hNormDecomp : normSq q = c ^ 2 + normSq v := by
    unfold normSq at hu₀ ⊢
    unfold dotProd at hv_orth
    have h1 : (∑ i : Fin M, q i ^ 2) =
        ∑ i : Fin M, (c * u₀ i + v i) ^ 2 := by
      refine Finset.sum_congr rfl fun i _ => by dsimp only [v]; ring
    have h2 : (∑ i : Fin M, (c * u₀ i + v i) ^ 2) =
        c ^ 2 * (∑ i : Fin M, u₀ i ^ 2) + 2 * c * (∑ i : Fin M, u₀ i * v i) +
        (∑ i : Fin M, v i ^ 2) := by
      have hr : (∑ i : Fin M, (c * u₀ i + v i) ^ 2) =
          ∑ i : Fin M, ((c ^ 2 * u₀ i ^ 2 + 2 * c * (u₀ i * v i)) + v i ^ 2) := by
        refine Finset.sum_congr rfl fun i _ => by ring
      rw [hr]; simp_rw [Finset.sum_add_distrib, ← Finset.mul_sum]
    rw [h1, h2, hu₀, hv_orth]; ring
  have hLDecomp : quadForm L q = quadForm L v := by
    rw [hq_decomp, quadForm_lin_comb L hSymL c 1 u₀ v]
    have hL00 : quadForm L u₀ = 0 := hNullL u₀
    have hL0v : bilinForm L u₀ v = 0 := hNullL v
    rw [hL00, hL0v]; ring
  have hDenomLower : c ^ 2 + (1 + α * γ₂) * normSq v ≤ normSq q + α * quadForm L q := by
    rw [hNormDecomp, hLDecomp]
    have hf := mul_le_mul_of_nonneg_left (hFiedler v hv_orth) hα
    linarith
  have hADecomp : quadForm A q = M₀ * c ^ 2 + 2 * c * bilinForm A u₀ v + quadForm A v := by
    rw [hq_decomp, quadForm_lin_comb A hSymA c 1 u₀ v]; ring
  have hCrossEq : bilinForm A u₀ v = dotProd w_res v := by
    unfold bilinForm dotProd
    have hsym_u0v : (∑ i : Fin M, ∑ j : Fin M, A i j * u₀ i * v j) =
        ∑ i : Fin M, (∑ j : Fin M, A i j * u₀ j) * v i := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => by rw [hSymA j i]
    have hsub0 : (∑ i : Fin M, M₀ * u₀ i * v i) = M₀ * dotProd u₀ v := by
      unfold dotProd; rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => by ring
    have hrhs : (∑ i : Fin M, w_res i * v i) =
        (∑ i : Fin M, (∑ j : Fin M, A i j * u₀ j) * v i) - (∑ i : Fin M, M₀ * u₀ i * v i) := by
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ => by dsimp only [w_res]; ring
    rw [hrhs, hsym_u0v, hsub0, hv_orth, mul_zero, sub_zero]
  have hCS : bilinForm A u₀ v ^ 2 ≤ V * normSq v := by
    rw [hCrossEq]; exact fin_cauchy_schwarz_sq w_res v
  set G : ℝ := 1 + α * γ₂
  have hG_pos : 0 < G := by positivity
  have hM0_ne : M₀ ≠ 0 := ne_of_gt hM₀
  have hG_ne : G ≠ 0 := ne_of_gt hG_pos
  -- Exact sum-of-squares bound on the cross term:
  -- 2 * c * bilinForm A u₀ v ≤ (V / (M₀ * G)) * c² + (M₀ * G) * normSq v
  have hCrossBound :
      2 * c * bilinForm A u₀ v ≤ (V / (M₀ * G)) * c ^ 2 + (M₀ * G) * normSq v := by
    have hV_nn : 0 ≤ V := Finset.sum_nonneg fun i _ => sq_nonneg _
    have hNv_nn : 0 ≤ normSq v := Finset.sum_nonneg fun i _ => sq_nonneg _
    have hsq :
        (2 * c * bilinForm A u₀ v) ≤
          2 * |c| * Real.sqrt (V * normSq v) := by
      have h1 : |bilinForm A u₀ v| ≤ Real.sqrt (V * normSq v) :=
        Real.abs_le_sqrt hCS
      have h2 : c * bilinForm A u₀ v ≤ |c| * |bilinForm A u₀ v| := by
        rw [← abs_mul]; exact le_abs_self _
      have h3 : |c| * |bilinForm A u₀ v| ≤ |c| * Real.sqrt (V * normSq v) :=
        mul_le_mul_of_nonneg_left h1 (abs_nonneg c)
      linarith
    have hamgm :
        2 * |c| * Real.sqrt (V * normSq v) ≤
          (V / (M₀ * G)) * c ^ 2 + (M₀ * G) * normSq v := by
      have hMG_pos : 0 < M₀ * G := mul_pos hM₀ hG_pos
      set a_t : ℝ := Real.sqrt (V / (M₀ * G)) * |c|
      set b_t : ℝ := Real.sqrt (M₀ * G * normSq v)
      have h0 : 0 ≤ (a_t - b_t) ^ 2 := sq_nonneg _
      have ha2 : a_t ^ 2 = (V / (M₀ * G)) * c ^ 2 := by
        dsimp only [a_t]
        rw [mul_pow, Real.sq_sqrt (div_nonneg hV_nn (le_of_lt hMG_pos)), sq_abs]
      have hb2 : b_t ^ 2 = (M₀ * G) * normSq v :=
        Real.sq_sqrt (mul_nonneg (le_of_lt hMG_pos) hNv_nn)
      have hab : a_t * b_t = |c| * Real.sqrt (V * normSq v) := by
        dsimp only [a_t, b_t]
        rw [mul_comm (Real.sqrt (V / (M₀ * G))) |c|, mul_assoc]
        congr 1
        rw [← Real.sqrt_mul (div_nonneg hV_nn (le_of_lt hMG_pos))]
        congr 1
        field_simp [ne_of_gt hMG_pos]
      nlinarith
    exact le_trans hsq hamgm
  have hQuadV : quadForm A v ≤ Cplus * normSq v := hPerpA v hv_orth
  set μ_F : ℝ := M₀ + (Cplus + V / M₀) / G
  have hμ_F_nonneg : 0 ≤ μ_F := by
    have hV_nn : 0 ≤ V := Finset.sum_nonneg fun i _ => sq_nonneg _
    positivity
  have hStep1 :
      quadForm A q ≤ μ_F * (c ^ 2 + G * normSq v) := by
    have hNv_nn : 0 ≤ normSq v := Finset.sum_nonneg fun i _ => sq_nonneg _
    have hV_nn : 0 ≤ V := Finset.sum_nonneg fun i _ => sq_nonneg _
    have hC_c2 : (M₀ + V / (M₀ * G)) * c ^ 2 ≤ μ_F * c ^ 2 := by
      refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg c)
      dsimp only [μ_F]
      have hrew : M₀ + (Cplus + V / M₀) / G = M₀ + Cplus / G + V / (M₀ * G) := by
        field_simp [hM0_ne, hG_ne]; ring
      have hCG : 0 ≤ Cplus / G := div_nonneg hCplus (le_of_lt hG_pos)
      linarith
    have hC_v2 : (M₀ * G + Cplus) * normSq v ≤ (μ_F * G) * normSq v := by
      refine mul_le_mul_of_nonneg_right ?_ hNv_nn
      dsimp only [μ_F]
      have hrew : (M₀ + (Cplus + V / M₀) / G) * G = M₀ * G + Cplus + V / M₀ := by
        field_simp [hM0_ne, hG_ne]; ring
      have hVM : 0 ≤ V / M₀ := div_nonneg hV_nn (le_of_lt hM₀)
      linarith
    linarith
  exact le_trans hStep1 (mul_le_mul_of_nonneg_left hDenomLower hμ_F_nonneg)

/-- Stationary-measure / DOS-weighted Graph-Laplacian quadratic form
    `ℰ̃_{W_sym, w}(u) = ℰ_{W_sym}(fun i => u_i / √w_i) = (1/2) ∑_{i,j} W_sym_{ij} (u_i/√w_i - u_j/√w_j)²`
    with stationary nullvector `u_i = c √w_i`. -/
noncomputable def weightedGraphLaplacianQuadForm {M : ℕ}
    (w : Fin M → ℝ) (Wsym : Fin M → Fin M → ℝ) (u : Fin M → ℝ) : ℝ :=
  graphLaplacianQuadForm Wsym (fun i => u i / Real.sqrt (w i))

/-- **Stationary-Weighted Graph-Laplacian Nonnegativity & Nullspace (`u_i = c √w_i`):** -/
theorem weightedGraphLaplacian_nonneg_and_null {M : ℕ}
    (w : Fin M → ℝ) (hw : ∀ i, 0 < w i)
    (Wsym : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, Wsym i j = Wsym j i) (hNonneg : ∀ i j, 0 ≤ Wsym i j) :
    (∀ u : Fin M → ℝ, 0 ≤ weightedGraphLaplacianQuadForm w Wsym u) ∧
    (∀ c : ℝ, weightedGraphLaplacianQuadForm w Wsym (fun i => c * Real.sqrt (w i)) = 0) ∧
    (∀ u : Fin M → ℝ,
      weightedGraphLaplacianQuadForm w Wsym (fun i => |u i|) ≤
        weightedGraphLaplacianQuadForm w Wsym u) := by
  refine ⟨fun u => graphLaplacian_quad_nonneg Wsym hSym hNonneg _, ?_, ?_⟩
  · intro c
    unfold weightedGraphLaplacianQuadForm
    have hconst : (fun i : Fin M => (c * Real.sqrt (w i)) / Real.sqrt (w i)) = fun _ => c := by
      ext i
      exact mul_div_cancel_right₀ c (ne_of_gt (Real.sqrt_pos.mpr (hw i)))
    rw [hconst, graphLaplacian_uniform_zero]
  · intro u
    unfold weightedGraphLaplacianQuadForm
    have habs : (fun i : Fin M => |u i| / Real.sqrt (w i)) =
        fun i => |u i / Real.sqrt (w i)| := by
      ext i
      rw [abs_div, abs_of_pos (Real.sqrt_pos.mpr (hw i))]
    rw [habs]
    exact graphLaplacian_abs_contraction Wsym hSym hNonneg _

/-- **Stationary-Weighted Stieltjes Spectral Symmetry & Polarized Weighted AM–GM Bound:**
    Generalizes `stieltjes_rayleigh_polarized_amgm_bound` to unequal stationary/DOS weights `w_i > 0`
    where the normalized Graph-Laplacian form `ℰ̃_{Wsym, w}(u)` has nullvector `√w`. -/
theorem weighted_stieltjes_rayleigh_polarized_amgm_bound {M : ℕ}
    (w : Fin M → ℝ) (hw : ∀ i, 0 < w i)
    (A Wsym : Fin M → Fin M → ℝ)
    (hSymA : ∀ i j, A i j = A j i) (hNonnegA : ∀ i j, 0 ≤ A i j)
    (hSymW : ∀ i j, Wsym i j = Wsym j i) (hNonnegW : ∀ i j, 0 ≤ Wsym i j)
    (α μ : ℝ) (hα : 0 ≤ α)
    (hRayleigh : ∀ v : Fin M → ℝ,
      quadForm A v ≤ μ * (normSq v + α * weightedGraphLaplacianQuadForm w Wsym v)) :
    (∀ q : Fin M → ℝ,
      |quadForm A q| ≤ μ * (normSq q + α * weightedGraphLaplacianQuadForm w Wsym q)) ∧
    (0 ≤ μ → ∀ (x y : Fin M → ℝ) (ψx ψy : ℝ), 0 < ψx → 0 < ψy →
      bilinForm A x y ≤
        (μ / 2) * ((ψy / ψx) * (normSq x + α * weightedGraphLaplacianQuadForm w Wsym x) +
                   (ψx / ψy) * (normSq y + α * weightedGraphLaplacianQuadForm w Wsym y))) := by
  have hProps := weightedGraphLaplacian_nonneg_and_null w hw Wsym hSymW hNonnegW
  have hTwoSided : ∀ q : Fin M → ℝ,
      |quadForm A q| ≤ μ * (normSq q + α * weightedGraphLaplacianQuadForm w Wsym q) := by
    intro q
    have hAbsA : |quadForm A q| ≤ quadForm A (fun i => |q i|) := by
      unfold quadForm bilinForm
      calc |∑ i : Fin M, ∑ j : Fin M, A i j * q i * q j|
          ≤ ∑ i : Fin M, |∑ j : Fin M, A i j * q i * q j| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin M, ∑ j : Fin M, |A i j * q i * q j| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ = ∑ i : Fin M, ∑ j : Fin M, A i j * |q i| * |q j| := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
            rw [abs_mul, abs_mul, abs_of_nonneg (hNonnegA i j)]
    have hNormEq : normSq (fun i => |q i|) = normSq q := by
      unfold normSq; refine Finset.sum_congr rfl fun i _ => sq_abs (q i)
    have hLapLe := hProps.2.2 q
    have hUpperAbs := hRayleigh (fun i => |q i|)
    have h0A : 0 ≤ quadForm A (fun i => |q i|) := by
      unfold quadForm bilinForm
      refine Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_
      exact mul_nonneg (mul_nonneg (hNonnegA i j) (abs_nonneg _)) (abs_nonneg _)
    have hBpos : 0 ≤ normSq (fun i => |q i|) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => |q i|) :=
      add_nonneg (Finset.sum_nonneg fun i _ => sq_nonneg _) (mul_nonneg hα (hProps.1 _))
    by_cases hμ : 0 ≤ μ
    · have hBle : normSq (fun i => |q i|) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => |q i|) ≤
          normSq q + α * weightedGraphLaplacianQuadForm w Wsym q := by
        rw [hNormEq]; linarith [mul_le_mul_of_nonneg_left hLapLe hα]
      exact le_trans hAbsA (le_trans hUpperAbs (mul_le_mul_of_nonneg_left hBle hμ))
    · push Not at hμ
      have hneg : μ * (normSq (fun i => |q i|) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => |q i|)) ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg (le_of_lt hμ) hBpos
      have hq0 : ∀ i, q i = 0 := by
        intro i
        have hnn1 : 0 ≤ normSq (fun k => |q k|) := Finset.sum_nonneg fun k _ => sq_nonneg _
        have hnn2 : 0 ≤ α * weightedGraphLaplacianQuadForm w Wsym (fun k => |q k|) :=
          mul_nonneg hα (hProps.1 _)
        have hB0 : normSq (fun k => |q k|) + α * weightedGraphLaplacianQuadForm w Wsym (fun k => |q k|) = 0 := by
          by_contra hne
          have hgt := lt_of_le_of_ne hBpos (Ne.symm hne)
          linarith [mul_neg_of_neg_of_pos hμ hgt]
        have hsum0 : normSq q = 0 := by rw [← hNormEq]; linarith
        have hi0 : q i ^ 2 ≤ normSq q :=
          Finset.single_le_sum (fun k _ => sq_nonneg (q k)) (Finset.mem_univ i)
        exact sq_eq_zero_iff.mp (le_antisymm (by linarith) (sq_nonneg _))
      have hqe : q = fun i => 0 * Real.sqrt (w i) := by ext i; simp [hq0 i]
      rw [hqe, hProps.2.1 0]
      have hn0 : normSq (fun i : Fin M => (0 : ℝ) * Real.sqrt (w i)) = 0 := by unfold normSq; simp
      rw [hn0]
      have hA0 : quadForm A (fun i : Fin M => (0 : ℝ) * Real.sqrt (w i)) = 0 := by
        unfold quadForm bilinForm; simp
      rw [hA0, abs_zero]; linarith
  refine ⟨hTwoSided, ?_⟩
  intro _hμ x y ψx ψy hψx hψy
  set s : ℝ := Real.sqrt (ψy / ψx)
  set t : ℝ := Real.sqrt (ψx / ψy)
  have hs2 : s ^ 2 = ψy / ψx := Real.sq_sqrt (le_of_lt (div_pos hψy hψx))
  have ht2 : t ^ 2 = ψx / ψy := Real.sq_sqrt (le_of_lt (div_pos hψx hψy))
  have hst : s * t = 1 := by
    dsimp only [s, t]
    rw [← Real.sqrt_mul (le_of_lt (div_pos hψy hψx))]
    have hmul : (ψy / ψx) * (ψx / ψy) = 1 := by field_simp [ne_of_gt hψx, ne_of_gt hψy]
    rw [hmul, Real.sqrt_one]
  have hPlus := (abs_le.mp (hTwoSided (fun i => s * x i + t * y i))).2
  have hMinus := (abs_le.mp (hTwoSided (fun i => s * x i - t * y i))).1
  have hPol : quadForm A (fun i => s * x i + t * y i) - quadForm A (fun i => s * x i - t * y i) =
      4 * bilinForm A x y := by
    have hp := quadForm_lin_comb A hSymA s t x y
    have hm : quadForm A (fun i => s * x i - t * y i) = quadForm A (fun i => s * x i + (-t) * y i) := by
      congr; ext i; ring
    rw [hm, quadForm_lin_comb A hSymA s (-t) x y, hp]
    calc (s ^ 2 * quadForm A x + 2 * s * t * bilinForm A x y + t ^ 2 * quadForm A y) -
         (s ^ 2 * quadForm A x + 2 * s * (-t) * bilinForm A x y + (-t) ^ 2 * quadForm A y)
        = 4 * (s * t) * bilinForm A x y := by ring
      _ = 4 * bilinForm A x y := by rw [hst]; ring
  have hParW :
      weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i + t * y i) +
      weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i - t * y i) =
        2 * s ^ 2 * weightedGraphLaplacianQuadForm w Wsym x +
        2 * t ^ 2 * weightedGraphLaplacianQuadForm w Wsym y := by
    unfold weightedGraphLaplacianQuadForm
    have hlin1 : (fun i => (s * x i + t * y i) / Real.sqrt (w i)) =
        fun i => s * (x i / Real.sqrt (w i)) + t * (y i / Real.sqrt (w i)) := by ext i; ring
    have hlin2 : (fun i => (s * x i - t * y i) / Real.sqrt (w i)) =
        fun i => s * (x i / Real.sqrt (w i)) - t * (y i / Real.sqrt (w i)) := by ext i; ring
    rw [hlin1, hlin2]
    have hp0 := stieltjes_parallelogram Wsym hSymW 1 s t
      (fun i => x i / Real.sqrt (w i)) (fun i => y i / Real.sqrt (w i))
    have hn0 := stieltjes_parallelogram Wsym hSymW 0 s t
      (fun i => x i / Real.sqrt (w i)) (fun i => y i / Real.sqrt (w i))
    linarith
  have hParN :
      normSq (fun i => s * x i + t * y i) + normSq (fun i => s * x i - t * y i) =
        2 * s ^ 2 * normSq x + 2 * t ^ 2 * normSq y := by
    have hn0 := stieltjes_parallelogram Wsym hSymW 0 s t x y
    linarith
  have hComb : 4 * bilinForm A x y ≤
      μ * (2 * s ^ 2 * (normSq x + α * weightedGraphLaplacianQuadForm w Wsym x) +
           2 * t ^ 2 * (normSq y + α * weightedGraphLaplacianQuadForm w Wsym y)) := by
    have h1 : quadForm A (fun i => s * x i + t * y i) - quadForm A (fun i => s * x i - t * y i) ≤
        μ * ((normSq (fun i => s * x i + t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i + t * y i)) +
             (normSq (fun i => s * x i - t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i - t * y i))) := by
      linarith
    rw [hPol] at h1
    have hsum_par :
        (normSq (fun i => s * x i + t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i + t * y i)) +
        (normSq (fun i => s * x i - t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i - t * y i)) =
        2 * s ^ 2 * (normSq x + α * weightedGraphLaplacianQuadForm w Wsym x) +
        2 * t ^ 2 * (normSq y + α * weightedGraphLaplacianQuadForm w Wsym y) := by
      calc (normSq (fun i => s * x i + t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i + t * y i)) +
           (normSq (fun i => s * x i - t * y i) + α * weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i - t * y i))
          = (normSq (fun i => s * x i + t * y i) + normSq (fun i => s * x i - t * y i)) +
            α * (weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i + t * y i) +
                 weightedGraphLaplacianQuadForm w Wsym (fun i => s * x i - t * y i)) := by ring
        _ = (2 * s ^ 2 * normSq x + 2 * t ^ 2 * normSq y) +
            α * (2 * s ^ 2 * weightedGraphLaplacianQuadForm w Wsym x +
                 2 * t ^ 2 * weightedGraphLaplacianQuadForm w Wsym y) := by rw [hParN, hParW]
        _ = _ := by ring
    rw [hsum_par] at h1
    exact h1
  rw [hs2, ht2] at hComb
  linarith

/-! ## Section 5 — Signless Graph Laplacian Quadratic Form (Magnetic / Antiferromagnetic Dual) -/

/-- Signless Graph-Laplacian quadratic form `𝒬_W(u) = ∑_{i,j} W_{ij} u_i² + ∑_{i,j} W_{ij} u_i u_j`.
    Dual to the Dirichlet Graph Laplacian `ℰ_W(u)`: positive on isotropic states (`(u_i + u_j)²`),
    strictly positive on diagonal self-loops (`2 W_{ii} u_i²`), and vanishing on balanced
    sign-changing (`u_j = -u_i`) off-diagonal pairs. -/
def signlessGraphLaplacianQuadForm {M : ℕ} (W : Fin M → Fin M → ℝ) (u : Fin M → ℝ) : ℝ :=
  (∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2) + quadForm W u

/-- **Exact Sum-of-Squares Signless-Laplacian Identity:**
    For any symmetric weight matrix `W_{ij} = W_{ji}`,
    `𝒬_W(u) = (1/2) ∑_{i,j} W_{ij} (u_i + u_j)²`. -/
theorem signlessGraphLaplacian_quad_eq_half_sum_sq {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (u : Fin M → ℝ) :
    signlessGraphLaplacianQuadForm W u =
      (1 / 2 : ℝ) * ∑ i : Fin M, ∑ j : Fin M, W i j * (u i + u j) ^ 2 := by
  unfold signlessGraphLaplacianQuadForm quadForm bilinForm
  have hswap :
      (∑ i : Fin M, ∑ j : Fin M, W i j * u j ^ 2) =
        ∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2 := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [hSym j i]
  have hexp :
      (∑ i : Fin M, ∑ j : Fin M, W i j * (u i + u j) ^ 2) =
        (∑ i : Fin M, ∑ j : Fin M, W i j * u i ^ 2)
        + 2 * (∑ i : Fin M, ∑ j : Fin M, W i j * u i * u j)
        + (∑ i : Fin M, ∑ j : Fin M, W i j * u j ^ 2) := by
    have h1 :
        (∑ i : Fin M, ∑ j : Fin M, W i j * (u i + u j) ^ 2) =
          ∑ i : Fin M, ∑ j : Fin M,
            ((W i j * u i ^ 2 + 2 * (W i j * u i * u j)) + W i j * u j ^ 2) := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    rw [h1]
    simp_rw [Finset.sum_add_distrib, ← Finset.mul_sum]
  rw [hexp, hswap]
  ring

/-- **Nonnegativity of Signless Graph-Laplacian Quadratic Form:**
    `0 ≤ 𝒬_W(u)` for every symmetric nonnegative weight matrix `W`. -/
theorem signlessGraphLaplacian_quad_nonneg {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (hNonneg : ∀ i j, 0 ≤ W i j) (u : Fin M → ℝ) :
    0 ≤ signlessGraphLaplacianQuadForm W u := by
  rw [signlessGraphLaplacian_quad_eq_half_sum_sq W hSym u]
  refine mul_nonneg (by norm_num) (Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_)
  exact mul_nonneg (hNonneg i j) (sq_nonneg _)

/-- **Diagonal Lower Bound on the Signless Graph Laplacian (Abrikosov–Gor'kov Self-Loop Floor):**
    For every symmetric nonnegative `W`, `2 ∑_i W_{ii} u_i² ≤ 𝒬_W(u)`, which is invariant under
    `u ↦ |u|` and strictly positive even at `M = 1` whenever `W_{00} > 0`. -/
theorem signlessGraphLaplacian_ge_twice_diag {M : ℕ} (W : Fin M → Fin M → ℝ)
    (hSym : ∀ i j, W i j = W j i) (hNonneg : ∀ i j, 0 ≤ W i j) (u : Fin M → ℝ) :
    2 * (∑ i : Fin M, W i i * u i ^ 2) ≤ signlessGraphLaplacianQuadForm W u := by
  rw [signlessGraphLaplacian_quad_eq_half_sum_sq W hSym u]
  have hdiag :
      (∑ i : Fin M, W i i * (u i + u i) ^ 2) ≤
        ∑ i : Fin M, ∑ j : Fin M, W i j * (u i + u j) ^ 2 := by
    refine Finset.sum_le_sum fun i _ => ?_
    have hmem : i ∈ (Finset.univ : Finset (Fin M)) := Finset.mem_univ i
    exact Finset.single_le_sum (fun j _ => mul_nonneg (hNonneg i j) (sq_nonneg _)) hmem
  have heq : (1 / 2 : ℝ) * ∑ i : Fin M, W i i * (u i + u i) ^ 2 =
      2 * (∑ i : Fin M, W i i * u i ^ 2) := by
    rw [Finset.mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => by ring
  linarith [mul_le_mul_of_nonneg_left hdiag (by norm_num : (0 : ℝ) ≤ 1 / 2)]

/-- **Isotropic Enhancement & Antisymmetric (`s_±`) Dual-Anderson Cancellation:**
    On a uniform vector `u_i = c`, `𝒬_W(c) = 2 c² ∑_{i,j} W_{ij}`; on any sign-changing pair
    `u_j = -u_i`, the off-diagonal term `W_{ij} (u_i + u_j)²` vanishes identically. -/
theorem signlessGraphLaplacian_uniform_and_antisym {M : ℕ} (W : Fin M → Fin M → ℝ)
    (c : ℝ) (u : Fin M → ℝ) :
    (signlessGraphLaplacianQuadForm W (fun _ => c) =
      2 * c ^ 2 * ∑ i : Fin M, ∑ j : Fin M, W i j) ∧
    (∀ i j : Fin M, u j = -u i → W i j * (u i + u j) ^ 2 = 0) := by
  refine ⟨?_, ?_⟩
  · unfold signlessGraphLaplacianQuadForm quadForm bilinForm
    rw [Finset.mul_sum]
    have h1 : (∑ i : Fin M, ∑ j : Fin M, W i j * c ^ 2) +
        (∑ i : Fin M, ∑ j : Fin M, W i j * c * c) =
        ∑ i : Fin M, (2 * c ^ 2 * ∑ j : Fin M, W i j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib, Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => by ring
    exact h1
  · intro i j hflip
    rw [hflip]; ring

end QEDCore.Principles.GraphLaplacianSpectra
