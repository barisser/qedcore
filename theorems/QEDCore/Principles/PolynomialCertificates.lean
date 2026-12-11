import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Reusable Polynomial Sign, Root-Uniqueness, and Hilbert-Space Normalizer Primitives
(`QEDCore.Principles.PolynomialCertificates`)

Provides high-leverage formalization building blocks across optimization, dynamical systems,
and spectral theory (`0 sorry`, `0 native_decide`):
1. **Möbius / Bernstein Interval Positivity (`mobius_pos_of_transformed_pos`, `list_poly_pos_of_pos_coeffs`):**
   Reduces proving `P(u) > 0` on an open interval `(a, b)` to checking positivity of
   `(1 + y)^d * P((a + b * y) / (1 + y))` for `y > 0` (e.g., all-positive coefficients).
2. **Generalized Single-Sign-Change Root Uniqueness (`no_two_pos_roots_of_sign_split`):**
   For any polynomial `P(x) = ∑_{i=0}^d c_i x^i` with `c_i ≥ 0` for `i > k` (at least one `> 0`),
   `c_i ≤ 0` for `i < k` (at least one `< 0`), and *arbitrary* `c_k ∈ ℝ`, the degree-`k`-canceling
   identity `x^k P(y) - y^k P(x) > 0` for `0 < x < y` proves `P` has at most one positive root
   without needing an external Descartes' rule theorem.
3. **Hilbert-Space Inner-Product Expansion Macro (`hilbert_expand`):**
   Automates expanding `‖·‖²` into inner products and distributing additions, subtractions,
   negations, and scalar multiplications in any real inner product space.
-/

namespace QEDCore.Principles.PolynomialCertificates

open Finset BigOperators
open scoped RealInnerProductSpace

/-- **Hilbert-Space Inner-Product Expansion Macro:**
    Converts squared norms to self-inner-products and expands linear combinations inside `⟪·, ·⟫_ℝ`. -/
