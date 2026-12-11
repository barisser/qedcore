import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Positivity

/-!
# Mathematical Principle Module: Hilbert-Space Self-Inductive Recursive Operator Gluing (`QEDCore.Principles.RecursiveGluing`)

Domain-agnostic operator-gluing theorems on arbitrary real inner product (pre-Hilbert / Hilbert)
spaces `(E, ⟪·, ·⟫_ℝ)` for $1$-smooth convex functionals (`0 ≤ f(y) - f(x) - ⟪g(x), y - x⟫ - ½‖g(x) - g(y)‖²`),
unifying multi-step momentum / Heavy-Ball schedules, fractal Silver stepsize trees, and discretized
dissipative variational flows:

1. **Universal Reference-Point `s-Composable` Functional (`univSFunctional` / `UnivSComposable`):**
   Replaces point-pinned minimizer inequalities ($z = x_\star$) by a shift-covariant functional
   $U_\eta(x_s, x_e; z) \ge 0$ valid simultaneously against **every** reference point $z \in E$.
2. **Exact Zero-Remainder Self-Inductive `s-Join` Doubling Theorem (`univ_s_composable_sjoin`):**
   Composing *any* two `UnivSComposable` operators $T_1, T_2 : E \to E$ of rate $\eta > 0$ across the
   bridge step $y_0 = T_1 x_0 - \bigl(1 + \frac{\sqrt{2}-1}{\eta}\bigr) g(T_1 x_0)$ yields a
   `UnivSComposable` operator of rate $\eta / (1 + \sqrt{2})$ via an exact 7-weight algebraic identity
   in $\mathbb{Q}(\sqrt{2})$ with **identically zero remainder**.
3. **All-$k$ Fractal Tree Iteration (`univ_s_composable_iterated`):**
   Iterating `sJoinMap` $k$ times from *any* base operator $T_0$ of rate $\eta_0 > 0$ (horizon $m$)
   produces a deterministic operator at horizon $N_k = (m + 1)2^k - 1$ certified at rate
   $\eta_k = \eta_0 / (1 + \sqrt{2})^k$, strictly preserving base-block constant-factor gains for all $k \in \mathbb{N}$.
4. **Exact Two-Square Golden-Ratio `f-Join` Closing Theorem (`univ_s_composable_fjoin` & `univ_s_composable_fjoin_opt`):**
   Joining two `UnivSComposable` operators of rate $\eta \in (0, 1]$ across any bridge step $\mu \ge 1$
   satisfying $2\eta^2\mu^2 + (2\eta - 5\eta^2)\mu \le 2 + \eta - 3\eta^2$ (minimized at the exact closed-form
   golden-ratio root $\mu_f(\eta) = \frac{5\eta - 2 + \sqrt{\eta^2 - 12\eta + 20}}{4\eta}$, where the second
   square vanishes identically) certifies the last-iterate objective bound
   $$f(x_{\mathrm{end}}) - f(x_\star) \le \frac{\|x_0 - x_\star\|^2}{2\bigl(\frac{4}{\eta} - 3 + 2\mu\bigr)}.$$
-/

namespace QEDCore.Principles.RecursiveGluing

open Real
open scoped RealInnerProductSpace

section HilbertSpace

variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Baillon–Haddad cocoercivity defect of `(f, g)` between points `x, y ∈ E`:
    `I(x, y) = f(y) - f(x) - ⟪g(x), y - x⟫ - ½‖g(x) - g(y)‖²`. -/
noncomputable def coerciveDefect (f : E → ℝ) (g : E → E) (x y : E) : ℝ :=
  f y - f x - ⟪g x, y - x⟫ - (1 / 2 : ℝ) * ‖g x - g y‖ ^ 2

/-- `(f, g)` is $1$-smooth and convex on `E` iff its Baillon–Haddad cocoercivity defect is
    globally non-negative (`∀ x y : E, 0 ≤ coerciveDefect f g x y`). -/
def IsOneSmoothConvex (f : E → ℝ) (g : E → E) : Prop :=
  ∀ x y : E, 0 ≤ coerciveDefect f g x y

/-- **Universal Reference-Point `s-Composable` Functional** $U_\eta(x_s, x_e; z)$ on a real inner product space:
    $$U_\eta(x_s, x_e; z) = \frac{\eta^2}{2}\|x_s - z\|^2 - \frac{\eta^2}{2}\|x_e - z\|^2
      - \frac{1 - \eta}{2}\|g(x_e)\|^2 - (\eta - \eta^2)(f(x_e) - f(z))
      + \eta^2\langle x_s - x_e, g(z)\rangle - \frac{\eta(1 - \eta)}{2}\|g(z)\|^2.$$ -/
noncomputable def univSFunctional (f : E → ℝ) (g : E → E) (η : ℝ) (xs xe z : E) : ℝ :=
  (η ^ 2 / 2) * ‖xs - z‖ ^ 2 - (η ^ 2 / 2) * ‖xe - z‖ ^ 2 -
    ((1 - η) / 2) * ‖g xe‖ ^ 2 - (η - η ^ 2) * (f xe - f z) +
    (η ^ 2) * ⟪xs - xe, g z⟫ - (η * (1 - η) / 2) * ‖g z‖ ^ 2

/-- An operator `T : E → E` is **Universally `s-Composable`** at rate `η` for `(f, g)` if
    `0 ≤ univSFunctional f g η x (T x) z` holds for every start point `x` and **every** reference point `z ∈ E`. -/
def UnivSComposable (f : E → ℝ) (g : E → E) (T : E → E) (η : ℝ) : Prop :=
  ∀ x z : E, 0 ≤ univSFunctional f g η x (T x) z

/-- Silver contraction ratio `ρ = 1 + √2`. -/
noncomputable def silverRho : ℝ := 1 + Real.sqrt 2

/-- Recursive `s-join` bridge stepsize `μ_s(η) = 1 + (√2 - 1) / η`. -/
noncomputable def sJoinStep (η : ℝ) : ℝ := 1 + (Real.sqrt 2 - 1) / η

/-- Recursive `s-join` composition of two operators `T₁, T₂ : E → E` across gradient bridge step `μ_s(η)`:
    `x₀ ↦ T₂ (T₁ x₀ - μ_s(η) • g (T₁ x₀))`. -/
noncomputable def sJoinMap (g : E → E) (T₁ T₂ : E → E) (η : ℝ) (x₀ : E) : E :=
  let xa := T₁ x₀
  T₂ (xa - sJoinStep η • g xa)

/-- Recursive `f-join` composition of two operators `T₁, T₂ : E → E` across arbitrary bridge step `μ : ℝ`:
    `x₀ ↦ T₂ (T₁ x₀ - μ • g (T₁ x₀))`. -/
noncomputable def fJoinMap (g : E → E) (T₁ T₂ : E → E) (μ : ℝ) (x₀ : E) : E :=
  let xa := T₁ x₀
  T₂ (xa - μ • g xa)

/-- Exact closed-form optimal golden-ratio `f-join` bridge stepsize:
    `μ_f(η) = (5η - 2 + √(η² - 12η + 20)) / (4η)`. -/
noncomputable def fJoinOptStep (η : ℝ) : ℝ :=
  (5 * η - 2 + Real.sqrt (η ^ 2 - 12 * η + 20)) / (4 * η)

/-- Silver ratio positivity (`0 < 1 + √2`). -/
theorem silverRho_pos : 0 < silverRho := by
  unfold silverRho
  have h : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  linarith

/-- **Trivial $0$-Step Base Block (`m = 0, η = 1`):**
    The identity operator `id : E → E` is `UnivSComposable` at rate `η = 1` for every `(f, g)`,
    grounding the classical Silver / Grimmer–Shu–Wang plain-gradient-descent hierarchy at `m = 0`. -/
theorem id_univ_s_composable (f : E → ℝ) (g : E → E) :
    UnivSComposable f g id 1 := by
  intro x z
  unfold univSFunctional id
  simp [sub_self]

/-- **Direct Last-Iterate Objective Bound from `UnivSComposable`:**
    Specializing `UnivSComposable` at any stationary point `x_\star` (`g x_\star = 0`) with rate `η ∈ (0, 1)`
    immediately yields `f (T x₀) - f x_\star ≤ (η / (2 * (1 - η))) * ‖x₀ - x_\star‖²`. -/
theorem univ_s_composable_obj_bound {f : E → ℝ} {g : E → E} {T : E → E} {η : ℝ}
    (hT : UnivSComposable f g T η) (hη0 : 0 < η) (hη1 : η < 1)
    (x₀ xstar : E) (hg : g xstar = 0) :
    f (T x₀) - f xstar ≤ (η / (2 * (1 - η))) * ‖x₀ - xstar‖ ^ 2 := by
  have hU := hT x₀ xstar
  unfold univSFunctional at hU
  rw [hg, norm_zero, inner_zero_right] at hU
  have h1m : 0 < 1 - η := by linarith
  have hle : (η * (1 - η)) * (f (T x₀) - f xstar) ≤ (η ^ 2 / 2) * ‖x₀ - xstar‖ ^ 2 := by
    have hsub : η - η ^ 2 = η * (1 - η) := by ring
    rw [hsub] at hU
    have hterm1 : 0 ≤ (η ^ 2 / 2) * ‖T x₀ - xstar‖ ^ 2 := by positivity
    have hterm2 : 0 ≤ ((1 - η) / 2) * ‖g (T x₀)‖ ^ 2 := by positivity
    linarith
  rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith : (0 : ℝ) < 2 * (1 - η))]
  have hmul : (f (T x₀) - f xstar) * (2 * (1 - η)) * η ≤ (η * ‖x₀ - xstar‖ ^ 2) * η := by
    linarith [hle]
  exact le_of_mul_le_mul_right hmul hη0

