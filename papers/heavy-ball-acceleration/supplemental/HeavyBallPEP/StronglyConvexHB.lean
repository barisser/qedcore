import HeavyBallPEP.StronglyConvexGluing
import Mathlib.Topology.Order.IntermediateValue

/-!
# Pure-Kernel All-$\kappa$ Deterministic Heavy-Ball Acceleration on Smooth Strongly Convex Functions
(`HeavyBallPEP.StronglyConvexHB`)

Formalizes **Theorem 3** and the **All-$\kappa > 1$, All-$k \in \mathbb{N}$ Strict Dominance Corollary**
over arbitrary real inner product spaces `(E, ⟪·, ·⟫_ℝ)` with **`0 sorry`, `0 native_decide`**:

1. **All-$\kappa$ Quintic Base Block Existence (`exists_b2_root_gt_sil2`):**
   Using the exact Weierstrass rationalization `1 - q = (1 - u²) / (2u)` (`u ∈ (√2 - 1, 1)`) and
   elementary shifted-Bernstein sum-of-squares bounds, proves `P_{B_2}(q, t_{Sil2}(q)) < 0 < (1 - q)^5 = P_{B_2}(q, 1)`
   for **every** `q ∈ (0, 1)`, yielding a root `t*(q) ∈ (scPsiAsym q (scPsiSym q), 1)` via
   `intermediate_value_Ioo` (zero Sturm sequences needed!).
2. **All-$\kappa$ Parameter & Dual Positivity (`b2_params_and_duals_pos`):**
   Using `P_{B_2}(q, t) = (A(q, t) + 2 q² (1 - t)) N_{20}(q, t) + 4 q⁴ t (1 - t)²`,
   `N_{20}(q, t) + N_{21}(q, t) = -q(t - q)(t + q - 2qt)`, and the 4-term positive Bernstein
   decomposition on `[t_lb, 1]`, proves `0 < b2Step q t*`, `0 < b2Beta q t* < 1`, and strict
   positivity of all 6 dual interpolation multipliers for **every** `q ∈ (0, 1)`.
3. **Theorem 3 (`hb_b2_sc_univ_composable`):**
   Exact 6-weight zero-remainder Hilbert-space certification that 2-step symmetric deterministic
   Heavy-Ball (`γ₀ = γ₁ = b2Step q t*`, `β₁ = b2Beta q t* ∈ (0, 1)`) is `SCUnivComposable` at
   rate `t*(q) > scPsiAsym q (scPsiSym q)` for **every** `q ∈ (0, 1)` and **every** `(f, g) ∈ F_{q, 1}(E)`.
4. **All-$\kappa > 1$, All-$k \in \mathbb{N}$ Strict Dominance Over Strongly-Convex Silver GD
   (`hb_b2_all_kappa_all_k_dominates_silver`):**
   Combining Theorem 3 with Theorem 1 (`sc_univ_iterated`) and Theorem 2a (`sc_univ_closing`) proves
   that the $k$-fold recursive Heavy-Ball schedule achieves a strictly smaller worst-case squared-distance
   contraction factor than Strongly-Convex Silver GD at the same budget for **every** `κ = 1/q > 1`
   and **every** `k ∈ ℕ`, breaking Hernanz's (Nov 2026) `Ω(κ log(1/ε))` constant-Heavy-Ball barrier
   down to `O(κ^{log_ρ 2} log(1/ε))` (`ρ = 1 + √2`).
-/

namespace HeavyBallPEP.StronglyConvexHB

open Real HeavyBallPEP.StronglyConvexGluing
open scoped RealInnerProductSpace

/-- The quintic algebraic curve `P_{B_2}(q, t) = 0` defining the exact 2-step Heavy-Ball base block. -/
def P_B2 (q t : ℝ) : ℝ :=
  t ^ 5 - 5 * q * t ^ 4 + 2 * q ^ 2 * t ^ 3 + 8 * q ^ 2 * t ^ 4 + 6 * q ^ 3 * t ^ 2 -
  12 * q ^ 3 * t ^ 3 - 4 * q ^ 3 * t ^ 4 + q ^ 4 * t - 8 * q ^ 4 * t ^ 2 + 12 * q ^ 4 * t ^ 3 -
  q ^ 5 + 4 * q ^ 5 * t - 4 * q ^ 5 * t ^ 2

/-- Quadratic factor `A(q, t) = t² - 2q(1 - q)t - q²` (strictly positive iff `t > scPsiSym q`). -/
def b2A (q t : ℝ) : ℝ := t ^ 2 - 2 * q * (1 - q) * t - q ^ 2

/-- Cubic numerator `N_{20}(q, t)` (strictly negative at `t*(q)`, ensuring `β₁* > 0` and `λ_{20} > 0`). -/
def b2N20 (q t : ℝ) : ℝ :=
  t ^ 3 - 3 * q * t ^ 2 + 8 * q ^ 2 * t ^ 2 - 4 * q ^ 3 * t ^ 2 - 5 * q ^ 2 * t + 4 * q ^ 3 * t - q ^ 3

/-- Cubic numerator `N_{21}(q, t)` (strictly negative at `t*(q)`, ensuring `λ_{21} > 0`). -/
def b2N21 (q t : ℝ) : ℝ :=
  4 * q ^ 3 * t ^ 2 - 6 * q ^ 3 * t + 2 * q ^ 3 - 6 * q ^ 2 * t ^ 2 + 5 * q ^ 2 * t + 2 * q * t ^ 2 - t ^ 3

/-- Exact closed-form symmetric step size `γ₀ = γ₁ = g*(q, t)` for `B₂(q)`. -/
noncomputable def b2Step (q t : ℝ) : ℝ :=
  b2A q t / (q * (1 - q) * (t + q - 2 * q * t))

/-- Exact closed-form momentum parameter `β₁*(q, t) ∈ (0, 1)` for `B₂(q)`. -/
noncomputable def b2Beta (q t : ℝ) : ℝ :=
  (1 - t) * (-b2N20 q t) / ((1 - q) * (t + q - 2 * q * t) * b2A q t)

/-- 2-step symmetric deterministic Heavy-Ball operator `B₂(q, t)` on `E`. -/
noncomputable def hbB2Op {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]
    (g : E → E) (q t : ℝ) (x₀ : E) : E :=
  let γ := b2Step q t
  let β := b2Beta q t
  let x₁ := x₀ - γ • g x₀
  x₁ + β • (x₁ - x₀) - γ • g x₁

/-- Exact endpoint value `P_{B_2}(q, 1) = (1 - q)^5 > 0`. -/
theorem P_B2_at_one (q : ℝ) : P_B2 q 1 = (1 - q) ^ 5 := by
  unfold P_B2; ring

/-- Exact algebraic identity linking `P_{B_2}(q, t)` and `N_{20}(q, t)`. -/
theorem P_B2_eq_A_N20 (q t : ℝ) :
    P_B2 q t = (b2A q t + 2 * q ^ 2 * (1 - t)) * b2N20 q t + 4 * q ^ 4 * t * (1 - t) ^ 2 := by
  unfold P_B2 b2A b2N20; ring

/-- Exact algebraic sum identity `N_{20}(q, t) + N_{21}(q, t) = -q (t - q) (t + q - 2 q t)`. -/
theorem b2N20_add_b2N21 (q t : ℝ) :
    b2N20 q t + b2N21 q t = -q * (t - q) * (t + q - 2 * q * t) := by
  unfold b2N20 b2N21; ring

/-- **Weierstrass Rationalization Lemma:** For every `q ∈ (0, 1)`, `u = √(2 - 2q + q²) - (1 - q)`
    satisfies `2/5 < u < 1`, `u² + 2u - 1 > 0`, `q = (u² + 2u - 1) / (2u)`, and
    `scPsiSym q = (u² + 2u - 1) / (2u²)`. -/
theorem weierstrass_param {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    let u := Real.sqrt (2 - 2 * q + q ^ 2) - (1 - q)
    (2 / 5 : ℝ) < u ∧ u < 1 ∧ 0 < u ^ 2 + 2 * u - 1 ∧
      q = (u ^ 2 + 2 * u - 1) / (2 * u) ∧
      scPsiSym q = (u ^ 2 + 2 * u - 1) / (2 * u ^ 2) := by
  intro u
  set r := Real.sqrt (2 - 2 * q + q ^ 2)
  have hr_sq : r ^ 2 = 2 - 2 * q + q ^ 2 := Real.sq_sqrt (by nlinarith)
  have hr_pos : 0 < r := Real.sqrt_pos.mpr (by nlinarith)
  have hr_gt : 1 - q < r := by
    have : (1 - q) ^ 2 < 2 - 2 * q + q ^ 2 := by nlinarith
    nlinarith [hr_sq]
  have hr_lt : r < 2 - q := by
    have : 2 - 2 * q + q ^ 2 < (2 - q) ^ 2 := by nlinarith
    nlinarith [hr_sq]
  have hu0 : 0 < u := by dsimp only [u]; linarith
  have hu1 : u < 1 := by dsimp only [u]; linarith
  have h1mq_eq : 1 - q = (1 - u ^ 2) / (2 * u) := by
    field_simp
    dsimp only [u]
    rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl]
    linear_combination hr_sq
  have hq_eq : q = (u ^ 2 + 2 * u - 1) / (2 * u) := by
    have : q = 1 - (1 - q) := by ring
    rw [this, h1mq_eq]; field_simp; ring
  have hpoly_pos : 0 < u ^ 2 + 2 * u - 1 := by
    have : 0 < (u ^ 2 + 2 * u - 1) / (2 * u) := hq_eq ▸ hq0
    rw [div_pos_iff_of_pos_right (by linarith)] at this
    exact this
  have hu_gt : (2 / 5 : ℝ) < u := by nlinarith
  have hr_eq : r = (1 + u ^ 2) / (2 * u) := by
    have : r = u + (1 - q) := by dsimp only [u]; ring
    rw [this, h1mq_eq]; field_simp; ring
  have ht1_eq : scPsiSym q = (u ^ 2 + 2 * u - 1) / (2 * u ^ 2) := by
    unfold scPsiSym
    rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl, h1mq_eq, hr_eq, hq_eq]
    field_simp; ring
  exact ⟨hu_gt, hu1, hpoly_pos, hq_eq, ht1_eq⟩

