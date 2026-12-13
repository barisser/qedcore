import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Core Formalization: An $\widetilde{\Omega}(T^{-4/3})$ Last-Iterate Lower Bound for Heavy-Ball with Predetermined Bounded Momentum
(`HeavyBallLowerBound.Core`)

Machine-checked formalization (Lean 4 `v4.36.0` + Mathlib, `0 sorry`, `0 native_decide`, standard
axioms `[propext, Classical.choice, Quot.sound]` only) of the 20 supporting lemmas:

1. **Appendix A Symplectic Modified Energy & Bare-Rate Calculus** over arbitrary real inner product
   spaces `(E, ⟪·, ·⟫_ℝ)`:
   - `symplectic_modified_energy_identity`
   - `trapezoidal_residual_le_eighth`
   - `symplectic_energy_step_bound`
   - `bare_max_growth_rate_optimal`
2. **Asymmetric Zero-Recoil Newton's Cradle Algebra:**
   - `cradle_zero_recoil_and_gain`
   - `cradle_link_one_smooth_bound`
   - `cradle_chain_one_smooth`
   - `cradle_telescoping_rho`
3. **Self-Adjoint Retention-Time Sturm–Liouville Core Identities** (arbitrary interval `[a, b]`,
   arbitrary conductances `c : ℕ → ℝ`, arbitrary scaled stepsizes `ηt : ℕ → ℝ`):
   - `discrete_picone_identity`
   - `discrete_picone_nonneg`
   - `discrete_picone_interior_sum`
   - `sturm_wronskian_invariant` & `sturm_wronskian_const`
   - `sturm_greens_symmetry`
4. **General-$c$ Weighted-Capacity Inequality (`prop:capacity`):**
   - `strictMonoOn_mul_coth`
   - `capacity_nu_general_c`
   - `capacity_c2_and_c54_corollaries`
5. **Heavy-Ball 2D Bending Turning-Slope Induction & Discrete Telescoping:**
   - `hb_turning_slope_step`
   - `hb_turning_sigma_monotone`
   - `hb_discrete_bernoulli_telescoping`
-/

namespace HeavyBallLowerBound

open Real Finset
open scoped RealInnerProductSpace

/-! ### Section 1: Symplectic Modified Energy & Trapezoidal Residual Bound -/

/-- The symplectic modified energy $\tilde{E}(v, f, g) = \frac{1}{2}\|v\|^2 + \eta f -
    \frac{\eta}{2}\langle v, g\rangle$ on an arbitrary real inner product space `E`. -/
noncomputable def symplecticModifiedEnergy {E : Type*} [SeminormedAddCommGroup E]
    [InnerProductSpace ℝ E] (η : ℝ) (v g : E) (f : ℝ) : ℝ :=
  (1 / 2 : ℝ) * ‖v‖ ^ 2 + η * f - (η / 2 : ℝ) * ⟪v, g⟫

/-- Exact one-step identity for the symplectic modified energy under Heavy-Ball velocity update
    $v_{k+1} = \beta v_k - \eta g_k$ on any real inner product space `E`. -/
theorem symplectic_modified_energy_identity {E : Type*} [SeminormedAddCommGroup E]
    [InnerProductSpace ℝ E] (β η f₀ f₁ : ℝ) (v₀ v₁ g₀ g₁ : E)
    (hv : v₁ = β • v₀ - η • g₀) :
    symplecticModifiedEnergy η v₁ g₁ f₁ - symplecticModifiedEnergy η v₀ g₀ f₀ =
      -((1 - β ^ 2) / 2) * ‖v₀‖ ^ 2 +
        η * (f₁ - f₀ - (1 / 2 : ℝ) * ⟪g₀ + g₁, v₁⟫) +
        (η * (1 - β) / 2) * ⟪v₀, g₀⟫ := by
  unfold symplecticModifiedEnergy
  have hnorm : ‖v₁‖ ^ 2 = β ^ 2 * ‖v₀‖ ^ 2 - 2 * β * η * ⟪v₀, g₀⟫ + η ^ 2 * ‖g₀‖ ^ 2 := by
    rw [hv, norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      mul_pow, mul_pow, sq_abs, sq_abs, inner_smul_left, inner_smul_right]
    simp only [RCLike.conj_to_real]
    ring
  have hinner : ⟪g₀ + g₁, v₁⟫ = β * ⟪v₀, g₀⟫ - η * ‖g₀‖ ^ 2 + ⟪v₁, g₁⟫ := by
    rw [inner_add_left, real_inner_comm g₁ v₁]
    have h0 : ⟪g₀, v₁⟫ = β * ⟪v₀, g₀⟫ - η * ‖g₀‖ ^ 2 := by
      rw [hv, inner_sub_right, inner_smul_right, inner_smul_right, real_inner_comm g₀ v₀,
        real_inner_self_eq_norm_sq]
    linarith
  rw [hnorm, hinner]
  ring

/-- Trapezoidal residual upper bound from $1$-smooth cocoercivity:
    if $f_0 - f_1 \ge \langle g_1, -v_1\rangle + \frac{1}{2}\|g_1 - g_0\|^2$, then
    $f_1 - f_0 - \frac{1}{2}\langle g_0 + g_1, v_1\rangle \le \frac{1}{8}\|v_1\|^2 -
    \frac{1}{2}\|g_1 - g_0 - \frac{1}{2}v_1\|^2 \le \frac{1}{8}\|v_1\|^2$. -/
theorem trapezoidal_residual_le_eighth {E : Type*} [SeminormedAddCommGroup E]
    [InnerProductSpace ℝ E] (f₀ f₁ : ℝ) (v₁ g₀ g₁ : E)
    (hcoco : f₀ - f₁ ≥ ⟪g₁, -v₁⟫ + (1 / 2 : ℝ) * ‖g₁ - g₀‖ ^ 2) :
    f₁ - f₀ - (1 / 2 : ℝ) * ⟪g₀ + g₁, v₁⟫ ≤
        (1 / 8 : ℝ) * ‖v₁‖ ^ 2 - (1 / 2 : ℝ) * ‖(g₁ - g₀) - (1 / 2 : ℝ) • v₁‖ ^ 2 ∧
      (1 / 8 : ℝ) * ‖v₁‖ ^ 2 - (1 / 2 : ℝ) * ‖(g₁ - g₀) - (1 / 2 : ℝ) • v₁‖ ^ 2 ≤
        (1 / 8 : ℝ) * ‖v₁‖ ^ 2 := by
  have hsq :
      ‖(g₁ - g₀) - (1 / 2 : ℝ) • v₁‖ ^ 2 =
        ‖g₁ - g₀‖ ^ 2 - ⟪g₁ - g₀, v₁⟫ + (1 / 4 : ℝ) * ‖v₁‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2),
      inner_smul_right]
    ring
  have hinner_add : ⟪g₀ + g₁, v₁⟫ = ⟪g₀, v₁⟫ + ⟪g₁, v₁⟫ := inner_add_left g₀ g₁ v₁
  have hinner_sub : ⟪g₁ - g₀, v₁⟫ = ⟪g₁, v₁⟫ - ⟪g₀, v₁⟫ := inner_sub_left g₁ g₀ v₁
  have hinner_neg : ⟪g₁, -v₁⟫ = -⟪g₁, v₁⟫ := inner_neg_right g₁ v₁
  constructor
  · linarith
  · have hnn : 0 ≤ ‖(g₁ - g₀) - (1 / 2 : ℝ) • v₁‖ ^ 2 := sq_nonneg _
    linarith

/-- Combined one-step symplectic modified energy bound for Heavy-Ball ($\eta \ge 0$):
    when $\beta = 1$, this collapses to $\tilde{E}_1 - \tilde{E}_0 \le \frac{\eta}{8}\|v_1\|^2$. -/
theorem symplectic_energy_step_bound {E : Type*} [SeminormedAddCommGroup E]
    [InnerProductSpace ℝ E] (β η f₀ f₁ : ℝ) (v₀ v₁ g₀ g₁ : E)
    (hη : 0 ≤ η) (hv : v₁ = β • v₀ - η • g₀)
    (hcoco : f₀ - f₁ ≥ ⟪g₁, -v₁⟫ + (1 / 2 : ℝ) * ‖g₁ - g₀‖ ^ 2) :
    symplecticModifiedEnergy η v₁ g₁ f₁ - symplecticModifiedEnergy η v₀ g₀ f₀ ≤
      -((1 - β ^ 2) / 2) * ‖v₀‖ ^ 2 + (η / 8) * ‖v₁‖ ^ 2 + (η * (1 - β) / 2) * ⟪v₀, g₀⟫ := by
  rw [symplectic_modified_energy_identity β η f₀ f₁ v₀ v₁ g₀ g₁ hv]
  have htrap := trapezoidal_residual_le_eighth f₀ f₁ v₁ g₀ g₁ hcoco
  have hres : f₁ - f₀ - (1 / 2 : ℝ) * ⟪g₀ + g₁, v₁⟫ ≤ (1 / 8 : ℝ) * ‖v₁‖ ^ 2 :=
    le_trans htrap.1 htrap.2
  nlinarith

/-- Sharp bare symplectic growth-rate bound: for every $s \in (0, 1)$,
    $\frac{s(1 - s)}{1 + s} \le (\sqrt{2} - 1)^2 = 3 - 2\sqrt{2}$, with exact equality
    at $s = \sqrt{2} - 1$. -/
theorem bare_max_growth_rate_optimal :
    (∀ s : ℝ, 0 < s → s < 1 → s * (1 - s) / (1 + s) ≤ (Real.sqrt 2 - 1) ^ 2) ∧
      (Real.sqrt 2 - 1) ^ 2 = 3 - 2 * Real.sqrt 2 ∧
      (Real.sqrt 2 - 1) * (1 - (Real.sqrt 2 - 1)) / (1 + (Real.sqrt 2 - 1)) =
        (Real.sqrt 2 - 1) ^ 2 := by
  have hsq2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hsqrt_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hval : (Real.sqrt 2 - 1) ^ 2 = 3 - 2 * Real.sqrt 2 := by
    nlinarith [hsq2]
  refine ⟨?_, hval, ?_⟩
  · intro s hs0 _hs1
    rw [div_le_iff₀ (by linarith : 0 < 1 + s), hval]
    have hdiff : (3 - 2 * Real.sqrt 2) * (1 + s) - s * (1 - s) = (s - (Real.sqrt 2 - 1)) ^ 2 := by
      nlinarith [hsq2]
    nlinarith [sq_nonneg (s - (Real.sqrt 2 - 1))]
  · rw [div_eq_iff (by linarith : 1 + (Real.sqrt 2 - 1) ≠ 0), hval]
    nlinarith [hsq2]

/-! ### Section 2: Asymmetric Zero-Recoil Newton's Cradle Algebra -/

/-- Exact zero-recoil and retention-normalized gain identities for an asymmetric Newton's cradle
    bounce link with $b = 1/\sqrt{2}$ and $a = b / \sqrt{\widetilde{G}}$ ($\widetilde{G} \ge 1$).
    Also verifies that $(v_1, v_2) = (0, R\sqrt{\widetilde{G}}\,q)$ is the unique solution to the
    coupled coasting/bouncing linear system. -/
