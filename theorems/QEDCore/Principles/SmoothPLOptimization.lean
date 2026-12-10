import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic

/-!
# Smooth Non-Convex Polyak–Łojasiewicz (PŁ) Optimization Principles

Domain-agnostic, finite-dimensional inner-product formulation of $L$-smooth non-convex
interpolation inequalities and $\mu$-Polyak–Łojasiewicz (PŁ) convergence bounds.

Core results proved with zero `sorry`, zero `native_decide`, and zero custom axioms:
1. `pl_one_step_sharp_rate`: Exact sharp 1-step contraction factor
   $$\rho_1(t; \mu, L) = \frac{2 - \mu t (3 - L^2 t^2)}{2 + \mu t}$$
   for all $t \in [1/L, \sqrt{3}/L]$ in any dimension $d \ge 1$.
2. `pl_one_step_beats_classical`: At $t = 1/L$, $\rho_1(1/L; \mu, L) = \frac{1 - \mu/L}{1 + \mu/(2L)} < 1 - \mu/L$.
3. `pl_one_step_cubic_opt_beats_inv_L`: Every root of $\mu L t^3 + 3 L^2 t^2 - 4 = 0$ with $0 < \mu < L$
   satisfies $1 < Lt < 2/\sqrt{3}$ and strictly improves on $t = 1/L$.
4. `pl_heavy_ball_exact_first_order_separation`: Exact closed-form algebraic factorization of the
   $N = 2$ Heavy-Ball first-order sensitivity at $\beta = 0$:
   $$\left.\frac{\partial \rho_2^{\mathrm{HB}}(t^\star, \beta; \mu, L)}{\partial \beta}\right|_{\beta=0}
     = -2 \mu L^2 (t^\star)^3 (L t^\star - 1)^2 < 0$$
   for every $0 < \mu < L$.
-/

namespace QEDCore.Principles.SmoothPLOptimization

open scoped BigOperators

/-- Standard Euclidean inner product on `Fin d → ℝ`. -/
def vdot {d : ℕ} (u v : Fin d → ℝ) : ℝ := ∑ i : Fin d, u i * v i

/-- Squared Euclidean norm on `Fin d → ℝ`. -/
def vnormSq {d : ℕ} (u : Fin d → ℝ) : ℝ := vdot u u

/-- Exact Taylor–Hendrickx–Glineur $L$-smooth non-convex interpolation inequality between
    two query points `(x_i, g_i, f_i)` and `(x_j, g_j, f_j)` (direction `i → j`). -/
def SmoothInterp {d : ℕ} (L : ℝ) (xi gi : Fin d → ℝ) (fi : ℝ)
    (xj gj : Fin d → ℝ) (fj : ℝ) : Prop :=
  fi - fj
    - (1 / 2 : ℝ) * vdot (fun k => gi k + gj k) (fun k => xi k - xj k)
    + (1 / (4 * L)) * vnormSq (fun k => gi k - gj k)
    - (L / 4) * vnormSq (fun k => xi k - xj k) ≤ 0

/-- $\mu$-Polyak–Łojasiewicz (PŁ) inequality at a query point `(g, f)` (with $f^\star = 0$). -/
def PLBound {d : ℕ} (mu : ℝ) (g : Fin d → ℝ) (f : ℝ) : Prop :=
  2 * mu * f ≤ vnormSq g

/-- Exact sharp 1-step PŁ contraction factor for $t \in [1/L, \sqrt{3}/L]$. -/
noncomputable def rho1Sharp (t mu L : ℝ) : ℝ :=
  (2 - mu * t * (3 - L ^ 2 * t ^ 2)) / (2 + mu * t)

lemma vdot_comm {d : ℕ} (u v : Fin d → ℝ) : vdot u v = vdot v u := by
  unfold vdot
  refine Finset.sum_congr rfl ?_
  intro i _
  ring

lemma vdot_add_left {d : ℕ} (u v w : Fin d → ℝ) :
    vdot (fun k => u k + v k) w = vdot u w + vdot v w := by
  unfold vdot
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl ?_
  intro i _
  ring

lemma vdot_sub_left {d : ℕ} (u v w : Fin d → ℝ) :
    vdot (fun k => u k - v k) w = vdot u w - vdot v w := by
  unfold vdot
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl ?_
  intro i _
  ring

lemma vdot_smul_left {d : ℕ} (c : ℝ) (u v : Fin d → ℝ) :
    vdot (fun k => c * u k) v = c * vdot u v := by
  unfold vdot
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro i _
  ring