private lemma sil2_weierstrass_identities (q t₁ u : ℝ) (hu0 : 0 < u)
    (hq_eq : q = (u ^ 2 + 2 * u - 1) / (2 * u))
    (ht1_eq : t₁ = (u ^ 2 + 2 * u - 1) / (2 * u ^ 2)) :
    let b := q + t₁ - 2 * q * t₁
    let c₁ := -4 * q ^ 3 * (16 * q ^ 6 * t₁ - 8 * q ^ 6 - 40 * q ^ 5 * t₁ + 12 * q ^ 5 +
      48 * q ^ 4 * t₁ - 10 * q ^ 4 - 38 * q ^ 3 * t₁ + 8 * q ^ 3 + 16 * q ^ 2 * t₁ - 2 * q ^ 2 -
      4 * q * t₁ - q + t₁)
    let c₀ := 4 * q ^ 5 * (8 * q ^ 4 * t₁ - 4 * q ^ 4 - 16 * q ^ 3 * t₁ + 4 * q ^ 3 +
      14 * q ^ 2 * t₁ - 2 * q ^ 2 - 9 * q * t₁ + 2 * q + 2 * t₁ - 1)
    c₁ * b + 2 * c₀ =
      -(u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 * (2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1) *
        (u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1) / (32 * u ^ 14) ∧
    c₀ ^ 2 + c₁ * c₀ * b - c₁ ^ 2 * q * t₁ =
      (u - 1) ^ 6 * (u + 1) ^ 2 * (u ^ 2 + 2 * u - 1) ^ 10 / (1024 * u ^ 16) := by
  intro b c₁ c₀
  have hb_u : b = -(u - 1) * (u ^ 2 + 2 * u - 1) / (2 * u ^ 3) := by
    dsimp only [b]; rw [ht1_eq, hq_eq]; field_simp; ring
  have hc1_u : c₁ = (u + 1) * (2 * u - 1) * (u ^ 2 + 2 * u - 1) ^ 4 *
      (u ^ 3 + 3 * u ^ 2 - 3 * u + 1) * (3 * u ^ 3 + u ^ 2 - 3 * u + 1) / (16 * u ^ 11) := by
    dsimp only [c₁]; rw [ht1_eq, hq_eq]; field_simp; ring
  have hc0_u : c₀ = -(u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 *
      (u ^ 6 + 12 * u ^ 5 - 4 * u ^ 4 - 17 * u ^ 3 + 18 * u ^ 2 - 7 * u + 1) / (32 * u ^ 11) := by
    dsimp only [c₀]; rw [ht1_eq, hq_eq]; field_simp; ring
  refine ⟨?_, ?_⟩
  · rw [hc1_u, hb_u, hc0_u]; field_simp; ring
  · rw [hc0_u, hc1_u, hb_u, ht1_eq, hq_eq]; field_simp; ring

private lemma P_B2_red_at_sil2 (q t₁ t₂ : ℝ)
    (hE1 : t₁ ^ 2 - 2 * q * (1 - q) * t₁ - q ^ 2 = 0)
    (hE2 : t₂ ^ 2 - (q + t₁ - 2 * q * t₁) * t₂ - q * t₁ = 0) :
    P_B2 q t₂ =
      (-4 * q ^ 3 * (16 * q ^ 6 * t₁ - 8 * q ^ 6 - 40 * q ^ 5 * t₁ + 12 * q ^ 5 +
        48 * q ^ 4 * t₁ - 10 * q ^ 4 - 38 * q ^ 3 * t₁ + 8 * q ^ 3 + 16 * q ^ 2 * t₁ - 2 * q ^ 2 -
        4 * q * t₁ - q + t₁)) * t₂ +
      4 * q ^ 5 * (8 * q ^ 4 * t₁ - 4 * q ^ 4 - 16 * q ^ 3 * t₁ + 4 * q ^ 3 +
        14 * q ^ 2 * t₁ - 2 * q ^ 2 - 9 * q * t₁ + 2 * q + 2 * t₁ - 1) := by
  have hdiff : P_B2 q t₂ -
      ((-4 * q ^ 3 * (16 * q ^ 6 * t₁ - 8 * q ^ 6 - 40 * q ^ 5 * t₁ + 12 * q ^ 5 +
        48 * q ^ 4 * t₁ - 10 * q ^ 4 - 38 * q ^ 3 * t₁ + 8 * q ^ 3 + 16 * q ^ 2 * t₁ - 2 * q ^ 2 -
        4 * q * t₁ - q + t₁)) * t₂ +
      4 * q ^ 5 * (8 * q ^ 4 * t₁ - 4 * q ^ 4 - 16 * q ^ 3 * t₁ + 4 * q ^ 3 +
        14 * q ^ 2 * t₁ - 2 * q ^ 2 - 9 * q * t₁ + 2 * q + 2 * t₁ - 1)) =
      (-16 * q ^ 5 * t₁ ^ 2 - 8 * q ^ 5 * t₁ + 4 * q ^ 5 + 48 * q ^ 4 * t₁ ^ 2 +
        8 * q ^ 4 * t₁ * t₂ - 8 * q ^ 4 * t₁ + 8 * q ^ 4 * t₂ - 12 * q ^ 4 -
        8 * q ^ 3 * t₁ ^ 3 - 44 * q ^ 3 * t₁ ^ 2 - 20 * q ^ 3 * t₁ * t₂ + 22 * q ^ 3 * t₁ -
        4 * q ^ 3 * t₂ ^ 2 - 4 * q ^ 3 * t₂ + 4 * q ^ 3 + 12 * q ^ 2 * t₁ ^ 3 +
        4 * q ^ 2 * t₁ ^ 2 * t₂ + 12 * q ^ 2 * t₁ ^ 2 + 14 * q ^ 2 * t₁ * t₂ - 8 * q ^ 2 * t₁ +
        8 * q ^ 2 * t₂ ^ 2 - 2 * q ^ 2 * t₂ - 6 * q * t₁ ^ 3 - 4 * q * t₁ ^ 2 * t₂ -
        2 * q * t₁ * t₂ ^ 2 - 2 * q * t₁ * t₂ - 4 * q * t₂ ^ 2 +
        t₁ ^ 3 + t₁ ^ 2 * t₂ + t₁ * t₂ ^ 2 + t₂ ^ 3) * (t₂ ^ 2 - (q + t₁ - 2 * q * t₁) * t₂ - q * t₁) +
      (32 * q ^ 7 * t₂ - 16 * q ^ 7 - 48 * q ^ 6 * t₂ + 16 * q ^ 6 - 16 * q ^ 5 * t₁ * t₂ +
        8 * q ^ 5 * t₁ + 40 * q ^ 5 * t₂ - 8 * q ^ 5 + 16 * q ^ 4 * t₁ ^ 2 * t₂ -
        8 * q ^ 4 * t₁ ^ 2 + 16 * q ^ 4 * t₁ * t₂ - 8 * q ^ 4 * t₁ - 36 * q ^ 4 * t₂ +
        8 * q ^ 4 - 32 * q ^ 3 * t₁ ^ 2 * t₂ + 12 * q ^ 3 * t₁ ^ 2 + 12 * q ^ 3 * t₁ * t₂ -
        2 * q ^ 3 * t₁ + 16 * q ^ 3 * t₂ - 3 * q ^ 3 + 24 * q ^ 2 * t₁ ^ 2 * t₂ -
        6 * q ^ 2 * t₁ ^ 2 - 16 * q ^ 2 * t₁ * t₂ + 2 * q ^ 2 * t₁ - q ^ 2 * t₂ -
        8 * q * t₁ ^ 2 * t₂ + q * t₁ ^ 2 + 4 * q * t₁ * t₂ + t₁ ^ 2 * t₂) *
        (t₁ ^ 2 - 2 * q * (1 - q) * t₁ - q ^ 2) := by
    unfold P_B2; ring
  rw [hE2, hE1] at hdiff
  linarith

/-- **Strict Negativity at 2-Step Silver GD (`P_B2 q (scPsiAsym q (scPsiSym q)) < 0`):**
    Proved purely algebraically for **every** `q ∈ (0, 1)` via Weierstrass rationalization and
    shifted-Bernstein sum-of-squares positivity! -/
theorem P_B2_at_sil2_neg {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    P_B2 q (scPsiAsym q (scPsiSym q)) < 0 := by
  set t₁ := scPsiSym q
  set t₂ := scPsiAsym q t₁
  set b := q + t₁ - 2 * q * t₁
  have ht₁_bounds : q < t₁ ∧ t₁ < 1 := by
    obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hgt hlt
    exact ⟨hgt, hlt⟩
  have ht₁0 : 0 < t₁ := lt_trans hq0 ht₁_bounds.1
  have hE1 : t₁ ^ 2 - 2 * q * (1 - q) * t₁ - q ^ 2 = 0 := by
    have h := scPsiAsym_sq q q hq0 hq0
    rw [scPsiAsym_self hq0] at h; linarith
  have hE2 : t₂ ^ 2 - b * t₂ - q * t₁ = 0 := scPsiAsym_sq q t₁ hq0 ht₁0
  set c₁ := -4 * q ^ 3 * (16 * q ^ 6 * t₁ - 8 * q ^ 6 - 40 * q ^ 5 * t₁ + 12 * q ^ 5 +
    48 * q ^ 4 * t₁ - 10 * q ^ 4 - 38 * q ^ 3 * t₁ + 8 * q ^ 3 + 16 * q ^ 2 * t₁ - 2 * q ^ 2 -
    4 * q * t₁ - q + t₁)
  set c₀ := 4 * q ^ 5 * (8 * q ^ 4 * t₁ - 4 * q ^ 4 - 16 * q ^ 3 * t₁ + 4 * q ^ 3 +
    14 * q ^ 2 * t₁ - 2 * q ^ 2 - 9 * q * t₁ + 2 * q + 2 * t₁ - 1)
  have hred : P_B2 q t₂ = c₁ * t₂ + c₀ := P_B2_red_at_sil2 q t₁ t₂ hE1 hE2
  obtain ⟨hu_gt, hu1, hpoly_pos, hq_eq, ht1_eq⟩ := weierstrass_param hq0 hq1
  set u := Real.sqrt (2 - 2 * q + q ^ 2) - (1 - q)
  have hu0 : 0 < u := by linarith
  obtain ⟨hlin_eq, hnorm_eq⟩ := sil2_weierstrass_identities q t₁ u hu0 hq_eq ht1_eq
  set w := (u - 2 / 5) / (1 - u)
  have hw0 : 0 < w := div_pos (by linarith) (by linarith)
  have hu_w : u = (2 / 5 + w) / (1 + w) := by
    dsimp only [w]; have h1mu : (1 - u : ℝ) ≠ 0 := by linarith
    have hden : 1 + (u - 2 / 5) / (1 - u) ≠ 0 := by
      have : 0 < 1 + (u - 2 / 5) / (1 - u) := by
        have : 0 < (u - 2 / 5) / (1 - u) := div_pos (by linarith) (by linarith)
        linarith
      exact ne_of_gt this
    field_simp; ring
  have hf1_pos : 0 < 2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1 := by
    rw [hu_w]
    have hid : 2 * ((2 / 5 + w) / (1 + w)) ^ 3 + 2 * ((2 / 5 + w) / (1 + w)) ^ 2 -
        3 * ((2 / 5 + w) / (1 + w)) + 1 =
        (2 * w ^ 3 + (9 / 5) * w ^ 2 + (12 / 25) * w + 31 / 125) / (1 + w) ^ 3 := by
      field_simp; ring
    rw [hid]; positivity
  have hf2_pos : 0 < u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1 := by
    rw [hu_w]
    have hid : ((2 / 5 + w) / (1 + w)) ^ 6 + 14 * ((2 / 5 + w) / (1 + w)) ^ 5 -
        11 * ((2 / 5 + w) / (1 + w)) ^ 4 - 8 * ((2 / 5 + w) / (1 + w)) ^ 3 +
        13 * ((2 / 5 + w) / (1 + w)) ^ 2 - 6 * ((2 / 5 + w) / (1 + w)) + 1 =
        (4 * w ^ 6 + (36 / 5) * w ^ 5 + (102 / 25) * w ^ 4 + (124 / 125) * w ^ 3 +
          (54 / 625) * (w - 2 / 9) ^ 2 + 1387 / 46875) / (1 + w) ^ 6 := by
      field_simp; ring
    rw [hid]; positivity
  have hlin_neg : c₁ * b + 2 * c₀ < 0 := by
    rw [hlin_eq]
    have hnum_pos : 0 < (u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 * (2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1) *
        (u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1) := by positivity
    have hden_pos : 0 < 32 * u ^ 14 := by positivity
    have hpos : 0 < (u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 * (2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1) *
        (u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1) / (32 * u ^ 14) :=
      div_pos hnum_pos hden_pos
    have hneg_rw :
        -(u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 * (2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1) *
          (u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1) / (32 * u ^ 14) =
        -((u + 1) * (u ^ 2 + 2 * u - 1) ^ 5 * (2 * u ^ 3 + 2 * u ^ 2 - 3 * u + 1) *
          (u ^ 6 + 14 * u ^ 5 - 11 * u ^ 4 - 8 * u ^ 3 + 13 * u ^ 2 - 6 * u + 1) / (32 * u ^ 14)) := by
      ring
    rw [hneg_rw]; linarith
  have hnorm_pos : 0 < c₀ ^ 2 + c₁ * c₀ * b - c₁ ^ 2 * q * t₁ := by
    rw [hnorm_eq]
    have h1 : 0 < (u - 1) ^ 6 := by
      have : (u - 1) ^ 6 = ((1 - u) ^ 3) ^ 2 := by ring
      rw [this]; positivity
    positivity
  rw [hred]
  have hstep : ∀ (a₀ a₁ bv qv t₁v t₂v : ℝ),
      a₁ * bv + 2 * a₀ < 0 →
      0 < a₀ ^ 2 + a₁ * a₀ * bv - a₁ ^ 2 * qv * t₁v →
      0 < qv → 0 < t₁v →
      t₂v = (bv + Real.sqrt (bv ^ 2 + 4 * qv * t₁v)) / 2 →
      a₁ * t₂v + a₀ < 0 := by
    intro a₀ a₁ bv qv t₁v t₂v h1 h2 hqv ht₁v ht₂v
    have hdisc : 0 ≤ bv ^ 2 + 4 * qv * t₁v := by positivity
    have hsq : (Real.sqrt (bv ^ 2 + 4 * qv * t₁v)) ^ 2 = bv ^ 2 + 4 * qv * t₁v := Real.sq_sqrt hdisc
    have hlt_sq : (a₁ * Real.sqrt (bv ^ 2 + 4 * qv * t₁v)) ^ 2 < (-(a₁ * bv + 2 * a₀)) ^ 2 := by
      have : (-(a₁ * bv + 2 * a₀)) ^ 2 - (a₁ * Real.sqrt (bv ^ 2 + 4 * qv * t₁v)) ^ 2 =
          4 * (a₀ ^ 2 + a₁ * a₀ * bv - a₁ ^ 2 * qv * t₁v) := by
        linear_combination -(a₁ ^ 2) * hsq
      linarith
    have hy : 0 < -(a₁ * bv + 2 * a₀) := by linarith
    have hlt : a₁ * Real.sqrt (bv ^ 2 + 4 * qv * t₁v) < -(a₁ * bv + 2 * a₀) := by
      by_contra h
      have hle : -(a₁ * bv + 2 * a₀) ≤ a₁ * Real.sqrt (bv ^ 2 + 4 * qv * t₁v) := not_lt.mp h
      have hsq_le : (-(a₁ * bv + 2 * a₀)) ^ 2 ≤ (a₁ * Real.sqrt (bv ^ 2 + 4 * qv * t₁v)) ^ 2 :=
        sq_le_sq' (by linarith) hle
      linarith
    rw [ht₂v]; linarith
  exact hstep c₀ c₁ b q t₁ t₂ hlin_neg hnorm_pos hq0 ht₁0 (by dsimp only [t₂, scPsiAsym, b])

/-- **All-$\kappa$ Quintic Root Existence Theorem:** For **every** `q ∈ (0, 1)`, there exists
    `t* ∈ (scPsiAsym q (scPsiSym q), 1)` satisfying `P_B2 q t* = 0`. -/
theorem exists_b2_root_gt_sil2 {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    ∃ t : ℝ, scPsiAsym q (scPsiSym q) < t ∧ t < 1 ∧ P_B2 q t = 0 := by
  set t₁ := scPsiSym q
  set t₂ := scPsiAsym q t₁
  have ht₁_bounds : q < t₁ ∧ t₁ < 1 := by
    obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hgt hlt
    exact ⟨hgt, hlt⟩
  have ht₂_lt1 : t₂ < 1 := (scPsiAsym_bounds hq0 hq1 (lt_trans hq0 ht₁_bounds.1) ht₁_bounds.2).2.2
  have hneg : P_B2 q t₂ < 0 := P_B2_at_sil2_neg hq0 hq1
  have hpos : 0 < P_B2 q 1 := by
    rw [P_B2_at_one]
    have : 0 < 1 - q := by linarith
    positivity
  have hcont : ContinuousOn (fun t => P_B2 q t) (Set.Icc t₂ 1) := by
    unfold P_B2; fun_prop
  have hmem : (0 : ℝ) ∈ Set.Ioo (P_B2 q t₂) (P_B2 q 1) := ⟨hneg, hpos⟩
  obtain ⟨t, ht_mem, ht_eq⟩ := intermediate_value_Ioo (le_of_lt ht₂_lt1) hcont hmem
  exact ⟨t, ht_mem.1, ht_mem.2, ht_eq⟩

private lemma b2_bernstein_G_pos (q t t_lb u : ℝ)
    (hu_gt : (2 / 5 : ℝ) < u) (hu1 : u < 1) (hpoly_pos : 0 < u ^ 2 + 2 * u - 1)
    (hq_eq : q = (u ^ 2 + 2 * u - 1) / (2 * u))
    (htlb_u : t_lb = (u ^ 2 + 1) * (u ^ 2 + 2 * u - 1) / (4 * u ^ 3))
    (htlb_lt_t : t_lb < t) (ht1 : t < 1) :
    0 < (1 - q) * (t + q - 2 * q * t) * b2A q t - 2 * q ^ 2 * t * (1 - t) ^ 2 := by
  have hu0 : 0 < u := by linarith
  set s := (t - t_lb) / (1 - t)
  have hs0 : 0 < s := div_pos (by linarith) (by linarith)
  have ht_s : t = (t_lb + s) / (1 + s) := by
    dsimp only [s]; have h1mt : (1 - t : ℝ) ≠ 0 := by linarith
    have h1ps : 1 + (t - t_lb) / (1 - t) ≠ 0 := by
      have : 0 < 1 + (t - t_lb) / (1 - t) := by
        have : 0 < (t - t_lb) / (1 - t) := div_pos (by linarith) (by linarith)
        linarith
      exact ne_of_gt this
    field_simp; ring
  set C0 := 4 * q ^ 4 * t_lb ^ 2 - 4 * q ^ 4 * t_lb + q ^ 4 - 10 * q ^ 3 * t_lb ^ 2 +
    7 * q ^ 3 * t_lb - q ^ 3 + 11 * q ^ 2 * t_lb ^ 2 - 5 * q ^ 2 * t_lb -
    3 * q * t_lb ^ 3 - q * t_lb ^ 2 + t_lb ^ 3
  set C1 := 4 * q ^ 4 * t_lb ^ 2 - q ^ 4 - 10 * q ^ 3 * t_lb ^ 2 - 6 * q ^ 3 * t_lb +
    4 * q ^ 3 + 11 * q ^ 2 * t_lb ^ 2 + 12 * q ^ 2 * t_lb - 5 * q ^ 2 -
    10 * q * t_lb ^ 2 - 2 * q * t_lb + 3 * t_lb ^ 2
  set C2 := (q - 1) ^ 2 * (4 * q ^ 2 * t_lb - q ^ 2 - 5 * q * t_lb - q + 3 * t_lb)
  set C3 := (q - 1) ^ 4
  have hbern_s : ((1 - q) * (t + q - 2 * q * t) * b2A q t - 2 * q ^ 2 * t * (1 - t) ^ 2) * (1 + s) ^ 3 =
      C0 + C1 * s + C2 * s ^ 2 + C3 * s ^ 3 := by
    unfold b2A; rw [ht_s]; dsimp only [C0, C1, C2, C3]; field_simp; ring
  have hC0_u : C0 = (u - 1) ^ 4 * (u + 1) ^ 2 * (u ^ 2 + 2 * u - 1) ^ 3 *
      (2 * u ^ 4 - 2 * u ^ 3 + 3 * u ^ 2 + 1) / (128 * u ^ 10) := by
    dsimp only [C0]; rw [htlb_u, hq_eq]; field_simp; ring
  have hC1_u : C1 = (u - 1) ^ 4 * (u + 1) ^ 2 * (u ^ 2 + 2 * u - 1) ^ 2 *
      (u ^ 6 + 5 * u ^ 5 - 2 * u ^ 4 + 6 * u ^ 3 + 2 * u ^ 2 - u + 1) / (64 * u ^ 10) := by
    dsimp only [C1]; rw [htlb_u, hq_eq]; field_simp; ring
  have hC2_u : C2 = (u - 1) ^ 4 * (u + 1) ^ 3 * (u + 2) * (u ^ 2 + 2 * u - 1) *
      (2 * u ^ 2 - u + 1) / (32 * u ^ 7) := by
    dsimp only [C2]; rw [htlb_u, hq_eq]; field_simp; ring
  have hC3_u : C3 = (u - 1) ^ 4 * (u + 1) ^ 4 / (16 * u ^ 4) := by
    dsimp only [C3]; rw [hq_eq]; field_simp; ring
  have hc0_p : 0 < 2 * u ^ 4 - 2 * u ^ 3 + 3 * u ^ 2 + 1 := by
    have : 2 * u ^ 4 - 2 * u ^ 3 + 3 * u ^ 2 + 1 = u ^ 2 * (2 * (u - 1 / 2) ^ 2 + 5 / 2) + 1 := by ring
    rw [this]; positivity
  have hc1_p : 0 < u ^ 6 + 5 * u ^ 5 - 2 * u ^ 4 + 6 * u ^ 3 + 2 * u ^ 2 - u + 1 := by
    have : u ^ 6 + 5 * u ^ 5 - 2 * u ^ 4 + 6 * u ^ 3 + 2 * u ^ 2 - u + 1 =
        u ^ 6 + u ^ 3 * (5 * (u - 1 / 5) ^ 2 + 29 / 5) + (2 * (u - 1 / 4) ^ 2 + 7 / 8) := by ring
    rw [this]; positivity
  have hc2_p : 0 < 2 * u ^ 2 - u + 1 := by
    have : 2 * u ^ 2 - u + 1 = 2 * (u - 1 / 4) ^ 2 + 7 / 8 := by ring
    rw [this]; positivity
  have hu1_4 : 0 < (u - 1) ^ 4 := by
    have : (u - 1) ^ 4 = ((1 - u) ^ 2) ^ 2 := by ring
    rw [this]; positivity
  have hC0_pos : 0 < C0 := by rw [hC0_u]; positivity
  have hC1_pos : 0 < C1 := by rw [hC1_u]; positivity
  have hC2_pos : 0 < C2 := by rw [hC2_u]; positivity
  have hC3_pos : 0 < C3 := by rw [hC3_u]; positivity
  have hrhs_pos : 0 < C0 + C1 * s + C2 * s ^ 2 + C3 * s ^ 3 := by positivity
  have h1ps3 : 0 < (1 + s) ^ 3 := by positivity
  exact pos_of_mul_pos_left (hbern_s.symm ▸ hrhs_pos) (le_of_lt h1ps3)

/-- **All-$\kappa$ Parameter & Dual Positivity Lemma (`b2_params_and_duals_pos`):**
    For *every* `q ∈ (0, 1)` and *every* root `t ∈ (scPsiAsym q (scPsiSym q), 1)` of `P_B2 q t = 0`,
    all parameters satisfy `0 < b2Step q t`, `0 < b2Beta q t < 1`, and all 6 dual multipliers are
    strictly positive. -/
theorem b2_params_and_duals_pos {q t : ℝ} (hq0 : 0 < q) (hq1 : q < 1)
    (ht_gt : scPsiAsym q (scPsiSym q) < t) (ht1 : t < 1) (hP : P_B2 q t = 0) :
    q < t ∧ 0 < b2A q t ∧ b2N20 q t < 0 ∧ b2N21 q t < 0 ∧
      0 < b2Step q t ∧ 0 < b2Beta q t ∧ b2Beta q t < 1 := by
  set t₁ := scPsiSym q
  have ht₁_bounds : q < t₁ ∧ t₁ < 1 := by
    obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hgt hlt
    exact ⟨hgt, hlt⟩
  have ht₁0 : 0 < t₁ := lt_trans hq0 ht₁_bounds.1
  have ht₂_gt : t₁ < scPsiAsym q t₁ :=
    (scPsiAsym_bounds hq0 hq1 ht₁0 ht₁_bounds.2).2.1
  have ht_gt_t1 : t₁ < t := lt_trans ht₂_gt ht_gt
  have hqt : q < t := lt_trans ht₁_bounds.1 ht_gt_t1
  have ht0 : 0 < t := lt_trans hq0 hqt
  have hD_pos : 0 < t + q - 2 * q * t := by nlinarith
  have hA_pos : 0 < b2A q t := by
    have hE1 : t₁ ^ 2 - 2 * q * (1 - q) * t₁ - q ^ 2 = 0 := by
      have h := scPsiAsym_sq q q hq0 hq0
      rw [scPsiAsym_self hq0] at h; linarith
    have hfac : b2A q t = (t - t₁) * (t + t₁ - 2 * q * (1 - q)) := by
      unfold b2A; linear_combination hE1
    rw [hfac]
    have ht1_gt2 : 2 * q * (1 - q) < t₁ := by nlinarith [hE1]
    have : 0 < t - t₁ := by linarith
    have : 0 < t + t₁ - 2 * q * (1 - q) := by linarith
    positivity
  have hN20_neg : b2N20 q t < 0 := by
    have hid := P_B2_eq_A_N20 q t
    rw [hP] at hid
    have hfac : 0 < b2A q t + 2 * q ^ 2 * (1 - t) := by
      have : 0 < 1 - t := by linarith
      positivity
    have h4 : 0 < 4 * q ^ 4 * t * (1 - t) ^ 2 := by
      have : 0 < 1 - t := by linarith
      positivity
    nlinarith [hid]
  have hN21_neg : b2N21 q t < 0 := by
    have hsum := b2N20_add_b2N21 q t
    have hid := P_B2_eq_A_N20 q t
    rw [hP] at hid
    have hfac : 0 < b2A q t + 2 * q ^ 2 * (1 - t) := by
      have : 0 < 1 - t := by linarith
      positivity
    have hkey : (t - q) * (t + q - 2 * q * t) - 2 * q * t * (1 - t) = b2A q t := by
      unfold b2A; ring
    have h1 : 2 * q * t * (1 - t) < (t - q) * (t + q - 2 * q * t) := by linarith
    have h2 : 4 * q ^ 4 * t * (1 - t) ^ 2 <
        (b2A q t + 2 * q ^ 2 * (1 - t)) * (q * (t - q) * (t + q - 2 * q * t)) := by
      have hterm1 : 0 < b2A q t * (q * (t - q) * (t + q - 2 * q * t)) := by
        have : 0 < t - q := by linarith
        positivity
      have hterm2 : 4 * q ^ 4 * t * (1 - t) ^ 2 <
          2 * q ^ 2 * (1 - t) * (q * (t - q) * (t + q - 2 * q * t)) := by
        have : 0 < 2 * q ^ 3 * (1 - t) := by
          have : 0 < 1 - t := by linarith
          positivity
        nlinarith [h1]
      linarith
    nlinarith [hid, hsum]
  have hstep_pos : 0 < b2Step q t := by
    unfold b2Step
    have : 0 < 1 - q := by linarith
    positivity
  have hbeta_pos : 0 < b2Beta q t := by
    unfold b2Beta
    have : 0 < 1 - q := by linarith
    have : 0 < 1 - t := by linarith
    have : 0 < -b2N20 q t := by linarith
    positivity
  -- Prove b2Beta q t < 1 via elementary t_lb = q + t₁ - q*t₁ < scPsiAsym q t₁ < t and 4-term Bernstein!
  have hbeta_lt1 : b2Beta q t < 1 := by
    set t_lb := q + t₁ - q * t₁
    have htlb_lt_t2 : t_lb < scPsiAsym q t₁ := by
      set t₂ := scPsiAsym q t₁
      have hE2 : t₂ ^ 2 - (q + t₁ - 2 * q * t₁) * t₂ - q * t₁ = 0 := scPsiAsym_sq q t₁ hq0 ht₁0
      have hval : t_lb ^ 2 - (q + t₁ - 2 * q * t₁) * t_lb - q * t₁ = q * t₁ * (t_lb - 1) := by
        dsimp only [t_lb]; ring
      have htlb_lt1 : t_lb < 1 := by dsimp only [t_lb]; nlinarith
      have hneg : t_lb ^ 2 - (q + t₁ - 2 * q * t₁) * t_lb - q * t₁ < 0 := by
        rw [hval]
        have : 0 < q * t₁ := mul_pos hq0 ht₁0
        nlinarith
      have hfac : (t₂ - t_lb) * (t₂ + t_lb - (q + t₁ - 2 * q * t₁)) > 0 := by linarith [hE2]
      have hsum_pos : 0 < t₂ + t_lb - (q + t₁ - 2 * q * t₁) := by
        have ht₂_pos : 0 < t₂ := lt_trans ht₁0 ht₂_gt
        dsimp only [t_lb]; nlinarith
      nlinarith
    have htlb_lt_t : t_lb < t := lt_trans htlb_lt_t2 ht_gt
    have hG_pos : 0 < (1 - q) * (t + q - 2 * q * t) * b2A q t - 2 * q ^ 2 * t * (1 - t) ^ 2 := by
      obtain ⟨hu_gt, hu1, hpoly_pos, hq_eq, ht1_eq⟩ := weierstrass_param hq0 hq1
      set u := Real.sqrt (2 - 2 * q + q ^ 2) - (1 - q)
      have hu0 : 0 < u := by linarith
      have htlb_u : t_lb = (u ^ 2 + 1) * (u ^ 2 + 2 * u - 1) / (4 * u ^ 3) := by
        dsimp only [t_lb]; rw [show t₁ = scPsiSym q from rfl, ht1_eq, hq_eq]; field_simp; ring
      exact b2_bernstein_G_pos q t t_lb u hu_gt hu1 hpoly_pos hq_eq htlb_u htlb_lt_t ht1
    -- Deduce b2Beta q t < 1 from P_B2 q t = 0 and hG_pos!
    unfold b2Beta
    have hden_pos : 0 < (1 - q) * (t + q - 2 * q * t) * b2A q t := by
      have : 0 < 1 - q := by linarith
      positivity
    rw [div_lt_one hden_pos]
    have hid := P_B2_eq_A_N20 q t
    rw [hP] at hid
    have hneg_eq : (b2A q t + 2 * q ^ 2 * (1 - t)) * (-b2N20 q t) = 4 * q ^ 4 * t * (1 - t) ^ 2 := by
      linarith
    have h2q2 : 2 * q ^ 2 * (1 - t) * (-b2N20 q t) < 4 * q ^ 4 * t * (1 - t) ^ 2 := by
      have : 0 < b2A q t * (-b2N20 q t) := mul_pos hA_pos (by linarith)
      linarith
    have hN20_bd : -b2N20 q t < 2 * q ^ 2 * t * (1 - t) := by
      have : 0 < 2 * q ^ 2 * (1 - t) := by
        have : 0 < 1 - t := by linarith
        positivity
      nlinarith
    have h1mt : 0 < 1 - t := by linarith
    nlinarith [mul_lt_mul_of_pos_left hN20_bd h1mt, hG_pos]
  exact ⟨hqt, hA_pos, hN20_neg, hN21_neg, hstep_pos, hbeta_pos, hbeta_lt1⟩

/-- **THEOREM 3a (Exact 6-Weight Zero-Remainder Hilbert-Space Identity for `B₂(q)`):**
    On the quintic curve `P_B2 q t = 0`, `scUnivFunctional f g q t x₀ x₂ z` decomposes **identically**
    with **zero remainder** into 6 strongly-convex interpolation defects `scDefect`. -/
theorem hb_b2_identity {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]
    (f : E → ℝ) (g : E → E) (q t : ℝ)
    (hq0 : q ≠ 0) (hq1 : q ≠ 1) (ht1 : t ≠ 1) (htq : t ≠ q)
    (hD0 : t + q - 2 * q * t ≠ 0) (hA0 : b2A q t ≠ 0) (hP : P_B2 q t = 0)
    (x₀ z : E) :
    let γ := b2Step q t
    let β := b2Beta q t
    let x₁ := x₀ - γ • g x₀
    let x₂ := x₁ + β • (x₁ - x₀) - γ • g x₁
    let D := t + q - 2 * q * t
    let l30 := 2 * q * t * (1 - t) / ((t - q) * D)
    let l31 := b2A q t / ((t - q) * D)
    let l20 := (-b2N20 q t) / (2 * q ^ 2 * (1 - t) * D)
    let l21 := (-b2N21 q t) / (2 * q ^ 2 * (1 - t) * D)
    let l01 := l20 + l30
    let l12 := l20 + l21 + 1
    scUnivFunctional f g q t x₀ x₂ z =
      l01 * scDefect f g q x₁ x₀ +
      l12 * scDefect f g q x₂ x₁ +
      l20 * scDefect f g q x₀ x₂ +
      l21 * scDefect f g q x₁ x₂ +
      l30 * scDefect f g q x₀ z +
      l31 * scDefect f g q x₁ z := by
  intro γ β x₁ x₂ D l30 l31 l20 l21 l01 l12
  unfold scUnivFunctional scDefect
  set u₀ : E := x₀ - z
  set g₀ : E := g x₀
  set g₁ : E := g x₁
  set g₂ : E := g x₂
  set gz : E := g z
  set h₀ : ℝ := γ * (1 + β)
  have hx₁z : x₁ - z = u₀ - γ • g₀ := by dsimp only [x₁, u₀, g₀, γ]; abel
  have hx₂z : x₂ - z = u₀ - h₀ • g₀ - γ • g₁ := by
    dsimp only [x₂, x₁, u₀, g₀, g₁, h₀, γ, β]
    rw [show x₀ - γ • g x₀ - x₀ = -(γ • g x₀) by abel, smul_neg, smul_smul]
    module
  have hx₀x₁ : x₀ - x₁ = γ • g₀ := by dsimp only [x₁, g₀, γ]; abel
  have hx₁x₀ : x₁ - x₀ = -(γ • g₀) := by dsimp only [x₁, g₀, γ]; abel
  have hx₁x₂ : x₁ - x₂ = (h₀ - γ) • g₀ + γ • g₁ := by
    dsimp only [x₂, x₁, g₀, g₁, h₀, γ, β]
    rw [show x₀ - γ • g x₀ - x₀ = -(γ • g x₀) by abel, smul_neg, smul_smul]
    module
  have hx₂x₁ : x₂ - x₁ = -((h₀ - γ) • g₀ + γ • g₁) := by
    rw [← hx₁x₂]; abel
  have hx₂x₀ : x₂ - x₀ = -(h₀ • g₀ + γ • g₁) := by
    dsimp only [x₂, x₁, g₀, g₁, h₀, γ, β]
    rw [show x₀ - γ • g x₀ - x₀ = -(γ • g x₀) by abel, smul_neg, smul_smul]
    module
  have hx₀x₂ : x₀ - x₂ = h₀ • g₀ + γ • g₁ := by
    rw [show x₀ - x₂ = -(x₂ - x₀) by abel, hx₂x₀, neg_neg]
  have hzx₀ : z - x₀ = -u₀ := by dsimp only [u₀]; abel
  have hzx₁ : z - x₁ = -(u₀ - γ • g₀) := by dsimp only [x₁, u₀, g₀, γ]; abel
  rw [hx₁z, hx₂z, hx₀x₁, hx₁x₀, hx₁x₂, hx₂x₁, hx₂x₀, hx₀x₂, hzx₀, hzx₁]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [real_inner_comm u₀ g₀, real_inner_comm u₀ g₁, real_inner_comm u₀ gz,
    real_inner_comm g₀ g₁, real_inner_comm g₀ g₂, real_inner_comm g₀ gz,
    real_inner_comm g₁ g₂, real_inner_comm g₁ gz]
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  have h1mt : (1 - t : ℝ) ≠ 0 := sub_ne_zero.mpr ht1.symm
  have htq' : (t - q : ℝ) ≠ 0 := sub_ne_zero.mpr htq
  have hD_ne : D ≠ 0 := hD0
  set al := q * (1 - t) / (2 * (1 - q) * (t - q))
  set ale := q / (2 * (t - q))
  set be := t / (2 * q * (1 - t))
  set invq := 1 / (2 * (1 - q))
  have hγ_eq : γ = b2A q t / (q * (1 - q) * D) := rfl
  have hβ_eq : β = (1 - t) * (-b2N20 q t) / ((1 - q) * D * b2A q t) := rfl
  have hh₀_eq : h₀ = ((1 - q) * D * b2A q t + (1 - t) * (-b2N20 q t)) / (q * (1 - q) ^ 2 * D ^ 2) := by
    dsimp only [h₀]; rw [hγ_eq, hβ_eq]; field_simp
  have hc_l3 : l30 + l31 - 1 = 0 := by
    dsimp only [l30, l31]; field_simp; dsimp only [D, b2A]; ring
  have hc_u0 : al - ale + invq * q * (l30 + l31) = 0 := by
    dsimp only [al, ale, invq, l30, l31]; field_simp; dsimp only [D, b2A]; ring
  have hc_u0g0 : 2 * ale * h₀ - 2 * γ * invq * l31 * q - 2 * invq * l30 * q - l30 = 0 := by
    rw [hh₀_eq, hγ_eq]; dsimp only [ale, invq, l30, l31]; field_simp; dsimp only [D, b2A, b2N20]; ring
  have hc_u0g1 : 2 * ale * γ - 2 * invq * l31 * q - l31 = 0 := by
    rw [hγ_eq]; dsimp only [ale, invq, l31]; field_simp; dsimp only [D, b2A]; ring
  have hc_g0gz : -ale * h₀ + γ * invq * l31 * q + invq * l30 = 0 := by
    rw [hh₀_eq, hγ_eq]; dsimp only [ale, invq, l30, l31]; field_simp; dsimp only [D, b2A, b2N20]; ring
  have hc_g1gz : -ale * γ + invq * l31 = 0 := by
    rw [hγ_eq]; dsimp only [ale, invq, l31]; field_simp; dsimp only [D, b2A]; ring
  have hc_g2sq : -be + invq * (l12 + l20 + l21) = 0 := by
    dsimp only [be, invq, l12, l20, l21]; field_simp; dsimp only [D, b2N20, b2N21]; ring
  have hc_g0g2 : -2 * γ * invq * l12 * q - 2 * γ * invq * l21 * q - γ * l12 +
      2 * h₀ * invq * l12 * q + 2 * h₀ * invq * l20 * q + 2 * h₀ * invq * l21 * q +
      h₀ * l12 - 2 * invq * l20 = 0 := by
    rw [hh₀_eq, hγ_eq]; dsimp only [invq, l12, l20, l21]
    field_simp; dsimp only [D, b2A, b2N20, b2N21]; ring
  have hc_g1g2 : 2 * γ * invq * l12 * q + 2 * γ * invq * l20 * q + 2 * γ * invq * l21 * q +
      γ * l12 - 2 * invq * l12 - 2 * invq * l21 = 0 := by
    rw [hγ_eq]; dsimp only [invq, l12, l20, l21]
    field_simp; dsimp only [D, b2A, b2N20, b2N21]; ring
  have hS1 : l12 + l20 + l21 = t * (1 - q) / (q * (1 - t)) := by
    dsimp only [l12, l20, l21]; field_simp; dsimp only [D, b2N20, b2N21]; ring
  have hS2 : l12 + l21 = (q + t) * b2A q t / (2 * q ^ 2 * (1 - t) * D) := by
    dsimp only [l12, l20, l21]; field_simp; dsimp only [D, b2A, b2N20, b2N21]; ring
  have hS3 : l01 + l12 + l21 + l31 = D / (q * (1 - t)) := by
    dsimp only [l01, l12, l20, l21, l30, l31]; field_simp; dsimp only [D, b2A, b2N20, b2N21]; ring
  have hS4 : l01 + l12 - l20 + l21 + l31 =
      (4 * q ^ 3 * t ^ 2 - 4 * q ^ 3 * t + q ^ 3 - q ^ 2 * t - q * t ^ 2 + t ^ 3) /
        (2 * q ^ 2 * (1 - t) * D) := by
    dsimp only [l01, l12, l20, l21, l30, l31]; field_simp; dsimp only [D, b2A, b2N20, b2N21]; ring
  have hS5 : l01 - l20 + l21 + l31 =
      t * (4 * q ^ 2 * t - 3 * q ^ 2 - 2 * q * t + t ^ 2) / (2 * q ^ 2 * (1 - t) * D) := by
    dsimp only [l01, l20, l21, l30, l31]; field_simp; dsimp only [D, b2A, b2N21]; ring
  have hl01_eq : l01 =
      -(4 * q ^ 4 * t ^ 2 - 4 * q ^ 4 * t + q ^ 4 - 8 * q ^ 3 * t ^ 3 + 4 * q ^ 3 * t ^ 2 +
        8 * q ^ 2 * t ^ 3 - 2 * q ^ 2 * t ^ 2 - 4 * q * t ^ 3 + t ^ 4) /
        (2 * q ^ 2 * (t - q) * (1 - t) * D) := by
    dsimp only [l01, l20, l30]; field_simp; dsimp only [D, b2N20]; ring
  have hS6 : l01 + l20 + l30 = 2 * l01 := by dsimp only [l01]; ring
  have hc_g1sq : -ale * γ ^ 2 + γ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * γ * invq * (l12 + l21) * q -
      γ * l21 + invq * (l01 + l12 + l21 + l31) = 0 := by
    have hrat : -ale * γ ^ 2 + γ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * γ * invq * (l12 + l21) * q -
        γ * l21 + invq * (l01 + l12 + l21 + l31) =
        (-t * P_B2 q t) / (2 * q ^ 3 * (1 - q) * (t - q) * (1 - t) * D ^ 2) := by
      rw [hS1, hS2, hS3, hγ_eq]; dsimp only [ale, invq, l21]
      field_simp; dsimp only [D, b2A, b2N21, P_B2]; ring
    rw [hrat, hP]; ring
  have hc_g0g1 : -2 * ale * γ * h₀ - 2 * γ ^ 2 * invq * (l12 + l21) * q +
      2 * γ * h₀ * invq * (l12 + l20 + l21) * q + 2 * γ * invq * (l01 + l12 - l20 + l21 + l31) * q +
      γ * (l01 - l20 + l21 + l31) - 2 * h₀ * invq * (l12 + l21) * q - h₀ * l21 - 2 * invq * l01 = 0 := by
    have hrat : -2 * ale * γ * h₀ - 2 * γ ^ 2 * invq * (l12 + l21) * q +
        2 * γ * h₀ * invq * (l12 + l20 + l21) * q + 2 * γ * invq * (l01 + l12 - l20 + l21 + l31) * q +
        γ * (l01 - l20 + l21 + l31) - 2 * h₀ * invq * (l12 + l21) * q - h₀ * l21 - 2 * invq * l01 =
        ((4 * q ^ 3 * t ^ 2 - 4 * q ^ 3 * t + q ^ 3 - 8 * q ^ 2 * t ^ 2 + 6 * q ^ 2 * t - q ^ 2 +
          3 * q * t ^ 2 - 2 * t ^ 3 + t ^ 2) * P_B2 q t) /
          (2 * q ^ 3 * (1 - q) ^ 2 * (t - q) * (1 - t) * D ^ 3) := by
      rw [hS1, hS2, hS4, hS5, hl01_eq, hh₀_eq, hγ_eq]; dsimp only [ale, invq, l21]
      field_simp; dsimp only [D, b2A, b2N20, b2N21, P_B2]; ring
    rw [hrat, hP]; ring
  have hc_g0sq : -ale * h₀ ^ 2 + γ ^ 2 * invq * (l01 + l12 + l21 + l31) * q -
      2 * γ * h₀ * invq * (l12 + l21) * q - 2 * γ * invq * l01 * q +
      h₀ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * h₀ * invq * l20 * q -
      h₀ * l20 + invq * (l01 + l20 + l30) = 0 := by
    have hrat : -ale * h₀ ^ 2 + γ ^ 2 * invq * (l01 + l12 + l21 + l31) * q -
        2 * γ * h₀ * invq * (l12 + l21) * q - 2 * γ * invq * l01 * q +
        h₀ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * h₀ * invq * l20 * q -
        h₀ * l20 + invq * (l01 + l20 + l30) =
        (-(q + t) * (4 * q ^ 3 * t ^ 2 - 4 * q ^ 3 * t + q ^ 3 - 8 * q ^ 2 * t ^ 2 + 6 * q ^ 2 * t -
          q ^ 2 + 4 * q * t ^ 2 - q * t - t ^ 3) * P_B2 q t) /
          (2 * q ^ 3 * (1 - q) ^ 3 * (t - q) * D ^ 4) := by
      rw [hS6, hS1, hS2, hS3, hl01_eq, hh₀_eq, hγ_eq]; dsimp only [ale, invq, l20]
      field_simp; dsimp only [D, b2A, b2N20, P_B2]; ring
    rw [hrat, hP]; ring
  have h2al : q * (1 - t) / ((1 - q) * (t - q)) = 2 * al := by dsimp only [al]; field_simp
  have h2ale : q / (t - q) = 2 * ale := by dsimp only [ale]; field_simp
  rw [h2al, h2ale]
  rw [← sub_eq_zero]
  calc _ =
      (al - ale + invq * q * (l30 + l31)) * (⟪u₀, u₀⟫ + 2 * ⟪u₀, gz⟫) +
      (2 * ale * h₀ - 2 * γ * invq * l31 * q - 2 * invq * l30 * q - l30) * ⟪u₀, g₀⟫ +
      (2 * ale * γ - 2 * invq * l31 * q - l31) * ⟪u₀, g₁⟫ +
      (-2 * (-ale * h₀ + γ * invq * l31 * q + invq * l30)) * ⟪g₀, gz⟫ +
      (-2 * (-ale * γ + invq * l31)) * ⟪g₁, gz⟫ +
      (-be + invq * (l12 + l20 + l21)) * ⟪g₂, g₂⟫ +
      (-2 * γ * invq * l12 * q - 2 * γ * invq * l21 * q - γ * l12 +
        2 * h₀ * invq * l12 * q + 2 * h₀ * invq * l20 * q + 2 * h₀ * invq * l21 * q +
        h₀ * l12 - 2 * invq * l20) * ⟪g₀, g₂⟫ +
      (2 * γ * invq * l12 * q + 2 * γ * invq * l20 * q + 2 * γ * invq * l21 * q +
        γ * l12 - 2 * invq * l12 - 2 * invq * l21) * ⟪g₁, g₂⟫ +
      (-ale * γ ^ 2 + γ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * γ * invq * (l12 + l21) * q -
        γ * l21 + invq * (l01 + l12 + l21 + l31)) * ⟪g₁, g₁⟫ +
      (-2 * ale * γ * h₀ - 2 * γ ^ 2 * invq * (l12 + l21) * q +
        2 * γ * h₀ * invq * (l12 + l20 + l21) * q + 2 * γ * invq * (l01 + l12 - l20 + l21 + l31) * q +
        γ * (l01 - l20 + l21 + l31) - 2 * h₀ * invq * (l12 + l21) * q - h₀ * l21 - 2 * invq * l01) * ⟪g₀, g₁⟫ +
      (-ale * h₀ ^ 2 + γ ^ 2 * invq * (l01 + l12 + l21 + l31) * q -
        2 * γ * h₀ * invq * (l12 + l21) * q - 2 * γ * invq * l01 * q +
        h₀ ^ 2 * invq * (l12 + l20 + l21) * q - 2 * h₀ * invq * l20 * q -
        h₀ * l20 + invq * (l01 + l20 + l30)) * ⟪g₀, g₀⟫ +
      (l30 + l31 - 1) * (invq * ⟪gz, gz⟫ - f z + f x₁) := by
        dsimp only [l01, l12]; ring
    _ = 0 := by
      rw [hc_u0, hc_u0g0, hc_u0g1, hc_g0gz, hc_g1gz, hc_g2sq,
        hc_g0g2, hc_g1g2, hc_g1sq, hc_g0g1, hc_g0sq, hc_l3]
      ring

/-- **THEOREM 3 (`hb_b2_sc_univ_composable`):**
    For *every* `q ∈ (0, 1)` and *every* `(f, g) ∈ F_{q, 1}(E)` on an arbitrary real inner product
    space `E`, the closed-form 2-step deterministic Heavy-Ball block `hbB2Op g q t*`
    (`0 < b2Step q t*`, `0 < b2Beta q t* < 1`) is `SCUnivComposable` at rate
    `t* > scPsiAsym q (scPsiSym q)`. -/
theorem hb_b2_sc_univ_composable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]
    {f : E → ℝ} {g : E → E} {q t : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hq0 : 0 < q) (hq1 : q < 1)
    (ht_gt : scPsiAsym q (scPsiSym q) < t) (ht1 : t < 1) (hP : P_B2 q t = 0) :
    SCUnivComposable f g q (hbB2Op g q t) t := by
  obtain ⟨hqt, hA_pos, hN20_neg, hN21_neg, _, _, _⟩ := b2_params_and_duals_pos hq0 hq1 ht_gt ht1 hP
  have ht0 : 0 < t := lt_trans hq0 hqt
  have hD_pos : 0 < t + q - 2 * q * t := by nlinarith
  intro x₀ z
  unfold hbB2Op
  rw [hb_b2_identity f g q t (ne_of_gt hq0) (ne_of_lt hq1) (ne_of_lt ht1) (ne_of_gt hqt)
    (ne_of_gt hD_pos) (ne_of_gt hA_pos) hP x₀ z]
  set D := t + q - 2 * q * t
  have hl30 : 0 ≤ 2 * q * t * (1 - t) / ((t - q) * D) := by
    apply div_nonneg
    · have : 0 < 1 - t := by linarith
      positivity
    · have : 0 < t - q := by linarith
      positivity
  have hl31 : 0 ≤ b2A q t / ((t - q) * D) := by
    apply div_nonneg (le_of_lt hA_pos)
    have : 0 < t - q := by linarith
    positivity
  have hl20 : 0 ≤ (-b2N20 q t) / (2 * q ^ 2 * (1 - t) * D) := by
    apply div_nonneg (by linarith)
    have : 0 < 1 - t := by linarith
    positivity
  have hl21 : 0 ≤ (-b2N21 q t) / (2 * q ^ 2 * (1 - t) * D) := by
    apply div_nonneg (by linarith)
    have : 0 < 1 - t := by linarith
    positivity
  have hl01 : 0 ≤ (-b2N20 q t) / (2 * q ^ 2 * (1 - t) * D) + 2 * q * t * (1 - t) / ((t - q) * D) :=
    add_nonneg hl20 hl30
  have hl12 : 0 ≤ (-b2N20 q t) / (2 * q ^ 2 * (1 - t) * D) + (-b2N21 q t) / (2 * q ^ 2 * (1 - t) * D) + 1 := by
    linarith
  set x₁ := x₀ - b2Step q t • g x₀
  set x₂ := x₁ + b2Beta q t • (x₁ - x₀) - b2Step q t • g x₁
  nlinarith [mul_nonneg hl01 (hconv x₁ x₀), mul_nonneg hl12 (hconv x₂ x₁),
    mul_nonneg hl20 (hconv x₀ x₂), mul_nonneg hl21 (hconv x₁ x₂),
    mul_nonneg hl30 (hconv x₀ z), mul_nonneg hl31 (hconv x₁ z)]

/-- **ALL-$\kappa > 1$, ALL-$k \in \mathbb{N}$ STRICT DOMINANCE OVER STRONGLY-CONVEX SILVER GD:**
    For **every** condition number `κ = 1/q > 1`, there exists an explicit deterministic Heavy-Ball
    base block `B₂(q)` (`0 < γ`, `0 < β < 1`) whose $k$-fold recursive fractal tree (`∀ k ∈ ℕ`,
    on *any* real inner product space `E` and *any* `(f, g) ∈ F_{q, 1}(E)`) achieves a **strictly
    smaller** worst-case squared-distance contraction factor than Strongly-Convex Silver GD at
    the exact same budget `3 * 2^k` gradient evaluations! -/
theorem hb_b2_all_kappa_all_k_dominates_silver {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    ∃ t : ℝ, scPsiAsym q (scPsiSym q) < t ∧ t < 1 ∧ 0 < b2Step q t ∧ 0 < b2Beta q t ∧ b2Beta q t < 1 ∧
      ∀ (k : ℕ),
        ((1 - scPsiIter t k) / (1 + scPsiIter t k)) ^ 2 <
          ((1 - scPsiIter (scPsiAsym q (scPsiSym q)) k) /
           (1 + scPsiIter (scPsiAsym q (scPsiSym q)) k)) ^ 2 ∧
        ∀ {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]
          {f : E → ℝ} {g : E → E}, IsStronglyConvexSmooth f g q →
          ∀ (x₀ xstar : E), g xstar = 0 →
          let T_k := scIteratedSJoin g q t (hbB2Op g q t) k
          let t_k := scPsiIter t k
          ‖T_k x₀ - scClosingStep q t_k • g (T_k x₀) - xstar‖ ^ 2 ≤
            ((1 - t_k) / (1 + t_k)) ^ 2 * ‖x₀ - xstar‖ ^ 2 := by
  obtain ⟨t, ht_gt, ht1, hP⟩ := exists_b2_root_gt_sil2 hq0 hq1
  obtain ⟨hqt, _, _, _, hstep_pos, hbeta_pos, hbeta_lt1⟩ :=
    b2_params_and_duals_pos hq0 hq1 ht_gt ht1 hP
  refine ⟨t, ht_gt, ht1, hstep_pos, hbeta_pos, hbeta_lt1, fun k => ⟨?_, ?_⟩⟩
  · -- Strict contraction dominance ((1 - t_k)/(1 + t_k))^2 < ((1 - t_sil_k)/(1 + t_sil_k))^2
    set t_sil := scPsiAsym q (scPsiSym q)
    have ht1_b : q < scPsiSym q ∧ scPsiSym q < 1 := by
      obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
      rw [scPsiAsym_self hq0] at hgt hlt; exact ⟨hgt, hlt⟩
    have htsil_b : q < t_sil ∧ t_sil < 1 := by
      obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 (lt_trans hq0 ht1_b.1) ht1_b.2
      exact ⟨hgt, hlt⟩
    have hk_lt : scPsiIter t_sil k < scPsiIter t k :=
      scPsiIter_strictMono (lt_trans hq0 htsil_b.1) ht_gt ht1 k
    obtain ⟨hq_sil, hsil_lt1⟩ := scPsiIter_bounds hq0 htsil_b.1 htsil_b.2 k
    obtain ⟨hq_hb, hhb_lt1⟩ := scPsiIter_bounds hq0 hqt ht1 k
    have hrat_lt : (1 - scPsiIter t k) / (1 + scPsiIter t k) <
        (1 - scPsiIter t_sil k) / (1 + scPsiIter t_sil k) := by
      rw [div_lt_div_iff₀ (by linarith) (by linarith)]
      nlinarith
    have hrat_pos : 0 < (1 - scPsiIter t k) / (1 + scPsiIter t k) :=
      div_pos (by linarith) (by linarith)
    nlinarith
  · -- Certified closed Hilbert-space contraction bound for all E, f, g, x₀, xstar
    intro E _ _ f g hconv x₀ xstar hg
    have hbase := hb_b2_sc_univ_composable hconv hq0 hq1 ht_gt ht1 hP
    have hiter := sc_univ_iterated hconv hbase hq0 hqt ht1 k
    obtain ⟨hqk, hk1⟩ := scPsiIter_bounds hq0 hqt ht1 k
    exact sc_univ_closing hconv hiter hq0 hqk hk1 x₀ xstar hg

/-- **Descartes Root-Uniqueness Coefficient Factorizations for `P_B2(Q, a + y)`:**
    Under the Weierstrass substitution `u ∈ (√2 - 1, 1) ⊂ (2/5, 1)`, `U = u² + 2u - 1`,
    `Q = U / (2u)`, `a = Q / u`, the polynomial `P_B2(Q, a + y)` has exact coefficients in `y`
    with sign pattern `+, +, +, ?, -, -` (degrees `5, 4, 3, 2, 1, 0`). By Descartes' rule of
    signs, regardless of the degree-2 sign, `P_B2(Q, t)` has a unique root in `(a, ∞)` and hence
    a unique root `t*(q) ∈ (a, 1)`. -/
theorem b2_descartes_coeffs {u : ℝ} (hu_gt : (2 / 5 : ℝ) < u) (hu_lt : u < 1)
    (hU_pos : 0 < u ^ 2 + 2 * u - 1) :
    let U := u ^ 2 + 2 * u - 1
    let Q := U / (2 * u)
    let a := Q / u
    let c4 := U * (5 * u - 1 + u ^ 2 - u ^ 4) / (2 * u ^ 3)
    let c3 := (3 * u - 1) * U ^ 2 * (u ^ 4 + u ^ 3 - u ^ 2 - u + 4) / (4 * u ^ 5)
    let c1 := -(u - 1) ^ 4 * (u + 2) * U ^ 4 / (8 * u ^ 9)
    let c0 := -(u - 1) ^ 4 * U ^ 5 / (32 * u ^ 11)
    (0 < c4 ∧ 0 < c3 ∧ c1 < 0 ∧ c0 < 0) ∧
    (∃ k2 : ℝ, ∀ y : ℝ, P_B2 Q (a + y) = y ^ 5 + c4 * y ^ 4 + c3 * y ^ 3 + k2 * y ^ 2 + c1 * y + c0) := by
  intro U Q a c4 c3 c1 c0
  have hu_pos : 0 < u := by linarith
  have hu_ne : u ≠ 0 := ne_of_gt hu_pos
  have h1mu : 0 < 1 - u := by linarith
  have h_c4 : 0 < c4 := by
    dsimp only [c4]
    have hpos : 0 < 5 * u - 1 + u ^ 2 - u ^ 4 := by
      have hu2 : u ^ 2 < 1 := by nlinarith
      have hu4 : u ^ 4 < 1 := by nlinarith
      nlinarith
    positivity
  have h_c3 : 0 < c3 := by
    dsimp only [c3]
    have h3u : 0 < 3 * u - 1 := by linarith
    have h4 : 0 < u ^ 4 + u ^ 3 - u ^ 2 - u + 4 := by nlinarith
    positivity
  have h_c1 : c1 < 0 := by
    dsimp only [c1]
    have hpow : 0 < (u - 1) ^ 4 := by
      have : u - 1 ≠ 0 := by linarith
      positivity
    have hpos : 0 < (u - 1) ^ 4 * (u + 2) * U ^ 4 / (8 * u ^ 9) := by positivity
    have heq : -((u - 1) ^ 4) * (u + 2) * U ^ 4 / (8 * u ^ 9) =
        -((u - 1) ^ 4 * (u + 2) * U ^ 4 / (8 * u ^ 9)) := by ring
    linarith
  have h_c0 : c0 < 0 := by
    dsimp only [c0]
    have hpow : 0 < (u - 1) ^ 4 := by
      have : u - 1 ≠ 0 := by linarith
      positivity
    have hpos : 0 < (u - 1) ^ 4 * U ^ 5 / (32 * u ^ 11) := by positivity
    have heq : -((u - 1) ^ 4) * U ^ 5 / (32 * u ^ 11) =
        -((u - 1) ^ 4 * U ^ 5 / (32 * u ^ 11)) := by ring
    linarith
  refine ⟨⟨h_c4, h_c3, h_c1, h_c0⟩, ?_⟩
  refine ⟨U ^ 3 * (-u ^ 6 + u ^ 5 + 8 * u ^ 4 - 4 * u ^ 3 - 13 * u ^ 2 + 19 * u - 6) / (8 * u ^ 7), ?_⟩
  intro y
  dsimp only [P_B2, U, Q, a, c4, c3, c1, c0]
  field_simp [hu_ne]
  ring

private lemma no_two_pos_roots_quintic {c4 c3 k2 c1 c0 x y : ℝ}
    (hc4 : 0 < c4) (hc3 : 0 < c3) (hc1 : c1 < 0) (hc0 : c0 < 0)
    (hx : 0 < x) (hxy : x < y)
    (hPx : x ^ 5 + c4 * x ^ 4 + c3 * x ^ 3 + k2 * x ^ 2 + c1 * x + c0 = 0)
    (hPy : y ^ 5 + c4 * y ^ 4 + c3 * y ^ 3 + k2 * y ^ 2 + c1 * y + c0 = 0) : False := by
  have hzero : (y - x) * (x ^ 2 * y ^ 2 * (x ^ 2 + x * y + y ^ 2 + c4 * (x + y) + c3) -
      c1 * x * y - c0 * (x + y)) = 0 := by
    calc (y - x) * (x ^ 2 * y ^ 2 * (x ^ 2 + x * y + y ^ 2 + c4 * (x + y) + c3) -
            c1 * x * y - c0 * (x + y))
        = x ^ 2 * (y ^ 5 + c4 * y ^ 4 + c3 * y ^ 3 + k2 * y ^ 2 + c1 * y + c0) -
          y ^ 2 * (x ^ 5 + c4 * x ^ 4 + c3 * x ^ 3 + k2 * x ^ 2 + c1 * x + c0) := by ring
      _ = 0 := by rw [hPx, hPy]; ring
  have hy : 0 < y := lt_trans hx hxy
  have hpos1 : 0 < y - x := sub_pos.mpr hxy
  have hm1 : 0 < -c1 := neg_pos.mpr hc1
  have hm0 : 0 < -c0 := neg_pos.mpr hc0
  have hterm1 : 0 < x ^ 2 * y ^ 2 * (x ^ 2 + x * y + y ^ 2 + c4 * (x + y) + c3) := by positivity
  have hterm2 : 0 < (-c1) * x * y := by positivity
  have hterm3 : 0 < (-c0) * (x + y) := by positivity
  have hpos2 : 0 < x ^ 2 * y ^ 2 * (x ^ 2 + x * y + y ^ 2 + c4 * (x + y) + c3) -
      c1 * x * y - c0 * (x + y) := by linarith
  exact absurd hzero (ne_of_gt (mul_pos hpos1 hpos2))

/-- **Formal Existence and Uniqueness of the `B₂(q)` Root Above `ψ(q)` (`existsUnique_b2_root_gt_psi`):**
    For every `q ∈ (0, 1)`, there is a **unique** `t > scPsiSym q` with `P_B2 q t = 0` (and it
    satisfies `scPsiAsym q (scPsiSym q) < t < 1`). Uniqueness follows directly from the uniform
    shifted expansion in `b2_descartes_coeffs` via the degree-2-canceling identity
    `x² P(y) - y² P(x) = (y - x) [x² y² (x² + xy + y² + c4(x+y) + c3) - c1 xy - c0(x+y)] > 0`
    for `0 < x < y`, without appealing to an external Descartes' rule theorem. -/
theorem existsUnique_b2_root_gt_psi {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    ∃! t : ℝ, scPsiSym q < t ∧ P_B2 q t = 0 := by
  obtain ⟨t₀, ht₀_gt, ht₀_lt1, hP₀⟩ := exists_b2_root_gt_sil2 hq0 hq1
  have ha_bounds : q < scPsiSym q ∧ scPsiSym q < 1 := by
    obtain ⟨hgt, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hgt hlt
    exact ⟨hgt, hlt⟩
  have ha_lt_sil2 : scPsiSym q < scPsiAsym q (scPsiSym q) := by
    obtain ⟨_, hgt2, _⟩ := scPsiAsym_bounds hq0 hq1 (lt_trans hq0 ha_bounds.1) ha_bounds.2
    exact hgt2
  have ht₀_gt_a : scPsiSym q < t₀ := lt_trans ha_lt_sil2 ht₀_gt
  refine ⟨t₀, ⟨ht₀_gt_a, hP₀⟩, ?_⟩
  intro t ⟨ht_gt_a, hPt⟩
  obtain ⟨hu_gt, hu_lt, hU_pos, hq_eq, ha_eq⟩ := weierstrass_param hq0 hq1
  set u := Real.sqrt (2 - 2 * q + q ^ 2) - (1 - q)
  have hu_pos : 0 < u := by linarith
  have hu_ne : u ≠ 0 := ne_of_gt hu_pos
  obtain ⟨⟨h_c4, h_c3, h_c1, h_c0⟩, ⟨k2, hP_exp⟩⟩ := b2_descartes_coeffs hu_gt hu_lt hU_pos
  have ha_div : scPsiSym q = q / u := by
    rw [ha_eq, hq_eq]; field_simp [hu_ne]
  have hP_shift : ∀ y : ℝ, P_B2 q (scPsiSym q + y) =
      y ^ 5 +
      (u ^ 2 + 2 * u - 1) * (5 * u - 1 + u ^ 2 - u ^ 4) / (2 * u ^ 3) * y ^ 4 +
      (3 * u - 1) * (u ^ 2 + 2 * u - 1) ^ 2 * (u ^ 4 + u ^ 3 - u ^ 2 - u + 4) / (4 * u ^ 5) * y ^ 3 +
      k2 * y ^ 2 +
      (-(u - 1) ^ 4 * (u + 2) * (u ^ 2 + 2 * u - 1) ^ 4 / (8 * u ^ 9)) * y +
      (-(u - 1) ^ 4 * (u ^ 2 + 2 * u - 1) ^ 5 / (32 * u ^ 11)) := by
    intro y
    have h1 := hP_exp y
    rw [← hq_eq, ← ha_div] at h1
    exact h1
  rcases lt_trichotomy t t₀ with hlt | rfl | hgt
  · exfalso
    exact no_two_pos_roots_quintic h_c4 h_c3 h_c1 h_c0 (sub_pos.mpr ht_gt_a) (by linarith)
      ((hP_shift (t - scPsiSym q)).symm.trans (by simpa [add_sub_cancel] using hPt))
      ((hP_shift (t₀ - scPsiSym q)).symm.trans (by simpa [add_sub_cancel] using hP₀))
  · rfl
  · exfalso
    exact no_two_pos_roots_quintic h_c4 h_c3 h_c1 h_c0 (sub_pos.mpr ht₀_gt_a) (by linarith)
      ((hP_shift (t₀ - scPsiSym q)).symm.trans (by simpa [add_sub_cancel] using hP₀))
      ((hP_shift (t - scPsiSym q)).symm.trans (by simpa [add_sub_cancel] using hPt))

end HeavyBallPEP.StronglyConvexHB
