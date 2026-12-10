import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Mathematical Principle Module: Exponential-Polynomial, Exponential-Energy & Sublevel-ROA Lyapunov Stability
(`QEDCore.Principles.LyapunovAndSOS`)

Domain-agnostic stability and bifurcation theorems for nonlinear dynamical systems (hydrodynamic
shear flows, magnetohydrodynamics, geophysical/climate box models, power-grid swing networks,
autocatalytic / mass-action chemical reaction networks, Lotka–Volterra population dynamics,
and infinite-dimensional dissipative PDEs):

1. **Factorized & Matrix Exponential-Polynomial Functionals (`expPolyAux`, `quadFormExpPoly`):**
   Unconditionally preserve positivity/zero-set of `w²` or `wᵀ P(y) w` while placing zero sign
   constraints on `ψ(x)`.
2. **Universal Exponential-Energy Lifting (`expEnergyLift`, `W(t) = V(t) exp(2 c_E E(t))`):**
   Lifting an unconstrained degree-`2d` positive-definite Lyapunov candidate `V` by `exp(2 c_E E)`
   injects a strictly stabilizing degree-`(2d+2)` viscous tail globally without S-procedures.
3. **Infinite-Dimensional Uncertain-Tail Dissipation Cancellation & Young Absorption:**
   Cancels unresolved high-wavenumber viscous coupling (`uncertainTail_expEnergyLift_bound`) and
   absorbs degree-`2..6` rational-to-irrational perturbations (`young_r_deg_le_2_6_sos`,
   `perturbation_global_decay_absorption`).
4. **Compact Sublevel-Barrier Region-of-Attraction & Saddle-Node Sign-Change Principles:**
   Topological `sInf` first-exit trapping & Grönwall decay (`sublevel_roa_exponential_decay`) and
   strictly positive coexisting-equilibrium existence (`exists_pos_equilibrium_of_sign_change`).
-/

namespace QEDCore.Principles.LyapunovAndSOS

open Real

/-- Universal exponential-polynomial auxiliary functional `W(w, ψ) = w² * exp(2 * ψ)`. -/
noncomputable def expPolyAux (w ψ : ℝ) : ℝ :=
  (w ^ 2) * Real.exp (2 * ψ)

/-- Universal exponential-energy lifted Lyapunov functional `W(V, E, cE) = V * exp(2 * cE * E)`. -/
noncomputable def expEnergyLift (V E cE : ℝ) : ℝ :=
  V * Real.exp (2 * cE * E)

/-- **Global Non-Negativity of Exponential-Polynomial Functional:** `0 ≤ w² exp(2 ψ)` for all `w, ψ ∈ ℝ`. -/
theorem expPolyAux_nonneg (w ψ : ℝ) : 0 ≤ expPolyAux w ψ := by
  unfold expPolyAux
  exact mul_nonneg (sq_nonneg w) (le_of_lt (Real.exp_pos (2 * ψ)))

/-- **Exact Zero-Set Characterization (`W(w, ψ) = 0 ↔ w = 0`):**
    Because `exp(2 ψ) > 0` unconditionally, `W` vanishes exclusively on the invariant manifold `w = 0`. -/
theorem expPolyAux_eq_zero_iff (w ψ : ℝ) : expPolyAux w ψ = 0 ↔ w = 0 := by
  unfold expPolyAux
  rw [mul_eq_zero]
  constructor
  · rintro (hw | hexp)
    · exact sq_eq_zero_iff.mp hw
    · exfalso
      exact (ne_of_gt (Real.exp_pos (2 * ψ))) hexp
  · intro hw
    left
    simp [hw]

/-- **Universal Factorized Exponential-Polynomial Decay Bound:**
    For any factorized mode rate `dw = w * g` and auxiliary rate `dψ`, if `g + dψ ≤ -ε`,
    then the orbital rate `2 * (w * dw + w² * dψ) * exp(2 * ψ)` is bounded above by
    `-2 * ε * expPolyAux w ψ` for all `w, ψ ∈ ℝ` with zero positivity requirement on `ψ`. -/
