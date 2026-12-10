import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Fin
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination

/-!
# Shared Math Trunk — Elliptic Curve & ECDSA Algebraic Structure (`QEDCore.Algebra.EllipticCurveECDSA`)

Domain-agnostic algebraic theorems over arbitrary commutative rings and fields underlying
structural analysis of ECDSA and `j = 0` elliptic curves (`y² = x³ + b`, including `secp256k1`):

1. **Multi-Signature Key Elimination & Orthogonal Nonce Invariants:**
   Exact elimination of the private key `d` across `m` ECDSA equations `sᵢ kᵢ = zᵢ + rᵢ d`
   via any weight vector orthogonal to `r`, plus closed-form key recovery under any affine
   nonce relation `k₂ = α k₁ + β`.
2. **Semaev Summation Polynomial `f₃` & Symmetric Collapse (`j = 0`):**
   Exact identity `f₃(x₁, x₂, x₃) = e₂² - 4 e₁ (e₃ + b)` in elementary symmetric polynomials,
   collinearity vanishing theorem, and quadratic-residue necessity on `y² = x³ + b`.
3. **Complex Multiplication / GLV Cube-Root Endomorphism & Eisenstein Norm Lifting:**
   Curve invariance and horizontal-collinearity proof (`f₃(x, βx, β²x) = 0`) of the `j = 0`
   endomorphism `φ(x, y) = (βx, y)`, plus the exact 2D Eisenstein quadratic-norm identity
   for GLV-decomposed ECDSA equations.
4. **Division Polynomials & Elliptic Divisibility Sequence (Somos-4) Ratio Invariant:**
   Exact doubling formula `x(2P) = x - ψ₁ ψ₃ / ψ₂²` on `y² = x³ + b` and the normalized
   Somos-4 recurrence linking consecutive ECDSA-observable ratios `ρ_m = W_{m-1} W_{m+1} / W_m²`.
-/

namespace QEDCore.Algebra.EllipticCurveECDSA

open Finset

/-! ## 1. ECDSA Linear Structure, Key Elimination & Affine Nonce Recovery -/

/-- **Dual-Signature ECDSA Key Elimination:**
    Given two ECDSA signing equations `s₁ k₁ = z₁ + r₁ d` and `s₂ k₂ = z₂ + r₂ d` over any
    commutative ring `R`, the private key `d` cancels identically in the bilinear invariant
    `r₂ s₁ k₁ - r₁ s₂ k₂ = r₂ z₁ - r₁ z₂`. -/
theorem ecdsa_dual_key_elimination {R : Type*} [CommRing R]
    {d k₁ k₂ r₁ r₂ s₁ s₂ z₁ z₂ : R}
    (h₁ : s₁ * k₁ = z₁ + r₁ * d) (h₂ : s₂ * k₂ = z₂ + r₂ * d) :
    r₂ * s₁ * k₁ - r₁ * s₂ * k₂ = r₂ * z₁ - r₁ * z₂ := by
  linear_combination r₂ * h₁ - r₁ * h₂

/-- **Multi-Signature Orthogonal Key Cancellation (Dual-Lattice / Bias Detection Invariant):**
    For any finite family of ECDSA equations `sᵢ kᵢ = zᵢ + rᵢ d` (`i ∈ Fin m`) and any weight
    vector `c` orthogonal to `r` (`∑ i, c i * r i = 0`), the private key `d` cancels
    identically, isolating a pure linear constraint on the nonces `kᵢ`. -/
