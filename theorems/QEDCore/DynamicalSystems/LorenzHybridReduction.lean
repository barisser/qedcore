import QEDCore.DynamicalSystems.LorenzGradientLike

/-!
# Analytical & Algebraic Foundation for the Hybrid Near-Homoclinic Extension (`ρ ∈ [13.52, 13.922]`)

Formalizes inside Lean 4's pure kernel (`0 sorry`, `0 native_decide`, standard axioms only):

1. **Tight Absorbing Cylinder (`lorenz_absorbing_cylinder_gronwall` & `lorenz_absorbing_cylinder`):**
   For every `ρ : ℝ`, `E₀(t) = y(t)^2 + (z(t) - ρ)^2` satisfies the exact identity
   `E₀'(t) = -2 (E₀(t) - (16/15) ρ^2) - (10/3) (z(t) - (1/5) ρ)^2`, hence every trajectory
   enters and remains in the compact positively invariant cylinder
   `K_ρ = {y^2 + (z - ρ)^2 ≤ (16/15) ρ^2 + 1 ∧ |x| ≤ √((16/15) ρ^2 + 1)}`.
2. **Upper Half-Space Descent (`lorenz_upper_halfspace_descent` & `lorenz_upper_halfspace_converges`):**
   For every `ρ > 1`, `W₁ = (1/10) x^2 + y^2 + (z - (ρ - 1))^2` obeys
   `W₁' = -2 (x - y)^2 - (16/3) z (z - (ρ - 1)) ≤ 0` on `{z ≥ ρ - 1}`; consequently any trajectory
   remaining in `{z ≥ ρ - 1}` for all `t ≥ t₀` satisfies `x(t) - y(t) → 0` and `z(t) → ρ - 1`.
3. **Lower Half-Space Monotone & Decay Identities (`lorenz_lower_Qpp_monotone`, `lorenz_lower_Qpm_decay`):**
   On `{z ≤ ρ - 1}` with `ρ > 1`:
   - `(x + 10 y)' = 10 x (ρ - 1 - z) ≥ 0` on `Q_{++}`, with strictly inward boundary flow on
     `{x = 0, y > 0}` and `{y = 0, x > 0}`;
   - On `Q_{+-}` (`x ≥ 0, y ≤ 0`), `x(t) ≤ x(t₀) e^{-10(t - t₀)}` and `-y(t) ≤ (-y(t₀)) e^{-(t - t₀)}`,
     forcing exponential decay to `O = (0, 0, 0)`.
4. **Exact Affine Linearity of the `C_+(c)`-Shifted Vector Field (`lorenz_shifted_affine_in_c`):**
   With `ρ = 1 + (3/8) c^2` and `u = (x - c, y - c, z - (ρ - 1))`, the Lorenz vector field is
   *exactly affine* in `c`, justifying two-endpoint convex SOS certification of a single
   parameter-uniform Lyapunov basin `B_+(ρ)` across `c ∈ [c₁, c₂]`.
5. **Tall Asymmetric `z`-Chimney Isolating-Block Theorem (`lorenz_chimney_stay_converges`,
   `lorenz_chimney_exit_through_xi`, plus exact instantiations for all three hybrid bands
   `[13.52, 13.90]`, `[13.90, 13.92]`, `[13.92, 13.922]`):**
   In fixed rational linear coordinates `x = ξ + η`, `y = (171/100) ξ - (81/100) η`, the tall
   chimney `U_O = {|ξ| ≤ δ_ξ, |η| ≤ δ_η, z ∈ [z_lo, 10]}` has strictly inward flow on `η = ±δ_η`,
   `z = 10`, and `z = z_lo`, and `Q = ξ^2 - η^2 - (1/1000) z^2` satisfies `Q' ≥ c₀ (ξ^2 + η^2 + z^2)`
   everywhere on `U_O`. Hence any trajectory staying in `U_O` forever converges to `O = (0, 0, 0)`,
   and any trajectory leaving `int(U_O)` must first exit through `{|ξ| = δ_ξ}`.
-/

namespace QEDCore.DynamicalSystems.LorenzHybridReduction

open QEDCore.DynamicalSystems.LorenzGradientLike
open Filter Topology

/-! ## Section 1: Tight Absorbing Cylinder `K_ρ` -/

/-- Exact Grönwall decay of the tight cylinder energy `E₀(t) = y(t)^2 + (z(t) - ρ)^2`
    for every `ρ : ℝ` and every global Lorenz-63 trajectory. -/