theorem cradle_zero_recoil_and_gain {R G q : ℝ} (hR : 0 < R) (hG : 1 ≤ G) :
    let b := 1 / Real.sqrt 2
    let a := b / Real.sqrt G
    b ^ 2 * R - a ^ 2 * R * G = 0 ∧
      R * (1 + G) * a * b / (a ^ 2 + b ^ 2) = R * Real.sqrt G ∧
      ∀ v₁ v₂ : ℝ, b * v₁ + a * v₂ = R * b * q → a * v₁ - b * v₂ = -G * R * a * q →
        v₁ = 0 ∧ v₂ = R * Real.sqrt G * q := by
  intro b a
  have hGpos : 0 < G := by linarith
  have hs2 : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  have hsG : Real.sqrt G ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hGpos)
  have hsq2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hsqG : Real.sqrt G ^ 2 = G := Real.sq_sqrt (le_of_lt hGpos)
  have hb_pos : 0 < b := div_pos zero_lt_one (Real.sqrt_pos.mpr (by norm_num))
  have ha_pos : 0 < a := div_pos hb_pos (Real.sqrt_pos.mpr hGpos)
  have hrecoil : b ^ 2 * R - a ^ 2 * R * G = 0 := by
    dsimp only [a, b]
    field_simp
    rw [hsqG]
    ring
  have hgain : R * (1 + G) * a * b / (a ^ 2 + b ^ 2) = R * Real.sqrt G := by
    have hden : a ^ 2 + b ^ 2 ≠ 0 := ne_of_gt (by positivity)
    rw [div_eq_iff hden]
    dsimp only [a, b]
    field_simp
    nlinarith [hsqG, hsq2]
  refine ⟨hrecoil, hgain, ?_⟩
  intro v₁ v₂ h1 h2
  have hden : a ^ 2 + b ^ 2 ≠ 0 := ne_of_gt (by positivity)
  have hv1_mul : (a ^ 2 + b ^ 2) * v₁ = (b ^ 2 * R - a ^ 2 * R * G) * q := by
    linear_combination b * h1 + a * h2
  have hv1 : v₁ = 0 := by
    rw [hrecoil, zero_mul] at hv1_mul
    exact (mul_eq_zero.mp hv1_mul).resolve_left hden
  have hv2_mul : (a ^ 2 + b ^ 2) * v₂ = R * (1 + G) * a * b * q := by
    linear_combination a * h1 - b * h2
  have hv2 : v₂ = R * Real.sqrt G * q := by
    have : v₂ = (R * (1 + G) * a * b / (a ^ 2 + b ^ 2)) * q := by
      field_simp [hden]
      linarith
    rw [this, hgain]
  exact ⟨hv1, hv2⟩

/-- Pointwise quadratic-form bound for a single asymmetric Newton's cradle link:
    if $\lambda > 0$, $0 < a \le b$, and $\mu := \lambda(a^2 + b^2) \le 1/4$, then
    $\lambda(a z_1 - b z_2)^2 \le \frac{1}{4} z_1^2 + \frac{1}{2} z_2^2$ for all $z_1, z_2 \in \mathbb{R}$. -/
theorem cradle_link_one_smooth_bound {lam a b : ℝ} (hlam : 0 < lam) (ha : 0 < a) (hab : a ≤ b)
    (hmu : lam * (a ^ 2 + b ^ 2) ≤ 1 / 4) (z₁ z₂ : ℝ) :
    lam * (a * z₁ - b * z₂) ^ 2 ≤ (1 / 4 : ℝ) * z₁ ^ 2 + (1 / 2 : ℝ) * z₂ ^ 2 := by
  have hyoung : (a * z₁ - b * z₂) ^ 2 ≤ 2 * a ^ 2 * z₁ ^ 2 + 2 * b ^ 2 * z₂ ^ 2 := by
    nlinarith [sq_nonneg (a * z₁ + b * z₂)]
  have ha2 : a ^ 2 ≤ b ^ 2 := by nlinarith
  have h1 : 2 * lam * a ^ 2 ≤ 1 / 4 := by nlinarith
  have h2 : 2 * lam * b ^ 2 ≤ 1 / 2 := by nlinarith [sq_nonneg a]
  nlinarith [sq_nonneg z₁, sq_nonneg z₂]

/-- Global $1$-smoothness quadratic-form bound for a $k$-link Asymmetric Newton's Cradle chain
    with starter $\frac{1}{4}(z_0 - z_1)^2$ and terminal $\frac{1}{2} z_{k+1}^2$:
    $Q(z) \le \sum_{i=0}^{k+1} z_i^2$ for all $z : \mathbb{N} \to \mathbb{R}$. -/
