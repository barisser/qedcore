import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.Convex.Jensen
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Universal Thermoelectric Transport Bounds via Boltzmann Mixture & Bathtub Duality

Formalizes inside Lean 4's pure kernel (`0 sorry`, `0 native_decide`, standard axioms only):

1. **Fermi–Dirac Window Identities (`fermiWindow_pos`, `fermiWindow_even`, `fermiWindow_eq_exp`,
   `hasDerivAt_fermiDirac`):**
   Positivity, evenness, and exact derivative identity `-f'(x) = 1 / (4 cosh^2(x/2)) = e^x / (1+e^x)^2`.
2. **Onsager Transport Functionals & Parameter-Free Electronic Ceiling
   (`thermoelectric_zT_le_sq_div_L`, `effectiveLorenz_ge_lorenz`, `eta_eq_zT_div_one_add_zT`):**
   Exact dimensionless Seebeck `s = I₁/I₀`, Lorenz `ℓ = I₂/I₀ - s²`, effective Lorenz
   `ℓ_eff = ℓ + γ/I₀ = s²/zT`, and parameter-free ceiling `zT ≤ s² / ℓ`.
3. **Boltzmann Mixture Duality & Universal Lorenz–Seebeck Lower Bounds
   (`boltzmann_law_of_total_variance`, `boltzmann_mixture_second_moment_convex`,
   `boltzmann_integral_mixture_tangent`, `boltzmann_convex_sommerfeld_floor`):**
   Exact Law of Total Variance and Jensen / supporting-hyperplane duality for both finite
   mixtures and arbitrary continuous Stieltjes probability measures `μ`. Proves that whenever
   `m₂(t) ≥ g(s(t))` on extreme rays with `g` convex on `D`, every mixture obeys
   `ℓ(Σ) ≥ g(s(Σ)) - s(Σ)²` and `zT(Σ) ≤ s(Σ)² / (g(s(Σ)) - s(Σ)²)`.
4. **Global Bounded-TDF Power Factor & Boxcar `zT` Optimality over All Measurable `0 ≤ Σ ≤ 1`
   (`global_bounded_tdf_power_factor_step`, `global_bounded_tdf_zT_boxcar`):**
   Complete global, zero-calculus-of-variations proofs via elementary Neyman–Pearson / Bathtub
   duality over `MeasureTheory.integral`:
   - Power factor `I₁(Σ)² / I₀(Σ)` is globally dominated by the explicit Heaviside step
     `1_{[I₁/(2I₀), ∞)}`.
   - Figure of merit `zT(Σ; γ)` is globally dominated by the explicit finite boxcar
     `1_{[a, b]}` with `a, b = (1 ∓ √(1 - η)) / β`, `η = zT/(1+zT)`, `β = I₁/(I₂ + γ)`.
-/

namespace QEDCore.Thermodynamics.ThermoelectricBounds

open MeasureTheory BigOperators

/-! ### 1. Fermi–Dirac Distribution and Transport Window -/

/-- Dimensionless Fermi–Dirac occupation `f(x) = (1 + e^x)⁻¹`. -/
noncomputable def fermiDirac (x : ℝ) : ℝ := (1 + Real.exp x)⁻¹

/-- Dimensionless Fermi–Dirac transport window `w(x) = -f'(x) = 1 / (4 cosh²(x/2))`. -/
noncomputable def fermiWindow (x : ℝ) : ℝ := (4 * (Real.cosh (x / 2)) ^ 2)⁻¹

theorem fermiWindow_pos (x : ℝ) : 0 < fermiWindow x := by
  unfold fermiWindow
  have hcosh : 0 < Real.cosh (x / 2) := Real.cosh_pos (x / 2)
  positivity

theorem fermiWindow_even (x : ℝ) : fermiWindow (-x) = fermiWindow x := by
  unfold fermiWindow
  have h : (-x) / 2 = -(x / 2) := by ring
  rw [h, Real.cosh_neg]

theorem fermiWindow_eq_exp (x : ℝ) :
    fermiWindow x = Real.exp x / (1 + Real.exp x) ^ 2 := by
  unfold fermiWindow
  have hexp_pos : 0 < Real.exp x := Real.exp_pos x
  have hexp_half : 0 < Real.exp (x / 2) := Real.exp_pos (x / 2)
  have h1 : 1 + Real.exp x ≠ 0 := by linarith
  have hcosh_eq : Real.cosh (x / 2) = (Real.exp (x / 2) + (Real.exp (x / 2))⁻¹) / 2 := by
    rw [Real.cosh_eq, Real.exp_neg]
  have hsq : Real.exp (x / 2) ^ 2 = Real.exp x := by
    rw [sq, ← Real.exp_add]; ring_nf
  have h4 : 4 * (Real.cosh (x / 2)) ^ 2 = (1 + Real.exp x) ^ 2 / Real.exp x := by
    rw [hcosh_eq]
    field_simp
    rw [hsq]
    ring
  rw [h4, inv_div]

theorem hasDerivAt_fermiDirac (x : ℝ) : HasDerivAt fermiDirac (-fermiWindow x) x := by
  unfold fermiDirac
  have h1 : 1 + Real.exp x ≠ 0 := by linarith [Real.exp_pos x]
  have hd : HasDerivAt (fun y => 1 + Real.exp y) (0 + Real.exp x) x :=
    (hasDerivAt_const x (1 : ℝ)).add (Real.hasDerivAt_exp x)
  have hinv : HasDerivAt (fun y => (1 + Real.exp y)⁻¹) (-(0 + Real.exp x) / (1 + Real.exp x) ^ 2) x :=
    HasDerivAt.inv hd h1
  rw [fermiWindow_eq_exp]
  convert hinv using 1
  ring

/-! ### 2. Dimensionless Onsager Functionals and Parameter-Free Electronic Ceiling -/

/-- Dimensionless Seebeck coefficient `s = I₁ / I₀` (in units of `k_B / e`). -/
noncomputable def seebeckDim (I0 I1 : ℝ) : ℝ := I1 / I0

/-- Dimensionless Lorenz number `ℓ = I₂ / I₀ - (I₁ / I₀)²` (in units of `(k_B / e)²`). -/
noncomputable def lorenzDim (I0 I1 I2 : ℝ) : ℝ := I2 / I0 - (I1 / I0) ^ 2

/-- Dimensionless power factor `PF = I₁² / I₀` (in units of `k_B²`). -/
noncomputable def powerFactorDim (I0 I1 : ℝ) : ℝ := I1 ^ 2 / I0

/-- Dimensionless effective Lorenz number `ℓ_eff = κ_tot / (σ T (k_B/e)²) = ℓ + γ / I₀`. -/
noncomputable def effectiveLorenz (I0 I1 I2 γ : ℝ) : ℝ := lorenzDim I0 I1 I2 + γ / I0

/-- Thermoelectric figure of merit `zT = s² / (ℓ + γ / I₀)` with `γ = κ_L / (k_B² T)`. -/
noncomputable def figureOfMerit (I0 I1 I2 γ : ℝ) : ℝ :=
  (seebeckDim I0 I1) ^ 2 / effectiveLorenz I0 I1 I2 γ

theorem effectiveLorenz_ge_lorenz {I0 I1 I2 γ : ℝ} (hI0 : 0 < I0) (hγ : 0 ≤ γ) :
    lorenzDim I0 I1 I2 ≤ effectiveLorenz I0 I1 I2 γ := by
  unfold effectiveLorenz
  have : 0 ≤ γ / I0 := div_nonneg hγ (le_of_lt hI0)
  linarith

theorem thermoelectric_zT_le_sq_div_L {I0 I1 I2 γ : ℝ}
    (hI0 : 0 < I0) (hL : 0 < lorenzDim I0 I1 I2) (hγ : 0 ≤ γ) :
    figureOfMerit I0 I1 I2 γ ≤ (seebeckDim I0 I1) ^ 2 / lorenzDim I0 I1 I2 := by
  unfold figureOfMerit
  have hle : lorenzDim I0 I1 I2 ≤ effectiveLorenz I0 I1 I2 γ :=
    effectiveLorenz_ge_lorenz hI0 hγ
  have hs2 : 0 ≤ (seebeckDim I0 I1) ^ 2 := sq_nonneg _
  exact div_le_div_of_nonneg_left hs2 hL hle

theorem effectiveLorenz_eq_sq_div_zT {I0 I1 I2 γ : ℝ}
    (hI0 : 0 < I0) (hI1 : I1 ≠ 0) (hL : 0 < lorenzDim I0 I1 I2) (hγ : 0 ≤ γ) :
    effectiveLorenz I0 I1 I2 γ = (seebeckDim I0 I1) ^ 2 / figureOfMerit I0 I1 I2 γ := by
  unfold figureOfMerit seebeckDim
  have hle : 0 < effectiveLorenz I0 I1 I2 γ :=
    lt_of_lt_of_le hL (effectiveLorenz_ge_lorenz hI0 hγ)
  have hI0ne : I0 ≠ 0 := ne_of_gt hI0
  have hsne : I1 / I0 ≠ 0 := div_ne_zero hI1 hI0ne
  have hs2ne : (I1 / I0) ^ 2 ≠ 0 := pow_ne_zero 2 hsne
  field_simp