theorem lorenz_absorbing_cylinder_gronwall {ρ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z) :
    ∀ t ≥ 0,
      ((y t) ^ 2 + (z t - ρ) ^ 2 - (16 / 15 : ℝ) * ρ ^ 2) * Real.exp (2 * t) ≤
        (y 0) ^ 2 + (z 0 - ρ) ^ 2 - (16 / 15 : ℝ) * ρ ^ 2 := by
  let R2 : ℝ := (16 / 15 : ℝ) * ρ ^ 2
  let E0 : ℝ → ℝ := fun t => (y t) ^ 2 + (z t - ρ) ^ 2
  let g : ℝ → ℝ := fun t => (E0 t - R2) * Real.exp (2 * t)
  have hg_deriv : ∀ t, HasDerivAt g
      (((2 * y t * (x t * (ρ - z t) - y t) +
         2 * (z t - ρ) * (x t * y t - (8 / 3 : ℝ) * z t)) +
        2 * (E0 t - R2)) * Real.exp (2 * t)) t := by
    intro t
    have hy2 : HasDerivAt (fun s => (y s) ^ 2) (2 * y t * (x t * (ρ - z t) - y t)) t := by
      convert (hsol.hy t).pow 2 using 1; norm_num
    have hzs : HasDerivAt (fun s => z s - ρ) (x t * y t - (8 / 3 : ℝ) * z t) t := by
      simpa using (hsol.hz t).sub_const ρ
    have hz2 : HasDerivAt (fun s => (z s - ρ) ^ 2)
        (2 * (z t - ρ) * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
      convert hzs.pow 2 using 1; norm_num
    have hE : HasDerivAt (fun s => E0 s - R2)
        (2 * y t * (x t * (ρ - z t) - y t) +
         2 * (z t - ρ) * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
      simpa [E0] using (hy2.add hz2).sub_const R2
    have hexp : HasDerivAt (fun s => Real.exp (2 * s)) (2 * Real.exp (2 * t)) t := by
      have hlin : HasDerivAt (fun s => 2 * s) 2 t := by simpa using (hasDerivAt_id t).const_mul 2
      simpa [mul_comm] using hlin.exp
    convert hE.mul hexp using 1
    ring
  have hg_nonpos : ∀ t, deriv g t ≤ 0 := by
    intro t
    rw [(hg_deriv t).deriv]
    apply mul_nonpos_of_nonpos_of_nonneg _ (Real.exp_pos _).le
    dsimp only [E0, R2]
    have hsq : 0 ≤ (10 / 3 : ℝ) * (z t - (1 / 5 : ℝ) * ρ) ^ 2 := by positivity
    linarith
  have hg_anti : Antitone g :=
    antitone_of_deriv_nonpos (fun t => (hg_deriv t).differentiableAt) hg_nonpos
  intro t ht
  have hle := hg_anti ht
  dsimp only [g, E0, R2] at hle
  simpa using hle

/-- Finite-time entry and forward invariance of the tight absorbing cylinder
    `K_ρ = {y^2 + (z - ρ)^2 ≤ (16/15) ρ^2 + 1 ∧ |x| ≤ √((16/15) ρ^2 + 1)}`. -/
theorem lorenz_absorbing_cylinder {ρ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z) :
    ∃ T₀ ≥ 0, ∀ t ≥ T₀,
      (y t) ^ 2 + (z t - ρ) ^ 2 ≤ (16 / 15 : ℝ) * ρ ^ 2 + 1 ∧
      |x t| ≤ Real.sqrt ((16 / 15 : ℝ) * ρ ^ 2 + 1) := by
  let R2 : ℝ := (16 / 15 : ℝ) * ρ ^ 2
  let M : ℝ := R2 + 1
  have hM_pos : 0 < M := by dsimp only [M, R2]; positivity
  -- Step 1: Find T₁ ≥ 0 such that ∀ t ≥ T₁, y(t)^2 + (z(t) - ρ)^2 ≤ R2 + 1/2.
  let c₀ : ℝ := max ((y 0) ^ 2 + (z 0 - ρ) ^ 2 - R2) 0
  have hc₀_nn : 0 ≤ c₀ := le_max_right _ _
  have hE_decay : ∀ t ≥ 0, (y t) ^ 2 + (z t - ρ) ^ 2 ≤ R2 + c₀ * Real.exp (-2 * t) := by
    intro t ht
    have hgr := lorenz_absorbing_cylinder_gronwall hsol t ht
    have h1 : ((y t) ^ 2 + (z t - ρ) ^ 2 - R2) * Real.exp (2 * t) ≤ c₀ :=
      le_trans hgr (le_max_left _ _)
    have hexp_pos : 0 < Real.exp (-2 * t) := Real.exp_pos _
    have h2 : ((y t) ^ 2 + (z t - ρ) ^ 2 - R2) * Real.exp (2 * t) * Real.exp (-2 * t) ≤
        c₀ * Real.exp (-2 * t) := mul_le_mul_of_nonneg_right h1 hexp_pos.le
    have hcan : Real.exp (2 * t) * Real.exp (-2 * t) = 1 := by
      rw [← Real.exp_add]; simp
    have h3 : (y t) ^ 2 + (z t - ρ) ^ 2 - R2 ≤ c₀ * Real.exp (-2 * t) := by
      calc (y t) ^ 2 + (z t - ρ) ^ 2 - R2
          = ((y t) ^ 2 + (z t - ρ) ^ 2 - R2) * (Real.exp (2 * t) * Real.exp (-2 * t)) := by rw [hcan, mul_one]
        _ = ((y t) ^ 2 + (z t - ρ) ^ 2 - R2) * Real.exp (2 * t) * Real.exp (-2 * t) := by ring
        _ ≤ c₀ * Real.exp (-2 * t) := h2
    linarith
  have htend_e : Tendsto (fun t : ℝ => c₀ * Real.exp (-2 * t)) atTop (nhds 0) := by
    have hneg : Tendsto (fun t : ℝ => -2 * t) atTop atBot :=
      Tendsto.const_mul_atTop_of_neg (by norm_num : (-2 : ℝ) < 0) tendsto_id
    simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul c₀
  rw [Metric.tendsto_atTop] at htend_e
  obtain ⟨T₁_raw, hT₁_raw⟩ := htend_e (1 / 2) (by norm_num)
  let T₁ : ℝ := max T₁_raw 0
  have hT₁_nn : 0 ≤ T₁ := le_max_right _ _
  have hE_half : ∀ t ≥ T₁, (y t) ^ 2 + (z t - ρ) ^ 2 ≤ R2 + 1 / 2 := by
    intro t ht
    have h1 := hE_decay t (le_trans hT₁_nn ht)
    have h2 := hT₁_raw t (le_trans (le_max_left _ _) ht)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (mul_nonneg hc₀_nn (Real.exp_pos _).le)] at h2
    linarith
  -- Step 2: For t ≥ T₁, |y(t)| ≤ √(R2 + 1/2) < √(R2 + 1) = √M, so x(t) decays into |x| ≤ √M.
  let Ry : ℝ := Real.sqrt (R2 + 1 / 2)
  have hRy_lt : Ry < Real.sqrt M := by
    apply Real.sqrt_lt_sqrt (by dsimp only [R2]; positivity)
    dsimp only [M]; linarith
  have hy_bound : ∀ t ≥ T₁, |y t| ≤ Ry := by
    intro t ht
    have hE := hE_half t ht
    have hy2 : (y t) ^ 2 ≤ R2 + 1 / 2 := by nlinarith [sq_nonneg (z t - ρ)]
    rw [← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt hy2
  -- Show (x(t) - Ry) * exp(10*t) is nonincreasing on [T₁, ∞), and similarly (-x(t) - Ry) * exp(10*t).
  have hx_upper_gronwall : ∀ t ≥ T₁, (x t - Ry) * Real.exp (10 * (t - T₁)) ≤ x T₁ - Ry := by
    let h : ℝ → ℝ := fun s => (x s - Ry) * Real.exp (10 * (s - T₁))
    have hh_deriv : ∀ s, HasDerivAt h ((10 * (y s - Ry)) * Real.exp (10 * (s - T₁))) s := by
      intro s
      have h1 : HasDerivAt (fun u => x u - Ry) (10 * (y s - x s)) s := by
        simpa using (hsol.hx s).sub_const Ry
      have h2 : HasDerivAt (fun u => Real.exp (10 * (u - T₁))) (10 * Real.exp (10 * (s - T₁))) s := by
        have hlin : HasDerivAt (fun u => 10 * (u - T₁)) 10 s := by
          simpa using ((hasDerivAt_id s).sub_const T₁).const_mul 10
        simpa [mul_comm] using hlin.exp
      convert h1.mul h2 using 1
      ring
    have hh_anti : AntitoneOn h (Set.Ici T₁) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici T₁)
      · exact fun s _ => (hh_deriv s).continuousAt.continuousWithinAt
      · exact fun s _ => (hh_deriv s).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hh_deriv s).deriv]
        have hs1 : T₁ ≤ s := interior_subset hs
        have hys : y s ≤ Ry := le_trans (le_abs_self _) (hy_bound s hs1)
        exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (Real.exp_pos _).le
    intro t ht
    have hle := hh_anti Set.self_mem_Ici ht ht
    dsimp only [h] at hle
    simpa using hle
  have hx_lower_gronwall : ∀ t ≥ T₁, (-x t - Ry) * Real.exp (10 * (t - T₁)) ≤ -x T₁ - Ry := by
    let h : ℝ → ℝ := fun s => (-x s - Ry) * Real.exp (10 * (s - T₁))
    have hh_deriv : ∀ s, HasDerivAt h ((10 * (-y s - Ry)) * Real.exp (10 * (s - T₁))) s := by
      intro s
      have h1 : HasDerivAt (fun u => -x u - Ry) (-(10 * (y s - x s))) s := by
        simpa using (hsol.hx s).neg.sub_const Ry
      have h2 : HasDerivAt (fun u => Real.exp (10 * (u - T₁))) (10 * Real.exp (10 * (s - T₁))) s := by
        have hlin : HasDerivAt (fun u => 10 * (u - T₁)) 10 s := by
          simpa using ((hasDerivAt_id s).sub_const T₁).const_mul 10
        simpa [mul_comm] using hlin.exp
      convert h1.mul h2 using 1
      ring
    have hh_anti : AntitoneOn h (Set.Ici T₁) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici T₁)
      · exact fun s _ => (hh_deriv s).continuousAt.continuousWithinAt
      · exact fun s _ => (hh_deriv s).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hh_deriv s).deriv]
        have hs1 : T₁ ≤ s := interior_subset hs
        have hys : -y s ≤ Ry := le_trans (neg_le_abs _) (hy_bound s hs1)
        exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (Real.exp_pos _).le
    intro t ht
    have hle := hh_anti Set.self_mem_Ici ht ht
    dsimp only [h] at hle
    simpa using hle
  let c₁ : ℝ := max (|x T₁| + Ry) 1
  have hc₁_pos : 0 < c₁ := lt_of_lt_of_le zero_lt_one (le_max_right _ _)
  have hgap : 0 < Real.sqrt M - Ry := sub_pos.mpr hRy_lt
  have htend_x : Tendsto (fun t : ℝ => c₁ * Real.exp (-10 * (t - T₁))) atTop (nhds 0) := by
    have hneg : Tendsto (fun t : ℝ => -10 * (t - T₁)) atTop atBot := by
      have hsub : Tendsto (fun t : ℝ => t - T₁) atTop atTop :=
        tendsto_atTop_add_const_right _ (-T₁) tendsto_id
      exact Tendsto.const_mul_atTop_of_neg (by norm_num : (-10 : ℝ) < 0) hsub
    simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul c₁
  rw [Metric.tendsto_atTop] at htend_x
  obtain ⟨T₂_raw, hT₂_raw⟩ := htend_x (Real.sqrt M - Ry) hgap
  let T₀ : ℝ := max T₁ T₂_raw
  refine ⟨T₀, le_trans hT₁_nn (le_max_left _ _), ?_⟩
  intro t ht
  have ht1 : T₁ ≤ t := le_trans (le_max_left _ _) ht
  have ht2 : T₂_raw ≤ t := le_trans (le_max_right _ _) ht
  have hE := hE_half t ht1
  have hsmall := hT₂_raw t ht2
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (mul_nonneg hc₁_pos.le (Real.exp_pos _).le)] at hsmall
  have hcan : Real.exp (10 * (t - T₁)) * Real.exp (-10 * (t - T₁)) = 1 := by
    rw [← Real.exp_add]; ring_nf; simp
  have hexp_pos : 0 < Real.exp (-10 * (t - T₁)) := Real.exp_pos _
  have hx_le : x t ≤ Real.sqrt M := by
    have h1 : (x t - Ry) * Real.exp (10 * (t - T₁)) ≤ c₁ := by
      have := hx_upper_gronwall t ht1
      have hxb : x T₁ - Ry ≤ |x T₁| + Ry := by linarith [le_abs_self (x T₁), Real.sqrt_nonneg (R2 + 1 / 2)]
      exact le_trans this (le_trans hxb (le_max_left _ _))
    have h2 : x t - Ry ≤ c₁ * Real.exp (-10 * (t - T₁)) := by
      have := mul_le_mul_of_nonneg_right h1 hexp_pos.le
      calc x t - Ry = (x t - Ry) * (Real.exp (10 * (t - T₁)) * Real.exp (-10 * (t - T₁))) := by rw [hcan, mul_one]
        _ = (x t - Ry) * Real.exp (10 * (t - T₁)) * Real.exp (-10 * (t - T₁)) := by ring
        _ ≤ c₁ * Real.exp (-10 * (t - T₁)) := this
    linarith
  have hx_ge : -Real.sqrt M ≤ x t := by
    have h1 : (-x t - Ry) * Real.exp (10 * (t - T₁)) ≤ c₁ := by
      have := hx_lower_gronwall t ht1
      have hxb : -x T₁ - Ry ≤ |x T₁| + Ry := by linarith [neg_le_abs (x T₁), Real.sqrt_nonneg (R2 + 1 / 2)]
      exact le_trans this (le_trans hxb (le_max_left _ _))
    have h2 : -x t - Ry ≤ c₁ * Real.exp (-10 * (t - T₁)) := by
      have := mul_le_mul_of_nonneg_right h1 hexp_pos.le
      calc -x t - Ry = (-x t - Ry) * (Real.exp (10 * (t - T₁)) * Real.exp (-10 * (t - T₁))) := by rw [hcan, mul_one]
        _ = (-x t - Ry) * Real.exp (10 * (t - T₁)) * Real.exp (-10 * (t - T₁)) := by ring
        _ ≤ c₁ * Real.exp (-10 * (t - T₁)) := this
    linarith
  exact ⟨by dsimp only [R2] at hE; linarith, abs_le.mpr ⟨hx_ge, hx_le⟩⟩

/-! ## Section 2: Upper Half-Space `{z ≥ ρ - 1}` Exact Nonlinear-Cancellation Descent -/

/-- Exact derivative identity for `W₁ = (1/10) x^2 + y^2 + (z - (ρ - 1))^2` along any Lorenz-63
    trajectory: all cubic `x y z` terms cancel identically! -/