theorem cradle_chain_one_smooth (k : ℕ) (lam a b z : ℕ → ℝ)
    (hlam : ∀ i < k, 0 < lam i) (ha : ∀ i < k, 0 < a i) (hab : ∀ i < k, a i ≤ b i)
    (hmu : ∀ i < k, lam i * (a i ^ 2 + b i ^ 2) ≤ 1 / 4) :
    (1 / 4 : ℝ) * (z 0 - z 1) ^ 2 +
        (∑ i ∈ Finset.range k, lam i * (a i * z (i + 1) - b i * z (i + 2)) ^ 2) +
        (1 / 2 : ℝ) * z (k + 1) ^ 2 ≤
      ∑ i ∈ Finset.range (k + 2), z i ^ 2 := by
  have hstarter : (1 / 4 : ℝ) * (z 0 - z 1) ^ 2 ≤ (1 / 2 : ℝ) * z 0 ^ 2 + (1 / 2 : ℝ) * z 1 ^ 2 := by
    nlinarith [sq_nonneg (z 0 + z 1)]
  have hlinks :
      ∑ i ∈ Finset.range k, lam i * (a i * z (i + 1) - b i * z (i + 2)) ^ 2 ≤
        ∑ i ∈ Finset.range k, ((1 / 4 : ℝ) * z (i + 1) ^ 2 + (1 / 2 : ℝ) * z (i + 2) ^ 2) := by
    refine Finset.sum_le_sum ?_
    intro i hi
    have hik : i < k := Finset.mem_range.mp hi
    exact cradle_link_one_smooth_bound (hlam i hik) (ha i hik) (hab i hik) (hmu i hik)
      (z (i + 1)) (z (i + 2))
  have hsplit :
      ∑ i ∈ Finset.range k, ((1 / 4 : ℝ) * z (i + 1) ^ 2 + (1 / 2 : ℝ) * z (i + 2) ^ 2) =
        (1 / 4 : ℝ) * (∑ i ∈ Finset.range k, z (i + 1) ^ 2) +
          (1 / 2 : ℝ) * (∑ i ∈ Finset.range k, z (i + 2) ^ 2) := by
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
  have hsub1 : ∑ i ∈ Finset.range k, z (i + 1) ^ 2 ≤
      (∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2) := by
    rw [Finset.sum_range_succ]
    linarith [sq_nonneg (z (k + 1))]
  have hsub2 : (1 / 2 : ℝ) * z 1 ^ 2 + (1 / 2 : ℝ) * (∑ i ∈ Finset.range k, z (i + 2) ^ 2) =
      (1 / 2 : ℝ) * (∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2) := by
    rw [Finset.sum_range_succ']
    ring
  have htot : ∑ i ∈ Finset.range (k + 2), z i ^ 2 =
      z 0 ^ 2 + ∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2 := by
    rw [Finset.sum_range_succ']
    ring
  have hlast_le : z (k + 1) ^ 2 ≤ ∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2 := by
    rw [Finset.sum_range_succ]
    have hnn : 0 ≤ ∑ i ∈ Finset.range k, z (i + 1) ^ 2 :=
      Finset.sum_nonneg (fun _ _ => sq_nonneg _)
    linarith
  have htail_nn : 0 ≤ ∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2 :=
    Finset.sum_nonneg (fun _ _ => sq_nonneg _)
  -- Compare coordinate-by-coordinate:
  -- z 0^2 has coeff 1/2 ≤ 1; z 1..z k have coeff ≤ 3/4 ≤ 1; z (k+1)^2 has coeff 1/2 + 1/2 = 1.
  have hlast_split :
      (1 / 4 : ℝ) * (∑ i ∈ Finset.range k, z (i + 1) ^ 2) +
        (1 / 2 : ℝ) * z 1 ^ 2 + (1 / 2 : ℝ) * (∑ i ∈ Finset.range k, z (i + 2) ^ 2) +
        (1 / 2 : ℝ) * z (k + 1) ^ 2 ≤
      ∑ i ∈ Finset.range (k + 1), z (i + 1) ^ 2 := by
    rw [show (1 / 4 : ℝ) * (∑ i ∈ Finset.range k, z (i + 1) ^ 2) +
        (1 / 2 : ℝ) * z 1 ^ 2 + (1 / 2 : ℝ) * (∑ i ∈ Finset.range k, z (i + 2) ^ 2) +
        (1 / 2 : ℝ) * z (k + 1) ^ 2 =
        (1 / 4 : ℝ) * (∑ i ∈ Finset.range k, z (i + 1) ^ 2) +
        ((1 / 2 : ℝ) * z 1 ^ 2 + (1 / 2 : ℝ) * (∑ i ∈ Finset.range k, z (i + 2) ^ 2)) +
        (1 / 2 : ℝ) * z (k + 1) ^ 2 by ring, hsub2]
    rw [Finset.sum_range_succ (fun i => z (i + 1) ^ 2) k]
    have hnn : 0 ≤ ∑ i ∈ Finset.range k, z (i + 1) ^ 2 :=
      Finset.sum_nonneg (fun _ _ => sq_nonneg _)
    linarith [sq_nonneg (z (k + 1))]
  rw [htot]
  linarith [sq_nonneg (z 0)]

/-- Retention product $R_{\tau, t} = \prod_{s = \tau + 1}^{t} \beta_s$. -/
def retentionFactor (β : ℕ → ℝ) (τ t : ℕ) : ℝ :=
  ∏ s ∈ Finset.Ioc τ t, β s

/-- Remaining-displacement retention ratio $\rho_{\tau, t} = \frac{m_t}{m_\tau}\prod_{s=\tau+1}^t \beta_s$. -/
noncomputable def rhoFactor (m β : ℕ → ℝ) (τ t : ℕ) : ℝ :=
  (m t / m τ) * retentionFactor β τ t

/-- Exact two-step and $k$-step multiplicative telescoping of $\rho_{\tau, t}$. -/
theorem cradle_telescoping_rho (m β : ℕ → ℝ) :
    (∀ τ s t : ℕ, τ ≤ s → s ≤ t → m s ≠ 0 →
      rhoFactor m β τ s * rhoFactor m β s t = rhoFactor m β τ t) ∧
    (∀ (k : ℕ) (idx : ℕ → ℕ), Monotone idx → (∀ i ≤ k, m (idx i) ≠ 0) →
      ∏ i ∈ Finset.range k, rhoFactor m β (idx i) (idx (i + 1)) =
        rhoFactor m β (idx 0) (idx k)) := by
  have htwo : ∀ τ s t : ℕ, τ ≤ s → s ≤ t → m s ≠ 0 →
      rhoFactor m β τ s * rhoFactor m β s t = rhoFactor m β τ t := by
    intro τ s t hτs hst hms
    unfold rhoFactor retentionFactor
    have hunion : Finset.Ioc τ s ∪ Finset.Ioc s t = Finset.Ioc τ t := by
      ext x
      simp only [Finset.mem_union, Finset.mem_Ioc]
      omega
    have hdisj : Disjoint (Finset.Ioc τ s) (Finset.Ioc s t) := by
      rw [Finset.disjoint_left]
      intro x hx1 hx2
      simp only [Finset.mem_Ioc] at hx1 hx2
      omega
    have hprod :
        (∏ x ∈ Finset.Ioc τ s, β x) * (∏ x ∈ Finset.Ioc s t, β x) =
          ∏ x ∈ Finset.Ioc τ t, β x := by
      rw [← Finset.prod_union hdisj, hunion]
    have hratio : (m s / m τ) * (m t / m s) = m t / m τ := by
      field_simp [hms]
    calc
      (m s / m τ) * (∏ x ∈ Finset.Ioc τ s, β x) *
          ((m t / m s) * (∏ x ∈ Finset.Ioc s t, β x))
        = ((m s / m τ) * (m t / m s)) *
            ((∏ x ∈ Finset.Ioc τ s, β x) * (∏ x ∈ Finset.Ioc s t, β x)) := by ring
      _ = (m t / m τ) * (∏ x ∈ Finset.Ioc τ t, β x) := by rw [hratio, hprod]
  refine ⟨htwo, ?_⟩
  intro k idx hmono hm
  induction k with
  | zero =>
    simp only [Finset.range_zero, Finset.prod_empty, rhoFactor, retentionFactor,
      Finset.Ioc_eq_empty_of_le (le_refl _), Finset.prod_empty, mul_one]
    exact (div_self (hm 0 (le_refl 0))).symm
  | succ k ih =>
    rw [Finset.prod_range_succ, ih (fun i hi => hm i (Nat.le_succ_of_le hi))]
    exact htwo (idx 0) (idx k) (idx (k + 1)) (hmono (Nat.zero_le k))
      (hmono (Nat.le_succ k)) (hm k (Nat.le_succ k))

/-! ### Section 3: Self-Adjoint Retention-Time Sturm–Liouville Core Identities -/

/-- Exact **Discrete Picone Identity** for any self-adjoint Sturm–Liouville difference equation
    $c_s(u_{s+1} - u_s) - c_{s-1}(u_s - u_{s-1}) = -\mu \tilde\eta_s u_s$ on $\{a+1, \dots, b-1\}$
    with $u_s \neq 0$ on $\{a+1, \dots, b-1\}$ and any test vector $w$ with $w_a = w_b = 0$. -/
theorem discrete_picone_identity {a b : ℕ} (hab : a + 2 ≤ b) (μ : ℝ)
    (c ηt u w : ℕ → ℝ)
    (h_eq : ∀ s ∈ Finset.Icc (a + 1) (b - 1),
      c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hu : ∀ s ∈ Finset.Icc (a + 1) (b - 1), u s ≠ 0)
    (hwa : w a = 0) (hwb : w b = 0) :
    (∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2) -
        μ * (∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2) =
      (∑ s ∈ Finset.Icc (a + 1) (b - 2),
        c s * u s * u (s + 1) * (w (s + 1) / u (s + 1) - w s / u s) ^ 2) +
        c a * (u a / u (a + 1)) * w (a + 1) ^ 2 +
        c (b - 1) * (u b / u (b - 1)) * w (b - 1) ^ 2 := by
  have hb1 : b - 1 + 1 = b := by omega
  -- Rewrite `-μ * ∑ ηt s * w s^2` using the self-adjoint equation at each interior node.
  have hpot :
      -(μ * ∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2) =
        (∑ s ∈ Finset.Icc (a + 1) (b - 1), c s * (u (s + 1) / u s - 1) * w s ^ 2) +
        (∑ s ∈ Finset.Icc (a + 1) (b - 1), c (s - 1) * (u (s - 1) / u s - 1) * w s ^ 2) := by
    rw [Finset.mul_sum, ← Finset.sum_neg_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl ?_
    intro s hs
    have hus : u s ≠ 0 := hu s hs
    have heq := h_eq s hs
    field_simp [hus]
    linear_combination -w s ^ 2 * heq
  -- Split edge energy sum into s = a, interior s ∈ [a+1, b-2], and s = b-1.
  have hedge :
      ∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2 =
        c a * w (a + 1) ^ 2 +
        (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (w (s + 1) - w s) ^ 2) +
        c (b - 1) * w (b - 1) ^ 2 := by
    have hsplit1 : Finset.Icc a (b - 1) = insert a (Finset.Icc (a + 1) (b - 1)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have ha_not : a ∉ Finset.Icc (a + 1) (b - 1) := by simp
    have hsplit2 : Finset.Icc (a + 1) (b - 1) = insert (b - 1) (Finset.Icc (a + 1) (b - 2)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have hb_not : b - 1 ∉ Finset.Icc (a + 1) (b - 2) := by simp; omega
    rw [hsplit1, Finset.sum_insert ha_not, hsplit2, Finset.sum_insert hb_not, hwa, hb1, hwb]
    ring
  -- Split the first potential sum at its right endpoint s = b - 1.
  have hpot1 :
      ∑ s ∈ Finset.Icc (a + 1) (b - 1), c s * (u (s + 1) / u s - 1) * w s ^ 2 =
        (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u (s + 1) / u s - 1) * w s ^ 2) +
        c (b - 1) * (u b / u (b - 1) - 1) * w (b - 1) ^ 2 := by
    have hsplit2 : Finset.Icc (a + 1) (b - 1) = insert (b - 1) (Finset.Icc (a + 1) (b - 2)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have hb_not : b - 1 ∉ Finset.Icc (a + 1) (b - 2) := by simp; omega
    rw [hsplit2, Finset.sum_insert hb_not, hb1]
    ring
  -- Split the second potential sum at its left endpoint s = a + 1 and shift s ↦ s + 1.
  have hpot2 :
      ∑ s ∈ Finset.Icc (a + 1) (b - 1), c (s - 1) * (u (s - 1) / u s - 1) * w s ^ 2 =
        c a * (u a / u (a + 1) - 1) * w (a + 1) ^ 2 +
        (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u s / u (s + 1) - 1) * w (s + 1) ^ 2) := by
    have hsplit1 : Finset.Icc (a + 1) (b - 1) = insert (a + 1) (Finset.Icc (a + 2) (b - 1)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have ha1_not : a + 1 ∉ Finset.Icc (a + 2) (b - 1) := by simp
    rw [hsplit1, Finset.sum_insert ha1_not]
    simp only [Nat.add_sub_cancel]
    congr 1
    refine Finset.sum_bij (fun s _ => s - 1) ?_ ?_ ?_ ?_
    · intro s hs
      simp only [Finset.mem_Icc] at hs ⊢
      omega
    · intro s₁ hs₁ s₂ hs₂ h
      simp only [Finset.mem_Icc] at hs₁ hs₂
      omega
    · intro t ht
      refine ⟨t + 1, ?_, Nat.add_sub_cancel t 1⟩
      simp only [Finset.mem_Icc] at ht ⊢
      omega
    · intro s hs
      simp only [Finset.mem_Icc] at hs
      have hss : s - 1 + 1 = s := by omega
      rw [hss]
  -- Combine interior sums term-by-term into exact Picone squares.
  have hmid :
      (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (w (s + 1) - w s) ^ 2) +
        (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u (s + 1) / u s - 1) * w s ^ 2) +
        (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u s / u (s + 1) - 1) * w (s + 1) ^ 2) =
      ∑ s ∈ Finset.Icc (a + 1) (b - 2),
        c s * u s * u (s + 1) * (w (s + 1) / u (s + 1) - w s / u s) ^ 2 := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl ?_
    intro s hs
    simp only [Finset.mem_Icc] at hs
    have hus : u s ≠ 0 := hu s (Finset.mem_Icc.mpr ⟨hs.1, by omega⟩)
    have hus1 : u (s + 1) ≠ 0 := hu (s + 1) (Finset.mem_Icc.mpr ⟨by omega, by omega⟩)
    field_simp [hus, hus1]
    ring
  calc
    (∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2) -
        μ * (∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2)
      = (∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2) +
          (-(μ * ∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2)) := by ring
    _ = (c a * w (a + 1) ^ 2 +
          (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (w (s + 1) - w s) ^ 2) +
          c (b - 1) * w (b - 1) ^ 2) +
          (((∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u (s + 1) / u s - 1) * w s ^ 2) +
            c (b - 1) * (u b / u (b - 1) - 1) * w (b - 1) ^ 2) +
           (c a * (u a / u (a + 1) - 1) * w (a + 1) ^ 2 +
            (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u s / u (s + 1) - 1) * w (s + 1) ^ 2))) := by
        rw [hedge, hpot, hpot1, hpot2]
    _ = ((∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (w (s + 1) - w s) ^ 2) +
          (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u (s + 1) / u s - 1) * w s ^ 2) +
          (∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (u s / u (s + 1) - 1) * w (s + 1) ^ 2)) +
          c a * (u a / u (a + 1)) * w (a + 1) ^ 2 +
          c (b - 1) * (u b / u (b - 1)) * w (b - 1) ^ 2 := by ring
    _ = (∑ s ∈ Finset.Icc (a + 1) (b - 2),
          c s * u s * u (s + 1) * (w (s + 1) / u (s + 1) - w s / u s) ^ 2) +
          c a * (u a / u (a + 1)) * w (a + 1) ^ 2 +
          c (b - 1) * (u b / u (b - 1)) * w (b - 1) ^ 2 := by rw [hmid]

/-- Nonnegativity corollary of the Discrete Picone Identity: if $c_s \ge 0$, $u_s > 0$ on
    $\{a+1, \dots, b-1\}$, and $u_a \ge 0, u_b \ge 0$, then the Dirichlet–Rayleigh quadratic form
    is nonnegative for every $w$ vanishing at $a$ and $b$. -/
theorem discrete_picone_nonneg {a b : ℕ} (hab : a + 2 ≤ b) (μ : ℝ)
    (c ηt u w : ℕ → ℝ)
    (h_eq : ∀ s ∈ Finset.Icc (a + 1) (b - 1),
      c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hc : ∀ s ∈ Finset.Icc a (b - 1), 0 ≤ c s)
    (hu : ∀ s ∈ Finset.Icc (a + 1) (b - 1), 0 < u s)
    (hua : 0 ≤ u a) (hub : 0 ≤ u b)
    (hwa : w a = 0) (hwb : w b = 0) :
    0 ≤ (∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2) -
        μ * (∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2) := by
  rw [discrete_picone_identity hab μ c ηt u w h_eq (fun s hs => ne_of_gt (hu s hs)) hwa hwb]
  have hsum_nn : 0 ≤ ∑ s ∈ Finset.Icc (a + 1) (b - 2),
      c s * u s * u (s + 1) * (w (s + 1) / u (s + 1) - w s / u s) ^ 2 := by
    refine Finset.sum_nonneg ?_
    intro s hs
    simp only [Finset.mem_Icc] at hs
    have hcs := hc s (Finset.mem_Icc.mpr ⟨by omega, by omega⟩)
    have hus := le_of_lt (hu s (Finset.mem_Icc.mpr ⟨hs.1, by omega⟩))
    have hus1 := le_of_lt (hu (s + 1) (Finset.mem_Icc.mpr ⟨by omega, by omega⟩))
    positivity
  have hca := hc a (Finset.mem_Icc.mpr ⟨le_refl a, by omega⟩)
  have hcb := hc (b - 1) (Finset.mem_Icc.mpr ⟨by omega, le_refl (b - 1)⟩)
  have hua1 := hu (a + 1) (Finset.mem_Icc.mpr ⟨le_refl _, by omega⟩)
  have hub1 := hu (b - 1) (Finset.mem_Icc.mpr ⟨by omega, le_refl _⟩)
  have hleft_nn : 0 ≤ c a * (u a / u (a + 1)) * w (a + 1) ^ 2 := by positivity
  have hright_nn : 0 ≤ c (b - 1) * (u b / u (b - 1)) * w (b - 1) ^ 2 := by positivity
  linarith

/-- One-step interior sum bound (Eq. (eq:picone_sum) of Lemma 3.1): if a positive solution $u$ exists on $\{a+1,\dots,b-1\}$
    with $u_a, u_b \ge 0$, then testing with $w = \mathbf{1}_{(a, b)}$ gives
    $\mu \sum_{s=a+1}^{b-1} \tilde\eta_s \le c_a + c_{b-1}$. -/