/-- Exact algebraic equivalence between `zT` and the bounded ratio `η = I₁² / (I₀ (I₂ + γ)) = zT / (1 + zT)`. -/
theorem eta_eq_zT_div_one_add_zT {I0 I1 I2 γ : ℝ}
    (hI0 : 0 < I0) (hL : 0 < lorenzDim I0 I1 I2) (hγ : 0 ≤ γ) :
    I1 ^ 2 / (I0 * (I2 + γ)) = figureOfMerit I0 I1 I2 γ / (1 + figureOfMerit I0 I1 I2 γ) := by
  unfold figureOfMerit effectiveLorenz lorenzDim seebeckDim
  have hI0ne : I0 ≠ 0 := ne_of_gt hI0
  have hLpos : 0 < I2 / I0 - (I1 / I0) ^ 2 := hL
  have hden1 : 0 < I2 / I0 - (I1 / I0) ^ 2 + γ / I0 := by
    have : 0 ≤ γ / I0 := div_nonneg hγ (le_of_lt hI0)
    linarith
  have hI2γ : 0 < I2 + γ := by
    have h1 : 0 < (I2 / I0 - (I1 / I0) ^ 2 + γ / I0) * I0 := mul_pos hden1 hI0
    have h2 : (I2 / I0 - (I1 / I0) ^ 2 + γ / I0) * I0 = I2 + γ - I1 ^ 2 / I0 := by
      field_simp; ring
    have h3 : 0 ≤ I1 ^ 2 / I0 := div_nonneg (sq_nonneg I1) (le_of_lt hI0)
    linarith
  have hden1_ne : I2 / I0 - (I1 / I0) ^ 2 + γ / I0 ≠ 0 := ne_of_gt hden1
  have hsub_pos : 0 < I0 * (I2 + γ) - I1 ^ 2 := by
    have h1 : 0 < (I2 / I0 - (I1 / I0) ^ 2 + γ / I0) * (I0 * I0) :=
      mul_pos hden1 (mul_pos hI0 hI0)
    have h2 : (I2 / I0 - (I1 / I0) ^ 2 + γ / I0) * (I0 * I0) = I0 * (I2 + γ) - I1 ^ 2 := by
      field_simp; ring
    linarith
  have hsub_ne : I0 * (I2 + γ) - I1 ^ 2 ≠ 0 := ne_of_gt hsub_pos
  have hsimp : (I1 / I0) ^ 2 / (I2 / I0 - (I1 / I0) ^ 2 + γ / I0) =
      I1 ^ 2 / (I0 * (I2 + γ) - I1 ^ 2) := by
    rw [div_eq_div_iff hden1_ne hsub_ne]
    field_simp; ring
  rw [hsimp]
  have hden2' : 1 + I1 ^ 2 / (I0 * (I2 + γ) - I1 ^ 2) =
      I0 * (I2 + γ) / (I0 * (I2 + γ) - I1 ^ 2) := by
    field_simp; ring
  rw [hden2', div_div_div_cancel_right₀ hsub_ne]

/-- Strict monotonicity of `zT` as a function of `η = I₁² / (I₀ (I₂ + γ))`. -/
theorem figureOfMerit_le_of_eta_le {I0 I1 I2 J0 J1 J2 γ : ℝ}
    (hI0 : 0 < I0) (hLI : 0 < lorenzDim I0 I1 I2)
    (hJ0 : 0 < J0) (hLJ : 0 < lorenzDim J0 J1 J2) (hγ : 0 ≤ γ)
    (heta : I1 ^ 2 / (I0 * (I2 + γ)) ≤ J1 ^ 2 / (J0 * (J2 + γ))) :
    figureOfMerit I0 I1 I2 γ ≤ figureOfMerit J0 J1 J2 γ := by
  rw [eta_eq_zT_div_one_add_zT hI0 hLI hγ, eta_eq_zT_div_one_add_zT hJ0 hLJ hγ] at heta
  set z1 := figureOfMerit I0 I1 I2 γ
  set z2 := figureOfMerit J0 J1 J2 γ
  have hz1 : 0 ≤ z1 := by
    unfold z1 figureOfMerit
    exact div_nonneg (sq_nonneg _) (le_of_lt (lt_of_lt_of_le hLI (effectiveLorenz_ge_lorenz hI0 hγ)))
  have hz2 : 0 ≤ z2 := by
    unfold z2 figureOfMerit
    exact div_nonneg (sq_nonneg _) (le_of_lt (lt_of_lt_of_le hLJ (effectiveLorenz_ge_lorenz hJ0 hγ)))
  have h1 : 0 < 1 + z1 := by linarith
  have h2 : 0 < 1 + z2 := by linarith
  have hmul : z1 * (1 + z2) ≤ z2 * (1 + z1) := by
    have := (div_le_div_iff₀ h1 h2).mp heta
    exact this
  linarith

/-! ### 3. Boltzmann Mixture Duality, Law of Total Variance & Convex-Envelope Lower Bounds -/

/-- Exact Law of Total Variance for any finite nonnegative mixture of Boltzmann transport components. -/
theorem boltzmann_law_of_total_variance {ι : Type*} (S : Finset ι)
    (c I0 I1 I2 : ι → ℝ)
    (hI0 : ∀ i ∈ S, 0 < I0 i)
    (hM0 : 0 < ∑ i ∈ S, c i * I0 i) :
    let M0 := ∑ i ∈ S, c i * I0 i
    let M1 := ∑ i ∈ S, c i * I1 i
    let M2 := ∑ i ∈ S, c i * I2 i
    let lam := fun i => c i * I0 i / M0
    lorenzDim M0 M1 M2 =
      (∑ i ∈ S, lam i * lorenzDim (I0 i) (I1 i) (I2 i)) +
      (∑ i ∈ S, lam i * (seebeckDim (I0 i) (I1 i) - seebeckDim M0 M1) ^ 2) := by
  intro M0 M1 M2 lam
  have hM0ne : M0 ≠ 0 := ne_of_gt hM0
  have hsum_lam : ∑ i ∈ S, lam i = 1 := by
    change ∑ i ∈ S, c i * I0 i / M0 = 1
    rw [← Finset.sum_div, div_self hM0ne]
  have hsum_s : ∑ i ∈ S, lam i * seebeckDim (I0 i) (I1 i) = seebeckDim M0 M1 := by
    have hterm : ∀ i ∈ S, lam i * seebeckDim (I0 i) (I1 i) = c i * I1 i / M0 := by
      intro i hi
      have hne : I0 i ≠ 0 := ne_of_gt (hI0 i hi)
      change (c i * I0 i / M0) * (I1 i / I0 i) = c i * I1 i / M0
      field_simp
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_div]
    rfl
  have hsum_m2 : ∑ i ∈ S, lam i * (I2 i / I0 i) = M2 / M0 := by
    have hterm : ∀ i ∈ S, lam i * (I2 i / I0 i) = c i * I2 i / M0 := by
      intro i hi
      have hne : I0 i ≠ 0 := ne_of_gt (hI0 i hi)
      change (c i * I0 i / M0) * (I2 i / I0 i) = c i * I2 i / M0
      field_simp
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_div]
  have hrhs :
      (∑ i ∈ S, lam i * lorenzDim (I0 i) (I1 i) (I2 i)) +
      (∑ i ∈ S, lam i * (seebeckDim (I0 i) (I1 i) - seebeckDim M0 M1) ^ 2) =
      (∑ i ∈ S, lam i * (I2 i / I0 i))
      - 2 * seebeckDim M0 M1 * (∑ i ∈ S, lam i * seebeckDim (I0 i) (I1 i))
      + (seebeckDim M0 M1) ^ 2 * (∑ i ∈ S, lam i) := by
    rw [← Finset.sum_add_distrib, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib,
        ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    unfold lorenzDim seebeckDim
    ring
  rw [hrhs, hsum_m2, hsum_s, hsum_lam]
  unfold lorenzDim seebeckDim
  ring

/-- Constant universal Lorenz floor for any nonnegative mixture of components with `ℓ_i ≥ ℓ_min`. -/
theorem boltzmann_mixture_lorenz_ge_min {ι : Type*} (S : Finset ι)
    (c I0 I1 I2 : ι → ℝ) (ℓ_min : ℝ)
    (hc : ∀ i ∈ S, 0 ≤ c i)
    (hI0 : ∀ i ∈ S, 0 < I0 i)
    (hM0 : 0 < ∑ i ∈ S, c i * I0 i)
    (hmin : ∀ i ∈ S, ℓ_min ≤ lorenzDim (I0 i) (I1 i) (I2 i)) :
    ℓ_min ≤ lorenzDim (∑ i ∈ S, c i * I0 i) (∑ i ∈ S, c i * I1 i) (∑ i ∈ S, c i * I2 i) := by
  set M0 := ∑ i ∈ S, c i * I0 i
  set M1 := ∑ i ∈ S, c i * I1 i
  set M2 := ∑ i ∈ S, c i * I2 i
  set lam := fun i => c i * I0 i / M0
  have hM0ne : M0 ≠ 0 := ne_of_gt hM0
  have hlam_nonneg : ∀ i ∈ S, 0 ≤ lam i := fun i hi =>
    div_nonneg (mul_nonneg (hc i hi) (le_of_lt (hI0 i hi))) (le_of_lt hM0)
  have hsum_lam : ∑ i ∈ S, lam i = 1 := by
    change ∑ i ∈ S, c i * I0 i / M0 = 1
    rw [← Finset.sum_div, div_self hM0ne]
  rw [boltzmann_law_of_total_variance S c I0 I1 I2 hI0 hM0]
  have hvar : 0 ≤ ∑ i ∈ S, lam i * (seebeckDim (I0 i) (I1 i) - seebeckDim M0 M1) ^ 2 :=
    Finset.sum_nonneg fun i hi => mul_nonneg (hlam_nonneg i hi) (sq_nonneg _)
  have h1 : ℓ_min ≤ ∑ i ∈ S, lam i * lorenzDim (I0 i) (I1 i) (I2 i) := by
    calc ℓ_min = (∑ i ∈ S, lam i) * ℓ_min := by rw [hsum_lam, one_mul]
      _ = ∑ i ∈ S, lam i * ℓ_min := Finset.sum_mul S lam ℓ_min
      _ ≤ ∑ i ∈ S, lam i * lorenzDim (I0 i) (I1 i) (I2 i) :=
          Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (hmin i hi) (hlam_nonneg i hi)
  linarith

/-- **Finite-Mixture Convex-Envelope Lower Bound (Theorems 1 & 2):**
    If `g : ℝ → ℝ` is convex on `D` and every extreme ray satisfies `I₂(i)/I₀(i) ≥ g(s(i))` with
    `s(i) ∈ D`, then every nonnegative mixture satisfies `M₂/M₀ ≥ g(s_mix)` and
    `ℓ_mix ≥ g(s_mix) - s_mix²`. -/
theorem boltzmann_mixture_second_moment_convex {ι : Type*} (S : Finset ι)
    (c I0 I1 I2 : ι → ℝ) (D : Set ℝ) (g : ℝ → ℝ)
    (hg : ConvexOn ℝ D g)
    (hc : ∀ i ∈ S, 0 ≤ c i)
    (hI0 : ∀ i ∈ S, 0 < I0 i)
    (hM0 : 0 < ∑ i ∈ S, c i * I0 i)
    (hmem : ∀ i ∈ S, seebeckDim (I0 i) (I1 i) ∈ D)
    (hray : ∀ i ∈ S, g (seebeckDim (I0 i) (I1 i)) ≤ I2 i / I0 i) :
    let M0 := ∑ i ∈ S, c i * I0 i
    let M1 := ∑ i ∈ S, c i * I1 i
    let M2 := ∑ i ∈ S, c i * I2 i
    g (seebeckDim M0 M1) ≤ M2 / M0 ∧
    g (seebeckDim M0 M1) - (seebeckDim M0 M1) ^ 2 ≤ lorenzDim M0 M1 M2 := by
  intro M0 M1 M2
  set lam := fun i => c i * I0 i / M0
  have hM0ne : M0 ≠ 0 := ne_of_gt hM0
  have hlam_nonneg : ∀ i ∈ S, 0 ≤ lam i := fun i hi =>
    div_nonneg (mul_nonneg (hc i hi) (le_of_lt (hI0 i hi))) (le_of_lt hM0)
  have hsum_lam : ∑ i ∈ S, lam i = 1 := by
    change ∑ i ∈ S, c i * I0 i / M0 = 1
    rw [← Finset.sum_div, div_self hM0ne]
  have hsum_s : ∑ i ∈ S, lam i * seebeckDim (I0 i) (I1 i) = seebeckDim M0 M1 := by
    have hterm : ∀ i ∈ S, lam i * seebeckDim (I0 i) (I1 i) = c i * I1 i / M0 := by
      intro i hi
      have hne : I0 i ≠ 0 := ne_of_gt (hI0 i hi)
      change (c i * I0 i / M0) * (I1 i / I0 i) = c i * I1 i / M0
      field_simp
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_div]
    rfl
  have hsum_m2 : ∑ i ∈ S, lam i * (I2 i / I0 i) = M2 / M0 := by
    have hterm : ∀ i ∈ S, lam i * (I2 i / I0 i) = c i * I2 i / M0 := by
      intro i hi
      have hne : I0 i ≠ 0 := ne_of_gt (hI0 i hi)
      change (c i * I0 i / M0) * (I2 i / I0 i) = c i * I2 i / M0
      field_simp
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_div]
  have hjensen :
      g (∑ i ∈ S, lam i * seebeckDim (I0 i) (I1 i)) ≤
      ∑ i ∈ S, lam i * g (seebeckDim (I0 i) (I1 i)) := by
    simpa [smul_eq_mul] using hg.map_sum_le hlam_nonneg hsum_lam hmem
  have hm2_ge : g (seebeckDim M0 M1) ≤ M2 / M0 := by
    calc g (seebeckDim M0 M1)
        = g (∑ i ∈ S, lam i * seebeckDim (I0 i) (I1 i)) := by rw [hsum_s]
      _ ≤ ∑ i ∈ S, lam i * g (seebeckDim (I0 i) (I1 i)) := hjensen
      _ ≤ ∑ i ∈ S, lam i * (I2 i / I0 i) :=
          Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (hray i hi) (hlam_nonneg i hi)
      _ = M2 / M0 := hsum_m2
  refine ⟨hm2_ge, ?_⟩
  unfold lorenzDim seebeckDim at *
  linarith