theorem expPolyAux_factorized_decay_bound (w g ψ dψ ε : ℝ) (hdec : g + dψ ≤ -ε) :
    2 * (w * (w * g) + (w ^ 2) * dψ) * Real.exp (2 * ψ) ≤ -2 * ε * expPolyAux w ψ := by
  unfold expPolyAux
  have hfac : w * (w * g) + (w ^ 2) * dψ = (w ^ 2) * (g + dψ) := by ring
  rw [hfac]
  have hw2 : 0 ≤ w ^ 2 := sq_nonneg w
  have hexp : 0 ≤ Real.exp (2 * ψ) := le_of_lt (Real.exp_pos (2 * ψ))
  have h1 : (w ^ 2) * (g + dψ) ≤ (w ^ 2) * (-ε) := mul_le_mul_of_nonneg_left hdec hw2
  have h2 : 2 * ((w ^ 2) * (g + dψ)) ≤ 2 * ((w ^ 2) * (-ε)) := by linarith
  have h3 := mul_le_mul_of_nonneg_right h2 hexp
  linarith

/-- State-dependent matrix / quadratic-form exponential-polynomial functional
    `W(Q, ψ) = Q * exp(2 * ψ)` (where `Q = wᵀ P(y) w`). -/
noncomputable def quadFormExpPoly (Q ψ : ℝ) : ℝ :=
  Q * Real.exp (2 * ψ)

/-- **Matrix Exponential-Polynomial Coercivity Lower Bound:**
    If `μ * normSq ≤ Q`, then `μ * normSq * exp(2 ψ) ≤ quadFormExpPoly Q ψ`. -/
theorem quadFormExpPoly_lower_bound {Q μ normSq : ℝ} (hpd : μ * normSq ≤ Q) (ψ : ℝ) :
    μ * normSq * Real.exp (2 * ψ) ≤ quadFormExpPoly Q ψ := by
  unfold quadFormExpPoly
  exact mul_le_mul_of_nonneg_right hpd (le_of_lt (Real.exp_pos (2 * ψ)))

/-- **Matrix Exponential-Polynomial Orbital Decay Bound:**
    For any multi-mode invariant-subspace quadratic form `Q = wᵀ P(y) w` with orbital derivative
    `dQ = wᵀ (L_F P + P M + Mᵀ P) w`, if `dQ + 2 * dψ * Q ≤ -2 * ε * Q` (certifiable via
    `MatrixExpPolySOSResult`), then `(dQ + 2 * Q * dψ) * exp(2 ψ) ≤ -2 * ε * quadFormExpPoly Q ψ`. -/
theorem quadFormExpPoly_decay_bound (Q dQ ψ dψ ε : ℝ)
    (hdec : dQ + 2 * dψ * Q ≤ -2 * ε * Q) :
    (dQ + 2 * Q * dψ) * Real.exp (2 * ψ) ≤ -2 * ε * quadFormExpPoly Q ψ := by
  unfold quadFormExpPoly
  have hexp : 0 ≤ Real.exp (2 * ψ) := le_of_lt (Real.exp_pos (2 * ψ))
  have hcomm : dQ + 2 * Q * dψ = dQ + 2 * dψ * Q := by ring
  rw [hcomm]
  have hmul := mul_le_mul_of_nonneg_right hdec hexp
  linarith

/-- **Differential Grönwall Decay Inequality:**
    If `V` has derivative `V'` on `[0, s]` (`0 ≤ s`) satisfying `V'(t) ≤ -α * V(t)`,
    then `V(s) ≤ V(0) * exp(-α * s)`. -/