/-- **Exact 7-Weight Zero-Remainder Hilbert-Space `s-Join` Algebraic Identity:**
    For *any* vectors `x₀, xa, xe, z ∈ E`, *any* `(f, g)`, and *any* `η ≠ 0`, setting
    `y₀ = xa - sJoinStep η • g xa` and `ρ = 1 + √2`, `U_{η/ρ}(x₀, xe; z)` decomposes **identically**
    into a conic combination of four `U_η` evaluations and three Baillon–Haddad defects with
    **zero remainder**. -/
theorem univ_s_composable_sjoin_identity (f : E → ℝ) (g : E → E) (η : ℝ) (hη : η ≠ 0)
    (x₀ xa xe z : E) :
    let y₀ := xa - sJoinStep η • g xa
    univSFunctional f g (η / silverRho) x₀ xe z =
      (3 - 2 * Real.sqrt 2) * univSFunctional f g η x₀ xa z +
      (3 - 2 * Real.sqrt 2) * univSFunctional f g η y₀ xe z +
      (Real.sqrt 2 - 1) * univSFunctional f g η y₀ xe xa +
      (Real.sqrt 2 - 1) * univSFunctional f g η y₀ xe xe +
      ((5 * Real.sqrt 2 - 7) * η + (3 - 2 * Real.sqrt 2) * η ^ 2) * coerciveDefect f g xa z +
      ((3 - 2 * Real.sqrt 2) * η) * coerciveDefect f g xa xe +
      ((Real.sqrt 2 - 1) * η ^ 2) * coerciveDefect f g xe xa := by
  intro y₀
  unfold univSFunctional coerciveDefect
  set a : E := x₀ - z
  set b : E := xa - z
  set c : E := xe - z
  set ga : E := g xa
  set ge : E := g xe
  set gz : E := g z
  set μ : ℝ := sJoinStep η
  have h_x0_xe : x₀ - xe = a - c := by dsimp only [a, c]; abel
  have h_x0_xa : x₀ - xa = a - b := by dsimp only [a, b]; abel
  have h_y0_z : y₀ - z = b - μ • ga := by dsimp only [y₀, b, μ, ga]; abel
  have h_y0_xe : y₀ - xe = b - c - μ • ga := by dsimp only [y₀, b, c, μ, ga]; abel
  have h_y0_xa : y₀ - xa = -(μ • ga) := by dsimp only [y₀, μ, ga]; abel
  have h_xe_xa : xe - xa = c - b := by dsimp only [b, c]; abel
  have h_xa_xe : xa - xe = b - c := by dsimp only [b, c]; abel
  have h_z_xa : z - xa = -b := by dsimp only [b]; abel
  have h_xe_xe : xe - xe = (0 : E) := sub_self xe
  rw [h_x0_xe, h_x0_xa, h_y0_z, h_y0_xe, h_y0_xa, h_xe_xa, h_xa_xe, h_z_xa, h_xe_xe]
  simp only [norm_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero, sub_zero,
    ← real_inner_self_eq_norm_sq,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [
    real_inner_comm b c, real_inner_comm b ga, real_inner_comm b ge,
    real_inner_comm c ga, real_inner_comm c ge,
    real_inner_comm ga ge, real_inner_comm ga gz]
  dsimp only [μ, sJoinStep, silverRho]
  set s : ℝ := Real.sqrt 2
  have hs2 : s ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hs3 : s ^ 3 = 2 * s := by linear_combination s * hs2
  have hs4 : s ^ 4 = 4 := by linear_combination (s ^ 2 + 2) * hs2
  have hρ_ne : 1 + s ≠ 0 := by
    have hs0 : 0 ≤ s := Real.sqrt_nonneg 2
    linarith
  field_simp [hη, hρ_ne]
  ring_nf
  simp only [hs4, hs3, hs2]
  ring

/-- **Self-Inductive Hilbert-Space `s-Join` Doubling Theorem:**
    If `(f, g)` is $1$-smooth convex on `E` and `T₁, T₂ : E → E` are `UnivSComposable` at rate `η > 0`,
    then `sJoinMap g T₁ T₂ η` is `UnivSComposable` at rate `η / (1 + √2)`. -/
theorem univ_s_composable_sjoin {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {η : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₁ : UnivSComposable f g T₁ η)
    (hT₂ : UnivSComposable f g T₂ η) (hη : 0 < η) :
    UnivSComposable f g (sJoinMap g T₁ T₂ η) (η / silverRho) := by
  intro x₀ z
  unfold sJoinMap
  set xa := T₁ x₀
  set y₀ := xa - sJoinStep η • g xa
  set xe := T₂ y₀
  rw [univ_s_composable_sjoin_identity f g η (ne_of_gt hη) x₀ xa xe z]
  have hs_gt : (7 / 5 : ℝ) < Real.sqrt 2 := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 7 / 5)]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have hs_lt : Real.sqrt 2 < (3 / 2 : ℝ) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3 / 2)]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have hw1 : 0 ≤ 3 - 2 * Real.sqrt 2 := by linarith
  have hw2 : 0 ≤ Real.sqrt 2 - 1 := by linarith
  have hw3 : 0 ≤ (5 * Real.sqrt 2 - 7) * η + (3 - 2 * Real.sqrt 2) * η ^ 2 := by
    have h1 : 0 ≤ 5 * Real.sqrt 2 - 7 := by linarith
    nlinarith [sq_nonneg η]
  have hw4 : 0 ≤ (3 - 2 * Real.sqrt 2) * η := mul_nonneg hw1 (le_of_lt hη)
  have hw5 : 0 ≤ (Real.sqrt 2 - 1) * η ^ 2 := mul_nonneg hw2 (sq_nonneg η)
  have hU1 : 0 ≤ univSFunctional f g η x₀ xa z := hT₁ x₀ z
  have hU2 : 0 ≤ univSFunctional f g η y₀ xe z := hT₂ y₀ z
  have hU3 : 0 ≤ univSFunctional f g η y₀ xe xa := hT₂ y₀ xa
  have hU4 : 0 ≤ univSFunctional f g η y₀ xe xe := hT₂ y₀ xe
  have hI1 : 0 ≤ coerciveDefect f g xa z := hconv xa z
  have hI2 : 0 ≤ coerciveDefect f g xa xe := hconv xa xe
  have hI3 : 0 ≤ coerciveDefect f g xe xa := hconv xe xa
  nlinarith [mul_nonneg hw1 hU1, mul_nonneg hw1 hU2, mul_nonneg hw2 hU3, mul_nonneg hw2 hU4,
    mul_nonneg hw3 hI1, mul_nonneg hw4 hI2, mul_nonneg hw5 hI3]

/-- $k$-fold recursive `s-join` tree operator starting from base block `T₀ : E → E` of rate `η₀`:
    at level `0`, executes `T₀` (horizon `m`); at level `k + 1`, executes two level-`k` subtrees
    separated by gradient bridge step `sJoinStep (η₀ / silverRho ^ k)` (horizon `(m + 1) * 2^(k+1) - 1`). -/
noncomputable def iteratedSJoin (g : E → E) (T₀ : E → E) (η₀ : ℝ) : ℕ → (E → E)
  | 0 => T₀
  | k + 1 =>
    let Tk := iteratedSJoin g T₀ η₀ k
    sJoinMap g Tk Tk (η₀ / silverRho ^ k)

/-- Exact step-count recursion for `iteratedSJoin`: if `T₀` uses `m` gradient steps, then
    `iteratedSJoin g T₀ η₀ k` uses `(m + 1) * 2 ^ k - 1` gradient steps. -/
def iteratedHorizon (m k : ℕ) : ℕ := (m + 1) * 2 ^ k - 1

theorem iteratedHorizon_succ (m k : ℕ) :
    iteratedHorizon m (k + 1) = 2 * iteratedHorizon m k + 1 := by
  unfold iteratedHorizon
  have hpos : 1 ≤ (m + 1) * 2 ^ k := Nat.mul_pos (Nat.succ_pos m) (Nat.two_pow_pos k)
  rw [pow_succ, ← Nat.mul_assoc]
  generalize (m + 1) * 2 ^ k = X at hpos ⊢
  omega

/-- **All-$k$ Self-Inductive Fractal Tree Contraction Theorem:**
    For *any* $1$-smooth convex `(f, g)` on `E` and *any* base operator `T₀ : E → E` certified as
    `UnivSComposable f g T₀ η₀` (`η₀ > 0`), the $k$-fold recursive tree `iteratedSJoin g T₀ η₀ k`
    is `UnivSComposable` at rate `η₀ / (1 + √2)^k` for **every** `k ∈ ℕ`. -/
theorem univ_s_composable_iterated {f : E → ℝ} {g : E → E} {T₀ : E → E} {η₀ : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₀ : UnivSComposable f g T₀ η₀) (hη₀ : 0 < η₀) :
    ∀ k : ℕ, UnivSComposable f g (iteratedSJoin g T₀ η₀ k) (η₀ / silverRho ^ k)
  | 0 => by simpa [iteratedSJoin] using hT₀
  | k + 1 => by
    have ih := univ_s_composable_iterated hconv hT₀ hη₀ k
    have hρ : 0 < silverRho := silverRho_pos
    have hηk : 0 < η₀ / silverRho ^ k := div_pos hη₀ (pow_pos hρ k)
    have hstep := univ_s_composable_sjoin hconv ih ih hηk
    simpa [iteratedSJoin, div_div, pow_succ] using hstep