theorem discrete_picone_interior_sum {a b : ℕ} (hab : a + 2 ≤ b) (μ : ℝ)
    (c ηt u : ℕ → ℝ)
    (h_eq : ∀ s ∈ Finset.Icc (a + 1) (b - 1),
      c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hc : ∀ s ∈ Finset.Icc a (b - 1), 0 ≤ c s)
    (hu : ∀ s ∈ Finset.Icc (a + 1) (b - 1), 0 < u s)
    (hua : 0 ≤ u a) (hub : 0 ≤ u b) :
    μ * (∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s) ≤ c a + c (b - 1) := by
  let w : ℕ → ℝ := fun s => if a < s ∧ s < b then 1 else 0
  have hwa : w a = 0 := by simp [w]
  have hwb : w b = 0 := by simp [w]
  have hnn := discrete_picone_nonneg hab μ c ηt u w h_eq hc hu hua hub hwa hwb
  have hpot : ∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s * w s ^ 2 =
      ∑ s ∈ Finset.Icc (a + 1) (b - 1), ηt s := by
    refine Finset.sum_congr rfl ?_
    intro s hs
    simp only [Finset.mem_Icc] at hs
    have hws : w s = 1 := by simp [w]; omega
    rw [hws]
    ring
  have hedge : ∑ s ∈ Finset.Icc a (b - 1), c s * (w (s + 1) - w s) ^ 2 = c a + c (b - 1) := by
    have hsplit1 : Finset.Icc a (b - 1) = insert a (Finset.Icc (a + 1) (b - 1)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have ha_not : a ∉ Finset.Icc (a + 1) (b - 1) := by simp
    have hsplit2 : Finset.Icc (a + 1) (b - 1) = insert (b - 1) (Finset.Icc (a + 1) (b - 2)) := by
      ext x; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have hb_not : b - 1 ∉ Finset.Icc (a + 1) (b - 2) := by simp; omega
    have hzero : ∑ s ∈ Finset.Icc (a + 1) (b - 2), c s * (w (s + 1) - w s) ^ 2 = 0 := by
      refine Finset.sum_eq_zero ?_
      intro s hs
      simp only [Finset.mem_Icc] at hs
      have h1 : w (s + 1) = 1 := by simp [w]; omega
      have h2 : w s = 1 := by simp [w]; omega
      rw [h1, h2]
      ring
    have hwa1 : w (a + 1) = 1 := by simp [w]; omega
    have hwb1 : w (b - 1) = 1 := by simp [w]; omega
    have hb1 : b - 1 + 1 = b := by omega
    rw [hsplit1, Finset.sum_insert ha_not, hsplit2, Finset.sum_insert hb_not, hzero,
      hwa, hwa1, hb1, hwb, hwb1]
    ring
  rw [hpot, hedge] at hnn
  linarith

/-- Discrete Sturm–Liouville Wronskian $W_s(u, v) = c_s (u_s v_{s+1} - u_{s+1} v_s)$. -/
def sturmWronskian (c u v : ℕ → ℝ) (s : ℕ) : ℝ :=
  c s * (u s * v (s + 1) - u (s + 1) * v s)

/-- Exact one-step Wronskian invariance for any two solutions $u, v$ of the self-adjoint
    Sturm–Liouville difference equation at node $s \ge 1$. -/
theorem sturm_wronskian_invariant {s : ℕ} (hs : 1 ≤ s) (μ : ℝ) (c ηt u v : ℕ → ℝ)
    (hu : c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hv : c s * (v (s + 1) - v s) - c (s - 1) * (v s - v (s - 1)) = -(μ * ηt s * v s)) :
    sturmWronskian c u v s = sturmWronskian c u v (s - 1) := by
  unfold sturmWronskian
  have hs1 : s - 1 + 1 = s := by omega
  rw [hs1]
  linear_combination u s * hv - v s * hu

/-- Interval constancy of the discrete Wronskian: if $u, v$ solve the self-adjoint equation on
    $\{a + 1, \dots, b\}$, then $W_b(u, v) = W_a(u, v)$. -/
theorem sturm_wronskian_const {a b : ℕ} (hab : a ≤ b) (μ : ℝ) (c ηt u v : ℕ → ℝ)
    (hu : ∀ s ∈ Finset.Icc (a + 1) b,
      c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hv : ∀ s ∈ Finset.Icc (a + 1) b,
      c s * (v (s + 1) - v s) - c (s - 1) * (v s - v (s - 1)) = -(μ * ηt s * v s)) :
    sturmWronskian c u v b = sturmWronskian c u v a := by
  induction b with
  | zero =>
    have ha : a = 0 := by omega
    rw [ha]
  | succ k ih =>
    by_cases hak : a = k + 1
    · rw [hak]
    · have hle : a ≤ k := by omega
      have hmem : k + 1 ∈ Finset.Icc (a + 1) (k + 1) := Finset.mem_Icc.mpr ⟨by omega, le_refl _⟩
      have hstep := sturm_wronskian_invariant (by omega : 1 ≤ k + 1) μ c ηt u v
        (hu (k + 1) hmem) (hv (k + 1) hmem)
      simp only [Nat.add_sub_cancel] at hstep
      rw [hstep]
      exact ih hle
        (fun s hs => hu s (Finset.mem_Icc.mpr ⟨(Finset.mem_Icc.mp hs).1,
          Nat.le_succ_of_le (Finset.mem_Icc.mp hs).2⟩))
        (fun s hs => hv s (Finset.mem_Icc.mpr ⟨(Finset.mem_Icc.mp hs).1,
          Nat.le_succ_of_le (Finset.mem_Icc.mp hs).2⟩))

/-- **Exact Green's Symmetry** ($\hat{u}^{(\tau)}_j = \hat{y}_\tau$):
    for any $\tau < j$, if $u$ is the forward normalized bounce from $\tau$
    ($u_\tau = 0, c_\tau u_{\tau+1} = 1$) and $y$ is the backward normalized bounce from $j$
    ($y_j = 0, c_{j-1} y_{j-1} = 1$) solving the self-adjoint equation on $\{\tau+1,\dots,j-1\}$,
    then $u_j = y_\tau$. -/
theorem sturm_greens_symmetry {τ j : ℕ} (hτj : τ < j) (μ : ℝ) (c ηt u y : ℕ → ℝ)
    (hu_eq : ∀ s ∈ Finset.Icc (τ + 1) (j - 1),
      c s * (u (s + 1) - u s) - c (s - 1) * (u s - u (s - 1)) = -(μ * ηt s * u s))
    (hy_eq : ∀ s ∈ Finset.Icc (τ + 1) (j - 1),
      c s * (y (s + 1) - y s) - c (s - 1) * (y s - y (s - 1)) = -(μ * ηt s * y s))
    (hu0 : u τ = 0) (hu1 : c τ * u (τ + 1) = 1)
    (hy0 : y j = 0) (hy1 : c (j - 1) * y (j - 1) = 1) :
    u j = y τ := by
  have hconst := sturm_wronskian_const (by omega : τ ≤ j - 1) μ c ηt u y hu_eq hy_eq
  unfold sturmWronskian at hconst
  have hj1 : j - 1 + 1 = j := by omega
  rw [hj1, hu0, hy0] at hconst
  linear_combination -hconst + y τ * hu1 - u j * hy1

/-! ### Section 4: Sharp General-$c$ Capacity Inequality (`lem:capacity`) -/

/-- The capacity exponent $\nu(c) = \frac{\log 2}{\log(1 + \sqrt{1 + c})}$. -/
noncomputable def capacityNu (c : ℝ) : ℝ :=
  Real.log 2 / Real.log (1 + Real.sqrt (1 + c))

/-- Elementary hyperbolic bound $\sinh v > v$ for all $v > 0$. -/
private lemma lt_sinh_of_pos {v : ℝ} (hv : 0 < v) : v < Real.sinh v := by
  let g : ℝ → ℝ := fun t => Real.sinh t - t
  have hderiv : ∀ t ∈ Set.Ioi (0 : ℝ), 0 < deriv g t := by
    intro t ht
    have hgt : HasDerivAt g (Real.cosh t - 1) t :=
      (Real.hasDerivAt_sinh t).sub (hasDerivAt_id t)
    rw [hgt.deriv]
    have hexp : Real.exp t ≠ 1 := ne_of_gt (Real.one_lt_exp_iff.mpr ht)
    have hsq : 0 < (Real.exp t - 1) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hexp)
    have hcosh : Real.cosh t - 1 = (Real.exp t - 1) ^ 2 / (2 * Real.exp t) := by
      rw [Real.cosh_eq, Real.exp_neg]
      have hepos : Real.exp t ≠ 0 := ne_of_gt (Real.exp_pos t)
      field_simp [hepos]
      ring
    rw [hcosh]
    positivity
  have hcont : ContinuousOn g (Set.Ici 0) :=
    (Real.continuous_sinh.sub continuous_id).continuousOn
  have hmono : StrictMonoOn g (Set.Ici 0) := by
    refine strictMonoOn_of_deriv_pos (convex_Ici 0) hcont ?_
    simpa [interior_Ici] using hderiv
  have hlt := hmono (Set.self_mem_Ici) (le_of_lt hv) hv
  simpa [g] using hlt

/-- Strict monotonicity of $u \mapsto u \coth u = \frac{u \cosh u}{\sinh u}$ on $(0, \infty)$,
    proved directly via its derivative $\frac{\sinh(2u)/2 - u}{\sinh^2 u} > 0$. -/
theorem strictMonoOn_mul_coth :
    StrictMonoOn (fun u : ℝ => u * Real.cosh u / Real.sinh u) (Set.Ioi 0) := by
  let f : ℝ → ℝ := fun u => u * Real.cosh u / Real.sinh u
  have hsinh_pos : ∀ u ∈ Set.Ioi (0 : ℝ), 0 < Real.sinh u := fun u hu => Real.sinh_pos_iff.mpr hu
  have hcont : ContinuousOn f (Set.Ioi 0) := by
    refine ContinuousOn.div ?_ Real.continuous_sinh.continuousOn
      (fun u hu => ne_of_gt (hsinh_pos u hu))
    exact continuousOn_id.mul Real.continuous_cosh.continuousOn
  refine strictMonoOn_of_deriv_pos (convex_Ioi 0) hcont ?_
  intro u hu
  rw [interior_Ioi] at hu
  have hs_pos : 0 < Real.sinh u := hsinh_pos u hu
  have hs_ne : Real.sinh u ≠ 0 := ne_of_gt hs_pos
  have hnum : HasDerivAt (fun t => t * Real.cosh t) (1 * Real.cosh u + u * Real.sinh u) u :=
    (hasDerivAt_id u).mul (Real.hasDerivAt_cosh u)
  have hf : HasDerivAt f
      (((1 * Real.cosh u + u * Real.sinh u) * Real.sinh u -
        (u * Real.cosh u) * Real.cosh u) / Real.sinh u ^ 2) u :=
    hnum.div (Real.hasDerivAt_sinh u) hs_ne
  rw [hf.deriv]
  have hiden :
      (1 * Real.cosh u + u * Real.sinh u) * Real.sinh u - (u * Real.cosh u) * Real.cosh u =
        Real.sinh (2 * u) / 2 - u := by
    have hcs := Real.cosh_sq_sub_sinh_sq u
    have hs2 := Real.sinh_two_mul u
    linear_combination -u * hcs - (1 / 2 : ℝ) * hs2
  rw [hiden]
  have hu_pos : 0 < u := Set.mem_Ioi.mp hu
  have hlt : 2 * u < Real.sinh (2 * u) := lt_sinh_of_pos (by linarith : 0 < 2 * u)
  exact div_pos (by linarith) (sq_pos_of_pos hs_pos)

