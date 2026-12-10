import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Positivity

/-!
# Mathematical Principle Module: Strongly-Convex Hilbert-Space Recursive Operator Gluing
(`QEDCore.Principles.StronglyConvexGluing`)

Domain-agnostic operator-gluing and closing theorems on arbitrary real inner product spaces
`(E, ⟪·, ·⟫_ℝ)` for $q$-strongly convex, $1$-smooth functionals $\mathcal{F}_{q, 1}(E)$
($q = \mu / L \in (0, 1)$, $\kappa = 1/q > 1$), characterized by the exact interpolation inequality
$$I_{q,1}(x, y) := f(y) - f(x) - \langle g(x), y - x\rangle
  - \frac{1}{2(1-q)}\bigl(\|g(x) - g(y)\|^2 + q\|x - y\|^2 - 2q\langle g(x) - g(y), x - y\rangle\bigr) \ge 0.$$

Establishes four exact zero-remainder Hilbert-space operator theorems (`0 sorry`, `0 native_decide`):
1. **Theorem 1 (`sc_univ_sjoin_asym` & `sc_univ_sjoin_sym` & `sc_univ_iterated`):**
   Exact 7-weight zero-remainder asymmetric strongly-convex operator `s-Join` for the shift-covariant
   universal functional `scUnivFunctional f g q t xs xe z`, composing *any* two operators of rates
   `t₁, t₂ ∈ (q, 1)` into rate `s = scPsiAsym t₁ t₂ ∈ (max t₁ t₂, 1)` solving
   `s² - (t₁ + t₂ - 2 t₁ t₂) s - t₁ t₂ = 0`.
2. **1-Step Silver GD Base Block (`gd1_sc_univ_composable`):**
   Exact 3-weight zero-remainder certification of 1-step gradient descent at rate `scPsiSym q`.
3. **Theorem 2a (`sc_univ_closing`):**
   Exact 3-weight zero-remainder 1-step gradient closing certifying
   `‖T x₀ - b(q, t) • g (T x₀) - xstar‖² ≤ ((1 - t) / (1 + t))² * ‖x₀ - xstar‖²`.
4. **Theorem 2b/2c (`sc_univ_c2_closing` & `hb_n2_item_matching`):**
   Exact 5-weight zero-remainder 2-step Heavy-Ball closing theorem `C₂(q, t)` parameterized by
   `s = √((1 - t)² + 4 t / q)` for all `0 < q ≤ t < 1`, unifying general 2-step over-momentum closing
   (`q < t`) with exact $N = 2$ ITEM-matching deterministic Heavy-Ball (`t = q`, attaining Taylor–Drori's
   exact minimax first-order lower bound `1 / (1 + q A₂(q))` for every `q ∈ (0, 1)`).
-/

namespace QEDCore.Principles.StronglyConvexGluing

open Real
open scoped RealInnerProductSpace

section HilbertSpace

variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Strongly-convex smooth interpolation defect `I_{q, 1}(x, y)` on `E`:
    non-negative for all `x, y ∈ E` iff `(f, g) ∈ F_{q, 1}(E)` (`0 < q < 1`).
    At `q = 0`, reduces identically to the Baillon–Haddad cocoercivity defect. -/
noncomputable def scDefect (f : E → ℝ) (g : E → E) (q : ℝ) (x y : E) : ℝ :=
  f y - f x - ⟪g x, y - x⟫ -
    (1 / (2 * (1 - q))) * (‖g x - g y‖ ^ 2 + q * ‖x - y‖ ^ 2 - 2 * q * ⟪g x - g y, x - y⟫)

/-- `(f, g)` belongs to the $q$-strongly convex, $1$-smooth class $\mathcal{F}_{q, 1}(E)$. -/
def IsStronglyConvexSmooth (f : E → ℝ) (g : E → E) (q : ℝ) : Prop :=
  ∀ x y : E, 0 ≤ scDefect f g q x y

/-- **Shift-Covariant Strongly-Convex Universal $s$-Composable Functional** $U_{q, t}(x_s, x_e; z)$:
    equivalent to completing the square in $z^+ = z - g(z)$:
    $$\frac{q(1-t)}{2(1-q)(t-q)}\|x_s - z^+\|^2 - \frac{q}{2(t-q)}\|x_e - z^+\|^2
      - (f(x_e) - f(z)) - \frac{t}{2q(1-t)}\|g(x_e)\|^2 - \frac{1}{2}\|g(z)\|^2.$$ -/
noncomputable def scUnivFunctional (f : E → ℝ) (g : E → E) (q t : ℝ) (xs xe z : E) : ℝ :=
  (q * (1 - t) / (2 * (1 - q) * (t - q))) * ‖xs - z‖ ^ 2 +
  (q * (1 - t) / ((1 - q) * (t - q))) * ⟪xs - z, g z⟫ -
  (q / (2 * (t - q))) * ‖xe - z‖ ^ 2 -
  (q / (t - q)) * ⟪xe - z, g z⟫ -
  (f xe - f z) -
  (t / (2 * q * (1 - t))) * ‖g xe‖ ^ 2 -
  (1 / (2 * (1 - q))) * ‖g z‖ ^ 2

/-- Completed-square equivalence of `scUnivFunctional` in terms of `z⁺ = z - g z`. -/
theorem scUnivFunctional_eq_completed_square (f : E → ℝ) (g : E → E) (q t : ℝ)
    (hq1 : q ≠ 1) (htq : t ≠ q) (xs xe z : E) :
    let zp : E := z - g z
    scUnivFunctional f g q t xs xe z =
      (q * (1 - t) / (2 * (1 - q) * (t - q))) * ‖xs - zp‖ ^ 2 -
      (q / (2 * (t - q))) * ‖xe - zp‖ ^ 2 -
      (f xe - f z) -
      (t / (2 * q * (1 - t))) * ‖g xe‖ ^ 2 -
      (1 / 2 : ℝ) * ‖g z‖ ^ 2 := by
  intro zp
  unfold scUnivFunctional
  have h1 : xs - zp = (xs - z) + g z := by dsimp only [zp]; abel
  have h2 : xe - zp = (xe - z) + g z := by dsimp only [zp]; abel
  rw [h1, h2]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    real_inner_comm (g z) (xs - z), real_inner_comm (g z) (xe - z)]
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  have htq' : (t - q : ℝ) ≠ 0 := sub_ne_zero.mpr htq
  field_simp [h1mq, htq']
  ring

/-- An operator `T : E → E` is **Strongly-Convex Universally $s$-Composable** at rate `t` for `(f, g)`
    iff `0 ≤ scUnivFunctional f g q t x (T x) z` holds for every start `x` and every reference `z ∈ E`. -/
def SCUnivComposable (f : E → ℝ) (g : E → E) (q : ℝ) (T : E → E) (t : ℝ) : Prop :=
  ∀ x z : E, 0 ≤ scUnivFunctional f g q t x (T x) z

/-- Asymmetric strongly-convex Silver composition map: unique positive root `s` of
    `s² - (t₁ + t₂ - 2 t₁ t₂) s - t₁ t₂ = 0`. -/
noncomputable def scPsiAsym (t₁ t₂ : ℝ) : ℝ :=
  let b := t₁ + t₂ - 2 * t₁ * t₂
  (b + Real.sqrt (b ^ 2 + 4 * t₁ * t₂)) / 2

/-- Symmetric strongly-convex Silver doubling map `ψ(t) = t(1 - t + √(2 - 2t + t²))`. -/
noncomputable def scPsiSym (t : ℝ) : ℝ :=
  t * (1 - t + Real.sqrt (2 - 2 * t + t ^ 2))

/-- Bridge stepsize for Theorem 1 (asymmetric strongly-convex operator `s-Join`). -/
noncomputable def scSJoinBridgeStep (q t₁ s : ℝ) : ℝ :=
  (q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁)) / (q * (s + t₁) * (1 - t₁))

/-- Bridged composition of two operators `T₁, T₂ : E → E` across gradient step `a`. -/
noncomputable def scBridgeMap (g : E → E) (T₁ T₂ : E → E) (a : ℝ) (x₀ : E) : E :=
  let x₁ := T₁ x₀
  T₂ (x₁ - a • g x₁)

/-- Exact quadratic equation satisfied by `s = scPsiAsym t₁ t₂`. -/
theorem scPsiAsym_sq (t₁ t₂ : ℝ) (ht₁ : 0 < t₁) (ht₂ : 0 < t₂) :
    let s := scPsiAsym t₁ t₂
    s ^ 2 - (t₁ + t₂ - 2 * t₁ * t₂) * s - t₁ * t₂ = 0 := by
  intro s
  dsimp only [s, scPsiAsym]
  set b := t₁ + t₂ - 2 * t₁ * t₂
  have hdisc : 0 ≤ b ^ 2 + 4 * t₁ * t₂ := by positivity
  have hsq : (Real.sqrt (b ^ 2 + 4 * t₁ * t₂)) ^ 2 = b ^ 2 + 4 * t₁ * t₂ := Real.sq_sqrt hdisc
  nlinarith [hsq]

/-- Positivity and strict ordering `max t₁ t₂ < scPsiAsym t₁ t₂ < 1` for `t₁, t₂ ∈ (0, 1)`. -/
theorem scPsiAsym_bounds {t₁ t₂ : ℝ} (ht₁0 : 0 < t₁) (ht₁1 : t₁ < 1)
    (ht₂0 : 0 < t₂) (ht₂1 : t₂ < 1) :
    t₁ < scPsiAsym t₁ t₂ ∧ t₂ < scPsiAsym t₁ t₂ ∧ scPsiAsym t₁ t₂ < 1 := by
  set s := scPsiAsym t₁ t₂
  set b := t₁ + t₂ - 2 * t₁ * t₂
  have hdisc : 0 < b ^ 2 + 4 * t₁ * t₂ := by positivity
  have hsq : (Real.sqrt (b ^ 2 + 4 * t₁ * t₂)) ^ 2 = b ^ 2 + 4 * t₁ * t₂ := Real.sq_sqrt (le_of_lt hdisc)
  have hrt : 0 < Real.sqrt (b ^ 2 + 4 * t₁ * t₂) := Real.sqrt_pos.mpr hdisc
  have hlt1 : s < 1 := by
    dsimp only [s, scPsiAsym]
    have h2 : Real.sqrt (b ^ 2 + 4 * t₁ * t₂) < 2 - b := by
      have h2mb : 0 < 2 - b := by dsimp only [b]; nlinarith
      rw [← Real.sqrt_sq (le_of_lt h2mb)]
      apply Real.sqrt_lt_sqrt (le_of_lt hdisc)
      dsimp only [b]; nlinarith
    linarith
  have hgt1 : t₁ < s := by
    dsimp only [s, scPsiAsym]
    have h2 : 2 * t₁ - b < Real.sqrt (b ^ 2 + 4 * t₁ * t₂) := by
      by_cases hneg : 2 * t₁ - b ≤ 0
      · linarith
      · have hpos : 0 < 2 * t₁ - b := lt_of_not_ge hneg
        rw [← Real.sqrt_sq (le_of_lt hpos)]
        apply Real.sqrt_lt_sqrt (sq_nonneg _)
        have hfac : (b ^ 2 + 4 * t₁ * t₂) - (2 * t₁ - b) ^ 2 = 8 * t₁ * t₂ * (1 - t₁) := by
          dsimp only [b]; ring
        have hprod : 0 < 8 * t₁ * t₂ * (1 - t₁) := by
          have : 0 < 1 - t₁ := by linarith
          positivity
        linarith
    linarith
  have hgt2 : t₂ < s := by
    dsimp only [s, scPsiAsym]
    have h2 : 2 * t₂ - b < Real.sqrt (b ^ 2 + 4 * t₁ * t₂) := by
      by_cases hneg : 2 * t₂ - b ≤ 0
      · linarith
      · have hpos : 0 < 2 * t₂ - b := lt_of_not_ge hneg
        rw [← Real.sqrt_sq (le_of_lt hpos)]
        apply Real.sqrt_lt_sqrt (sq_nonneg _)
        have hfac : (b ^ 2 + 4 * t₁ * t₂) - (2 * t₂ - b) ^ 2 = 8 * t₁ * t₂ * (1 - t₂) := by
          dsimp only [b]; ring
        have hprod : 0 < 8 * t₁ * t₂ * (1 - t₂) := by
          have : 0 < 1 - t₂ := by linarith
          positivity
        linarith
    linarith
  exact ⟨hgt1, hgt2, hlt1⟩

/-- Symmetric specialization: `scPsiAsym t t = scPsiSym t` for `0 < t`. -/
theorem scPsiAsym_self {t : ℝ} (ht : 0 < t) : scPsiAsym t t = scPsiSym t := by
  unfold scPsiAsym scPsiSym
  dsimp only
  have h1 : (t + t - 2 * t * t) ^ 2 + 4 * t * t = (2 * t) ^ 2 * (2 - 2 * t + t ^ 2) := by ring
  rw [h1, Real.sqrt_mul (sq_nonneg (2 * t)), Real.sqrt_sq (by linarith)]
  ring

/-- **THEOREM 1a (Exact 7-Weight Zero-Remainder Asymmetric Strongly-Convex `s-Join` Identity):**
    For *any* vectors `x₀, x₁, x₃, z ∈ E`, *any* `(f, g)`, and *any* `q, t₁, s` satisfying
    `t₂ = s(s - t₁)/(s + t₁ - 2 s t₁)` (root-free rationalization of `s = scPsiAsym t₁ t₂`),
    `U_{q, s}(x₀, x₃; z)` decomposes **identically** with **zero remainder** into four `U` terms
    and three `scDefect` terms! -/