/-- **Continuous Stieltjes-Mixture Duality (Arbitrary Probability Measure `μ` on Extreme Rays):**
    For *any* probability measure `μ` on an index space `Ω` (such as the normalized Stieltjes
    representation `dλ(t) = I₀(t) dρ(t) / I₀(Σ)` of an arbitrary monotone or convex transport
    distribution `Σ`), if the extreme-ray curve `(s(ω), m₂(ω))` admits a supporting tangent line
    `m₂(ω) ≥ g₀ + α * (s(ω) - s₀)` at the mixture mean `s₀ = ∫ s dμ`, then
    `∫ m₂ dμ ≥ g₀` and `ℓ_mix = ∫ m₂ dμ - s₀² ≥ g₀ - s₀²`. -/
theorem boltzmann_integral_mixture_tangent {Ω : Type*} [MeasurableSpace Ω]
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (s_ray m2_ray : Ω → ℝ) (s0 g0 α : ℝ)
    (hs_int : Integrable s_ray μ) (hm2_int : Integrable m2_ray μ)
    (hmean : ∫ ω, s_ray ω ∂μ = s0)
    (htangent : ∀ ω, g0 + α * (s_ray ω - s0) ≤ m2_ray ω) :
    g0 ≤ ∫ ω, m2_ray ω ∂μ ∧ g0 - s0 ^ 2 ≤ (∫ ω, m2_ray ω ∂μ) - s0 ^ 2 := by
  have hconst_int : Integrable (fun _ : Ω => g0 - α * s0) μ := integrable_const _
  have hlin_int : Integrable (fun ω => g0 + α * (s_ray ω - s0)) μ := by
    have : (fun ω => g0 + α * (s_ray ω - s0)) = fun ω => (g0 - α * s0) + α * s_ray ω := by
      ext ω; ring
    rw [this]
    exact hconst_int.add (hs_int.const_mul α)
  have hint_le : ∫ ω, (g0 + α * (s_ray ω - s0)) ∂μ ≤ ∫ ω, m2_ray ω ∂μ :=
    integral_mono hlin_int hm2_int htangent
  have hint_eq : ∫ ω, (g0 + α * (s_ray ω - s0)) ∂μ = g0 := by
    have hfun : (fun ω => g0 + α * (s_ray ω - s0)) = fun ω => (g0 - α * s0) + α * s_ray ω := by
      ext ω; ring
    rw [hfun, integral_add hconst_int (hs_int.const_mul α), integral_const,
        integral_const_mul, hmean, probReal_univ, one_smul]
    ring
  rw [hint_eq] at hint_le
  exact ⟨hint_le, by linarith⟩

