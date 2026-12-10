import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Exact Analytical Foundation for Global Stability (Gradient-Like Behavior) of the Lorenz-63 System

Proves the complete analytical chain for the classical Lorenz-63 system (`σ = 10`, `β = 8/3`):
  `x' = 10 (y - x)`, `y' = x (ρ - z) - y`, `z' = x y - (8/3) z`

1. `lorenz_global_absorbing_ellipsoid`: Levinson dissipativity — every global solution stays inside
   an explicit forward-invariant ellipsoid `x^2 + y^2 + (z - ρ - 10)^2 ≤ max(E(0), 16/15 (ρ + 10)^2)`.
2. `barbalat_mvt` & `barbalat_deriv_mvt`: integral-free Mean-Value-Theorem proofs of Barbalat's
   lemma and its derivative form.
3. `lorenz_global_stability_lt_one`: global exponential convergence to `(0, 0, 0)` for `0 ≤ ρ < 1`.
4. `lorenz_gradient_like_from_aux`: whenever a `C¹` auxiliary function `V : ℝ³ → ℝ` satisfies
   `f_ρ(x) · ∇V(x) ≥ c₀ (y - x)^2` (`c₀ > 0`) on `ℝ³` for `ρ ≥ 1`, every global solution converges
   to one of the equilibria `(0, 0, 0)` or `(±√((8/3)(ρ - 1)), ±√((8/3)(ρ - 1)), ρ - 1)`.
5. `lorenz_no_periodic_orbits`: immediate corollary ruling out all non-constant periodic orbits.
-/

namespace QEDCore.DynamicalSystems.LorenzGradientLike

open Filter Topology

/-- A global differentiable trajectory `(x, y, z)` solving the classical Lorenz-63 ODE
    (`σ = 10`, `β = 8/3`) at Rayleigh parameter `ρ`. -/
structure LorenzSol (ρ : ℝ) (x y z : ℝ → ℝ) : Prop where
  hx : ∀ t, HasDerivAt x (10 * (y t - x t)) t
  hy : ∀ t, HasDerivAt y (x t * (ρ - z t) - y t) t
  hz : ∀ t, HasDerivAt z (x t * y t - (8 / 3 : ℝ) * z t) t

/-- The set of equilibrium points of the Lorenz-63 system at parameter `ρ`. -/
def IsLorenzEquilibrium (ρ a b c : ℝ) : Prop :=
  10 * (b - a) = 0 ∧ a * (ρ - c) - b = 0 ∧ a * b - (8 / 3 : ℝ) * c = 0

/-! ## Section 1: Global Absorbing Ellipsoid (Levinson Dissipativity) -/

/-- Exact shifted ellipsoid energy `E_ρ(t) = x(t)^2 + y(t)^2 + (z(t) - ρ - 10)^2` obeys
    `E_ρ(t) ≤ max(E_ρ(0), (16/15)(ρ + 10)^2)` for all `t ≥ 0`. -/