/-- Helper: for any $c > 0$, $0 < \nu(c) < 1$. -/
private lemma capacityNu_mem_Ioo {c : ℝ} (hc : 0 < c) :
    0 < capacityNu c ∧ capacityNu c < 1 := by
  unfold capacityNu
  have hsq_gt : 1 < Real.sqrt (1 + c) := by
    rw [Real.lt_sqrt (by norm_num)]
    linarith
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog_gt : Real.log 2 < Real.log (1 + Real.sqrt (1 + c)) :=
    Real.log_lt_log (by norm_num) (by linarith)
  exact ⟨div_pos hlog2 (lt_trans hlog2 hlog_gt), (div_lt_one (lt_trans hlog2 hlog_gt)).mpr hlog_gt⟩

/-- **Sharp General-$c$ Capacity Inequality (`lem:capacity`):**
    For every $c > 0$, setting $\nu = \frac{\log 2}{\log(1 + \sqrt{1 + c})}$, every $x, y > 0$
    satisfies
    $$\left(\frac{x + y + \sqrt{(x + y)^2 + 4 c x y}}{2}\right)^\nu \;\le\; x^\nu + y^\nu.$$ -/
theorem capacity_nu_general_c {c : ℝ} (hc : 0 < c) {x y : ℝ} (hx : 0 < x) (hy : 0 < y) :
    ((x + y + Real.sqrt ((x + y) ^ 2 + 4 * c * x * y)) / 2) ^ capacityNu c ≤
      x ^ capacityNu c + y ^ capacityNu c := by
  set ν := capacityNu c with hν_def
  obtain ⟨hν0, hν1⟩ := capacityNu_mem_Ioo hc
  -- Step 1: Prove the normalized hyperbolic inequality w(s) ≤ 0 for all s ≥ 0.
  let z : ℝ → ℝ := fun s => Real.cosh s + Real.sqrt (Real.sinh s ^ 2 + (1 + c))
  let w : ℝ → ℝ := fun s => ν * Real.log (z s) - Real.log (2 * Real.cosh (ν * s))
  let h : ℝ → ℝ := fun s => Real.sinh s / Real.sinh (ν * s)
  have hz_pos : ∀ s : ℝ, 0 < z s := fun s => by
    dsimp only [z]
    have hc_pos : 0 < Real.cosh s := Real.cosh_pos s
    have hs_nn : 0 ≤ Real.sqrt (Real.sinh s ^ 2 + (1 + c)) := Real.sqrt_nonneg _
    linarith
  have hrad_pos : ∀ s : ℝ, 0 < Real.sinh s ^ 2 + (1 + c) := fun s => by
    nlinarith [sq_nonneg (Real.sinh s)]
  have hcosh_pos : ∀ s : ℝ, 0 < 2 * Real.cosh (ν * s) := fun s => by
    have := Real.cosh_pos (ν * s)
    linarith
  have hw0 : w 0 = 0 := by
    dsimp only [w, z]
    simp only [Real.cosh_zero, Real.sinh_zero, mul_zero, zero_pow (by norm_num : 2 ≠ 0),
      zero_add, mul_one]
    have hlog_ne : Real.log (1 + Real.sqrt (1 + c)) ≠ 0 := by
      have hsq_gt : 1 < Real.sqrt (1 + c) := by
        rw [Real.lt_sqrt (by norm_num)]; linarith
      exact ne_of_gt (Real.log_pos (by linarith))
    rw [hν_def, capacityNu, div_mul_cancel₀ _ hlog_ne, sub_self]
  -- Exact derivative of w(s).
  have hw_deriv : ∀ s : ℝ, HasDerivAt w
      (ν * (Real.sinh s / Real.sqrt (Real.sinh s ^ 2 + (1 + c)) -
        Real.sinh (ν * s) / Real.cosh (ν * s))) s := by
    intro s
    have hrad : HasDerivAt (fun t => Real.sinh t ^ 2 + (1 + c))
        (2 * Real.sinh s * Real.cosh s) s := by
      have h1 : HasDerivAt (fun t => Real.sinh t ^ 2) (2 * Real.sinh s ^ (2 - 1) * Real.cosh s) s :=
        (Real.hasDerivAt_sinh s).pow 2
      simpa [pow_one] using h1.add_const (1 + c)
    have hsqrt : HasDerivAt (fun t => Real.sqrt (Real.sinh t ^ 2 + (1 + c)))
        (Real.sinh s * Real.cosh s / Real.sqrt (Real.sinh s ^ 2 + (1 + c))) s := by
      have h0 := hrad.rpow_const (p := (1 / 2 : ℝ)) (Or.inl (ne_of_gt (hrad_pos s)))
      have hfun : (fun t => Real.sqrt (Real.sinh t ^ 2 + (1 + c))) =
          (fun t => (Real.sinh t ^ 2 + (1 + c)) ^ (1 / 2 : ℝ)) := by
        funext t; exact Real.sqrt_eq_rpow _
      rw [hfun]
      convert h0 using 1
      have hr_pos : 0 < Real.sinh s ^ 2 + (1 + c) := hrad_pos s
      have hr_ne : Real.sqrt (Real.sinh s ^ 2 + (1 + c)) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hr_pos)
      rw [show (1 / 2 : ℝ) - 1 = -(1 / 2 : ℝ) by norm_num, Real.rpow_neg (le_of_lt hr_pos),
        ← Real.sqrt_eq_rpow]
      field_simp [hr_ne]
    have hz_d : HasDerivAt z
        (Real.sinh s * z s / Real.sqrt (Real.sinh s ^ 2 + (1 + c))) s := by
      have h0 := (Real.hasDerivAt_cosh s).add hsqrt
      convert h0 using 1
      dsimp only [z]
      have hr_ne : Real.sqrt (Real.sinh s ^ 2 + (1 + c)) ≠ 0 :=
        ne_of_gt (Real.sqrt_pos.mpr (hrad_pos s))
      field_simp [hr_ne]
      ring
    have hlogz : HasDerivAt (fun t => ν * Real.log (z t))
        (ν * (Real.sinh s / Real.sqrt (Real.sinh s ^ 2 + (1 + c)))) s := by
      have h0 := (hz_d.log (ne_of_gt (hz_pos s))).const_mul ν
      convert h0 using 1
      have hzne : z s ≠ 0 := ne_of_gt (hz_pos s)
      field_simp [hzne]
    have hlin : HasDerivAt (fun t => ν * t) ν s := by
      simpa using (hasDerivAt_id s).const_mul ν
    have h2c : HasDerivAt (fun t => 2 * Real.cosh (ν * t))
        (2 * (Real.sinh (ν * s) * ν)) s :=
      ((Real.hasDerivAt_cosh (ν * s)).comp s hlin).const_mul 2
    have hlogc : HasDerivAt (fun t => Real.log (2 * Real.cosh (ν * t)))
        (ν * (Real.sinh (ν * s) / Real.cosh (ν * s))) s := by
      have h0 := h2c.log (ne_of_gt (hcosh_pos s))
      convert h0 using 1
      have hcne : Real.cosh (ν * s) ≠ 0 := ne_of_gt (Real.cosh_pos (ν * s))
      field_simp [hcne]
    convert hlogz.sub hlogc using 1
    ring
  have hw_cont : Continuous w :=
    continuous_iff_continuousAt.mpr (fun s => (hw_deriv s).continuousAt)
  -- Strict monotonicity of h(s) = sinh(s) / sinh(ν s) on (0, ∞).
  have hh_mono : StrictMonoOn h (Set.Ioi 0) := by
    have hcont_h : ContinuousOn h (Set.Ioi 0) := by
      refine ContinuousOn.div Real.continuous_sinh.continuousOn
        (Real.continuous_sinh.comp (continuous_const.mul continuous_id)).continuousOn ?_
      intro s hs
      exact ne_of_gt (Real.sinh_pos_iff.mpr (mul_pos hν0 hs))
    refine strictMonoOn_of_deriv_pos (convex_Ioi 0) hcont_h ?_
    intro s hs
    rw [interior_Ioi] at hs
    have hνs_pos : 0 < ν * s := mul_pos hν0 hs
    have hνs_lt : ν * s < s := by nlinarith
    have hsh_pos : 0 < Real.sinh s := Real.sinh_pos_iff.mpr hs
    have hshν_pos : 0 < Real.sinh (ν * s) := Real.sinh_pos_iff.mpr hνs_pos
    have hden_d : HasDerivAt (fun t => Real.sinh (ν * t)) (Real.cosh (ν * s) * ν) s := by
      have hlin : HasDerivAt (fun t => ν * t) ν s := by
        simpa using (hasDerivAt_id s).const_mul ν
      exact (Real.hasDerivAt_sinh (ν * s)).comp s hlin
    have hh_d : HasDerivAt h
        ((Real.cosh s * Real.sinh (ν * s) - Real.sinh s * (Real.cosh (ν * s) * ν)) /
          Real.sinh (ν * s) ^ 2) s :=
      (Real.hasDerivAt_sinh s).div hden_d (ne_of_gt hshν_pos)
    rw [hh_d.deriv]
    have hcoth : (ν * s) * Real.cosh (ν * s) / Real.sinh (ν * s) <
        s * Real.cosh s / Real.sinh s :=
      strictMonoOn_mul_coth hνs_pos hs hνs_lt
    have hnum_pos : 0 < Real.cosh s * Real.sinh (ν * s) - Real.sinh s * (Real.cosh (ν * s) * ν) := by
      have h1 : (ν * s) * Real.cosh (ν * s) * Real.sinh s <
          s * Real.cosh s * Real.sinh (ν * s) := by
        rwa [div_lt_div_iff₀ hshν_pos hsh_pos] at hcoth
      nlinarith
    exact div_pos hnum_pos (sq_pos_of_pos hshν_pos)
  -- Sign equivalence between w'(s) and h(s) - √(1 + c) for s > 0.
  have hsign_le : ∀ s > 0, h s ≤ Real.sqrt (1 + c) → deriv w s ≤ 0 := by
    intro s hs hle
    rw [(hw_deriv s).deriv]
    have hsh_pos : 0 < Real.sinh s := Real.sinh_pos_iff.mpr hs
    have hshν_pos : 0 < Real.sinh (ν * s) := Real.sinh_pos_iff.mpr (mul_pos hν0 hs)
    have hchν_pos : 0 < Real.cosh (ν * s) := Real.cosh_pos (ν * s)
    have hrad_s : 0 < Real.sqrt (Real.sinh s ^ 2 + (1 + c)) := Real.sqrt_pos.mpr (hrad_pos s)
    have hsq1 : Real.sinh s ≤ Real.sqrt (1 + c) * Real.sinh (ν * s) :=
      (div_le_iff₀ hshν_pos).mp hle
    have hsq2 : Real.sinh s ^ 2 ≤ (1 + c) * Real.sinh (ν * s) ^ 2 := by
      have hmul : Real.sinh s ^ 2 ≤ (Real.sqrt (1 + c) * Real.sinh (ν * s)) ^ 2 :=
        sq_le_sq' (by nlinarith) hsq1
      rw [mul_pow, Real.sq_sqrt (by linarith)] at hmul
      exact hmul
    have hch_sq : Real.cosh (ν * s) ^ 2 = Real.sinh (ν * s) ^ 2 + 1 := by
      linarith [Real.cosh_sq_sub_sinh_sq (ν * s)]
    have hcross_sq :
        (Real.sinh s * Real.cosh (ν * s)) ^ 2 ≤
          (Real.sinh (ν * s) * Real.sqrt (Real.sinh s ^ 2 + (1 + c))) ^ 2 := by
      rw [mul_pow, mul_pow, hch_sq, Real.sq_sqrt (le_of_lt (hrad_pos s))]
      nlinarith
    have hcross :
        Real.sinh s * Real.cosh (ν * s) ≤
          Real.sinh (ν * s) * Real.sqrt (Real.sinh s ^ 2 + (1 + c)) := by
      nlinarith [mul_pos hsh_pos hchν_pos, mul_pos hshν_pos hrad_s]
    have hfrac : Real.sinh s / Real.sqrt (Real.sinh s ^ 2 + (1 + c)) ≤
        Real.sinh (ν * s) / Real.cosh (ν * s) := by
      rwa [div_le_div_iff₀ hrad_s hchν_pos]
    nlinarith
  have hsign_ge : ∀ s > 0, Real.sqrt (1 + c) ≤ h s → 0 ≤ deriv w s := by
    intro s hs hge
    rw [(hw_deriv s).deriv]
    have hsh_pos : 0 < Real.sinh s := Real.sinh_pos_iff.mpr hs
    have hshν_pos : 0 < Real.sinh (ν * s) := Real.sinh_pos_iff.mpr (mul_pos hν0 hs)
    have hchν_pos : 0 < Real.cosh (ν * s) := Real.cosh_pos (ν * s)
    have hrad_s : 0 < Real.sqrt (Real.sinh s ^ 2 + (1 + c)) := Real.sqrt_pos.mpr (hrad_pos s)
    have hsq1 : Real.sqrt (1 + c) * Real.sinh (ν * s) ≤ Real.sinh s :=
      (le_div_iff₀ hshν_pos).mp hge
    have hsq2 : (1 + c) * Real.sinh (ν * s) ^ 2 ≤ Real.sinh s ^ 2 := by
      have hmul : (Real.sqrt (1 + c) * Real.sinh (ν * s)) ^ 2 ≤ Real.sinh s ^ 2 :=
        sq_le_sq' (by nlinarith [Real.sqrt_nonneg (1 + c)]) hsq1
      rw [mul_pow, Real.sq_sqrt (by linarith)] at hmul
      exact hmul
    have hch_sq : Real.cosh (ν * s) ^ 2 = Real.sinh (ν * s) ^ 2 + 1 := by
      linarith [Real.cosh_sq_sub_sinh_sq (ν * s)]
    have hcross_sq :
        (Real.sinh (ν * s) * Real.sqrt (Real.sinh s ^ 2 + (1 + c))) ^ 2 ≤
          (Real.sinh s * Real.cosh (ν * s)) ^ 2 := by
      rw [mul_pow, mul_pow, hch_sq, Real.sq_sqrt (le_of_lt (hrad_pos s))]
      nlinarith
    have hcross :
        Real.sinh (ν * s) * Real.sqrt (Real.sinh s ^ 2 + (1 + c)) ≤
          Real.sinh s * Real.cosh (ν * s) := by
      nlinarith [mul_pos hsh_pos hchν_pos, mul_pos hshν_pos hrad_s]
    have hfrac : Real.sinh (ν * s) / Real.cosh (ν * s) ≤
        Real.sinh s / Real.sqrt (Real.sinh s ^ 2 + (1 + c)) := by
      rwa [div_le_div_iff₀ hchν_pos hrad_s]
    nlinarith
  -- Limit w(R) → 0 as R → +∞.
  have hw_tendsto : Filter.Tendsto w Filter.atTop (nhds 0) := by
    have he2 : Filter.Tendsto (fun R : ℝ => Real.exp (-(2 * R))) Filter.atTop (nhds 0) :=
      Real.tendsto_exp_neg_atTop_nhds_zero.comp
        (Filter.Tendsto.const_mul_atTop (by norm_num : (0 : ℝ) < 2) Filter.tendsto_id)
    have he2ν : Filter.Tendsto (fun R : ℝ => Real.exp (-(2 * ν * R))) Filter.atTop (nhds 0) :=
      Real.tendsto_exp_neg_atTop_nhds_zero.comp
        (Filter.Tendsto.const_mul_atTop (by positivity : (0 : ℝ) < 2 * ν) Filter.tendsto_id)
    have hA_eq : ∀ R : ℝ, z R * Real.exp (-R) =
        (1 + Real.exp (-(2 * R))) / 2 +
          Real.sqrt (((1 - Real.exp (-(2 * R))) / 2) ^ 2 + (1 + c) * Real.exp (-(2 * R))) := by
      intro R
      dsimp only [z]
      rw [add_mul, Real.cosh_eq, Real.sinh_eq]
      have hexp_pos : 0 < Real.exp (-R) := Real.exp_pos (-R)
      have hterm1 : (Real.exp R + Real.exp (-R)) / 2 * Real.exp (-R) =
          (1 + Real.exp (-(2 * R))) / 2 := by
        rw [add_div, add_mul, div_mul_eq_mul_div, div_mul_eq_mul_div,
          ← Real.exp_add, ← Real.exp_add]
        have h1 : R + -R = 0 := by ring
        have h2 : -R + -R = -(2 * R) := by ring
        rw [h1, h2, Real.exp_zero, ← add_div]
      have hterm2 : Real.sqrt (((Real.exp R - Real.exp (-R)) / 2) ^ 2 + (1 + c)) * Real.exp (-R) =
          Real.sqrt (((1 - Real.exp (-(2 * R))) / 2) ^ 2 + (1 + c) * Real.exp (-(2 * R))) := by
        have hsqrt_e : Real.exp (-R) = Real.sqrt (Real.exp (-R) ^ 2) :=
          (Real.sqrt_sq (le_of_lt hexp_pos)).symm
        calc
          Real.sqrt (((Real.exp R - Real.exp (-R)) / 2) ^ 2 + (1 + c)) * Real.exp (-R)
            = Real.sqrt (((Real.exp R - Real.exp (-R)) / 2) ^ 2 + (1 + c)) *
                Real.sqrt (Real.exp (-R) ^ 2) := by rw [← hsqrt_e]
          _ = Real.sqrt ((((Real.exp R - Real.exp (-R)) / 2) ^ 2 + (1 + c)) * Real.exp (-R) ^ 2) := by
              rw [← Real.sqrt_mul (by positivity)]
          _ = Real.sqrt (((1 - Real.exp (-(2 * R))) / 2) ^ 2 + (1 + c) * Real.exp (-(2 * R))) := by
              congr 1
              have hs : (Real.exp R - Real.exp (-R)) / 2 * Real.exp (-R) =
                  (1 - Real.exp (-(2 * R))) / 2 := by
                rw [sub_div, sub_mul, div_mul_eq_mul_div, div_mul_eq_mul_div,
                  ← Real.exp_add, ← Real.exp_add]
                have h1 : R + -R = 0 := by ring
                have h2 : -R + -R = -(2 * R) := by ring
                rw [h1, h2, Real.exp_zero, ← sub_div]
              have he2_eq : Real.exp (-R) ^ 2 = Real.exp (-(2 * R)) := by
                rw [sq, ← Real.exp_add]; congr 1; ring
              calc
                (((Real.exp R - Real.exp (-R)) / 2) ^ 2 + (1 + c)) * Real.exp (-R) ^ 2
                  = ((Real.exp R - Real.exp (-R)) / 2 * Real.exp (-R)) ^ 2 +
                      (1 + c) * Real.exp (-R) ^ 2 := by ring
                _ = ((1 - Real.exp (-(2 * R))) / 2) ^ 2 + (1 + c) * Real.exp (-(2 * R)) := by
                    rw [hs, he2_eq]
      rw [hterm1, hterm2]
    have hB_eq : ∀ R : ℝ, 2 * Real.cosh (ν * R) * Real.exp (-(ν * R)) =
        1 + Real.exp (-(2 * ν * R)) := by
      intro R
      rw [Real.cosh_eq]
      have h1 : ν * R + -(ν * R) = 0 := by ring
      have h2 : -(ν * R) + -(ν * R) = -(2 * ν * R) := by ring
      calc
        2 * ((Real.exp (ν * R) + Real.exp (-(ν * R))) / 2) * Real.exp (-(ν * R))
          = Real.exp (ν * R) * Real.exp (-(ν * R)) + Real.exp (-(ν * R)) * Real.exp (-(ν * R)) := by
            ring
        _ = Real.exp (ν * R + -(ν * R)) + Real.exp (-(ν * R) + -(ν * R)) := by
            rw [← Real.exp_add, ← Real.exp_add]
        _ = 1 + Real.exp (-(2 * ν * R)) := by rw [h1, h2, Real.exp_zero]
    have hw_rewrite : ∀ R : ℝ, w R =
        ν * Real.log (z R * Real.exp (-R)) -
          Real.log (2 * Real.cosh (ν * R) * Real.exp (-(ν * R))) := by
      intro R
      dsimp only [w]
      rw [Real.log_mul (ne_of_gt (hz_pos R)) (ne_of_gt (Real.exp_pos (-R))),
        Real.log_mul (ne_of_gt (hcosh_pos R)) (ne_of_gt (Real.exp_pos (-(ν * R)))),
        Real.log_exp, Real.log_exp]
      ring
    have hA_lim : Filter.Tendsto (fun R : ℝ => z R * Real.exp (-R)) Filter.atTop (nhds 1) := by
      simp_rw [hA_eq]
      have ht1 : Filter.Tendsto (fun R : ℝ => (1 + Real.exp (-(2 * R))) / 2)
          Filter.atTop (nhds ((1 + 0) / 2)) :=
        (tendsto_const_nhds.add he2).div_const 2
      have ht2 : Filter.Tendsto
          (fun R : ℝ => Real.sqrt (((1 - Real.exp (-(2 * R))) / 2) ^ 2 +
            (1 + c) * Real.exp (-(2 * R))))
          Filter.atTop (nhds (Real.sqrt (((1 - 0) / 2) ^ 2 + (1 + c) * 0))) := by
        refine Filter.Tendsto.sqrt ?_
        exact (((tendsto_const_nhds.sub he2).div_const 2).pow 2).add (he2.const_mul (1 + c))
      convert ht1.add ht2 using 1
      rw [show ((1 - (0 : ℝ)) / 2) ^ 2 + (1 + c) * 0 = (1 / 2) ^ 2 by ring,
        Real.sqrt_sq (by norm_num)]
      norm_num
    have hB_lim : Filter.Tendsto
        (fun R : ℝ => 2 * Real.cosh (ν * R) * Real.exp (-(ν * R))) Filter.atTop (nhds 1) := by
      simp_rw [hB_eq]
      simpa using tendsto_const_nhds.add he2ν
    have hlogA : Filter.Tendsto (fun R : ℝ => ν * Real.log (z R * Real.exp (-R)))
        Filter.atTop (nhds 0) := by
      have h0 : Filter.Tendsto (fun R : ℝ => Real.log (z R * Real.exp (-R)))
          Filter.atTop (nhds (Real.log 1)) :=
        (Real.continuousAt_log (by norm_num)).tendsto.comp hA_lim
      simpa [Real.log_one] using h0.const_mul ν
    have hlogB : Filter.Tendsto
        (fun R : ℝ => Real.log (2 * Real.cosh (ν * R) * Real.exp (-(ν * R))))
        Filter.atTop (nhds 0) := by
      have h0 : Filter.Tendsto
          (fun R : ℝ => Real.log (2 * Real.cosh (ν * R) * Real.exp (-(ν * R))))
          Filter.atTop (nhds (Real.log 1)) :=
        (Real.continuousAt_log (by norm_num)).tendsto.comp hB_lim
      simpa [Real.log_one] using h0
    have hsub : Filter.Tendsto
        (fun R : ℝ => ν * Real.log (z R * Real.exp (-R)) -
          Real.log (2 * Real.cosh (ν * R) * Real.exp (-(ν * R))))
        Filter.atTop (nhds 0) := by
      simpa using hlogA.sub hlogB
    exact hsub.congr (fun R => (hw_rewrite R).symm)
  -- Core deduction: w(s) ≤ 0 for all s ≥ 0 by splitting on h(s) ≤ √(1+c) vs h(s) > √(1+c).
  have hw_nonpos : ∀ s : ℝ, 0 ≤ s → w s ≤ 0 := by
    intro s hs
    rcases eq_or_lt_of_le hs with rfl | hs_pos
    · rw [hw0]
    · rcases le_or_gt (h s) (Real.sqrt (1 + c)) with hle | hgt
      · -- On (0, s), h(u) < h(s) ≤ √(1 + c), so w'(u) ≤ 0, hence w(s) ≤ w(0) = 0.
        have hanti : AntitoneOn w (Set.Icc 0 s) := by
          refine antitoneOn_of_deriv_nonpos (convex_Icc 0 s) hw_cont.continuousOn
            (fun u _ => (hw_deriv u).differentiableAt.differentiableWithinAt) ?_
          intro u hu
          rw [interior_Icc] at hu
          exact hsign_le u hu.1 (le_trans (le_of_lt (hh_mono hu.1 hs_pos hu.2)) hle)
        calc
          w s ≤ w 0 := hanti (Set.left_mem_Icc.mpr (le_of_lt hs_pos))
            (Set.right_mem_Icc.mpr (le_of_lt hs_pos)) (le_of_lt hs_pos)
          _ = 0 := hw0
      · -- On (s, ∞), h(u) > h(s) > √(1 + c), so w'(u) ≥ 0, hence w(s) ≤ lim_{R→∞} w(R) = 0.
        have hmono : MonotoneOn w (Set.Ici s) := by
          refine monotoneOn_of_deriv_nonneg (convex_Ici s) hw_cont.continuousOn
            (fun u _ => (hw_deriv u).differentiableAt.differentiableWithinAt) ?_
          intro u hu
          rw [interior_Ici] at hu
          exact hsign_ge u (lt_trans hs_pos hu)
            (le_of_lt (lt_trans hgt (hh_mono hs_pos (lt_trans hs_pos hu) hu)))
        exact ge_of_tendsto hw_tendsto
          (Filter.eventually_atTop.mpr ⟨s, fun R hR => hmono Set.self_mem_Ici hR hR⟩)
  -- Step 2: Reduce general x, y > 0 to s = |log(x/y)| / 2 ≥ 0.
  have hmain_ordered : ∀ a b : ℝ, 0 < a → 0 < b → b ≤ a →
      ((a + b + Real.sqrt ((a + b) ^ 2 + 4 * c * a * b)) / 2) ^ ν ≤ a ^ ν + b ^ ν := by
    intro a b ha hb hba
    set g := Real.sqrt (a * b)
    set s := Real.log (a / b) / 2
    have hg_pos : 0 < g := Real.sqrt_pos.mpr (mul_pos ha hb)
    have hs_nn : 0 ≤ s := by
      dsimp only [s]
      have h1 : 1 ≤ a / b := (one_le_div hb).mpr hba
      linarith [Real.log_nonneg h1]
    have hes : Real.exp s = Real.sqrt (a / b) := by
      rw [Real.sqrt_eq_rpow, Real.rpow_def_of_pos (div_pos ha hb)]
      congr 1; dsimp only [s]; ring
    have hems : Real.exp (-s) = Real.sqrt (b / a) := by
      rw [Real.exp_neg, hes, ← Real.sqrt_inv, inv_div]
    have ha_eq : a = g * Real.exp s := by
      rw [hes]
      dsimp only [g]
      rw [← Real.sqrt_mul (le_of_lt (mul_pos ha hb)),
        show a * b * (a / b) = a * a by field_simp [ne_of_gt hb], Real.sqrt_mul_self (le_of_lt ha)]
    have hb_eq : b = g * Real.exp (-s) := by
      rw [hems]
      dsimp only [g]
      rw [← Real.sqrt_mul (le_of_lt (mul_pos ha hb)),
        show a * b * (b / a) = b * b by field_simp [ne_of_gt ha], Real.sqrt_mul_self (le_of_lt hb)]
    have hsum_eq : a + b = 2 * g * Real.cosh s := by
      rw [ha_eq, hb_eq, Real.cosh_eq]; ring
    have hprod_eq : a * b = g ^ 2 := (Real.sq_sqrt (le_of_lt (mul_pos ha hb))).symm
    have hlhs_eq : (a + b + Real.sqrt ((a + b) ^ 2 + 4 * c * a * b)) / 2 = g * z s := by
      rw [show 4 * c * a * b = 4 * c * (a * b) by ring, hsum_eq, hprod_eq]
      have hrad_eq : (2 * g * Real.cosh s) ^ 2 + 4 * c * g ^ 2 =
          (2 * g) ^ 2 * (Real.sinh s ^ 2 + (1 + c)) := by
        have hcs := Real.cosh_sq_sub_sinh_sq s
        nlinarith [hcs]
      rw [hrad_eq, Real.sqrt_mul (by positivity), Real.sqrt_sq (by linarith)]
      dsimp only [z]
      ring
    have hrhs_eq : a ^ ν + b ^ ν = g ^ ν * (2 * Real.cosh (ν * s)) := by
      rw [ha_eq, hb_eq, Real.mul_rpow (le_of_lt hg_pos) (le_of_lt (Real.exp_pos s)),
        Real.mul_rpow (le_of_lt hg_pos) (le_of_lt (Real.exp_pos (-s))),
        ← Real.exp_mul, ← Real.exp_mul, Real.cosh_eq]
      have hm1 : s * ν = ν * s := mul_comm s ν
      have hm2 : -s * ν = -(ν * s) := by ring
      rw [hm1, hm2]
      ring
    have hz_rpow : z s ^ ν ≤ 2 * Real.cosh (ν * s) := by
      have hw_le := hw_nonpos s hs_nn
      dsimp only [w] at hw_le
      have h1 : Real.log (z s) * ν ≤ Real.log (2 * Real.cosh (ν * s)) := by linarith
      calc
        z s ^ ν = Real.exp (Real.log (z s) * ν) := Real.rpow_def_of_pos (hz_pos s) ν
        _ ≤ Real.exp (Real.log (2 * Real.cosh (ν * s))) := Real.exp_le_exp.mpr h1
        _ = 2 * Real.cosh (ν * s) := Real.exp_log (hcosh_pos s)
    rw [hlhs_eq, hrhs_eq, Real.mul_rpow (le_of_lt hg_pos) (le_of_lt (hz_pos s))]
    exact mul_le_mul_of_nonneg_left hz_rpow (le_of_lt (Real.rpow_pos_of_pos hg_pos ν))
  rcases le_total y x with hyx | hxy
  · exact hmain_ordered x y hx hy hyx
  · have hsym := hmain_ordered y x hy hx hxy
    have h1 : x + y = y + x := add_comm x y
    have h2 : 4 * c * x * y = 4 * c * y * x := by ring
    have h3 : x ^ ν + y ^ ν = y ^ ν + x ^ ν := add_comm _ _
    rw [h1, h2, h3]
    exact hsym