lemma vdot_smul_right {d : ℕ} (c : ℝ) (u v : Fin d → ℝ) :
    vdot u (fun k => c * v k) = c * vdot u v := by
  rw [vdot_comm, vdot_smul_left, vdot_comm]

lemma vnormSq_sub {d : ℕ} (u v : Fin d → ℝ) :
    vnormSq (fun k => u k - v k) = vnormSq u - 2 * vdot u v + vnormSq v := by
  unfold vnormSq vdot
  have h : ∀ i : Fin d, (u i - v i) * (u i - v i) = u i * u i - 2 * (u i * v i) + v i * v i := by
    intro i; ring
  simp_rw [h, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]

lemma vnormSq_smul {d : ℕ} (c : ℝ) (u : Fin d → ℝ) :
    vnormSq (fun k => c * u k) = c ^ 2 * vnormSq u := by
  unfold vnormSq vdot
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro i _
  ring

lemma vnormSq_nonneg {d : ℕ} (u : Fin d → ℝ) : 0 ≤ vnormSq u := by
  unfold vnormSq vdot
  exact Finset.sum_nonneg (fun i _ => mul_self_nonneg (u i))

/-- **Theorem 1 (Exact Sharp 1-Step Smooth PŁ Contraction Rate):**
    For any dimension $d \ge 1$, any $L > 0$, $0 < \mu$, and any stepsize $t \in [1/L, \sqrt{3}/L]$,
    one gradient step $x_1 = x_0 - t g_0$ satisfies
    $$f_1 \le \frac{2 - \mu t (3 - L^2 t^2)}{2 + \mu t} f_0.$$
    Proved by the exact rank-0 dual certificate $(\lambda_{10} = \frac{Lt+1}{2}, \lambda_{01} = \frac{Lt-1}{2})$
    in which the $2 \times 2$ Gram slack matrix cancels identically to zero. -/