/-- **Exact Two-Square Hilbert-Space `f-Join` Identity:**
    At any stationary reference point `x_\star` (`g x_\star = 0`), `(1/2)‖x₀ - x_\star‖² - ((4/η - 3 + 2μ))(f(xe) - f(x_\star))`
    decomposes **identically** into three `U_η` terms, three Baillon–Haddad defects, and two Hilbert-space
    norm squares (with zero remainder!). -/
theorem univ_s_composable_fjoin_identity (f : E → ℝ) (g : E → E) (η μ : ℝ)
    (hη : η ≠ 0) (hD1 : 2 - η ≠ 0) (hD2 : 2 * η * μ - 3 * η + 3 ≠ 0)
    (x₀ xa xe xstar : E) (hgstar : g xstar = 0) :
    let y₀ := xa - μ • g xa
    let D₁ := 2 - η
    let D₂ := 2 * η * μ - 3 * η + 3
    let Nτ := 2 * η * μ - 3 * η + 4
    let c₀ := 1 / η ^ 2
    let c₁ := (η * μ - 2 * η + 2) * Nτ / (η ^ 2 * D₁ * D₂)
    let c₂ := (η * μ - η + 1) * Nτ / (η ^ 2 * D₁ * D₂)
    let la0 := (2 * η ^ 2 * μ ^ 2 - 3 * η ^ 2 * μ + 4 * η * μ - η + 1) / (η * D₂)
    let le0 := η * c₁
    let lea := η * c₂
    let Qgap := 2 + η - 3 * η ^ 2 - (2 * η - 5 * η ^ 2) * μ - 2 * η ^ 2 * μ ^ 2
    let v₁ := (xe - xstar) - (1 / η) • g xe - ((η * μ - η + 1) / D₂) • ((xa - xstar) - g xa)
    let v₂ := (xa - xstar) - ((2 * η * μ - 2 * η + 3) / η) • g xa
    (1 / 2 : ℝ) * ‖x₀ - xstar‖ ^ 2 - (Nτ / η) * (f xe - f xstar) =
      c₀ * univSFunctional f g η x₀ xa xstar +
      c₁ * univSFunctional f g η y₀ xe xstar +
      c₂ * univSFunctional f g η y₀ xe xa +
      la0 * coerciveDefect f g xa xstar +
      le0 * coerciveDefect f g xe xstar +
      lea * coerciveDefect f g xe xa +
      ((1 / 2 : ℝ) * (Nτ / D₁)) * ‖v₁‖ ^ 2 +
      ((1 / 2 : ℝ) * ((η * μ - η + 1) * Qgap / (D₁ * D₂ ^ 2))) * ‖v₂‖ ^ 2 := by
  intro y₀ D₁ D₂ Nτ c₀ c₁ c₂ la0 le0 lea Qgap v₁ v₂
  have hD1' : D₁ ≠ 0 := hD1
  have hD2' : D₂ ≠ 0 := hD2
  set a : E := x₀ - xstar
  set b : E := xa - xstar
  set c : E := xe - xstar
  set ga : E := g xa
  set ge : E := g xe
  set w₁ : E := (η * D₂) • c - D₂ • ge - (η * (η * μ - η + 1)) • (b - ga)
  set w₂ : E := η • b - (2 * η * μ - 2 * η + 3) • ga
  have hw1_eq : (η * D₂) • v₁ = w₁ := by
    dsimp only [v₁, w₁, b, c, ga, ge]
    have h1 : (η * D₂) * (1 / η) = D₂ := by field_simp
    have h2 : (η * D₂) * ((η * μ - η + 1) / D₂) = η * (η * μ - η + 1) := by field_simp
    simp only [smul_sub, smul_smul, h1, h2]
  have hw2_eq : η • v₂ = w₂ := by
    dsimp only [v₂, w₂, b, ga]
    have h1 : η * ((2 * η * μ - 2 * η + 3) / η) = 2 * η * μ - 2 * η + 3 := by field_simp
    simp only [smul_sub, smul_smul, h1]
  have hv1_norm : (η ^ 2 * D₂ ^ 2) * ‖v₁‖ ^ 2 = ‖w₁‖ ^ 2 := by
    have hsq : ‖(η * D₂) • v₁‖ ^ 2 = (η ^ 2 * D₂ ^ 2) * ‖v₁‖ ^ 2 := by
      rw [norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]; ring
    rw [hw1_eq] at hsq
    exact hsq.symm
  have hv2_norm : η ^ 2 * ‖v₂‖ ^ 2 = ‖w₂‖ ^ 2 := by
    have hsq : ‖η • v₂‖ ^ 2 = η ^ 2 * ‖v₂‖ ^ 2 := by
      rw [norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
    rw [hw2_eq] at hsq
    exact hsq.symm
  set K : ℝ := η ^ 2 * D₁ * D₂ ^ 2
  have hK : K ≠ 0 := mul_ne_zero (mul_ne_zero (pow_ne_zero 2 hη) hD1') (pow_ne_zero 2 hD2')
  have h2K : 2 * K ≠ 0 := mul_ne_zero two_ne_zero hK
  apply mul_right_cancel₀ h2K
  have e_lhs : ((1 / 2 : ℝ) * ‖x₀ - xstar‖ ^ 2 - (Nτ / η) * (f xe - f xstar)) * (2 * K) =
      K * ‖a‖ ^ 2 - 2 * η * D₁ * D₂ ^ 2 * Nτ * (f xe - f xstar) := by
    dsimp only [K, a]; field_simp
  have hc0K : c₀ * K = D₁ * D₂ ^ 2 := by dsimp only [c₀, K]; field_simp
  have hc1K : c₁ * K = D₂ * (η * μ - 2 * η + 2) * Nτ := by dsimp only [c₁, K]; field_simp
  have hc2K : c₂ * K = D₂ * (η * μ - η + 1) * Nτ := by dsimp only [c₂, K]; field_simp
  have hla0K : la0 * K = η * D₁ * D₂ * (2 * η ^ 2 * μ ^ 2 - 3 * η ^ 2 * μ + 4 * η * μ - η + 1) := by
    dsimp only [la0, K]; field_simp
  have hle0K : le0 * K = η * D₂ * (η * μ - 2 * η + 2) * Nτ := by dsimp only [le0, c₁, K]; field_simp
  have hleaK : lea * K = η * D₂ * (η * μ - η + 1) * Nτ := by dsimp only [lea, c₂, K]; field_simp
  have e_sq1 : ((1 / 2 : ℝ) * (Nτ / D₁)) * ‖v₁‖ ^ 2 * (2 * K) = Nτ * ‖w₁‖ ^ 2 := by
    calc ((1 / 2 : ℝ) * (Nτ / D₁)) * ‖v₁‖ ^ 2 * (2 * K)
        = (Nτ / D₁) * D₁ * ((η ^ 2 * D₂ ^ 2) * ‖v₁‖ ^ 2) := by dsimp only [K]; ring
      _ = Nτ * ‖w₁‖ ^ 2 := by rw [hv1_norm, div_mul_cancel₀ Nτ hD1']
  have e_sq2 : ((1 / 2 : ℝ) * ((η * μ - η + 1) * Qgap / (D₁ * D₂ ^ 2))) * ‖v₂‖ ^ 2 * (2 * K) =
      (η * μ - η + 1) * Qgap * ‖w₂‖ ^ 2 := by
    have hdd : D₁ * D₂ ^ 2 ≠ 0 := mul_ne_zero hD1' (pow_ne_zero 2 hD2')
    calc ((1 / 2 : ℝ) * ((η * μ - η + 1) * Qgap / (D₁ * D₂ ^ 2))) * ‖v₂‖ ^ 2 * (2 * K)
        = ((η * μ - η + 1) * Qgap / (D₁ * D₂ ^ 2)) * (D₁ * D₂ ^ 2) * (η ^ 2 * ‖v₂‖ ^ 2) := by
            dsimp only [K]; ring
      _ = (η * μ - η + 1) * Qgap * ‖w₂‖ ^ 2 := by rw [hv2_norm, div_mul_cancel₀ _ hdd]
  have e_u2 : ∀ (w : ℝ) (xs xt z : E),
      w * univSFunctional f g η xs xt z * (2 * K) =
      (w * K) * (η ^ 2 * ‖xs - z‖ ^ 2 - η ^ 2 * ‖xt - z‖ ^ 2 - (1 - η) * ‖g xt‖ ^ 2 -
        2 * (η - η ^ 2) * (f xt - f z) + 2 * η ^ 2 * ⟪xs - xt, g z⟫ - η * (1 - η) * ‖g z‖ ^ 2) := by
    intro w xs xt z; unfold univSFunctional; ring
  have e_def2 : ∀ (w : ℝ) (x y : E),
      w * coerciveDefect f g x y * (2 * K) =
      (w * K) * (2 * (f y - f x) - 2 * ⟪g x, y - x⟫ - ‖g x - g y‖ ^ 2) := by
    intro w x y; unfold coerciveDefect; ring
  rw [e_lhs, add_mul, add_mul, add_mul, add_mul, add_mul, add_mul, add_mul, e_sq1, e_sq2]
  simp only [e_u2, e_def2, hc0K, hc1K, hc2K, hla0K, hle0K, hleaK, hgstar]
  have hga : g xa = ga := rfl
  have hge : g xe = ge := rfl
  have h_x0_xs : x₀ - xstar = a := rfl
  have h_xa_xs : xa - xstar = b := rfl
  have h_xe_xs : xe - xstar = c := rfl
  have h_x0_xa : x₀ - xa = a - b := by dsimp only [a, b]; abel
  have h_y0_xs : y₀ - xstar = b - μ • ga := by dsimp only [y₀, b, ga]; abel
  have h_y0_xe : y₀ - xe = b - c - μ • ga := by dsimp only [y₀, b, c, ga]; abel
  have h_y0_xa : y₀ - xa = -(μ • ga) := by dsimp only [y₀, ga]; abel
  have h_xs_xa : xstar - xa = -b := by dsimp only [b]; abel
  have h_xs_xe : xstar - xe = -c := by dsimp only [c]; abel
  have h_xa_xe : xa - xe = b - c := by dsimp only [b, c]; abel
  have h_xe_xa : xe - xa = c - b := by dsimp only [b, c]; abel
  have hw1_def : w₁ = (η * D₂) • c - D₂ • ge - (η * (η * μ - η + 1)) • (b - ga) := rfl
  have hw2_def : w₂ = η • b - (2 * η * μ - 2 * η + 3) • ga := rfl
  rw [h_x0_xs, h_xa_xs, h_xe_xs, h_x0_xa, h_y0_xs, h_y0_xe, h_y0_xa, h_xs_xa, h_xs_xe, h_xa_xe, h_xe_xa,
    hw1_def, hw2_def, hga, hge]
  simp only [norm_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero, sub_zero,
    inner_zero_right, add_zero,
    ← real_inner_self_eq_norm_sq,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right, smul_sub]
  simp only [
    real_inner_comm b c, real_inner_comm b ga, real_inner_comm b ge,
    real_inner_comm c ga, real_inner_comm c ge,
    real_inner_comm ga ge]
  dsimp only [K, D₁, D₂, Nτ, Qgap]
  ring

/-- **Hilbert-Space `f-Join` Last-Iterate Objective Theorem:**
    For *any* $1$-smooth convex `(f, g)` on `E`, *any* stationary point `x_\star` (`g x_\star = 0`),
    *any* `UnivSComposable` operators `T₁, T₂ : E → E` of rate `η ∈ (0, 1]`, and *any* bridge step
    `μ ≥ 1` satisfying `2η²μ² + (2η - 5η²)μ ≤ 2 + η - 3η²`, the composed schedule `fJoinMap g T₁ T₂ μ`
    satisfies:
    $$f\bigl(\mathrm{fJoinMap}(x_0)\bigr) - f(x_\star) \le \frac{\|x_0 - x_\star\|^2}{2(4/\eta - 3 + 2\mu)}.$$ -/
theorem univ_s_composable_fjoin {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {η μ : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₁ : UnivSComposable f g T₁ η)
    (hT₂ : UnivSComposable f g T₂ η) (hη0 : 0 < η) (hη1 : η ≤ 1) (hμ1 : 1 ≤ μ)
    (hQ : 2 * η ^ 2 * μ ^ 2 + (2 * η - 5 * η ^ 2) * μ ≤ 2 + η - 3 * η ^ 2)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    f (fJoinMap g T₁ T₂ μ x₀) - f xstar ≤
      ‖x₀ - xstar‖ ^ 2 / (2 * (4 / η - 3 + 2 * μ)) := by
  unfold fJoinMap
  set xa := T₁ x₀
  set y₀ := xa - μ • g xa
  set xe := T₂ y₀
  have hD1 : 0 < 2 - η := by linarith
  have hD2 : 0 < 2 * η * μ - 3 * η + 3 := by nlinarith
  have hNτ : 0 < 2 * η * μ - 3 * η + 4 := by linarith
  have hId := univ_s_composable_fjoin_identity f g η μ (ne_of_gt hη0) (ne_of_gt hD1)
    (ne_of_gt hD2) x₀ xa xe xstar hgstar
  dsimp only at hId
  have hc0 : 0 ≤ (1 / η ^ 2 : ℝ) := by positivity
  have hnum1 : 0 ≤ η * μ - 2 * η + 2 := by nlinarith
  have hnum2 : 0 ≤ η * μ - η + 1 := by nlinarith
  have hμ0 : 0 ≤ μ - 1 := by linarith
  have h1η : 0 ≤ 1 - η := by linarith
  have hnum_la : 0 ≤ 2 * η ^ 2 * μ ^ 2 - 3 * η ^ 2 * μ + 4 * η * μ - η + 1 := by
    have hfac : 2 * η ^ 2 * μ ^ 2 - 3 * η ^ 2 * μ + 4 * η * μ - η + 1 =
        2 * η ^ 2 * μ * (μ - 1) + η * (1 - η) * μ + 3 * η * (μ - 1) + (2 * η + 1) := by ring
    rw [hfac]
    have h1 : 0 ≤ 2 * η ^ 2 * μ * (μ - 1) := by positivity
    have h2 : 0 ≤ η * (1 - η) * μ := by positivity
    have h3 : 0 ≤ 3 * η * (μ - 1) := by positivity
    linarith
  have hc1 : 0 ≤ (η * μ - 2 * η + 2) * (2 * η * μ - 3 * η + 4) /
      (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3)) := by positivity
  have hc2 : 0 ≤ (η * μ - η + 1) * (2 * η * μ - 3 * η + 4) /
      (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3)) := by positivity
  have hla0 : 0 ≤ (2 * η ^ 2 * μ ^ 2 - 3 * η ^ 2 * μ + 4 * η * μ - η + 1) /
      (η * (2 * η * μ - 3 * η + 3)) := by positivity
  have hle0 : 0 ≤ η * ((η * μ - 2 * η + 2) * (2 * η * μ - 3 * η + 4) /
      (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3))) := mul_nonneg (le_of_lt hη0) hc1
  have hlea : 0 ≤ η * ((η * μ - η + 1) * (2 * η * μ - 3 * η + 4) /
      (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3))) := mul_nonneg (le_of_lt hη0) hc2
  have hQgap : 0 ≤ 2 + η - 3 * η ^ 2 - (2 * η - 5 * η ^ 2) * μ - 2 * η ^ 2 * μ ^ 2 := by
    linarith
  have hsq1_w : 0 ≤ (1 / 2 : ℝ) * ((2 * η * μ - 3 * η + 4) / (2 - η)) := by positivity
  have hsq2_w : 0 ≤ (1 / 2 : ℝ) * ((η * μ - η + 1) *
      (2 + η - 3 * η ^ 2 - (2 * η - 5 * η ^ 2) * μ - 2 * η ^ 2 * μ ^ 2) /
      ((2 - η) * (2 * η * μ - 3 * η + 3) ^ 2)) := by positivity
  have hRHS : 0 ≤ (1 / 2 : ℝ) * ‖x₀ - xstar‖ ^ 2 - ((2 * η * μ - 3 * η + 4) / η) * (f xe - f xstar) := by
    rw [hId]
    have t1 : 0 ≤ (1 / η ^ 2) * univSFunctional f g η x₀ xa xstar := mul_nonneg hc0 (hT₁ x₀ xstar)
    have t2 : 0 ≤ ((η * μ - 2 * η + 2) * (2 * η * μ - 3 * η + 4) /
        (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3))) * univSFunctional f g η (xa - μ • g xa) xe xstar :=
      mul_nonneg hc1 (hT₂ y₀ xstar)
    have t3 : 0 ≤ ((η * μ - η + 1) * (2 * η * μ - 3 * η + 4) /
        (η ^ 2 * (2 - η) * (2 * η * μ - 3 * η + 3))) * univSFunctional f g η (xa - μ • g xa) xe xa :=
      mul_nonneg hc2 (hT₂ y₀ xa)
    have t4 := mul_nonneg hla0 (hconv xa xstar)
    have t5 := mul_nonneg hle0 (hconv xe xstar)
    have t6 := mul_nonneg hlea (hconv xe xa)
    have t7 := mul_nonneg hsq1_w
      (sq_nonneg ‖xe - xstar - (1 / η) • g xe - ((η * μ - η + 1) / (2 * η * μ - 3 * η + 3)) • (xa - xstar - g xa)‖)
    have t8 := mul_nonneg hsq2_w
      (sq_nonneg ‖xa - xstar - ((2 * η * μ - 2 * η + 3) / η) • g xa‖)
    linarith
  have hdenom_eq : 4 / η - 3 + 2 * μ = (2 * η * μ - 3 * η + 4) / η := by
    field_simp [ne_of_gt hη0]; ring
  rw [hdenom_eq]
  have hden_pos : 0 < 2 * ((2 * η * μ - 3 * η + 4) / η) := by positivity
  rw [le_div_iff₀ hden_pos]
  linarith