theorem lorenz_upper_halfspace_descent {ρ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z) :
    ∀ t, HasDerivAt
      (fun s => (1 / 10 : ℝ) * (x s) ^ 2 + (y s) ^ 2 + (z s - (ρ - 1)) ^ 2)
      (-2 * (x t - y t) ^ 2 - (16 / 3 : ℝ) * z t * (z t - (ρ - 1))) t := by
  intro t
  have hx2 : HasDerivAt (fun s => (1 / 10 : ℝ) * (x s) ^ 2)
      ((1 / 10 : ℝ) * (2 * x t * (10 * (y t - x t)))) t := by
    convert ((hsol.hx t).pow 2).const_mul (1 / 10 : ℝ) using 1; ring
  have hy2 : HasDerivAt (fun s => (y s) ^ 2) (2 * y t * (x t * (ρ - z t) - y t)) t := by
    convert (hsol.hy t).pow 2 using 1; norm_num
  have hzs : HasDerivAt (fun s => z s - (ρ - 1)) (x t * y t - (8 / 3 : ℝ) * z t) t := by
    simpa using (hsol.hz t).sub_const (ρ - 1)
  have hz2 : HasDerivAt (fun s => (z s - (ρ - 1)) ^ 2)
      (2 * (z t - (ρ - 1)) * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
    convert hzs.pow 2 using 1; norm_num
  convert (hx2.add hy2).add hz2 using 1
  ring

/-- Any Lorenz-63 trajectory with `ρ > 1` that remains in `{z ≥ ρ - 1}` for all `t ≥ t₀`
    must satisfy `x(t) - y(t) → 0` and `z(t) → ρ - 1` as `t → ∞`. -/
theorem lorenz_upper_halfspace_converges {ρ t₀ : ℝ} (hρ : 1 < ρ)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z)
    (hz_ge : ∀ t ≥ t₀, ρ - 1 ≤ z t) :
    Tendsto (fun t => x t - y t) atTop (nhds 0) ∧
    Tendsto z atTop (nhds (ρ - 1)) := by
  -- Time-shift by t₀ so the domain is [0, ∞).
  let xs : ℝ → ℝ := fun s => x (s + t₀)
  let ys : ℝ → ℝ := fun s => y (s + t₀)
  let zs : ℝ → ℝ := fun s => z (s + t₀)
  have hsol_s : LorenzSol ρ xs ys zs := by
    refine ⟨?_, ?_, ?_⟩
    · intro s
      have h := (hsol.hx (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
    · intro s
      have h := (hsol.hy (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
    · intro s
      have h := (hsol.hz (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
  obtain ⟨B, hB_pos, hB⟩ := lorenz_coord_bounded hsol_s
  let V : ℝ → ℝ := fun s => -((1 / 10 : ℝ) * (xs s) ^ 2 + (ys s) ^ 2 + (zs s - (ρ - 1)) ^ 2)
  let D : ℝ → ℝ := fun s => 2 * (xs s - ys s) ^ 2 + (16 / 3 : ℝ) * zs s * (zs s - (ρ - 1))
  let g : ℝ → ℝ := fun s => 2 * (xs s - ys s) ^ 2 + (16 / 3 : ℝ) * (ρ - 1) * (zs s - (ρ - 1))
  have hV_deriv : ∀ s ≥ 0, HasDerivAt V (D s) s := by
    intro s _
    convert (lorenz_upper_halfspace_descent hsol_s s).neg using 1
    dsimp only [D]; ring
  have hzs_ge : ∀ s ≥ 0, ρ - 1 ≤ zs s := fun s hs => hz_ge (s + t₀) (by linarith)
  have hD_ge : ∀ s ≥ 0, g s ≤ D s := by
    intro s hs
    have h1 := hzs_ge s hs
    dsimp only [g, D]
    nlinarith
  have hg_nn : ∀ s ≥ 0, 0 ≤ g s := by
    intro s hs
    have h1 := hzs_ge s hs
    dsimp only [g]
    nlinarith [sq_nonneg (xs s - ys s)]
  have hV_bdd : ∀ s ≥ 0, V s ≤ 0 := by
    intro s _
    dsimp only [V]
    nlinarith [sq_nonneg (xs s), sq_nonneg (ys s), sq_nonneg (zs s - (ρ - 1))]
  -- Lipschitz bound on g(s) via bounded derivative of g on [0, ∞).
  let g' : ℝ → ℝ := fun s =>
    4 * (xs s - ys s) * (10 * (ys s - xs s) - (xs s * (ρ - zs s) - ys s)) +
    (16 / 3 : ℝ) * (ρ - 1) * (xs s * ys s - (8 / 3 : ℝ) * zs s)
  have hg_deriv : ∀ s ≥ 0, HasDerivAt g (g' s) s := by
    intro s _
    have hdiff : HasDerivAt (fun u => xs u - ys u)
        (10 * (ys s - xs s) - (xs s * (ρ - zs s) - ys s)) s := (hsol_s.hx s).sub (hsol_s.hy s)
    have h1 : HasDerivAt (fun u => 2 * (xs u - ys u) ^ 2)
        (4 * (xs s - ys s) * (10 * (ys s - xs s) - (xs s * (ρ - zs s) - ys s))) s := by
      convert (hdiff.pow 2).const_mul 2 using 1; ring
    have h2 : HasDerivAt (fun u => (16 / 3 : ℝ) * (ρ - 1) * (zs u - (ρ - 1)))
        ((16 / 3 : ℝ) * (ρ - 1) * (xs s * ys s - (8 / 3 : ℝ) * zs s)) s := by
      convert ((hsol_s.hz s).sub_const (ρ - 1)).const_mul ((16 / 3 : ℝ) * (ρ - 1)) using 1
    convert h1.add h2 using 1
  let L : ℝ := 4 * (2 * B) * (20 * B + B * (|ρ| + B) + B) +
               (16 / 3 : ℝ) * (ρ - 1) * (B * B + (8 / 3 : ℝ) * B) + 1
  have hL_pos : 0 < L := by dsimp only [L]; positivity
  have hg'_bdd : ∀ s ≥ 0, |g' s| ≤ L := by
    intro s hs
    obtain ⟨hxb, hyb, hzb⟩ := hB s hs
    have hxy : |xs s - ys s| ≤ 2 * B := by
      calc |xs s - ys s| ≤ |xs s| + |ys s| := abs_sub _ _
        _ ≤ B + B := by linarith
        _ = 2 * B := by ring
    have hdx : |10 * (ys s - xs s)| ≤ 20 * B := by
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 10), abs_sub_comm]
      linarith
    have hdy : |xs s * (ρ - zs s) - ys s| ≤ B * (|ρ| + B) + B := by
      have h1 : |ρ - zs s| ≤ |ρ| + B := le_trans (abs_sub _ _) (by linarith)
      have h2 : |xs s * (ρ - zs s)| ≤ B * (|ρ| + B) := by
        rw [abs_mul]; exact mul_le_mul hxb h1 (abs_nonneg _) hB_pos.le
      exact le_trans (abs_sub _ _) (by linarith)
    have hdz : |xs s * ys s - (8 / 3 : ℝ) * zs s| ≤ B * B + (8 / 3 : ℝ) * B := by
      have h1 : |xs s * ys s| ≤ B * B := by
        rw [abs_mul]; exact mul_le_mul hxb hyb (abs_nonneg _) hB_pos.le
      have h2 : |(8 / 3 : ℝ) * zs s| ≤ (8 / 3 : ℝ) * B := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8 / 3)]; linarith
      exact le_trans (abs_sub _ _) (by linarith)
    have ht1 : |4 * (xs s - ys s) * (10 * (ys s - xs s) - (xs s * (ρ - zs s) - ys s))| ≤
        4 * (2 * B) * (20 * B + B * (|ρ| + B) + B) := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 4)]
      have hsub : |10 * (ys s - xs s) - (xs s * (ρ - zs s) - ys s)| ≤ 20 * B + B * (|ρ| + B) + B :=
        le_trans (abs_sub _ _) (by linarith)
      exact mul_le_mul (by linarith) hsub (abs_nonneg _) (by positivity)
    have ht2 : |(16 / 3 : ℝ) * (ρ - 1) * (xs s * ys s - (8 / 3 : ℝ) * zs s)| ≤
        (16 / 3 : ℝ) * (ρ - 1) * (B * B + (8 / 3 : ℝ) * B) := by
      rw [abs_mul, abs_of_pos (by linarith : (0 : ℝ) < (16 / 3 : ℝ) * (ρ - 1))]
      exact mul_le_mul_of_nonneg_left hdz (by linarith)
    dsimp only [g', L]
    exact le_trans (abs_add_le _ _) (by linarith)
  have hg_lip := lipschitz_on_Ici_of_deriv_bound hL_pos.le hg_deriv hg'_bdd
  have hg_to_0 : Tendsto g atTop (nhds 0) :=
    barbalat_mvt hL_pos hV_deriv hD_ge hg_nn hV_bdd hg_lip
  -- Extract xs - ys → 0 and zs → ρ - 1, then shift back by -t₀.
  have hxy_s : Tendsto (fun s => xs s - ys s) atTop (nhds 0) := by
    rw [Metric.tendsto_atTop] at hg_to_0 ⊢
    intro ε hε
    obtain ⟨N, hN⟩ := hg_to_0 (2 * ε ^ 2) (by positivity)
    refine ⟨max N 0, fun s hs => ?_⟩
    have hs0 : 0 ≤ s := le_trans (le_max_right _ _) hs
    have hgs := hN s (le_trans (le_max_left _ _) hs)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (hg_nn s hs0)] at hgs
    have hsq : 2 * (xs s - ys s) ^ 2 < 2 * ε ^ 2 := by
      dsimp only [g] at hgs
      have := hzs_ge s hs0
      nlinarith
    rw [Real.dist_eq, sub_zero]
    have hsq2 : (xs s - ys s) ^ 2 < ε ^ 2 := by linarith
    have habs : |xs s - ys s| ^ 2 < ε ^ 2 := by simpa [sq_abs] using hsq2
    nlinarith [abs_nonneg (xs s - ys s)]
  have hz_s : Tendsto zs atTop (nhds (ρ - 1)) := by
    rw [Metric.tendsto_atTop] at hg_to_0 ⊢
    intro ε hε
    obtain ⟨N, hN⟩ := hg_to_0 ((16 / 3 : ℝ) * (ρ - 1) * ε) (by nlinarith)
    refine ⟨max N 0, fun s hs => ?_⟩
    have hs0 : 0 ≤ s := le_trans (le_max_right _ _) hs
    have hgs := hN s (le_trans (le_max_left _ _) hs)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (hg_nn s hs0)] at hgs
    have h1 := hzs_ge s hs0
    rw [Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr h1)]
    dsimp only [g] at hgs
    nlinarith [sq_nonneg (xs s - ys s)]
  have hshift : Tendsto (fun t : ℝ => t - t₀) atTop atTop :=
    tendsto_atTop_add_const_right _ (-t₀) tendsto_id
  constructor
  · have := hxy_s.comp hshift
    simpa [Function.comp_def, xs, ys, sub_add_cancel] using this
  · have := hz_s.comp hshift
    simpa [Function.comp_def, zs, sub_add_cancel] using this

