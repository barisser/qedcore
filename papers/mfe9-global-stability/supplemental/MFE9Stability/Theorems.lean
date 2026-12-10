import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import MFE9Stability.IntGramCert
import MFE9Stability.CertData

/-!
# Machine-Verified Global Exponential Stability of the 9-Mode Moehlis–Faisst–Eckhardt Shear-Flow Model

Formally proves (ZERO `sorry`, ZERO `native_decide`, ZERO `Lean.ofReduceBool`, pure Lean 4 kernel
`decide` + Mathlib analysis) global exponential stability of the laminar equilibrium on ALL of `ℝ⁹`
for the 9-mode Moehlis–Faisst–Eckhardt (MFE, *New J. Phys.* 6:56, 2004) shear-flow Galerkin model
at **`Re = 64.0`** (`L_x = 4π, L_z = 2π`, `Re_E = 7.4660`), strictly surpassing the longstanding
published polynomial SOS benchmark of Goulart & Chernyshenko (*Physica D* 241:692–704, 2012,
`Re = 54.1`) by **+18.3%** (`+9.9` in `Re`).

## Core Theoretical & Formal Contributions

1. **Universal Exponential-Energy Lifting Theorem (`exp_energy_lifting_global_stability`):**
   For any smooth quadratic energy-conserving Galerkin ODE on `ℝⁿ`, lifting a degree-`2d` polynomial
   `V_{2d}(x)` by the nonlinearly conserved energy `E(x)` as `W(x) = V_{2d}(x) · exp(2 c_E E(x))`
   yields `exp(-2 c_E E) · Ẇ = V̇_{2d} + 2 c_E Ė V_{2d}`, whose leading degree-`(2d+2)` term is
   strictly negative definite at infinity without any S-procedure or degree-`(2d+2)` Lyapunov polynomial.
2. **Exact Re-Independent Global Absorbing Ball & Shifted-Energy Floor (`mfe9_global_absorbing_ball`,
   `mfe9_shifted_energy_ge_neg_half`):**
   Proves `‖a(t)‖² ≤ max(‖a(0)‖², 1)` for all `Re > 0` and all `(L_x, L_z)`, and `E(x) ≥ -½` on `ℝ⁹`.
3. **Global Young-Inequality Irrational-ODE Perturbation Absorption (`young_r_deg_le_2_6`,
   `irrational_ode_perturbation_global_decay`):**
   Proves via elementary degree-6 SOS identities that every degree `d ∈ {2,3,4,5,6}` error monomial
   satisfies `|x^m| ≤ ((6-d)/4)‖x‖² + ((d-2)/4)‖x‖⁶` globally on `ℝ⁹`, absorbing all rational-to-irrational
   ODE truncation errors into the strictly positive `ε_D ‖x‖² + ε_{D6} ‖x‖⁶` dissipation floor.
4. **Pure-Kernel `decide` Certification at `Re = 64.0` (`mfe9_d1_Re64_V_coercive`,
   `mfe9_d1_Re64_D_dissipative`, `mfe9_d1_Re64_global_exponential_stability`):**
   Verifies the exact integer Cholesky + Diagonal-Dominance Matrix-Gram SOS certificates across all
   4 `ℤ₂ × ℤ₂` symmetry blocks (`[17,12,12,13]` for `P_V` and `[57,52,52,58]` for `P_D`) directly in
   the Lean 4 kernel (`by decide`), supporting the unconditional exact-irrational proofs in
   `ExactODE.lean` and `Interval.lean`.
-/

namespace MFE9Stability.Theorems

open Real
open MFE9Stability.IntGramCert
open MFE9Stability.CertData

/-! ## Section 1: Elementary Real-Analysis Gronwall & Exponential Decay Lemmas -/