/-- Exact specializations of `capacity_nu_general_c` to $c = 2$ (Tier 1 Huber chains, proving
    $\frac{2}{3} < \nu^\star$, i.e. $1/\nu^\star < 3/2$) and $c = 5/4$ (Tier 2 2D bending chains,
    proving $\nu(5/4) = \frac{\log 2}{\log(5/2)}$ and $\frac{3}{4} < \nu(5/4)$, i.e.
    $\frac{4}{3}\nu(5/4) > 1$). -/
theorem capacity_c2_and_c54_corollaries :
    ((2 / 3 : ℝ) < capacityNu 2 ∧
      (∀ x y : ℝ, 0 < x → 0 < y →
        ((x + y + Real.sqrt ((x + y) ^ 2 + 8 * x * y)) / 2) ^ capacityNu 2 ≤
          x ^ capacityNu 2 + y ^ capacityNu 2)) ∧
    (capacityNu (5 / 4) = Real.log 2 / Real.log (5 / 2) ∧
      (3 / 4 : ℝ) < capacityNu (5 / 4) ∧
      (1 : ℝ) < (4 / 3 : ℝ) * capacityNu (5 / 4) ∧
      (∀ x y : ℝ, 0 < x → 0 < y →
        ((x + y + Real.sqrt ((x + y) ^ 2 + 5 * x * y)) / 2) ^ capacityNu (5 / 4) ≤
          x ^ capacityNu (5 / 4) + y ^ capacityNu (5 / 4))) := by
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  -- Part 1: c = 2
  have hnu2_gt : (2 / 3 : ℝ) < capacityNu 2 := by
    unfold capacityNu
    have hsq3_pos : 0 < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
    have hden_pos : 0 < Real.log (1 + Real.sqrt (1 + 2)) :=
      Real.log_pos (by rw [show (1 : ℝ) + 2 = 3 by norm_num]; linarith)
    rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 3) hden_pos]
    have hpow : (1 + Real.sqrt 3) ^ (2 : ℕ) < (2 : ℝ) ^ (3 : ℕ) := by
      have hs3_lt : Real.sqrt 3 < 2 := by
        rw [Real.sqrt_lt' (by norm_num)]; norm_num
      have hs3_sq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
      nlinarith
    have hlog_lt := Real.log_lt_log (by positivity) hpow
    simp only [Real.log_pow, Nat.cast_ofNat] at hlog_lt
    rw [show (1 : ℝ) + 2 = 3 by norm_num]
    linarith
  have hcap2 : ∀ x y : ℝ, 0 < x → 0 < y →
      ((x + y + Real.sqrt ((x + y) ^ 2 + 8 * x * y)) / 2) ^ capacityNu 2 ≤
        x ^ capacityNu 2 + y ^ capacityNu 2 := by
    intro x y hx hy
    have h := capacity_nu_general_c (c := 2) (by norm_num) hx hy
    have h8 : 4 * (2 : ℝ) * x * y = 8 * x * y := by ring
    rwa [h8] at h
  -- Part 2: c = 5/4
  have hsq54 : Real.sqrt (1 + (5 / 4 : ℝ)) = 3 / 2 := by
    rw [show (1 : ℝ) + 5 / 4 = (3 / 2) ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hnu54_eq : capacityNu (5 / 4) = Real.log 2 / Real.log (5 / 2) := by
    unfold capacityNu
    rw [hsq54]
    norm_num
  have hnu54_gt : (3 / 4 : ℝ) < capacityNu (5 / 4) := by
    rw [hnu54_eq]
    have hden_pos : 0 < Real.log (5 / 2) := Real.log_pos (by norm_num)
    rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 4) hden_pos]
    have hpow : (5 / 2 : ℝ) ^ (3 : ℕ) < (2 : ℝ) ^ (4 : ℕ) := by norm_num
    have hlog_lt := Real.log_lt_log (by norm_num) hpow
    simp only [Real.log_pow, Nat.cast_ofNat] at hlog_lt
    linarith
  have hcap54 : ∀ x y : ℝ, 0 < x → 0 < y →
      ((x + y + Real.sqrt ((x + y) ^ 2 + 5 * x * y)) / 2) ^ capacityNu (5 / 4) ≤
        x ^ capacityNu (5 / 4) + y ^ capacityNu (5 / 4) := by
    intro x y hx hy
    have h := capacity_nu_general_c (c := 5 / 4) (by norm_num) hx hy
    have h5 : 4 * (5 / 4 : ℝ) * x * y = 5 * x * y := by ring
    rwa [h5] at h
  exact ⟨⟨hnu2_gt, hcap2⟩, ⟨hnu54_eq, hnu54_gt, by linarith, hcap54⟩⟩