/-- **Closed-Form Optimal Golden-Ratio `f-Join` Root Theorem:**
    For every `η ∈ (0, 1]`, `μ = fJoinOptStep η` satisfies `1 ≤ μ` and annihilates the quadratic
    gap (`2η²μ² + (2η - 5η²)μ = 2 + η - 3η²`), certifying the exact optimal `f-join` objective bound
    with asymptotic rate constant `3 + √5 = 2 φ²`. -/
theorem univ_s_composable_fjoin_opt {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {η : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₁ : UnivSComposable f g T₁ η)
    (hT₂ : UnivSComposable f g T₂ η) (hη0 : 0 < η) (hη1 : η ≤ 1)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    f (fJoinMap g T₁ T₂ (fJoinOptStep η) x₀) - f xstar ≤
      ‖x₀ - xstar‖ ^ 2 / (2 * (4 / η - 3 + 2 * fJoinOptStep η)) := by
  have hdisc_nonneg : 0 ≤ η ^ 2 - 12 * η + 20 := by nlinarith [sq_nonneg η]
  have hμ1 : 1 ≤ fJoinOptStep η := by
    unfold fJoinOptStep
    rw [le_div_iff₀ (by linarith : (0 : ℝ) < 4 * η)]
    have hcmp : 2 - η ≤ Real.sqrt (η ^ 2 - 12 * η + 20) := by
      rw [← Real.sqrt_sq (by linarith : (0 : ℝ) ≤ 2 - η)]
      apply Real.sqrt_le_sqrt
      nlinarith
    linarith
  have hQ_eq : 2 * η ^ 2 * (fJoinOptStep η) ^ 2 + (2 * η - 5 * η ^ 2) * (fJoinOptStep η) =
      2 + η - 3 * η ^ 2 := by
    unfold fJoinOptStep
    set r := Real.sqrt (η ^ 2 - 12 * η + 20)
    have hr2 : r ^ 2 = η ^ 2 - 12 * η + 20 := Real.sq_sqrt hdisc_nonneg
    have h4η : (4 * η : ℝ) ≠ 0 := ne_of_gt (by linarith)
    field_simp [h4η]
    linear_combination 2 * hr2
  exact univ_s_composable_fjoin hconv hT₁ hT₂ hη0 hη1 hμ1 (le_of_eq hQ_eq) x₀ xstar hgstar

/-!
### Asymmetric $(\alpha, \beta)$ Zero-Remainder Universal `s-Join` Theorem

Extends the symmetric doubling theorem (`α = β = η`) to arbitrary unequal rates `α, β > 0`,
enabling certified recursive composition for **every integer horizon** `N ∈ ℕ` (not merely
dyadic horizons `(m + 1) · 2^k - 1`).
-/

/-- Exact asymmetric `s-join` combined contraction rate:
    `sJoinRate α β = 2αβ / (α + β + √(α² + 6αβ + β²))`,
    the unique positive root of `g² + (α + β) g = α β`. -/
noncomputable def sJoinRate (α β : ℝ) : ℝ :=
  2 * α * β / (α + β + Real.sqrt (α ^ 2 + 6 * α * β + β ^ 2))

/-- Exact asymmetric `s-join` bridge stepsize `μ_s(α, β) = 1 + sJoinRate α β / (α * β)`. -/
noncomputable def sJoinStepAsym (α β : ℝ) : ℝ :=
  1 + sJoinRate α β / (α * β)

/-- Asymmetric `s-join` composition of two operators `T₁` (rate `α`) and `T₂` (rate `β`) across
    gradient bridge step `μ_s(α, β)`: `x₀ ↦ T₂ (T₁ x₀ - μ_s(α, β) • g (T₁ x₀))`. -/
noncomputable def sJoinMapAsym (g : E → E) (T₁ T₂ : E → E) (α β : ℝ) (x₀ : E) : E :=
  let xa := T₁ x₀
  T₂ (xa - sJoinStepAsym α β • g xa)

theorem sJoinRate_comm (α β : ℝ) : sJoinRate α β = sJoinRate β α := by
  unfold sJoinRate
  have h1 : α ^ 2 + 6 * α * β + β ^ 2 = β ^ 2 + 6 * β * α + α ^ 2 := by ring
  rw [h1]
  ring_nf

theorem sJoinRate_pos {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) : 0 < sJoinRate α β := by
  unfold sJoinRate
  have hsq : 0 ≤ Real.sqrt (α ^ 2 + 6 * α * β + β ^ 2) := Real.sqrt_nonneg _
  exact div_pos (by positivity) (by linarith)

theorem sJoinRate_eq_half_sub {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    sJoinRate α β = (Real.sqrt (α ^ 2 + 6 * α * β + β ^ 2) - (α + β)) / 2 := by
  unfold sJoinRate
  set s := Real.sqrt (α ^ 2 + 6 * α * β + β ^ 2)
  have hs_nonneg : 0 ≤ s := Real.sqrt_nonneg _
  have hden : α + β + s ≠ 0 := by linarith
  have hs2 : s ^ 2 = α ^ 2 + 6 * α * β + β ^ 2 := Real.sq_sqrt (by positivity)
  rw [div_eq_div_iff hden two_ne_zero]
  nlinarith [hs2]

/-- Exact quadratic equation `r² + (α + β) r = α β` satisfied by `r = sJoinRate α β`. -/
theorem sJoinRate_quad {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    (sJoinRate α β) ^ 2 + (α + β) * sJoinRate α β = α * β := by
  rw [sJoinRate_eq_half_sub hα hβ]
  have hs2 : (Real.sqrt (α ^ 2 + 6 * α * β + β ^ 2)) ^ 2 = α ^ 2 + 6 * α * β + β ^ 2 :=
    Real.sq_sqrt (by positivity)
  nlinarith [hs2]

theorem sJoinRate_lt_left {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) : sJoinRate α β < α := by
  have hq := sJoinRate_quad hα hβ
  have hr := sJoinRate_pos hα hβ
  nlinarith

theorem sJoinRate_lt_right {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) : sJoinRate α β < β := by
  rw [sJoinRate_comm]
  exact sJoinRate_lt_left hβ hα

theorem sJoinRate_self {η : ℝ} (hη : 0 < η) : sJoinRate η η = η / silverRho := by
  unfold sJoinRate silverRho
  have hrad : η ^ 2 + 6 * η * η + η ^ 2 = (2 * η) ^ 2 * 2 := by ring
  rw [hrad, Real.sqrt_mul (sq_nonneg (2 * η)), Real.sqrt_sq (by linarith)]
  have h1 : 1 + Real.sqrt 2 ≠ 0 := by linarith [Real.sqrt_nonneg 2]
  have h2 : η + η + 2 * η * Real.sqrt 2 = 2 * η * (1 + Real.sqrt 2) := by ring
  rw [h2]
  field_simp [ne_of_gt hη, h1]

theorem sJoinRate_strictMono_left {α₁ α₂ β : ℝ} (hα₁ : 0 < α₁) (hα : α₁ < α₂) (hβ : 0 < β) :
    sJoinRate α₁ β < sJoinRate α₂ β := by
  by_contra hle
  have hle' : sJoinRate α₂ β ≤ sJoinRate α₁ β := not_lt.mp hle
  have hα₂ : 0 < α₂ := lt_trans hα₁ hα
  have hr₁ := sJoinRate_pos hα₁ hβ
  have hr₂ := sJoinRate_pos hα₂ hβ
  have hlt₁ := sJoinRate_lt_right hα₁ hβ
  have hlt₂ := sJoinRate_lt_right hα₂ hβ
  have hq₁ := sJoinRate_quad hα₁ hβ
  have hq₂ := sJoinRate_quad hα₂ hβ
  -- From r² + (α + β)r = αβ, α(β - r) = r(r + β).
  have heq₁ : α₁ * (β - sJoinRate α₁ β) = sJoinRate α₁ β * (sJoinRate α₁ β + β) := by linarith
  have heq₂ : α₂ * (β - sJoinRate α₂ β) = sJoinRate α₂ β * (sJoinRate α₂ β + β) := by linarith
  have h1 : sJoinRate α₂ β * (sJoinRate α₂ β + β) ≤ sJoinRate α₁ β * (sJoinRate α₁ β + β) := by
    nlinarith
  have h2 : α₁ * (β - sJoinRate α₁ β) < α₂ * (β - sJoinRate α₂ β) := by nlinarith
  linarith

theorem lt_sJoinRate_of_quad {α β c : ℝ} (hα : 0 < α) (hβ : 0 < β) (hc : 0 < c)
    (hq : c ^ 2 + (α + β) * c < α * β) : c < sJoinRate α β := by
  by_contra hle
  have hle' : sJoinRate α β ≤ c := not_lt.mp hle
  have hr := sJoinRate_pos hα hβ
  have hqr := sJoinRate_quad hα hβ
  nlinarith

theorem sJoinRate_lt_of_quad {α β c : ℝ} (hα : 0 < α) (hβ : 0 < β) (hc : 0 < c)
    (hq : α * β < c ^ 2 + (α + β) * c) : sJoinRate α β < c := by
  by_contra hle
  have hle' : c ≤ sJoinRate α β := not_lt.mp hle
  have hr := sJoinRate_pos hα hβ
  have hqr := sJoinRate_quad hα hβ
  nlinarith

theorem sJoinRate_strictMono_right {α β₁ β₂ : ℝ} (hα : 0 < α) (hβ₁ : 0 < β₁) (hβ : β₁ < β₂) :
    sJoinRate α β₁ < sJoinRate α β₂ := by
  rw [sJoinRate_comm α β₁, sJoinRate_comm α β₂]
  exact sJoinRate_strictMono_left hβ₁ hβ hα

theorem sJoinRate_mono {α₁ α₂ β₁ β₂ : ℝ} (hα₁ : 0 < α₁) (hα : α₁ ≤ α₂)
    (hβ₁ : 0 < β₁) (hβ : β₁ ≤ β₂) :
    sJoinRate α₁ β₁ ≤ sJoinRate α₂ β₂ := by
  have h1 : sJoinRate α₁ β₁ ≤ sJoinRate α₂ β₁ := by
    rcases eq_or_lt_of_le hα with rfl | hlt
    · exact le_refl _
    · exact le_of_lt (sJoinRate_strictMono_left hα₁ hlt hβ₁)
  have h2 : sJoinRate α₂ β₁ ≤ sJoinRate α₂ β₂ := by
    rcases eq_or_lt_of_le hβ with rfl | hlt
    · exact le_refl _
    · exact le_of_lt (sJoinRate_strictMono_right (lt_of_lt_of_le hα₁ hα) hβ₁ hlt)
  exact le_trans h1 h2

/-- **Exact 7-Weight Zero-Remainder Asymmetric $(\alpha, \beta)$ Hilbert-Space `s-Join` Identity:**
    For *any* vectors `x₀, xa, xe, z ∈ E`, *any* `(f, g)`, and *any* `α, β > 0`, setting
    `r = sJoinRate α β` and `y₀ = xa - sJoinStepAsym α β • g xa`, `U_r(x₀, xe; z)` decomposes
    **identically** into a strictly positive conic combination of `U_α`, three `U_β` evaluations,
    and three Baillon–Haddad cocoercivity defects with **zero remainder**. -/
theorem univ_s_composable_sjoin_asym_identity (f : E → ℝ) (g : E → E) (α β : ℝ)
    (hα : 0 < α) (hβ : 0 < β) (x₀ xa xe z : E) :
    let r := sJoinRate α β
    let y₀ := xa - sJoinStepAsym α β • g xa
    univSFunctional f g r x₀ xe z =
      (r ^ 2 / α ^ 2) * univSFunctional f g α x₀ xa z +
      (r ^ 2 / β ^ 2) * univSFunctional f g β y₀ xe z +
      (2 * α * r / (α + r) ^ 2) * univSFunctional f g β y₀ xe xa +
      (2 * α * r / (α + r) ^ 2) * univSFunctional f g β y₀ xe xe +
      (r ^ 2 * (α ^ 2 + α * r + α - r) / (α * (α + r))) * coerciveDefect f g xa z +
      (2 * r ^ 3 / ((α - r) * (α + r))) * coerciveDefect f g xa xe +
      (2 * α * r ^ 3 / (α - r) ^ 2) * coerciveDefect f g xe xa := by
  intro r y₀
  have hr_pos : 0 < r := sJoinRate_pos hα hβ
  have hr_lt_α : r < α := sJoinRate_lt_left hα hβ
  have hquad : r ^ 2 + (α + β) * r = α * β := sJoinRate_quad hα hβ
  have hα_ne : α ≠ 0 := ne_of_gt hα
  have hβ_ne : β ≠ 0 := ne_of_gt hβ
  have hr_ne : r ≠ 0 := ne_of_gt hr_pos
  have hαmr_ne : α - r ≠ 0 := ne_of_gt (by linarith)
  have hαpr_ne : α + r ≠ 0 := ne_of_gt (by linarith)
  have hβ_eq : β = r * (α + r) / (α - r) := by
    rw [eq_div_iff hαmr_ne]
    linarith
  have hμ_eq : sJoinStepAsym α β = 1 + (α - r) / (α * (α + r)) := by
    unfold sJoinStepAsym
    change 1 + r / (α * β) = 1 + (α - r) / (α * (α + r))
    rw [hβ_eq]
    field_simp [hα_ne, hr_ne, hαmr_ne, hαpr_ne]
  unfold univSFunctional coerciveDefect
  set a : E := x₀ - z
  set b : E := xa - z
  set c : E := xe - z
  set ga : E := g xa
  set ge : E := g xe
  set gz : E := g z
  set μ : ℝ := sJoinStepAsym α β
  have h_x0_xe : x₀ - xe = a - c := by dsimp only [a, c]; abel
  have h_x0_xa : x₀ - xa = a - b := by dsimp only [a, b]; abel
  have h_y0_z : y₀ - z = b - μ • ga := by dsimp only [y₀, b, μ, ga]; abel
  have h_y0_xe : y₀ - xe = b - c - μ • ga := by dsimp only [y₀, b, c, μ, ga]; abel
  have h_y0_xa : y₀ - xa = -(μ • ga) := by dsimp only [y₀, μ, ga]; abel
  have h_xe_xa : xe - xa = c - b := by dsimp only [b, c]; abel
  have h_xa_xe : xa - xe = b - c := by dsimp only [b, c]; abel
  have h_z_xa : z - xa = -b := by dsimp only [b]; abel
  have h_xe_xe : xe - xe = (0 : E) := sub_self xe
  rw [h_x0_xe, h_x0_xa, h_y0_z, h_y0_xe, h_y0_xa, h_xe_xa, h_xa_xe, h_z_xa, h_xe_xe]
  simp only [norm_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero, sub_zero,
    ← real_inner_self_eq_norm_sq,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [
    real_inner_comm b c, real_inner_comm b ga, real_inner_comm b ge,
    real_inner_comm c ga, real_inner_comm c ge,
    real_inner_comm ga ge, real_inner_comm ga gz]
  rw [show μ = 1 + (α - r) / (α * (α + r)) from hμ_eq, hβ_eq]
  field_simp [hα_ne, hr_ne, hαmr_ne, hαpr_ne]
  ring

/-- **Asymmetric $(\alpha, \beta)$ Hilbert-Space `s-Join` Theorem:**
    If `(f, g)` is $1$-smooth convex on `E`, `T₁` is `UnivSComposable` at rate `α > 0`, and `T₂` is
    `UnivSComposable` at rate `β > 0`, then `sJoinMapAsym g T₁ T₂ α β` is `UnivSComposable` at
    rate `sJoinRate α β = 2αβ / (α + β + √(α² + 6αβ + β²))`. -/
theorem univ_s_composable_sjoin_asym {f : E → ℝ} {g : E → E} {T₁ T₂ : E → E} {α β : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₁ : UnivSComposable f g T₁ α)
    (hT₂ : UnivSComposable f g T₂ β) (hα : 0 < α) (hβ : 0 < β) :
    UnivSComposable f g (sJoinMapAsym g T₁ T₂ α β) (sJoinRate α β) := by
  intro x₀ z
  unfold sJoinMapAsym
  set xa := T₁ x₀
  set y₀ := xa - sJoinStepAsym α β • g xa
  set xe := T₂ y₀
  set r := sJoinRate α β
  rw [univ_s_composable_sjoin_asym_identity f g α β hα hβ x₀ xa xe z]
  have hr_pos : 0 < r := sJoinRate_pos hα hβ
  have hr_lt_α : r < α := sJoinRate_lt_left hα hβ
  have hαmr : 0 < α - r := by linarith
  have hαpr : 0 < α + r := by linarith
  have hw1 : 0 ≤ r ^ 2 / α ^ 2 := by positivity
  have hw2 : 0 ≤ r ^ 2 / β ^ 2 := by positivity
  have hw3 : 0 ≤ 2 * α * r / (α + r) ^ 2 := by positivity
  have hw5 : 0 ≤ r ^ 2 * (α ^ 2 + α * r + α - r) / (α * (α + r)) := by
    have hnum : 0 ≤ α ^ 2 + α * r + α - r := by nlinarith
    positivity
  have hw6 : 0 ≤ 2 * r ^ 3 / ((α - r) * (α + r)) := by positivity
  have hw7 : 0 ≤ 2 * α * r ^ 3 / (α - r) ^ 2 := by positivity
  have hU1 : 0 ≤ univSFunctional f g α x₀ xa z := hT₁ x₀ z
  have hU2 : 0 ≤ univSFunctional f g β y₀ xe z := hT₂ y₀ z
  have hU3 : 0 ≤ univSFunctional f g β y₀ xe xa := hT₂ y₀ xa
  have hU4 : 0 ≤ univSFunctional f g β y₀ xe xe := hT₂ y₀ xe
  have hI1 : 0 ≤ coerciveDefect f g xa z := hconv xa z
  have hI2 : 0 ≤ coerciveDefect f g xa xe := hconv xa xe
  have hI3 : 0 ≤ coerciveDefect f g xe xa := hconv xe xa
  nlinarith [mul_nonneg hw1 hU1, mul_nonneg hw2 hU2, mul_nonneg hw3 hU3, mul_nonneg hw3 hU4,
    mul_nonneg hw5 hI1, mul_nonneg hw6 hI2, mul_nonneg hw7 hI3]

/-! ### Sharp Last-Iterate Objective Conversion, Recursive Objective Witness `F_D`, and Compact Worked `B₂` -/

/-- Sharp last-iterate objective coefficient `τ(η) = η / (2 * (2 - η))` (Grimmer–Shu–Wang Prop. 1). -/
noncomputable def sharpObjCoeff (η : ℝ) : ℝ :=
  η / (2 * (2 - η))

/-- Strict monotonicity of `sharpObjCoeff` on `(0, 1]`. -/
theorem sharpObjCoeff_strictMono {η₁ η₂ : ℝ} (h1 : 0 < η₁) (hlt : η₁ < η₂) (h2 : η₂ ≤ 1) :
    sharpObjCoeff η₁ < sharpObjCoeff η₂ := by
  unfold sharpObjCoeff
  have hd1 : 0 < 2 * (2 - η₁) := by linarith
  have hd2 : 0 < 2 * (2 - η₂) := by linarith
  rw [div_lt_div_iff₀ hd1 hd2]
  nlinarith

/-- **Sharp Last-Iterate Objective Bound from `UnivSComposable`:**
    Adding `η * I(T x₀, x_\star) ≥ 0` to `U_η(x₀, T x₀; x_\star) ≥ 0` and completing the square
    gives `η(2 - η)(f(T x₀) - f(x_\star)) + ½‖η(T x₀ - x_\star) - g(T x₀)‖² ≤ (η²/2)‖x₀ - x_\star‖²`,
    yielding the sharp objective bound `f(T x₀) - f(x_\star) ≤ (η / (2 * (2 - η))) * ‖x₀ - x_\star‖²`
    for all `0 < η ≤ 1`. -/
theorem univ_s_composable_obj_bound_sharp {f : E → ℝ} {g : E → E} {T : E → E} {η : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT : UnivSComposable f g T η)
    (hη0 : 0 < η) (hη1 : η ≤ 1) (x₀ xstar : E) (hg : g xstar = 0) :
    f (T x₀) - f xstar ≤ sharpObjCoeff η * ‖x₀ - xstar‖ ^ 2 := by
  have hU := hT x₀ xstar
  have hI := hconv (T x₀) xstar
  unfold univSFunctional at hU
  unfold coerciveDefect at hI
  rw [hg, norm_zero, inner_zero_right] at hU
  rw [hg, sub_zero] at hI
  set d : E := T x₀ - xstar
  set h : E := g (T x₀)
  have hsub : xstar - T x₀ = -d := by dsimp only [d]; abel
  rw [hsub, inner_neg_right] at hI
  have hsq : 0 ≤ (1 / 2 : ℝ) * ‖η • d - h‖ ^ 2 := by positivity
  have hnorm : ‖η • d - h‖ ^ 2 = η ^ 2 * ‖d‖ ^ 2 - 2 * η * ⟪h, d⟫ + ‖h‖ ^ 2 := by
    simp only [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_comm d h]
    ring
  have hcomb : (η * (2 - η)) * (f (T x₀) - f xstar) + (1 / 2 : ℝ) * ‖η • d - h‖ ^ 2 ≤
      (η ^ 2 / 2) * ‖x₀ - xstar‖ ^ 2 := by
    rw [hnorm]
    have hmul : 0 ≤ η * (f xstar - f (T x₀) + ⟪h, d⟫ - (1 / 2 : ℝ) * ‖h‖ ^ 2) :=
      mul_nonneg (le_of_lt hη0) (by linarith [hI])
    linarith [hU, hmul]
  have hle : (η * (2 - η)) * (f (T x₀) - f xstar) ≤ (η ^ 2 / 2) * ‖x₀ - xstar‖ ^ 2 := by linarith
  unfold sharpObjCoeff
  rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith : (0 : ℝ) < 2 * (2 - η))]
  have hmul2 : (f (T x₀) - f xstar) * (2 * (2 - η)) * η ≤ (η * ‖x₀ - xstar‖ ^ 2) * η := by linarith
  exact le_of_mul_le_mul_right hmul2 hη0

/-- **Recursive Objective Witness Functional** `F_D(y, e, w; z)`:
    `F_D(y, e, w; z) = (‖y - z⁺‖² - ‖w - z⁺‖²) / 2 - D (f(e) - f(z) + ½‖g(z)‖²)` where `z⁺ = z - g(z)`.
    Enables asymmetric recursive `f-Join` composition against the full `OBS-F` dynamic program. -/
noncomputable def objWitnessFunctional (f : E → ℝ) (g : E → E) (D : ℝ) (y e w z : E) : ℝ :=
  let zp := z - g z
  (‖y - zp‖ ^ 2 - ‖w - zp‖ ^ 2) / 2 - D * (f e - f z + (1 / 2 : ℝ) * ‖g z‖ ^ 2)

/-- Base case (`D = 1, e = y, w = y - g y`): `F₁(y, y, y - g y; z) = I(y, z)` identically. -/
theorem objWitness_base (f : E → ℝ) (g : E → E) (y z : E) :
    objWitnessFunctional f g 1 y y (y - g y) z = coerciveDefect f g y z := by
  unfold objWitnessFunctional coerciveDefect
  dsimp only
  set u : E := y - z
  set gy : E := g y
  set gz : E := g z
  have h1 : y - (z - gz) = u + gz := by dsimp only [u, gz]; abel
  have h2 : (y - gy) - (z - gz) = u - (gy - gz) := by dsimp only [u, gy, gz]; abel
  have h3 : z - y = -u := by dsimp only [u]; abel
  rw [h1, h2, h3]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_sub_left,
    inner_sub_right, inner_neg_right, real_inner_comm gz u, real_inner_comm gy u,
    real_inner_comm gz gy]
  ring

/-- Specializing `F_D(y, e, w; z) ≥ 0` at a stationary point `xstar` (`g xstar = 0`) yields
    `f e - f xstar ≤ (1 / (2 * D)) * ‖y - xstar‖²`. -/
theorem objWitness_obj_bound {f : E → ℝ} {g : E → E} {D : ℝ} {y e w xstar : E}
    (hF : 0 ≤ objWitnessFunctional f g D y e w xstar) (hD : 0 < D) (hg : g xstar = 0) :
    f e - f xstar ≤ (1 / (2 * D)) * ‖y - xstar‖ ^ 2 := by
  unfold objWitnessFunctional at hF
  dsimp only at hF
  rw [hg, sub_zero, norm_zero] at hF
  have hwn : 0 ≤ ‖w - xstar‖ ^ 2 := sq_nonneg _
  have hle : D * (f e - f xstar) ≤ ‖y - xstar‖ ^ 2 / 2 := by linarith
  rw [div_mul_eq_mul_div, one_mul, le_div_iff₀ (by positivity : (0 : ℝ) < 2 * D)]
  linarith

/-- **Exact 4-Term Zero-Remainder Recursive Objective `f-Join` Identity:**
    For any `A > 0, D > 0` and `r > 1` solving `D * r * (r - 1) = 2 * A`, setting
    `y = a - (1 + A / r) • g a` and `v = r • w + (1 - r) • (a - g a)`,
    `F_{r² D}(x, e, v; z) = A² U_{1/A}(x, a; z) + (A + 1) I(a, z) + r F_D(y, e, w; z) + (r² - r) F_D(y, e, w; a)`. -/
theorem objWitness_fjoin_identity (f : E → ℝ) (g : E → E) (A D r : ℝ)
    (hA : A ≠ 0) (hr : r ≠ 0) (hquad : D * r * (r - 1) = 2 * A)
    (x a e w z : E) :
    let y := a - (1 + A / r) • g a
    let v := r • w + (1 - r) • (a - g a)
    objWitnessFunctional f g (r ^ 2 * D) x e v z =
      A ^ 2 * univSFunctional f g (1 / A) x a z +
      (A + 1) * coerciveDefect f g a z +
      r * objWitnessFunctional f g D y e w z +
      (r ^ 2 - r) * objWitnessFunctional f g D y e w a := by
  intro y v
  unfold objWitnessFunctional univSFunctional coerciveDefect
  dsimp only
  set ux : E := x - z
  set ua : E := a - z
  set uw : E := w - z
  set ga : E := g a
  set gz : E := g z
  have hx_zp : x - (z - gz) = ux + gz := by dsimp only [ux, gz]; abel
  have hv_zp : v - (z - gz) = r • uw + (1 - r) • ua - (1 - r) • ga + gz := by
    dsimp only [v, uw, ua, ga, gz]; module
  have hx_a : x - a = ux - ua := by dsimp only [ux, ua]; abel
  have hz_a : z - a = -ua := by dsimp only [ua]; abel
  have hy_zp : y - (z - gz) = ua - (1 + A / r) • ga + gz := by
    dsimp only [y, ua, ga, gz]; abel
  have hw_zp : w - (z - gz) = uw + gz := by dsimp only [uw, gz]; abel
  have hy_ap : y - (a - ga) = -((A / r) • ga) := by
    dsimp only [y, ga]; module
  have hw_ap : w - (a - ga) = uw - ua + ga := by dsimp only [uw, ua, ga]; abel
  rw [hx_zp, hv_zp, hx_a, hz_a, hy_zp, hw_zp, hy_ap, hw_ap]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [real_inner_comm ua ux, real_inner_comm uw ux, real_inner_comm ga ux, real_inner_comm gz ux,
    real_inner_comm uw ua, real_inner_comm ga ua, real_inner_comm gz ua,
    real_inner_comm ga uw, real_inner_comm gz uw, real_inner_comm gz ga]
  have hrm1 : r - 1 ≠ 0 := by
    intro h0; rw [h0, mul_zero] at hquad; exact hA (by linarith)
  have hD_eq : D = 2 * A / (r * (r - 1)) := by
    field_simp [hr, hrm1]; linarith
  rw [hD_eq]
  field_simp [hA, hr, hrm1]
  ring

/-- **Recursive Objective `f-Join` Theorem:**
    Composing a `UnivSComposable` prefix of rate `1 / A` (`A > 0`) with a suffix admitting
    a witness `F_D(y, e, w; z) ≥ 0` (`∀ z`) yields a witness of rate `r² D = (4A + D + √(D² + 8AD)) / 2`. -/
theorem objWitness_fjoin {f : E → ℝ} {g : E → E} {T₁ : E → E} {A D : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT₁ : UnivSComposable f g T₁ (1 / A))
    (hA : 0 < A) (hD : 0 < D) (x e w : E)
    (hF : ∀ z : E, 0 ≤ objWitnessFunctional f g D
      (T₁ x - (1 + A / ((1 + Real.sqrt (1 + 8 * A / D)) / 2)) • g (T₁ x)) e w z) :
    let r := (1 + Real.sqrt (1 + 8 * A / D)) / 2
    let a := T₁ x
    let v := r • w + (1 - r) • (a - g a)
    ∀ z : E, 0 ≤ objWitnessFunctional f g (r ^ 2 * D) x e v z := by
  intro r a v z
  have h8AD : 0 < 8 * A / D := by positivity
  have hdisc : 0 < 1 + 8 * A / D := by linarith
  have hsq : (Real.sqrt (1 + 8 * A / D)) ^ 2 = 1 + 8 * A / D := Real.sq_sqrt (le_of_lt hdisc)
  have hgt1 : 1 < Real.sqrt (1 + 8 * A / D) := by
    calc (1 : ℝ) = Real.sqrt 1 := Real.sqrt_one.symm
      _ < Real.sqrt (1 + 8 * A / D) := Real.sqrt_lt_sqrt (by norm_num) (by linarith)
  have hr1 : 1 < r := by dsimp only [r]; linarith
  have hr0 : 0 < r := by linarith
  have hquad : D * r * (r - 1) = 2 * A := by
    have hD_ne : D ≠ 0 := ne_of_gt hD
    have h1 : 4 * (r * (r - 1)) = (Real.sqrt (1 + 8 * A / D)) ^ 2 - 1 := by dsimp only [r]; ring
    rw [hsq] at h1
    have h2 : 4 * D * (r * (r - 1)) = D * (8 * A / D) := by nlinarith
    have h3 : D * (8 * A / D) = 8 * A := mul_div_cancel₀ (8 * A) hD_ne
    linarith
  rw [objWitness_fjoin_identity f g A D r (ne_of_gt hA) (ne_of_gt hr0) hquad x a e w z]
  have hw1 : 0 ≤ A ^ 2 := by positivity
  have hw2 : 0 ≤ A + 1 := by linarith
  have hw3 : 0 ≤ r := le_of_lt hr0
  have hw4 : 0 ≤ r ^ 2 - r := by nlinarith
  have hFz : 0 ≤ objWitnessFunctional f g D (a - (1 + A / r) • g a) e w z := hF z
  have hFa : 0 ≤ objWitnessFunctional f g D (a - (1 + A / r) • g a) e w a := hF a
  nlinarith [mul_nonneg hw1 (hT₁ x z), mul_nonneg hw2 (hconv a z),
    mul_nonneg hw3 hFz, mul_nonneg hw4 hFa]

/-- **Exact Witness-Reduction Identity (`objWitness_from_univ_s`):**
    Any universally `s`-composable operator of rate `1 / A` directly induces an objective witness
    of rate `2A - 1` via `w = e - A • g e`, for every reference point `z ∈ E`:
    `F_{2A - 1}(x, e, e - A • g e; z) = A² U_{1/A}(x, e; z) + A I(e, z)`.
    Substituting `D = 2A - 1` into `objWitness_fjoin` recovers the golden-ratio `f-Join` bound. -/
theorem objWitness_from_univ_s (f : E → ℝ) (g : E → E) (A : ℝ) (hA : A ≠ 0) (x e z : E) :
    objWitnessFunctional f g (2 * A - 1) x e (e - A • g e) z =
      A ^ 2 * univSFunctional f g (1 / A) x e z + A * coerciveDefect f g e z := by
  unfold objWitnessFunctional univSFunctional coerciveDefect
  dsimp only
  set ux : E := x - z
  set ue : E := e - z
  set ge : E := g e
  set gz : E := g z
  have hx_zp : x - (z - gz) = ux + gz := by dsimp only [ux, gz]; abel
  have hw_zp : (e - A • ge) - (z - gz) = ue - A • ge + gz := by dsimp only [ue, ge, gz]; abel
  have hx_e : x - e = ux - ue := by dsimp only [ux, ue]; abel
  have hz_e : z - e = -ue := by dsimp only [ue]; abel
  rw [hx_zp, hw_zp, hx_e, hz_e]
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_neg_left, inner_neg_right,
    real_inner_smul_left, real_inner_smul_right]
  simp only [real_inner_comm ue ux, real_inner_comm ge ux, real_inner_comm gz ux,
    real_inner_comm ge ue, real_inner_comm gz ue, real_inner_comm gz ge]
  field_simp [hA]
  ring