theorem ecdsa_orthogonal_nonce_relation {R : Type*} [CommRing R] {m : ℕ}
    (d : R) (k r s z c : Fin m → R)
    (hsig : ∀ i, s i * k i = z i + r i * d)
    (horth : ∑ i : Fin m, c i * r i = 0) :
    ∑ i : Fin m, c i * (s i * k i) = ∑ i : Fin m, c i * z i := by
  have h1 : ∑ i : Fin m, c i * (s i * k i) = ∑ i : Fin m, c i * (z i + r i * d) := by
    refine Finset.sum_congr rfl ?_
    intro i _
    rw [hsig i]
  rw [h1]
  have h2 : ∑ i : Fin m, c i * (z i + r i * d) =
      (∑ i : Fin m, c i * z i) + (∑ i : Fin m, c i * r i) * d := by
    rw [Finset.sum_mul, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl ?_
    intro i _
    ring
  rw [h2, horth, zero_mul, add_zero]

/-- **Generalized Affine Nonce-Relation Key Recovery (Algebraic Form):**
    If two ECDSA signatures satisfy `s₁ k₁ = z₁ + r₁ d`, `s₂ k₂ = z₂ + r₂ d`, and any affine
    nonce relation `k₂ = α k₁ + β` (covering nonce reuse `α=1, β=0`, counter increments, and
    LCG steps), then `d` satisfies `(α s₂ r₁ - s₁ r₂) d = s₁ z₂ - α s₂ z₁ - β s₁ s₂`. -/
theorem ecdsa_affine_nonce_linear_eq {R : Type*} [CommRing R]
    {d k₁ k₂ r₁ r₂ s₁ s₂ z₁ z₂ α β : R}
    (h₁ : s₁ * k₁ = z₁ + r₁ * d)
    (h₂ : s₂ * k₂ = z₂ + r₂ * d)
    (haff : k₂ = α * k₁ + β) :
    (α * s₂ * r₁ - s₁ * r₂) * d = s₁ * z₂ - α * s₂ * z₁ - β * s₁ * s₂ := by
  linear_combination -α * s₂ * h₁ + s₁ * h₂ - s₁ * s₂ * haff

/-- **Generalized Affine Nonce-Relation Key Recovery (Closed Form in a Field):**
    Over a field `K` (e.g. `ZMod n` for prime order `n`), when `α s₂ r₁ - s₁ r₂ ≠ 0`,
    the private key `d` is uniquely determined in closed form. -/
theorem ecdsa_affine_nonce_key_recovery {K : Type*} [Field K]
    {d k₁ k₂ r₁ r₂ s₁ s₂ z₁ z₂ α β : K}
    (h₁ : s₁ * k₁ = z₁ + r₁ * d)
    (h₂ : s₂ * k₂ = z₂ + r₂ * d)
    (haff : k₂ = α * k₁ + β)
    (hden : α * s₂ * r₁ - s₁ * r₂ ≠ 0) :
    d = (s₁ * z₂ - α * s₂ * z₁ - β * s₁ * s₂) / (α * s₂ * r₁ - s₁ * r₂) := by
  have hlin := ecdsa_affine_nonce_linear_eq h₁ h₂ haff
  exact eq_div_of_mul_eq hden (by rw [mul_comm]; exact hlin)

/-! ## 2. Semaev Summation Polynomial `f₃` & Symmetric Collapse on `y² = x³ + b` -/

/-- Semaev's 3-variable summation polynomial `f₃` specialized to `j = 0` curves `y² = x³ + b`. -/
def semaevF3_j0 {R : Type*} [CommRing R] (b x₁ x₂ x₃ : R) : R :=
  (x₁ - x₂) ^ 2 * x₃ ^ 2
    - 2 * ((x₁ + x₂) * x₁ * x₂ + 2 * b) * x₃
    + (x₁ * x₂) ^ 2
    - 4 * b * (x₁ + x₂)

/-- **Symmetric Collapse of Semaev `f₃` on `j = 0` Curves (`y² = x³ + b`):**
    In elementary symmetric polynomials `e₁ = x₁ + x₂ + x₃`, `e₂ = x₁x₂ + x₂x₃ + x₃x₁`,
    `e₃ = x₁x₂x₃`, Semaev's `f₃` collapses identically to `e₂² - 4 e₁ (e₃ + b)`. -/
theorem semaev_f3_eq_symmetric_j0 {R : Type*} [CommRing R] (b x₁ x₂ x₃ : R) :
    semaevF3_j0 b x₁ x₂ x₃ =
      (x₁ * x₂ + x₂ * x₃ + x₃ * x₁) ^ 2
        - 4 * (x₁ + x₂ + x₃) * (x₁ * x₂ * x₃ + b) := by
  unfold semaevF3_j0
  ring

/-- **Collinearity Vanishing & Quadratic-Residue Necessity on `y² = x³ + b`:**
    Whenever `(x₁, x₂, x₃)` are the three abscissae of the intersection of a line `y = m x + c`
    with `y² = x³ + b` (so `e₁ = m²`, `e₂ = -2mc`, `e₃ = c² - b`), Semaev's `f₃` vanishes
    identically and `4 e₁ (e₃ + b) = e₂²` is a perfect square. -/
theorem semaev_f3_collinear_vanishes_j0 {R : Type*} [CommRing R]
    {b m c x₁ x₂ x₃ : R}
    (he₁ : x₁ + x₂ + x₃ = m ^ 2)
    (he₂ : x₁ * x₂ + x₂ * x₃ + x₃ * x₁ = -2 * m * c)
    (he₃ : x₁ * x₂ * x₃ = c ^ 2 - b) :
    semaevF3_j0 b x₁ x₂ x₃ = 0 := by
  rw [semaev_f3_eq_symmetric_j0, he₁, he₂, he₃]
  ring

/-! ## 3. Complex Multiplication / GLV Endomorphism & 2D Eisenstein Lifting -/

/-- **Cube-Root Endomorphism Orbit & Horizontal Collinearity (`φ² + φ + 1 = 0`):**
    On `y² = x³ + b`, if `β² + β + 1 = 0` (so `β³ = 1`) and `(x, y)` lies on the curve, then:
    (1) `(β x, y)` also lies on `y² = x³ + b`, and
    (2) the three orbit abscissae `(x, β x, β² x)` satisfy `f₃(x, β x, β² x) = 0`
    (reflecting `P + φ(P) + φ²(P) = O` via the horizontal line `Y = y`). -/
theorem glv_cube_root_endomorphism_j0 {R : Type*} [CommRing R]
    {b β x y : R}
    (hβ : β ^ 2 + β + 1 = 0)
    (hcurve : y ^ 2 = x ^ 3 + b) :
    y ^ 2 = (β * x) ^ 3 + b ∧ semaevF3_j0 b x (β * x) (β ^ 2 * x) = 0 := by
  constructor
  · linear_combination hcurve - (β - 1) * x ^ 3 * hβ
  · rw [semaev_f3_eq_symmetric_j0]
    have h1 : x + β * x + β ^ 2 * x = 0 := by linear_combination x * hβ
    have h2 : x * (β * x) + (β * x) * (β ^ 2 * x) + (β ^ 2 * x) * x = 0 := by
      linear_combination x ^ 2 * β * hβ
    rw [h1, h2]
    ring

/-- **2D Eisenstein Norm Identity for GLV-Decomposed ECDSA:**
    When `λ² + λ + 1 = 0`, decomposing `d = d₁ + d₂ λ` and `k = k₁ + k₂ λ` lifts the ECDSA
    equation `s k = z + r d` to `A + B λ = 0` with `A = s k₁ - z - r d₁` and `B = s k₂ - r d₂`,
    implying the Eisenstein quadratic norm `A² - A B + B² = 0` in `R` (so `n = N(π)` divides
    `A² - A B + B²` in `ℤ`). -/
theorem ecdsa_glv_2d_eisenstein_norm {R : Type*} [CommRing R]
    {d₁ d₂ k₁ k₂ r s z lam : R}
    (hlam : lam ^ 2 + lam + 1 = 0)
    (hsig : s * (k₁ + k₂ * lam) = z + r * (d₁ + d₂ * lam)) :
    let A := s * k₁ - z - r * d₁
    let B := s * k₂ - r * d₂
    A ^ 2 - A * B + B ^ 2 = 0 := by
  intro A B
  have hAB : A + B * lam = 0 := by
    dsimp [A, B]
    linear_combination hsig
  linear_combination (A - B - B * lam) * hAB + B ^ 2 * hlam

/-! ## 4. Division Polynomials & Somos-4 Elliptic Divisibility Sequence Invariant -/

/-- **Exact Division-Polynomial Doubling Formula on `y² = x³ + b`:**
    With `ψ₁ = 1`, `ψ₂ = 2y`, `ψ₃ = 3x⁴ + 12bx`, the elliptic doubling coordinate
    `x(2P) = (3x² / 2y)² - 2x` equals `x - ψ₁ ψ₃ / ψ₂²` identically. -/
theorem division_poly_x_double_j0 {K : Type*} [Field K]
    {b x y : K} (hcurve : y ^ 2 = x ^ 3 + b) (hy : (2 : K) * y ≠ 0) :
    (3 * x ^ 2 / (2 * y)) ^ 2 - 2 * x =
      x - (1 * (3 * x ^ 4 + 12 * b * x)) / (2 * y) ^ 2 := by
  have h2 : (2 : K) ≠ 0 := left_ne_zero_of_mul hy
  have hy0 : y ≠ 0 := right_ne_zero_of_mul hy
  field_simp [h2, hy0]
  linear_combination -12 * x * hcurve

/-- **Normalized Somos-4 Elliptic Divisibility Sequence Ratio Invariant:**
    For any sequence `W` satisfying the Somos-4 recurrence
    `W_{m+2} W_{m-2} = W_{m+1} W_{m-1} W₂² - W₃ W₁ W_m²`, dividing by `W_m²` expresses
    `W_{m+2} W_{m-2} / W_m²` directly as an affine function of the ECDSA-observable ratio
    `ρ_m = W_{m-1} W_{m+1} / W_m² = x_G - x(mG)`. -/
theorem somos4_ratio_invariant {K : Type*} [Field K]
    {W₁ W₂ W₃ Wm Wm1_neg Wm1_pos Wm2_neg Wm2_pos : K}
    (hsomos : Wm2_pos * Wm2_neg = Wm1_pos * Wm1_neg * W₂ ^ 2 - W₃ * W₁ * Wm ^ 2)
    (hWm : Wm ≠ 0) :
    (Wm2_pos * Wm2_neg) / Wm ^ 2 = W₂ ^ 2 * ((Wm1_neg * Wm1_pos) / Wm ^ 2) - W₃ * W₁ := by
  field_simp [hWm]
  linear_combination hsomos

end QEDCore.Algebra.EllipticCurveECDSA