/-- **Exact Sommerfeld Degenerate Floor (`L ≥ max(L₀ - S², 2 (k_B/e)²)`):**
    For any mixture whose extreme rays satisfy `m₂(ω) ≥ π²/3` and `m₂(ω) ≥ s(ω)² + 2`
    (satisfied by every nonnegative convex transport distribution, unipolar or bipolar),
    the dimensionless Lorenz number obeys `ℓ ≥ max(π²/3 - s², 2)`. -/
theorem boltzmann_convex_sommerfeld_floor {Ω : Type*} [MeasurableSpace Ω]
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (s_ray m2_ray : Ω → ℝ) (s0 : ℝ)
    (hs_int : Integrable s_ray μ) (hm2_int : Integrable m2_ray μ)
    (hmean : ∫ ω, s_ray ω ∂μ = s0)
    (hsom : ∀ ω, Real.pi ^ 2 / 3 ≤ m2_ray ω)
    (hnondeg : ∀ ω, s_ray ω ^ 2 + 2 ≤ m2_ray ω) :
    max (Real.pi ^ 2 / 3 - s0 ^ 2) 2 ≤ (∫ ω, m2_ray ω ∂μ) - s0 ^ 2 := by
  have h1 : Real.pi ^ 2 / 3 - s0 ^ 2 ≤ (∫ ω, m2_ray ω ∂μ) - s0 ^ 2 := by
    have h := boltzmann_integral_mixture_tangent μ s_ray m2_ray s0 (Real.pi ^ 2 / 3) 0
      hs_int hm2_int hmean (fun ω => by simpa using hsom ω)
    exact h.2
  have h2 : 2 ≤ (∫ ω, m2_ray ω ∂μ) - s0 ^ 2 := by
    have h := boltzmann_integral_mixture_tangent μ s_ray m2_ray s0 (s0 ^ 2 + 2) (2 * s0)
      hs_int hm2_int hmean (fun ω => by
        have hsq : 0 ≤ (s_ray ω - s0) ^ 2 := sq_nonneg _
        linarith [hnondeg ω])
    linarith [h.2]
  exact max_le h1 h2

/-! ### 4. Global Bounded-TDF Power Factor & Boxcar `zT` Optimality (Theorem 3) -/

/-- Pointwise Neyman–Pearson / Bathtub dominance for the power-factor linear functional. -/
theorem pointwise_power_factor_step {x s0 σ : ℝ} (hs0 : 0 ≤ s0) (h0 : 0 ≤ σ) (h1 : σ ≤ 1) :
    (2 * s0 * x - s0 ^ 2) * σ ≤
      (2 * s0 * x - s0 ^ 2) * (if s0 / 2 ≤ x then (1 : ℝ) else 0) := by
  split_ifs with hx
  · have hpos : 0 ≤ 2 * s0 * x - s0 ^ 2 := by nlinarith
    nlinarith
  · push Not at hx
    have hneg : 2 * s0 * x - s0 ^ 2 ≤ 0 := by nlinarith
    nlinarith

/-- **Global Bounded-TDF Power Factor Optimality (Step Function Dominates All Measurable `0 ≤ TDF ≤ 1`):**
    For *every* transport distribution `TDF : ℝ → ℝ` with `0 ≤ TDF(x) ≤ 1`, positive `I₀(TDF) > 0`,
    and `I₁(TDF) ≥ 0`, letting `t = I₁(TDF) / (2 I₀(TDF))` and `TDF_step = 1_{[t, ∞)}`,
    the power factor satisfies `PF(TDF) ≤ PF(TDF_step)`. Zero calculus-of-variations assumptions! -/
theorem global_bounded_tdf_power_factor_step
    (TDF : ℝ → ℝ)
    (hTDF0 : ∀ x, 0 ≤ TDF x) (hTDF1 : ∀ x, TDF x ≤ 1)
    (hInt0 : Integrable (fun x => fermiWindow x * TDF x) volume)
    (hInt1 : Integrable (fun x => x * fermiWindow x * TDF x) volume)
    (hI0_pos : 0 < ∫ x, fermiWindow x * TDF x)
    (hI1_nonneg : 0 ≤ ∫ x, x * fermiWindow x * TDF x)
    (hStepInt0 : Integrable (fun x => fermiWindow x * (if (∫ y, y * fermiWindow y * TDF y) / (2 * ∫ y, fermiWindow y * TDF y) ≤ x then (1 : ℝ) else 0)) volume)
    (hStepInt1 : Integrable (fun x => x * fermiWindow x * (if (∫ y, y * fermiWindow y * TDF y) / (2 * ∫ y, fermiWindow y * TDF y) ≤ x then (1 : ℝ) else 0)) volume)
    (hStepI0_pos : 0 < ∫ x, fermiWindow x * (if (∫ y, y * fermiWindow y * TDF y) / (2 * ∫ y, fermiWindow y * TDF y) ≤ x then (1 : ℝ) else 0)) :
    let I0 := ∫ x, fermiWindow x * TDF x
    let I1 := ∫ x, x * fermiWindow x * TDF x
    let t := I1 / (2 * I0)
    let S0 := ∫ x, fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)
    let S1 := ∫ x, x * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)
    powerFactorDim I0 I1 ≤ powerFactorDim S0 S1 := by
  intro I0 I1 t S0 S1
  set s0 := I1 / I0
  have hs0_nonneg : 0 ≤ s0 := div_nonneg hI1_nonneg (le_of_lt hI0_pos)
  have ht_eq : t = s0 / 2 := by
    change I1 / (2 * I0) = (I1 / I0) / 2
    ring
  have hpw : ∀ x, (2 * s0 * x - s0 ^ 2) * fermiWindow x * TDF x ≤
      (2 * s0 * x - s0 ^ 2) * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0) := by
    intro x
    rw [ht_eq]
    have hw : 0 ≤ fermiWindow x := le_of_lt (fermiWindow_pos x)
    have hcore := pointwise_power_factor_step (x := x) hs0_nonneg (hTDF0 x) (hTDF1 x)
    have hmul := mul_le_mul_of_nonneg_right hcore hw
    linarith
  have hLHS_int : Integrable (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * TDF x) volume := by
    have : (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * TDF x) =
        fun x => (2 * s0) * (x * fermiWindow x * TDF x) - s0 ^ 2 * (fermiWindow x * TDF x) := by
      ext x; ring
    rw [this]
    exact (hInt1.const_mul (2 * s0)).sub (hInt0.const_mul (s0 ^ 2))
  have hRHS_int : Integrable (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)) volume := by
    have : (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)) =
        fun x => (2 * s0) * (x * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0))
          - s0 ^ 2 * (fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)) := by
      ext x; ring
    rw [this]
    exact (hStepInt1.const_mul (2 * s0)).sub (hStepInt0.const_mul (s0 ^ 2))
  have hint := integral_mono hLHS_int hRHS_int hpw
  have hLHS_eval : ∫ x, (2 * s0 * x - s0 ^ 2) * fermiWindow x * TDF x = 2 * s0 * I1 - s0 ^ 2 * I0 := by
    have : (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * TDF x) =
        fun x => (2 * s0) * (x * fermiWindow x * TDF x) - s0 ^ 2 * (fermiWindow x * TDF x) := by
      ext x; ring
    rw [this, integral_sub (hInt1.const_mul (2 * s0)) (hInt0.const_mul (s0 ^ 2)),
        integral_const_mul, integral_const_mul]
  have hRHS_eval : ∫ x, (2 * s0 * x - s0 ^ 2) * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0) =
      2 * s0 * S1 - s0 ^ 2 * S0 := by
    have : (fun x => (2 * s0 * x - s0 ^ 2) * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)) =
        fun x => (2 * s0) * (x * fermiWindow x * (if t ≤ x then (1 : ℝ) else 0))
          - s0 ^ 2 * (fermiWindow x * (if t ≤ x then (1 : ℝ) else 0)) := by
      ext x; ring
    rw [this, integral_sub (hStepInt1.const_mul (2 * s0)) (hStepInt0.const_mul (s0 ^ 2)),
        integral_const_mul, integral_const_mul]
  rw [hLHS_eval, hRHS_eval] at hint
  have hPF_eq : powerFactorDim I0 I1 = 2 * s0 * I1 - s0 ^ 2 * I0 := by
    unfold powerFactorDim s0
    have hne : I0 ≠ 0 := ne_of_gt hI0_pos
    field_simp
    ring
  have hStep_quad : 2 * s0 * S1 - s0 ^ 2 * S0 ≤ powerFactorDim S0 S1 := by
    unfold powerFactorDim
    have hS0ne : S0 ≠ 0 := ne_of_gt hStepI0_pos
    have hsq : 0 ≤ (S1 - s0 * S0) ^ 2 / S0 := div_nonneg (sq_nonneg _) (le_of_lt hStepI0_pos)
    have hid : S1 ^ 2 / S0 - (2 * s0 * S1 - s0 ^ 2 * S0) = (S1 - s0 * S0) ^ 2 / S0 := by
      field_simp; ring
    linarith
  linarith