/-- **Objective Witness Induced by a `UnivSComposable` Operator (`objWitness_of_univSComposable`):**
    If `T` is `UnivSComposable` at rate `1 / A` (`A > 0`), then `F_{2A-1}(x, T x, T x - A • g (T x); z) ≥ 0`
    for every `x, z ∈ E`. -/
theorem objWitness_of_univSComposable {f : E → ℝ} {g : E → E} {T : E → E} {A : ℝ}
    (hconv : IsOneSmoothConvex f g) (hT : UnivSComposable f g T (1 / A)) (hA : 0 < A) (x z : E) :
    0 ≤ objWitnessFunctional f g (2 * A - 1) x (T x) (T x - A • g (T x)) z := by
  rw [objWitness_from_univ_s f g A (ne_of_gt hA) x (T x) z]
  nlinarith [mul_nonneg (sq_nonneg A) (hT x z), mul_nonneg (le_of_lt hA) (hconv (T x) z)]

/-- **Compact Hand-Checkable 2-Step Convex Base Block (`γ₀ = γ₁ = 54/35, β₁ = 1/27, η = 7/29`):**
    Direct exact Hilbert-space proof of universal `s`-composability for the worked illustrative
    certificate in Section 4.1 (`0` matrix encoding, verified purely by polynomial expansion). -/