theorem sc_univ_sjoin_asym_identity (f : E → ℝ) (g : E → E) (q t₁ s : ℝ)
    (hq0 : q ≠ 0) (hq1 : q ≠ 1) (ht₁1 : t₁ ≠ 1) (hs1 : s ≠ 1)
    (ht₁q : t₁ ≠ q) (hsq : s ≠ q) (hst₁ : s ≠ t₁) (hst₁p : s + t₁ ≠ 0)
    (hden : s + t₁ - 2 * s * t₁ ≠ 0)
    (ht₂q : s * (s - t₁) / (s + t₁ - 2 * s * t₁) ≠ q)
    (ht₂1 : s * (s - t₁) / (s + t₁ - 2 * s * t₁) ≠ 1)
    (x₀ x₁ x₃ z : E) :
    let t₂ := s * (s - t₁) / (s + t₁ - 2 * s * t₁)
    let a := scSJoinBridgeStep q t₁ s
    let x₂ := x₁ - a • g x₁
    let w₀ := (t₁ - q) * (1 - s) / ((s - q) * (1 - t₁))
    let w₁ := (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) / ((s - q) * (s + t₁ - 2 * s * t₁))
    let w₂ := 2 * s * t₁ * (1 - s) * (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) /
              ((s - q) * (s - t₁) ^ 2 * (s + t₁ - 2 * s * t₁))
    let w₃ := 2 * s * t₁ * (1 - t₁) * (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) /
              ((s - q) * (s - t₁) ^ 2 * (s + t₁ - 2 * s * t₁))
    let w₅ := 2 * q * s * t₁ * (1 - s) / ((s - q) * (s - t₁) ^ 2)
    let w₆ := 2 * s * t₁ ^ 2 * (1 - s) / ((s - q) * (s - t₁) * (s + t₁ - 2 * s * t₁))
    let w₇ := (1 - s) * (q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁)) /
              ((s - q) * (1 - t₁) * (s + t₁ - 2 * s * t₁))
    scUnivFunctional f g q s x₀ x₃ z =
      w₀ * scUnivFunctional f g q t₁ x₀ x₁ z +
      w₁ * scUnivFunctional f g q t₂ x₂ x₃ z +
      w₂ * scUnivFunctional f g q t₂ x₂ x₃ x₁ +
      w₃ * scUnivFunctional f g q t₂ x₂ x₃ x₃ +
      w₅ * scDefect f g q x₃ x₁ +
      w₆ * scDefect f g q x₁ x₃ +
      w₇ * scDefect f g q x₁ z := by
  intro t₂ a x₂ w₀ w₁ w₂ w₃ w₅ w₆ w₇
  unfold scUnivFunctional scDefect
  set u₀ : E := x₀ - z
  set u₁ : E := x₁ - z
  set u₃ : E := x₃ - z
  set g₁ : E := g x₁
  set g₃ : E := g x₃
  set gz : E := g z
  have hx₂z : x₂ - z = u₁ - a • g₁ := by dsimp only [x₂, u₁, g₁]; abel
  have hx₂x₁ : x₂ - x₁ = -(a • g₁) := by dsimp only [x₂, g₁]; abel
  have hx₂x₃ : x₂ - x₃ = u₁ - u₃ - a • g₁ := by dsimp only [x₂, u₁, u₃, g₁]; abel
  have hx₃x₁ : x₃ - x₁ = u₃ - u₁ := by dsimp only [u₁, u₃]; abel
  have hx₁x₃ : x₁ - x₃ = u₁ - u₃ := by dsimp only [u₁, u₃]; abel
  have hzx₁ : z - x₁ = -u₁ := by dsimp only [u₁]; abel
  have hx₃x₃ : x₃ - x₃ = (0 : E) := sub_self x₃
  rw [hx₂z, hx₂x₁, hx₂x₃, hx₃x₁, hx₁x₃, hzx₁, hx₃x₃]
  simp only [norm_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero,
    inner_zero_left, sub_zero, ← real_inner_self_eq_norm_sq,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [
    real_inner_comm u₁ u₃, real_inner_comm u₁ g₁, real_inner_comm u₁ g₃, real_inner_comm u₁ gz,
    real_inner_comm u₃ g₁, real_inner_comm u₃ g₃, real_inner_comm u₃ gz,
    real_inner_comm g₁ g₃, real_inner_comm g₁ gz]
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  have h1mt₁ : (1 - t₁ : ℝ) ≠ 0 := sub_ne_zero.mpr ht₁1.symm
  have h1ms : (1 - s : ℝ) ≠ 0 := sub_ne_zero.mpr hs1.symm
  have ht₁mq : (t₁ - q : ℝ) ≠ 0 := sub_ne_zero.mpr ht₁q
  have hsmq : (s - q : ℝ) ≠ 0 := sub_ne_zero.mpr hsq
  have hsmt₁ : (s - t₁ : ℝ) ≠ 0 := sub_ne_zero.mpr hst₁
  set d_den := s + t₁ - 2 * s * t₁
  set d_num := s * (s - t₁) - q * d_den
  have ht2_dd : t₂ = s * (s - t₁) / d_den := rfl
  have hd_num : d_num ≠ 0 := by
    intro h
    apply ht₂q
    dsimp only [t₂, d_num, d_den] at h ⊢
    rw [div_eq_iff hden]; linarith
  have ht₂_sub_q : t₂ - q = d_num / d_den := by
    rw [ht2_dd]; field_simp; dsimp only [d_num, d_den]; ring
  have h1_sub_t₂ : 1 - t₂ = (1 - s) * (s + t₁) / d_den := by
    rw [ht2_dd]; field_simp; dsimp only [d_den]; ring
  set al_s := q * (1 - s) / (2 * (1 - q) * (s - q))
  set ale_s := q / (2 * (s - q))
  set be_s := s / (2 * q * (1 - s))
  set al_1 := q * (1 - t₁) / (2 * (1 - q) * (t₁ - q))
  set ale_1 := q / (2 * (t₁ - q))
  set be_1 := t₁ / (2 * q * (1 - t₁))
  set al_2 := q * (1 - t₂) / (2 * (1 - q) * (t₂ - q))
  set ale_2 := q / (2 * (t₂ - q))
  set be_2 := t₂ / (2 * q * (1 - t₂))
  set invq := 1 / (2 * (1 - q))
  have hw1_dd : w₁ = d_num / ((s - q) * d_den) := rfl
  have hw2_dd : w₂ = 2 * s * t₁ * (1 - s) * d_num / ((s - q) * (s - t₁) ^ 2 * d_den) := rfl
  have hw3_dd : w₃ = 2 * s * t₁ * (1 - t₁) * d_num / ((s - q) * (s - t₁) ^ 2 * d_den) := rfl
  have hw6_dd : w₆ = 2 * s * t₁ ^ 2 * (1 - s) / ((s - q) * (s - t₁) * d_den) := rfl
  have hw7_dd : w₇ = (1 - s) * (q * d_den + t₁ * (s - t₁)) / ((s - q) * (1 - t₁) * d_den) := rfl
  have ha_dd : a = (q * d_den + t₁ * (s - t₁)) / (q * (s + t₁) * (1 - t₁)) := rfl
  have hal_2 : al_2 = q * (1 - s) * (s + t₁) / (2 * (1 - q) * d_num) := by
    dsimp only [al_2]; rw [h1_sub_t₂, ht₂_sub_q]; field_simp
  have hale_2 : ale_2 = q * d_den / (2 * d_num) := by
    dsimp only [ale_2]; rw [ht₂_sub_q]; field_simp
  have hbe_2 : be_2 = s * (s - t₁) / (2 * q * (1 - s) * (s + t₁)) := by
    dsimp only [be_2]; rw [h1_sub_t₂, ht2_dd]; field_simp
  have hc_u0 : al_s - al_1 * w₀ = 0 := by
    dsimp only [al_s, al_1, w₀]; field_simp; ring
  have hc_u3gz : ale_2 * w₁ - ale_s = 0 := by
    rw [hale_2, hw1_dd]; dsimp only [ale_s]; field_simp; ring
  have hc_fz : w₀ + w₁ + w₇ - 1 = 0 := by
    rw [hw1_dd, hw7_dd]; dsimp only [w₀]; field_simp; dsimp only [d_num, d_den]; ring
  have hc_f1 : w₀ - w₂ - w₅ + w₆ + w₇ = 0 := by
    rw [hw2_dd, hw6_dd, hw7_dd]; dsimp only [w₀, w₅]; field_simp; dsimp only [d_num, d_den]; ring
  have hc_u1gz : -al_2 * w₁ + ale_1 * w₀ + invq * q * w₇ = 0 := by
    rw [hal_2, hw1_dd, hw7_dd]; dsimp only [ale_1, invq, w₀]; field_simp; dsimp only [d_den]; ring
  have hc_u1u3 : -al_2 * w₃ + ale_2 * w₂ + invq * q * (w₅ + w₆) = 0 := by
    rw [hal_2, hale_2, hw2_dd, hw3_dd, hw6_dd]; dsimp only [invq, w₅]; field_simp; dsimp only [d_den]; ring
  have hc_u3g3 : 2 * al_2 * w₃ - 2 * invq * q * (w₅ + w₆) - w₅ = 0 := by
    rw [hal_2, hw3_dd, hw6_dd]; dsimp only [invq, w₅]; field_simp; dsimp only [d_den]; ring
  have hc_g1g3 : a * al_2 * w₃ - invq * (w₅ + w₆) = 0 := by
    rw [ha_dd, hal_2, hw3_dd, hw6_dd]; dsimp only [invq, w₅]; field_simp; dsimp only [d_den]; ring
  have hc_g1gz : a * al_2 * w₁ - invq * w₇ = 0 := by
    rw [ha_dd, hal_2, hw1_dd, hw7_dd]; dsimp only [invq]; field_simp; ring
  have hc_u3g1 : -2 * a * al_2 * w₃ + 2 * ale_2 * w₂ + 2 * invq * q * (w₅ + w₆) + w₆ = 0 := by
    rw [ha_dd, hal_2, hale_2, hw2_dd, hw3_dd, hw6_dd]; dsimp only [invq, w₅]
    field_simp; dsimp only [d_den]; ring
  have hc_u1g1 : 2 * a * al_2 * (w₁ + w₃) - 2 * ale_2 * w₂ - 2 * invq * q * (w₅ + w₆ + w₇) - w₆ - w₇ = 0 := by
    rw [ha_dd, hal_2, hale_2, hw1_dd, hw2_dd, hw3_dd, hw6_dd, hw7_dd]; dsimp only [invq, w₅]
    field_simp; dsimp only [d_den]; ring
  have hc_g1sq : -(a ^ 2) * al_2 * (w₁ + w₂ + w₃) + 2 * a * al_2 * w₂ + be_1 * w₀ +
      invq * (w₂ + w₅ + w₆ + w₇) = 0 := by
    rw [ha_dd, hal_2, hw1_dd, hw2_dd, hw3_dd, hw6_dd, hw7_dd]; dsimp only [be_1, invq, w₀, w₅]
    field_simp; dsimp only [d_num, d_den]; ring
  have hc_g3sq : be_2 * (w₁ + w₂ + w₃) - be_s + invq * (w₃ + w₅ + w₆) = 0 := by
    rw [hbe_2, hw1_dd, hw2_dd, hw3_dd, hw6_dd]; dsimp only [be_s, invq, w₅]
    field_simp; dsimp only [d_num, d_den]; ring
  have h2al_s : q * (1 - s) / ((1 - q) * (s - q)) = 2 * al_s := by dsimp only [al_s]; field_simp
  have h2ale_s : q / (s - q) = 2 * ale_s := by dsimp only [ale_s]; field_simp
  have h2al_1 : q * (1 - t₁) / ((1 - q) * (t₁ - q)) = 2 * al_1 := by dsimp only [al_1]; field_simp
  have h2ale_1 : q / (t₁ - q) = 2 * ale_1 := by dsimp only [ale_1]; field_simp
  have h2al_2 : q * (1 - t₂) / ((1 - q) * (t₂ - q)) = 2 * al_2 := by
    dsimp only [al_2]; have ht₂mq : t₂ - q ≠ 0 := sub_ne_zero.mpr ht₂q; field_simp
  have h2ale_2 : q / (t₂ - q) = 2 * ale_2 := by
    dsimp only [ale_2]; have ht₂mq : t₂ - q ≠ 0 := sub_ne_zero.mpr ht₂q; field_simp
  rw [h2al_s, h2ale_s, h2al_1, h2ale_1, h2al_2, h2ale_2]
  rw [← sub_eq_zero]
  calc _ =
      (al_s - al_1 * w₀) * (⟪u₀, u₀⟫ + 2 * ⟪u₀, gz⟫) +
      (-al_2 * w₁ + ale_1 * w₀ + invq * q * w₇) * (⟪u₁, u₁⟫ + 2 * ⟪u₁, gz⟫) +
      (-al_2 * w₃ + ale_2 * w₂ + invq * q * (w₅ + w₆)) * (⟪u₁, u₁⟫ - 2 * ⟪u₁, u₃⟫ + ⟪u₃, u₃⟫) +
      (ale_2 * w₁ - ale_s) * (⟪u₃, u₃⟫ + 2 * ⟪u₃, gz⟫) +
      (2 * a * al_2 * (w₁ + w₃) - 2 * ale_2 * w₂ - 2 * invq * q * (w₅ + w₆ + w₇) - w₆ - w₇) * ⟪u₁, g₁⟫ +
      (-2 * a * al_2 * w₃ + 2 * ale_2 * w₂ + 2 * invq * q * (w₅ + w₆) + w₆) * ⟪u₃, g₁⟫ +
      (2 * al_2 * w₃ - 2 * invq * q * (w₅ + w₆) - w₅) * (⟪u₃, g₃⟫ - ⟪u₁, g₃⟫) +
      2 * (a * al_2 * w₃ - invq * (w₅ + w₆)) * ⟪g₁, g₃⟫ +
      2 * (a * al_2 * w₁ - invq * w₇) * ⟪g₁, gz⟫ +
      (-(a ^ 2) * al_2 * (w₁ + w₂ + w₃) + 2 * a * al_2 * w₂ + be_1 * w₀ + invq * (w₂ + w₅ + w₆ + w₇)) * ⟪g₁, g₁⟫ +
      (be_2 * (w₁ + w₂ + w₃) - be_s + invq * (w₃ + w₅ + w₆)) * ⟪g₃, g₃⟫ +
      (w₀ + w₁ + w₇ - 1) * (invq * ⟪gz, gz⟫ - f z + f x₃) +
      (w₀ - w₂ - w₅ + w₆ + w₇) * (f x₁ - f x₃) := by ring
    _ = 0 := by
      rw [hc_u0, hc_u1gz, hc_u1u3, hc_u3gz, hc_u1g1, hc_u3g1, hc_u3g3,
        hc_g1g3, hc_g1gz, hc_g1sq, hc_g3sq, hc_fz, hc_f1]
      ring

/-- **THEOREM 1 (Asymmetric Strongly-Convex Operator `s-Join` Theorem):**
    For *any* `(f, g) ∈ F_{q, 1}(E)` (`0 < q < 1`) and *any* two `SCUnivComposable` operators
    `T₁, T₂ : E → E` with rates `t₁, t₂ ∈ (q, 1)`, their bridged composition
    `scBridgeMap g T₁ T₂ (scSJoinBridgeStep q t₁ (scPsiAsym t₁ t₂))` is `SCUnivComposable` at
    rate `s = scPsiAsym t₁ t₂ ∈ (max t₁ t₂, 1)`. -/
theorem sc_univ_sjoin_asym {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {q t₁ t₂ : ℝ}
    (hconv : IsStronglyConvexSmooth f g q)
    (hT₁ : SCUnivComposable f g q T₁ t₁) (hT₂ : SCUnivComposable f g q T₂ t₂)
    (hq0 : 0 < q) (hqt₁ : q < t₁) (ht₁1 : t₁ < 1) (hqt₂ : q < t₂) (ht₂1 : t₂ < 1) :
    let s := scPsiAsym t₁ t₂
    SCUnivComposable f g q (scBridgeMap g T₁ T₂ (scSJoinBridgeStep q t₁ s)) s := by
  intro s x₀ z
  unfold scBridgeMap
  set x₁ := T₁ x₀
  set x₂ := x₁ - scSJoinBridgeStep q t₁ s • g x₁
  set x₃ := T₂ x₂
  have ht₁0 : 0 < t₁ := lt_trans hq0 hqt₁
  have ht₂0 : 0 < t₂ := lt_trans hq0 hqt₂
  have hq1 : q < 1 := lt_trans hqt₁ ht₁1
  obtain ⟨hst₁, hst₂, hs1⟩ := scPsiAsym_bounds ht₁0 ht₁1 ht₂0 ht₂1
  have hsq : q < s := lt_trans hqt₁ hst₁
  have hs0 : 0 < s := lt_trans hq0 hsq
  have hden_pos : 0 < s + t₁ - 2 * s * t₁ := by nlinarith
  have ht₂_eq : t₂ = s * (s - t₁) / (s + t₁ - 2 * s * t₁) := by
    have hpoly : s ^ 2 - (t₁ + t₂ - 2 * t₁ * t₂) * s - t₁ * t₂ = 0 := scPsiAsym_sq t₁ t₂ ht₁0 ht₂0
    rw [eq_div_iff (ne_of_gt hden_pos)]
    linarith
  have hnum_pos : 0 < s * (s - t₁) - q * (s + t₁ - 2 * s * t₁) := by
    have h1 : s * (s - t₁) = t₂ * (s + t₁ - 2 * s * t₁) := by
      rw [ht₂_eq, div_mul_cancel₀ _ (ne_of_gt hden_pos)]
    nlinarith
  rw [sc_univ_sjoin_asym_identity f g q t₁ s
        (ne_of_gt hq0) (ne_of_lt hq1) (ne_of_lt ht₁1) (ne_of_lt hs1)
        (ne_of_gt hqt₁) (ne_of_gt hsq) (ne_of_gt hst₁) (by linarith)
        (ne_of_gt hden_pos) (by rw [← ht₂_eq]; exact ne_of_gt hqt₂)
        (by rw [← ht₂_eq]; exact ne_of_lt ht₂1) x₀ x₁ x₃ z]
  rw [← ht₂_eq]
  have hw₀ : 0 ≤ (t₁ - q) * (1 - s) / ((s - q) * (1 - t₁)) := by
    apply div_nonneg <;> nlinarith
  have hw₁ : 0 ≤ (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) / ((s - q) * (s + t₁ - 2 * s * t₁)) := by
    apply div_nonneg (le_of_lt hnum_pos); positivity
  have hw₂ : 0 ≤ 2 * s * t₁ * (1 - s) * (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) /
      ((s - q) * (s - t₁) ^ 2 * (s + t₁ - 2 * s * t₁)) := by
    apply div_nonneg
    · have : 0 < 1 - s := by linarith
      positivity
    · have : 0 < s - q := by linarith
      have : 0 < s - t₁ := by linarith
      positivity
  have hw₃ : 0 ≤ 2 * s * t₁ * (1 - t₁) * (s * (s - t₁) - q * (s + t₁ - 2 * s * t₁)) /
      ((s - q) * (s - t₁) ^ 2 * (s + t₁ - 2 * s * t₁)) := by
    apply div_nonneg
    · have : 0 < 1 - t₁ := by linarith
      positivity
    · have : 0 < s - q := by linarith
      have : 0 < s - t₁ := by linarith
      positivity
  have hw₅ : 0 ≤ 2 * q * s * t₁ * (1 - s) / ((s - q) * (s - t₁) ^ 2) := by
    apply div_nonneg
    · have : 0 < 1 - s := by linarith
      positivity
    · have : 0 < s - q := by linarith
      have : 0 < s - t₁ := by linarith
      positivity
  have hw₆ : 0 ≤ 2 * s * t₁ ^ 2 * (1 - s) / ((s - q) * (s - t₁) * (s + t₁ - 2 * s * t₁)) := by
    apply div_nonneg
    · have : 0 < 1 - s := by linarith
      positivity
    · have : 0 < s - q := by linarith
      have : 0 < s - t₁ := by linarith
      positivity
  have hw₇ : 0 ≤ (1 - s) * (q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁)) /
      ((s - q) * (1 - t₁) * (s + t₁ - 2 * s * t₁)) := by
    apply div_nonneg
    · have : 0 < 1 - s := by linarith
      have : 0 < s - t₁ := by linarith
      positivity
    · have : 0 < s - q := by linarith
      have : 0 < 1 - t₁ := by linarith
      positivity
  have hU0 : 0 ≤ scUnivFunctional f g q t₁ x₀ x₁ z := hT₁ x₀ z
  have hU1 : 0 ≤ scUnivFunctional f g q t₂ x₂ x₃ z := hT₂ x₂ z
  have hU2 : 0 ≤ scUnivFunctional f g q t₂ x₂ x₃ x₁ := hT₂ x₂ x₁
  have hU3 : 0 ≤ scUnivFunctional f g q t₂ x₂ x₃ x₃ := hT₂ x₂ x₃
  have hI5 : 0 ≤ scDefect f g q x₃ x₁ := hconv x₃ x₁
  have hI6 : 0 ≤ scDefect f g q x₁ x₃ := hconv x₁ x₃
  have hI7 : 0 ≤ scDefect f g q x₁ z := hconv x₁ z
  nlinarith [mul_nonneg hw₀ hU0, mul_nonneg hw₁ hU1, mul_nonneg hw₂ hU2, mul_nonneg hw₃ hU3,
    mul_nonneg hw₅ hI5, mul_nonneg hw₆ hI6, mul_nonneg hw₇ hI7]

/-- Symmetric strongly-convex `s-Join` doubling corollary (`t₁ = t₂ = t ↦ scPsiSym t`). -/
theorem sc_univ_sjoin_sym {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {q t : ℝ}
    (hconv : IsStronglyConvexSmooth f g q)
    (hT₁ : SCUnivComposable f g q T₁ t) (hT₂ : SCUnivComposable f g q T₂ t)
    (hq0 : 0 < q) (hqt : q < t) (ht1 : t < 1) :
    SCUnivComposable f g q (scBridgeMap g T₁ T₂ (scSJoinBridgeStep q t (scPsiSym t))) (scPsiSym t) := by
  have ht0 : 0 < t := lt_trans hq0 hqt
  have hsym := sc_univ_sjoin_asym hconv hT₁ hT₂ hq0 hqt ht1 hqt ht1
  simpa [scPsiAsym_self ht0] using hsym

/-- Iterated strongly-convex Silver rate `scPsiIter t₀ k = ψ^[k](t₀)`. -/
noncomputable def scPsiIter (t₀ : ℝ) : ℕ → ℝ
  | 0 => t₀
  | k + 1 => scPsiSym (scPsiIter t₀ k)

/-- Iterated strongly-convex recursive `s-Join` tree operator (`k` doublings from base `T₀`). -/
noncomputable def scIteratedSJoin (g : E → E) (q t₀ : ℝ) (T₀ : E → E) : ℕ → (E → E)
  | 0 => T₀
  | k + 1 =>
    let Tk := scIteratedSJoin g q t₀ T₀ k
    let tk := scPsiIter t₀ k
    scBridgeMap g Tk Tk (scSJoinBridgeStep q tk (scPsiSym tk))

/-- Bounds preservation for `scPsiIter`: if `0 < q < t₀ < 1`, then `q < scPsiIter t₀ k < 1` for all `k`. -/
theorem scPsiIter_bounds {q t₀ : ℝ} (hq0 : 0 < q) (hqt₀ : q < t₀) (ht₀1 : t₀ < 1) :
    ∀ k : ℕ, q < scPsiIter t₀ k ∧ scPsiIter t₀ k < 1
  | 0 => ⟨hqt₀, ht₀1⟩
  | k + 1 => by
    obtain ⟨hqk, hk1⟩ := scPsiIter_bounds hq0 hqt₀ ht₀1 k
    have hk0 : 0 < scPsiIter t₀ k := lt_trans hq0 hqk
    obtain ⟨hgt, _, hlt1⟩ := scPsiAsym_bounds hk0 hk1 hk0 hk1
    rw [scPsiAsym_self hk0] at hgt hlt1
    exact ⟨lt_trans hqk hgt, hlt1⟩

/-- Strict monotonicity of `scPsiSym` on `(0, 1)`. -/
theorem scPsiSym_strictMono {a b : ℝ} (ha0 : 0 < a) (hab : a < b) (hb1 : b < 1) :
    scPsiSym a < scPsiSym b := by
  have ha1 : a < 1 := lt_trans hab hb1
  have hb0 : 0 < b := lt_trans ha0 hab
  set sa := scPsiSym a
  set sb := scPsiSym b
  have hsa_eq : sa ^ 2 - 2 * a * (1 - a) * sa - a ^ 2 = 0 := by
    have h := scPsiAsym_sq a a ha0 ha0
    rw [scPsiAsym_self ha0] at h
    linarith
  have hsb_eq : sb ^ 2 - 2 * b * (1 - b) * sb - b ^ 2 = 0 := by
    have h := scPsiAsym_sq b b hb0 hb0
    rw [scPsiAsym_self hb0] at h
    linarith
  obtain ⟨hsa_gt, _, hsa_lt1⟩ := scPsiAsym_bounds ha0 ha1 ha0 ha1
  rw [scPsiAsym_self ha0] at hsa_gt hsa_lt1
  obtain ⟨hsb_gt, _, hsb_lt1⟩ := scPsiAsym_bounds hb0 hb1 hb0 hb1
  rw [scPsiAsym_self hb0] at hsb_gt hsb_lt1
  have hdiff : (sb - sa) * (sb + sa - 2 * b * (1 - b)) =
      (b - a) * (2 * (1 - a - b) * sa + (a + b)) := by
    linear_combination hsb_eq - hsa_eq
  have hrhs : 0 < (b - a) * (2 * (1 - a - b) * sa + (a + b)) := by
    have h1 : 0 < b - a := by linarith
    have h2 : 0 < 2 * (1 - a - b) * sa + (a + b) := by
      -- Since 0 < sa < 1 and a, b < 1: 2*(1-a-b)*sa + (a+b) = 2*sa*(1-a) + (a+b)*(1-2*sa) ...
      -- Better: 2*(1-a-b)*sa + (a+b) = 2*(1-sa)*(a+b)/2 + ... wait:
      -- Check identity: 2*(1-a-b)*sa + (a+b) = (1 - sa)*(a + b) + sa*(2 - a - b) > 0!
      have hid : 2 * (1 - a - b) * sa + (a + b) = (1 - sa) * (a + b) + sa * (2 - a - b) := by ring
      rw [hid]
      have h1ms : 0 < 1 - sa := by linarith
      have hsa0 : 0 < sa := lt_trans ha0 hsa_gt
      have h2mab : 0 < 2 - a - b := by linarith
      positivity
    exact mul_pos h1 h2
  have hfac : 0 < sb + sa - 2 * b * (1 - b) := by
    -- From hsb_eq: sb^2 = 2*b*(1-b)*sb + b^2 => sb > 2*b*(1-b) since sb > 0 and b^2 > 0!
    have hsb_pos : 0 < sb := lt_trans hb0 hsb_gt
    have hsb_gt2 : 2 * b * (1 - b) < sb := by nlinarith [hsb_eq]
    have hsa_pos : 0 < sa := lt_trans ha0 hsa_gt
    linarith
  nlinarith [hdiff, hrhs, hfac]

/-- Iterated strict dominance: if `0 < t₁ < t₂ < 1`, then `scPsiIter t₁ k < scPsiIter t₂ k` for all `k`. -/
theorem scPsiIter_strictMono {t₁ t₂ : ℝ} (ht₁0 : 0 < t₁) (h12 : t₁ < t₂) (ht₂1 : t₂ < 1) :
    ∀ k : ℕ, scPsiIter t₁ k < scPsiIter t₂ k
  | 0 => h12
  | k + 1 => by
    have ih := scPsiIter_strictMono ht₁0 h12 ht₂1 k
    have h1b := scPsiIter_bounds (div_pos ht₁0 (by norm_num : (0 : ℝ) < 2)) (by linarith) (lt_trans h12 ht₂1) k
    have h2b := scPsiIter_bounds (div_pos (lt_trans ht₁0 h12) (by norm_num : (0 : ℝ) < 2)) (by linarith) ht₂1 k
    exact scPsiSym_strictMono (by linarith [h1b.1]) ih h2b.2

/-- **All-$k$ Strongly-Convex Fractal Tree Theorem:**
    For *any* `(f, g) ∈ F_{q, 1}(E)` and *any* base block `T₀` satisfying `SCUnivComposable f g q T₀ t₀`
    (`0 < q < t₀ < 1`), the `k`-fold recursive tree `scIteratedSJoin g q t₀ T₀ k` is
    `SCUnivComposable` at rate `scPsiIter t₀ k` for **every** `k ∈ ℕ`. -/
theorem sc_univ_iterated {f : E → ℝ} {g : E → E} {T₀ : E → E} {q t₀ : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hT₀ : SCUnivComposable f g q T₀ t₀)
    (hq0 : 0 < q) (hqt₀ : q < t₀) (ht₀1 : t₀ < 1) :
    ∀ k : ℕ, SCUnivComposable f g q (scIteratedSJoin g q t₀ T₀ k) (scPsiIter t₀ k)
  | 0 => hT₀
  | k + 1 => by
    have ih := sc_univ_iterated hconv hT₀ hq0 hqt₀ ht₀1 k
    obtain ⟨hqk, hk1⟩ := scPsiIter_bounds hq0 hqt₀ ht₀1 k
    exact sc_univ_sjoin_sym hconv ih ih hq0 hqk hk1

/-- **Exact 3-Weight Zero-Remainder 1-Step Silver GD Base Block (`m = 1`, rate `scPsiSym q`):**
    Grounds Altschuler–Parrilo's (2025a) Strongly-Convex Silver GD hierarchy at `m = 1` with step
    `γ₁(q) = (√(2 - 2q + q²) - q) / (1 - q)`. -/
noncomputable def gd1SilverStep (q : ℝ) : ℝ :=
  (Real.sqrt (2 - 2 * q + q ^ 2) - q) / (1 - q)

theorem gd1_sc_univ_composable {f : E → ℝ} {g : E → E} {q : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hq0 : 0 < q) (hq1 : q < 1) :
    SCUnivComposable f g q (fun x => x - gd1SilverStep q • g x) (scPsiSym q) := by
  intro x₀ z
  set x₁ : E := x₀ - gd1SilverStep q • g x₀
  set r : ℝ := Real.sqrt (2 - 2 * q + q ^ 2)
  have hdisc : 0 < 2 - 2 * q + q ^ 2 := by nlinarith
  have hr2 : r ^ 2 = 2 - 2 * q + q ^ 2 := Real.sq_sqrt (le_of_lt hdisc)
  have hr_gt : 1 < r := by
    rw [← Real.sqrt_one]
    exact Real.sqrt_lt_sqrt (by norm_num) (by nlinarith)
  have ht_eq : scPsiSym q = q * (1 - q + r) := rfl
  have h1mq : (1 - q : ℝ) ≠ 0 := by linarith
  have htq : scPsiSym q - q ≠ 0 := by rw [ht_eq]; nlinarith
  have h1mt : 1 - scPsiSym q ≠ 0 := by
    obtain ⟨_, _, hlt1⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hlt1; linarith
  set l₁₀ : ℝ := (r + q) / (2 * (1 - q))
  have hid : scUnivFunctional f g q (scPsiSym q) x₀ x₁ z =
      scDefect f g q x₀ z + (1 + l₁₀) * scDefect f g q x₁ x₀ + l₁₀ * scDefect f g q x₀ x₁ := by
    unfold scUnivFunctional scDefect
    set u₀ : E := x₀ - z
    set g₀ : E := g x₀
    set g₁ : E := g x₁
    set gz : E := g z
    set γ : ℝ := gd1SilverStep q
    have hx₁z : x₁ - z = u₀ - γ • g₀ := by dsimp only [x₁, u₀, g₀, γ]; abel
    have hzx₀ : z - x₀ = -u₀ := by dsimp only [u₀]; abel
    have hx₀x₁ : x₀ - x₁ = γ • g₀ := by dsimp only [x₁, g₀, γ]; abel
    have hx₁x₀ : x₁ - x₀ = -(γ • g₀) := by dsimp only [x₁, g₀, γ]; abel
    rw [hx₁z, hzx₀, hx₀x₁, hx₁x₀]
    simp only [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right,
      inner_neg_left, inner_neg_right, real_inner_smul_left, real_inner_smul_right]
    simp only [real_inner_comm u₀ g₀, real_inner_comm u₀ gz, real_inner_comm g₀ g₁, real_inner_comm g₀ gz]
    set t := scPsiSym q
    set al := q * (1 - t) / (2 * (1 - q) * (t - q))
    set ale := q / (2 * (t - q))
    set be := t / (2 * q * (1 - t))
    set invq := 1 / (2 * (1 - q))
    have hq0' : q ≠ 0 := ne_of_gt hq0
    have hrq : r - q ≠ 0 := by linarith
    have ht_sub : t - q = q * (r - q) := by rw [ht_eq]; ring
    have h1mt' : 1 - t = 1 - q * (1 - q + r) := by rw [ht_eq]
    have h1mt_ne : 1 - q * (1 - q + r) ≠ 0 := by rw [← h1mt']; exact h1mt
    have h2al : q * (1 - t) / ((1 - q) * (t - q)) = 2 * al := by dsimp only [al]; field_simp
    have h2ale : q / (t - q) = 2 * ale := by dsimp only [ale]; field_simp
    have hc_u0 : al - ale + invq * q = 0 := by
      dsimp only [al, ale, invq]; field_simp; ring
    have hc_u0g0 : 2 * ale * γ - 1 - 2 * invq * q = 0 := by
      dsimp only [ale, γ, gd1SilverStep, invq]; rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl, ht_sub]
      field_simp; ring
    have hc_g0gz : 2 * ale * γ - 2 * invq = 0 := by
      dsimp only [ale, γ, gd1SilverStep, invq]; rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl, ht_sub]
      field_simp; ring
    have hr3 : r ^ 3 = r * (2 - 2 * q + q ^ 2) := by linear_combination r * hr2
    have hc_g1sq : -be + invq * (1 + 2 * l₁₀) = 0 := by
      dsimp only [be, invq, l₁₀]; rw [h1mt', ht_eq]
      field_simp; ring_nf; simp only [hr2]; ring
    have hc_g0g1 : -(1 + l₁₀) * (-γ) - (1 + 2 * l₁₀) * (2 * invq * (1 - q * γ)) = 0 := by
      dsimp only [l₁₀, γ, gd1SilverStep, invq]; rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl]
      field_simp; ring_nf; simp only [hr2]; ring
    have hc_g0sq : -ale * γ ^ 2 - l₁₀ * γ + invq * (1 + (1 + 2 * l₁₀) * (1 + q * γ ^ 2 - 2 * q * γ)) = 0 := by
      dsimp only [ale, γ, gd1SilverStep, l₁₀, invq]; rw [show Real.sqrt (2 - 2 * q + q ^ 2) = r from rfl, ht_sub]
      field_simp; ring_nf; simp only [hr3, hr2]; ring
    rw [h2al, h2ale]
    rw [← sub_eq_zero]
    calc _ =
        (al - ale + invq * q) * (⟪u₀, u₀⟫ + 2 * ⟪u₀, gz⟫) +
        (2 * ale * γ - 1 - 2 * invq * q) * ⟪u₀, g₀⟫ +
        (2 * ale * γ - 2 * invq) * ⟪g₀, gz⟫ +
        (-be + invq * (1 + 2 * l₁₀)) * ⟪g₁, g₁⟫ +
        (-(1 + l₁₀) * (-γ) - (1 + 2 * l₁₀) * (2 * invq * (1 - q * γ))) * ⟪g₀, g₁⟫ +
        (-ale * γ ^ 2 - l₁₀ * γ + invq * (1 + (1 + 2 * l₁₀) * (1 + q * γ ^ 2 - 2 * q * γ))) * ⟪g₀, g₀⟫ := by ring
      _ = 0 := by
        rw [hc_u0, hc_u0g0, hc_g0gz, hc_g1sq, hc_g0g1, hc_g0sq]
        ring
  rw [hid]
  have hl10_pos : 0 ≤ l₁₀ := by
    dsimp only [l₁₀]
    apply div_nonneg <;> linarith
  have hI0 : 0 ≤ scDefect f g q x₀ z := hconv x₀ z
  have hI1 : 0 ≤ scDefect f g q x₁ x₀ := hconv x₁ x₀
  have hI2 : 0 ≤ scDefect f g q x₀ x₁ := hconv x₀ x₁
  nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ 1 + l₁₀) hI1, mul_nonneg hl10_pos hI2]