/-! ## Section 3: Lower Half-Space `{z ≤ ρ - 1}` Monotone & Decay Identities -/

/-- Exact monotone identity on `Q_{++} ∩ {z ≤ ρ - 1}`: `(x + 10 y)' = 10 x (ρ - 1 - z) ≥ 0`. -/
theorem lorenz_lower_Qpp_monotone {ρ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z) :
    ∀ t, HasDerivAt (fun s => x s + 10 * y s) (10 * x t * (ρ - 1 - z t)) t := by
  intro t
  convert (hsol.hx t).add ((hsol.hy t).const_mul 10) using 1
  ring

/-- Exponential decay to `O = (0, 0, 0)` for any trajectory staying in `Q_{+-} ∩ {z ≤ ρ - 1}`
    (`x ≥ 0`, `y ≤ 0`, `z ≤ ρ - 1`, `ρ > 1`). -/
theorem lorenz_lower_Qpm_decay {ρ t₀ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z)
    (hx_nn : ∀ t ≥ t₀, 0 ≤ x t)
    (hy_np : ∀ t ≥ t₀, y t ≤ 0)
    (hz_le : ∀ t ≥ t₀, z t ≤ ρ - 1) :
    Tendsto x atTop (nhds 0) ∧ Tendsto y atTop (nhds 0) := by
  -- 1) x'(t) = 10(y - x) ≤ -10 x => x(t) * exp(10(t - t₀)) is nonincreasing on [t₀, ∞).
  have hx_dec : ∀ t ≥ t₀, x t ≤ x t₀ * Real.exp (-10 * (t - t₀)) := by
    let h : ℝ → ℝ := fun s => x s * Real.exp (10 * (s - t₀))
    have hh_d : ∀ s, HasDerivAt h (10 * y s * Real.exp (10 * (s - t₀))) s := by
      intro s
      have he : HasDerivAt (fun u => Real.exp (10 * (u - t₀))) (10 * Real.exp (10 * (s - t₀))) s := by
        have hlin : HasDerivAt (fun u => 10 * (u - t₀)) 10 s := by
          simpa using ((hasDerivAt_id s).sub_const t₀).const_mul 10
        simpa [mul_comm] using hlin.exp
      convert (hsol.hx s).mul he using 1
      ring
    have hh_anti : AntitoneOn h (Set.Ici t₀) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici t₀)
      · exact fun s _ => (hh_d s).continuousAt.continuousWithinAt
      · exact fun s _ => (hh_d s).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hh_d s).deriv]
        have hys := hy_np s (interior_subset hs)
        exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (Real.exp_pos _).le
    intro t ht
    have hle := hh_anti Set.self_mem_Ici ht ht
    dsimp only [h] at hle
    simp only [sub_self, mul_zero, Real.exp_zero, mul_one] at hle
    have hcan : Real.exp (10 * (t - t₀)) * Real.exp (-10 * (t - t₀)) = 1 := by
      rw [← Real.exp_add]; ring_nf; simp
    have h2 := mul_le_mul_of_nonneg_right hle (Real.exp_pos (-10 * (t - t₀))).le
    calc x t = x t * (Real.exp (10 * (t - t₀)) * Real.exp (-10 * (t - t₀))) := by rw [hcan, mul_one]
      _ = x t * Real.exp (10 * (t - t₀)) * Real.exp (-10 * (t - t₀)) := by ring
      _ ≤ x t₀ * Real.exp (-10 * (t - t₀)) := h2
  -- 2) (-y)'(t) = y - (ρ - z) x ≤ y = -(-y) => (-y(t)) * exp(t - t₀) is nonincreasing on [t₀, ∞).
  have hy_dec : ∀ t ≥ t₀, -y t ≤ (-y t₀) * Real.exp (-(t - t₀)) := by
    let h : ℝ → ℝ := fun s => (-y s) * Real.exp (s - t₀)
    have hh_d : ∀ s, HasDerivAt h (-(x s * (ρ - z s)) * Real.exp (s - t₀)) s := by
      intro s
      have he : HasDerivAt (fun u => Real.exp (u - t₀)) (Real.exp (s - t₀)) s := by
        simpa using ((hasDerivAt_id s).sub_const t₀).exp
      convert (hsol.hy s).neg.mul he using 1
      simp only [Pi.neg_apply]; ring
    have hh_anti : AntitoneOn h (Set.Ici t₀) := by
      apply antitoneOn_of_deriv_nonpos (convex_Ici t₀)
      · exact fun s _ => (hh_d s).continuousAt.continuousWithinAt
      · exact fun s _ => (hh_d s).differentiableAt.differentiableWithinAt
      · intro s hs
        rw [(hh_d s).deriv]
        have hs0 : t₀ ≤ s := interior_subset hs
        have hxs := hx_nn s hs0
        have hzs := hz_le s hs0
        have hprod : 0 ≤ x s * (ρ - z s) := mul_nonneg hxs (by linarith)
        exact mul_nonpos_of_nonpos_of_nonneg (by linarith) (Real.exp_pos _).le
    intro t ht
    have hle := hh_anti Set.self_mem_Ici ht ht
    dsimp only [h] at hle
    simp only [sub_self, Real.exp_zero, mul_one] at hle
    have hcan : Real.exp (t - t₀) * Real.exp (-(t - t₀)) = 1 := by
      rw [← Real.exp_add]; simp
    have h2 := mul_le_mul_of_nonneg_right hle (Real.exp_pos (-(t - t₀))).le
    calc -y t = (-y t) * (Real.exp (t - t₀) * Real.exp (-(t - t₀))) := by rw [hcan, mul_one]
      _ = (-y t) * Real.exp (t - t₀) * Real.exp (-(t - t₀)) := by ring
      _ ≤ (-y t₀) * Real.exp (-(t - t₀)) := h2
  constructor
  · apply squeeze_zero' (eventually_atTop.mpr ⟨t₀, hx_nn⟩) (eventually_atTop.mpr ⟨t₀, hx_dec⟩)
    have hneg : Tendsto (fun t : ℝ => -10 * (t - t₀)) atTop atBot :=
      Tendsto.const_mul_atTop_of_neg (by norm_num : (-10 : ℝ) < 0)
        (tendsto_atTop_add_const_right _ (-t₀) tendsto_id)
    simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul (x t₀)
  · have hny : Tendsto (fun t => -y t) atTop (nhds 0) := by
      apply squeeze_zero' (eventually_atTop.mpr ⟨t₀, fun t ht => neg_nonneg.mpr (hy_np t ht)⟩)
        (eventually_atTop.mpr ⟨t₀, hy_dec⟩)
      have hneg : Tendsto (fun t : ℝ => -(t - t₀)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_atTop_add_const_right _ (-t₀) tendsto_id)
      simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul (-y t₀)
    simpa using hny.neg

/-! ## Section 4: Exact Affine Linearity of the `C_+(c)`-Shifted Vector Field in `c` -/

/-- Shifted Lorenz-63 vector field around `C_+(c) = (c, c, (3/8) c^2)` at `ρ = 1 + (3/8) c^2`,
    rescaled to the ball of radius `R` (`v = u / R`). -/
noncomputable def shiftedField (c R v₁ v₂ v₃ : ℝ) : ℝ × ℝ × ℝ :=
  (-10 * v₁ + 10 * v₂,
   v₁ - v₂ - c * v₃ - R * v₁ * v₃,
   c * v₁ + c * v₂ - (8 / 3 : ℝ) * v₃ + R * v₁ * v₂)

/-- Exact algebraic equivalence between the classical Lorenz-63 vector field at `ρ = 1 + (3/8) c^2`
    and `shiftedField c R` under `(x, y, z) = (c + R v₁, c + R v₂, (3/8) c^2 + R v₃)`. -/
theorem lorenz_shifted_field_eq (c R v₁ v₂ v₃ : ℝ) :
    let ρ := 1 + (3 / 8 : ℝ) * c ^ 2
    let x := c + R * v₁
    let y := c + R * v₂
    let z := (3 / 8 : ℝ) * c ^ 2 + R * v₃
    let f := shiftedField c R v₁ v₂ v₃
    10 * (y - x) = R * f.1 ∧
    x * (ρ - z) - y = R * f.2.1 ∧
    x * y - (8 / 3 : ℝ) * z = R * f.2.2 := by
  dsimp only [shiftedField]
  refine ⟨by ring, by ring, by ring⟩

/-- Exact affine-convexity theorem: because `shiftedField c R` is *exactly affine* in `c`,
    any smooth function `V` whose negative Lie derivative satisfies `-L_{f_{c₁}} V ≥ bound`
    and `-L_{f_{c₂}} V ≥ bound` at the two endpoints `c₁ ≤ c₂` satisfies `-L_{f_c} V ≥ bound`
    for **every** `c ∈ [c₁, c₂]`. -/