theorem hb_b2_compact_worked_certified {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (x₀ z : E) :
    let x₁ := x₀ - (54 / 35 : ℝ) • g x₀
    let x₂ := x₁ + (1 / 27 : ℝ) • (x₁ - x₀) - (54 / 35 : ℝ) • g x₁
    0 ≤ univSFunctional f g (7 / 29 : ℝ) x₀ x₂ z := by
  intro x₁ x₂
  set g₀ : E := g x₀
  set g₁ : E := g x₁
  set g₂ : E := g x₂
  set gz : E := g z
  set v : E := g₀ - g₂
  set w : E := g₁ - g₂
  have hx1_eq : x₁ = x₀ - (54 / 35 : ℝ) • g₀ := rfl
  have hx2_eq : x₂ = x₀ - (8 / 5 : ℝ) • g₀ - (54 / 35 : ℝ) • g₁ := by
    dsimp only [x₂, x₁, g₀, g₁]; module
  have hid : univSFunctional f g (7 / 29 : ℝ) x₀ x₂ z / ((7 / 29 : ℝ) ^ 2) =
      (8 / 5 : ℝ) * coerciveDefect f g x₀ z +
      (54 / 35 : ℝ) * coerciveDefect f g x₁ z +
      (116 / 55 : ℝ) * coerciveDefect f g x₁ x₀ +
      (28 / 55 : ℝ) * coerciveDefect f g x₀ x₂ +
      (48357 / 10780 : ℝ) * coerciveDefect f g x₁ x₂ +
      (1595 / 196 : ℝ) * coerciveDefect f g x₂ x₁ +
      (5488 * ‖v‖ ^ 2 + 5654 * ⟪v, w⟫ + 10033 * ‖w‖ ^ 2) / 377300 := by
    unfold univSFunctional coerciveDefect
    set u : E := x₀ - z
    have h0z : z - x₀ = -u := by dsimp only [u]; abel
    have h1z : z - x₁ = -u + (54 / 35 : ℝ) • g₀ := by rw [hx1_eq]; dsimp only [u]; module
    have h01 : x₀ - x₁ = (54 / 35 : ℝ) • g₀ := by rw [hx1_eq]; module
    have h20 : x₂ - x₀ = -((8 / 5 : ℝ) • g₀) - (54 / 35 : ℝ) • g₁ := by rw [hx2_eq]; module
    have h21 : x₂ - x₁ = -((2 / 35 : ℝ) • g₀) - (54 / 35 : ℝ) • g₁ := by rw [hx2_eq, hx1_eq]; module
    have h12 : x₁ - x₂ = (2 / 35 : ℝ) • g₀ + (54 / 35 : ℝ) • g₁ := by rw [hx2_eq, hx1_eq]; module
    have h2z : x₂ - z = u - (8 / 5 : ℝ) • g₀ - (54 / 35 : ℝ) • g₁ := by rw [hx2_eq]; dsimp only [u]; module
    have h02 : x₀ - x₂ = (8 / 5 : ℝ) • g₀ + (54 / 35 : ℝ) • g₁ := by rw [hx2_eq]; module
    rw [h0z, h1z, h01, h20, h21, h12, h2z, h02]
    dsimp only [v, w, g₀, g₁, g₂, gz]
    simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
      inner_sub_left, inner_sub_right, inner_neg_right,
      real_inner_smul_left, real_inner_smul_right]
    simp only [real_inner_comm (g x₀) u, real_inner_comm (g x₁) u,
      real_inner_comm (g x₁) (g x₀), real_inner_comm (g x₂) (g x₀),
      real_inner_comm (g z) (g x₀), real_inner_comm (g x₂) (g x₁), real_inner_comm (g z) (g x₁)]
    ring
  have hquad : 0 ≤ (5488 * ‖v‖ ^ 2 + 5654 * ⟪v, w⟫ + 10033 * ‖w‖ ^ 2) / 377300 := by
    have hcs : 0 ≤ ‖(2827 : ℝ) • v + (5488 : ℝ) • w‖ ^ 2 := sq_nonneg _
    have hexp : ‖(2827 : ℝ) • v + (5488 : ℝ) • w‖ ^ 2 =
        2827 ^ 2 * ‖v‖ ^ 2 + 2 * 2827 * 5488 * ⟪v, w⟫ + 5488 ^ 2 * ‖w‖ ^ 2 := by
      simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
        real_inner_smul_left, real_inner_smul_right, real_inner_comm w v]
      ring
    have hvn : 0 ≤ ‖v‖ ^ 2 := sq_nonneg _
    have hwn : 0 ≤ ‖w‖ ^ 2 := sq_nonneg _
    nlinarith [hcs, hexp]
  have hdiv : 0 ≤ univSFunctional f g (7 / 29 : ℝ) x₀ x₂ z / ((7 / 29 : ℝ) ^ 2) := by
    rw [hid]
    nlinarith [hconv x₀ z, hconv x₁ z, hconv x₁ x₀, hconv x₀ x₂, hconv x₁ x₂, hconv x₂ x₁, hquad]
  have hpos : (0 : ℝ) < (7 / 29 : ℝ) ^ 2 := by positivity
  exact (div_nonneg_iff.mp hdiv).elim (fun h => h.1) (fun h => by linarith)

end HilbertSpace

end QEDCore.Principles.RecursiveGluing