/-- **THEOREM 2a (Exact 3-Weight Zero-Remainder Strongly-Convex 1-Step Closing):**
    Closing *any* `SCUnivComposable` operator `T` of rate `t ∈ (q, 1)` with gradient step
    `b(q, t) = (q + t) / (q * (1 + t))` certifies
    `‖T x₀ - b(q, t) • g (T x₀) - xstar‖² ≤ ((1 - t) / (1 + t))² * ‖x₀ - xstar‖²`. -/
noncomputable def scClosingStep (q t : ℝ) : ℝ := (q + t) / (q * (1 + t))

theorem sc_univ_closing_identity (f : E → ℝ) (g : E → E) (q t : ℝ)
    (hq0 : q ≠ 0) (hq1 : q ≠ 1) (ht1 : t ≠ 1) (htq : t ≠ q) (htp : t + 1 ≠ 0)
    (x₀ x₁ xstar : E) (hg : g xstar = 0) :
    let x_out := x₁ - scClosingStep q t • g x₁
    let cf := 2 * (1 - q) * (t - q) * (1 - t) / (q * (t + 1) ^ 2)
    let lam₁ := 4 * t * (1 - q) / (q * (t + 1) ^ 2)
    let lam₂ := 2 * (1 - q) * (q + t + t ^ 2 - q * t) / (q * (t + 1) ^ 2)
    ((1 - t) / (1 + t)) ^ 2 * ‖x₀ - xstar‖ ^ 2 - ‖x_out - xstar‖ ^ 2 =
      cf * scUnivFunctional f g q t x₀ x₁ xstar +
      lam₁ * scDefect f g q xstar x₁ +
      lam₂ * scDefect f g q x₁ xstar := by
  intro x_out cf lam₁ lam₂
  unfold scUnivFunctional scDefect
  set u₀ : E := x₀ - xstar
  set u₁ : E := x₁ - xstar
  set g₁ : E := g x₁
  set b : ℝ := scClosingStep q t
  have hxout : x_out - xstar = u₁ - b • g₁ := by dsimp only [x_out, u₁, g₁, b]; abel
  have hxsx₁ : xstar - x₁ = -u₁ := by dsimp only [u₁]; abel
  rw [hxout, hxsx₁, hg]
  simp only [inner_zero_left, inner_zero_right, zero_sub, sub_zero, norm_neg, norm_zero,
    ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero,
    ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right, real_inner_comm u₁ g₁]
  dsimp only [b, scClosingStep, cf, lam₁, lam₂]
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  have h1mt : (1 - t : ℝ) ≠ 0 := sub_ne_zero.mpr ht1.symm
  have htq' : (t - q : ℝ) ≠ 0 := sub_ne_zero.mpr htq
  have h1pt : (1 + t : ℝ) ≠ 0 := by intro h; apply htp; linarith
  field_simp [hq0, h1mq, h1mt, htq', htp, h1pt]
  ring

theorem sc_univ_closing {f : E → ℝ} {g : E → E} {T : E → E} {q t : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hT : SCUnivComposable f g q T t)
    (hq0 : 0 < q) (hqt : q < t) (ht1 : t < 1)
    (x₀ xstar : E) (hg : g xstar = 0) :
    ‖T x₀ - scClosingStep q t • g (T x₀) - xstar‖ ^ 2 ≤
      ((1 - t) / (1 + t)) ^ 2 * ‖x₀ - xstar‖ ^ 2 := by
  have hq1 : q < 1 := lt_trans hqt ht1
  have ht0 : 0 < t := lt_trans hq0 hqt
  have htp : 0 < t + 1 := by linarith
  have hid := sc_univ_closing_identity f g q t (ne_of_gt hq0) (ne_of_lt hq1)
    (ne_of_lt ht1) (ne_of_gt hqt) (ne_of_gt htp) x₀ (T x₀) xstar hg
  have hcf : 0 ≤ 2 * (1 - q) * (t - q) * (1 - t) / (q * (t + 1) ^ 2) := by
    apply div_nonneg
    · have : 0 < 1 - q := by linarith
      have : 0 < t - q := by linarith
      have : 0 < 1 - t := by linarith
      positivity
    · positivity
  have hlam₁ : 0 ≤ 4 * t * (1 - q) / (q * (t + 1) ^ 2) := by
    apply div_nonneg
    · have : 0 < 1 - q := by linarith
      positivity
    · positivity
  have hlam₂ : 0 ≤ 2 * (1 - q) * (q + t + t ^ 2 - q * t) / (q * (t + 1) ^ 2) := by
    apply div_nonneg
    · have : 0 < 1 - q := by linarith
      have : 0 < q + t + t ^ 2 - q * t := by nlinarith
      positivity
    · positivity
  have hU : 0 ≤ scUnivFunctional f g q t x₀ (T x₀) xstar := hT x₀ xstar
  have hI1 : 0 ≤ scDefect f g q xstar (T x₀) := hconv xstar (T x₀)
  have hI2 : 0 ≤ scDefect f g q (T x₀) xstar := hconv (T x₀) xstar
  nlinarith [hid, mul_nonneg hcf hU, mul_nonneg hlam₁ hI1, mul_nonneg hlam₂ hI2]

/-- **THEOREM 2b & 2c UNIFIED (Exact 5-Weight Zero-Remainder 2-Step Heavy-Ball Closing `C₂(q, t)`):**
    In the root-free parameter `s = √((1 - t)² + 4 t / q) ≥ √((1 - t)² + 4) > 1 + t`
    (so `q = 4 t / (s² - (1 - t)²)` for all `0 < q ≤ t < 1`), define the 2-step Heavy-Ball closing:
      `x₂ = x₁ - γ₀ • g x₁`,
      `x₃ = x₂ + β₁ • (x₂ - x₁) - γ₁ • g x₂`.
    At `t = q` (`s² - (1 - t)² = 4`, so `c_u = 0`), this reduces identically to **Theorem 2b**:
    exact $N = 2$ ITEM-matching deterministic Heavy-Ball attaining Taylor–Drori's (2023) minimax
    first-order lower bound for every `q ∈ (0, 1)`. -/
noncomputable def c2ParamS (q t : ℝ) : ℝ := Real.sqrt ((1 - t) ^ 2 + 4 * t / q)

noncomputable def c2Gamma0 (t s : ℝ) : ℝ := (s - t + 1) / 2

noncomputable def c2Gamma1 (t s : ℝ) : ℝ :=
  (s - t + 1) * (s + t - 1) / (s * (1 + t) + 2 * t - t ^ 2 - 1)

noncomputable def c2Beta1 (t s : ℝ) : ℝ :=
  (s - t - 1) ^ 3 / (2 * (s - t + 1) * (s * (1 + t) + 2 * t - t ^ 2 - 1))

noncomputable def c2RateSqrt (t s : ℝ) : ℝ :=
  (1 - t) * (s - t - 1) / (s * (1 + t) + 2 * t - t ^ 2 - 1)

theorem sc_univ_c2_closing_identity (f : E → ℝ) (g : E → E) (t s : ℝ)
    (ht0 : t ≠ 0) (ht1 : t ≠ 1)
    (hD0 : s * (1 + t) + 2 * t - t ^ 2 - 1 ≠ 0)
    (hsm : s - t + 1 ≠ 0) (hsp : s + t - 1 ≠ 0)
    (h1mq : s ^ 2 - (1 - t) ^ 2 - 4 * t ≠ 0)
    (htq : s ^ 2 - (1 - t) ^ 2 - 4 ≠ 0)
    (x₀ x₁ xstar : E) (hg : g xstar = 0) :
    let q := 4 * t / (s ^ 2 - (1 - t) ^ 2)
    let x₂ := x₁ - c2Gamma0 t s • g x₁
    let x₃ := x₂ + c2Beta1 t s • (x₂ - x₁) - c2Gamma1 t s • g x₂
    let D := s * (1 + t) + 2 * t - t ^ 2 - 1
    let cu := (1 - t) * (s - t - 1) ^ 3 * (s + t + 1) * (s ^ 2 - (1 - t) ^ 2 - 4) /
              (2 * (s - t + 1) * (s + t - 1) * D ^ 2)
    let l01 := (s - t - 1) ^ 3 * (s + t + 1) / D ^ 2
    let l21 := 2 * (s - t - 1) * (s + t + 1) * (s * (1 + t) - t ^ 2 - 1) / D ^ 2
    let l20 := (s - t - 1) ^ 3 * (s + t + 1) * (s ^ 2 * (1 + t) - t ^ 3 + t ^ 2 - 3 * t + 3) /
               (2 * (s - t + 1) * (s + t - 1) * D ^ 2)
    (c2RateSqrt t s) ^ 2 * ‖x₀ - xstar‖ ^ 2 - ‖x₃ - xstar‖ ^ 2 =
      cu * scUnivFunctional f g q t x₀ x₁ xstar +
      l01 * scDefect f g q x₂ x₁ +
      (l01 + l21) * scDefect f g q xstar x₂ +
      l20 * scDefect f g q x₁ xstar +
      l21 * scDefect f g q x₂ xstar := by
  intro q x₂ x₃ D cu l01 l21 l20
  unfold scUnivFunctional scDefect
  set u₀ : E := x₀ - xstar
  set u₁ : E := x₁ - xstar
  set g₁ : E := g x₁
  set g₂ : E := g x₂
  set γ₀ : ℝ := c2Gamma0 t s
  set γ₁ : ℝ := c2Gamma1 t s
  set β₁ : ℝ := c2Beta1 t s
  set h₀ : ℝ := γ₀ * (1 + β₁)
  have hx₂xs : x₂ - xstar = u₁ - γ₀ • g₁ := by dsimp only [x₂, u₁, g₁, γ₀]; abel
  have hx₃xs : x₃ - xstar = u₁ - h₀ • g₁ - γ₁ • g₂ := by
    dsimp only [x₃, x₂, u₁, g₁, g₂, h₀, γ₀, γ₁, β₁]
    rw [show x₁ - γ₀ • g x₁ - x₁ = -(γ₀ • g x₁) by abel, smul_neg, smul_smul]
    module
  have hx₁x₂ : x₁ - x₂ = γ₀ • g₁ := by dsimp only [x₂, g₁, γ₀]; abel
  have hx₂x₁ : x₂ - x₁ = -(γ₀ • g₁) := by dsimp only [x₂, g₁, γ₀]; abel
  have hxsx₁ : xstar - x₁ = -u₁ := by dsimp only [u₁]; abel
  have hxsx₂ : xstar - x₂ = -(u₁ - γ₀ • g₁) := by dsimp only [x₂, u₁, g₁, γ₀]; abel
  rw [hx₂xs, hx₃xs, hx₁x₂, hx₂x₁, hxsx₁, hxsx₂, hg]
  simp only [inner_zero_left, inner_zero_right, zero_sub, sub_zero, norm_neg, norm_zero,
    ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero,
    ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [real_inner_comm u₁ g₁, real_inner_comm u₁ g₂, real_inner_comm g₁ g₂]
  set dq := s ^ 2 - (1 - t) ^ 2
  set d1mq := s ^ 2 - (1 - t) ^ 2 - 4 * t
  set dtq := s ^ 2 - (1 - t) ^ 2 - 4
  have hqden : dq ≠ 0 := by
    intro h
    have hfac : (s - t + 1) * (s + t - 1) = dq := by dsimp only [dq]; ring
    rcases mul_eq_zero.mp (hfac.trans h) with h1 | h2
    · exact hsm h1
    · exact hsp h2
  have hD_ne : D ≠ 0 := hD0
  have h1mt : (1 - t : ℝ) ≠ 0 := sub_ne_zero.mpr ht1.symm
  have hq_dq : q = 4 * t / dq := rfl
  have hcu_dtq : cu = (1 - t) * (s - t - 1) ^ 3 * (s + t + 1) * dtq /
      (2 * (s - t + 1) * (s + t - 1) * D ^ 2) := rfl
  have h1mq_eq : 1 - q = d1mq / dq := by
    rw [hq_dq]; field_simp; rfl
  have htq_eq : t - q = t * dtq / dq := by
    rw [hq_dq]; field_simp; rfl
  set al := q * (1 - t) / (2 * (1 - q) * (t - q))
  set ale := q / (2 * (t - q))
  set be := t / (2 * q * (1 - t))
  set invq := 1 / (2 * (1 - q))
  set tau := (c2RateSqrt t s) ^ 2
  have htau_eq : tau = ((1 - t) * (s - t - 1) / D) ^ 2 := rfl
  have hγ₁_eq : γ₁ = (s - t + 1) * (s + t - 1) / D := rfl
  have hβ₁_eq : β₁ = (s - t - 1) ^ 3 / (2 * (s - t + 1) * D) := rfl
  have hal_eq : al = 2 * (1 - t) * dq / (d1mq * dtq) := by
    dsimp only [al]; rw [h1mq_eq, htq_eq, hq_dq]; field_simp; ring
  have hale_eq : ale = 2 / dtq := by
    dsimp only [ale]; rw [htq_eq, hq_dq]; field_simp; ring
  have hbe_eq : be = dq / (8 * (1 - t)) := by
    dsimp only [be]; rw [hq_dq]; field_simp; ring
  have hinvq_eq : invq = dq / (2 * d1mq) := by
    dsimp only [invq]; rw [h1mq_eq]; field_simp
  have hinvqq_eq : invq * q = 2 * t / d1mq := by
    rw [hinvq_eq, hq_dq]; field_simp; ring
  have hc_u0 : tau - al * cu = 0 := by
    rw [htau_eq, hal_eq, hcu_dtq]; field_simp; dsimp only [dq, d1mq, dtq]; ring
  have hc_f1 : cu - l01 + l20 = 0 := by
    dsimp only [cu, l01, l20]; field_simp; ring
  have hc_u1 : ale * cu + invq * q * (l01 + l20 + 2 * l21) - 1 = 0 := by
    rw [hale_eq, hinvqq_eq, hcu_dtq]; dsimp only [l01, l20, l21]; field_simp; dsimp only [D, d1mq, dtq]; ring
  have hc_u1g1 : -2 * γ₀ * (invq * q) * (l01 + 2 * l21) + 2 * h₀ - 2 * (invq * q) * l20 - l20 = 0 := by
    rw [hinvqq_eq]; dsimp only [h₀]; rw [hβ₁_eq]; dsimp only [γ₀, c2Gamma0, l01, l20, l21]
    field_simp; dsimp only [D, d1mq]; ring
  have hc_u1g2 : 2 * γ₁ - 2 * (invq * q) * (l01 + 2 * l21) - l21 = 0 := by
    rw [hγ₁_eq, hinvqq_eq]; dsimp only [l01, l21]; field_simp; dsimp only [D, d1mq]; ring
  have hc_g1sq : be * cu + 2 * γ₀ ^ 2 * (invq * q) * (l01 + l21) - 2 * γ₀ * (invq * q) * l01 -
      h₀ ^ 2 + invq * (l01 + l20) = 0 := by
    rw [hbe_eq, hinvqq_eq, hinvq_eq, hcu_dtq]; dsimp only [h₀]; rw [hβ₁_eq]
    dsimp only [γ₀, c2Gamma0, l01, l20, l21]; field_simp; dsimp only [D, dq, d1mq, dtq]; ring
  have hc_g1g2 : 4 * γ₀ * (invq * q) * (l01 + l21) + γ₀ * (l01 + l21) - 2 * γ₁ * h₀ - 2 * invq * l01 = 0 := by
    rw [hγ₁_eq, hinvqq_eq, hinvq_eq]; dsimp only [h₀]; rw [hβ₁_eq]
    dsimp only [γ₀, c2Gamma0, l01, l21]; field_simp; dsimp only [D, dq, d1mq]; ring
  have hc_g2sq : -(γ₁ ^ 2) + 2 * invq * (l01 + l21) = 0 := by
    rw [hγ₁_eq, hinvq_eq]; dsimp only [l01, l21]; field_simp; dsimp only [D, dq, d1mq]; ring
  rw [← sub_eq_zero]
  calc _ =
      (tau - al * cu) * ⟪u₀, u₀⟫ +
      (ale * cu + invq * q * (l01 + l20 + 2 * l21) - 1) * ⟪u₁, u₁⟫ +
      (-2 * γ₀ * (invq * q) * (l01 + 2 * l21) + 2 * h₀ - 2 * (invq * q) * l20 - l20) * ⟪u₁, g₁⟫ +
      (2 * γ₁ - 2 * (invq * q) * (l01 + 2 * l21) - l21) * ⟪u₁, g₂⟫ +
      (be * cu + 2 * γ₀ ^ 2 * (invq * q) * (l01 + l21) - 2 * γ₀ * (invq * q) * l01 -
        h₀ ^ 2 + invq * (l01 + l20)) * ⟪g₁, g₁⟫ +
      (4 * γ₀ * (invq * q) * (l01 + l21) + γ₀ * (l01 + l21) - 2 * γ₁ * h₀ - 2 * invq * l01) * ⟪g₁, g₂⟫ +
      (-(γ₁ ^ 2) + 2 * invq * (l01 + l21)) * ⟪g₂, g₂⟫ +
      (cu - l01 + l20) * (f x₁ - f xstar) := by ring
    _ = 0 := by
      rw [hc_u0, hc_u1, hc_u1g1, hc_u1g2, hc_g1sq, hc_g1g2, hc_g2sq, hc_f1]
      ring

/-- **THEOREM 2c (`sc_univ_c2_closing`):**
    For *any* `(f, g) ∈ F_{q, 1}(E)` (`0 < q < t < 1`) and *any* `SCUnivComposable` operator `T`
    at rate `t`, closing with 2 Heavy-Ball steps `(c2Gamma0 t s, c2Gamma1 t s, c2Beta1 t s)` where
    `s = c2ParamS q t = √((1 - t)² + 4 t / q)` certifies
    `‖x₃ - xstar‖² ≤ (c2RateSqrt t s)² * ‖x₀ - xstar‖²`. -/
theorem sc_univ_c2_closing {f : E → ℝ} {g : E → E} {T : E → E} {q t : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hT : SCUnivComposable f g q T t)
    (hq0 : 0 < q) (hqt : q < t) (ht1 : t < 1)
    (x₀ xstar : E) (hg : g xstar = 0) :
    let s := c2ParamS q t
    let x₁ := T x₀
    let x₂ := x₁ - c2Gamma0 t s • g x₁
    let x₃ := x₂ + c2Beta1 t s • (x₂ - x₁) - c2Gamma1 t s • g x₂
    ‖x₃ - xstar‖ ^ 2 ≤ (c2RateSqrt t s) ^ 2 * ‖x₀ - xstar‖ ^ 2 := by
  intro s x₁ x₂ x₃
  have ht0 : 0 < t := lt_trans hq0 hqt
  have hq1 : q < 1 := lt_trans hqt ht1
  have hs_sq : s ^ 2 = (1 - t) ^ 2 + 4 * t / q := Real.sq_sqrt (by positivity)
  have hq_eq : q = 4 * t / (s ^ 2 - (1 - t) ^ 2) := by
    have hden : s ^ 2 - (1 - t) ^ 2 = 4 * t / q := by linarith
    rw [hden]; field_simp [ne_of_gt hq0, ne_of_gt ht0]
  have hs_gt : 1 + t < s := by
    have h1 : (1 + t) ^ 2 < (1 - t) ^ 2 + 4 * t / q := by
      have : 4 * t < 4 * t / q := by rw [lt_div_iff₀ hq0]; nlinarith
      nlinarith
    have hs0 : 0 ≤ s := Real.sqrt_nonneg _
    nlinarith [hs_sq]
  have hD_pos : 0 < s * (1 + t) + 2 * t - t ^ 2 - 1 := by nlinarith
  have hsm_pos : 0 < s - t + 1 := by linarith
  have hsp_pos : 0 < s + t - 1 := by linarith
  have h1mq_pos : 0 < s ^ 2 - (1 - t) ^ 2 - 4 * t := by
    have : 4 * t < 4 * t / q := by rw [lt_div_iff₀ hq0]; nlinarith
    linarith [hs_sq]
  have htq_pos : 0 < s ^ 2 - (1 - t) ^ 2 - 4 := by
    have : 4 < 4 * t / q := by rw [lt_div_iff₀ hq0]; linarith
    linarith [hs_sq]
  have hid := sc_univ_c2_closing_identity f g t s (ne_of_gt ht0) (ne_of_lt ht1)
    (ne_of_gt hD_pos) (ne_of_gt hsm_pos) (ne_of_gt hsp_pos)
    (ne_of_gt h1mq_pos) (ne_of_gt htq_pos) x₀ x₁ xstar hg
  rw [← hq_eq] at hid
  set D := s * (1 + t) + 2 * t - t ^ 2 - 1
  have hcu : 0 ≤ (1 - t) * (s - t - 1) ^ 3 * (s + t + 1) * (s ^ 2 - (1 - t) ^ 2 - 4) /
      (2 * (s - t + 1) * (s + t - 1) * D ^ 2) := by
    apply div_nonneg
    · have : 0 < 1 - t := by linarith
      have : 0 < s - t - 1 := by linarith
      have : 0 < s + t + 1 := by linarith
      positivity
    · positivity
  have hl01 : 0 ≤ (s - t - 1) ^ 3 * (s + t + 1) / D ^ 2 := by
    apply div_nonneg
    · have : 0 < s - t - 1 := by linarith
      have : 0 < s + t + 1 := by linarith
      positivity
    · positivity
  have hl21 : 0 ≤ 2 * (s - t - 1) * (s + t + 1) * (s * (1 + t) - t ^ 2 - 1) / D ^ 2 := by
    apply div_nonneg
    · have : 0 < s - t - 1 := by linarith
      have : 0 < s + t + 1 := by linarith
      have : 0 < s * (1 + t) - t ^ 2 - 1 := by nlinarith
      positivity
    · positivity
  have hl20 : 0 ≤ (s - t - 1) ^ 3 * (s + t + 1) * (s ^ 2 * (1 + t) - t ^ 3 + t ^ 2 - 3 * t + 3) /
      (2 * (s - t + 1) * (s + t - 1) * D ^ 2) := by
    apply div_nonneg
    · have : 0 < s - t - 1 := by linarith
      have : 0 < s + t + 1 := by linarith
      have : 0 < s ^ 2 * (1 + t) - t ^ 3 + t ^ 2 - 3 * t + 3 := by nlinarith
      positivity
    · positivity
  have hU : 0 ≤ scUnivFunctional f g q t x₀ x₁ xstar := hT x₀ xstar
  have hI1 : 0 ≤ scDefect f g q x₂ x₁ := hconv x₂ x₁
  have hI2 : 0 ≤ scDefect f g q xstar x₂ := hconv xstar x₂
  have hI3 : 0 ≤ scDefect f g q x₁ xstar := hconv x₁ xstar
  have hI4 : 0 ≤ scDefect f g q x₂ xstar := hconv x₂ xstar
  nlinarith [hid, mul_nonneg hcu hU, mul_nonneg hl01 hI1, mul_nonneg (add_nonneg hl01 hl21) hI2,
    mul_nonneg hl20 hI3, mul_nonneg hl21 hI4]

/-- **THEOREM 2b (Exact $N = 2$ ITEM-Matching Deterministic Heavy-Ball for ALL `q ∈ (0, 1)`):**
    Specializing `C₂(q, t)` at `t = q` (`s = √(5 - 2q + q²)`, where `c_u = 0` and `l20 = l01`
    identically!) gives a standalone 4-weight zero-remainder Hilbert-space proof that 2-step
    deterministic Heavy-Ball (`β₁ ∈ (0, √5 - 2) ⊂ (0, 1)`) attains Taylor–Drori's (2023) exact
    minimax first-order ITEM lower bound for **every** `κ = 1/q > 1`! -/
theorem hb_n2_item_matching {f : E → ℝ} {g : E → E} {q : ℝ}
    (hconv : IsStronglyConvexSmooth f g q) (hq0 : 0 < q) (hq1 : q < 1)
    (x₀ xstar : E) (hg : g xstar = 0) :
    let s := Real.sqrt (5 - 2 * q + q ^ 2)
    let x₁ := x₀ - c2Gamma0 q s • g x₀
    let x₂ := x₁ + c2Beta1 q s • (x₁ - x₀) - c2Gamma1 q s • g x₁
    ‖x₂ - xstar‖ ^ 2 ≤ (c2RateSqrt q s) ^ 2 * ‖x₀ - xstar‖ ^ 2 := by
  intro s x₁ x₂
  have hs_sq : s ^ 2 = 5 - 2 * q + q ^ 2 := Real.sq_sqrt (by nlinarith)
  have hs_gt : 1 + q < s := by
    have hs0 : 0 ≤ s := Real.sqrt_nonneg _
    nlinarith [hs_sq]
  have hD_pos : 0 < s * (1 + q) + 2 * q - q ^ 2 - 1 := by nlinarith
  have hsm_pos : 0 < s - q + 1 := by linarith
  have hsp_pos : 0 < s + q - 1 := by linarith
  have hprod4 : (s - q + 1) * (s + q - 1) = 4 := by linear_combination hs_sq
  set D := s * (1 + q) + 2 * q - q ^ 2 - 1
  have hD_ne : D ≠ 0 := ne_of_gt hD_pos
  have hsm_ne : s - q + 1 ≠ 0 := ne_of_gt hsm_pos
  set l01 := (s - q - 1) ^ 3 * (s + q + 1) / D ^ 2
  set l21 := 2 * (s - q - 1) * (s + q + 1) * (s * (1 + q) - q ^ 2 - 1) / D ^ 2
  have hid : (c2RateSqrt q s) ^ 2 * ‖x₀ - xstar‖ ^ 2 - ‖x₂ - xstar‖ ^ 2 =
      l01 * scDefect f g q x₁ x₀ +
      (l01 + l21) * scDefect f g q xstar x₁ +
      l01 * scDefect f g q x₀ xstar +
      l21 * scDefect f g q x₁ xstar := by
    unfold scDefect
    set u₀ : E := x₀ - xstar
    set g₀ : E := g x₀
    set g₁ : E := g x₁
    set γ₀ : ℝ := c2Gamma0 q s
    set γ₁ : ℝ := c2Gamma1 q s
    set β₁ : ℝ := c2Beta1 q s
    set h₀ : ℝ := γ₀ * (1 + β₁)
    set invq : ℝ := 1 / (2 * (1 - q))
    set tau : ℝ := (c2RateSqrt q s) ^ 2
    have htau_eq : tau = ((1 - q) * (s - q - 1) / D) ^ 2 := rfl
    have hγ₁_eq : γ₁ = 4 / D := by
      change (s - q + 1) * (s + q - 1) / D = 4 / D; rw [hprod4]
    have hh₀_eq : h₀ = (2 * (s - q + 1) * D + (s - q - 1) ^ 3) / (4 * D) := by
      change ((s - q + 1) / 2) * (1 + (s - q - 1) ^ 3 / (2 * (s - q + 1) * D)) = _
      field_simp; ring
    have hx₁xs : x₁ - xstar = u₀ - γ₀ • g₀ := by dsimp only [x₁, u₀, g₀, γ₀]; abel
    have hx₂xs : x₂ - xstar = u₀ - h₀ • g₀ - γ₁ • g₁ := by
      dsimp only [x₂, x₁, u₀, g₀, g₁, h₀, γ₀, γ₁, β₁]
      rw [show x₀ - γ₀ • g x₀ - x₀ = -(γ₀ • g x₀) by abel, smul_neg, smul_smul]
      module
    have hx₀x₁ : x₀ - x₁ = γ₀ • g₀ := by dsimp only [x₁, g₀, γ₀]; abel
    have hx₁x₀ : x₁ - x₀ = -(γ₀ • g₀) := by dsimp only [x₁, g₀, γ₀]; abel
    have hxsx₀ : xstar - x₀ = -u₀ := by dsimp only [u₀]; abel
    have hxsx₁ : xstar - x₁ = -(u₀ - γ₀ • g₀) := by dsimp only [x₁, u₀, g₀, γ₀]; abel
    rw [hx₁xs, hx₂xs, hx₀x₁, hx₁x₀, hxsx₀, hxsx₁, hg]
    simp only [inner_zero_left, zero_sub, sub_zero, norm_neg,
      ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
      real_inner_smul_left, real_inner_smul_right]
    simp only [real_inner_comm u₀ g₀, real_inner_comm u₀ g₁, real_inner_comm g₀ g₁]
    have h1mq : (1 - q : ℝ) ≠ 0 := by linarith
    have hs3 : s ^ 3 = s * (5 - 2 * q + q ^ 2) := by linear_combination s * hs_sq
    have hs4 : s ^ 4 = (5 - 2 * q + q ^ 2) ^ 2 := by linear_combination (s ^ 2 + (5 - 2 * q + q ^ 2)) * hs_sq
    have hs5 : s ^ 5 = s * (5 - 2 * q + q ^ 2) ^ 2 := by linear_combination s * hs4
    have hs6 : s ^ 6 = (5 - 2 * q + q ^ 2) ^ 3 := by linear_combination (s ^ 4 + s ^ 2 * (5 - 2 * q + q ^ 2) + (5 - 2 * q + q ^ 2) ^ 2) * hs_sq
    have hc_u0 : tau - 1 + invq * q * (2 * l01 + 2 * l21) = 0 := by
      rw [htau_eq]; dsimp only [invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs4, hs_sq]; ring
    have hc_u0g0 : -2 * γ₀ * invq * q * (l01 + 2 * l21) + 2 * h₀ - 2 * invq * q * l01 - l01 = 0 := by
      rw [hh₀_eq]; dsimp only [γ₀, c2Gamma0, invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs5, hs4, hs3, hs_sq]; ring
    have hc_u0g1 : 2 * γ₁ - 2 * invq * q * (l01 + 2 * l21) - l21 = 0 := by
      rw [hγ₁_eq]; dsimp only [invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs4, hs3, hs_sq]; ring
    have hc_g0sq : 2 * γ₀ ^ 2 * invq * q * (l01 + l21) - 2 * γ₀ * invq * q * l01 -
        h₀ ^ 2 + invq * (2 * l01) = 0 := by
      rw [hh₀_eq]; dsimp only [γ₀, c2Gamma0, invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs6, hs5, hs4, hs3, hs_sq]; ring
    have hc_g0g1 : 4 * γ₀ * invq * q * (l01 + l21) + γ₀ * (l01 + l21) - 2 * γ₁ * h₀ - 2 * invq * l01 = 0 := by
      rw [hγ₁_eq, hh₀_eq]; dsimp only [γ₀, c2Gamma0, invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs5, hs4, hs3, hs_sq]; ring
    have hc_g1sq : -(γ₁ ^ 2) + 2 * invq * (l01 + l21) = 0 := by
      rw [hγ₁_eq]; dsimp only [invq, l01, l21]; field_simp; dsimp only [D]
      ring_nf; simp only [hs4, hs_sq]; ring
    rw [← sub_eq_zero]
    calc _ =
        (tau - 1 + invq * q * (2 * l01 + 2 * l21)) * ⟪u₀, u₀⟫ +
        (-2 * γ₀ * invq * q * (l01 + 2 * l21) + 2 * h₀ - 2 * invq * q * l01 - l01) * ⟪u₀, g₀⟫ +
        (2 * γ₁ - 2 * invq * q * (l01 + 2 * l21) - l21) * ⟪u₀, g₁⟫ +
        (2 * γ₀ ^ 2 * invq * q * (l01 + l21) - 2 * γ₀ * invq * q * l01 -
          h₀ ^ 2 + invq * (2 * l01)) * ⟪g₀, g₀⟫ +
        (4 * γ₀ * invq * q * (l01 + l21) + γ₀ * (l01 + l21) - 2 * γ₁ * h₀ - 2 * invq * l01) * ⟪g₀, g₁⟫ +
        (-(γ₁ ^ 2) + 2 * invq * (l01 + l21)) * ⟪g₁, g₁⟫ := by ring
      _ = 0 := by
        rw [hc_u0, hc_u0g0, hc_u0g1, hc_g0sq, hc_g0g1, hc_g1sq]
        ring
  have hl01 : 0 ≤ l01 := by
    apply div_nonneg
    · have : 0 < s - q - 1 := by linarith
      have : 0 < s + q + 1 := by linarith
      positivity
    · positivity
  have hl21 : 0 ≤ l21 := by
    apply div_nonneg
    · have : 0 < s - q - 1 := by linarith
      have : 0 < s + q + 1 := by linarith
      have : 0 < s * (1 + q) - q ^ 2 - 1 := by nlinarith
      positivity
    · positivity
  have hI1 : 0 ≤ scDefect f g q x₁ x₀ := hconv x₁ x₀
  have hI2 : 0 ≤ scDefect f g q xstar x₁ := hconv xstar x₁
  have hI3 : 0 ≤ scDefect f g q x₀ xstar := hconv x₀ xstar
  have hI4 : 0 ≤ scDefect f g q x₁ xstar := hconv x₁ xstar
  nlinarith [hid, mul_nonneg hl01 hI1, mul_nonneg (add_nonneg hl01 hl21) hI2,
    mul_nonneg hl01 hI3, mul_nonneg hl21 hI4]

/-! ### Pole-Free Scaled Functional `V_t = (t - q) U_{q,t}` and Exact $N = 2$ Dominance over GD -/

/-- **Pole-Free Scaled Strongly-Convex Functional** `V_t(x_s, x_e; z) = (t - q) U_{q, t}(x_s, x_e; z)`:
    removes the removable factor `(t - q)` from the denominators of `scUnivFunctional`, remaining
    well-defined and finite at the identity endpoint `t = q`. -/
noncomputable def scScaledFunctional (f : E → ℝ) (g : E → E) (q t : ℝ) (xs xe z : E) : ℝ :=
  let zp : E := z - g z
  (q * (1 - t) / (2 * (1 - q))) * ‖xs - zp‖ ^ 2 -
  (q / 2) * ‖xe - zp‖ ^ 2 -
  (t - q) * (f xe - f z) -
  (t * (t - q) / (2 * q * (1 - t))) * ‖g xe‖ ^ 2 -
  ((t - q) / 2) * ‖g z‖ ^ 2

/-- For `t ≠ q` and `q ≠ 1`, `scScaledFunctional` equals `(t - q) * scUnivFunctional` identically. -/
theorem scScaledFunctional_eq_mul (f : E → ℝ) (g : E → E) (q t : ℝ)
    (hq1 : q ≠ 1) (htq : t ≠ q) (xs xe z : E) :
    scScaledFunctional f g q t xs xe z = (t - q) * scUnivFunctional f g q t xs xe z := by
  rw [scUnivFunctional_eq_completed_square f g q t hq1 htq xs xe z]
  unfold scScaledFunctional
  dsimp only
  have htq' : (t - q : ℝ) ≠ 0 := sub_ne_zero.mpr htq
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  field_simp [htq', h1mq]

omit [InnerProductSpace ℝ E] in
/-- At the identity endpoint `t = q` with `x_e = x_s`, `V_q(x, x; z) = 0` identically (no pole). -/
theorem scScaledFunctional_id_at_q (f : E → ℝ) (g : E → E) (q : ℝ) (hq1 : q ≠ 1) (x z : E) :
    scScaledFunctional f g q q x x z = 0 := by
  unfold scScaledFunctional
  dsimp only
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  field_simp [h1mq]
  ring

/-- **Pole-Free Scaled Strongly-Convex Operator Composable Predicate (`q ≤ t < 1`):** -/
def SCScaledComposable (f : E → ℝ) (g : E → E) (q : ℝ) (T : E → E) (t : ℝ) : Prop :=
  ∀ x z : E, 0 ≤ scScaledFunctional f g q t x (T x) z

omit [InnerProductSpace ℝ E] in
/-- The identity operator `id` is `SCScaledComposable` at `t = q` with zero residual. -/
theorem id_sc_scaled_composable (f : E → ℝ) (g : E → E) {q : ℝ} (hq1 : q ≠ 1) :
    SCScaledComposable f g q id q := by
  intro x z
  simp only [id, scScaledFunctional_id_at_q f g q hq1 x z, le_refl]

/-- **Pole-Free Scaled 7-Weight `s-Join` Identity (Regular at Either Identity Child `t₁ = q` or `t₂ = q`):**
    Multiplying the 7-term identity by `(s - q)` cancels all `(t₁ - q)` and `(t₂ - q)` denominators,
    leaving four regular weights on `V` and three regular weights on `I_{q, 1}` valid for all
    `q ≤ t₁ < s < 1` and `t₂ = s(s - t₁)/(s + t₁ - 2 s t₁)`. -/
theorem sc_scaled_sjoin_identity (f : E → ℝ) (g : E → E) (q t₁ s : ℝ)
    (hq0 : q ≠ 0) (hq1 : q ≠ 1) (ht₁1 : t₁ ≠ 1) (hs1 : s ≠ 1)
    (hst₁ : s ≠ t₁) (hspt₁ : s + t₁ ≠ 0) (hden : s + t₁ - 2 * s * t₁ ≠ 0)
    (x₀ x₁ x₃ z : E) :
    let t₂ := s * (s - t₁) / (s + t₁ - 2 * s * t₁)
    let a := scSJoinBridgeStep q t₁ s
    let x₂ := x₁ - a • g x₁
    let v₀ := (1 - s) / (1 - t₁)
    let v₁ := (1 : ℝ)
    let v₂ := 2 * s * t₁ * (1 - s) / (s - t₁) ^ 2
    let v₃ := 2 * s * t₁ * (1 - t₁) / (s - t₁) ^ 2
    let d₅ := 2 * q * s * t₁ * (1 - s) / (s - t₁) ^ 2
    let d₆ := 2 * s * t₁ ^ 2 * (1 - s) / ((s - t₁) * (s + t₁ - 2 * s * t₁))
    let d₇ := (1 - s) * (q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁)) /
              ((1 - t₁) * (s + t₁ - 2 * s * t₁))
    scScaledFunctional f g q s x₀ x₃ z =
      v₀ * scScaledFunctional f g q t₁ x₀ x₁ z +
      v₁ * scScaledFunctional f g q t₂ x₂ x₃ z +
      v₂ * scScaledFunctional f g q t₂ x₂ x₃ x₁ +
      v₃ * scScaledFunctional f g q t₂ x₂ x₃ x₃ +
      d₅ * scDefect f g q x₃ x₁ +
      d₆ * scDefect f g q x₁ x₃ +
      d₇ * scDefect f g q x₁ z := by
  intro t₂ a x₂ v₀ v₁ v₂ v₃ d₅ d₆ d₇
  unfold scScaledFunctional scDefect
  dsimp only
  set u₀ : E := x₀ - z
  set u₁ : E := x₁ - z
  set u₃ : E := x₃ - z
  set g₁ : E := g x₁
  set g₃ : E := g x₃
  set gz : E := g z
  have h0z : x₀ - (z - gz) = u₀ + gz := by dsimp only [u₀, gz]; abel
  have h1z : x₁ - (z - gz) = u₁ + gz := by dsimp only [u₁, gz]; abel
  have h3z : x₃ - (z - gz) = u₃ + gz := by dsimp only [u₃, gz]; abel
  have h2z : x₂ - (z - gz) = u₁ - a • g₁ + gz := by dsimp only [x₂, u₁, g₁, gz]; abel
  have h21 : x₂ - (x₁ - g₁) = (1 - a) • g₁ := by dsimp only [x₂, g₁]; module
  have h31 : x₃ - (x₁ - g₁) = u₃ - u₁ + g₁ := by dsimp only [u₃, u₁, g₁]; abel
  have h23 : x₂ - (x₃ - g₃) = u₁ - u₃ - a • g₁ + g₃ := by dsimp only [x₂, u₁, u₃, g₁, g₃]; abel
  have h33 : x₃ - (x₃ - g₃) = g₃ := by dsimp only [g₃]; abel
  have hx13 : x₁ - x₃ = u₁ - u₃ := by dsimp only [u₁, u₃]; abel
  have hx31 : x₃ - x₁ = u₃ - u₁ := by dsimp only [u₁, u₃]; abel
  have hzx1 : z - x₁ = -u₁ := by dsimp only [u₁]; abel
  rw [h0z, h1z, h3z, h2z, h21, h31, h23, h33, hx13, hx31, hzx1]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [
    real_inner_comm u₀ gz, real_inner_comm u₁ u₃, real_inner_comm u₁ g₁, real_inner_comm u₁ g₃,
    real_inner_comm u₁ gz, real_inner_comm u₃ g₁, real_inner_comm u₃ g₃, real_inner_comm u₃ gz,
    real_inner_comm g₁ g₃, real_inner_comm g₁ gz]
  have h1mq : (1 - q : ℝ) ≠ 0 := sub_ne_zero.mpr hq1.symm
  have h1mt₁ : (1 - t₁ : ℝ) ≠ 0 := sub_ne_zero.mpr ht₁1.symm
  have h1ms : (1 - s : ℝ) ≠ 0 := sub_ne_zero.mpr hs1.symm
  have hsmt₁ : (s - t₁ : ℝ) ≠ 0 := sub_ne_zero.mpr hst₁
  let d_den := s + t₁ - 2 * s * t₁
  have hden_d : d_den ≠ 0 := hden
  have ht2_dd : t₂ = s * (s - t₁) / d_den := rfl
  have hd6_dd : d₆ = 2 * s * t₁ ^ 2 * (1 - s) / ((s - t₁) * d_den) := rfl
  have hd7_dd : d₇ = (1 - s) * (q * d_den + t₁ * (s - t₁)) / ((1 - t₁) * d_den) := rfl
  have h1mt₂ : (1 - t₂ : ℝ) = (1 - s) * (s + t₁) / d_den := by
    rw [ht2_dd]; field_simp; dsimp only [d_den]; ring
  set al_s := q * (1 - s) / (2 * (1 - q))
  set ale := q / 2
  set be_s := s * (s - q) / (2 * q * (1 - s))
  set al_1 := q * (1 - t₁) / (2 * (1 - q))
  set be_1 := t₁ * (t₁ - q) / (2 * q * (1 - t₁))
  set al_2 := q * (1 - t₂) / (2 * (1 - q))
  set be_2 := t₂ * (t₂ - q) / (2 * q * (1 - t₂))
  set invq := 1 / (2 * (1 - q))
  have hal_2 : al_2 = q * (1 - s) * (s + t₁) / (2 * (1 - q) * d_den) := by
    dsimp only [al_2]; rw [h1mt₂]; field_simp
  have hbe_2 : be_2 = s * (s - t₁) * (s * (s - t₁) - q * d_den) /
      (2 * q * (1 - s) * (s + t₁) * d_den) := by
    dsimp only [be_2]; rw [h1mt₂, ht2_dd]; field_simp
  have ha_dd : a = (q * d_den + t₁ * (s - t₁)) / (q * (s + t₁) * (1 - t₁)) := rfl
  have hc_u0 : al_s - al_1 * v₀ = 0 := by
    dsimp only [al_s, al_1, v₀]; field_simp; ring
  have hc_u3gz : ale * v₁ - ale = 0 := by
    dsimp only [ale, v₁]; ring
  have hc_fz : (t₁ - q) * v₀ + (t₂ - q) * v₁ + d₇ - (s - q) = 0 := by
    rw [ht2_dd, hd7_dd]; dsimp only [v₀, v₁]; field_simp; dsimp only [d_den]; ring
  have hc_f1 : (t₁ - q) * v₀ - (t₂ - q) * v₂ - d₅ + d₆ + d₇ = 0 := by
    rw [ht2_dd, hd6_dd, hd7_dd]; dsimp only [v₀, v₂, d₅]; field_simp; dsimp only [d_den]; ring
  have hc_u1gz : -al_2 * v₁ + ale * v₀ + invq * q * d₇ = 0 := by
    rw [hal_2, hd7_dd]; dsimp only [ale, invq, v₀, v₁]; field_simp; dsimp only [d_den]; ring
  have hc_u1u3 : -al_2 * v₃ + ale * v₂ + invq * q * (d₅ + d₆) = 0 := by
    rw [hal_2, hd6_dd]; dsimp only [ale, invq, v₂, v₃, d₅]; field_simp; dsimp only [d_den]; ring
  have hc_u3g3 : 2 * al_2 * v₃ - 2 * invq * q * (d₅ + d₆) - d₅ = 0 := by
    rw [hal_2, hd6_dd]; dsimp only [invq, v₃, d₅]; field_simp; dsimp only [d_den]; ring
  have hc_g1g3 : a * al_2 * v₃ - invq * (d₅ + d₆) = 0 := by
    rw [ha_dd, hal_2, hd6_dd]; dsimp only [invq, v₃, d₅]
    field_simp; dsimp only [d_den]; ring
  have hc_g1gz : a * al_2 * v₁ - invq * d₇ = 0 := by
    rw [ha_dd, hal_2, hd7_dd]; dsimp only [invq, v₁]
    field_simp; dsimp only [d_den]; ring
  have hc_u3g1 : -2 * a * al_2 * v₃ + 2 * ale * v₂ + 2 * invq * q * (d₅ + d₆) + d₆ = 0 := by
    rw [ha_dd, hal_2, hd6_dd]; dsimp only [ale, invq, v₂, v₃, d₅]
    field_simp; dsimp only [d_den]; ring
  have hc_u1g1 : 2 * a * al_2 * (v₁ + v₃) - 2 * ale * v₂ - 2 * invq * q * (d₅ + d₆ + d₇) - d₆ - d₇ = 0 := by
    rw [ha_dd, hal_2, hd6_dd, hd7_dd]; dsimp only [ale, invq, v₁, v₂, v₃, d₅]
    field_simp; dsimp only [d_den]; ring
  have hc_g1sq : -(a ^ 2) * al_2 * (v₁ + v₂ + v₃) + 2 * a * al_2 * v₂ + be_1 * v₀ +
      invq * (d₅ + d₆ + d₇) + (t₂ - q) / 2 * v₂ - al_2 * v₂ + ale * v₂ = 0 := by
    rw [ha_dd, hal_2, ht2_dd, hd6_dd, hd7_dd]; dsimp only [be_1, ale, invq, v₀, v₁, v₂, v₃, d₅]
    field_simp; dsimp only [d_den]; ring
  have hc_g3sq : be_2 * (v₁ + v₂ + v₃) - be_s + invq * (d₅ + d₆) + (t₂ - q) / 2 * v₃ - al_2 * v₃ + ale * v₃ = 0 := by
    rw [hbe_2, hal_2, ht2_dd, hd6_dd]; dsimp only [be_s, ale, invq, v₁, v₂, v₃, d₅]
    field_simp; dsimp only [d_den]; ring
  have hc_gzsq : (al_s - ale - (s - q) / 2) -
      v₀ * (al_1 - ale - (t₁ - q) / 2) -
      v₁ * (al_2 - ale - (t₂ - q) / 2) + invq * d₇ = 0 := by
    have h_al : ∀ r : ℝ, q * (1 - r) / (2 * (1 - q)) - q / 2 - (r - q) / 2 = -(r - q) * invq := by
      intro r; dsimp only [invq]; field_simp [h1mq]; ring
    change (q * (1 - s) / (2 * (1 - q)) - q / 2 - (s - q) / 2) -
      v₀ * (q * (1 - t₁) / (2 * (1 - q)) - q / 2 - (t₁ - q) / 2) -
      v₁ * (q * (1 - t₂) / (2 * (1 - q)) - q / 2 - (t₂ - q) / 2) + invq * d₇ = 0
    rw [h_al s, h_al t₁, h_al t₂]
    linear_combination invq * hc_fz
  rw [← sub_eq_zero]
  have hring : ∀ (A_s Ae_s B_s A_1 Ae_1 B_1 A_2 Ae_2 B_2 IQ Q_ S_ T1_ T2_ Av V0 V1 V2 V3 D5 D6 D7
      U00 U0z U11 U13 U1g1 U1g3 U1z U33 U3g1 U3g3 U3z G11 G13 G1z G33 G3z Gzz F1 F3 Fz : ℝ),
      (A_s * (U00 + 2 * U0z + Gzz) - Ae_s * (U33 + 2 * U3z + Gzz) - (S_ - Q_) * (F3 - Fz) - B_s * G33 - (S_ - Q_) / 2 * Gzz) -
      (V0 * (A_1 * (U00 + 2 * U0z + Gzz) - Ae_1 * (U11 + 2 * U1z + Gzz) - (T1_ - Q_) * (F1 - Fz) - B_1 * G11 - (T1_ - Q_) / 2 * Gzz) +
       V1 * (A_2 * (U11 - 2 * Av * U1g1 + 2 * U1z + Av ^ 2 * G11 - 2 * Av * G1z + Gzz) - Ae_2 * (U33 + 2 * U3z + Gzz) - (T2_ - Q_) * (F3 - Fz) - B_2 * G33 - (T2_ - Q_) / 2 * Gzz) +
       V2 * (A_2 * ((1 - Av) ^ 2 * G11) - Ae_2 * (U33 - 2 * U13 + 2 * U3g1 + U11 - 2 * U1g1 + G11) - (T2_ - Q_) * (F3 - F1) - B_2 * G33 - (T2_ - Q_) / 2 * G11) +
       V3 * (A_2 * (U11 - 2 * U13 - 2 * Av * U1g1 + 2 * U1g3 + U33 + 2 * Av * U3g1 - 2 * U3g3 + Av ^ 2 * G11 - 2 * Av * G13 + G33) - Ae_2 * G33 - (T2_ - Q_) * 0 - B_2 * G33 - (T2_ - Q_) / 2 * G33) +
       D5 * (F1 - F3 - (U1g3 - U3g3) - IQ * (G33 - 2 * G13 + G11 + Q_ * (U33 - 2 * U13 + U11) - 2 * Q_ * (U3g3 - U1g3 - U3g1 + U1g1))) +
       D6 * (F3 - F1 - (U3g1 - U1g1) - IQ * (G11 - 2 * G13 + G33 + Q_ * (U11 - 2 * U13 + U33) - 2 * Q_ * (U1g1 - U3g1 - U1g3 + U3g3))) +
       D7 * (Fz - F1 - (-U1g1) - IQ * (G11 - 2 * G1z + Gzz + Q_ * U11 - 2 * Q_ * (U1g1 - U1z)))) =
      (A_s - A_1 * V0) * (U00 + 2 * U0z) +
      (-A_2 * V1 + Ae_1 * V0 + IQ * Q_ * D7) * (U11 + 2 * U1z) +
      (-A_2 * V3 + Ae_2 * V2 + IQ * Q_ * (D5 + D6)) * (U11 - 2 * U13 + U33) +
      (Ae_2 * V1 - Ae_s) * (U33 + 2 * U3z) +
      (2 * Av * A_2 * (V1 + V3) - 2 * Ae_2 * V2 - 2 * IQ * Q_ * (D5 + D6 + D7) - D6 - D7) * U1g1 +
      (-2 * Av * A_2 * V3 + 2 * Ae_2 * V2 + 2 * IQ * Q_ * (D5 + D6) + D6) * U3g1 +
      (2 * A_2 * V3 - 2 * IQ * Q_ * (D5 + D6) - D5) * (U3g3 - U1g3) +
      2 * (Av * A_2 * V3 - IQ * (D5 + D6)) * G13 +
      2 * (Av * A_2 * V1 - IQ * D7) * G1z +
      (-(Av ^ 2) * A_2 * (V1 + V2 + V3) + 2 * Av * A_2 * V2 + B_1 * V0 +
        IQ * (D5 + D6 + D7) + (T2_ - Q_) / 2 * V2 - A_2 * V2 + Ae_2 * V2) * G11 +
      (B_2 * (V1 + V2 + V3) - B_s + IQ * (D5 + D6) + (T2_ - Q_) / 2 * V3 - A_2 * V3 + Ae_2 * V3) * G33 +
      ((A_s - Ae_s - (S_ - Q_) / 2) - V0 * (A_1 - Ae_1 - (T1_ - Q_) / 2) -
        V1 * (A_2 - Ae_2 - (T2_ - Q_) / 2) + IQ * D7) * Gzz +
      ((T1_ - Q_) * V0 + (T2_ - Q_) * V1 + D7 - (S_ - Q_)) * (F3 - Fz) +
      ((T1_ - Q_) * V0 - (T2_ - Q_) * V2 - D5 + D6 + D7) * (F1 - F3) := by intros; ring
  have hgoal := hring al_s ale be_s al_1 ale be_1 al_2 ale be_2 invq q s t₁ t₂ a v₀ v₁ v₂ v₃ d₅ d₆ d₇
    ⟪u₀, u₀⟫ ⟪u₀, gz⟫ ⟪u₁, u₁⟫ ⟪u₁, u₃⟫ ⟪u₁, g₁⟫ ⟪u₁, g₃⟫ ⟪u₁, gz⟫
    ⟪u₃, u₃⟫ ⟪u₃, g₁⟫ ⟪u₃, g₃⟫ ⟪u₃, gz⟫ ⟪g₁, g₁⟫ ⟪g₁, g₃⟫ ⟪g₁, gz⟫ ⟪g₃, g₃⟫ ⟪g₃, gz⟫ ⟪gz, gz⟫
    (f x₁) (f x₃) (f z)
  rw [hc_u0, hc_u1gz, hc_u1u3, hc_u3gz, hc_u1g1, hc_u3g1, hc_u3g3,
    hc_g1g3, hc_g1gz, hc_g1sq, hc_g3sq, hc_gzsq, hc_fz, hc_f1] at hgoal
  have hzero : (0 : ℝ) * (⟪u₀, u₀⟫ + 2 * ⟪u₀, gz⟫) + 0 * (⟪u₁, u₁⟫ + 2 * ⟪u₁, gz⟫) +
      0 * (⟪u₁, u₁⟫ - 2 * ⟪u₁, u₃⟫ + ⟪u₃, u₃⟫) + 0 * (⟪u₃, u₃⟫ + 2 * ⟪u₃, gz⟫) +
      0 * ⟪u₁, g₁⟫ + 0 * ⟪u₃, g₁⟫ + 0 * (⟪u₃, g₃⟫ - ⟪u₁, g₃⟫) + 2 * 0 * ⟪g₁, g₃⟫ +
      2 * 0 * ⟪g₁, gz⟫ + 0 * ⟪g₁, g₁⟫ + 0 * ⟪g₃, g₃⟫ + 0 * ⟪gz, gz⟫ +
      0 * (f x₃ - f z) + 0 * (f x₁ - f x₃) = 0 := by ring
  rw [hzero] at hgoal
  clear h1mt₂ hal_2 hbe_2 ha_dd hc_u0 hc_u3gz hc_fz hc_f1 hc_u1gz hc_u1u3 hc_u3g3
    hc_g1g3 hc_g1gz hc_u3g1 hc_u1g1 hc_g1sq hc_g3sq hc_gzsq hring hzero
  clear_value al_s ale be_s al_1 be_1 al_2 be_2 invq t₂ a v₀ v₁ v₂ v₃ d₅ d₆ d₇
  convert hgoal using 1
  simp only [sub_self, mul_zero, sub_zero]
  ring

/-- **Pole-Free Scaled Strongly-Convex Asymmetric `s-Join` (Covers `t₁ = q` and `t₂ = q` Cleanly):** -/
theorem sc_scaled_sjoin {f : E → ℝ} {g : E → E} {q t₁ t₂ : ℝ} {T₁ T₂ : E → E}
    (hconv : IsStronglyConvexSmooth f g q)
    (hT₁ : SCScaledComposable f g q T₁ t₁) (hT₂ : SCScaledComposable f g q T₂ t₂)
    (hq0 : 0 < q) (hq1 : q < 1) (ht₁q : q ≤ t₁) (ht₁1 : t₁ < 1)
    (ht₂q : q ≤ t₂) (ht₂1 : t₂ < 1) :
    let s := scPsiAsym t₁ t₂
    SCUnivComposable f g q (scBridgeMap g T₁ T₂ (scSJoinBridgeStep q t₁ s)) s := by
  intro s
  have ht₁0 : 0 < t₁ := lt_of_lt_of_le hq0 ht₁q
  have ht₂0 : 0 < t₂ := lt_of_lt_of_le hq0 ht₂q
  obtain ⟨hst₁, hst₂, hs1⟩ := scPsiAsym_bounds ht₁0 ht₁1 ht₂0 ht₂1
  have hsq : q < s := lt_of_le_of_lt ht₁q hst₁
  have hs0 : 0 < s := lt_trans hq0 hsq
  have hquad : s ^ 2 - (t₁ + t₂ - 2 * t₁ * t₂) * s - t₁ * t₂ = 0 := scPsiAsym_sq t₁ t₂ ht₁0 ht₂0
  have hden_pos : 0 < s + t₁ - 2 * s * t₁ := by nlinarith
  have ht₂_eq : t₂ = s * (s - t₁) / (s + t₁ - 2 * s * t₁) := by
    rw [eq_div_iff (ne_of_gt hden_pos)]; linarith
  intro x₀ z
  have hscaled : 0 ≤ scScaledFunctional f g q s x₀ (scBridgeMap g T₁ T₂ (scSJoinBridgeStep q t₁ s) x₀) z := by
    unfold scBridgeMap
    set x₁ := T₁ x₀
    set x₂ := x₁ - scSJoinBridgeStep q t₁ s • g x₁
    set x₃ := T₂ x₂
    rw [sc_scaled_sjoin_identity f g q t₁ s (ne_of_gt hq0) (ne_of_lt hq1) (ne_of_lt ht₁1)
      (ne_of_lt hs1) (ne_of_gt hst₁) (by linarith) (ne_of_gt hden_pos) x₀ x₁ x₃ z]
    rw [← ht₂_eq]
    have h1ms : 0 < 1 - s := by linarith
    have h1mt1 : 0 < 1 - t₁ := by linarith
    have hsmt1 : 0 < s - t₁ := by linarith
    have hv₀ : 0 ≤ (1 - s) / (1 - t₁) := by positivity
    have hv₂ : 0 ≤ 2 * s * t₁ * (1 - s) / (s - t₁) ^ 2 := by positivity
    have hv₃ : 0 ≤ 2 * s * t₁ * (1 - t₁) / (s - t₁) ^ 2 := by positivity
    have hd₅ : 0 ≤ 2 * q * s * t₁ * (1 - s) / (s - t₁) ^ 2 := by positivity
    have hd₆ : 0 ≤ 2 * s * t₁ ^ 2 * (1 - s) / ((s - t₁) * (s + t₁ - 2 * s * t₁)) := by positivity
    have hd₇ : 0 ≤ (1 - s) * (q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁)) /
        ((1 - t₁) * (s + t₁ - 2 * s * t₁)) := by
      have hnum : 0 ≤ q * (s + t₁ - 2 * s * t₁) + t₁ * (s - t₁) := by positivity
      positivity
    nlinarith [mul_nonneg hv₀ (hT₁ x₀ z), hT₂ x₂ z, mul_nonneg hv₂ (hT₂ x₂ x₁),
      mul_nonneg hv₃ (hT₂ x₂ x₃), mul_nonneg hd₅ (hconv x₃ x₁),
      mul_nonneg hd₆ (hconv x₁ x₃), mul_nonneg hd₇ (hconv x₁ z)]
  rw [scScaledFunctional_eq_mul f g q s (ne_of_lt hq1) (ne_of_gt hsq)] at hscaled
  have hsmq : 0 < s - q := by linarith
  nlinarith

/-- **Exact $N = 2$ Strongly-Convex Strict Dominance of ITEM-Matching Heavy-Ball over 2-Step GD:**
    For every `q ∈ (0, 1)`, letting `a = scPsiSym q` (1-step Silver GD rate), the 2-step GD
    squared-distance coefficient `A_G = 4 a / (q (1 - a)²)` is strictly smaller than the
    2-step ITEM-matching Heavy-Ball coefficient `A₂(q) = 2(3 + q² + (1 + q)√(5 - 2q + q²)) / (1 - q)⁴`. -/
theorem sc_n2_item_beats_gd2 {q : ℝ} (hq0 : 0 < q) (hq1 : q < 1) :
    let a := scPsiSym q
    4 * a / (q * (1 - a) ^ 2) <
      2 * (3 + q ^ 2 + (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) / (1 - q) ^ 4 := by
  intro a
  set u := Real.sqrt (2 - 2 * q + q ^ 2) - (1 - q)
  have hrad_pos : 0 < 2 - 2 * q + q ^ 2 := by nlinarith
  have hsq_u : (Real.sqrt (2 - 2 * q + q ^ 2)) ^ 2 = 2 - 2 * q + q ^ 2 := Real.sq_sqrt (le_of_lt hrad_pos)
  have hu_gt_25 : (2 / 5 : ℝ) < u := by
    dsimp only [u]
    have h1 : (7 / 5 : ℝ) - q < Real.sqrt (2 - 2 * q + q ^ 2) := by
      rw [← Real.sqrt_sq (by linarith : (0 : ℝ) ≤ 7 / 5 - q)]
      apply Real.sqrt_lt_sqrt (sq_nonneg _)
      nlinarith
    linarith
  have hu_lt1 : u < 1 := by
    dsimp only [u]
    have h1 : Real.sqrt (2 - 2 * q + q ^ 2) < 2 - q := by
      rw [← Real.sqrt_sq (by linarith : (0 : ℝ) ≤ 2 - q)]
      apply Real.sqrt_lt_sqrt (le_of_lt hrad_pos)
      nlinarith
    linarith
  have hu_pos : 0 < u := by linarith
  have hq_u : q = (u ^ 2 + 2 * u - 1) / (2 * u) := by
    have h1 : (u + (1 - q)) ^ 2 = 2 - 2 * q + q ^ 2 := by
      have : u + (1 - q) = Real.sqrt (2 - 2 * q + q ^ 2) := by dsimp only [u]; ring
      rw [this]; exact hsq_u
    rw [eq_div_iff (by linarith : (2 * u : ℝ) ≠ 0)]
    nlinarith
  have ha_u : a = q / u := by
    have h1 : Real.sqrt (2 - 2 * q + q ^ 2) = u + 1 - q := by dsimp only [u]; ring
    have ha_eq : a = q * (2 - 2 * q + u) := by
      dsimp only [a, scPsiSym]; rw [h1]; ring
    rw [eq_div_iff (ne_of_gt hu_pos)]
    have hu_eq : 2 * u * q = u ^ 2 + 2 * u - 1 := by
      rw [hq_u]; field_simp [ne_of_gt hu_pos]
    nlinarith [ha_eq, hu_eq]
  have h1ma_pos : 0 < 1 - a := by
    obtain ⟨_, _, hlt⟩ := scPsiAsym_bounds hq0 hq1 hq0 hq1
    rw [scPsiAsym_self hq0] at hlt; linarith
  have h1mq_pos : 0 < 1 - q := by linarith
  -- Multiply both sides by (1 - q)^4 / 2 > 0
  have hAg_simp : (4 * a / (q * (1 - a) ^ 2)) * ((1 - q) ^ 4 / 2) = (1 + u) ^ 4 / (2 * u) := by
    have hq_ne : q ≠ 0 := ne_of_gt hq0
    have hq_cancel : 4 * (q / u) / (q * (1 - q / u) ^ 2) = 4 / (u * (1 - q / u) ^ 2) := by
      field_simp [hq_ne, ne_of_gt hu_pos]
    rw [ha_u, hq_cancel, hq_u]
    have h1m : (1 - (u ^ 2 + 2 * u - 1) / (2 * u) / u) = (1 - u) ^ 2 / (2 * u ^ 2) := by
      field_simp [ne_of_gt hu_pos]; ring
    rw [h1m]
    have hu_ne : u ≠ 0 := ne_of_gt hu_pos
    have h1mu_ne : (1 - u : ℝ) ≠ 0 := by linarith
    field_simp [hu_ne, h1mu_ne]
    ring
  set H := (1 + u) ^ 4 / (2 * u) - 3 - q ^ 2
  have hLHS_pos : 0 < (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2) := by
    have : 0 < 5 - 2 * q + q ^ 2 := by nlinarith
    positivity
  have hJ_pos : 0 < u ^ 6 + 6 * u ^ 5 + 15 * u ^ 4 + 12 * u ^ 3 + 3 * u ^ 2 - 6 * u + 1 := by
    set y := u - 2 / 5
    have hy : 0 < y := by dsimp only [y]; linarith
    have hu_y : u = y + 2 / 5 := by dsimp only [y]; ring
    rw [hu_y]
    have hexp : (y + 2 / 5) ^ 6 + 6 * (y + 2 / 5) ^ 5 + 15 * (y + 2 / 5) ^ 4 +
        12 * (y + 2 / 5) ^ 3 + 3 * (y + 2 / 5) ^ 2 - 6 * (y + 2 / 5) + 1 =
        y ^ 6 + (42 / 5) * y ^ 5 + (147 / 5) * y ^ 4 + (1172 / 25) * y ^ 3 +
        (4503 / 125) * y ^ 2 + (21342 / 3125) * y + 4649 / 15625 := by ring
    rw [hexp]; positivity
  have hdiff_sq : ((1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) ^ 2 - H ^ 2 =
      (1 - u) * (1 + u) ^ 2 * (u ^ 6 + 6 * u ^ 5 + 15 * u ^ 4 + 12 * u ^ 3 + 3 * u ^ 2 - 6 * u + 1) /
      (4 * u ^ 3) := by
    have hsq5 : (Real.sqrt (5 - 2 * q + q ^ 2)) ^ 2 = 5 - 2 * q + q ^ 2 :=
      Real.sq_sqrt (by nlinarith)
    have h1 : ((1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) ^ 2 = (1 + q) ^ 2 * (5 - 2 * q + q ^ 2) := by
      rw [mul_pow, hsq5]
    rw [h1]
    dsimp only [H]
    rw [hq_u]
    field_simp [ne_of_gt hu_pos]
    ring
  have hH_lt : H < (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2) := by
    have hpos_diff : 0 < ((1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) ^ 2 - H ^ 2 := by
      rw [hdiff_sq]
      have : 0 < 1 - u := by linarith
      positivity
    nlinarith [hLHS_pos]
  have hmul_lt : (4 * a / (q * (1 - a) ^ 2)) * ((1 - q) ^ 4 / 2) <
      (2 * (3 + q ^ 2 + (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) / (1 - q) ^ 4) * ((1 - q) ^ 4 / 2) := by
    rw [hAg_simp]
    have hsimp2 : (2 * (3 + q ^ 2 + (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2)) / (1 - q) ^ 4) *
        ((1 - q) ^ 4 / 2) = 3 + q ^ 2 + (1 + q) * Real.sqrt (5 - 2 * q + q ^ 2) := by
      field_simp [ne_of_gt h1mq_pos]
    rw [hsimp2]
    dsimp only [H] at hH_lt
    linarith
  exact lt_of_mul_lt_mul_right hmul_lt (by positivity : (0 : ℝ) ≤ (1 - q) ^ 4 / 2)

end HilbertSpace

end QEDCore.Principles.StronglyConvexGluing