macro "hilbert_expand" : tactic =>
  `(tactic| simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right])

/-- **Möbius Interval Positivity Reduction:**
    To prove `P u > 0` for all `u ∈ (a, b)`, it suffices to prove that the Möbius-transformed
    expression `(1 + y) ^ d * P ((a + b * y) / (1 + y))` is strictly positive for all `y > 0`. -/
theorem mobius_pos_of_transformed_pos {P : ℝ → ℝ} {a b : ℝ} {d : ℕ}
    (htrans : ∀ y : ℝ, 0 < y → 0 < (1 + y) ^ d * P ((a + b * y) / (1 + y)))
    {u : ℝ} (hau : a < u) (hub : u < b) : 0 < P u := by
  set y := (u - a) / (b - u)
  have hbu : 0 < b - u := sub_pos.mpr hub
  have hy : 0 < y := div_pos (sub_pos.mpr hau) hbu
  have h1py : 0 < 1 + y := by linarith
  have hu_eq : (a + b * y) / (1 + y) = u := by
    dsimp only [y]
    have hbu_ne : b - u ≠ 0 := ne_of_gt hbu
    have hba : b - a ≠ 0 := ne_of_gt (by linarith)
    field_simp [hbu_ne]
    ring
  have hpos := htrans y hy
  rw [hu_eq] at hpos
  have hpow : 0 < (1 + y) ^ d := pow_pos h1py d
  nlinarith

/-- Evaluating a coefficient list `[c₀, c₁, ..., c_d]` as `∑ c_i y^i`. -/
def evalListPoly (cs : List ℝ) (y : ℝ) : ℝ :=
  cs.foldr (fun c acc => c + y * acc) 0

theorem evalListPoly_nonneg {cs : List ℝ} {y : ℝ} (hy : 0 ≤ y)
    (hnn : ∀ c ∈ cs, 0 ≤ c) : 0 ≤ evalListPoly cs y := by
  induction cs with
  | nil => simp [evalListPoly]
  | cons a t ih =>
    have ha : 0 ≤ a := hnn a (by simp)
    have ht : 0 ≤ evalListPoly t y := ih (fun c hc => hnn c (by simp [hc]))
    change 0 ≤ a + y * evalListPoly t y
    nlinarith

theorem evalListPoly_pos_of_nonneg_exists_pos {cs : List ℝ} {y : ℝ} (hy : 0 < y)
    (hnn : ∀ c ∈ cs, 0 ≤ c) (hpos : ∃ c ∈ cs, 0 < c) : 0 < evalListPoly cs y := by
  induction cs with
  | nil =>
    obtain ⟨c, hc, _⟩ := hpos
    simp at hc
  | cons a t ih =>
    have ha : 0 ≤ a := hnn a (by simp)
    have ht_nn : ∀ c ∈ t, 0 ≤ c := fun c hc => hnn c (by simp [hc])
    obtain ⟨c, hc, hc_pos⟩ := hpos
    change 0 < a + y * evalListPoly t y
    rcases List.mem_cons.mp hc with rfl | hct
    · have hrec : 0 ≤ evalListPoly t y := evalListPoly_nonneg (le_of_lt hy) ht_nn
      nlinarith
    · have hrec : 0 < evalListPoly t y := ih ht_nn ⟨c, hct, hc_pos⟩
      nlinarith

/-- **Generalized Degree-`k`-Canceling Root-Uniqueness Theorem:**
    Let `P(x) = ∑_{i : Fin (d + 1)} c i * x ^ (i : ℕ)`. Suppose at some pivot index `k ≤ d`:
    - every coefficient above `k` is `≥ 0`, and at least one is `> 0`;
    - every coefficient below `k` is `≤ 0`, and at least one is `< 0`;
    - the pivot coefficient `c k` is completely arbitrary.
    Then `x ^ k * P y - y ^ k * P x > 0` for all `0 < x < y`, so `P` has **at most one**
    strictly positive root. -/
theorem degree_k_cancel_pos {d k : ℕ} (c : Fin (d + 1) → ℝ)
    (h_hi_nn : ∀ i : Fin (d + 1), k < i.1 → 0 ≤ c i)
    (h_lo_np : ∀ i : Fin (d + 1), i.1 < k → c i ≤ 0)
    (h_exists : (∃ i : Fin (d + 1), k < i.1 ∧ 0 < c i) ∨
                (∃ i : Fin (d + 1), i.1 < k ∧ c i < 0))
    {x y : ℝ} (hx : 0 < x) (hxy : x < y) :
    0 < x ^ k * (∑ i : Fin (d + 1), c i * y ^ i.1) -
        y ^ k * (∑ i : Fin (d + 1), c i * x ^ i.1) := by
  have hy : 0 < y := lt_trans hx hxy
  have hrewrite :
      x ^ k * (∑ i : Fin (d + 1), c i * y ^ i.1) -
      y ^ k * (∑ i : Fin (d + 1), c i * x ^ i.1) =
      ∑ i : Fin (d + 1), c i * (x ^ k * y ^ i.1 - y ^ k * x ^ i.1) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  rw [hrewrite]
  have hterm_nn : ∀ i : Fin (d + 1), 0 ≤ c i * (x ^ k * y ^ i.1 - y ^ k * x ^ i.1) := by
    intro i
    rcases lt_trichotomy i.1 k with hlt | heq | hgt
    · have hc : c i ≤ 0 := h_lo_np i hlt
      have hdiff : x ^ k * y ^ i.1 - y ^ k * x ^ i.1 < 0 := by
        have hsub : k = i.1 + (k - i.1) := (Nat.add_sub_of_le (le_of_lt hlt)).symm
        have hpow : x ^ (k - i.1) < y ^ (k - i.1) :=
          pow_lt_pow_left₀ hxy (le_of_lt hx) (Nat.sub_ne_zero_of_lt hlt)
        have hfac : x ^ k * y ^ i.1 - y ^ k * x ^ i.1 =
            x ^ i.1 * y ^ i.1 * (x ^ (k - i.1) - y ^ (k - i.1)) := by
          conv_lhs => rw [hsub, pow_add, pow_add]
          ring
        rw [hfac]
        have hxy_pos : 0 < x ^ i.1 * y ^ i.1 := by positivity
        nlinarith
      nlinarith
    · rw [heq]; ring_nf; exact le_refl 0
    · have hc : 0 ≤ c i := h_hi_nn i hgt
      have hdiff : 0 < x ^ k * y ^ i.1 - y ^ k * x ^ i.1 := by
        have hsub : i.1 = k + (i.1 - k) := (Nat.add_sub_of_le (le_of_lt hgt)).symm
        have hpow : x ^ (i.1 - k) < y ^ (i.1 - k) :=
          pow_lt_pow_left₀ hxy (le_of_lt hx) (Nat.sub_ne_zero_of_lt hgt)
        have hfac : x ^ k * y ^ i.1 - y ^ k * x ^ i.1 =
            x ^ k * y ^ k * (y ^ (i.1 - k) - x ^ (i.1 - k)) := by
          conv_lhs => rw [hsub, pow_add, pow_add]
          ring
        rw [hfac]
        have hxy_pos : 0 < x ^ k * y ^ k := by positivity
        nlinarith
      nlinarith
  have hterm_pos : ∃ i ∈ (Finset.univ : Finset (Fin (d + 1))),
      0 < c i * (x ^ k * y ^ i.1 - y ^ k * x ^ i.1) := by
    rcases h_exists with ⟨i, hgt, hc⟩ | ⟨i, hlt, hc⟩
    · refine ⟨i, Finset.mem_univ i, ?_⟩
      have hsub : i.1 = k + (i.1 - k) := (Nat.add_sub_of_le (le_of_lt hgt)).symm
      have hpow : x ^ (i.1 - k) < y ^ (i.1 - k) :=
        pow_lt_pow_left₀ hxy (le_of_lt hx) (Nat.sub_ne_zero_of_lt hgt)
      have hfac : x ^ k * y ^ i.1 - y ^ k * x ^ i.1 =
          x ^ k * y ^ k * (y ^ (i.1 - k) - x ^ (i.1 - k)) := by
        conv_lhs => rw [hsub, pow_add, pow_add]
        ring
      rw [hfac]
      exact mul_pos hc (mul_pos (by positivity) (sub_pos.mpr hpow))
    · refine ⟨i, Finset.mem_univ i, ?_⟩
      have hsub : k = i.1 + (k - i.1) := (Nat.add_sub_of_le (le_of_lt hlt)).symm
      have hpow : x ^ (k - i.1) < y ^ (k - i.1) :=
        pow_lt_pow_left₀ hxy (le_of_lt hx) (Nat.sub_ne_zero_of_lt hlt)
      have hfac : x ^ k * y ^ i.1 - y ^ k * x ^ i.1 =
          x ^ i.1 * y ^ i.1 * (x ^ (k - i.1) - y ^ (k - i.1)) := by
        conv_lhs => rw [hsub, pow_add, pow_add]
        ring
      rw [hfac]
      exact mul_pos_of_neg_of_neg hc (mul_neg_of_pos_of_neg (by positivity) (sub_neg.mpr hpow))
  exact Finset.sum_pos' (fun i _ => hterm_nn i) hterm_pos

/-- Corollary: a polynomial with a single sign split around pivot `k` has at most one positive root. -/
theorem at_most_one_pos_root_of_sign_split {d k : ℕ} (c : Fin (d + 1) → ℝ)
    (h_hi_nn : ∀ i : Fin (d + 1), k < i.1 → 0 ≤ c i)
    (h_lo_np : ∀ i : Fin (d + 1), i.1 < k → c i ≤ 0)
    (h_exists : (∃ i : Fin (d + 1), k < i.1 ∧ 0 < c i) ∨
                (∃ i : Fin (d + 1), i.1 < k ∧ c i < 0))
    {x y : ℝ} (hx : 0 < x) (hy : 0 < y)
    (hPx : ∑ i : Fin (d + 1), c i * x ^ i.1 = 0)
    (hPy : ∑ i : Fin (d + 1), c i * y ^ i.1 = 0) : x = y := by
  rcases lt_trichotomy x y with hlt | rfl | hgt
  · exfalso
    have hpos := degree_k_cancel_pos c h_hi_nn h_lo_np h_exists hx hlt
    rw [hPx, hPy] at hpos
    linarith
  · rfl
  · exfalso
    have hpos := degree_k_cancel_pos c h_hi_nn h_lo_np h_exists hy hgt
    rw [hPx, hPy] at hpos
    linarith

end QEDCore.Principles.PolynomialCertificates