/-! ### Section 5: Heavy-Ball 2D Bending Turning-Slope Induction & Discrete Telescoping -/

/-- Heavy-Ball 2D bending turning-slope induction step:
    if $0 \le v^{(y)}_k \le \frac{q_0}{p_0}(-v^{(u)}_k)$ with $\frac{q_0}{p_0} \le \frac{q_1}{p_1}$
    and $-v^{(u)}_k > 0$, then the next-step velocity ratio obeys
    $v^{(y)}_{k+1} \le \frac{q_1}{p_1}(-v^{(u)}_{k+1})$. -/
theorem hb_turning_slope_step {β η ρ p₀ p₁ q₀ q₁ negVu vy : ℝ}
    (hβ : 0 ≤ β) (hη : 0 ≤ η) (hρ : 0 < ρ)
    (_hp₀ : 0 < p₀) (hp₁ : 0 < p₁) (_hq₀ : 0 ≤ q₀) (_hq₁ : 0 ≤ q₁)
    (hslope : q₀ / p₀ ≤ q₁ / p₁)
    (hnegVu : 0 ≤ negVu) (_hvy_nn : 0 ≤ vy) (hvy : vy ≤ (q₀ / p₀) * negVu) :
    β * vy + η * ρ * q₁ ≤ (q₁ / p₁) * (β * negVu + η * ρ * p₁) ∧
      0 ≤ β * negVu + η * ρ * p₁ := by
  constructor
  · have h1 : β * vy ≤ β * ((q₀ / p₀) * negVu) := mul_le_mul_of_nonneg_left hvy hβ
    have h2 : (q₀ / p₀) * negVu ≤ (q₁ / p₁) * negVu :=
      mul_le_mul_of_nonneg_right hslope hnegVu
    have h3 : β * ((q₀ / p₀) * negVu) ≤ β * ((q₁ / p₁) * negVu) :=
      mul_le_mul_of_nonneg_left h2 hβ
    have h4 : η * ρ * q₁ = (q₁ / p₁) * (η * ρ * p₁) := by
      field_simp [ne_of_gt hp₁]
    linarith
  · positivity