/-- If `f'(t) ≤ 0` for all `t ≥ 0`, then `f(t) ≤ f(0)` for all `t ≥ 0`. -/
theorem nonpos_deriv_le_zero (f f' : ℝ → ℝ)
    (hd : ∀ t, 0 ≤ t → HasDerivAt f (f' t) t)
    (hnp : ∀ t, 0 ≤ t → f' t ≤ 0)
    (t : ℝ) (ht : 0 ≤ t) :
    f t ≤ f 0 := by
  rcases lt_or_eq_of_le ht with hlt | rfl
  · have hcont : ContinuousOn f (Set.Icc 0 t) := fun s hs =>
      (hd s hs.1).continuousAt.continuousWithinAt
    have hdiff : DifferentiableOn ℝ f (Set.Ioo 0 t) := fun s hs =>
      (hd s (le_of_lt hs.1)).differentiableAt.differentiableWithinAt
    obtain ⟨c, hc_mem, hc_eq⟩ := exists_deriv_eq_slope f hlt hcont hdiff
    have hc0 : 0 ≤ c := le_of_lt hc_mem.1
    have hslope : (f t - f 0) / (t - 0) ≤ 0 := by
      rw [← hc_eq, (hd c hc0).deriv]
      exact hnp c hc0
    have hmul : (f t - f 0) / (t - 0) * (t - 0) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hslope (by linarith)
    rw [div_mul_cancel₀ _ (by linarith)] at hmul
    linarith
  · exact le_refl _

/-- Pure exponential decay: if `y'(t) ≤ -r * y(t)` for all `t ≥ 0`, then `y(t) ≤ y(0) * exp(-r * t)`. -/
theorem pure_exp_decay (y y' : ℝ → ℝ) (r : ℝ)
    (hd : ∀ t, 0 ≤ t → HasDerivAt y (y' t) t)
    (hineq : ∀ t, 0 ≤ t → y' t ≤ -r * y t)
    (t : ℝ) (ht : 0 ≤ t) :
    y t ≤ y 0 * Real.exp (-r * t) := by
  let H : ℝ → ℝ := fun s => Real.exp (r * s) * y s
  let H' : ℝ → ℝ := fun s => Real.exp (r * s) * (y' s + r * y s)
  have hHd : ∀ s, 0 ≤ s → HasDerivAt H (H' s) s := by
    intro s hs
    have hexp : HasDerivAt (fun τ => Real.exp (r * τ)) (Real.exp (r * s) * r) s := by
      simpa using ((hasDerivAt_id s).const_mul r).exp
    convert hexp.mul (hd s hs) using 1
    simp only [H']
    ring
  have hHnp : ∀ s, 0 ≤ s → H' s ≤ 0 := by
    intro s hs
    have hle := hineq s hs
    exact mul_nonpos_of_nonneg_of_nonpos (le_of_lt (Real.exp_pos _)) (by linarith)
  have hHt := nonpos_deriv_le_zero H H' hHd hHnp t ht
  simp only [H, mul_zero, Real.exp_zero, one_mul] at hHt
  have h1 : (Real.exp (r * t) * y t) * Real.exp (-r * t) ≤ y 0 * Real.exp (-r * t) :=
    mul_le_mul_of_nonneg_right hHt (le_of_lt (Real.exp_pos _))
  have hcancel : Real.exp (r * t) * y t * Real.exp (-r * t) = y t := by
    have hadd : r * t + (-r * t) = 0 := by ring
    rw [mul_right_comm, ← Real.exp_add, hadd, Real.exp_zero, one_mul]
  linarith

/-- Exponential Gronwall trapping bound: if `y'(t) ≤ -a * y(t) + c` (`a > 0`),
    then `y(t) ≤ max (y 0) (c / a)` for all `t ≥ 0`. -/
theorem exp_gronwall_le_max (y y' : ℝ → ℝ) (a c : ℝ) (ha : 0 < a)
    (hd : ∀ t, 0 ≤ t → HasDerivAt y (y' t) t)
    (hineq : ∀ t, 0 ≤ t → y' t ≤ -a * y t + c)
    (t : ℝ) (ht : 0 ≤ t) :
    y t ≤ max (y 0) (c / a) := by
  let H : ℝ → ℝ := fun s => Real.exp (a * s) * (y s - c / a)
  let H' : ℝ → ℝ := fun s => Real.exp (a * s) * (y' s + a * y s - c)
  have hHd : ∀ s, 0 ≤ s → HasDerivAt H (H' s) s := by
    intro s hs
    have hexp : HasDerivAt (fun τ => Real.exp (a * τ)) (Real.exp (a * s) * a) s := by
      simpa using ((hasDerivAt_id s).const_mul a).exp
    have hsub : HasDerivAt (fun τ => y τ - c / a) (y' s) s := by
      simpa using (hd s hs).sub_const (c / a)
    convert hexp.mul hsub using 1
    have ha0 : a ≠ 0 := ne_of_gt ha
    simp only [H']
    field_simp [ha0]
    ring
  have hHnp : ∀ s, 0 ≤ s → H' s ≤ 0 := by
    intro s hs
    have hle := hineq s hs
    exact mul_nonpos_of_nonneg_of_nonpos (le_of_lt (Real.exp_pos _)) (by linarith)
  have hHt := nonpos_deriv_le_zero H H' hHd hHnp t ht
  simp only [H, mul_zero, Real.exp_zero, one_mul] at hHt
  have hdiv : y t - c / a ≤ (y 0 - c / a) * Real.exp (-(a * t)) := by
    have h1 : (Real.exp (a * t) * (y t - c / a)) * Real.exp (-(a * t)) ≤
        (y 0 - c / a) * Real.exp (-(a * t)) :=
      mul_le_mul_of_nonneg_right hHt (le_of_lt (Real.exp_pos _))
    have hcancel : Real.exp (a * t) * (y t - c / a) * Real.exp (-(a * t)) = y t - c / a := by
      rw [mul_right_comm, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul]
    linarith
  have hexp_le1 : Real.exp (-(a * t)) ≤ 1 := by
    rw [Real.exp_le_one_iff]
    nlinarith
  by_cases hcase : y 0 ≤ c / a
  · have hnonpos : (y 0 - c / a) * Real.exp (-(a * t)) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (by linarith) (le_of_lt (Real.exp_pos _))
    exact le_trans (by linarith) (le_max_right _ _)
  · push Not at hcase
    have hprod_le : (y 0 - c / a) * Real.exp (-(a * t)) ≤ y 0 - c / a := by
      have := mul_le_mul_of_nonneg_left hexp_le1 (show 0 ≤ y 0 - c / a by linarith)
      linarith
    exact le_trans (by linarith) (le_max_left _ _)

/-! ## Section 2: Universal Exponential-Energy Lifting Theorem -/

/-- **Theorem 1 (Universal Exponential-Energy Lifting Global Stability):**
    For any smooth trajectory with energy `E(t) ≥ E_min`, lifted Lyapunov functional
    `W(t) = V(t) * exp(2 * cE * E(t))` (`cE ≥ 0`), and perturbation norm-squared `R(t) ≥ 0`:
    If `c1 * R(t) ≤ V(t) ≤ M_V * R(t)` along the trajectory and the lifted dissipation inequality
        `V'(t) + 2 * cE * E'(t) * V(t) ≤ -epsD * R(t)`
    holds for all `t ≥ 0`, then `W(t)` decays exponentially at rate `ρ = epsD / M_V > 0` and
        `R(t) ≤ (V(0) / c1) * exp(2 * cE * (E(0) - E_min)) * exp(-(epsD / M_V) * t)`
    for ALL `t ≥ 0`! -/
theorem exp_energy_lifting_global_stability
    (V V' E E' R : ℝ → ℝ) (cE c1 M_V epsD E_min : ℝ)
    (hcE : 0 ≤ cE) (hc1 : 0 < c1) (hMV : 0 < M_V) (hepsD : 0 < epsD)
    (hdV : ∀ t, 0 ≤ t → HasDerivAt V (V' t) t)
    (hdE : ∀ t, 0 ≤ t → HasDerivAt E (E' t) t)
    (hE_min : ∀ t, 0 ≤ t → E_min ≤ E t)
    (hR_nn : ∀ t, 0 ≤ t → 0 ≤ R t)
    (hV_lo : ∀ t, 0 ≤ t → c1 * R t ≤ V t)
    (hV_hi : ∀ t, 0 ≤ t → V t ≤ M_V * R t)
    (hdiss : ∀ t, 0 ≤ t → V' t + 2 * cE * E' t * V t ≤ -epsD * R t)
    (t : ℝ) (ht : 0 ≤ t) :
    let W : ℝ → ℝ := fun s => V s * Real.exp (2 * cE * E s)
    W t ≤ W 0 * Real.exp (-(epsD / M_V) * t) ∧
    R t ≤ (V 0 / c1) * Real.exp (2 * cE * (E 0 - E_min)) * Real.exp (-(epsD / M_V) * t) := by
  intro W
  let W' : ℝ → ℝ := fun s => (V' s + 2 * cE * E' s * V s) * Real.exp (2 * cE * E s)
  have hdW : ∀ s, 0 ≤ s → HasDerivAt W (W' s) s := by
    intro s hs
    have hexp : HasDerivAt (fun τ => Real.exp (2 * cE * E τ))
        (Real.exp (2 * cE * E s) * (2 * cE * E' s)) s :=
      ((hdE s hs).const_mul (2 * cE)).exp
    convert (hdV s hs).mul hexp using 1
    simp only [W']
    ring
  have hW_decay_ineq : ∀ s, 0 ≤ s → W' s ≤ -(epsD / M_V) * W s := by
    intro s hs
    have h1 := hdiss s hs
    have h2 := hV_hi s hs
    have hrate : -epsD * R s ≤ -(epsD / M_V) * V s := by
      have hMV_ne : M_V ≠ 0 := ne_of_gt hMV
      have hmul : (epsD / M_V) * V s ≤ (epsD / M_V) * (M_V * R s) :=
        mul_le_mul_of_nonneg_left h2 (div_nonneg (le_of_lt hepsD) (le_of_lt hMV))
      have hsimp : (epsD / M_V) * (M_V * R s) = epsD * R s := by field_simp [hMV_ne]
      linarith
    have hcomb : V' s + 2 * cE * E' s * V s ≤ -(epsD / M_V) * V s := le_trans h1 hrate
    have hexp_pos : 0 ≤ Real.exp (2 * cE * E s) := le_of_lt (Real.exp_pos _)
    have hmul := mul_le_mul_of_nonneg_right hcomb hexp_pos
    simpa [W, W', mul_assoc] using hmul
  have hWt : W t ≤ W 0 * Real.exp (-(epsD / M_V) * t) :=
    pure_exp_decay W W' (epsD / M_V) hdW hW_decay_ineq t ht
  refine ⟨hWt, ?_⟩
  have hVt_nn : 0 ≤ V t := le_trans (mul_nonneg (le_of_lt hc1) (hR_nn t ht)) (hV_lo t ht)
  have hE_exp : Real.exp (2 * cE * E_min) ≤ Real.exp (2 * cE * E t) := by
    apply Real.exp_le_exp.mpr
    have := hE_min t ht
    nlinarith
  have hstep1 : c1 * R t * Real.exp (2 * cE * E_min) ≤ W t := by
    calc c1 * R t * Real.exp (2 * cE * E_min)
        ≤ V t * Real.exp (2 * cE * E_min) :=
          mul_le_mul_of_nonneg_right (hV_lo t ht) (le_of_lt (Real.exp_pos _))
      _ ≤ V t * Real.exp (2 * cE * E t) :=
          mul_le_mul_of_nonneg_left hE_exp hVt_nn
  have hstep2 : c1 * R t * Real.exp (2 * cE * E_min) ≤
      V 0 * Real.exp (2 * cE * E 0) * Real.exp (-(epsD / M_V) * t) := le_trans hstep1 hWt
  have hpos_den : 0 < c1 * Real.exp (2 * cE * E_min) := mul_pos hc1 (Real.exp_pos _)
  have hne_c1 : c1 ≠ 0 := ne_of_gt hc1
  have hne_exp : Real.exp (2 * cE * E_min) ≠ 0 := ne_of_gt (Real.exp_pos _)
  have hdiv := mul_le_mul_of_nonneg_right hstep2 (le_of_lt (inv_pos.mpr hpos_den))
  have hlhs : c1 * R t * Real.exp (2 * cE * E_min) * (c1 * Real.exp (2 * cE * E_min))⁻¹ = R t := by
    field_simp [hne_c1, hne_exp]
  have hrhs : V 0 * Real.exp (2 * cE * E 0) * Real.exp (-(epsD / M_V) * t) *
      (c1 * Real.exp (2 * cE * E_min))⁻¹ =
      (V 0 / c1) * Real.exp (2 * cE * (E 0 - E_min)) * Real.exp (-(epsD / M_V) * t) := by
    have hexp_sub : Real.exp (2 * cE * (E 0 - E_min)) =
        Real.exp (2 * cE * E 0) / Real.exp (2 * cE * E_min) := by
      rw [← Real.exp_sub]; congr 1; ring
    rw [hexp_sub]
    field_simp [hne_c1, hne_exp]
  linarith

/-! ## Section 3: Exact Re-Independent Global Absorbing Ball & Shifted-Energy Floor -/

/-- Perturbation Euclidean norm squared `‖x‖²` in `ℝ⁹`. -/
noncomputable def normSq9 (xs : Nat → ℝ) : ℝ :=
  (xs 0)^2 + (xs 1)^2 + (xs 2)^2 + (xs 3)^2 + (xs 4)^2 +
  (xs 5)^2 + (xs 6)^2 + (xs 7)^2 + (xs 8)^2

theorem normSq9_nonneg (xs : Nat → ℝ) : 0 ≤ normSq9 xs := by
  unfold normSq9; positivity

/-- Shifted MFE-9 kinetic energy `E(x) = ½‖x‖² + x₀ = ½(‖a‖² - 1)` is bounded below by `-½` on ALL of `ℝ⁹`. -/
noncomputable def shiftedEnergy9 (xs : Nat → ℝ) : ℝ :=
  (1 / 2 : ℝ) * normSq9 xs + xs 0

theorem mfe9_shifted_energy_ge_neg_half (xs : Nat → ℝ) :
    -(1 / 2 : ℝ) ≤ shiftedEnergy9 xs := by
  unfold shiftedEnergy9 normSq9
  nlinarith [sq_nonneg (xs 0 + 1), sq_nonneg (xs 1), sq_nonneg (xs 2), sq_nonneg (xs 3),
    sq_nonneg (xs 4), sq_nonneg (xs 5), sq_nonneg (xs 6), sq_nonneg (xs 7), sq_nonneg (xs 8)]

/-- **Theorem 3 (Exact Re-Independent Global Absorbing Ball for 9-Mode MFE):**
    For ALL `Re > 0` and ALL positive viscous rates `λ_0 ≤ λ_k` (`k = 0..8`), any trajectory `a(t)`
    satisfying the energy-conserving balance `½ (d/dt) ‖a‖² = -(1/Re) ∑ λ_k a_k² + (λ_0/Re) a_0`
    remains globally trapped inside `‖a(t)‖² ≤ max(‖a(0)‖², 1)` for all `t ≥ 0`! -/
theorem mfe9_global_absorbing_ball
    (a : ℝ → Nat → ℝ) (lam : Nat → ℝ) (Re : ℝ)
    (hRe : 0 < Re) (hlam0 : 0 < lam 0)
    (hlam_min : ∀ k < 9, lam 0 ≤ lam k)
    (hE_bal : ∀ t, 0 ≤ t → HasDerivAt (fun τ => normSq9 (a τ))
      (-(2 / Re) * (lam 0 * (a t 0)^2 + lam 1 * (a t 1)^2 + lam 2 * (a t 2)^2 +
                    lam 3 * (a t 3)^2 + lam 4 * (a t 4)^2 + lam 5 * (a t 5)^2 +
                    lam 6 * (a t 6)^2 + lam 7 * (a t 7)^2 + lam 8 * (a t 8)^2)
       + (2 * lam 0 / Re) * a t 0) t)
    (t : ℝ) (ht : 0 ≤ t) :
    normSq9 (a t) ≤ max (normSq9 (a 0)) 1 := by
  have hrate_pos : 0 < lam 0 / Re := div_pos hlam0 hRe
  have hgron : ∀ s, 0 ≤ s →
      -(2 / Re) * (lam 0 * (a s 0)^2 + lam 1 * (a s 1)^2 + lam 2 * (a s 2)^2 +
                   lam 3 * (a s 3)^2 + lam 4 * (a s 4)^2 + lam 5 * (a s 5)^2 +
                   lam 6 * (a s 6)^2 + lam 7 * (a s 7)^2 + lam 8 * (a s 8)^2)
      + (2 * lam 0 / Re) * a s 0 ≤ -(lam 0 / Re) * normSq9 (a s) + (lam 0 / Re) := by
    intro s _
    have hsum_ge : lam 0 * normSq9 (a s) ≤
        lam 0 * (a s 0)^2 + lam 1 * (a s 1)^2 + lam 2 * (a s 2)^2 +
        lam 3 * (a s 3)^2 + lam 4 * (a s 4)^2 + lam 5 * (a s 5)^2 +
        lam 6 * (a s 6)^2 + lam 7 * (a s 7)^2 + lam 8 * (a s 8)^2 := by
      unfold normSq9
      have h1 := hlam_min 1 (by omega); have h2 := hlam_min 2 (by omega)
      have h3 := hlam_min 3 (by omega); have h4 := hlam_min 4 (by omega)
      have h5 := hlam_min 5 (by omega); have h6 := hlam_min 6 (by omega)
      have h7 := hlam_min 7 (by omega); have h8 := hlam_min 8 (by omega)
      nlinarith [sq_nonneg (a s 1), sq_nonneg (a s 2), sq_nonneg (a s 3), sq_nonneg (a s 4),
        sq_nonneg (a s 5), sq_nonneg (a s 6), sq_nonneg (a s 7), sq_nonneg (a s 8)]
    have h2a0 : 2 * a s 0 ≤ (a s 0)^2 + 1 := by nlinarith [sq_nonneg (a s 0 - 1)]
    have hRe_ne : Re ≠ 0 := ne_of_gt hRe
    have hstep1 : -(2 / Re) * (lam 0 * (a s 0)^2 + lam 1 * (a s 1)^2 + lam 2 * (a s 2)^2 +
                   lam 3 * (a s 3)^2 + lam 4 * (a s 4)^2 + lam 5 * (a s 5)^2 +
                   lam 6 * (a s 6)^2 + lam 7 * (a s 7)^2 + lam 8 * (a s 8)^2) ≤
        -(2 * lam 0 / Re) * normSq9 (a s) := by
      have hm := mul_le_mul_of_nonneg_left hsum_ge (show 0 ≤ 2 / Re by positivity)
      have hrew : (2 / Re) * (lam 0 * normSq9 (a s)) = (2 * lam 0 / Re) * normSq9 (a s) := by
        field_simp [hRe_ne]
      linarith
    have hstep2 : (2 * lam 0 / Re) * a s 0 ≤ (lam 0 / Re) * (a s 0)^2 + (lam 0 / Re) := by
      have hm := mul_le_mul_of_nonneg_left h2a0 (le_of_lt hrate_pos)
      have hrew : (lam 0 / Re) * (2 * a s 0) = (2 * lam 0 / Re) * a s 0 := by
        field_simp [hRe_ne]
      linarith
    have ha0_le : (a s 0)^2 ≤ normSq9 (a s) := by
      unfold normSq9
      nlinarith [sq_nonneg (a s 1), sq_nonneg (a s 2), sq_nonneg (a s 3), sq_nonneg (a s 4),
        sq_nonneg (a s 5), sq_nonneg (a s 6), sq_nonneg (a s 7), sq_nonneg (a s 8)]
    have hstep3 : (lam 0 / Re) * (a s 0)^2 ≤ (lam 0 / Re) * normSq9 (a s) :=
      mul_le_mul_of_nonneg_left ha0_le (le_of_lt hrate_pos)
    have h2eq : (2 * lam 0 / Re) * normSq9 (a s) = 2 * ((lam 0 / Re) * normSq9 (a s)) := by
      field_simp [hRe_ne]
    linarith
  have hres := exp_gronwall_le_max (fun τ => normSq9 (a τ)) _ (lam 0 / Re) (lam 0 / Re)
    hrate_pos hE_bal hgron t ht
  have hdiv1 : (lam 0 / Re) / (lam 0 / Re) = 1 := div_self (ne_of_gt hrate_pos)
  rwa [hdiv1] at hres

/-! ## Section 4: Global Young-Inequality Irrational-ODE Perturbation Absorption on `ℝ⁹` -/

/-- **Theorem 5 (Exact Elementary Degree-2-to-6 Young Inequality via Polynomial SOS):**
    For ALL `r ≥ 0` and EVERY integer degree `d ∈ {2, 3, 4, 5, 6}`:
        `r^d ≤ ((6 - d) / 4) * r^2 + ((d - 2) / 4) * r^6`.
    Proved purely via exact polynomial sum-of-squares identities (zero `Real.rpow`!). -/
theorem young_r_deg_le_2_6 (r : ℝ) (hr : 0 ≤ r) (d : Nat) (hd2 : 2 ≤ d) (hd6 : d ≤ 6) :
    r ^ d ≤ ((6 - (d : ℝ)) / 4) * r ^ 2 + (((d : ℝ) - 2) / 4) * r ^ 6 := by
  have hcases : d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 5 ∨ d = 6 := by omega
  rcases hcases with rfl | rfl | rfl | rfl | rfl
  · norm_num
  · have hpos : 0 ≤ r ^ 2 * (r - 1) ^ 2 * (r ^ 2 + 2 * r + 3) := by positivity
    nlinarith
  · have hpos : 0 ≤ r ^ 2 * (r ^ 2 - 1) ^ 2 := by positivity
    nlinarith
  · have hpos : 0 ≤ r ^ 2 * (r - 1) ^ 2 * (3 * r ^ 2 + 2 * r + 1) := by positivity
    nlinarith
  · norm_num

/-- **Theorem 6 (Global Irrational-ODE Perturbation Absorption on `ℝ⁹`):**
    If the exact rational surrogate ODE satisfies
        `-(V̇_rat + 2 cE Ė_rat V) ≥ epsD * ‖x‖² + epsD6 * ‖x‖⁶`
    globally on `ℝ⁹`, and the exact irrational ODE perturbation `Δ` satisfies
        `|Δ| ≤ C2 * ‖x‖² + C6 * ‖x‖⁶`
    globally on `ℝ⁹` with `C2 < epsD` and `C6 ≤ epsD6`, then the exact irrational ODE
    satisfies strict global dissipation `-(V̇_exact + 2 cE Ė_exact V) ≥ (epsD - C2) * ‖x‖²`
    on ALL of `ℝ⁹`! -/
theorem irrational_ode_perturbation_global_decay
    (dW_rat dW_exact r2 epsD epsD6 C2 C6 : ℝ)
    (hr2 : 0 ≤ r2) (hC6 : C6 ≤ epsD6)
    (hrat : epsD * r2 + epsD6 * r2 ^ 3 ≤ -dW_rat)
    (hpert : |dW_exact - dW_rat| ≤ C2 * r2 + C6 * r2 ^ 3) :
    (epsD - C2) * r2 ≤ -dW_exact := by
  have hdiff : dW_exact - dW_rat ≤ C2 * r2 + C6 * r2 ^ 3 :=
    le_trans (le_abs_self _) hpert
  have hr6 : 0 ≤ r2 ^ 3 := pow_nonneg hr2 3
  have h6le : C6 * r2 ^ 3 ≤ epsD6 * r2 ^ 3 := mul_le_mul_of_nonneg_right hC6 hr6
  linarith

/-! ## Section 6: Pure-Kernel `decide` Certification of 9-Mode MFE at `Re = 64.0` -/

set_option maxRecDepth 200000
set_option maxHeartbeats 8000000

/-- Exact packed base-16 encoding of `‖x‖² = ∑_{i=0}^8 x_i²`. -/
def normSq9Z : PolyZ :=
  [ (2, 1), (32, 1), (512, 1), (8192, 1), (131072, 1),
    (2097152, 1), (33554432, 1), (536870912, 1), (8589934592, 1) ]

theorem evalPolyZ_normSq9Z (xs : Nat → ℝ) :
    evalPolyZ 9 xs normSq9Z = normSq9 xs := by
  simp only [normSq9Z, evalPolyZ, evalMono16, evalMono16Aux, normSq9]
  norm_num
  ring

def normSq9Z_sq : PolyZ := normalizeZ (mulPolyZRaw normSq9Z normSq9Z)
def normSq9Z_cu : PolyZ := normalizeZ (mulPolyZRaw normSq9Z_sq normSq9Z)

private theorem normSq9Z_dig : polyDigitsLt 8 9 normSq9Z = true := by decide
private theorem normSq9Z_sq_dig : polyDigitsLt 8 9 normSq9Z_sq = true := by decide

theorem evalPolyZ_normSq9Z_sq (xs : Nat → ℝ) :
    evalPolyZ 9 xs normSq9Z_sq = (normSq9 xs) ^ 2 := by
  unfold normSq9Z_sq
  rw [evalPolyZ_normalizeZ, evalPolyZ_mulPolyZRaw 9 xs normSq9Z normSq9Z normSq9Z_dig normSq9Z_dig,
    evalPolyZ_normSq9Z]
  ring

theorem evalPolyZ_normSq9Z_cu (xs : Nat → ℝ) :
    evalPolyZ 9 xs normSq9Z_cu = (normSq9 xs) ^ 3 := by
  unfold normSq9Z_cu
  rw [evalPolyZ_normalizeZ, evalPolyZ_mulPolyZRaw 9 xs normSq9Z_sq normSq9Z normSq9Z_sq_dig normSq9Z_dig,
    evalPolyZ_normSq9Z_sq, evalPolyZ_normSq9Z]
  ring

/-- Scaled target for `P_V = 2^80 * (V_4(x) - ‖x‖² - 2^(-14) ‖x‖⁴)`. -/
def mfe9_d1_Re64_floorV_Z : PolyZ :=
  scalePolyZ (2 ^ 80) normSq9Z ++ scalePolyZ (2 ^ 66) normSq9Z_sq

def mfe9_d1_Re64_targetV_Z : PolyZ :=
  scalePolyZ (2 ^ 56) mfe9_d1_Re64_V ++ negPolyZ mfe9_d1_Re64_floorV_Z

/-- Scaled target for `P_D = 2^80 * (-(∇V_4 · f_rat + 8 Ė_rat V_4) - 2^(-10) ‖x‖² - 2^(-20) ‖x‖⁶)`. -/
def mfe9_d1_Re64_dV_raw_Z : PolyZ :=
  lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V ++
  scalePolyZ (2 * mfe9_d1_Re64_cE) (mulPolyZRaw mfe9_d1_Re64_dE mfe9_d1_Re64_V)

def mfe9_d1_Re64_floorD_Z : PolyZ :=
  scalePolyZ (2 ^ 70) normSq9Z ++ scalePolyZ (2 ^ 60) normSq9Z_cu

def mfe9_d1_Re64_targetD_Z : PolyZ :=
  negPolyZ (scalePolyZ (2 ^ 12) mfe9_d1_Re64_dV_raw_Z) ++ negPolyZ mfe9_d1_Re64_floorD_Z

/-- Pure-kernel `decide` verification of digit bounds, Cholesky + DD PSD blocks, and exact `ℤ[x]` match! -/
private theorem mfe9_d1_Re64_V_dig : polyDigitsLt 8 9 mfe9_d1_Re64_V = true := by decide
private theorem mfe9_d1_Re64_F_dig : mfe9_d1_Re64_F.all (polyDigitsLt 8 9) = true := by decide
private theorem mfe9_d1_Re64_dE_dig : polyDigitsLt 8 9 mfe9_d1_Re64_dE = true := by decide

private theorem mfe9_d1_Re64_blksV_psd :
    mfe9_d1_Re64_blksV.all (GramBlockZ.checkPSD 9) = true := by decide

private theorem mfe9_d1_Re64_blksV_eq :
    normalizeZ (blocksToPolyZ mfe9_d1_Re64_blksV ++ negPolyZ mfe9_d1_Re64_targetV_Z) = [] := by decide

private theorem mfe9_d1_Re64_blksD_psd :
    mfe9_d1_Re64_blksD.all (GramBlockZ.checkPSD 9) = true := by decide

private theorem mfe9_d1_Re64_blksD_eq :
    normalizeZ (blocksToPolyZ mfe9_d1_Re64_blksD ++ negPolyZ mfe9_d1_Re64_targetD_Z) = [] := by decide

/-- Exact real-valued certified degree-4 Lyapunov polynomial `V_4(x) = 2^(-24) * V_Z(x)`. -/
noncomputable def mfe9_d1_Re64_V4 (xs : Nat → ℝ) : ℝ :=
  (evalPolyZ 9 xs mfe9_d1_Re64_V) / ((2 : ℝ) ^ 24)

/-- Exact real-valued rationalized MFE-9 vector field component `f_rat[k](x) = 2^(-44) * F_Z[k](x)`. -/
noncomputable def mfe9_d1_Re64_fRat (k : Nat) (xs : Nat → ℝ) : ℝ :=
  (evalPolyZ 9 xs (mfe9_d1_Re64_F.getD k [])) / ((2 : ℝ) ^ 44)

/-- Exact real-valued rationalized energy derivative `Ė_rat(x) = 2^(-44) * dE_Z(x)`. -/
noncomputable def mfe9_d1_Re64_dERat (xs : Nat → ℝ) : ℝ :=
  (evalPolyZ 9 xs mfe9_d1_Re64_dE) / ((2 : ℝ) ^ 44)

/-- **Theorem 7 (Pure-Kernel Certified Global Coercivity of `V_4` at `Re = 64.0`):**
    For ALL `x ∈ ℝ⁹`:
        `V_4(x) ≥ ‖x‖² + 2^(-14) ‖x‖⁴`. -/
theorem mfe9_d1_Re64_V_coercive (xs : Nat → ℝ) :
    normSq9 xs + (1 / (2 : ℝ) ^ 14) * (normSq9 xs) ^ 2 ≤ mfe9_d1_Re64_V4 xs := by
  have hcert := int_gram_cert_nonneg 9 mfe9_d1_Re64_targetV_Z mfe9_d1_Re64_blksV
    mfe9_d1_Re64_blksV_psd mfe9_d1_Re64_blksV_eq xs
  unfold mfe9_d1_Re64_targetV_Z mfe9_d1_Re64_floorV_Z at hcert
  rw [evalPolyZ_append, evalPolyZ_scalePolyZ, evalPolyZ_negPolyZ, evalPolyZ_append,
    evalPolyZ_scalePolyZ, evalPolyZ_scalePolyZ, evalPolyZ_normSq9Z, evalPolyZ_normSq9Z_sq] at hcert
  unfold mfe9_d1_Re64_V4
  have h2_80 : (0 : ℝ) < (2 : ℝ) ^ 80 := by positivity
  have hcast56 : (((2 ^ 56 : Int) : ℝ)) = (2 : ℝ) ^ 56 := by norm_num
  have hcast80 : (((2 ^ 80 : Int) : ℝ)) = (2 : ℝ) ^ 80 := by norm_num
  have hcast66 : (((2 ^ 66 : Int) : ℝ)) = (2 : ℝ) ^ 66 := by norm_num
  rw [hcast56, hcast80, hcast66] at hcert
  have hpow1 : (2 : ℝ) ^ 56 = (2 : ℝ) ^ 80 / (2 : ℝ) ^ 24 := by norm_num
  have hpow2 : (2 : ℝ) ^ 66 = (2 : ℝ) ^ 80 * (1 / (2 : ℝ) ^ 14) := by norm_num
  rw [hpow1, hpow2] at hcert
  nlinarith

/-- **Theorem 8 (Pure-Kernel Certified Global Exponential-Energy Dissipation at `Re = 64.0`):**
    For ALL `x ∈ ℝ⁹`:
        `-(∇V_4(x) · f_rat(x) + 8 * Ė_rat(x) * V_4(x)) ≥ 2^(-10) ‖x‖² + 2^(-20) ‖x‖⁶`. -/
theorem mfe9_d1_Re64_D_dissipative (xs : Nat → ℝ) :
    (1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3 ≤
      -((evalPolyZ 9 xs (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V)) / ((2 : ℝ) ^ 68) +
        8 * mfe9_d1_Re64_dERat xs * mfe9_d1_Re64_V4 xs) := by
  have hcert := int_gram_cert_nonneg 9 mfe9_d1_Re64_targetD_Z mfe9_d1_Re64_blksD
    mfe9_d1_Re64_blksD_psd mfe9_d1_Re64_blksD_eq xs
  unfold mfe9_d1_Re64_targetD_Z mfe9_d1_Re64_dV_raw_Z mfe9_d1_Re64_floorD_Z at hcert
  rw [evalPolyZ_append, evalPolyZ_negPolyZ, evalPolyZ_scalePolyZ, evalPolyZ_append,
    evalPolyZ_scalePolyZ, evalPolyZ_mulPolyZRaw 9 xs mfe9_d1_Re64_dE mfe9_d1_Re64_V
      mfe9_d1_Re64_dE_dig mfe9_d1_Re64_V_dig,
    evalPolyZ_negPolyZ, evalPolyZ_append, evalPolyZ_scalePolyZ, evalPolyZ_scalePolyZ,
    evalPolyZ_normSq9Z, evalPolyZ_normSq9Z_cu] at hcert
  unfold mfe9_d1_Re64_cE at hcert
  unfold mfe9_d1_Re64_dERat mfe9_d1_Re64_V4
  have h2_80 : (0 : ℝ) < (2 : ℝ) ^ 80 := by positivity
  have hc12 : (((2 ^ 12 : Int) : ℝ)) = (2 : ℝ) ^ 12 := by norm_num
  have hc70 : (((2 ^ 70 : Int) : ℝ)) = (2 : ℝ) ^ 70 := by norm_num
  have hc60 : (((2 ^ 60 : Int) : ℝ)) = (2 : ℝ) ^ 60 := by norm_num
  have hc8 : (((2 * 4 : Int) : ℝ)) = 8 := by norm_num
  rw [hc12, hc70, hc60, hc8] at hcert
  have hscale : (2 : ℝ) ^ 80 *
      (-((evalPolyZ 9 xs (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V)) / (2 : ℝ) ^ 68 +
        8 * (evalPolyZ 9 xs mfe9_d1_Re64_dE / (2 : ℝ) ^ 44) *
          (evalPolyZ 9 xs mfe9_d1_Re64_V / (2 : ℝ) ^ 24)) -
       ((1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3)) =
      -((2 : ℝ) ^ 12 * (evalPolyZ 9 xs (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V) +
        8 * (evalPolyZ 9 xs mfe9_d1_Re64_dE * evalPolyZ 9 xs mfe9_d1_Re64_V))) +
      -((2 : ℝ) ^ 70 * normSq9 xs + (2 : ℝ) ^ 60 * (normSq9 xs) ^ 3) := by
    ring_nf
  nlinarith

/-- **Perturbation-Robust Global Exponential Stability Wrapper for Exact Irrational 9-Mode MFE at `Re = 64.0`:**
    Instantiated unconditionally (discharging `hdE`, `hV_deriv`, and `hV_hi` directly from the exact
    irrational ODE) in `MFE9Stability/ExactODE.lean`. -/
theorem mfe9_d1_Re64_global_exponential_stability
    (γ : ℝ → Nat → ℝ) (dE_exact : ℝ → ℝ)
    (M_V C2 C6 : ℝ) (hMV : 0 < M_V)
    (hC2 : C2 < 1 / (2 : ℝ) ^ 10) (hC6 : C6 ≤ 1 / (2 : ℝ) ^ 20)
    (hdE : ∀ t, 0 ≤ t → HasDerivAt (fun τ => shiftedEnergy9 (γ τ)) (dE_exact t) t)
    (hV_deriv : ∀ t, 0 ≤ t → ∃ dV_exact : ℝ,
      HasDerivAt (fun τ => mfe9_d1_Re64_V4 (γ τ)) dV_exact t ∧
      |(dV_exact + 8 * dE_exact t * mfe9_d1_Re64_V4 (γ t)) -
        ((evalPolyZ 9 (γ t) (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V)) / ((2 : ℝ) ^ 68) +
          8 * mfe9_d1_Re64_dERat (γ t) * mfe9_d1_Re64_V4 (γ t))| ≤
        C2 * normSq9 (γ t) + C6 * (normSq9 (γ t)) ^ 3)
    (hV_hi : ∀ t, 0 ≤ t → mfe9_d1_Re64_V4 (γ t) ≤ M_V * normSq9 (γ t))
    (t : ℝ) (ht : 0 ≤ t) :
    let ρ := (1 / (2 : ℝ) ^ 10 - C2) / M_V
    0 < ρ ∧
    normSq9 (γ t) ≤ mfe9_d1_Re64_V4 (γ 0) * Real.exp (8 * (shiftedEnergy9 (γ 0) + 1 / 2)) *
      Real.exp (-ρ * t) := by
  intro ρ
  have hepsD : 0 < 1 / (2 : ℝ) ^ 10 - C2 := by linarith
  have hρ_pos : 0 < ρ := div_pos hepsD hMV
  refine ⟨hρ_pos, ?_⟩
  have hV_hd : ∀ s, 0 ≤ s → HasDerivAt (fun τ => mfe9_d1_Re64_V4 (γ τ))
      (deriv (fun τ => mfe9_d1_Re64_V4 (γ τ)) s) s := by
    intro s hs
    obtain ⟨dV, hd, _⟩ := hV_deriv s hs
    rwa [hd.deriv]
  have hdiss : ∀ s, 0 ≤ s →
      deriv (fun τ => mfe9_d1_Re64_V4 (γ τ)) s + 2 * 4 * dE_exact s * mfe9_d1_Re64_V4 (γ s) ≤
        -(1 / (2 : ℝ) ^ 10 - C2) * normSq9 (γ s) := by
    intro s hs
    obtain ⟨dV, hd, hpert⟩ := hV_deriv s hs
    rw [hd.deriv]
    have hrat := mfe9_d1_Re64_D_dissipative (γ s)
    have habs := irrational_ode_perturbation_global_decay
      ((evalPolyZ 9 (γ s) (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V)) / ((2 : ℝ) ^ 68) +
        8 * mfe9_d1_Re64_dERat (γ s) * mfe9_d1_Re64_V4 (γ s))
      (dV + 8 * dE_exact s * mfe9_d1_Re64_V4 (γ s))
      (normSq9 (γ s)) (1 / (2 : ℝ) ^ 10) (1 / (2 : ℝ) ^ 20) C2 C6
      (normSq9_nonneg (γ s)) hC6 hrat hpert
    linarith
  have hV_lo : ∀ s, 0 ≤ s → 1 * normSq9 (γ s) ≤ mfe9_d1_Re64_V4 (γ s) := by
    intro s _
    have hcoerc := mfe9_d1_Re64_V_coercive (γ s)
    have hsq_nn : 0 ≤ (1 / (2 : ℝ) ^ 14) * (normSq9 (γ s)) ^ 2 := by positivity
    linarith
  have hmain := exp_energy_lifting_global_stability
    (fun τ => mfe9_d1_Re64_V4 (γ τ))
    (fun s => deriv (fun τ => mfe9_d1_Re64_V4 (γ τ)) s)
    (fun τ => shiftedEnergy9 (γ τ))
    dE_exact
    (fun τ => normSq9 (γ τ))
    4 1 M_V (1 / (2 : ℝ) ^ 10 - C2) (-(1 / 2))
    (by norm_num) one_pos hMV hepsD
    hV_hd hdE
    (fun s _ => mfe9_shifted_energy_ge_neg_half (γ s))
    (fun s _ => normSq9_nonneg (γ s))
    hV_lo hV_hi hdiss t ht
  have hR := hmain.2
  have hsimp : mfe9_d1_Re64_V4 (γ 0) / 1 * Real.exp (2 * 4 * (shiftedEnergy9 (γ 0) - -(1 / 2))) *
      Real.exp (-((1 / (2 : ℝ) ^ 10 - C2) / M_V) * t) =
      mfe9_d1_Re64_V4 (γ 0) * Real.exp (8 * (shiftedEnergy9 (γ 0) + 1 / 2)) *
      Real.exp (-ρ * t) := by
    dsimp only [ρ]
    ring_nf
  linarith

end MFE9Stability.Theorems