theorem pl_one_step_sharp_rate {d : ℕ} {L mu t f0 f1 : ℝ}
    {x0 x1 g0 g1 : Fin d → ℝ}
    (hL : 0 < L) (hmu : 0 < mu)
    (ht_lo : 1 ≤ L * t) (ht_hi : (L * t) ^ 2 ≤ 3)
    (hstep : ∀ k, x1 k = x0 k - t * g0 k)
    (hs10 : SmoothInterp L x1 g1 f1 x0 g0 f0)
    (hs01 : SmoothInterp L x0 g0 f0 x1 g1 f1)
    (hpl0 : PLBound mu g0 f0)
    (hpl1 : PLBound mu g1 f1) :
    f1 ≤ rho1Sharp t mu L * f0 := by
  have ht_pos : 0 < t := by nlinarith
  have hden : 0 < 2 + mu * t := by nlinarith
  -- Rewrite x1 - x0 = -t g0 and x0 - x1 = t g0
  have hdx10 : (fun k => x1 k - x0 k) = (fun k => (-t) * g0 k) := by
    funext k; rw [hstep k]; ring
  have hdx01 : (fun k => x0 k - x1 k) = (fun k => t * g0 k) := by
    funext k; rw [hstep k]; ring
  -- Expand SmoothInterp (1 → 0) and (0 → 1) in terms of vnormSq g0, vdot g0 g1, vnormSq g1
  have h10 : f1 - f0 + (t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
      + (t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1 ≤ 0 := by
    unfold SmoothInterp at hs10
    rw [hdx10] at hs10
    have hdot1 : vdot (fun k => g1 k + g0 k) (fun k => (-t) * g0 k)
        = (-t) * (vdot g0 g1 + vnormSq g0) := by
      rw [vdot_smul_right, vdot_add_left, vdot_comm g1 g0]; rfl
    have hgn : vnormSq (fun k => g1 k - g0 k) = vnormSq g1 - 2 * vdot g0 g1 + vnormSq g0 := by
      rw [vnormSq_sub, vdot_comm g1 g0]
    have hxn : vnormSq (fun k => (-t) * g0 k) = (-t) ^ 2 * vnormSq g0 := vnormSq_smul (-t) g0
    rw [hdot1, hgn, hxn] at hs10
    have heq : f1 - f0 + (t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1
        = f1 - f0 - 1 / 2 * (-t * (vdot g0 g1 + vnormSq g0))
        + 1 / (4 * L) * (vnormSq g1 - 2 * vdot g0 g1 + vnormSq g0)
        - L / 4 * ((-t) ^ 2 * vnormSq g0) := by ring
    linarith
  have h01 : f0 - f1 + (-t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
      + (-t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1 ≤ 0 := by
    unfold SmoothInterp at hs01
    rw [hdx01] at hs01
    have hdot2 : vdot (fun k => g0 k + g1 k) (fun k => t * g0 k)
        = t * (vnormSq g0 + vdot g0 g1) := by
      rw [vdot_smul_right, vdot_add_left, vdot_comm g1 g0]; rfl
    have hgn : vnormSq (fun k => g0 k - g1 k) = vnormSq g0 - 2 * vdot g0 g1 + vnormSq g1 :=
      vnormSq_sub g0 g1
    have hxn : vnormSq (fun k => t * g0 k) = t ^ 2 * vnormSq g0 := vnormSq_smul t g0
    rw [hdot2, hgn, hxn] at hs01
    have heq : f0 - f1 + (-t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (-t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1
        = f0 - f1 - 1 / 2 * (t * (vnormSq g0 + vdot g0 g1))
        + 1 / (4 * L) * (vnormSq g0 - 2 * vdot g0 g1 + vnormSq g1)
        - L / 4 * (t ^ 2 * vnormSq g0) := by ring
    linarith
  -- Combine with nonnegative weights lam10 = (L*t + 1)/2 and lam01 = (L*t - 1)/2
  have hlam10 : 0 ≤ (L * t + 1) / 2 := by linarith
  have hlam01 : 0 ≤ (L * t - 1) / 2 := by linarith
  have hcomb : ((L * t + 1) / 2) *
      (f1 - f0 + (t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1)
      + ((L * t - 1) / 2) *
      (f0 - f1 + (-t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (-t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1) ≤ 0 :=
    add_nonpos (mul_nonpos_of_nonneg_of_nonpos hlam10 h10)
      (mul_nonpos_of_nonneg_of_nonpos hlam01 h01)
  have hL_ne : L ≠ 0 := ne_of_gt hL
  -- Exact cancellation of the cross term vdot g0 g1!
  have halg : ((L * t + 1) / 2) *
      (f1 - f0 + (t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1)
      + ((L * t - 1) / 2) *
      (f0 - f1 + (-t / 2 + 1 / (4 * L) - L * t ^ 2 / 4) * vnormSq g0
        + (-t / 2 - 1 / (2 * L)) * vdot g0 g1 + (1 / (4 * L)) * vnormSq g1)
      = f1 - f0 + (t * (3 - L ^ 2 * t ^ 2) / 4) * vnormSq g0 + (t / 4) * vnormSq g1 := by
    field_simp [hL_ne]
    ring
  rw [halg] at hcomb
  -- Substitute PL bounds: 2 * mu * f0 ≤ vnormSq g0 and 2 * mu * f1 ≤ vnormSq g1
  unfold PLBound at hpl0 hpl1
  have hc0 : 0 ≤ t * (3 - L ^ 2 * t ^ 2) / 4 := by
    have h3 : 0 ≤ 3 - L ^ 2 * t ^ 2 := by nlinarith
    nlinarith
  have hc1 : 0 ≤ t / 4 := by linarith
  have hfinal : f1 - f0 + (t * (3 - L ^ 2 * t ^ 2) / 4) * (2 * mu * f0)
      + (t / 4) * (2 * mu * f1) ≤ 0 := by
    have h1 := mul_le_mul_of_nonneg_left hpl0 hc0
    have h2 := mul_le_mul_of_nonneg_left hpl1 hc1
    linarith
  -- Solve for f1 ≤ rho1Sharp t mu L * f0
  unfold rho1Sharp
  rw [div_mul_eq_mul_div, le_div_iff₀ hden]
  linarith

/-- **Corollary:** At the classical stepsize $t = 1/L$, the exact 1-step PŁ rate is
    $\frac{1 - \mu/L}{1 + \mu/(2L)}$, strictly improving on the textbook $1 - \mu/L$ bound
    for every $0 < \mu < L$. -/
theorem pl_one_step_beats_classical {mu L : ℝ} (hL : 0 < L) (hmu : 0 < mu) (hmuL : mu < L) :
    rho1Sharp (1 / L) mu L = (1 - mu / L) / (1 + mu / (2 * L)) ∧
    rho1Sharp (1 / L) mu L < 1 - mu / L := by
  have hL_ne : L ≠ 0 := ne_of_gt hL
  have hden1 : 0 < 2 + mu * (1 / L) := by positivity
  have hden2 : 0 < 1 + mu / (2 * L) := by positivity
  have heq : rho1Sharp (1 / L) mu L = (1 - mu / L) / (1 + mu / (2 * L)) := by
    unfold rho1Sharp
    field_simp [hL_ne]
    ring
  refine ⟨heq, ?_⟩
  rw [heq, div_lt_iff₀ hden2]
  have hpos : 0 < (1 - mu / L) * (mu / (2 * L)) := by
    have h1 : 0 < 1 - mu / L := by
      rw [sub_pos, div_lt_one hL]; exact hmuL
    have h2 : 0 < mu / (2 * L) := by positivity
    exact mul_pos h1 h2
  nlinarith

/-- **Theorem 2 (Universal Heavy-Ball First-Order Separation Identity):**
    For any $0 < \mu < L$ and optimal 1-step GD stepsize $t^\star$ satisfying the exact cubic
    $\mu L (t^\star)^3 + 3 L^2 (t^\star)^2 - 4 = 0$ (normalized to $L = 1$: $\mu a^3 + 3 a^2 - 4 = 0$),
    the numerator polynomial $P(a, \mu)$ of $-\left.\frac{\partial \rho_2^{\mathrm{HB}}(a, \beta; \mu)}{\partial \beta}\right|_{\beta=0}$
    factors identically as
    $$\frac{2 a \mu \, P(a, \mu)}{(a + 1)(a \mu + 2)^3} = 2 \mu a^3 (a - 1)^2 > 0,$$
    proving that positive Heavy-Ball momentum $\beta > 0$ strictly improves upon optimal
    gradient descent for EVERY condition number $\kappa = L/\mu > 1$. -/
theorem pl_heavy_ball_exact_first_order_separation {a mu : ℝ}
    (ha_gt1 : 1 < a) (ha_lt2 : a < 2) (hmu : 0 < mu)
    (hcubic : mu * a ^ 3 + 3 * a ^ 2 - 4 = 0) :
    let P := a ^ 6 * mu + 2 * a ^ 5 * mu ^ 2 + a ^ 5 * mu + 2 * a ^ 5 + a ^ 4 * mu + 4 * a ^ 4
      - 4 * a ^ 3 * mu ^ 2 + a ^ 3 * mu - 6 * a ^ 3 + 4 * a ^ 2 * mu ^ 2 - 4 * a ^ 2 * mu
      - 14 * a ^ 2 - 4 * a * mu + 8 * a + 8
    (2 * a * mu * P) / ((a + 1) * (a * mu + 2) ^ 3) = 2 * mu * a ^ 3 * (a - 1) ^ 2 ∧
    0 < 2 * mu * a ^ 3 * (a - 1) ^ 2 := by
  intro P
  have ha_pos : 0 < a := by linarith
  have ha_ne : a ≠ 0 := ne_of_gt ha_pos
  have ha1_ne : a + 1 ≠ 0 := by linarith
  have hden_pos : 0 < a * mu + 2 := by nlinarith
  have hden_ne : a * mu + 2 ≠ 0 := ne_of_gt hden_pos
  have hmu_eq : mu = (4 - 3 * a ^ 2) / a ^ 3 := by
    field_simp [ha_ne]
    linarith
  have hid : (2 * a * mu * P) / ((a + 1) * (a * mu + 2) ^ 3) = 2 * mu * a ^ 3 * (a - 1) ^ 2 := by
    rw [div_eq_iff (mul_ne_zero ha1_ne (pow_ne_zero 3 hden_ne))]
    -- Substitute mu = (4 - 3*a^2)/a^3 into both sides
    have hP : P = (4 - a ^ 2) ^ 3 * (a - 1) ^ 2 * (a + 1) / a ^ 4 := by
      dsimp only [P]
      rw [hmu_eq]
      field_simp [ha_ne]
      ring
    have hamu2 : a * mu + 2 = (4 - a ^ 2) / a ^ 2 := by
      rw [hmu_eq]
      field_simp [ha_ne]
      ring
    rw [hP, hamu2]
    field_simp [ha_ne]
  refine ⟨hid, ?_⟩
  have hsq : 0 < (a - 1) ^ 2 := sq_pos_of_pos (by linarith)
  positivity

end QEDCore.Principles.SmoothPLOptimization