theorem lorenz_shifted_affine_in_c {c₁ c₂ c R v₁ v₂ v₃ g₁ g₂ g₃ bound : ℝ}
    (hc1 : c₁ ≤ c) (hc2 : c ≤ c₂)
    (h1 : -(g₁ * (shiftedField c₁ R v₁ v₂ v₃).1 +
            g₂ * (shiftedField c₁ R v₁ v₂ v₃).2.1 +
            g₃ * (shiftedField c₁ R v₁ v₂ v₃).2.2) ≥ bound)
    (h2 : -(g₁ * (shiftedField c₂ R v₁ v₂ v₃).1 +
            g₂ * (shiftedField c₂ R v₁ v₂ v₃).2.1 +
            g₃ * (shiftedField c₂ R v₁ v₂ v₃).2.2) ≥ bound) :
    -(g₁ * (shiftedField c R v₁ v₂ v₃).1 +
      g₂ * (shiftedField c R v₁ v₂ v₃).2.1 +
      g₃ * (shiftedField c R v₁ v₂ v₃).2.2) ≥ bound := by
  by_cases heq : c₁ = c₂
  · have hcc : c = c₁ := le_antisymm (heq ▸ hc2) hc1
    subst hcc; exact h1
  · have hpos : 0 < c₂ - c₁ := sub_pos.mpr (lt_of_le_of_ne (le_trans hc1 hc2) heq)
    let θ : ℝ := (c - c₁) / (c₂ - c₁)
    have hθ0 : 0 ≤ θ := div_nonneg (sub_nonneg.mpr hc1) hpos.le
    have hθ1 : θ ≤ 1 := (div_le_one hpos).mpr (by linarith)
    have hc_eq : c = (1 - θ) * c₁ + θ * c₂ := by
      dsimp only [θ]; field_simp [hpos.ne']; ring
    have haff :
        -(g₁ * (shiftedField c R v₁ v₂ v₃).1 +
          g₂ * (shiftedField c R v₁ v₂ v₃).2.1 +
          g₃ * (shiftedField c R v₁ v₂ v₃).2.2) =
        (1 - θ) * (-(g₁ * (shiftedField c₁ R v₁ v₂ v₃).1 +
                     g₂ * (shiftedField c₁ R v₁ v₂ v₃).2.1 +
                     g₃ * (shiftedField c₁ R v₁ v₂ v₃).2.2)) +
        θ * (-(g₁ * (shiftedField c₂ R v₁ v₂ v₃).1 +
               g₂ * (shiftedField c₂ R v₁ v₂ v₃).2.1 +
               g₃ * (shiftedField c₂ R v₁ v₂ v₃).2.2)) := by
      rw [hc_eq]; dsimp only [shiftedField]; ring
    rw [haff]
    nlinarith

/-! ## Section 5: Tall Asymmetric `z`-Chimney Isolating-Block Theorem -/

/-- Fixed rational chimney coordinates `ξ = (81 x + 100 y) / 252`, `η = (171 x - 100 y) / 252`,
    inverse `x = ξ + η`, `y = (171/100) ξ - (81/100) η`. -/
noncomputable def chimXi (x y : ℝ) : ℝ := ((81 / 100 : ℝ) * x + y) / (63 / 25 : ℝ)
noncomputable def chimEta (x y : ℝ) : ℝ := ((171 / 100 : ℝ) * x - y) / (63 / 25 : ℝ)

/-- Exact coordinate inversion `x = ξ + η`, `y = (171/100) ξ - (81/100) η`. -/
lemma chim_inv (x y : ℝ) :
    chimXi x y + chimEta x y = x ∧
    (171 / 100 : ℝ) * chimXi x y - (81 / 100 : ℝ) * chimEta x y = y := by
  dsimp only [chimXi, chimEta]
  constructor <;> ring

/-- Exact quadratic lower bound `x y ≥ -(a + b)^2 / (4 a) * η^2 = -(15876 / 17100) η^2`
    valid for all `ξ, η : ℝ` (independent of `δ_ξ`!). -/
theorem chim_xy_lower_bound (x y : ℝ) :
    -(15876 / 17100 : ℝ) * (chimEta x y) ^ 2 ≤ x * y := by
  set ξ := chimXi x y
  set η := chimEta x y
  obtain ⟨hx, hy⟩ := chim_inv x y
  change ξ + η = x at hx
  change (171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η = y at hy
  rw [← hx, ← hy]
  have hsq : 0 ≤ (171 / 100 : ℝ) * (ξ + (90 / 342 : ℝ) * η) ^ 2 := by
    positivity
  linarith

/-- Exact Lie derivative of `ξ`, `η`, and the quadratic saddle functional
    `Q(x, y, z) = ξ^2 - η^2 - (1/1000) z^2` along any Lorenz-63 trajectory. -/
theorem chim_derivs {ρ : ℝ} {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z) (t : ℝ) :
    let ξ := chimXi (x t) (y t)
    let η := chimEta (x t) (y t)
    let l11 := ((81 / 100 : ℝ) * 10 * (71 / 100 : ℝ) + (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l12 := (-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)
    let l21 := ((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l22 := (-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)
    HasDerivAt (fun s => chimXi (x s) (y s))
      (l11 * ξ + l12 * η - (ξ + η) * z t / (63 / 25 : ℝ)) t ∧
    HasDerivAt (fun s => chimEta (x s) (y s))
      (l21 * ξ + l22 * η + (ξ + η) * z t / (63 / 25 : ℝ)) t := by
  have hxi : HasDerivAt (fun s => chimXi (x s) (y s))
      (((81 / 100 : ℝ) * (10 * (y t - x t)) + (x t * (ρ - z t) - y t)) / (63 / 25 : ℝ)) t := by
    dsimp only [chimXi]
    exact (((hsol.hx t).const_mul (81 / 100 : ℝ)).add (hsol.hy t)).div_const (63 / 25 : ℝ)
  have heta : HasDerivAt (fun s => chimEta (x s) (y s))
      (((171 / 100 : ℝ) * (10 * (y t - x t)) - (x t * (ρ - z t) - y t)) / (63 / 25 : ℝ)) t := by
    dsimp only [chimEta]
    exact (((hsol.hx t).const_mul (171 / 100 : ℝ)).sub (hsol.hy t)).div_const (63 / 25 : ℝ)
  set ξ := chimXi (x t) (y t)
  set η := chimEta (x t) (y t)
  obtain ⟨hx, hy⟩ := chim_inv (x t) (y t)
  change ξ + η = x t at hx
  change (171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η = y t at hy
  refine ⟨?_, ?_⟩
  · convert hxi using 1; rw [← hx, ← hy]; ring
  · convert heta using 1; rw [← hx, ← hy]; ring

/-- **Tall-Chimney Algebraic Isolating-Block Certificate:**
    Packages the four algebraic inequalities on `U_O = {|ξ| ≤ dξ, |η| ≤ dη, z ∈ [zlo, zhi]}`
    for `ρ ∈ [ρ₁, ρ₂]`:
    (1) strictly inward flow on `η = ±dη`,
    (2) strictly inward flow on `z = zhi`,
    (3) strictly inward flow on `z = zlo`,
    (4) strictly positive-definite quadratic derivative `d/dt (ξ^2 - η^2 - (1/1000) z^2) ≥ c₀ (ξ^2 + η^2 + z^2)`. -/
structure ChimneySpec where
  ρ₁ : ℝ
  ρ₂ : ℝ
  dξ : ℝ
  dη : ℝ
  zlo : ℝ
  zhi : ℝ
  c₀ : ℝ
  hdξ : 0 < dξ
  hdη : 0 < dη
  hz : zlo < zhi
  hc₀ : 0 < c₀
  eta_inward : ∀ ρ ξ z, ρ₁ ≤ ρ → ρ ≤ ρ₂ → |ξ| ≤ dξ → zlo ≤ z → z ≤ zhi →
    (((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)) * ξ +
    ((-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)) * dη +
    (ξ + dη) * z / (63 / 25 : ℝ) < 0
  z_top_inward : ∀ ξ η, |ξ| ≤ dξ → |η| ≤ dη →
    (ξ + η) * ((171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η) - (8 / 3 : ℝ) * zhi < 0
  z_bot_inward : 0 < -(15876 / 17100 : ℝ) * dη ^ 2 - (8 / 3 : ℝ) * zlo
  Q_pos_def : ∀ ρ ξ η z, ρ₁ ≤ ρ → ρ ≤ ρ₂ → zlo ≤ z → z ≤ zhi →
    let l11 := ((81 / 100 : ℝ) * 10 * (71 / 100 : ℝ) + (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l12 := (-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)
    let l21 := ((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l22 := (-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)
    2 * ξ * (l11 * ξ + l12 * η - (ξ + η) * z / (63 / 25 : ℝ)) -
    2 * η * (l21 * ξ + l22 * η + (ξ + η) * z / (63 / 25 : ℝ)) -
    (2 / 1000 : ℝ) * z * ((ξ + η) * ((171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η) - (8 / 3 : ℝ) * z)
    ≥ c₀ * (ξ ^ 2 + η ^ 2 + z ^ 2)

/-- **Trajectories staying in the tall chimney `U_O` forever converge to `O = (0, 0, 0)`!** -/
theorem lorenz_chimney_stay_converges (S : ChimneySpec) {ρ t₀ : ℝ}
    (hρ1 : S.ρ₁ ≤ ρ) (hρ2 : ρ ≤ S.ρ₂)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z)
    (hin : ∀ t ≥ t₀, |chimXi (x t) (y t)| ≤ S.dξ ∧ |chimEta (x t) (y t)| ≤ S.dη ∧
                     S.zlo ≤ z t ∧ z t ≤ S.zhi) :
    Tendsto x atTop (nhds 0) ∧ Tendsto y atTop (nhds 0) ∧ Tendsto z atTop (nhds 0) := by
  let xs : ℝ → ℝ := fun s => x (s + t₀)
  let ys : ℝ → ℝ := fun s => y (s + t₀)
  let zs : ℝ → ℝ := fun s => z (s + t₀)
  have hsol_s : LorenzSol ρ xs ys zs := by
    refine ⟨?_, ?_, ?_⟩
    · intro s
      have h := (hsol.hx (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
    · intro s
      have h := (hsol.hy (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
    · intro s
      have h := (hsol.hz (s + t₀)).comp s ((hasDerivAt_id s).add_const t₀)
      rw [mul_one] at h; exact h
  obtain ⟨B, hB_pos, hB⟩ := lorenz_coord_bounded hsol_s
  let Q : ℝ → ℝ := fun s =>
    (chimXi (xs s) (ys s)) ^ 2 - (chimEta (xs s) (ys s)) ^ 2 - (1 / 1000 : ℝ) * (zs s) ^ 2
  let l11 := ((81 / 100 : ℝ) * 10 * (71 / 100 : ℝ) + (ρ - 171 / 100)) / (63 / 25 : ℝ)
  let l12 := (-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)
  let l21 := ((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)
  let l22 := (-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)
  let D : ℝ → ℝ := fun s =>
    let ξ := chimXi (xs s) (ys s)
    let η := chimEta (xs s) (ys s)
    2 * ξ * (l11 * ξ + l12 * η - (ξ + η) * zs s / (63 / 25 : ℝ)) -
    2 * η * (l21 * ξ + l22 * η + (ξ + η) * zs s / (63 / 25 : ℝ)) -
    (2 / 1000 : ℝ) * zs s * ((ξ + η) * ((171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η) - (8 / 3 : ℝ) * zs s)
  let g : ℝ → ℝ := fun s =>
    S.c₀ * ((chimXi (xs s) (ys s)) ^ 2 + (chimEta (xs s) (ys s)) ^ 2 + (zs s) ^ 2)
  have hQ_deriv : ∀ s ≥ 0, HasDerivAt Q (D s) s := by
    intro s _
    obtain ⟨hxi, heta⟩ := chim_derivs hsol_s s
    obtain ⟨hx_inv, hy_inv⟩ := chim_inv (xs s) (ys s)
    have hxy_eq : xs s * ys s =
        (chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) *
        ((171 / 100 : ℝ) * chimXi (xs s) (ys s) - (81 / 100 : ℝ) * chimEta (xs s) (ys s)) := by
      rw [hx_inv, hy_inv]
    have h1 := hxi.pow 2
    have h2 := heta.pow 2
    have h3 := ((hsol_s.hz s).pow 2).const_mul (1 / 1000 : ℝ)
    convert (h1.sub h2).sub h3 using 1
    dsimp only [D, l11, l12, l21, l22]
    rw [hxy_eq]; norm_num; ring
  have hD_ge : ∀ s ≥ 0, g s ≤ D s := by
    intro s hs
    have hst := hin (s + t₀) (by linarith)
    exact S.Q_pos_def ρ (chimXi (xs s) (ys s)) (chimEta (xs s) (ys s)) (zs s)
      hρ1 hρ2 hst.2.2.1 hst.2.2.2
  have hg_nn : ∀ s ≥ 0, 0 ≤ g s := by
    intro s _; dsimp only [g]; positivity [S.hc₀]
  have hQ_bdd : ∀ s ≥ 0, Q s ≤ S.dξ ^ 2 := by
    intro s hs
    have hst := hin (s + t₀) (by linarith)
    have h1 : (chimXi (xs s) (ys s)) ^ 2 ≤ S.dξ ^ 2 := by
      rw [← sq_abs]; exact sq_le_sq' (by linarith [abs_nonneg (chimXi (xs s) (ys s)), S.hdξ]) hst.1
    dsimp only [Q]
    nlinarith [sq_nonneg (chimEta (xs s) (ys s)), sq_nonneg (zs s)]
  -- Derivative bound for g(s) on [0, ∞) => Lipschitz continuity of g.
  let g' : ℝ → ℝ := fun s =>
    let ξ := chimXi (xs s) (ys s)
    let η := chimEta (xs s) (ys s)
    S.c₀ * (2 * ξ * (l11 * ξ + l12 * η - (ξ + η) * zs s / (63 / 25 : ℝ)) +
            2 * η * (l21 * ξ + l22 * η + (ξ + η) * zs s / (63 / 25 : ℝ)) +
            2 * zs s * (xs s * ys s - (8 / 3 : ℝ) * zs s))
  have hg_deriv : ∀ s ≥ 0, HasDerivAt g (g' s) s := by
    intro s _
    obtain ⟨hxi, heta⟩ := chim_derivs hsol_s s
    convert ((hxi.pow 2).add (heta.pow 2) |>.add ((hsol_s.hz s).pow 2)).const_mul S.c₀ using 1
    dsimp only [g', l11, l12, l21, l22]; ring
  let M_ch : ℝ := max (|S.zlo|) (|S.zhi|) + S.dξ + S.dη + B + 1
  let L : ℝ := S.c₀ * (2 * S.dξ * (|l11| * S.dξ + |l12| * S.dη + (S.dξ + S.dη) * M_ch) +
                       2 * S.dη * (|l21| * S.dξ + |l22| * S.dη + (S.dξ + S.dη) * M_ch) +
                       2 * M_ch * (B * B + (8 / 3 : ℝ) * B)) + 1
  have hL_pos : 0 < L := by
    have hM : 0 < M_ch := by dsimp only [M_ch]; positivity [S.hdξ, S.hdη]
    dsimp only [L]; positivity [S.hc₀, S.hdξ, S.hdη]
  have hg'_bdd : ∀ s ≥ 0, |g' s| ≤ L := by
    intro s hs
    have hst := hin (s + t₀) (by linarith)
    obtain ⟨hxb, hyb, hzb⟩ := hB s hs
    have hzm : |zs s| ≤ M_ch := by
      have hzabs : |zs s| ≤ max (|S.zlo|) (|S.zhi|) := by
        rw [abs_le]
        constructor
        · linarith [neg_le_abs S.zlo, le_max_left (|S.zlo|) (|S.zhi|), hst.2.2.1]
        · linarith [le_abs_self S.zhi, le_max_right (|S.zlo|) (|S.zhi|), hst.2.2.2]
      dsimp only [M_ch]; linarith [S.hdξ, S.hdη, hB_pos]
    have hxi_b : |chimXi (xs s) (ys s)| ≤ S.dξ := hst.1
    have heta_b : |chimEta (xs s) (ys s)| ≤ S.dη := hst.2.1
    have hsum_b : |(chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) * zs s / (63 / 25 : ℝ)| ≤
        (S.dξ + S.dη) * M_ch := by
      rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 63 / 25), abs_mul]
      have h1 : |chimXi (xs s) (ys s) + chimEta (xs s) (ys s)| ≤ S.dξ + S.dη :=
        le_trans (abs_add_le _ _) (by linarith)
      have h2 : |chimXi (xs s) (ys s) + chimEta (xs s) (ys s)| * |zs s| ≤ (S.dξ + S.dη) * M_ch :=
        mul_le_mul h1 hzm (abs_nonneg _) (by linarith [S.hdξ, S.hdη])
      have hM_nn : 0 ≤ (S.dξ + S.dη) * M_ch := by
        have : 0 ≤ M_ch := le_trans (abs_nonneg _) hzm
        exact mul_nonneg (by linarith [S.hdξ, S.hdη]) this
      linarith
    have ht1 : |2 * chimXi (xs s) (ys s) * (l11 * chimXi (xs s) (ys s) + l12 * chimEta (xs s) (ys s) -
          (chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) * zs s / (63 / 25 : ℝ))| ≤
        2 * S.dξ * (|l11| * S.dξ + |l12| * S.dη + (S.dξ + S.dη) * M_ch) := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have hinner : |l11 * chimXi (xs s) (ys s) + l12 * chimEta (xs s) (ys s) -
          (chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) * zs s / (63 / 25 : ℝ)| ≤
          |l11| * S.dξ + |l12| * S.dη + (S.dξ + S.dη) * M_ch := by
        have ha : |l11 * chimXi (xs s) (ys s)| ≤ |l11| * S.dξ := by
          rw [abs_mul]; exact mul_le_mul_of_nonneg_left hxi_b (abs_nonneg _)
        have hb : |l12 * chimEta (xs s) (ys s)| ≤ |l12| * S.dη := by
          rw [abs_mul]; exact mul_le_mul_of_nonneg_left heta_b (abs_nonneg _)
        exact le_trans (abs_sub _ _) (by linarith [abs_add_le (l11 * chimXi (xs s) (ys s)) (l12 * chimEta (xs s) (ys s))])
      exact mul_le_mul (by linarith) hinner (abs_nonneg _) (by linarith [S.hdξ])
    have ht2 : |2 * chimEta (xs s) (ys s) * (l21 * chimXi (xs s) (ys s) + l22 * chimEta (xs s) (ys s) +
          (chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) * zs s / (63 / 25 : ℝ))| ≤
        2 * S.dη * (|l21| * S.dξ + |l22| * S.dη + (S.dξ + S.dη) * M_ch) := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have hinner : |l21 * chimXi (xs s) (ys s) + l22 * chimEta (xs s) (ys s) +
          (chimXi (xs s) (ys s) + chimEta (xs s) (ys s)) * zs s / (63 / 25 : ℝ)| ≤
          |l21| * S.dξ + |l22| * S.dη + (S.dξ + S.dη) * M_ch := by
        have ha : |l21 * chimXi (xs s) (ys s)| ≤ |l21| * S.dξ := by
          rw [abs_mul]; exact mul_le_mul_of_nonneg_left hxi_b (abs_nonneg _)
        have hb : |l22 * chimEta (xs s) (ys s)| ≤ |l22| * S.dη := by
          rw [abs_mul]; exact mul_le_mul_of_nonneg_left heta_b (abs_nonneg _)
        exact le_trans (abs_add_le _ _) (by linarith [abs_add_le (l21 * chimXi (xs s) (ys s)) (l22 * chimEta (xs s) (ys s))])
      exact mul_le_mul (by linarith) hinner (abs_nonneg _) (by linarith [S.hdη])
    have ht3 : |2 * zs s * (xs s * ys s - (8 / 3 : ℝ) * zs s)| ≤ 2 * M_ch * (B * B + (8 / 3 : ℝ) * B) := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have hdz : |xs s * ys s - (8 / 3 : ℝ) * zs s| ≤ B * B + (8 / 3 : ℝ) * B := by
        have h1 : |xs s * ys s| ≤ B * B := by rw [abs_mul]; exact mul_le_mul hxb hyb (abs_nonneg _) hB_pos.le
        have h2 : |(8 / 3 : ℝ) * zs s| ≤ (8 / 3 : ℝ) * B := by rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8 / 3)]; linarith
        exact le_trans (abs_sub _ _) (by linarith)
      exact mul_le_mul (by linarith) hdz (abs_nonneg _) (by linarith [le_trans (abs_nonneg _) hzm])
    dsimp only [g', L]
    rw [abs_mul, abs_of_pos S.hc₀]
    have hsum3 := le_trans (abs_add_le _ _) (add_le_add (le_trans (abs_add_le _ _) (add_le_add ht1 ht2)) ht3)
    have hmul := mul_le_mul_of_nonneg_left hsum3 S.hc₀.le
    linarith
  have hg_lip := lipschitz_on_Ici_of_deriv_bound hL_pos.le hg_deriv hg'_bdd
  have hg_to_0 : Tendsto g atTop (nhds 0) :=
    barbalat_mvt hL_pos hQ_deriv hD_ge hg_nn hQ_bdd hg_lip
  -- Extract ξ → 0, η → 0, z → 0, hence x = ξ + η → 0, y = 1.71 ξ - 0.81 η → 0, z → 0.
  have hcoord0 : ∀ (f : ℝ → ℝ), (∀ s, S.c₀ * (f s) ^ 2 ≤ g s) → Tendsto f atTop (nhds 0) := by
    intro f hfb
    rw [Metric.tendsto_atTop] at hg_to_0 ⊢
    intro ε hε
    obtain ⟨N, hN⟩ := hg_to_0 (S.c₀ * ε ^ 2) (by positivity [S.hc₀])
    refine ⟨max N 0, fun s hs => ?_⟩
    have hs0 : 0 ≤ s := le_trans (le_max_right _ _) hs
    have hgs := hN s (le_trans (le_max_left _ _) hs)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (hg_nn s hs0)] at hgs
    have hsq : S.c₀ * (f s) ^ 2 < S.c₀ * ε ^ 2 := lt_of_le_of_lt (hfb s) hgs
    have hsq2 : (f s) ^ 2 < ε ^ 2 := (mul_lt_mul_iff_right₀ S.hc₀).mp hsq
    rw [Real.dist_eq, sub_zero]
    have habs : |f s| ^ 2 < ε ^ 2 := by simpa [sq_abs] using hsq2
    nlinarith [abs_nonneg (f s)]
  have hxi0 : Tendsto (fun s => chimXi (xs s) (ys s)) atTop (nhds 0) :=
    hcoord0 _ (fun s => by dsimp only [g]; nlinarith [S.hc₀, sq_nonneg (chimEta (xs s) (ys s)), sq_nonneg (zs s)])
  have heta0 : Tendsto (fun s => chimEta (xs s) (ys s)) atTop (nhds 0) :=
    hcoord0 _ (fun s => by dsimp only [g]; nlinarith [S.hc₀, sq_nonneg (chimXi (xs s) (ys s)), sq_nonneg (zs s)])
  have hzs0 : Tendsto zs atTop (nhds 0) :=
    hcoord0 _ (fun s => by dsimp only [g]; nlinarith [S.hc₀, sq_nonneg (chimXi (xs s) (ys s)), sq_nonneg (chimEta (xs s) (ys s))])
  have hxs0 : Tendsto xs atTop (nhds 0) := by
    have h := hxi0.add heta0
    simp only [add_zero] at h
    refine h.congr (fun s => (chim_inv (xs s) (ys s)).1)
  have hys0 : Tendsto ys atTop (nhds 0) := by
    have h := (hxi0.const_mul (171 / 100 : ℝ)).sub (heta0.const_mul (81 / 100 : ℝ))
    simp only [mul_zero, sub_zero] at h
    refine h.congr (fun s => (chim_inv (xs s) (ys s)).2)
  have hshift : Tendsto (fun t : ℝ => t - t₀) atTop atTop :=
    tendsto_atTop_add_const_right _ (-t₀) tendsto_id
  refine ⟨?_, ?_, ?_⟩
  · simpa [Function.comp_def, xs, sub_add_cancel] using hxs0.comp hshift
  · simpa [Function.comp_def, ys, sub_add_cancel] using hys0.comp hshift
  · simpa [Function.comp_def, zs, sub_add_cancel] using hzs0.comp hshift

/-- **Exact First-Exit Theorem for the Tall Chimney:**
    At the first exit time `t₁ > t₀` from the open interior `int(U_O)` (meaning the trajectory
    stays in `int(U_O)` on `[t₀, t₁)` and hits `∂U_O` at `t₁`), the exit point MUST lie on one of
    the two unstable faces `|ξ(t₁)| = dξ` (it cannot exit through `|η| = dη`, `z = zhi`, or `z = zlo`). -/
theorem lorenz_chimney_exit_through_xi (S : ChimneySpec) {ρ t₀ t₁ : ℝ}
    (hρ1 : S.ρ₁ ≤ ρ) (hρ2 : ρ ≤ S.ρ₂) (ht : t₀ < t₁)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z)
    (hint : ∀ t, t₀ ≤ t → t < t₁ →
      |chimXi (x t) (y t)| < S.dξ ∧ |chimEta (x t) (y t)| < S.dη ∧
      S.zlo < z t ∧ z t < S.zhi)
    (hbd : |chimXi (x t₁) (y t₁)| = S.dξ ∨ |chimEta (x t₁) (y t₁)| = S.dη ∨
           z t₁ = S.zlo ∨ z t₁ = S.zhi) :
    |chimXi (x t₁) (y t₁)| = S.dξ ∧
    |chimEta (x t₁) (y t₁)| ≤ S.dη ∧ S.zlo ≤ z t₁ ∧ z t₁ ≤ S.zhi := by
  -- Continuity of ξ, η, z gives closed box membership at t₁.
  have hxi_c : Continuous (fun s => chimXi (x s) (y s)) :=
    continuous_iff_continuousAt.mpr (fun s => (chim_derivs hsol s).1.continuousAt)
  have heta_c : Continuous (fun s => chimEta (x s) (y s)) :=
    continuous_iff_continuousAt.mpr (fun s => (chim_derivs hsol s).2.continuousAt)
  have hz_c : Continuous z :=
    continuous_iff_continuousAt.mpr (fun s => (hsol.hz s).continuousAt)
  have hleft_nhds : ∀ f : ℝ → ℝ, Continuous f → ∀ c, (∀ t, t₀ ≤ t → t < t₁ → f t < c) → f t₁ ≤ c := by
    intro f hf c hlt
    by_contra hgt; push Not at hgt
    have hopen := hf.continuousAt.preimage_mem_nhds (Ioi_mem_nhds hgt)
    rw [Metric.mem_nhds_iff] at hopen
    obtain ⟨δ, hδ, hball⟩ := hopen
    let s := max t₀ (t₁ - δ / 2)
    have hs_ge : t₀ ≤ s := le_max_left _ _
    have hs_lt : s < t₁ := max_lt ht (by linarith)
    have hdist : dist s t₁ < δ := by
      rw [Real.dist_eq, abs_of_neg (sub_neg.mpr hs_lt)]
      linarith [le_max_right t₀ (t₁ - δ / 2)]
    have hfs : c < f s := hball hdist
    linarith [hlt s hs_ge hs_lt]
  have hxi_le : |chimXi (x t₁) (y t₁)| ≤ S.dξ :=
    hleft_nhds (fun s => |chimXi (x s) (y s)|) hxi_c.abs S.dξ (fun t h1 h2 => (hint t h1 h2).1)
  have heta_le : |chimEta (x t₁) (y t₁)| ≤ S.dη :=
    hleft_nhds (fun s => |chimEta (x s) (y s)|) heta_c.abs S.dη (fun t h1 h2 => (hint t h1 h2).2.1)
  have hz_hi_le : z t₁ ≤ S.zhi :=
    hleft_nhds z hz_c S.zhi (fun t h1 h2 => (hint t h1 h2).2.2.2)
  have hz_lo_ge : S.zlo ≤ z t₁ := by
    have := hleft_nhds (fun s => -z s) hz_c.neg (-S.zlo) (fun t h1 h2 => by linarith [(hint t h1 h2).2.2.1])
    linarith
  -- Helper: if f(t) < f(t₁) on [t₀, t₁), then f'(t₁) ≥ 0.
  have hderiv_nn_of_max : ∀ f : ℝ → ℝ, ∀ df, HasDerivAt f df t₁ →
      (∀ t, t₀ ≤ t → t < t₁ → f t < f t₁) → 0 ≤ df := by
    intro f df hdf hlt
    by_contra hneg; push Not at hneg
    have hslope := hdf.tendsto_slope_zero_left
    have hev := hslope.eventually (Iio_mem_nhds hneg)
    rw [eventually_nhdsWithin_iff, Metric.eventually_nhds_iff] at hev
    obtain ⟨δ, hδ, hball⟩ := hev
    let h := -min ((t₁ - t₀) / 2) (δ / 2)
    have hh_neg : h < 0 := by dsimp only [h]; linarith [lt_min (show 0 < (t₁ - t₀) / 2 by linarith) (show 0 < δ / 2 by linarith)]
    have hh_mem : h ∈ Set.Iio (0 : ℝ) := hh_neg
    have hh_dist : dist h 0 < δ := by
      rw [Real.dist_eq, sub_zero, abs_of_neg hh_neg]
      dsimp only [h]; linarith [min_le_right ((t₁ - t₀) / 2) (δ / 2)]
    have hq_neg : h⁻¹ * (f (t₁ + h) - f t₁) < 0 := by
      simpa [smul_eq_mul] using hball hh_dist hh_mem
    have ht_ge : t₀ ≤ t₁ + h := by dsimp only [h]; linarith [min_le_left ((t₁ - t₀) / 2) (δ / 2)]
    have ht_lt : t₁ + h < t₁ := by linarith
    have hdiff_neg : f (t₁ + h) - f t₁ < 0 := sub_neg.mpr (hlt (t₁ + h) ht_ge ht_lt)
    have hprod_pos : 0 < h⁻¹ * (f (t₁ + h) - f t₁) := mul_pos_of_neg_of_neg (inv_lt_zero.mpr hh_neg) hdiff_neg
    linarith
  -- Rule out the 3 non-exit faces.
  have hnot_eta : |chimEta (x t₁) (y t₁)| ≠ S.dη := by
    intro heq
    have hder := (chim_derivs hsol t₁).2
    rcases abs_eq S.hdη.le |>.mp heq with hpos | hneg
    · have hnn := hderiv_nn_of_max (fun s => chimEta (x s) (y s)) _ hder (fun t h1 h2 => by
        have := (abs_lt.mp (hint t h1 h2).2.1).2; linarith)
      rw [hpos] at hnn
      have hlt := S.eta_inward ρ (chimXi (x t₁) (y t₁)) (z t₁) hρ1 hρ2 hxi_le hz_lo_ge hz_hi_le
      linarith
    · have hnn := hderiv_nn_of_max (fun s => -chimEta (x s) (y s)) _ hder.neg (fun t h1 h2 => by
        have := (abs_lt.mp (hint t h1 h2).2.1).1; linarith)
      rw [hneg] at hnn
      have hlt := S.eta_inward ρ (-chimXi (x t₁) (y t₁)) (z t₁) hρ1 hρ2 (by simpa [abs_neg] using hxi_le) hz_lo_ge hz_hi_le
      linarith
  have hnot_zhi : z t₁ ≠ S.zhi := by
    intro heq
    have hnn := hderiv_nn_of_max z _ (hsol.hz t₁) (fun t h1 h2 => by linarith [(hint t h1 h2).2.2.2])
    rw [heq] at hnn
    obtain ⟨hx, hy⟩ := chim_inv (x t₁) (y t₁)
    have hxy_eq : x t₁ * y t₁ =
        (chimXi (x t₁) (y t₁) + chimEta (x t₁) (y t₁)) *
        ((171 / 100 : ℝ) * chimXi (x t₁) (y t₁) - (81 / 100 : ℝ) * chimEta (x t₁) (y t₁)) := by
      rw [hx, hy]
    rw [hxy_eq] at hnn
    have hlt := S.z_top_inward (chimXi (x t₁) (y t₁)) (chimEta (x t₁) (y t₁)) hxi_le heta_le
    linarith
  have hnot_zlo : z t₁ ≠ S.zlo := by
    intro heq
    have hnn := hderiv_nn_of_max (fun s => -z s) _ (hsol.hz t₁).neg (fun t h1 h2 => by linarith [(hint t h1 h2).2.2.1])
    rw [heq] at hnn
    have hxy := chim_xy_lower_bound (x t₁) (y t₁)
    have heta2 : (chimEta (x t₁) (y t₁)) ^ 2 ≤ S.dη ^ 2 := by
      rw [← sq_abs]; exact sq_le_sq' (by linarith [abs_nonneg (chimEta (x t₁) (y t₁)), S.hdη]) heta_le
    have hbot := S.z_bot_inward
    nlinarith
  rcases hbd with h1 | h2 | h3 | h4
  · exact ⟨h1, heta_le, hz_lo_ge, hz_hi_le⟩
  · exact absurd h2 hnot_eta
  · exact absurd h3 hnot_zlo
  · exact absurd h4 hnot_zhi

/-! ## Section 6: Pure-Kernel Verification of All Three Hybrid Chimney Bands -/

/-- Helper proving `Q_pos_def` with uniform lower bound `c₀ = 1/1000` for ALL `ρ ∈ [13.52, 13.922]`
    and ALL `z ∈ [-2/1000, 10]`. -/
lemma chimney_Q_pos_def_all {ρ ξ η z : ℝ}
    (hρ1 : (1352 / 100 : ℝ) ≤ ρ) (hρ2 : ρ ≤ (13922 / 1000 : ℝ))
    (hz1 : (-2 / 1000 : ℝ) ≤ z) (hz2 : z ≤ 10) :
    let l11 := ((81 / 100 : ℝ) * 10 * (71 / 100 : ℝ) + (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l12 := (-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)
    let l21 := ((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)
    let l22 := (-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)
    2 * ξ * (l11 * ξ + l12 * η - (ξ + η) * z / (63 / 25 : ℝ)) -
    2 * η * (l21 * ξ + l22 * η + (ξ + η) * z / (63 / 25 : ℝ)) -
    (2 / 1000 : ℝ) * z * ((ξ + η) * ((171 / 100 : ℝ) * ξ - (81 / 100 : ℝ) * η) - (8 / 3 : ℝ) * z)
    ≥ (1 / 1000 : ℝ) * (ξ ^ 2 + η ^ 2 + z ^ 2) := by
  -- Express LHS - RHS as A*ξ^2 + C*ξ*η + B*η^2 + (13/3000)*z^2, and bound A ≥ 5.5, B ≥ 27.0, |C| ≤ 16.5
  -- so A*ξ^2 + C*ξ*η + B*η^2 ≥ 5.5*ξ^2 - 16.5*|ξ||η| + 27.0*η^2 = 5.5*(|ξ| - 1.5*|η|)^2 + 14.625*η^2 ≥ 0!
  dsimp only
  have hA : (11 / 2 : ℝ) ≤ 2 * (((81 / 100 : ℝ) * 10 * (71 / 100 : ℝ) + (ρ - 171 / 100)) / (63 / 25 : ℝ)) -
      2 * z / (63 / 25 : ℝ) - (2 / 1000 : ℝ) * (171 / 100 : ℝ) * z - (1 / 1000 : ℝ) := by linarith
  have hB : (27 : ℝ) ≤ -2 * ((-(171 / 100 : ℝ) * 10 * (181 / 100 : ℝ) - (ρ + 81 / 100)) / (63 / 25 : ℝ)) -
      2 * z / (63 / 25 : ℝ) + (2 / 1000 : ℝ) * (81 / 100 : ℝ) * z - (1 / 1000 : ℝ) := by linarith
  have hC1 : -(33 / 2 : ℝ) ≤ 2 * ((-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)) -
      2 * (((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)) -
      4 * z / (63 / 25 : ℝ) - (2 / 1000 : ℝ) * (90 / 100 : ℝ) * z := by linarith
  have hC2 : 2 * ((-(81 / 100 : ℝ) * 10 * (181 / 100 : ℝ) + (ρ + 81 / 100)) / (63 / 25 : ℝ)) -
      2 * (((171 / 100 : ℝ) * 10 * (71 / 100 : ℝ) - (ρ - 171 / 100)) / (63 / 25 : ℝ)) -
      4 * z / (63 / 25 : ℝ) - (2 / 1000 : ℝ) * (90 / 100 : ℝ) * z ≤ (33 / 2 : ℝ) := by linarith
  have hsq1 : 0 ≤ (11 / 2 : ℝ) * (ξ - (3 / 2 : ℝ) * η) ^ 2 + (117 / 8 : ℝ) * η ^ 2 := by positivity
  have hsq2 : 0 ≤ (11 / 2 : ℝ) * (ξ + (3 / 2 : ℝ) * η) ^ 2 + (117 / 8 : ℝ) * η ^ 2 := by positivity
  have hxi_sq : 0 ≤ ξ ^ 2 := sq_nonneg ξ
  have heta_sq : 0 ≤ η ^ 2 := sq_nonneg η
  have hz_sq : 0 ≤ z ^ 2 := sq_nonneg z
  rcases le_or_gt 0 (ξ * η) with hpos | hneg
  · nlinarith
  · nlinarith

/-- **Band 1 Chimney Certificate (`ρ ∈ [13.52, 13.90]`):**
    `d_ξ = 18/100`, `d_η = 6/100`, `z_lo = -2/1000`, `z_hi = 10`. -/
noncomputable def chimneyBand1 : ChimneySpec where
  ρ₁ := 1352 / 100
  ρ₂ := 1390 / 100
  dξ := 18 / 100
  dη := 6 / 100
  zlo := -2 / 1000
  zhi := 10
  c₀ := 1 / 1000
  hdξ := by norm_num
  hdη := by norm_num
  hz := by norm_num
  hc₀ := by norm_num
  eta_inward := by
    intro ρ ξ z hρ1 hρ2 hξ hz1 hz2
    have hξ1 : -(18 / 100 : ℝ) ≤ ξ := (abs_le.mp hξ).1
    have hξ2 : ξ ≤ (18 / 100 : ℝ) := (abs_le.mp hξ).2
    nlinarith
  z_top_inward := by
    intro ξ η hξ hη
    have hξ1 := (abs_le.mp hξ).1; have hξ2 := (abs_le.mp hξ).2
    have hη1 := (abs_le.mp hη).1; have hη2 := (abs_le.mp hη).2
    nlinarith
  z_bot_inward := by norm_num
  Q_pos_def := fun ρ ξ η z hρ1 hρ2 hz1 hz2 =>
    chimney_Q_pos_def_all hρ1 (by linarith) hz1 hz2

/-- **Band 2 Chimney Certificate (`ρ ∈ [13.90, 13.92]`):**
    `d_ξ = 12/100`, `d_η = 45/1000`, `z_lo = -1/1000`, `z_hi = 10`. -/
noncomputable def chimneyBand2 : ChimneySpec where
  ρ₁ := 1390 / 100
  ρ₂ := 1392 / 100
  dξ := 12 / 100
  dη := 45 / 1000
  zlo := -1 / 1000
  zhi := 10
  c₀ := 1 / 1000
  hdξ := by norm_num
  hdη := by norm_num
  hz := by norm_num
  hc₀ := by norm_num
  eta_inward := by
    intro ρ ξ z hρ1 hρ2 hξ hz1 hz2
    have hξ1 : -(12 / 100 : ℝ) ≤ ξ := (abs_le.mp hξ).1
    have hξ2 : ξ ≤ (12 / 100 : ℝ) := (abs_le.mp hξ).2
    nlinarith
  z_top_inward := by
    intro ξ η hξ hη
    have hξ1 := (abs_le.mp hξ).1; have hξ2 := (abs_le.mp hξ).2
    have hη1 := (abs_le.mp hη).1; have hη2 := (abs_le.mp hη).2
    nlinarith
  z_bot_inward := by norm_num
  Q_pos_def := fun ρ ξ η z hρ1 hρ2 hz1 hz2 =>
    chimney_Q_pos_def_all (by linarith) (by linarith) (by linarith) hz2

/-- **Band 3 Chimney Certificate (`ρ ∈ [13.92, 13.922]`):**
    `d_ξ = 8/100`, `d_η = 3/100`, `z_lo = -5/10000`, `z_hi = 10`. -/
noncomputable def chimneyBand3 : ChimneySpec where
  ρ₁ := 1392 / 100
  ρ₂ := 13922 / 1000
  dξ := 8 / 100
  dη := 3 / 100
  zlo := -5 / 10000
  zhi := 10
  c₀ := 1 / 1000
  hdξ := by norm_num
  hdη := by norm_num
  hz := by norm_num
  hc₀ := by norm_num
  eta_inward := by
    intro ρ ξ z hρ1 hρ2 hξ hz1 hz2
    have hξ1 : -(8 / 100 : ℝ) ≤ ξ := (abs_le.mp hξ).1
    have hξ2 : ξ ≤ (8 / 100 : ℝ) := (abs_le.mp hξ).2
    nlinarith
  z_top_inward := by
    intro ξ η hξ hη
    have hξ1 := (abs_le.mp hξ).1; have hξ2 := (abs_le.mp hξ).2
    have hη1 := (abs_le.mp hη).1; have hη2 := (abs_le.mp hη).2
    nlinarith
  z_bot_inward := by norm_num
  Q_pos_def := fun ρ ξ η z hρ1 hρ2 hz1 hz2 =>
    chimney_Q_pos_def_all (by linarith) hρ2 (by linarith) hz2

end QEDCore.DynamicalSystems.LorenzHybridReduction