/-- Exact discrete slope-ratio step identity (Eq. (eq:sigma_mono) of Lemma 4.2) and monotonicity:
    for $\sigma_k = (w_k + \gamma)/u_k$, $u_{k+1} = u_k - \Delta u > 0$, $w_{k+1} = w_k - \Delta w$,
    $\sigma_{k+1} - \sigma_k = \frac{\sigma_k \Delta u - \Delta w}{u_{k+1}}$, so
    $\Delta w \le \phi \Delta u$ ($\phi \le \sigma_k$, $\Delta u \ge 0$) implies
    $\sigma_{k+1} - \sigma_k \ge \frac{(\sigma_k - \phi)\Delta u}{u_{k+1}} \ge 0$. -/
theorem hb_turning_sigma_monotone {u₀ u₁ w₀ w₁ Δu Δw γ φ : ℝ}
    (hu₀ : 0 < u₀) (hu₁ : 0 < u₁)
    (hdu : u₁ = u₀ - Δu) (hdw : w₁ = w₀ - Δw)
    (hΔu : 0 ≤ Δu) (hΔw : Δw ≤ φ * Δu) (hφ : φ ≤ (w₀ + γ) / u₀) :
    (w₁ + γ) / u₁ - (w₀ + γ) / u₀ = (((w₀ + γ) / u₀) * Δu - Δw) / u₁ ∧
      ((((w₀ + γ) / u₀) - φ) * Δu) / u₁ ≤ (w₁ + γ) / u₁ - (w₀ + γ) / u₀ ∧
      0 ≤ (w₁ + γ) / u₁ - (w₀ + γ) / u₀ := by
  have hid : (w₁ + γ) / u₁ - (w₀ + γ) / u₀ = (((w₀ + γ) / u₀) * Δu - Δw) / u₁ := by
    rw [hdu, hdw]
    have hu0_ne : u₀ ≠ 0 := ne_of_gt hu₀
    have hu1_ne : u₀ - Δu ≠ 0 := ne_of_gt (by linarith)
    field_simp [hu0_ne, hu1_ne]
    ring
  have hnum_ge : (((w₀ + γ) / u₀) - φ) * Δu ≤ ((w₀ + γ) / u₀) * Δu - Δw := by linarith
  have hge : ((((w₀ + γ) / u₀) - φ) * Δu) / u₁ ≤ (w₁ + γ) / u₁ - (w₀ + γ) / u₀ := by
    rw [hid]
    exact div_le_div_of_nonneg_right hnum_ge (le_of_lt hu₁)
  have hnn : 0 ≤ ((((w₀ + γ) / u₀) - φ) * Δu) / u₁ :=
    div_nonneg (mul_nonneg (by linarith) hΔu) (le_of_lt hu₁)
  exact ⟨hid, hge, le_trans hnn hge⟩

/-- Exact discrete Bernoulli telescoping step (Lemma 2 Subcase (a)):
    for $M > 1$, $u_0 \ge u_1 > 0$, $\sigma_1 \ge \sigma_0 > 0$, if
    $\sigma_1 - \sigma_0 \ge \frac{1}{M}\sqrt{1 + \sigma_0^2}\left(\frac{u_0}{u_1} - 1\right)$,
    then $\frac{u_0}{u_1} \le \left(\frac{\sigma_1}{\sigma_0}\right)^M$ with zero calculus
    approximation error. -/
theorem hb_discrete_bernoulli_telescoping {M u₀ u₁ σ₀ σ₁ : ℝ}
    (hM : 1 < M) (hu₁ : 0 < u₁) (hσ₀ : 0 < σ₀) (hσ : σ₀ ≤ σ₁)
    (hstep : (1 / M) * Real.sqrt (1 + σ₀ ^ 2) * (u₀ / u₁ - 1) ≤ σ₁ - σ₀) :
    u₀ / u₁ ≤ (σ₁ / σ₀) ^ M := by
  have hrad_gt : σ₀ < Real.sqrt (1 + σ₀ ^ 2) := by
    calc
      σ₀ = Real.sqrt (σ₀ ^ 2) := (Real.sqrt_sq (le_of_lt hσ₀)).symm
      _ < Real.sqrt (1 + σ₀ ^ 2) := Real.sqrt_lt_sqrt (sq_nonneg σ₀) (by linarith)
  have hrad_pos : 0 < Real.sqrt (1 + σ₀ ^ 2) := lt_trans hσ₀ hrad_gt
  set x := (σ₁ - σ₀) / Real.sqrt (1 + σ₀ ^ 2)
  have hx_nn : 0 ≤ x := div_nonneg (by linarith) (le_of_lt hrad_pos)
  have hlin : u₀ / u₁ ≤ 1 + M * x := by
    have hMpos : 0 < M := by linarith
    have h1 : u₀ / u₁ - 1 ≤ M * x := by
      dsimp only [x]
      rw [mul_div_assoc', le_div_iff₀ hrad_pos]
      have h2 := mul_le_mul_of_nonneg_left hstep (le_of_lt hMpos)
      have h3 : M * ((1 / M) * Real.sqrt (1 + σ₀ ^ 2) * (u₀ / u₁ - 1)) =
          (u₀ / u₁ - 1) * Real.sqrt (1 + σ₀ ^ 2) := by
        field_simp [ne_of_gt hMpos]
      linarith
    linarith
  -- Bernoulli's inequality: 1 + M * x ≤ (1 + x) ^ M for M > 1 and x ≥ 0.
  have hbern : 1 + M * x ≤ (1 + x) ^ M := by
    let g : ℝ → ℝ := fun t => (1 + t) ^ M - 1 - M * t
    have hgd : ∀ t ∈ Set.Ioi (0 : ℝ), 0 ≤ deriv g t := by
      intro t ht
      have ht1 : 0 < 1 + t := by linarith [Set.mem_Ioi.mp ht]
      have h1 : HasDerivAt (fun s => 1 + s) 1 t := (hasDerivAt_id t).const_add 1
      have h2 : HasDerivAt (fun s => (1 + s) ^ M) (1 * M * (1 + t) ^ (M - 1)) t :=
        h1.rpow_const (Or.inl (ne_of_gt ht1))
      have h3 : HasDerivAt g (M * (1 + t) ^ (M - 1) - M) t := by
        have hlin_d : HasDerivAt (fun s => M * s) M t := by
          simpa using (hasDerivAt_id t).const_mul M
        have hsub : HasDerivAt (fun s => (1 + s) ^ M - 1 - M * s)
            (1 * M * (1 + t) ^ (M - 1) - M) t :=
          (h2.sub_const 1).sub hlin_d
        convert hsub using 1
        ring
      rw [h3.deriv]
      have hpow_ge : 1 ≤ (1 + t) ^ (M - 1) :=
        Real.one_le_rpow (by linarith [Set.mem_Ioi.mp ht]) (by linarith)
      nlinarith
    have hg_cont : ContinuousOn g (Set.Ici 0) := by
      have h1 : ContinuousOn (fun s : ℝ => (1 + s) ^ M) (Set.Ici 0) :=
        ContinuousOn.rpow_const (continuousOn_const.add continuousOn_id)
          (fun s hs => Or.inl (ne_of_gt (by linarith [Set.mem_Ici.mp hs])))
      exact (h1.sub continuousOn_const).sub (continuousOn_const.mul continuousOn_id)
    have hg_diff : ∀ t ∈ interior (Set.Ici (0 : ℝ)), DifferentiableWithinAt ℝ g (interior (Set.Ici 0)) t := by
      intro t ht
      rw [interior_Ici] at ht
      have ht1 : 0 < 1 + t := by linarith [Set.mem_Ioi.mp ht]
      have h1 : HasDerivAt (fun s => 1 + s) 1 t := (hasDerivAt_id t).const_add 1
      have h2 : HasDerivAt (fun s => (1 + s) ^ M) (1 * M * (1 + t) ^ (M - 1)) t :=
        h1.rpow_const (Or.inl (ne_of_gt ht1))
      have hlin_d : HasDerivAt (fun s => M * s) M t := by
        simpa using (hasDerivAt_id t).const_mul M
      exact (((h2.sub_const 1).sub hlin_d).differentiableAt).differentiableWithinAt
    have hmono : MonotoneOn g (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0) hg_cont hg_diff
        (by simpa [interior_Ici] using hgd)
    have hge := hmono Set.self_mem_Ici hx_nn hx_nn
    have hg0 : g 0 = 0 := by simp [g]
    rw [hg0] at hge
    dsimp only [g] at hge
    linarith
  have hx_le : 1 + x ≤ σ₁ / σ₀ := by
    have hdiv : x ≤ (σ₁ - σ₀) / σ₀ :=
      div_le_div_of_nonneg_left (by linarith) hσ₀ (le_of_lt hrad_gt)
    have hrew : 1 + (σ₁ - σ₀) / σ₀ = σ₁ / σ₀ := by
      field_simp [ne_of_gt hσ₀]
      ring
    linarith
  calc
    u₀ / u₁ ≤ 1 + M * x := hlin
    _ ≤ (1 + x) ^ M := hbern
    _ ≤ (σ₁ / σ₀) ^ M := Real.rpow_le_rpow (by linarith) hx_le (by linarith)

end HeavyBallLowerBound