theorem gronwall_exponential_decay_of_le
    (V V' : ℝ → ℝ) (s α : ℝ) (hs : 0 ≤ s)
    (hderiv : ∀ t ∈ Set.Icc 0 s, HasDerivAt V (V' t) t)
    (hdec : ∀ t ∈ Set.Icc 0 s, V' t ≤ -α * V t) :
    V s ≤ V 0 * Real.exp (-α * s) := by
  rcases lt_or_eq_of_le hs with hlt_s | rfl
  · let g : ℝ → ℝ := fun t => V t * Real.exp (α * t)
    have hdg : ∀ t ∈ Set.Icc 0 s,
        HasDerivAt g (V' t * Real.exp (α * t) + V t * (Real.exp (α * t) * (α * 1))) t := by
      intro t ht
      have hd_lin : HasDerivAt (fun τ : ℝ => α * τ) (α * 1) t := (hasDerivAt_id t).const_mul α
      have hd_exp : HasDerivAt (fun τ : ℝ => Real.exp (α * τ)) (Real.exp (α * t) * (α * 1)) t :=
        (Real.hasDerivAt_exp (α * t)).comp t hd_lin
      exact (hderiv t ht).mul hd_exp
    have hcont : ContinuousOn g (Set.Icc 0 s) :=
      fun t ht => (hdg t ht).continuousAt.continuousWithinAt
    have hdiff : DifferentiableOn ℝ g (Set.Ioo 0 s) :=
      fun t ht => (hdg t (Set.Ioo_subset_Icc_self ht)).differentiableAt.differentiableWithinAt
    obtain ⟨c, hc_ioo, hc_eq⟩ := exists_deriv_eq_slope g hlt_s hcont hdiff
    have hc_icc : c ∈ Set.Icc 0 s := Set.Ioo_subset_Icc_self hc_ioo
    have hg_deriv_le : deriv g c ≤ 0 := by
      rw [(hdg c hc_icc).deriv]
      have hfac : V' c * Real.exp (α * c) + V c * (Real.exp (α * c) * (α * 1)) =
          (V' c + α * V c) * Real.exp (α * c) := by ring
      rw [hfac]
      have hvc : V' c + α * V c ≤ 0 := by linarith [hdec c hc_icc]
      exact mul_nonpos_of_nonpos_of_nonneg hvc (le_of_lt (Real.exp_pos (α * c)))
    have hslope_le : (g s - g 0) / (s - 0) ≤ 0 := by
      rw [← hc_eq]
      exact hg_deriv_le
    have hds : 0 < s - 0 := by linarith
    have hmul : (g s - g 0) / (s - 0) * (s - 0) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hslope_le (le_of_lt hds)
    rw [div_mul_cancel₀ _ (ne_of_gt hds)] at hmul
    have hg0 : g 0 = V 0 := by simp [g]
    have hgs_le : g s ≤ V 0 := by linarith
    have hVs : V s = g s * Real.exp (-α * s) := by
      dsimp [g]
      rw [mul_assoc, ← Real.exp_add]
      have hz : α * s + -α * s = 0 := by ring
      rw [hz, Real.exp_zero, mul_one]
    rw [hVs]
    exact mul_le_mul_of_nonneg_right hgs_le (le_of_lt (Real.exp_pos (-α * s)))
  · simp

/-- **Compact Sublevel-Barrier Region-of-Attraction & Exponential Convergence Theorem:**
    If `0 ≤ V(0) < ρ`, `0 ≤ α`, `V` is differentiable along the trajectory, and the local
    decay condition `V'(t) ≤ -α * V(t)` holds inside the sublevel basin `{V(t) ≤ ρ}`, then
    the trajectory is **forward-trapped strictly inside `{V < ρ}` for all `t ≥ 0`** and
    satisfies `V(t₁) ≤ V(0) * exp(-α * t₁)`. -/
theorem sublevel_roa_exponential_decay
    (V V' : ℝ → ℝ) (t₁ α ρ : ℝ)
    (ht₁ : 0 ≤ t₁) (hα : 0 ≤ α) (hV0_nn : 0 ≤ V 0) (hV0_lt : V 0 < ρ)
    (hderiv : ∀ t, HasDerivAt V (V' t) t)
    (hdec : ∀ t ∈ Set.Icc 0 t₁, V t ≤ ρ → V' t ≤ -α * V t) :
    V t₁ < ρ ∧ V t₁ ≤ V 0 * Real.exp (-α * t₁) := by
  have hcont : Continuous V :=
    continuous_iff_continuousAt.mpr (fun t => (hderiv t).continuousAt)
  have htrap : ∀ t ∈ Set.Icc 0 t₁, V t < ρ := by
    by_contra hnot
    push Not at hnot
    rcases hnot with ⟨tb, htb_mem, htb_ge⟩
    let S : Set ℝ := Set.Icc 0 t₁ ∩ {t | V t = ρ}
    have hS_ne : S.Nonempty := by
      have hρ_in : ρ ∈ Set.Icc (V 0) (V tb) := ⟨le_of_lt hV0_lt, htb_ge⟩
      obtain ⟨th, hth_icc, hth_eq⟩ :=
        intermediate_value_Icc htb_mem.1 hcont.continuousOn hρ_in
      exact ⟨th, ⟨⟨hth_icc.1, le_trans hth_icc.2 htb_mem.2⟩, hth_eq⟩⟩
    have hS_closed : IsClosed S :=
      isClosed_Icc.inter (isClosed_eq hcont continuous_const)
    have hS_bdd : BddBelow S := ⟨0, fun t ht => ht.1.1⟩
    set τ := sInf S
    have hτ_mem : τ ∈ S := hS_closed.csInf_mem hS_ne hS_bdd
    have hVτ_eq : V τ = ρ := hτ_mem.2
    have hle_on_τ : ∀ t ∈ Set.Icc 0 τ, V t ≤ ρ := by
      intro t ht
      by_contra hgt
      push Not at hgt
      have ht_lt_τ : t < τ := by
        rcases lt_or_eq_of_le ht.2 with hlt | rfl
        · exact hlt
        · linarith
      have hρ_in2 : ρ ∈ Set.Icc (V 0) (V t) := ⟨le_of_lt hV0_lt, le_of_lt hgt⟩
      obtain ⟨s, hs_icc, hs_eq⟩ :=
        intermediate_value_Icc ht.1 hcont.continuousOn hρ_in2
      have hs_in_S : s ∈ S :=
        ⟨⟨hs_icc.1, le_trans hs_icc.2 (le_trans (le_of_lt ht_lt_τ) hτ_mem.1.2)⟩, hs_eq⟩
      have hτ_le_s : τ ≤ s := csInf_le hS_bdd hs_in_S
      linarith [hs_icc.2]
    have hVτ_le : V τ ≤ V 0 * Real.exp (-α * τ) :=
      gronwall_exponential_decay_of_le V V' τ α hτ_mem.1.1
        (fun t _ => hderiv t)
        (fun t ht => hdec t ⟨ht.1, le_trans ht.2 hτ_mem.1.2⟩ (hle_on_τ t ht))
    have hexp_le_one : Real.exp (-α * τ) ≤ 1 := by
      rw [Real.exp_le_one_iff]
      have : 0 ≤ α * τ := mul_nonneg hα hτ_mem.1.1
      linarith
    have hVτ_le_V0 : V 0 * Real.exp (-α * τ) ≤ V 0 * 1 :=
      mul_le_mul_of_nonneg_left hexp_le_one hV0_nn
    linarith
  refine ⟨htrap t₁ ⟨ht₁, le_refl t₁⟩, ?_⟩
  exact gronwall_exponential_decay_of_le V V' t₁ α ht₁
    (fun t _ => hderiv t)
    (fun t ht => hdec t ht (le_of_lt (htrap t ht)))

/-- **Saddle-Node / Positive Coexisting-Equilibrium Sign-Change Theorem:**
    If an equilibrium residual `f : ℝ → ℝ` is continuous on `[a, b]` (`0 < a ≤ b`) and changes
    sign across `[a, b]` (`f a * f b ≤ 0`), then there exists a strictly positive equilibrium
    `x* ∈ [a, b]` (`0 < x*`, hence `x* ≠ 0`) with `f x* = 0`. -/
theorem exists_pos_equilibrium_of_sign_change
    (f : ℝ → ℝ) (a b : ℝ) (ha : 0 < a) (hab : a ≤ b)
    (hcont : ContinuousOn f (Set.Icc a b))
    (hsign : f a * f b ≤ 0) :
    ∃ x_star ∈ Set.Icc a b, 0 < x_star ∧ f x_star = 0 := by
  by_cases hfa : 0 ≤ f a
  · rcases eq_or_lt_of_le hfa with hfa0 | hfa_pos
    · exact ⟨a, ⟨le_refl a, hab⟩, ha, hfa0.symm⟩
    · have hfb_le : f b ≤ 0 := by
        by_contra hfb_pos
        push Not at hfb_pos
        have := mul_pos hfa_pos hfb_pos
        linarith
      obtain ⟨x_star, hx_mem, hx_eq⟩ :=
        intermediate_value_Icc' hab hcont ⟨hfb_le, le_of_lt hfa_pos⟩
      exact ⟨x_star, hx_mem, lt_of_lt_of_le ha hx_mem.1, hx_eq⟩
  · push Not at hfa
    have hfb_ge : 0 ≤ f b := by
      by_contra hfb_neg
      push Not at hfb_neg
      have := mul_pos_of_neg_of_neg hfa hfb_neg
      linarith
    obtain ⟨x_star, hx_mem, hx_eq⟩ :=
      intermediate_value_Icc hab hcont ⟨le_of_lt hfa, hfb_ge⟩
    exact ⟨x_star, hx_mem, lt_of_lt_of_le ha hx_mem.1, hx_eq⟩

/-- Elementary differential monotonicity lemma: if `f'(t) ≤ 0` for all `t ≥ 0`, then `f(t) ≤ f(0)`. -/
private theorem nonpos_deriv_le_zero_aux (f f' : ℝ → ℝ)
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

/-- Pure exponential Gronwall decay: if `y'(t) ≤ -r * y(t)` for all `t ≥ 0`, then `y(t) ≤ y(0) exp(-r t)`. -/
private theorem pure_exp_decay_aux (y y' : ℝ → ℝ) (r : ℝ)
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
  have hHt := nonpos_deriv_le_zero_aux H H' hHd hHnp t ht
  simp only [H, mul_zero, Real.exp_zero, one_mul] at hHt
  have h1 : (Real.exp (r * t) * y t) * Real.exp (-r * t) ≤ y 0 * Real.exp (-r * t) :=
    mul_le_mul_of_nonneg_right hHt (le_of_lt (Real.exp_pos _))
  have hcancel : Real.exp (r * t) * y t * Real.exp (-r * t) = y t := by
    have hadd : r * t + (-r * t) = 0 := by ring
    rw [mul_right_comm, ← Real.exp_add, hadd, Real.exp_zero, one_mul]
  linarith

/-- **Universal Exponential-Energy Lifting Global Stability Principle:**
    For any smooth trajectory with energy `E(t) ≥ E_min`, lifted functional
    `W(t) = expEnergyLift (V t) (E t) cE = V(t) * exp(2 * cE * E(t))` (`cE ≥ 0`), and
    perturbation norm-squared `R(t) ≥ 0`: if `c1 * R(t) ≤ V(t) ≤ M_V * R(t)` and
    `V'(t) + 2 * cE * E'(t) * V(t) ≤ -epsD * R(t)` for all `t ≥ 0`, then `W(t)` decays
    exponentially at rate `ρ = epsD / M_V > 0` and
    `R(t) ≤ (V(0) / c1) * exp(2 * cE * (E(0) - E_min)) * exp(-(epsD / M_V) * t)` for all `t ≥ 0`. -/
theorem expEnergyLift_global_exp_decay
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
    expEnergyLift (V t) (E t) cE ≤
      expEnergyLift (V 0) (E 0) cE * Real.exp (-(epsD / M_V) * t) ∧
    R t ≤ (V 0 / c1) * Real.exp (2 * cE * (E 0 - E_min)) * Real.exp (-(epsD / M_V) * t) := by
  let W : ℝ → ℝ := fun s => expEnergyLift (V s) (E s) cE
  let W' : ℝ → ℝ := fun s => (V' s + 2 * cE * E' s * V s) * Real.exp (2 * cE * E s)
  have hdW : ∀ s, 0 ≤ s → HasDerivAt W (W' s) s := by
    intro s hs
    have hexp : HasDerivAt (fun τ => Real.exp (2 * cE * E τ))
        (Real.exp (2 * cE * E s) * (2 * cE * E' s)) s :=
      ((hdE s hs).const_mul (2 * cE)).exp
    have hmul := (hdV s hs).mul hexp
    convert hmul using 1
    · funext τ; rfl
    · simp only [W']; ring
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
    simpa [W, W', expEnergyLift, mul_assoc] using hmul
  have hWt : W t ≤ W 0 * Real.exp (-(epsD / M_V) * t) :=
    pure_exp_decay_aux W W' (epsD / M_V) hdW hW_decay_ineq t ht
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

/-- **Infinite-Dimensional Uncertain-Tail Dissipation Cancellation Principle:**
    For any dissipative PDE partitioned into resolved modes (`V ≥ 0`) and unresolved tail
    (`E_tot' = E_res' - (2/Re) D_tail + C_lin`, `D_tail ≥ 0`), lifting via
    `W_PDE(t) = expEnergyLift (V t) (E_tot t) cE` cancels all unresolved dissipation-dominated
    coupling `V' ≤ V_res' + β * D_tail * V` whenever `β ≤ 4 * cE / Re`. -/
theorem uncertainTail_expEnergyLift_bound
    (V V' V_res' E_tot E_res' D_tail C_lin β : ℝ → ℝ) (Re cE : ℝ)
    (hRe : 0 < Re) (_hcE : 0 ≤ cE)
    (hdV : ∀ t, 0 ≤ t → HasDerivAt V (V' t) t)
    (hdEtot : ∀ t, 0 ≤ t → HasDerivAt E_tot (E_res' t - (2 / Re) * D_tail t + C_lin t) t)
    (hV_nn : ∀ t, 0 ≤ t → 0 ≤ V t)
    (hD_nn : ∀ t, 0 ≤ t → 0 ≤ D_tail t)
    (hV_coup : ∀ t, 0 ≤ t → V' t ≤ V_res' t + β t * D_tail t * V t)
    (hβ : ∀ t, 0 ≤ t → β t ≤ (4 * cE) / Re)
    (t : ℝ) (ht : 0 ≤ t) :
    ∃ W' : ℝ,
      HasDerivAt (fun τ => expEnergyLift (V τ) (E_tot τ) cE) W' t ∧
      W' ≤ Real.exp (2 * cE * E_tot t) *
        (V_res' t + 2 * cE * (E_res' t + C_lin t) * V t) := by
  refine ⟨(V' t + 2 * cE * (E_res' t - (2 / Re) * D_tail t + C_lin t) * V t) *
    Real.exp (2 * cE * E_tot t), ?_, ?_⟩
  · have hexp : HasDerivAt (fun τ => Real.exp (2 * cE * E_tot τ))
        (Real.exp (2 * cE * E_tot t) * (2 * cE * (E_res' t - (2 / Re) * D_tail t + C_lin t))) t :=
      ((hdEtot t ht).const_mul (2 * cE)).exp
    have hmul := (hdV t ht).mul hexp
    convert hmul using 1
    · funext τ; rfl
    · ring
  · have hRe_ne : Re ≠ 0 := ne_of_gt hRe
    have hcoeff : β t - 2 * cE * (2 / Re) ≤ 0 := by
      have h1 := hβ t ht
      have h2 : 2 * cE * (2 / Re) = (4 * cE) / Re := by field_simp [hRe_ne]; ring
      linarith
    have hDV_nn : 0 ≤ D_tail t * V t := mul_nonneg (hD_nn t ht) (hV_nn t ht)
    have htail_np : (β t - 2 * cE * (2 / Re)) * (D_tail t * V t) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hcoeff hDV_nn
    have hinner : V' t + 2 * cE * (E_res' t - (2 / Re) * D_tail t + C_lin t) * V t ≤
        V_res' t + 2 * cE * (E_res' t + C_lin t) * V t := by
      have hc := hV_coup t ht
      nlinarith
    have hmul := mul_le_mul_of_nonneg_right hinner (le_of_lt (Real.exp_pos (2 * cE * E_tot t)))
    linarith

/-- **Global Degree-2-to-6 SOS Young Absorption Inequality:**
    For every `r ≥ 0` and `d ∈ {2, 3, 4, 5, 6}`, `r^d ≤ ((6-d)/4) r^2 + ((d-2)/4) r^6`,
    proved via explicit nonnegative polynomial SOS factorizations. -/
theorem young_r_deg_le_2_6_sos (r : ℝ) (hr : 0 ≤ r) (d : Nat) (hd1 : 2 ≤ d) (hd2 : d ≤ 6) :
    r ^ d ≤ ((6 - (d : ℝ)) / 4) * r ^ 2 + (((d : ℝ) - 2) / 4) * r ^ 6 := by
  have hd_cases : d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 5 ∨ d = 6 := by omega
  rcases hd_cases with rfl | rfl | rfl | rfl | rfl
  · norm_num
  · have h : (3 / 4 : ℝ) * r ^ 2 + (1 / 4 : ℝ) * r ^ 6 - r ^ 3 =
        (1 / 4 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (r ^ 2 + 2 * r + 3) := by ring
    have hnn : 0 ≤ (1 / 4 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (r ^ 2 + 2 * r + 3) := by positivity
    norm_num; linarith
  · have h : (1 / 2 : ℝ) * r ^ 2 + (1 / 2 : ℝ) * r ^ 6 - r ^ 4 =
        (1 / 2 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 := by ring
    have hnn : 0 ≤ (1 / 2 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 := by positivity
    norm_num; linarith
  · have h : (1 / 4 : ℝ) * r ^ 2 + (3 / 4 : ℝ) * r ^ 6 - r ^ 5 =
        (1 / 4 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (3 * r ^ 2 + 2 * r + 1) := by ring
    have hnn : 0 ≤ (1 / 4 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (3 * r ^ 2 + 2 * r + 1) := by positivity
    norm_num; linarith
  · norm_num

/-- **Global Rational-to-Irrational Perturbation Absorption Principle:**
    If a certified rational surrogate satisfies `-dW_rat ≥ epsD * N + epsD6 * N^3`,
    `|dW_exact - dW_rat| ≤ C2 * N + C6 * N^3`, and `C6 ≤ epsD6`, then `dW_exact ≤ -(epsD - C2) * N`. -/
theorem perturbation_global_decay_absorption
    (dW_rat dW_exact N epsD epsD6 C2 C6 : ℝ)
    (hN : 0 ≤ N) (hC6 : C6 ≤ epsD6)
    (hrat : epsD * N + epsD6 * N ^ 3 ≤ -dW_rat)
    (hpert : |dW_exact - dW_rat| ≤ C2 * N + C6 * N ^ 3) :
    dW_exact ≤ -(epsD - C2) * N := by
  have hupper : dW_exact - dW_rat ≤ C2 * N + C6 * N ^ 3 := (abs_le.mp hpert).2
  have hN3 : 0 ≤ N ^ 3 := pow_nonneg hN 3
  have h6 : C6 * N ^ 3 ≤ epsD6 * N ^ 3 := mul_le_mul_of_nonneg_right hC6 hN3
  linarith

/-- **Global Degree-2-to-8 SOS Young Absorption Inequality:**
    For every `r ≥ 0` and `d ∈ {2, 3, 4, 5, 6, 7, 8}`, `r^d ≤ ((8-d)/6) r^2 + ((d-2)/6) r^8`,
    proved via explicit nonnegative polynomial SOS factorizations. -/
theorem young_r_deg_le_2_8_sos (r : ℝ) (hr : 0 ≤ r) (d : Nat) (hd1 : 2 ≤ d) (hd2 : d ≤ 8) :
    r ^ d ≤ ((8 - (d : ℝ)) / 6) * r ^ 2 + (((d : ℝ) - 2) / 6) * r ^ 8 := by
  have hd_cases : d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 5 ∨ d = 6 ∨ d = 7 ∨ d = 8 := by omega
  rcases hd_cases with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · norm_num
  · have h : (5 / 6 : ℝ) * r ^ 2 + (1 / 6 : ℝ) * r ^ 8 - r ^ 3 =
        (1 / 6 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (r ^ 4 + 2 * r ^ 3 + 3 * r ^ 2 + 4 * r + 5) := by ring
    have hnn : 0 ≤ (1 / 6 : ℝ) * r ^ 2 * (r - 1) ^ 2 *
        (r ^ 4 + 2 * r ^ 3 + 3 * r ^ 2 + 4 * r + 5) := by positivity
    norm_num; linarith
  · have h : (4 / 6 : ℝ) * r ^ 2 + (2 / 6 : ℝ) * r ^ 8 - r ^ 4 =
        (1 / 3 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 * (r ^ 2 + 2) := by ring
    have hnn : 0 ≤ (1 / 3 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 * (r ^ 2 + 2) := by positivity
    norm_num; linarith
  · have h : (3 / 6 : ℝ) * r ^ 2 + (3 / 6 : ℝ) * r ^ 8 - r ^ 5 =
        (1 / 2 : ℝ) * r ^ 2 * (r ^ 3 - 1) ^ 2 := by ring
    have hnn : 0 ≤ (1 / 2 : ℝ) * r ^ 2 * (r ^ 3 - 1) ^ 2 := by positivity
    norm_num; linarith
  · have h : (2 / 6 : ℝ) * r ^ 2 + (4 / 6 : ℝ) * r ^ 8 - r ^ 6 =
        (1 / 3 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 * (2 * r ^ 2 + 1) := by ring
    have hnn : 0 ≤ (1 / 3 : ℝ) * r ^ 2 * (r ^ 2 - 1) ^ 2 * (2 * r ^ 2 + 1) := by positivity
    norm_num; linarith
  · have h : (1 / 6 : ℝ) * r ^ 2 + (5 / 6 : ℝ) * r ^ 8 - r ^ 7 =
        (1 / 6 : ℝ) * r ^ 2 * (r - 1) ^ 2 * (5 * r ^ 4 + 4 * r ^ 3 + 3 * r ^ 2 + 2 * r + 1) := by ring
    have hnn : 0 ≤ (1 / 6 : ℝ) * r ^ 2 * (r - 1) ^ 2 *
        (5 * r ^ 4 + 4 * r ^ 3 + 3 * r ^ 2 + 2 * r + 1) := by positivity
    norm_num; linarith
  · norm_num

/-- **Global Degree-8 Rational-to-Irrational Perturbation Absorption Principle:**
    If a certified degree-8 SOS rational surrogate satisfies `-dW_rat ≥ epsD * N + epsD8 * N^4`,
    `|dW_exact - dW_rat| ≤ C2 * N + C8 * N^4`, and `C8 ≤ epsD8`, then `dW_exact ≤ -(epsD - C2) * N`. -/
theorem perturbation_global_decay_absorption_deg8
    (dW_rat dW_exact N epsD epsD8 C2 C8 : ℝ)
    (hN : 0 ≤ N) (hC8 : C8 ≤ epsD8)
    (hrat : epsD * N + epsD8 * N ^ 4 ≤ -dW_rat)
    (hpert : |dW_exact - dW_rat| ≤ C2 * N + C8 * N ^ 4) :
    dW_exact ≤ -(epsD - C2) * N := by
  have hupper : dW_exact - dW_rat ≤ C2 * N + C8 * N ^ 4 := (abs_le.mp hpert).2
  have hN4 : 0 ≤ N ^ 4 := pow_nonneg hN 4
  have h8 : C8 * N ^ 4 ≤ epsD8 * N ^ 4 := mul_le_mul_of_nonneg_right hC8 hN4
  linarith

end QEDCore.Principles.LyapunovAndSOS