theorem lorenz_global_absorbing_ellipsoid {ρ : ℝ} {x y z : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z) :
    ∀ t ≥ 0,
      (x t) ^ 2 + (y t) ^ 2 + (z t - ρ - 10) ^ 2 ≤
        max ((x 0) ^ 2 + (y 0) ^ 2 + (z 0 - ρ - 10) ^ 2) ((16 / 15 : ℝ) * (ρ + 10) ^ 2) := by
  let R2 : ℝ := (16 / 15 : ℝ) * (ρ + 10) ^ 2
  let E : ℝ → ℝ := fun t => (x t) ^ 2 + (y t) ^ 2 + (z t - ρ - 10) ^ 2
  let g : ℝ → ℝ := fun t => (E t - R2) * Real.exp (2 * t)
  have hg_deriv : ∀ t, HasDerivAt g
      (((2 * x t * (10 * (y t - x t)) + 2 * y t * (x t * (ρ - z t) - y t) +
         2 * (z t - ρ - 10) * (x t * y t - (8 / 3 : ℝ) * z t)) +
        2 * (E t - R2)) * Real.exp (2 * t)) t := by
    intro t
    have hx2 : HasDerivAt (fun s => (x s) ^ 2) (2 * x t * (10 * (y t - x t))) t := by
      convert (hsol.hx t).pow 2 using 1; norm_num
    have hy2 : HasDerivAt (fun s => (y s) ^ 2) (2 * y t * (x t * (ρ - z t) - y t)) t := by
      convert (hsol.hy t).pow 2 using 1; norm_num
    have hzs : HasDerivAt (fun s => z s - ρ - 10) (x t * y t - (8 / 3 : ℝ) * z t) t := by
      simpa using ((hsol.hz t).sub_const ρ).sub_const 10
    have hz2 : HasDerivAt (fun s => (z s - ρ - 10) ^ 2)
        (2 * (z t - ρ - 10) * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
      convert hzs.pow 2 using 1; norm_num
    have hE : HasDerivAt (fun s => E s - R2)
        (2 * x t * (10 * (y t - x t)) + 2 * y t * (x t * (ρ - z t) - y t) +
         2 * (z t - ρ - 10) * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
      simpa [E] using ((hx2.add hy2).add hz2).sub_const R2
    have hexp : HasDerivAt (fun s => Real.exp (2 * s)) (2 * Real.exp (2 * t)) t := by
      have hlin : HasDerivAt (fun s => 2 * s) 2 t := by simpa using (hasDerivAt_id t).const_mul 2
      simpa [mul_comm] using hlin.exp
    convert hE.mul hexp using 1
    ring
  have hg_nonpos : ∀ t, deriv g t ≤ 0 := by
    intro t
    rw [(hg_deriv t).deriv]
    have hexp_pos : 0 < Real.exp (2 * t) := Real.exp_pos _
    apply mul_nonpos_of_nonpos_of_nonneg _ hexp_pos.le
    dsimp only [E, R2]
    have hsq : 0 ≤ (10 / 3 : ℝ) * (z t - (1 / 5 : ℝ) * (ρ + 10)) ^ 2 + 18 * (x t) ^ 2 := by
      positivity
    linarith
  have hg_anti : Antitone g := antitone_of_deriv_nonpos (fun t => (hg_deriv t).differentiableAt) hg_nonpos
  intro t ht
  have hle : g t ≤ g 0 := hg_anti ht
  dsimp only [g] at hle
  simp only [mul_zero, Real.exp_zero, mul_one] at hle
  have hexp_ge : 1 ≤ Real.exp (2 * t) := Real.one_le_exp (by linarith)
  have hcase : E t - R2 ≤ max (E 0 - R2) 0 := by
    by_cases hsign : E t - R2 ≤ 0
    · exact le_trans hsign (le_max_right _ _)
    · push_neg at hsign
      have h1 : E t - R2 ≤ (E t - R2) * Real.exp (2 * t) := by
        nlinarith
      exact le_trans (le_trans h1 hle) (le_max_left _ _)
  have hmax : R2 + max (E 0 - R2) 0 = max (E 0) R2 := by
    rcases le_total (E 0) R2 with h | h
    · rw [max_eq_right (by linarith), max_eq_right h]; ring
    · rw [max_eq_left (by linarith), max_eq_left h]; ring
  linarith

/-- Uniform coordinate bound `|x t|, |y t|, |z t| ≤ B` on `[0, ∞)` from the absorbing ellipsoid. -/
theorem lorenz_coord_bounded {ρ : ℝ} {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z) :
    ∃ B : ℝ, 0 < B ∧ ∀ t ≥ 0, |x t| ≤ B ∧ |y t| ≤ B ∧ |z t| ≤ B := by
  let M : ℝ := max ((x 0) ^ 2 + (y 0) ^ 2 + (z 0 - ρ - 10) ^ 2) ((16 / 15 : ℝ) * (ρ + 10) ^ 2)
  have hM : 0 ≤ M := le_trans (by positivity) (le_max_right _ _)
  let B : ℝ := Real.sqrt M + |ρ + 10| + 1
  refine ⟨B, by positivity, ?_⟩
  intro t ht
  have hE := lorenz_global_absorbing_ellipsoid hsol t ht
  have hx2 : (x t) ^ 2 ≤ M := by nlinarith [sq_nonneg (y t), sq_nonneg (z t - ρ - 10)]
  have hy2 : (y t) ^ 2 ≤ M := by nlinarith [sq_nonneg (x t), sq_nonneg (z t - ρ - 10)]
  have hz2 : (z t - ρ - 10) ^ 2 ≤ M := by nlinarith [sq_nonneg (x t), sq_nonneg (y t)]
  have hsqM : ∀ u : ℝ, u ^ 2 ≤ M → |u| ≤ Real.sqrt M := by
    intro u hu
    rw [← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt hu
  have hx : |x t| ≤ Real.sqrt M := hsqM _ hx2
  have hy : |y t| ≤ Real.sqrt M := hsqM _ hy2
  have hzs : |z t - (ρ + 10)| ≤ Real.sqrt M := by
    have : z t - (ρ + 10) = z t - ρ - 10 := by ring
    rw [this]; exact hsqM _ hz2
  have hz : |z t| ≤ Real.sqrt M + |ρ + 10| := by
    have htri : |z t| = |(z t - (ρ + 10)) + (ρ + 10)| := by ring_nf
    rw [htri]
    exact le_trans (abs_add_le _ _) (by linarith)
  refine ⟨?_, ?_, ?_⟩ <;> dsimp only [B] <;> linarith [abs_nonneg (ρ + 10)]

/-! ## Section 2: Elementary Integral-Free Barbalat Lemmas & IVT Root Convergence -/

/-- Bounded derivative on `[0, ∞)` implies global Lipschitz continuity on `[0, ∞)`. -/
theorem lipschitz_on_Ici_of_deriv_bound {f f' : ℝ → ℝ} {L : ℝ}
    (hL : 0 ≤ L)
    (hd : ∀ t ≥ 0, HasDerivAt f (f' t) t)
    (hb : ∀ t ≥ 0, |f' t| ≤ L) :
    ∀ t ≥ 0, ∀ s ≥ 0, |f t - f s| ≤ L * |t - s| := by
  intro t ht s hs
  rcases lt_trichotomy s t with hst | rfl | hts
  · have hcont : ContinuousOn f (Set.Icc s t) := fun u hu =>
      (hd u (le_trans hs hu.1)).continuousAt.continuousWithinAt
    have hdiff : DifferentiableOn ℝ f (Set.Ioo s t) := fun u hu =>
      (hd u (le_trans hs hu.1.le)).differentiableAt.differentiableWithinAt
    obtain ⟨c, hc, hslope⟩ := exists_deriv_eq_slope f hst hcont hdiff
    have hc0 : 0 ≤ c := le_trans hs hc.1.le
    have hdc : deriv f c = f' c := (hd c hc0).deriv
    rw [hdc] at hslope
    have hdiff_eq : f t - f s = f' c * (t - s) := by
      have hne : t - s ≠ 0 := sub_ne_zero.mpr hst.ne'
      field_simp [hne] at hslope
      linarith
    rw [hdiff_eq, abs_mul, abs_of_pos (sub_pos.mpr hst)]
    have hfc := hb c hc0
    nlinarith
  · simp
  · have hcont : ContinuousOn f (Set.Icc t s) := fun u hu =>
      (hd u (le_trans ht hu.1)).continuousAt.continuousWithinAt
    have hdiff : DifferentiableOn ℝ f (Set.Ioo t s) := fun u hu =>
      (hd u (le_trans ht hu.1.le)).differentiableAt.differentiableWithinAt
    obtain ⟨c, hc, hslope⟩ := exists_deriv_eq_slope f hts hcont hdiff
    have hc0 : 0 ≤ c := le_trans ht hc.1.le
    have hdc : deriv f c = f' c := (hd c hc0).deriv
    rw [hdc] at hslope
    have hdiff_eq : f s - f t = f' c * (s - t) := by
      have hne : s - t ≠ 0 := sub_ne_zero.mpr hts.ne'
      field_simp [hne] at hslope
      linarith
    rw [abs_sub_comm (f t) (f s), hdiff_eq, abs_mul, abs_sub_comm t s, abs_of_pos (sub_pos.mpr hts)]
    have hfc := hb c hc0
    nlinarith

/-- Integral-free Barbalat Lemma (pure Mean Value Theorem): if `V` is bounded above on `[0, ∞)`,
    `V'(t) ≥ g(t) ≥ 0`, and `g` is Lipschitz on `[0, ∞)`, then `g(t) → 0` as `t → ∞`. -/
theorem barbalat_mvt {V D g : ℝ → ℝ} {M L : ℝ}
    (hL : 0 < L)
    (hV_deriv : ∀ t ≥ 0, HasDerivAt V (D t) t)
    (hD_ge : ∀ t ≥ 0, g t ≤ D t)
    (hg_nonneg : ∀ t ≥ 0, 0 ≤ g t)
    (hV_bdd : ∀ t ≥ 0, V t ≤ M)
    (hg_lip : ∀ t ≥ 0, ∀ s ≥ 0, |g t - g s| ≤ L * |t - s|) :
    Tendsto g atTop (nhds 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  by_contra hnot
  push_neg at hnot
  -- Whenever g t ≥ ε, on [t, t + δ] we have g s ≥ ε / 2, so V(t + δ) - V(t) ≥ ε * δ / 2.
  let δ : ℝ := ε / (2 * L)
  have hδ : 0 < δ := by positivity
  have hV_mono : MonotoneOn V (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · exact fun t ht => (hV_deriv t ht).continuousAt.continuousWithinAt
    · exact fun t ht => (hV_deriv t (interior_subset ht)).differentiableAt.differentiableWithinAt
    · intro t ht
      have ht0 : 0 ≤ t := interior_subset ht
      rw [(hV_deriv t ht0).deriv]
      exact le_trans (hg_nonneg t ht0) (hD_ge t ht0)
  have hstep : ∀ T ≥ 0, ∃ t ≥ T, V (t + δ) ≥ V T + (ε / 2) * δ := by
    intro T hT
    obtain ⟨t, htT, hgt⟩ := hnot T
    have ht0 : 0 ≤ t := le_trans hT htT
    have hge_eps : ε ≤ g t := by
      rw [Real.dist_eq, sub_zero, abs_of_nonneg (hg_nonneg t ht0)] at hgt
      exact hgt
    have hlt : t < t + δ := by linarith
    have hcont : ContinuousOn V (Set.Icc t (t + δ)) := fun u hu =>
      (hV_deriv u (le_trans ht0 hu.1)).continuousAt.continuousWithinAt
    have hdiff : DifferentiableOn ℝ V (Set.Ioo t (t + δ)) := fun u hu =>
      (hV_deriv u (le_trans ht0 hu.1.le)).differentiableAt.differentiableWithinAt
    obtain ⟨c, hc, hslope⟩ := exists_deriv_eq_slope V hlt hcont hdiff
    have hc0 : 0 ≤ c := le_trans ht0 hc.1.le
    rw [(hV_deriv c hc0).deriv] at hslope
    have hlip := hg_lip t ht0 c hc0
    have hct : |t - c| ≤ δ := by
      rw [abs_le]; constructor <;> linarith [hc.1, hc.2]
    have hgc : ε / 2 ≤ g c := by
      have h1 : g t - g c ≤ L * |t - c| := le_trans (le_abs_self _) hlip
      have h2 : L * |t - c| ≤ L * δ := mul_le_mul_of_nonneg_left hct hL.le
      have h3 : L * δ = ε / 2 := by dsimp only [δ]; field_simp
      linarith
    have hDc : ε / 2 ≤ D c := le_trans hgc (hD_ge c hc0)
    have hinc : V (t + δ) - V t = D c * δ := by
      have hne : (t + δ) - t ≠ 0 := by linarith
      have hsub : (t + δ) - t = δ := by ring
      rw [hsub] at hslope
      field_simp [hδ.ne'] at hslope
      linarith
    have hVT : V T ≤ V t := hV_mono hT ht0 htT
    refine ⟨t, htT, ?_⟩
    nlinarith
  -- Construct an unbounded sequence of times with V growing by at least (ε/2)*δ per step.
  have hgrow : ∀ n : ℕ, ∃ T ≥ 0, V T ≥ V 0 + (n : ℝ) * ((ε / 2) * δ) := by
    intro n
    induction n with
    | zero => exact ⟨0, le_refl 0, by simp⟩
    | succ k ih =>
      obtain ⟨T, hT0, hVT⟩ := ih
      obtain ⟨t, htT, hVnext⟩ := hstep T hT0
      refine ⟨t + δ, by linarith, ?_⟩
      push_cast
      linarith
  -- Pick n large enough that V 0 + n * ((ε/2)*δ) > M.
  have hstep_pos : 0 < (ε / 2) * δ := by positivity
  obtain ⟨n, hn⟩ := exists_nat_gt ((M - V 0) / ((ε / 2) * δ))
  obtain ⟨T, hT0, hVT⟩ := hgrow n
  have hVM := hV_bdd T hT0
  have hmul : M - V 0 < (n : ℝ) * ((ε / 2) * δ) := (div_lt_iff₀ hstep_pos).mp hn
  linarith

/-- Derivative Barbalat Lemma (pure MVT): if `h(t) → 0` and `h'` is Lipschitz on `[0, ∞)`,
    then `h'(t) → 0` as `t → ∞`. -/
theorem barbalat_deriv_mvt {h h' : ℝ → ℝ} {L : ℝ}
    (hL : 0 < L)
    (hh_deriv : ∀ t ≥ 0, HasDerivAt h (h' t) t)
    (hh_lim : Tendsto h atTop (nhds 0))
    (hh'_lip : ∀ t ≥ 0, ∀ s ≥ 0, |h' t - h' s| ≤ L * |t - s|) :
    Tendsto h' atTop (nhds 0) := by
  rw [Metric.tendsto_atTop] at hh_lim ⊢
  intro ε hε
  let δ : ℝ := ε / (2 * L)
  have hδ : 0 < δ := by positivity
  have hη : 0 < (ε * δ) / 4 := by positivity
  obtain ⟨T0, hT0⟩ := hh_lim ((ε * δ) / 4) hη
  refine ⟨max T0 0, ?_⟩
  intro t ht
  have ht0 : 0 ≤ t := le_trans (le_max_right _ _) ht
  have htT : T0 ≤ t := le_trans (le_max_left _ _) ht
  have hlt : t < t + δ := by linarith
  have hcont : ContinuousOn h (Set.Icc t (t + δ)) := fun u hu =>
    (hh_deriv u (le_trans ht0 hu.1)).continuousAt.continuousWithinAt
  have hdiff : DifferentiableOn ℝ h (Set.Ioo t (t + δ)) := fun u hu =>
    (hh_deriv u (le_trans ht0 hu.1.le)).differentiableAt.differentiableWithinAt
  obtain ⟨c, hc, hslope⟩ := exists_deriv_eq_slope h hlt hcont hdiff
  have hc0 : 0 ≤ c := le_trans ht0 hc.1.le
  rw [(hh_deriv c hc0).deriv] at hslope
  have hht : |h t| < (ε * δ) / 4 := by
    simpa [Real.dist_eq, sub_zero] using hT0 t htT
  have hhtd : |h (t + δ)| < (ε * δ) / 4 := by
    simpa [Real.dist_eq, sub_zero] using hT0 (t + δ) (by linarith)
  have hsub : (t + δ) - t = δ := by ring
  rw [hsub] at hslope
  have hhc : |h' c| < ε / 2 := by
    rw [hslope, abs_div, abs_of_pos hδ]
    have hnum : |h (t + δ) - h t| < (ε * δ) / 2 := by
      calc |h (t + δ) - h t| ≤ |h (t + δ)| + |h t| := abs_sub _ _
        _ < (ε * δ) / 4 + (ε * δ) / 4 := add_lt_add hhtd hht
        _ = (ε * δ) / 2 := by ring
    rw [div_lt_iff₀ hδ]
    linarith
  have hlip := hh'_lip t ht0 c hc0
  have htc : |t - c| ≤ δ := by
    rw [abs_le]; constructor <;> linarith [hc.1, hc.2]
  have hLδ : L * |t - c| ≤ ε / 2 := by
    have h1 : L * |t - c| ≤ L * δ := mul_le_mul_of_nonneg_left htc hL.le
    have h2 : L * δ = ε / 2 := by dsimp only [δ]; field_simp
    linarith
  rw [Real.dist_eq, sub_zero]
  calc |h' t| = |(h' t - h' c) + h' c| := by ring_nf
    _ ≤ |h' t - h' c| + |h' c| := abs_add_le _ _
    _ ≤ L * |t - c| + |h' c| := by linarith
    _ < ε / 2 + ε / 2 := by linarith
    _ = ε := by ring

/-- Linear exponential filter: if `z'(t) = u(t) - (8/3) z(t)` and `u(t) → 0`, then `z(t) → 0`. -/
theorem linear_filter_tendsto_zero {z u : ℝ → ℝ}
    (hz : ∀ t, HasDerivAt z (u t - (8 / 3 : ℝ) * z t) t)
    (hu : Tendsto u atTop (nhds 0)) :
    Tendsto z atTop (nhds 0) := by
  rw [Metric.tendsto_atTop] at hu ⊢
  intro ε hε
  obtain ⟨T0, hT0⟩ := hu ((4 / 3 : ℝ) * ε) (by positivity)
  let T : ℝ := max T0 0
  have hT_ge : T0 ≤ T := le_max_left _ _
  -- Upper bound: g_+(t) = (z(t) - ε/2) * exp((8/3)*(t - T)) is antitone on [T, ∞)
  let gp : ℝ → ℝ := fun t => (z t - ε / 2) * Real.exp ((8 / 3 : ℝ) * (t - T))
  let gm : ℝ → ℝ := fun t => (z t + ε / 2) * Real.exp ((8 / 3 : ℝ) * (t - T))
  have hgp_d : ∀ t, HasDerivAt gp ((u t - (4 / 3 : ℝ) * ε) * Real.exp ((8 / 3 : ℝ) * (t - T))) t := by
    intro t
    have h1 : HasDerivAt (fun s => z s - ε / 2) (u t - (8 / 3 : ℝ) * z t) t := (hz t).sub_const _
    have h2 : HasDerivAt (fun s => Real.exp ((8 / 3 : ℝ) * (s - T)))
        ((8 / 3 : ℝ) * Real.exp ((8 / 3 : ℝ) * (t - T))) t := by
      have hl : HasDerivAt (fun s => (8 / 3 : ℝ) * (s - T)) (8 / 3 : ℝ) t := by
        simpa using ((hasDerivAt_id t).sub_const T).const_mul (8 / 3 : ℝ)
      simpa [mul_comm] using hl.exp
    convert h1.mul h2 using 1
    ring
  have hgm_d : ∀ t, HasDerivAt gm ((u t + (4 / 3 : ℝ) * ε) * Real.exp ((8 / 3 : ℝ) * (t - T))) t := by
    intro t
    have h1 : HasDerivAt (fun s => z s + ε / 2) (u t - (8 / 3 : ℝ) * z t) t := (hz t).add_const _
    have h2 : HasDerivAt (fun s => Real.exp ((8 / 3 : ℝ) * (s - T)))
        ((8 / 3 : ℝ) * Real.exp ((8 / 3 : ℝ) * (t - T))) t := by
      have hl : HasDerivAt (fun s => (8 / 3 : ℝ) * (s - T)) (8 / 3 : ℝ) t := by
        simpa using ((hasDerivAt_id t).sub_const T).const_mul (8 / 3 : ℝ)
      simpa [mul_comm] using hl.exp
    convert h1.mul h2 using 1
    ring
  have hgp_anti : AntitoneOn gp (Set.Ici T) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ici T)
    · exact fun t _ => (hgp_d t).continuousAt.continuousWithinAt
    · exact fun t _ => (hgp_d t).differentiableAt.differentiableWithinAt
    · intro t ht
      have htT : T ≤ t := interior_subset ht
      rw [(hgp_d t).deriv]
      have hu_lt : |u t| < (4 / 3 : ℝ) * ε := by
        simpa [Real.dist_eq, sub_zero] using hT0 t (le_trans hT_ge htT)
      have hle : u t - (4 / 3 : ℝ) * ε ≤ 0 := by linarith [(abs_lt.mp hu_lt).2]
      exact mul_nonpos_of_nonpos_of_nonneg hle (Real.exp_pos _).le
  have hgm_mono : MonotoneOn gm (Set.Ici T) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici T)
    · exact fun t _ => (hgm_d t).continuousAt.continuousWithinAt
    · exact fun t _ => (hgm_d t).differentiableAt.differentiableWithinAt
    · intro t ht
      have htT : T ≤ t := interior_subset ht
      rw [(hgm_d t).deriv]
      have hu_lt : |u t| < (4 / 3 : ℝ) * ε := by
        simpa [Real.dist_eq, sub_zero] using hT0 t (le_trans hT_ge htT)
      have hge : 0 ≤ u t + (4 / 3 : ℝ) * ε := by linarith [(abs_lt.mp hu_lt).1]
      exact mul_nonneg hge (Real.exp_pos _).le
  -- Choose T1 ≥ T large enough that (|z T| + ε/2 + 1) / exp((8/3)*(t - T)) < ε/2
  let C : ℝ := |z T| + ε / 2 + 1
  have hC : 0 < C := by positivity
  let T1 : ℝ := T + (3 / 8 : ℝ) * (2 * C / ε)
  have hT1_ge : T ≤ T1 := by
    dsimp only [T1]
    have : 0 < 2 * C / ε := by positivity
    linarith
  refine ⟨T1, ?_⟩
  intro t ht
  have htT : T ≤ t := le_trans hT1_ge ht
  have hgp_le : gp t ≤ gp T := hgp_anti (le_refl T) htT htT
  have hgm_ge : gm T ≤ gm t := hgm_mono (le_refl T) htT htT
  dsimp only [gp, gm] at hgp_le hgm_ge
  simp only [sub_self, mul_zero, Real.exp_zero, mul_one] at hgp_le hgm_ge
  have hexp_pos : 0 < Real.exp ((8 / 3 : ℝ) * (t - T)) := Real.exp_pos _
  have hbound_exp : C / Real.exp ((8 / 3 : ℝ) * (t - T)) < ε / 2 := by
    have harg : 2 * C / ε ≤ (8 / 3 : ℝ) * (t - T) := by
      have : (3 / 8 : ℝ) * (2 * C / ε) ≤ t - T := by dsimp only [T1] at ht; linarith
      linarith
    have hexp_gt : 2 * C / ε < Real.exp ((8 / 3 : ℝ) * (t - T)) := by
      have hlin := Real.add_one_le_exp ((8 / 3 : ℝ) * (t - T))
      linarith
    rw [div_lt_iff₀ hexp_pos]
    have h1 : 2 * C < Real.exp ((8 / 3 : ℝ) * (t - T)) * ε := (div_lt_iff₀ hε).mp hexp_gt
    linarith
  have hzt_up : z t < ε := by
    have h1 : z t - ε / 2 ≤ (z T - ε / 2) / Real.exp ((8 / 3 : ℝ) * (t - T)) :=
      (le_div_iff₀ hexp_pos).mpr hgp_le
    have h2 : (z T - ε / 2) / Real.exp ((8 / 3 : ℝ) * (t - T)) ≤ C / Real.exp ((8 / 3 : ℝ) * (t - T)) := by
      apply div_le_div_of_nonneg_right _ hexp_pos.le
      dsimp only [C]; linarith [le_abs_self (z T), hε]
    linarith
  have hzt_lo : -ε < z t := by
    have h1 : (z T + ε / 2) / Real.exp ((8 / 3 : ℝ) * (t - T)) ≤ z t + ε / 2 :=
      (div_le_iff₀ hexp_pos).mpr hgm_ge
    have h2 : -C / Real.exp ((8 / 3 : ℝ) * (t - T)) ≤ (z T + ε / 2) / Real.exp ((8 / 3 : ℝ) * (t - T)) := by
      apply div_le_div_of_nonneg_right _ hexp_pos.le
      dsimp only [C]; linarith [neg_abs_le (z T), hε]
    have h3 : -(ε / 2) < -(C / Real.exp ((8 / 3 : ℝ) * (t - T))) := by linarith
    have h4 : -C / Real.exp ((8 / 3 : ℝ) * (t - T)) = -(C / Real.exp ((8 / 3 : ℝ) * (t - T))) := neg_div _ _
    linarith
  rw [Real.dist_eq, sub_zero, abs_lt]
  exact ⟨hzt_lo, hzt_up⟩

/-- Intermediate Value Theorem root-selection lemma: if a continuous function `u : ℝ → ℝ`
    satisfies `u(t) * (u(t)^2 - a^2) → 0` (`a > 0`), then `u(t)` converges to a single root
    in `{0, a, -a}`. -/
theorem ivt_tendsto_cubic_root {u : ℝ → ℝ} {a : ℝ}
    (ha : 0 < a)
    (hcont : Continuous u)
    (hlim : Tendsto (fun t => u t * ((u t) ^ 2 - a ^ 2)) atTop (nhds 0)) :
    Tendsto u atTop (nhds 0) ∨ Tendsto u atTop (nhds a) ∨ Tendsto u atTop (nhds (-a)) := by
  -- Outside (-a-η, -a+η) ∪ (-η, η) ∪ (a-η, a+η) with η = a/4, |u(u^2 - a^2)| ≥ c0 > 0.
  let η : ℝ := a / 4
  have hη : 0 < η := by positivity
  let c0 : ℝ := η * (a / 2) ^ 2
  have hc0 : 0 < c0 := by positivity
  rw [Metric.tendsto_atTop] at hlim
  obtain ⟨T0, hT0⟩ := hlim c0 hc0
  have h_in_bands : ∀ t ≥ T0, |u t| < η ∨ |u t - a| < η ∨ |u t + a| < η := by
    intro t ht
    by_contra hnot
    push_neg at hnot
    rcases hnot with ⟨h1, h2, h3⟩
    have hlt := hT0 t ht
    rw [Real.dist_eq, sub_zero, abs_mul] at hlt
    have hfac : |((u t) ^ 2 - a ^ 2)| = |u t - a| * |u t + a| := by
      rw [← abs_mul]; congr 1; ring
    rw [hfac] at hlt
    -- Check |u t - a| * |u t + a| ≥ η * (a / 2) or (a/2)^2: actually if |u-a|≥η and |u+a|≥η,
    -- one of |u-a|, |u+a| is ≥ a (since |u-a| + |u+a| ≥ 2a), so product ≥ η * a = (a/4)*a = (a/2)^2!
    have hsum : 2 * a ≤ |u t - a| + |u t + a| := by
      have htri : |2 * a| = |(u t + a) - (u t - a)| := by ring_nf
      rw [abs_of_pos (by linarith)] at htri
      linarith [abs_sub (u t + a) (u t - a)]
    have hprod : (a / 2) ^ 2 ≤ |u t - a| * |u t + a| := by
      rcases le_total |u t - a| |u t + a| with hle | hle
      · have hbig : a ≤ |u t + a| := by linarith
        have : η * a ≤ |u t - a| * |u t + a| := mul_le_mul h2 hbig ha.le (abs_nonneg _)
        dsimp only [η] at this; nlinarith
      · have hbig : a ≤ |u t - a| := by linarith
        have : a * η ≤ |u t - a| * |u t + a| := mul_le_mul hbig h3 hη.le (abs_nonneg _)
        dsimp only [η] at this; nlinarith
    have hge : c0 ≤ |u t| * (|u t - a| * |u t + a|) := by
      dsimp only [c0]
      exact mul_le_mul h1 hprod (by positivity) (abs_nonneg _)
    linarith
  -- By IVT, u(t) cannot leave its band at T0 for any t ≥ T0!
  have hno_cross : ∀ t ≥ T0, ∀ b : ℝ, (|u T0 - b| < η) →
      (b = 0 ∨ b = a ∨ b = -a) → |u t - b| < η := by
    intro t ht b hbT hb_root
    by_contra hfar
    push_neg at hfar
    -- Since |u T0 - b| < η and |u t - b| ≥ η, by IVT there is s ∈ [T0, t] with |u s - b| = η.
    have hcont_d : Continuous (fun s => |u s - b|) := (hcont.sub continuous_const).abs
    have hmem : η ∈ Set.Icc |u T0 - b| |u t - b| := ⟨hbT.le, hfar⟩
    obtain ⟨s, hs, hse⟩ := intermediate_value_Icc ht hcont_d.continuousOn hmem
    dsimp only at hse
    have hsT : T0 ≤ s := hs.1
    rcases h_in_bands s hsT with h0 | ha' | hna'
    · rcases hb_root with hb0 | hba | hbna
      · rw [hb0, sub_zero] at hse; linarith
      · rw [hba] at hse
        have htri : |a| ≤ |u s| + |u s - a| := by
          have h1 := abs_sub (u s) (u s - a)
          simpa [sub_sub_cancel] using h1
        rw [abs_of_pos ha] at htri; dsimp only [η] at *; linarith
      · rw [hbna, sub_neg_eq_add] at hse
        have htri : |a| ≤ |u s| + |u s + a| := by
          have h1 := abs_sub (u s + a) (u s)
          have h2 : u s + a - u s = a := by ring
          rw [h2] at h1; linarith
        rw [abs_of_pos ha] at htri; dsimp only [η] at *; linarith
    · rcases hb_root with hb0 | hba | hbna
      · rw [hb0, sub_zero] at hse
        have htri : |a| ≤ |u s| + |u s - a| := by
          have h1 := abs_sub (u s) (u s - a)
          simpa [sub_sub_cancel] using h1
        rw [abs_of_pos ha] at htri; dsimp only [η] at *; linarith
      · rw [hba] at hse; linarith
      · rw [hbna, sub_neg_eq_add] at hse
        have htri : |2 * a| ≤ |u s + a| + |u s - a| := by
          have h1 := abs_sub (u s + a) (u s - a)
          have h2 : u s + a - (u s - a) = 2 * a := by ring
          rw [h2] at h1; exact h1
        rw [abs_of_pos (by linarith)] at htri; dsimp only [η] at *; linarith
    · rcases hb_root with hb0 | hba | hbna
      · rw [hb0, sub_zero] at hse
        have htri : |a| ≤ |u s| + |u s + a| := by
          have h1 := abs_sub (u s + a) (u s)
          have h2 : u s + a - u s = a := by ring
          rw [h2] at h1; linarith
        rw [abs_of_pos ha] at htri; dsimp only [η] at *; linarith
      · rw [hba] at hse
        have htri : |2 * a| ≤ |u s + a| + |u s - a| := by
          have h1 := abs_sub (u s + a) (u s - a)
          have h2 : u s + a - (u s - a) = 2 * a := by ring
          rw [h2] at h1; exact h1
        rw [abs_of_pos (by linarith)] at htri; dsimp only [η] at *; linarith
      · rw [hbna, sub_neg_eq_add] at hse; linarith
  -- Now finish in whichever band u(T0) sits in!
  rcases h_in_bands T0 (le_refl T0) with h0 | ha' | hna'
  · left
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨T1, hT1⟩ := hlim (ε * (a / 2) ^ 2) (by positivity)
    refine ⟨max T0 T1, ?_⟩
    intro t ht
    have ht0 : T0 ≤ t := le_trans (le_max_left _ _) ht
    have ht1 : T1 ≤ t := le_trans (le_max_right _ _) ht
    have hband : |u t| < η := by simpa using hno_cross t ht0 0 (by simpa using h0) (Or.inl rfl)
    have hlt := hT1 t ht1
    rw [Real.dist_eq, sub_zero, abs_mul] at hlt
    have hfac : (a / 2) ^ 2 ≤ |(u t) ^ 2 - a ^ 2| := by
      have hu2 : (u t) ^ 2 ≤ (a / 4) ^ 2 := by
        have h1 : |u t| ≤ a / 4 := hband.le
        nlinarith [sq_abs (u t), abs_nonneg (u t)]
      rw [abs_of_nonpos (by nlinarith)]
      nlinarith
    have ha2_pos : 0 < (a / 2) ^ 2 := by positivity
    rw [Real.dist_eq, sub_zero]
    nlinarith [abs_nonneg (u t)]
  · right; left
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨T1, hT1⟩ := hlim (ε * (a / 2) ^ 2) (by positivity)
    refine ⟨max T0 T1, ?_⟩
    intro t ht
    have ht0 : T0 ≤ t := le_trans (le_max_left _ _) ht
    have ht1 : T1 ≤ t := le_trans (le_max_right _ _) ht
    have hband : |u t - a| < η := hno_cross t ht0 a ha' (Or.inr (Or.inl rfl))
    have hlt := hT1 t ht1
    rw [Real.dist_eq, sub_zero] at hlt
    have hfac_eq : u t * ((u t) ^ 2 - a ^ 2) = (u t - a) * (u t * (u t + a)) := by ring
    rw [hfac_eq, abs_mul] at hlt
    have hbig : (a / 2) ^ 2 ≤ |u t * (u t + a)| := by
      have hlo : 3 * a / 4 < u t := by dsimp only [η] at hband; linarith [(abs_lt.mp hband).1]
      rw [abs_of_pos (by nlinarith)]
      nlinarith
    rw [Real.dist_eq]
    nlinarith
  · right; right
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨T1, hT1⟩ := hlim (ε * (a / 2) ^ 2) (by positivity)
    refine ⟨max T0 T1, ?_⟩
    intro t ht
    have ht0 : T0 ≤ t := le_trans (le_max_left _ _) ht
    have ht1 : T1 ≤ t := le_trans (le_max_right _ _) ht
    have hband : |u t - (-a)| < η := hno_cross t ht0 (-a) (by simpa [sub_neg_eq_add] using hna') (Or.inr (Or.inr rfl))
    have hlt := hT1 t ht1
    rw [Real.dist_eq, sub_zero] at hlt
    have hfac_eq : u t * ((u t) ^ 2 - a ^ 2) = (u t + a) * (u t * (u t - a)) := by ring
    rw [hfac_eq, abs_mul] at hlt
    have hbig : (a / 2) ^ 2 ≤ |u t * (u t - a)| := by
      have hhi : u t < -(3 * a / 4) := by
        dsimp only [η] at hband
        have : |u t + a| < a / 4 := by simpa [sub_neg_eq_add] using hband
        linarith [(abs_lt.mp this).2]
      rw [abs_of_pos (by nlinarith)]
      nlinarith
    rw [Real.dist_eq, sub_neg_eq_add]
    nlinarith

/-! ## Section 3: Main Gradient-Like Global Stability Theorems for Lorenz-63 -/

/-- For `0 ≤ ρ < 1`, every solution of the classical Lorenz-63 ODE converges exponentially to `(0, 0, 0)`. -/
theorem lorenz_global_stability_lt_one {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z) :
    Tendsto x atTop (nhds 0) ∧ Tendsto y atTop (nhds 0) ∧ Tendsto z atTop (nhds 0) := by
  let V : ℝ → ℝ := fun t => (1 / 10 : ℝ) * (x t) ^ 2 + (y t) ^ 2 + (z t) ^ 2
  let α : ℝ := min (1 - ρ) (16 / 3 : ℝ)
  have hα : 0 < α := lt_min (by linarith) (by norm_num)
  let g : ℝ → ℝ := fun t => V t * Real.exp (α * t)
  have hg_d : ∀ t, HasDerivAt g
      (((2 * x t * (y t - x t) + 2 * y t * (x t * (ρ - z t) - y t) +
         2 * z t * (x t * y t - (8 / 3 : ℝ) * z t)) + α * V t) * Real.exp (α * t)) t := by
    intro t
    have hx2 : HasDerivAt (fun s => (1 / 10 : ℝ) * (x s) ^ 2) (2 * x t * (y t - x t)) t := by
      have h := ((hsol.hx t).pow 2).const_mul (1 / 10 : ℝ)
      convert h using 1; ring
    have hy2 : HasDerivAt (fun s => (y s) ^ 2) (2 * y t * (x t * (ρ - z t) - y t)) t := by
      convert (hsol.hy t).pow 2 using 1; norm_num
    have hz2 : HasDerivAt (fun s => (z s) ^ 2) (2 * z t * (x t * y t - (8 / 3 : ℝ) * z t)) t := by
      convert (hsol.hz t).pow 2 using 1; norm_num
    have hV : HasDerivAt V
        (2 * x t * (y t - x t) + 2 * y t * (x t * (ρ - z t) - y t) +
         2 * z t * (x t * y t - (8 / 3 : ℝ) * z t)) t := (hx2.add hy2).add hz2
    have hexp : HasDerivAt (fun s => Real.exp (α * s)) (α * Real.exp (α * t)) t := by
      have hl : HasDerivAt (fun s => α * s) α t := by simpa using (hasDerivAt_id t).const_mul α
      simpa [mul_comm] using hl.exp
    convert hV.mul hexp using 1; ring
  have hg_anti : Antitone g := by
    apply antitone_of_deriv_nonpos (fun t => (hg_d t).differentiableAt)
    intro t
    rw [(hg_d t).deriv]
    apply mul_nonpos_of_nonpos_of_nonneg _ (Real.exp_pos _).le
    dsimp only [V]
    have hα1 : α ≤ 1 - ρ := min_le_left _ _
    have hα2 : α ≤ 16 / 3 := min_le_right _ _
    have hxy : 2 * (1 + ρ) * x t * y t ≤ (1 + ρ) * ((x t) ^ 2 + (y t) ^ 2) := by
      nlinarith [sq_nonneg (x t - y t)]
    have h1 : α * ((1 / 10 : ℝ) * (x t) ^ 2) ≤ (1 - ρ) * (x t) ^ 2 := by
      nlinarith [sq_nonneg (x t)]
    have h2 : α * (y t) ^ 2 ≤ (1 - ρ) * (y t) ^ 2 := by nlinarith [sq_nonneg (y t)]
    have h3 : α * (z t) ^ 2 ≤ (16 / 3 : ℝ) * (z t) ^ 2 := by nlinarith [sq_nonneg (z t)]
    linarith
  have hV_decay : ∀ t ≥ 0, V t ≤ V 0 * Real.exp (-α * t) := by
    intro t ht
    have hle : g t ≤ g 0 := hg_anti ht
    dsimp only [g] at hle
    simp only [mul_zero, Real.exp_zero, mul_one] at hle
    have h1 : V t ≤ V 0 / Real.exp (α * t) := (le_div_iff₀ (Real.exp_pos _)).mpr hle
    rw [div_eq_mul_inv, ← Real.exp_neg] at h1
    simpa [neg_mul] using h1
  have hV0 : Tendsto V atTop (nhds 0) := by
    refine squeeze_zero' (Eventually.of_forall fun t => by dsimp only [V]; positivity)
      (eventually_atTop.mpr ⟨0, hV_decay⟩) ?_
    have hneg : Tendsto (fun t => -α * t) atTop atBot :=
      Tendsto.const_mul_atTop_of_neg (by linarith) tendsto_id
    simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul (V 0)
  have h_sq_zero : ∀ f : ℝ → ℝ, (∀ t, (f t) ^ 2 ≤ 10 * V t) → Tendsto f atTop (nhds 0) := by
    intro f hf
    rw [Metric.tendsto_atTop] at hV0 ⊢
    intro ε hε
    obtain ⟨T, hT⟩ := hV0 (ε ^ 2 / 10) (by positivity)
    refine ⟨T, fun t ht => ?_⟩
    have hVt := hT t ht
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (by dsimp only [V]; positivity)] at hVt
    have hf2 : (f t) ^ 2 < ε ^ 2 := by linarith [hf t]
    rw [Real.dist_eq, sub_zero]
    nlinarith [sq_abs (f t), abs_nonneg (f t)]
  refine ⟨h_sq_zero x (fun t => by dsimp only [V]; nlinarith [sq_nonneg (y t), sq_nonneg (z t)]),
          h_sq_zero y (fun t => by dsimp only [V]; nlinarith [sq_nonneg (x t), sq_nonneg (z t)]),
          h_sq_zero z (fun t => by dsimp only [V]; nlinarith [sq_nonneg (x t), sq_nonneg (y t)])⟩

/-- **Main Gradient-Like Convergence Theorem for Lorenz-63 (`ρ ≥ 1`):**
    Suppose there exists a function `V_traj : ℝ → ℝ` bounded above along `(x, y, z)` whose
    derivative satisfies `V_traj'(t) ≥ c₀ * (y t - x t)^2` (`c₀ > 0`) for all `t ≥ 0`
    (for instance `V_traj(t) = V(x(t), y(t), z(t))` for any `C¹` auxiliary function `V` with
    `f_ρ · ∇V ≥ c₀ (y - x)^2`). Then `(x(t), y(t), z(t))` converges as `t → ∞` to a single
    Lorenz equilibrium in `{O, C_+(ρ), C_-(ρ)}`! -/
theorem lorenz_gradient_like_from_aux {ρ c0 : ℝ} (hρ : 1 ≤ ρ) (hc0 : 0 < c0)
    {x y z V_traj D_traj : ℝ → ℝ}
    (hsol : LorenzSol ρ x y z)
    (hV_deriv : ∀ t ≥ 0, HasDerivAt V_traj (D_traj t) t)
    (hD_ge : ∀ t ≥ 0, c0 * (y t - x t) ^ 2 ≤ D_traj t)
    (hV_bdd : ∃ M, ∀ t ≥ 0, V_traj t ≤ M) :
    ∃ a b c : ℝ, IsLorenzEquilibrium ρ a b c ∧
      Tendsto x atTop (nhds a) ∧ Tendsto y atTop (nhds b) ∧ Tendsto z atTop (nhds c) := by
  obtain ⟨B, hB_pos, hB⟩ := lorenz_coord_bounded hsol
  obtain ⟨M, hM⟩ := hV_bdd
  -- Step 1: Bound derivatives x', y', z' uniformly on [0, ∞).
  let Kx : ℝ := 20 * B
  let Ky : ℝ := B * (|ρ| + B) + B
  let Kz : ℝ := B * B + (8 / 3 : ℝ) * B
  have hdx_b : ∀ t ≥ 0, |10 * (y t - x t)| ≤ Kx := by
    intro t ht
    rcases hB t ht with ⟨hx, hy, _⟩
    dsimp only [Kx]
    have h1 : |y t - x t| ≤ 2 * B := le_trans (abs_sub _ _) (by linarith)
    rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 10)]
    linarith
  have hdy_b : ∀ t ≥ 0, |x t * (ρ - z t) - y t| ≤ Ky := by
    intro t ht
    rcases hB t ht with ⟨hx, hy, hz⟩
    dsimp only [Ky]
    have h1 : |ρ - z t| ≤ |ρ| + B := le_trans (abs_sub _ _) (by linarith)
    have h2 : |x t * (ρ - z t)| ≤ B * (|ρ| + B) := by
      rw [abs_mul]; exact mul_le_mul hx h1 (abs_nonneg _) hB_pos.le
    exact le_trans (abs_sub _ _) (by linarith)
  have hdz_b : ∀ t ≥ 0, |x t * y t - (8 / 3 : ℝ) * z t| ≤ Kz := by
    intro t ht
    rcases hB t ht with ⟨hx, hy, hz⟩
    dsimp only [Kz]
    have h1 : |x t * y t| ≤ B * B := by
      rw [abs_mul]; exact mul_le_mul hx hy (abs_nonneg _) hB_pos.le
    have h2 : |(8 / 3 : ℝ) * z t| ≤ (8 / 3 : ℝ) * B := by
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8 / 3)]; linarith
    exact le_trans (abs_sub _ _) (by linarith)
  -- Step 2: Apply Barbalat to g(t) = c0 * (y t - x t)^2 -> 0, hence y(t) - x(t) -> 0.
  let g : ℝ → ℝ := fun t => c0 * (y t - x t) ^ 2
  let g' : ℝ → ℝ := fun t => 2 * c0 * (y t - x t) * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))
  have hg_d : ∀ t ≥ 0, HasDerivAt g (g' t) t := by
    intro t _
    have hsub := (hsol.hy t).sub (hsol.hx t)
    have hsq := (hsub.pow 2).const_mul c0
    convert hsq using 1; dsimp only [g']; norm_num; ring
  let Lg : ℝ := 4 * c0 * B * (Ky + Kx) + 1
  have hLg_pos : 0 < Lg := by dsimp only [Lg, Kx, Ky]; positivity
  have hg'_b : ∀ t ≥ 0, |g' t| ≤ Lg := by
    intro t ht
    rcases hB t ht with ⟨hx, hy, _⟩
    have h1 : |y t - x t| ≤ 2 * B := le_trans (abs_sub _ _) (by linarith)
    have h2 : |(x t * (ρ - z t) - y t) - 10 * (y t - x t)| ≤ Ky + Kx :=
      le_trans (abs_sub _ _) (by linarith [hdy_b t ht, hdx_b t ht])
    dsimp only [g', Lg]
    rw [abs_mul, abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2), abs_of_pos hc0]
    have h3 : 2 * c0 * |y t - x t| * |(x t * (ρ - z t) - y t) - 10 * (y t - x t)| ≤
        (2 * c0 * (2 * B)) * (Ky + Kx) := by
      apply mul_le_mul _ h2 (abs_nonneg _) (by positivity)
      nlinarith
    linarith
  have hg_zero : Tendsto g atTop (nhds 0) :=
    barbalat_mvt hLg_pos hV_deriv hD_ge (fun t _ => by dsimp only [g]; positivity) hM
      (lipschitz_on_Ici_of_deriv_bound hLg_pos.le hg_d hg'_b)
  have hyx_zero : Tendsto (fun t => y t - x t) atTop (nhds 0) := by
    rw [Metric.tendsto_atTop] at hg_zero ⊢
    intro ε hε
    obtain ⟨T, hT⟩ := hg_zero (c0 * ε ^ 2) (by positivity)
    refine ⟨T, fun t ht => ?_⟩
    have hgt := hT t ht
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (by dsimp only [g]; positivity)] at hgt
    rw [Real.dist_eq, sub_zero]
    have hsq : (y t - x t) ^ 2 < ε ^ 2 := by nlinarith
    nlinarith [sq_abs (y t - x t), abs_nonneg (y t - x t)]
  -- Step 3: Derivative Barbalat on h1(t) = y(t) - x(t) -> 0 gives h1'(t) -> 0,
  -- hence x(t) * (ρ - 1 - z(t)) -> 0!
  let h1' : ℝ → ℝ := fun t => (x t * (ρ - z t) - y t) - 10 * (y t - x t)
  have hh1_d : ∀ t ≥ 0, HasDerivAt (fun s => y s - x s) (h1' t) t :=
    fun t _ => (hsol.hy t).sub (hsol.hx t)
  have hh1'_d : ∀ t ≥ 0, HasDerivAt h1'
      ((10 * (y t - x t)) * (ρ - z t) + x t * (-(x t * y t - (8 / 3 : ℝ) * z t)) -
       (x t * (ρ - z t) - y t) - 10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) t := by
    intro t _
    have hxz : HasDerivAt (fun s => x s * (ρ - z s))
        ((10 * (y t - x t)) * (ρ - z t) + x t * (-(x t * y t - (8 / 3 : ℝ) * z t))) t :=
      (hsol.hx t).mul ((hsol.hz t).const_sub ρ)
    have hsub : HasDerivAt (fun s => x s * (ρ - z s) - y s)
        (((10 * (y t - x t)) * (ρ - z t) + x t * (-(x t * y t - (8 / 3 : ℝ) * z t))) -
         (x t * (ρ - z t) - y t)) t := hxz.sub (hsol.hy t)
    have h10 : HasDerivAt (fun s => 10 * (y s - x s))
        (10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) t :=
      ((hsol.hy t).sub (hsol.hx t)).const_mul 10
    exact hsub.sub h10
  let L1 : ℝ := Kx * (|ρ| + B) + B * Kz + 11 * Ky + 10 * Kx + 1
  have hL1_pos : 0 < L1 := by dsimp only [L1, Kx, Ky, Kz]; positivity
  have hh1'_lip : ∀ t ≥ 0, ∀ s ≥ 0, |h1' t - h1' s| ≤ L1 * |t - s| := by
    refine lipschitz_on_Ici_of_deriv_bound hL1_pos.le hh1'_d ?_
    intro t ht
    rcases hB t ht with ⟨hx, hy, hz⟩
    have hρz : |ρ - z t| ≤ |ρ| + B := le_trans (abs_sub _ _) (by linarith)
    have hdx := hdx_b t ht
    have hdy := hdy_b t ht
    have hdz := hdz_b t ht
    have h1 : |(10 * (y t - x t)) * (ρ - z t)| ≤ Kx * (|ρ| + B) := by
      rw [abs_mul]; exact mul_le_mul hdx hρz (abs_nonneg _) (by dsimp only [Kx]; positivity)
    have h2 : |x t * (-(x t * y t - (8 / 3 : ℝ) * z t))| ≤ B * Kz := by
      rw [abs_mul, abs_neg]; exact mul_le_mul hx hdz (abs_nonneg _) hB_pos.le
    have h3 : |10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))| ≤ 10 * (Ky + Kx) := by
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 10)]
      linarith [abs_sub (x t * (ρ - z t) - y t) (10 * (y t - x t))]
    have htri := abs_sub ((10 * (y t - x t)) * (ρ - z t) + x t * (-(x t * y t - (8 / 3 : ℝ) * z t)) -
       (x t * (ρ - z t) - y t)) (10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t)))
    have htri2 := abs_sub ((10 * (y t - x t)) * (ρ - z t) + x t * (-(x t * y t - (8 / 3 : ℝ) * z t)))
       (x t * (ρ - z t) - y t)
    have htri3 := abs_add_le ((10 * (y t - x t)) * (ρ - z t)) (x t * (-(x t * y t - (8 / 3 : ℝ) * z t)))
    dsimp only [L1]
    linarith
  have hh1'_zero : Tendsto h1' atTop (nhds 0) :=
    barbalat_deriv_mvt hL1_pos hh1_d hyx_zero hh1'_lip
  -- Since h1'(t) = x(t)*(ρ - 1 - z(t)) - 11*(y(t) - x(t)), we get x(t)*(ρ - 1 - z(t)) -> 0!
  let h2 : ℝ → ℝ := fun t => x t * (ρ - 1 - z t)
  have hh2_eq : ∀ t, h2 t = h1' t + 11 * (y t - x t) := by
    intro t; dsimp only [h2, h1']; ring
  have hh2_zero : Tendsto h2 atTop (nhds 0) := by
    have hlim : Tendsto (fun t => h1' t + 11 * (y t - x t)) atTop (nhds 0) := by
      simpa using hh1'_zero.add (hyx_zero.const_mul 11)
    have hfun : h2 = fun t => h1' t + 11 * (y t - x t) := funext hh2_eq
    rw [hfun]; exact hlim
  -- Step 4: Derivative Barbalat on h2(t) = x(t)*(ρ - 1 - z(t)) -> 0 gives h2'(t) -> 0!
  let h2' : ℝ → ℝ := fun t => (10 * (y t - x t)) * (ρ - 1 - z t) - x t * (x t * y t - (8 / 3 : ℝ) * z t)
  have hh2_d : ∀ t ≥ 0, HasDerivAt h2 (h2' t) t := by
    intro t _
    have h := (hsol.hx t).mul ((hsol.hz t).const_sub (ρ - 1))
    convert h using 1; dsimp only [h2']; ring
  have hh2'_d : ∀ t ≥ 0, HasDerivAt h2'
      ((10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) * (ρ - 1 - z t) +
       (10 * (y t - x t)) * (-(x t * y t - (8 / 3 : ℝ) * z t)) -
       ((10 * (y t - x t)) * (x t * y t - (8 / 3 : ℝ) * z t) +
        x t * ((10 * (y t - x t)) * y t + x t * (x t * (ρ - z t) - y t) -
               (8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t)))) t := by
    intro t _
    have ha1 := ((hsol.hy t).sub (hsol.hx t)).const_mul 10
    have ha2 := (hsol.hz t).const_sub (ρ - 1)
    have hp1 := ha1.mul ha2
    have hb1 := ((hsol.hx t).mul (hsol.hy t)).sub ((hsol.hz t).const_mul (8 / 3 : ℝ))
    have hp2 := (hsol.hx t).mul hb1
    exact hp1.sub hp2
  let L2 : ℝ := 10 * (Ky + Kx) * (|ρ - 1| + B) + 2 * Kx * Kz +
                B * (Kx * B + B * Ky + (8 / 3 : ℝ) * Kz) + 1
  have hL2_pos : 0 < L2 := by dsimp only [L2, Kx, Ky, Kz]; positivity
  have hh2'_lip : ∀ t ≥ 0, ∀ s ≥ 0, |h2' t - h2' s| ≤ L2 * |t - s| := by
    refine lipschitz_on_Ici_of_deriv_bound hL2_pos.le hh2'_d ?_
    intro t ht
    rcases hB t ht with ⟨hx, hy, hz⟩
    have hρ1z : |ρ - 1 - z t| ≤ |ρ - 1| + B := le_trans (abs_sub _ _) (by linarith)
    have hdx := hdx_b t ht
    have hdy := hdy_b t ht
    have hdz := hdz_b t ht
    have ht1 : |(10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) * (ρ - 1 - z t)| ≤
        10 * (Ky + Kx) * (|ρ - 1| + B) := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 10)]
      have hsub : |(x t * (ρ - z t) - y t) - 10 * (y t - x t)| ≤ Ky + Kx :=
        le_trans (abs_sub _ _) (by linarith)
      have h10 : 10 * |(x t * (ρ - z t) - y t) - 10 * (y t - x t)| ≤ 10 * (Ky + Kx) := by linarith
      exact mul_le_mul h10 hρ1z (abs_nonneg _) (by dsimp only [Kx, Ky]; positivity)
    have ht2 : |(10 * (y t - x t)) * (-(x t * y t - (8 / 3 : ℝ) * z t))| ≤ Kx * Kz := by
      rw [abs_mul, abs_neg]; exact mul_le_mul hdx hdz (abs_nonneg _) (by dsimp only [Kx]; positivity)
    have ht3 : |(10 * (y t - x t)) * (x t * y t - (8 / 3 : ℝ) * z t)| ≤ Kx * Kz := by
      rw [abs_mul]; exact mul_le_mul hdx hdz (abs_nonneg _) (by dsimp only [Kx]; positivity)
    have ht4 : |x t * ((10 * (y t - x t)) * y t + x t * (x t * (ρ - z t) - y t) -
                (8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t))| ≤
        B * (Kx * B + B * Ky + (8 / 3 : ℝ) * Kz) := by
      rw [abs_mul]
      apply mul_le_mul hx _ (abs_nonneg _) hB_pos.le
      have ha : |(10 * (y t - x t)) * y t| ≤ Kx * B := by
        rw [abs_mul]; exact mul_le_mul hdx hy (abs_nonneg _) (by dsimp only [Kx]; positivity)
      have hb : |x t * (x t * (ρ - z t) - y t)| ≤ B * Ky := by
        rw [abs_mul]; exact mul_le_mul hx hdy (abs_nonneg _) hB_pos.le
      have hc : |(8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t)| ≤ (8 / 3 : ℝ) * Kz := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8 / 3)]; linarith
      linarith [abs_sub ((10 * (y t - x t)) * y t + x t * (x t * (ρ - z t) - y t))
                  ((8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t)),
                abs_add_le ((10 * (y t - x t)) * y t) (x t * (x t * (ρ - z t) - y t))]
    have hA := abs_sub ((10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) * (ρ - 1 - z t) +
         (10 * (y t - x t)) * (-(x t * y t - (8 / 3 : ℝ) * z t)))
         ((10 * (y t - x t)) * (x t * y t - (8 / 3 : ℝ) * z t) +
          x t * ((10 * (y t - x t)) * y t + x t * (x t * (ρ - z t) - y t) -
                 (8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t)))
    have hB1 := abs_add_le ((10 * ((x t * (ρ - z t) - y t) - 10 * (y t - x t))) * (ρ - 1 - z t))
         ((10 * (y t - x t)) * (-(x t * y t - (8 / 3 : ℝ) * z t)))
    have hB2 := abs_add_le ((10 * (y t - x t)) * (x t * y t - (8 / 3 : ℝ) * z t))
         (x t * ((10 * (y t - x t)) * y t + x t * (x t * (ρ - z t) - y t) -
                 (8 / 3 : ℝ) * (x t * y t - (8 / 3 : ℝ) * z t)))
    dsimp only [L2]; linarith
  have hh2'_zero : Tendsto h2' atTop (nhds 0) :=
    barbalat_deriv_mvt hL2_pos hh2_d hh2_zero hh2'_lip
  -- Step 5: Algebraic elimination!
  -- x(t) * (x(t)^2 - (8/3)*(ρ - 1)) = -h2'(t) + 10*(y(t)-x(t))*(ρ - 1 - z(t))
  --                                   - x(t)^2 * (y(t) - x(t)) - (8/3) * h2(t)  -->  0!
  have hterm1 : Tendsto (fun t => 10 * (y t - x t) * (ρ - 1 - z t)) atTop (nhds 0) := by
    have hbound_lim : Tendsto (fun t => (10 * (|ρ - 1| + B)) * ‖y t - x t‖) atTop (nhds 0) := by
      simpa using (hyx_zero.norm).const_mul (10 * (|ρ - 1| + B))
    refine squeeze_zero_norm' (eventually_atTop.mpr ⟨0, fun t ht => ?_⟩) hbound_lim
    rcases hB t ht with ⟨_, _, hz⟩
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 10)]
    have h1 : |ρ - 1 - z t| ≤ |ρ - 1| + B := le_trans (abs_sub _ _) (by linarith)
    rw [Real.norm_eq_abs]
    nlinarith [abs_nonneg (y t - x t)]
  have hterm2 : Tendsto (fun t => (x t) ^ 2 * (y t - x t)) atTop (nhds 0) := by
    have hbound_lim : Tendsto (fun t => B ^ 2 * ‖y t - x t‖) atTop (nhds 0) := by
      simpa using (hyx_zero.norm).const_mul (B ^ 2)
    refine squeeze_zero_norm' (eventually_atTop.mpr ⟨0, fun t ht => ?_⟩) hbound_lim
    rcases hB t ht with ⟨hx, _, _⟩
    rw [Real.norm_eq_abs, abs_mul, abs_pow, Real.norm_eq_abs]
    have hx2 : |x t| ^ 2 ≤ B ^ 2 := by nlinarith [abs_nonneg (x t)]
    exact mul_le_mul_of_nonneg_right hx2 (abs_nonneg _)
  have hcubic : Tendsto (fun t => x t * ((x t) ^ 2 - (8 / 3 : ℝ) * (ρ - 1))) atTop (nhds 0) := by
    have heq : ∀ t, x t * ((x t) ^ 2 - (8 / 3 : ℝ) * (ρ - 1)) =
        -h2' t + 10 * (y t - x t) * (ρ - 1 - z t) - (x t) ^ 2 * (y t - x t) - (8 / 3 : ℝ) * h2 t := by
      intro t; dsimp only [h2, h2']; ring
    have hlim_rhs : Tendsto (fun t =>
        -h2' t + 10 * (y t - x t) * (ρ - 1 - z t) - (x t) ^ 2 * (y t - x t) - (8 / 3 : ℝ) * h2 t)
        atTop (nhds (-0 + 0 - 0 - (8 / 3 : ℝ) * 0)) :=
      (((hh2'_zero.neg).add hterm1).sub hterm2).sub (hh2_zero.const_mul (8 / 3 : ℝ))
    simpa [heq] using hlim_rhs
  -- Step 6: Split ρ = 1 vs ρ > 1!
  have hx_cont : Continuous x := continuous_iff_continuousAt.mpr (fun t => (hsol.hx t).continuousAt)
  rcases eq_or_lt_of_le hρ with rfl | hρ_gt
  · -- Case ρ = 1: x(t)^3 -> 0 => x(t) -> 0 => y(t) -> 0 => z(t) -> 0.
    have hx0 : Tendsto x atTop (nhds 0) := by
      rw [Metric.tendsto_atTop] at hcubic ⊢
      intro ε hε
      obtain ⟨T, hT⟩ := hcubic (ε ^ 3) (by positivity)
      refine ⟨T, fun t ht => ?_⟩
      have hct := hT t ht
      rw [Real.dist_eq, sub_zero] at hct ⊢
      have hcube : x t * ((x t) ^ 2 - (8 / 3 : ℝ) * (1 - 1)) = (x t) ^ 3 := by ring
      rw [hcube, abs_pow] at hct
      by_contra hge; push_neg at hge
      have : ε ^ 3 ≤ |x t| ^ 3 := pow_le_pow_left₀ hε.le hge 3
      linarith
    have hy0 : Tendsto y atTop (nhds 0) := by
      have hlim : Tendsto (fun t => (y t - x t) + x t) atTop (nhds 0) := by
        simpa using hyx_zero.add hx0
      have hfun : y = fun t => (y t - x t) + x t := funext fun t => by ring
      rw [hfun]; exact hlim
    have hz0 : Tendsto z atTop (nhds 0) :=
      linear_filter_tendsto_zero hsol.hz (by simpa using hx0.mul hy0)
    exact ⟨0, 0, 0, ⟨by norm_num, by norm_num, by norm_num⟩, hx0, hy0, hz0⟩
  · -- Case ρ > 1: let a = √((8/3)*(ρ - 1)) > 0, apply IVT root selection!
    let a : ℝ := Real.sqrt ((8 / 3 : ℝ) * (ρ - 1))
    have ha_pos : 0 < a := Real.sqrt_pos.mpr (by linarith)
    have ha_sq : a ^ 2 = (8 / 3 : ℝ) * (ρ - 1) := Real.sq_sqrt (by linarith)
    rw [← ha_sq] at hcubic
    rcases ivt_tendsto_cubic_root ha_pos hx_cont hcubic with hx0 | hxa | hxna
    · have hy0 : Tendsto y atTop (nhds 0) := by
        have hlim : Tendsto (fun t => (y t - x t) + x t) atTop (nhds 0) := by
          simpa using hyx_zero.add hx0
        have hfun : y = fun t => (y t - x t) + x t := funext fun t => by ring
        rw [hfun]; exact hlim
      have hz0 : Tendsto z atTop (nhds 0) :=
        linear_filter_tendsto_zero hsol.hz (by simpa using hx0.mul hy0)
      exact ⟨0, 0, 0, ⟨by norm_num, by norm_num, by norm_num⟩, hx0, hy0, hz0⟩
    · have hya : Tendsto y atTop (nhds a) := by
        have hlim : Tendsto (fun t => (y t - x t) + x t) atTop (nhds a) := by
          simpa using hyx_zero.add hxa
        have hfun : y = fun t => (y t - x t) + x t := funext fun t => by ring
        rw [hfun]; exact hlim
      have hza : Tendsto z atTop (nhds (ρ - 1)) := by
        have hdiv : Tendsto (fun t => h2 t / x t) atTop (nhds (0 / a)) :=
          hh2_zero.div hxa ha_pos.ne'
        rw [zero_div] at hdiv
        have hev : ∀ᶠ t in atTop, h2 t / x t = ρ - 1 - z t := by
          filter_upwards [hxa.eventually (lt_mem_nhds ha_pos)] with t hxt
          dsimp only [h2]; field_simp [hxt.ne']
        have hsub : Tendsto (fun t => ρ - 1 - z t) atTop (nhds 0) := hdiv.congr' hev
        have hlim : Tendsto (fun t => (ρ - 1) - (ρ - 1 - z t)) atTop (nhds (ρ - 1)) := by
          simpa using (tendsto_const_nhds (x := ρ - 1)).sub hsub
        have hfun : z = fun t => (ρ - 1) - (ρ - 1 - z t) := funext fun t => by ring
        rw [hfun]; exact hlim
      exact ⟨a, a, ρ - 1, ⟨by ring, by ring, by nlinarith [ha_sq]⟩, hxa, hya, hza⟩
    · have hyna : Tendsto y atTop (nhds (-a)) := by
        have hlim : Tendsto (fun t => (y t - x t) + x t) atTop (nhds (-a)) := by
          simpa using hyx_zero.add hxna
        have hfun : y = fun t => (y t - x t) + x t := funext fun t => by ring
        rw [hfun]; exact hlim
      have hzna : Tendsto z atTop (nhds (ρ - 1)) := by
        have hdiv : Tendsto (fun t => h2 t / x t) atTop (nhds (0 / (-a))) :=
          hh2_zero.div hxna (neg_ne_zero.mpr ha_pos.ne')
        rw [zero_div] at hdiv
        have hev : ∀ᶠ t in atTop, h2 t / x t = ρ - 1 - z t := by
          filter_upwards [hxna.eventually (gt_mem_nhds (neg_lt_zero.mpr ha_pos))] with t hxt
          dsimp only [h2]; field_simp [hxt.ne]
        have hsub : Tendsto (fun t => ρ - 1 - z t) atTop (nhds 0) := hdiv.congr' hev
        have hlim : Tendsto (fun t => (ρ - 1) - (ρ - 1 - z t)) atTop (nhds (ρ - 1)) := by
          simpa using (tendsto_const_nhds (x := ρ - 1)).sub hsub
        have hfun : z = fun t => (ρ - 1) - (ρ - 1 - z t) := funext fun t => by ring
        rw [hfun]; exact hlim
      exact ⟨-a, -a, ρ - 1, ⟨by ring, by ring, by nlinarith [ha_sq]⟩, hxna, hyna, hzna⟩

/-- **Corollary (Nonexistence of Periodic Orbits):** Any periodic trajectory of a globally stable
    Lorenz-63 system must be constant (an equilibrium). -/
theorem lorenz_no_periodic_orbits {x y z : ℝ → ℝ} {T : ℝ}
    (hT : 0 < T)
    (hper : ∀ t, x (t + T) = x t ∧ y (t + T) = y t ∧ z (t + T) = z t)
    (hconv : ∃ a b c : ℝ, Tendsto x atTop (nhds a) ∧ Tendsto y atTop (nhds b) ∧ Tendsto z atTop (nhds c)) :
    ∀ t, x t = x 0 ∧ y t = y 0 ∧ z t = z 0 := by
  obtain ⟨a, b, c, hxa, hyb, hzc⟩ := hconv
  have hconst : ∀ (f : ℝ → ℝ) (L : ℝ), (∀ t, f (t + T) = f t) → Tendsto f atTop (nhds L) → ∀ t, f t = L := by
    intro f L hp hlim t
    have hiter : ∀ n : ℕ, f (t + (n : ℝ) * T) = f t := by
      intro n
      induction n with
      | zero => simp
      | succ k ih =>
        have : t + ((k + 1 : ℕ) : ℝ) * T = (t + (k : ℝ) * T) + T := by push_cast; ring
        rw [this, hp, ih]
    have hseq : Tendsto (fun n : ℕ => f (t + (n : ℝ) * T)) atTop (nhds L) := by
      have hgo : Tendsto (fun n : ℕ => t + (n : ℝ) * T) atTop atTop :=
        tendsto_atTop_add_const_left atTop t (Tendsto.atTop_mul_const hT tendsto_natCast_atTop_atTop)
      exact hlim.comp hgo
    have hseq_const : Tendsto (fun _ : ℕ => f t) atTop (nhds L) := by
      simpa [hiter] using hseq
    exact tendsto_nhds_unique tendsto_const_nhds hseq_const
  have hx := hconst x a (fun t => (hper t).1) hxa
  have hy := hconst y b (fun t => (hper t).2.1) hyb
  have hz := hconst z c (fun t => (hper t).2.2) hzc
  intro t
  exact ⟨by rw [hx t, hx 0], by rw [hy t, hy 0], by rw [hz t, hz 0]⟩

end QEDCore.DynamicalSystems.LorenzGradientLike