/-- Pointwise quadratic Bathtub dominance for the `zT` dual linear functional. -/
theorem pointwise_zT_boxcar {x α β σ : ℝ}
    (hβ : 0 < β) (hη : α * β < 1) (h0 : 0 ≤ σ) (h1 : σ ≤ 1) :
    let d := Real.sqrt (1 - α * β)
    let a := (1 - d) / β
    let b := (1 + d) / β
    (2 * x - α - β * x ^ 2) * σ ≤
      (2 * x - α - β * x ^ 2) * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0) := by
  intro d a b
  have hdisc : 0 < 1 - α * β := by linarith
  have hd_sq : d ^ 2 = 1 - α * β := Real.sq_sqrt (le_of_lt hdisc)
  have hβne : β ≠ 0 := ne_of_gt hβ
  have hfact : 2 * x - α - β * x ^ 2 = β * (x - a) * (b - x) := by
    unfold a b
    field_simp
    nlinarith [hd_sq]
  split_ifs with hab
  · have hpos : 0 ≤ 2 * x - α - β * x ^ 2 := by
      rw [hfact]
      exact mul_nonneg (mul_nonneg (le_of_lt hβ) (by linarith [hab.1])) (by linarith [hab.2])
    nlinarith
  · have hneg : 2 * x - α - β * x ^ 2 ≤ 0 := by
      rw [hfact]
      have ha_le_b : a ≤ b := by
        unfold a b
        have hd_nonneg : 0 ≤ d := Real.sqrt_nonneg _
        exact div_le_div_of_nonneg_right (by linarith) (le_of_lt hβ)
      rcases not_and_or.mp hab with hlt | hgt
      · push Not at hlt
        have h1' : x - a ≤ 0 := by linarith
        have h2' : 0 ≤ b - x := by linarith
        nlinarith [mul_nonpos_of_nonneg_of_nonpos (le_of_lt hβ) h1']
      · push Not at hgt
        have h1' : 0 ≤ x - a := by linarith
        have h2' : b - x ≤ 0 := by linarith
        nlinarith [mul_nonneg (le_of_lt hβ) h1']
    nlinarith

/-- **Global Bounded-TDF `zT` Optimality (Boxcar Dominates All Measurable `0 ≤ TDF ≤ 1`):**
    For *every* measurable `0 ≤ TDF(x) ≤ 1` and lattice thermal conductivity parameter `γ > 0`,
    with positive `I₀, I₁, ℓ > 0`, letting `α = I₁/I₀`, `β = I₁/(I₂ + γ)`,
    `a = (1 - √(1 - αβ))/β`, `b = (1 + √(1 - αβ))/β`, and `TDF_box = 1_{[a, b]}`,
    the figure of merit satisfies `zT(TDF; γ) ≤ zT(TDF_box; γ)`. -/
theorem global_bounded_tdf_zT_boxcar
    (TDF : ℝ → ℝ) (γ : ℝ)
    (hγ : 0 < γ)
    (hTDF0 : ∀ x, 0 ≤ TDF x) (hTDF1 : ∀ x, TDF x ≤ 1)
    (hInt0 : Integrable (fun x => fermiWindow x * TDF x) volume)
    (hInt1 : Integrable (fun x => x * fermiWindow x * TDF x) volume)
    (hInt2 : Integrable (fun x => x ^ 2 * fermiWindow x * TDF x) volume)
    (hI0_pos : 0 < ∫ x, fermiWindow x * TDF x)
    (hI1_pos : 0 < ∫ x, x * fermiWindow x * TDF x)
    (hL_pos : 0 < lorenzDim (∫ x, fermiWindow x * TDF x)
                            (∫ x, x * fermiWindow x * TDF x)
                            (∫ x, x ^ 2 * fermiWindow x * TDF x))
    (a b : ℝ)
    (ha_def : a = (1 - Real.sqrt (1 - ((∫ x, x * fermiWindow x * TDF x) / (∫ x, fermiWindow x * TDF x)) *
                                      ((∫ x, x * fermiWindow x * TDF x) / ((∫ x, x ^ 2 * fermiWindow x * TDF x) + γ)))) /
                  ((∫ x, x * fermiWindow x * TDF x) / ((∫ x, x ^ 2 * fermiWindow x * TDF x) + γ)))
    (hb_def : b = (1 + Real.sqrt (1 - ((∫ x, x * fermiWindow x * TDF x) / (∫ x, fermiWindow x * TDF x)) *
                                      ((∫ x, x * fermiWindow x * TDF x) / ((∫ x, x ^ 2 * fermiWindow x * TDF x) + γ)))) /
                  ((∫ x, x * fermiWindow x * TDF x) / ((∫ x, x ^ 2 * fermiWindow x * TDF x) + γ)))
    (hBoxInt0 : Integrable (fun x => fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) volume)
    (hBoxInt1 : Integrable (fun x => x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) volume)
    (hBoxInt2 : Integrable (fun x => x ^ 2 * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) volume)
    (hBoxI0_pos : 0 < ∫ x, fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
    (hBoxL_pos : 0 < lorenzDim (∫ x, fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
                               (∫ x, x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
                               (∫ x, x ^ 2 * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))) :
    let I0 := ∫ x, fermiWindow x * TDF x
    let I1 := ∫ x, x * fermiWindow x * TDF x
    let I2 := ∫ x, x ^ 2 * fermiWindow x * TDF x
    let B0 := ∫ x, fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)
    let B1 := ∫ x, x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)
    let B2 := ∫ x, x ^ 2 * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)
    figureOfMerit I0 I1 I2 γ ≤ figureOfMerit B0 B1 B2 γ := by
  intro I0 I1 I2 B0 B1 B2
  have hI2_ge : I1 ^ 2 / I0 < I2 := by
    have h : 0 < I2 / I0 - (I1 / I0) ^ 2 := hL_pos
    have hmul : 0 < (I2 / I0 - (I1 / I0) ^ 2) * I0 := mul_pos h hI0_pos
    have hne : I0 ≠ 0 := ne_of_gt hI0_pos
    have hid : (I2 / I0 - (I1 / I0) ^ 2) * I0 = I2 - I1 ^ 2 / I0 := by field_simp
    linarith
  have hI2γ_pos : 0 < I2 + γ := by
    have : 0 ≤ I1 ^ 2 / I0 := div_nonneg (sq_nonneg I1) (le_of_lt hI0_pos)
    linarith
  set α := I1 / I0
  set β := I1 / (I2 + γ)
  have hα_pos : 0 < α := div_pos hI1_pos hI0_pos
  have hβ_pos : 0 < β := div_pos hI1_pos hI2γ_pos
  have hη_lt1 : α * β < 1 := by
    unfold α β
    have hden : 0 < I0 * (I2 + γ) := mul_pos hI0_pos hI2γ_pos
    have hnum : I1 ^ 2 < I0 * (I2 + γ) := by
      have h1 : I1 ^ 2 < I0 * I2 := by
        have := (div_lt_iff₀ hI0_pos).mp hI2_ge
        linarith
      nlinarith
    have hid : (I1 / I0) * (I1 / (I2 + γ)) = I1 ^ 2 / (I0 * (I2 + γ)) := by
      have h1 : I0 ≠ 0 := ne_of_gt hI0_pos
      have h2 : I2 + γ ≠ 0 := ne_of_gt hI2γ_pos
      field_simp
    rw [hid, div_lt_one hden]
    exact hnum
  have hpw : ∀ x, (2 * x - α - β * x ^ 2) * fermiWindow x * TDF x ≤
      (2 * x - α - β * x ^ 2) * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0) := by
    intro x
    have hw : 0 ≤ fermiWindow x := le_of_lt (fermiWindow_pos x)
    have hcore := pointwise_zT_boxcar (x := x) hβ_pos hη_lt1 (hTDF0 x) (hTDF1 x)
    dsimp only at hcore
    rw [← ha_def, ← hb_def] at hcore
    have hmul := mul_le_mul_of_nonneg_right hcore hw
    linarith
  have hLHS_int : Integrable (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x * TDF x) volume := by
    have : (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x * TDF x) =
        fun x => 2 * (x * fermiWindow x * TDF x) - α * (fermiWindow x * TDF x)
          - β * (x ^ 2 * fermiWindow x * TDF x) := by ext x; ring
    rw [this]
    exact ((hInt1.const_mul 2).sub (hInt0.const_mul α)).sub (hInt2.const_mul β)
  have hRHS_int : Integrable (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x *
      (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) volume := by
    have : (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x *
        (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) =
        fun x => 2 * (x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
          - α * (fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
          - β * (x ^ 2 * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) := by ext x; ring
    rw [this]
    exact ((hBoxInt1.const_mul 2).sub (hBoxInt0.const_mul α)).sub (hBoxInt2.const_mul β)
  have hint := integral_mono hLHS_int hRHS_int hpw
  have hLHS_eval : ∫ x, (2 * x - α - β * x ^ 2) * fermiWindow x * TDF x = 2 * I1 - α * I0 - β * I2 := by
    have h12 : Integrable (fun x => 2 * (x * fermiWindow x * TDF x) - α * (fermiWindow x * TDF x)) volume :=
      (hInt1.const_mul 2).sub (hInt0.const_mul α)
    have : (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x * TDF x) =
        fun x => (2 * (x * fermiWindow x * TDF x) - α * (fermiWindow x * TDF x))
          - β * (x ^ 2 * fermiWindow x * TDF x) := by ext x; ring
    rw [this, integral_sub h12 (hInt2.const_mul β),
        integral_sub (hInt1.const_mul 2) (hInt0.const_mul α),
        integral_const_mul, integral_const_mul, integral_const_mul]
  have hRHS_eval : ∫ x, (2 * x - α - β * x ^ 2) * fermiWindow x *
      (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0) = 2 * B1 - α * B0 - β * B2 := by
    have h12 : Integrable (fun x => 2 * (x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) -
        α * (fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))) volume :=
      (hBoxInt1.const_mul 2).sub (hBoxInt0.const_mul α)
    have : (fun x => (2 * x - α - β * x ^ 2) * fermiWindow x *
        (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) =
        fun x => (2 * (x * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0))
          - α * (fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)))
          - β * (x ^ 2 * fermiWindow x * (if a ≤ x ∧ x ≤ b then (1 : ℝ) else 0)) := by ext x; ring
    rw [this, integral_sub h12 (hBoxInt2.const_mul β),
        integral_sub (hBoxInt1.const_mul 2) (hBoxInt0.const_mul α),
        integral_const_mul, integral_const_mul, integral_const_mul]
  rw [hLHS_eval, hRHS_eval] at hint
  have hLHS_zero : 2 * I1 - α * I0 - β * (I2 + γ) = 0 := by
    unfold α β
    have h1 : I0 ≠ 0 := ne_of_gt hI0_pos
    have h2 : I2 + γ ≠ 0 := ne_of_gt hI2γ_pos
    field_simp; ring
  have hBox_dual : α * B0 + β * (B2 + γ) ≤ 2 * B1 := by linarith
  have hB2γ_pos : 0 < B2 + γ := by
    have h : 0 < B2 / B0 - (B1 / B0) ^ 2 := hBoxL_pos
    have hmul : 0 < (B2 / B0 - (B1 / B0) ^ 2) * B0 := mul_pos h hBoxI0_pos
    have hne : B0 ≠ 0 := ne_of_gt hBoxI0_pos
    have hid : (B2 / B0 - (B1 / B0) ^ 2) * B0 = B2 - B1 ^ 2 / B0 := by field_simp
    have hsq : 0 ≤ B1 ^ 2 / B0 := div_nonneg (sq_nonneg B1) (le_of_lt hBoxI0_pos)
    linarith
  have hB1_pos : 0 < B1 := by
    have h1 : 0 < α * B0 := mul_pos hα_pos hBoxI0_pos
    have h2 : 0 < β * (B2 + γ) := mul_pos hβ_pos hB2γ_pos
    linarith
  -- AM–GM: 4 * α * β * B0 * (B2 + γ) ≤ (α * B0 + β * (B2 + γ))² ≤ 4 * B1²
  have hamgm : 4 * (α * β) * (B0 * (B2 + γ)) ≤ (2 * B1) ^ 2 := by
    have hsq : 0 ≤ (α * B0 - β * (B2 + γ)) ^ 2 := sq_nonneg _
    have h1 : 4 * (α * β) * (B0 * (B2 + γ)) ≤ (α * B0 + β * (B2 + γ)) ^ 2 := by nlinarith
    have h2 : (α * B0 + β * (B2 + γ)) ^ 2 ≤ (2 * B1) ^ 2 := by
      have hpos : 0 ≤ α * B0 + β * (B2 + γ) := by
        nlinarith [mul_pos hα_pos hBoxI0_pos, mul_pos hβ_pos hB2γ_pos]
      nlinarith
    linarith
  have heta : I1 ^ 2 / (I0 * (I2 + γ)) ≤ B1 ^ 2 / (B0 * (B2 + γ)) := by
    have heq : I1 ^ 2 / (I0 * (I2 + γ)) = α * β := by
      unfold α β
      have h1 : I0 ≠ 0 := ne_of_gt hI0_pos
      have h2 : I2 + γ ≠ 0 := ne_of_gt hI2γ_pos
      field_simp
    rw [heq, le_div_iff₀ (mul_pos hBoxI0_pos hB2γ_pos)]
    linarith
  exact figureOfMerit_le_of_eta_le hI0_pos hL_pos hBoxI0_pos hBoxL_pos (le_of_lt hγ) heta

/-! ### 5. Exact Analytical Convexity Engine for the Infinite Power-Law Hierarchy `p = 0, 1, 2, ...`

Proves the two universal derivative-cancellation identities that establish global strict convexity
of `s ↦ m₂^(p)(t(s))` on `(-∞, +∞)` for **every** positive continuous weight `w(x) > 0` and
**every** order `p ∈ ℕ`, with zero numerical approximation:
- **Base case (`p = 0`, Heaviside step):** `d/dt [(m₂ - t²)/(s - t)] = 1 + ℓ / (s - t)² > 1 > 0`.
- **Inductive step (`p → p + 1`, e.g. ramp `p = 1`, quadratic `p = 2`, ...):**
  `d/dt [(m₂_{p+1} - m₂_p)/(s_{p+1} - s_p)] = (s_p'(t) / (s_{p+1} - s_p)) * (slope_{p+1} - slope_p) > 0`.
-/

/-- **Base-Case Derivative Cancellation (`p = 0`, Step Family):**
    Whenever `I_n'(t) = -t^n w(t)` with `I₀(t) > 0`, `s(t) > t`, and `ℓ(t) = m₂(t) - s(t)² > 0`,
    the slope `slope₀(t) = (m₂(t) - t²) / (s(t) - t)` satisfies the exact universal identity
    `slope₀'(t) = 1 + ℓ(t) / (s(t) - t)² > 1 > 0` (independent of the shape of `w > 0`). -/
theorem step_slope_deriv_gt_one
    (I0 I1 I2 : ℝ → ℝ) (t w : ℝ)
    (hI0 : 0 < I0 t)
    (hd0 : HasDerivAt I0 (-w) t)
    (hd1 : HasDerivAt I1 (-t * w) t)
    (hd2 : HasDerivAt I2 (-(t ^ 2) * w) t)
    (hs_gt : t < I1 t / I0 t)
    (hL_pos : 0 < lorenzDim (I0 t) (I1 t) (I2 t)) :
    let s := fun u => I1 u / I0 u
    let m2 := fun u => I2 u / I0 u
    let slope := fun u => (m2 u - u ^ 2) / (s u - u)
    HasDerivAt slope (1 + lorenzDim (I0 t) (I1 t) (I2 t) / (s t - t) ^ 2) t ∧
    1 < 1 + lorenzDim (I0 t) (I1 t) (I2 t) / (s t - t) ^ 2 := by
  intro s m2 slope
  have hI0ne : I0 t ≠ 0 := ne_of_gt hI0
  have hst_pos : 0 < s t - t := sub_pos.mpr hs_gt
  have hst_ne : s t - t ≠ 0 := ne_of_gt hst_pos
  have hds : HasDerivAt s (((-t * w) * I0 t - I1 t * (-w)) / I0 t ^ 2) t :=
    hd1.div hd0 hI0ne
  have hdm2 : HasDerivAt m2 (((-(t ^ 2) * w) * I0 t - I2 t * (-w)) / I0 t ^ 2) t :=
    hd2.div hd0 hI0ne
  have hd_num : HasDerivAt (fun u => m2 u - u ^ 2)
      (((-(t ^ 2) * w) * I0 t - I2 t * (-w)) / I0 t ^ 2 - 2 * t) t := by
    have hsq : HasDerivAt (fun u : ℝ => u ^ 2) (2 * t) t := by
      have hm := (hasDerivAt_id t).mul (hasDerivAt_id t)
      convert hm using 1
      · ext u; simp only [Pi.mul_apply, id_eq]; ring
      · simp only [id_eq]; ring
    exact hdm2.sub hsq
  have hd_den : HasDerivAt (fun u => s u - u)
      (((-t * w) * I0 t - I1 t * (-w)) / I0 t ^ 2 - 1) t :=
    hds.sub (hasDerivAt_id t)
  have hd_slope := hd_num.div hd_den hst_ne
  refine ⟨?_, ?_⟩
  · convert hd_slope using 1
    have h1 : (((-(t ^ 2) * w) * I0 t - I2 t * (-w)) / I0 t ^ 2) = (w / I0 t) * (m2 t - t ^ 2) := by
      unfold m2; field_simp [hI0ne]; ring
    have h2 : (((-t * w) * I0 t - I1 t * (-w)) / I0 t ^ 2) = (w / I0 t) * (s t - t) := by
      unfold s; field_simp [hI0ne]; ring
    rw [h1, h2]
    have hl : lorenzDim (I0 t) (I1 t) (I2 t) = m2 t - s t ^ 2 := rfl
    rw [hl]
    field_simp [hst_ne]
    ring
  · have hpos : 0 < lorenzDim (I0 t) (I1 t) (I2 t) / (s t - t) ^ 2 :=
      div_pos hL_pos (sq_pos_of_pos hst_pos)
    linarith

/-- **Inductive Derivative Cancellation (`p → p + 1`, Ramp & All Higher Power-Law Families):**
    Whenever `R_n'(t) = -c * I_n(t)` (with `c = p + 1`), `s_p'(t) = ds_p > 0`,
    `m_{2,p}'(t) = slope_p * ds_p`, `s_{p+1}(t) > s_p(t)`, and `slope_{p+1}(t) > slope_p`,
    the `R_n'` terms cancel identically and `slope_{p+1}'(t) = (ds_p / (s_{p+1} - s_p)) * (slope_{p+1} - slope_p) > 0`. -/
theorem inductive_slope_deriv_pos
    (R0 R1 R2 s_p m2_p : ℝ → ℝ) (t c I0_t I1_t I2_t ds_p slope_p : ℝ)
    (hR0 : 0 < R0 t) (hI0 : 0 < I0_t)
    (hsp_eq : s_p t = I1_t / I0_t) (hm2p_eq : m2_p t = I2_t / I0_t)
    (hdR0 : HasDerivAt R0 (-c * I0_t) t)
    (hdR1 : HasDerivAt R1 (-c * I1_t) t)
    (hdR2 : HasDerivAt R2 (-c * I2_t) t)
    (hdsp : HasDerivAt s_p ds_p t)
    (hdm2p : HasDerivAt m2_p (slope_p * ds_p) t)
    (hds_pos : 0 < ds_p)
    (hs_gt : s_p t < R1 t / R0 t)
    (hslope_gt : slope_p < (R2 t / R0 t - m2_p t) / (R1 t / R0 t - s_p t)) :
    let s1 := fun u => R1 u / R0 u
    let m21 := fun u => R2 u / R0 u
    let slope1 := fun u => (m21 u - m2_p u) / (s1 u - s_p u)
    HasDerivAt slope1 ((ds_p / (s1 t - s_p t)) * (slope1 t - slope_p)) t ∧
    0 < (ds_p / (s1 t - s_p t)) * (slope1 t - slope_p) := by
  intro s1 m21 slope1
  have hR0ne : R0 t ≠ 0 := ne_of_gt hR0
  have hI0ne : I0_t ≠ 0 := ne_of_gt hI0
  have hdiff_pos : 0 < s1 t - s_p t := sub_pos.mpr hs_gt
  have hdiff_ne : s1 t - s_p t ≠ 0 := ne_of_gt hdiff_pos
  have hds1 : HasDerivAt s1 (((-c * I1_t) * R0 t - R1 t * (-c * I0_t)) / R0 t ^ 2) t :=
    hdR1.div hdR0 hR0ne
  have hdm21 : HasDerivAt m21 (((-c * I2_t) * R0 t - R2 t * (-c * I0_t)) / R0 t ^ 2) t :=
    hdR2.div hdR0 hR0ne
  have hd_num := hdm21.sub hdm2p
  have hd_den := hds1.sub hdsp
  have hd_slope := hd_num.div hd_den hdiff_ne
  refine ⟨?_, ?_⟩
  · convert hd_slope using 1
    simp only [Pi.sub_apply]
    have h1 : (((-c * I2_t) * R0 t - R2 t * (-c * I0_t)) / R0 t ^ 2) =
        (c * I0_t / R0 t) * (m21 t - m2_p t) := by
      unfold m21; rw [hm2p_eq]; field_simp [hR0ne, hI0ne]; ring
    have h2 : (((-c * I1_t) * R0 t - R1 t * (-c * I0_t)) / R0 t ^ 2) =
        (c * I0_t / R0 t) * (s1 t - s_p t) := by
      unfold s1; rw [hsp_eq]; field_simp [hR0ne, hI0ne]; ring
    rw [h1, h2]
    unfold slope1
    field_simp [hdiff_ne]
    ring
  · have h1 : 0 < ds_p / (s1 t - s_p t) := div_pos hds_pos hdiff_pos
    have h2 : 0 < slope1 t - slope_p := sub_pos.mpr hslope_gt
    exact mul_pos h1 h2

/-! ### 6. Bathtub Boxcar Endpoint Characterization & Physical Band/Scattering Convexity Theorems -/

/-- **Bathtub Boxcar Endpoint Bounds & Vieta Fixed-Point Relations:**
    For any `α > 0`, `β > 0` with `α * β < 1`, the Bathtub boxcar endpoints
    `a = (1 - √(1 - α β)) / β` and `b = (1 + √(1 - α β)) / β` satisfy
    `0 < a`, `a < b`, `a + b = 2 / β`, and `a * b = α / β`. -/
theorem bathtub_boxcar_endpoints_pos_and_vieta {α β : ℝ}
    (hα : 0 < α) (hβ : 0 < β) (hη : α * β < 1) :
    let d := Real.sqrt (1 - α * β)
    let a := (1 - d) / β
    let b := (1 + d) / β
    0 < a ∧ a < b ∧ a + b = 2 / β ∧ a * b = α / β := by
  intro d a b
  have hdisc : 0 < 1 - α * β := by linarith
  have hd_pos : 0 < d := Real.sqrt_pos.mpr hdisc
  have hd_sq : d ^ 2 = 1 - α * β := Real.sq_sqrt (le_of_lt hdisc)
  have hd_lt1 : d < 1 := by
    have h1 : d ^ 2 < 1 ^ 2 := by nlinarith [mul_pos hα hβ]
    nlinarith [hd_pos]
  have hβne : β ≠ 0 := ne_of_gt hβ
  refine ⟨div_pos (by linarith) hβ, ?_, ?_, ?_⟩
  · exact div_lt_div_of_pos_right (by linarith) hβ
  · unfold a b; field_simp [hβne]; ring
  · unfold a b; field_simp [hβne]; nlinarith [hd_sq]

/-- **3D Kane Band under Acoustic-Phonon Scattering (`τ ∝ 1/g(E)`):**
    The reduced TDF `f(u) = u(1 + u) / (1 + 2u)²` (with `u = α E ≥ 0`) satisfies the exact identity
    `f(u) = (1/4)(1 - (1 + 2u)⁻²)`, hence is strictly bounded above by `1/4` (finite physical `Σ_max`),
    strictly increasing (`f'(u) = (1 + 2u)⁻³ > 0`, obeying Theorem 1), and strictly concave
    (`f''(u) = -6(1 + 2u)⁻⁴ < 0`, violating convexity of Theorem 2). -/
theorem kane_acoustic_bounded_monotone_concave {u : ℝ} (hu : 0 ≤ u) :
    let f := fun x : ℝ => x * (1 + x) / (1 + 2 * x) ^ 2
    let f' := fun x : ℝ => 1 / (1 + 2 * x) ^ 3
    f u = (1 - (1 + 2 * u) ^ (-2 : ℤ)) / 4 ∧
    0 ≤ f u ∧ f u < 1 / 4 ∧
    HasDerivAt f (f' u) u ∧ 0 < f' u ∧
    HasDerivAt f' (-6 / (1 + 2 * u) ^ 4) u ∧ -6 / (1 + 2 * u) ^ 4 < 0 := by
  intro f f'
  have hpos : 0 < 1 + 2 * u := by linarith
  have hne : 1 + 2 * u ≠ 0 := ne_of_gt hpos
  have hid : ∀ x : ℝ, 1 + 2 * x ≠ 0 → f x = (1 - ((1 + 2 * x) ^ 2)⁻¹) / 4 := by
    intro x hx
    unfold f
    have hx2 : (1 + 2 * x) ^ 2 ≠ 0 := pow_ne_zero 2 hx
    rw [div_eq_div_iff hx2 (by norm_num)]
    have hmul : (1 - ((1 + 2 * x) ^ 2)⁻¹) * (1 + 2 * x) ^ 2 = (1 + 2 * x) ^ 2 - 1 := by
      rw [sub_mul, one_mul, inv_mul_cancel₀ hx2]
    linarith [show x * (1 + x) * 4 = (1 + 2 * x) ^ 2 - 1 by ring]
  have hf_eq : f u = (1 - (1 + 2 * u) ^ (-2 : ℤ)) / 4 := by
    rw [hid u hne, zpow_neg, zpow_two, ← sq]
  have hf_nonneg : 0 ≤ f u := div_nonneg (mul_nonneg hu (by linarith)) (sq_nonneg _)
  have hf_lt : f u < 1 / 4 := by
    rw [hid u hne]
    have hinv : 0 < ((1 + 2 * u) ^ 2)⁻¹ := inv_pos.mpr (sq_pos_of_pos hpos)
    linarith
  have hd_lin : HasDerivAt (fun x : ℝ => 1 + 2 * x) 2 u := by
    have h1 := (hasDerivAt_const u (1 : ℝ)).add ((hasDerivAt_id u).const_mul 2)
    convert h1 using 1
    · ext x; simp only [Pi.add_apply, id_eq]
    · ring
  have hd_sq : HasDerivAt (fun x : ℝ => (1 + 2 * x) ^ 2) (4 * (1 + 2 * u)) u := by
    have hm := hd_lin.mul hd_lin
    convert hm using 1
    · ext x; simp only [Pi.mul_apply]; ring
    · ring
  have hd_f : HasDerivAt f (f' u) u := by
    have hd_num : HasDerivAt (fun x : ℝ => x * (1 + x)) (1 + 2 * u) u := by
      have hm := (hasDerivAt_id u).mul ((hasDerivAt_const u (1 : ℝ)).add (hasDerivAt_id u))
      convert hm using 1
      · ext x; simp only [Pi.mul_apply, Pi.add_apply, id_eq]
      · simp only [Pi.add_apply, id_eq]; ring
    have hd_div := hd_num.div hd_sq (pow_ne_zero 2 hne)
    convert hd_div using 1
    unfold f'
    field_simp [hne]
    ring
  have hd_cu : HasDerivAt (fun x : ℝ => (1 + 2 * x) ^ 3) (6 * (1 + 2 * u) ^ 2) u := by
    have hm := hd_sq.mul hd_lin
    convert hm using 1
    · ext x; simp only [Pi.mul_apply]; ring
    · ring
  have hd_f' : HasDerivAt f' (-6 / (1 + 2 * u) ^ 4) u := by
    have hd_inv := (hasDerivAt_const u (1 : ℝ)).div hd_cu (pow_ne_zero 3 hne)
    convert hd_inv using 1
    field_simp [hne]
    ring
  refine ⟨hf_eq, hf_nonneg, hf_lt, hd_f, div_pos one_pos (pow_pos hpos 3), hd_f', ?_⟩
  exact div_neg_of_neg_of_pos (by norm_num) (pow_pos hpos 4)

/-- **3D Parabolic Band with Matthiessen Acoustic + Polar Optical Scattering:**
    `f(u) = u² / (u + 1)` is strictly increasing and strictly convex (`f''(u) = 2 / (u + 1)³ > 0`)
    for all `u > 0`. -/
theorem matthiessen_acoustic_optical_convex {u : ℝ} (hu : 0 < u) :
    let f := fun x : ℝ => x ^ 2 / (x + 1)
    let f' := fun x : ℝ => x * (x + 2) / (x + 1) ^ 2
    HasDerivAt f (f' u) u ∧ 0 < f' u ∧
    HasDerivAt f' (2 / (u + 1) ^ 3) u ∧ 0 < 2 / (u + 1) ^ 3 := by
  intro f f'
  have hpos : 0 < u + 1 := by linarith
  have hne : u + 1 ≠ 0 := ne_of_gt hpos
  have hd_u1 : HasDerivAt (fun x : ℝ => x + 1) 1 u := by
    have h1 := (hasDerivAt_id u).add (hasDerivAt_const u (1 : ℝ))
    convert h1 using 1
    · ext x; simp only [Pi.add_apply, id_eq]
    · ring
  have hd_u2 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * u) u := by
    have hm := (hasDerivAt_id u).mul (hasDerivAt_id u)
    convert hm using 1
    · ext x; simp only [Pi.mul_apply, id_eq]; ring
    · simp only [id_eq]; ring
  have hd_f : HasDerivAt f (f' u) u := by
    have hd := hd_u2.div hd_u1 hne
    convert hd using 1
    unfold f'; field_simp [hne]; ring
  have hd_num : HasDerivAt (fun x : ℝ => x * (x + 2)) (2 * u + 2) u := by
    have hm := (hasDerivAt_id u).mul ((hasDerivAt_id u).add (hasDerivAt_const u (2 : ℝ)))
    convert hm using 1
    · ext x; simp only [Pi.mul_apply, Pi.add_apply, id_eq]
    · simp only [Pi.add_apply, id_eq]; ring
  have hd_den : HasDerivAt (fun x : ℝ => (x + 1) ^ 2) (2 * (u + 1)) u := by
    have hm := hd_u1.mul hd_u1
    convert hm using 1
    · ext x; simp only [Pi.mul_apply]; ring
    · ring
  have hd_f' : HasDerivAt f' (2 / (u + 1) ^ 3) u := by
    have hd := hd_num.div hd_den (pow_ne_zero 2 hne)
    convert hd using 1
    field_simp [hne]; ring
  refine ⟨hd_f, div_pos (mul_pos hu (by linarith)) (sq_pos_of_pos hpos), hd_f',
    div_pos (by norm_num) (pow_pos hpos 3)⟩

/-- **3D Parabolic Band with Matthiessen Acoustic + Ionized-Impurity Scattering:**
    `f(u) = u³ / (u² + 1)` is strictly increasing for all `u > 0` (`f'(u) = u²(u²+3)/(u²+1)² > 0`,
    obeying Theorem 1 globally), with exact second derivative `f''(u) = 2 u (3 - u²) / (u² + 1)³`,
    so it is strictly convex for `0 < u < √3` and strictly concave for `u > √3`. -/
theorem matthiessen_acoustic_impurity_inflection {u : ℝ} (hu : 0 < u) :
    let f := fun x : ℝ => x ^ 3 / (x ^ 2 + 1)
    let f' := fun x : ℝ => x ^ 2 * (x ^ 2 + 3) / (x ^ 2 + 1) ^ 2
    HasDerivAt f (f' u) u ∧ 0 < f' u ∧
    HasDerivAt f' (2 * u * (3 - u ^ 2) / (u ^ 2 + 1) ^ 3) u := by
  intro f f'
  have hpos : 0 < u ^ 2 + 1 := by positivity
  have hne : u ^ 2 + 1 ≠ 0 := ne_of_gt hpos
  have hd_u2 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * u) u := by
    have hm := (hasDerivAt_id u).mul (hasDerivAt_id u)
    convert hm using 1
    · ext x; simp only [Pi.mul_apply, id_eq]; ring
    · simp only [id_eq]; ring
  have hd_u3 : HasDerivAt (fun x : ℝ => x ^ 3) (3 * u ^ 2) u := by
    have hm := hd_u2.mul (hasDerivAt_id u)
    convert hm using 1
    · ext x; simp only [Pi.mul_apply, id_eq]; ring
    · simp only [id_eq]; ring
  have hd_d1 : HasDerivAt (fun x : ℝ => x ^ 2 + 1) (2 * u) u := by
    have h1 := hd_u2.add (hasDerivAt_const u (1 : ℝ))
    convert h1 using 1
    ring
  have hd_f : HasDerivAt f (f' u) u := by
    have hd := hd_u3.div hd_d1 hne
    convert hd using 1
    unfold f'; field_simp [hne]; ring
  have hd_num : HasDerivAt (fun x : ℝ => x ^ 2 * (x ^ 2 + 3)) (4 * u ^ 3 + 6 * u) u := by
    have hd3 : HasDerivAt (fun x : ℝ => x ^ 2 + 3) (2 * u) u := by
      have h1 := hd_u2.add (hasDerivAt_const u (3 : ℝ))
      convert h1 using 1
      ring
    have hm := hd_u2.mul hd3
    convert hm using 1
    · ring
  have hd_den : HasDerivAt (fun x : ℝ => (x ^ 2 + 1) ^ 2) (4 * u * (u ^ 2 + 1)) u := by
    have hm := hd_d1.mul hd_d1
    convert hm using 1
    · ext x; simp only [Pi.mul_apply]; ring
    · ring
  have hd_f' : HasDerivAt f' (2 * u * (3 - u ^ 2) / (u ^ 2 + 1) ^ 3) u := by
    have hd := hd_num.div hd_den (pow_ne_zero 2 hne)
    convert hd using 1
    field_simp [hne]; ring
  refine ⟨hd_f, div_pos (mul_pos (sq_pos_of_pos hu) (by positivity)) (sq_pos_of_pos hpos), hd_f'⟩

end QEDCore.Thermodynamics.ThermoelectricBounds
