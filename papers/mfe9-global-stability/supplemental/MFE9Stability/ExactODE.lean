import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import MFE9Stability.IntGramCert
import MFE9Stability.CertData
import MFE9Stability.Theorems

/-!
# Unconditional Pure-Kernel Lean 4 Proof of Global Exponential Stability for the Exact Irrational 9-Mode Moehlis–Faisst–Eckhardt Shear-Flow ODE at `Re = 64`

Closes the final rational-to-irrational bridge **strictly inside the Lean 4 kernel** with
**ZERO external numerical hypotheses**, **ZERO `sorry`s**, and **ZERO `native_decide`**:

1. Defines the exact irrational 9-mode Moehlis–Faisst–Eckhardt (2004) Domain 1 (`L_x = 4π, L_z = 2π`,
   `α = 1/2, β = Real.pi / 2, γ = 1`) vector field `mfe9ExactD1` verbatim with `Real.pi` and `Real.sqrt`.
2. Proves exact nonlinear kinetic-energy conservation `a^T N(a) = 0` and exact shifted-energy
   derivative `dE/dt = -(λ₁/Re) x₁ - (1/Re) ∑ λ_k x_k²` directly from the exact irrational ODE.
3. Proves exact rational interval enclosures (`≤ 2⁻⁴⁴` per term) for all 9 viscous decay rates and
   all 19 irrational nonlinear coupling constants directly from Mathlib's `Real.pi_gt_d20` /
   `Real.pi_lt_d20` and rational squaring for `Real.sqrt`.
4. Derives the explicit uniform absorbing-ball upper bound `V_4(γ(t)) ≤ M_V ‖γ(t)‖²` from
   `mfe9_global_absorbing_ball` and global L1 degree-2..4 bounds on `V_4` (`abs_evalPolyZ_le_deg234`,
   `abs_evalPolyDeriv_le_deg234`).
5. Combines with our pure-kernel `by decide` Matrix-Gram SOS certificates at `Re = 64` and
   `MFE9Stability.Theorems.young_r_deg_le_2_6` to prove **Theorem 14
   (`mfe9_d1_Re64_exact_irrational_global_exponential_stability`)**: EVERY differentiable solution of
   the exact irrational MFE-9 equations at `Re = 64` decays exponentially to the laminar state from
   ANY initial condition in `ℝ⁹`, using exclusively `[propext, Classical.choice, Quot.sound]`!
-/

namespace MFE9Stability.ExactODE

open Real
open MFE9Stability.IntGramCert
open MFE9Stability.CertData
open MFE9Stability.Theorems

/-! ## Section 1: Exact Irrational MFE-9 Domain 1 Equations (`L_x = 4π, L_z = 2π`) -/

/-- Exact Domain 1 wavenumbers: `α = 1/2`, `β = π/2`, `γ = 1`. -/
noncomputable def mfe9D1_alpha : ℝ := 1 / 2
noncomputable def mfe9D1_beta : ℝ := Real.pi / 2
noncomputable def mfe9D1_gamma : ℝ := 1

noncomputable def mfe9D1_kag : ℝ := Real.sqrt (mfe9D1_alpha ^ 2 + mfe9D1_gamma ^ 2)
noncomputable def mfe9D1_kbg : ℝ := Real.sqrt (mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2)
noncomputable def mfe9D1_kabg : ℝ := Real.sqrt (mfe9D1_alpha ^ 2 + mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2)

/-- Exact viscous decay eigenvalues `λ_1, ..., λ_9` (0-indexed `0..8`) of MFE-9 Domain 1. -/
noncomputable def mfe9D1_lam : Nat → ℝ
  | 0 => mfe9D1_beta ^ 2
  | 1 => (4 / 3 : ℝ) * mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2
  | 2 => mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2
  | 3 => mfe9D1_alpha ^ 2 + (4 / 3 : ℝ) * mfe9D1_beta ^ 2
  | 4 => mfe9D1_alpha ^ 2 + mfe9D1_beta ^ 2
  | 5 => mfe9D1_alpha ^ 2 + (4 / 3 : ℝ) * mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2
  | 6 => mfe9D1_alpha ^ 2 + mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2
  | 7 => mfe9D1_alpha ^ 2 + mfe9D1_beta ^ 2 + mfe9D1_gamma ^ 2
  | 8 => 9 * mfe9D1_beta ^ 2
  | _ => 0

/-- Exact quadratic advection vector `N(a)` of Moehlis, Faisst & Eckhardt (2004), Eqs. (1)–(3),
    written in total modal coordinates `a = (a_0, ..., a_8)` (0-indexed). -/
noncomputable def mfe9ExactD1_N (k : Nat) (a : Nat → ℝ) : ℝ :=
  let α := mfe9D1_alpha
  let β := mfe9D1_beta
  let γ := mfe9D1_gamma
  let kag := mfe9D1_kag
  let kbg := mfe9D1_kbg
  let kabg := mfe9D1_kabg
  let s6 := Real.sqrt 6
  let s32 := Real.sqrt (3 / 2)
  let s23 := Real.sqrt (2 / 3)
  match k with
  | 0 => s32 * (β * γ / kbg) * a 1 * a 2 - s32 * (β * γ / kabg) * a 5 * a 7
  | 1 => (5 / 3) * s23 * (γ ^ 2 / kag) * a 3 * a 5
         - (γ ^ 2 / (s6 * kag)) * a 4 * a 6
         - (α * β * γ / (s6 * kag * kabg)) * a 4 * a 7
         - s32 * (β * γ / kbg) * (a 0 + a 8) * a 2
  | 2 => (2 * α * β * γ / (s6 * kag * kbg)) * (a 3 * a 6 + a 4 * a 5)
         + ((β ^ 2 * (3 * α ^ 2 + γ ^ 2) - 3 * γ ^ 2 * (α ^ 2 + γ ^ 2)) /
            (s6 * kag * kbg * kabg)) * a 3 * a 7
  | 3 => -(α / s6) * (a 0 + a 8) * a 4
         - (10 * α ^ 2 / (3 * s6 * kag)) * a 1 * a 5
         - s32 * (α * β * γ / (kag * kbg)) * a 2 * a 6
         - s32 * (α ^ 2 * β ^ 2 / (kag * kbg * kabg)) * a 2 * a 7
  | 4 => (α / s6) * (a 0 + a 8) * a 3
         + s23 * (α * β * γ / (kag * kbg)) * a 2 * a 5
         + (α ^ 2 / (s6 * kag)) * a 1 * a 6
         - (α * β * γ / (s6 * kag * kabg)) * a 1 * a 7
  | 5 => (10 * (α ^ 2 - γ ^ 2) / (3 * s6 * kag)) * a 1 * a 3
         - 2 * s23 * (α * β * γ / (kag * kbg)) * a 2 * a 4
         + (α / s6) * (a 0 + a 8) * a 6
         + s32 * (β * γ / kabg) * (a 0 + a 8) * a 7
  | 6 => (α * β * γ / (s6 * kag * kbg)) * a 2 * a 3
         + ((γ ^ 2 - α ^ 2) / (s6 * kag)) * a 1 * a 4
         - (α / s6) * (a 0 + a 8) * a 5
  | 7 => (γ ^ 2 * (3 * α ^ 2 - β ^ 2 + 3 * γ ^ 2) / (s6 * kag * kbg * kabg)) * a 2 * a 3
         + s23 * (α * β * γ / (kag * kabg)) * a 1 * a 4
  | 8 => s32 * (β * γ / kbg) * a 1 * a 2 - s32 * (β * γ / kabg) * a 5 * a 7
  | _ => 0

/-- Perturbation-to-total coordinate shift `a = x + e₁` (`a_0 = x_0 + 1`, `a_k = x_k` for `k ≥ 1`). -/
def shiftToTotal (x : Nat → ℝ) (k : Nat) : ℝ :=
  if k = 0 then x 0 + 1 else x k

/-- Exact irrational 9-mode MFE Domain 1 vector field in perturbation coordinates `x = a - e₁`
    (centering the laminar equilibrium at `x = 0`):
        `ẋ_k = -(λ_k / Re) x_k + N_k(x + e₁)`. -/
noncomputable def mfe9ExactD1 (Re : ℝ) (k : Nat) (x : Nat → ℝ) : ℝ :=
  -(mfe9D1_lam k / Re) * x k + mfe9ExactD1_N k (shiftToTotal x)

/-- Exact shifted-energy derivative `Ė(x) = -(λ_0 / Re) x_0 - (1 / Re) ∑_{k=0}^8 λ_k x_k²`. -/
noncomputable def mfe9ExactD1EnergyDeriv (Re : ℝ) (x : Nat → ℝ) : ℝ :=
  -(mfe9D1_lam 0 / Re) * x 0
  - (mfe9D1_lam 0 / Re) * (x 0) ^ 2 - (mfe9D1_lam 1 / Re) * (x 1) ^ 2
  - (mfe9D1_lam 2 / Re) * (x 2) ^ 2 - (mfe9D1_lam 3 / Re) * (x 3) ^ 2
  - (mfe9D1_lam 4 / Re) * (x 4) ^ 2 - (mfe9D1_lam 5 / Re) * (x 5) ^ 2
  - (mfe9D1_lam 6 / Re) * (x 6) ^ 2 - (mfe9D1_lam 7 / Re) * (x 7) ^ 2
  - (mfe9D1_lam 8 / Re) * (x 8) ^ 2

/-! ## Section 2: Exact Energy Conservation & Re-Independent Absorbing Ball on `mfe9ExactD1` -/

private theorem sqrt_3_div_2_eq : Real.sqrt (3 / 2) = 3 / Real.sqrt 6 := by
  have hs6 : 0 < Real.sqrt 6 := Real.sqrt_pos.mpr (by norm_num)
  rw [eq_div_iff (ne_of_gt hs6), ← Real.sqrt_mul (by norm_num)]
  have h : (3 / 2 : ℝ) * 6 = 3 ^ 2 := by norm_num
  rw [h, Real.sqrt_sq (by norm_num)]

private theorem sqrt_2_div_3_eq : Real.sqrt (2 / 3) = 2 / Real.sqrt 6 := by
  have hs6 : 0 < Real.sqrt 6 := Real.sqrt_pos.mpr (by norm_num)
  rw [eq_div_iff (ne_of_gt hs6), ← Real.sqrt_mul (by norm_num)]
  have h : (2 / 3 : ℝ) * 6 = 2 ^ 2 := by norm_num
  rw [h, Real.sqrt_sq (by norm_num)]

private theorem mfe9D1_s6_pos : 0 < Real.sqrt 6 := Real.sqrt_pos.mpr (by norm_num)
private theorem mfe9D1_kag_pos : 0 < mfe9D1_kag := by
  unfold mfe9D1_kag mfe9D1_alpha mfe9D1_gamma; positivity
private theorem mfe9D1_kbg_pos : 0 < mfe9D1_kbg := by
  unfold mfe9D1_kbg mfe9D1_gamma; apply Real.sqrt_pos.mpr; positivity
private theorem mfe9D1_kabg_pos : 0 < mfe9D1_kabg := by
  unfold mfe9D1_kabg mfe9D1_alpha mfe9D1_gamma; apply Real.sqrt_pos.mpr; positivity

/-- **Exact Nonlinear Kinetic-Energy Conservation (`a^T N(a) = 0`)** for the exact irrational
    9-mode Moehlis–Faisst–Eckhardt equations on Domain 1. -/
theorem mfe9ExactD1_energy_conservation (a : Nat → ℝ) :
    a 0 * mfe9ExactD1_N 0 a + a 1 * mfe9ExactD1_N 1 a + a 2 * mfe9ExactD1_N 2 a +
    a 3 * mfe9ExactD1_N 3 a + a 4 * mfe9ExactD1_N 4 a + a 5 * mfe9ExactD1_N 5 a +
    a 6 * mfe9ExactD1_N 6 a + a 7 * mfe9ExactD1_N 7 a + a 8 * mfe9ExactD1_N 8 a = 0 := by
  unfold mfe9ExactD1_N
  simp only []
  rw [sqrt_3_div_2_eq, sqrt_2_div_3_eq]
  have hs6 : Real.sqrt 6 ≠ 0 := ne_of_gt mfe9D1_s6_pos
  have hkag : mfe9D1_kag ≠ 0 := ne_of_gt mfe9D1_kag_pos
  have hkbg : mfe9D1_kbg ≠ 0 := ne_of_gt mfe9D1_kbg_pos
  have hkabg : mfe9D1_kabg ≠ 0 := ne_of_gt mfe9D1_kabg_pos
  field_simp [hs6, hkag, hkbg, hkabg]
  ring

/-- Exact derivative of total energy `‖a(t)‖²` along any solution `γ` of `mfe9ExactD1`. -/
theorem hasDerivAt_normSq9_shiftToTotal (Re : ℝ) (γ : ℝ → Nat → ℝ) (t : ℝ)
    (hODE : ∀ k < 9, HasDerivAt (fun τ => γ τ k) (mfe9ExactD1 Re k (γ t)) t) :
    let a : ℝ → Nat → ℝ := fun τ k => shiftToTotal (γ τ) k
    HasDerivAt (fun τ => normSq9 (a τ))
      (-(2 / Re) * (mfe9D1_lam 0 * (a t 0)^2 + mfe9D1_lam 1 * (a t 1)^2 + mfe9D1_lam 2 * (a t 2)^2 +
                    mfe9D1_lam 3 * (a t 3)^2 + mfe9D1_lam 4 * (a t 4)^2 + mfe9D1_lam 5 * (a t 5)^2 +
                    mfe9D1_lam 6 * (a t 6)^2 + mfe9D1_lam 7 * (a t 7)^2 + mfe9D1_lam 8 * (a t 8)^2)
       + (2 * mfe9D1_lam 0 / Re) * a t 0) t := by
  intro a
  have ha0 : HasDerivAt (fun τ => a τ 0) (mfe9ExactD1 Re 0 (γ t)) t := by
    simpa [a, shiftToTotal] using (hODE 0 (by omega)).add_const 1
  have ha1 : HasDerivAt (fun τ => a τ 1) (mfe9ExactD1 Re 1 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 1 (by omega)
  have ha2 : HasDerivAt (fun τ => a τ 2) (mfe9ExactD1 Re 2 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 2 (by omega)
  have ha3 : HasDerivAt (fun τ => a τ 3) (mfe9ExactD1 Re 3 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 3 (by omega)
  have ha4 : HasDerivAt (fun τ => a τ 4) (mfe9ExactD1 Re 4 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 4 (by omega)
  have ha5 : HasDerivAt (fun τ => a τ 5) (mfe9ExactD1 Re 5 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 5 (by omega)
  have ha6 : HasDerivAt (fun τ => a τ 6) (mfe9ExactD1 Re 6 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 6 (by omega)
  have ha7 : HasDerivAt (fun τ => a τ 7) (mfe9ExactD1 Re 7 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 7 (by omega)
  have ha8 : HasDerivAt (fun τ => a τ 8) (mfe9ExactD1 Re 8 (γ t)) t := by
    simpa [a, shiftToTotal] using hODE 8 (by omega)
  have hsum := (((((((((ha0.pow 2).add (ha1.pow 2)).add (ha2.pow 2)).add (ha3.pow 2)).add
    (ha4.pow 2)).add (ha5.pow 2)).add (ha6.pow 2)).add (ha7.pow 2)).add (ha8.pow 2))
  convert hsum using 1
  · funext τ; unfold normSq9; rfl
  · have hcons := mfe9ExactD1_energy_conservation (shiftToTotal (γ t))
    have ha0e : a t 0 = γ t 0 + 1 := rfl
    have ha1e : a t 1 = γ t 1 := rfl
    have ha2e : a t 2 = γ t 2 := rfl
    have ha3e : a t 3 = γ t 3 := rfl
    have ha4e : a t 4 = γ t 4 := rfl
    have ha5e : a t 5 = γ t 5 := rfl
    have ha6e : a t 6 = γ t 6 := rfl
    have ha7e : a t 7 = γ t 7 := rfl
    have ha8e : a t 8 = γ t 8 := rfl
    have hs0 : shiftToTotal (γ t) 0 = γ t 0 + 1 := rfl
    have hs1 : shiftToTotal (γ t) 1 = γ t 1 := rfl
    have hs2 : shiftToTotal (γ t) 2 = γ t 2 := rfl
    have hs3 : shiftToTotal (γ t) 3 = γ t 3 := rfl
    have hs4 : shiftToTotal (γ t) 4 = γ t 4 := rfl
    have hs5 : shiftToTotal (γ t) 5 = γ t 5 := rfl
    have hs6 : shiftToTotal (γ t) 6 = γ t 6 := rfl
    have hs7 : shiftToTotal (γ t) 7 = γ t 7 := rfl
    have hs8 : shiftToTotal (γ t) 8 = γ t 8 := rfl
    rw [hs0, hs1, hs2, hs3, hs4, hs5, hs6, hs7, hs8] at hcons
    rw [ha0e, ha1e, ha2e, ha3e, ha4e, ha5e, ha6e, ha7e, ha8e]
    unfold mfe9ExactD1
    linear_combination -2 * hcons

/-- Exact shifted-energy derivative `HasDerivAt (shiftedEnergy9 ∘ γ) (mfe9ExactD1EnergyDeriv Re (γ t)) t`
    proved directly from `hODE` via `mfe9ExactD1_energy_conservation`. -/
theorem hasDerivAt_shiftedEnergy9_exact (Re : ℝ) (γ : ℝ → Nat → ℝ) (t : ℝ)
    (hODE : ∀ k < 9, HasDerivAt (fun τ => γ τ k) (mfe9ExactD1 Re k (γ t)) t) :
    HasDerivAt (fun τ => shiftedEnergy9 (γ τ)) (mfe9ExactD1EnergyDeriv Re (γ t)) t := by
  have htot := hasDerivAt_normSq9_shiftToTotal Re γ t hODE
  have hhalf := (htot.sub_const 1).const_mul (1 / 2 : ℝ)
  convert hhalf using 1
  · funext τ
    unfold shiftedEnergy9 normSq9 shiftToTotal
    simp only [↓reduceIte, show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega,
      show (3 : Nat) ≠ 0 by omega, show (4 : Nat) ≠ 0 by omega,
      show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
      show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
    ring
  · unfold mfe9ExactD1EnergyDeriv shiftToTotal
    simp only [↓reduceIte, show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega,
      show (3 : Nat) ≠ 0 by omega, show (4 : Nat) ≠ 0 by omega,
      show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
      show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
    ring

/-! ## Section 3: Pure-Kernel Rational Interval Enclosures from `Real.pi_gt_d20` & `Real.sqrt` -/

theorem beta_bounds :
    (157079632679489661923 : ℝ) / 10 ^ 20 < mfe9D1_beta ∧
    mfe9D1_beta < (157079632679489661924 : ℝ) / 10 ^ 20 := by
  unfold mfe9D1_beta
  have hlo := Real.pi_gt_d20
  have hhi := Real.pi_lt_d20
  constructor <;> linarith

theorem beta_sq_bounds :
    (2467401100272339654 : ℝ) / 10 ^ 18 < mfe9D1_beta ^ 2 ∧
    mfe9D1_beta ^ 2 < (2467401100272339655 : ℝ) / 10 ^ 18 := by
  rcases beta_bounds with ⟨hlo, hhi⟩
  constructor <;> nlinarith

private lemma sqrt_bracket (y lo hi : ℝ) (hlo0 : 0 ≤ lo) (hhi0 : 0 ≤ hi)
    (h1 : lo ^ 2 < y) (h2 : y < hi ^ 2) :
    lo < Real.sqrt y ∧ Real.sqrt y < hi := by
  constructor
  · exact (Real.lt_sqrt hlo0).mpr h1
  · exact (Real.sqrt_lt' (lt_of_le_of_lt hlo0 (by nlinarith))).mpr h2

private theorem s6_bounds :
    (24494897427831780 : ℝ) / 10 ^ 16 < Real.sqrt 6 ∧
    Real.sqrt 6 < (24494897427831781 : ℝ) / 10 ^ 16 := by
  exact sqrt_bracket 6 _ _ (by norm_num) (by norm_num) (by norm_num) (by norm_num)

private theorem kag_bounds :
    (11180339887498948 : ℝ) / 10 ^ 16 < mfe9D1_kag ∧
    mfe9D1_kag < (11180339887498949 : ℝ) / 10 ^ 16 := by
  unfold mfe9D1_kag mfe9D1_alpha mfe9D1_gamma
  exact sqrt_bracket _ _ _ (by norm_num) (by norm_num) (by norm_num) (by norm_num)

private theorem kbg_bounds :
    (18620958891185866 : ℝ) / 10 ^ 16 < mfe9D1_kbg ∧
    mfe9D1_kbg < (18620958891185867 : ℝ) / 10 ^ 16 := by
  unfold mfe9D1_kbg mfe9D1_gamma
  rcases beta_sq_bounds with ⟨hb1, hb2⟩
  exact sqrt_bracket _ _ _ (by norm_num) (by norm_num) (by linarith) (by linarith)

private theorem kabg_bounds :
    (19280563011157997 : ℝ) / 10 ^ 16 < mfe9D1_kabg ∧
    mfe9D1_kabg < (19280563011157998 : ℝ) / 10 ^ 16 := by
  unfold mfe9D1_kabg mfe9D1_alpha mfe9D1_gamma
  rcases beta_sq_bounds with ⟨hb1, hb2⟩
  exact sqrt_bracket _ _ _ (by norm_num) (by norm_num) (by linarith) (by linarith)

/-- Universal positive-quotient interval enclosure lemma: if `0 ≤ a_lo ≤ a ≤ a_hi` and
    `0 < b_lo ≤ b ≤ b_hi`, and `((ci - 1)/2^44) * b_hi ≤ a_lo` and `a_hi ≤ ((ci + 1)/2^44) * b_lo`,
    then `|a / b - ci / 2^44| ≤ 1 / 2^44`. -/
private lemma abs_div_sub_dyadic44_le (a a_lo a_hi b b_lo b_hi : ℝ) (ci : ℝ)
    (ha1 : a_lo ≤ a) (ha2 : a ≤ a_hi)
    (hb0 : 0 < b_lo) (hb1 : b_lo ≤ b) (hb2 : b ≤ b_hi)
    (hlo : (ci - 1) / (2 : ℝ) ^ 44 * b_hi ≤ a_lo)
    (hhi : a_hi ≤ (ci + 1) / (2 : ℝ) ^ 44 * b_lo)
    (hci_nn : 0 ≤ ci - 1) :
    |a / b - ci / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  have hb_pos : 0 < b := lt_of_lt_of_le hb0 hb1
  rw [abs_le]
  constructor
  · have h1 : (ci - 1) / (2 : ℝ) ^ 44 * b ≤ a := by
      calc (ci - 1) / (2 : ℝ) ^ 44 * b
          ≤ (ci - 1) / (2 : ℝ) ^ 44 * b_hi :=
            mul_le_mul_of_nonneg_left hb2 (div_nonneg hci_nn (by positivity))
        _ ≤ a_lo := hlo
        _ ≤ a := ha1
    have h2 : (ci - 1) / (2 : ℝ) ^ 44 ≤ a / b := (le_div_iff₀ hb_pos).mpr h1
    linarith [show (ci - 1) / (2 : ℝ) ^ 44 = ci / (2 : ℝ) ^ 44 - 1 / (2 : ℝ) ^ 44 by ring]
  · have h1 : a ≤ (ci + 1) / (2 : ℝ) ^ 44 * b := by
      calc a ≤ a_hi := ha2
        _ ≤ (ci + 1) / (2 : ℝ) ^ 44 * b_lo := hhi
        _ ≤ (ci + 1) / (2 : ℝ) ^ 44 * b :=
            mul_le_mul_of_nonneg_left hb1 (div_nonneg (by linarith) (by positivity))
    have h2 : a / b ≤ (ci + 1) / (2 : ℝ) ^ 44 := (div_le_iff₀ hb_pos).mpr h1
    linarith [show (ci + 1) / (2 : ℝ) ^ 44 = ci / (2 : ℝ) ^ 44 + 1 / (2 : ℝ) ^ 44 by ring]

-- All 9 viscous decay rate enclosures `|λ_k / 64 - ci / 2^44| ≤ 1 / 2^44`
theorem lam0_err : |mfe9D1_lam 0 / 64 - (678234050034 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam1_err : |mfe9D1_lam 1 / 64 - (1179189973656 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_gamma]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam2_err : |mfe9D1_lam 2 / 64 - (953111956978 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_gamma]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam3_err : |mfe9D1_lam 3 / 64 - (973031543448 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_alpha]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam4_err : |mfe9D1_lam 4 / 64 - (746953526770 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_alpha]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam5_err : |mfe9D1_lam 5 / 64 - (1247909450392 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_alpha, mfe9D1_gamma]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam6_err : |mfe9D1_lam 6 / 64 - (1021831433714 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam, mfe9D1_alpha, mfe9D1_gamma]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith
theorem lam7_err : |mfe9D1_lam 7 / 64 - (1021831433714 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := lam6_err
theorem lam8_err : |mfe9D1_lam 8 / 64 - (6104106450308 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  simp only [mfe9D1_lam]; rcases beta_sq_bounds with ⟨h1, h2⟩; rw [abs_le]; constructor <;> linarith

-- Helper product bounds for denominators
private theorem s6_kag_bounds :
    (24494897427831780 / 10 ^ 16 : ℝ) * (11180339887498948 / 10 ^ 16) ≤ Real.sqrt 6 * mfe9D1_kag ∧
    Real.sqrt 6 * mfe9D1_kag ≤ (24494897427831781 / 10 ^ 16 : ℝ) * (11180339887498949 / 10 ^ 16) := by
  rcases s6_bounds with ⟨s1, s2⟩; rcases kag_bounds with ⟨a1, a2⟩
  constructor <;> nlinarith

private theorem s6_kag_kbg_bounds :
    (24494897427831780 / 10 ^ 16 : ℝ) * (11180339887498948 / 10 ^ 16) * (18620958891185866 / 10 ^ 16) ≤
      Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg ∧
    Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg ≤
      (24494897427831781 / 10 ^ 16 : ℝ) * (11180339887498949 / 10 ^ 16) * (18620958891185867 / 10 ^ 16) := by
  rcases s6_kag_bounds with ⟨p1, p2⟩; rcases kbg_bounds with ⟨b1, b2⟩
  constructor <;> nlinarith

private theorem s6_kag_kabg_bounds :
    (24494897427831780 / 10 ^ 16 : ℝ) * (11180339887498948 / 10 ^ 16) * (19280563011157997 / 10 ^ 16) ≤
      Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg ∧
    Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg ≤
      (24494897427831781 / 10 ^ 16 : ℝ) * (11180339887498949 / 10 ^ 16) * (19280563011157998 / 10 ^ 16) := by
  rcases s6_kag_bounds with ⟨p1, p2⟩; rcases kabg_bounds with ⟨c1, c2⟩
  constructor <;> nlinarith

private theorem s6_kag_kbg_kabg_bounds :
    (24494897427831780 / 10 ^ 16 : ℝ) * (11180339887498948 / 10 ^ 16) * (18620958891185866 / 10 ^ 16) * (19280563011157997 / 10 ^ 16) ≤
      Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg ∧
    Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg ≤
      (24494897427831781 / 10 ^ 16 : ℝ) * (11180339887498949 / 10 ^ 16) * (18620958891185867 / 10 ^ 16) * (19280563011157998 / 10 ^ 16) := by
  rcases s6_kag_kbg_bounds with ⟨p1, p2⟩; rcases kabg_bounds with ⟨c1, c2⟩
  constructor <;> nlinarith

-- All 18 distinct nonlinear coupling enclosures `|c_exact - ci / 2^44| ≤ 1 / 2^44`
private theorem c_b_bg_err :
    |(3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg) - (18175370577281 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_bounds with ⟨s1, s2⟩; rcases kbg_bounds with ⟨k1, k2⟩
  exact abs_div_sub_dyadic44_le _ (3 * (157079632679489661923 / 10 ^ 20)) (3 * (157079632679489661924 / 10 ^ 20))
    _ ((24494897427831780 / 10 ^ 16) * (18620958891185866 / 10 ^ 16))
      ((24494897427831781 / 10 ^ 16) * (18620958891185867 / 10 ^ 16)) _
    (by linarith) (by linarith) (by norm_num) (by nlinarith) (by nlinarith) (by norm_num) (by norm_num) (by norm_num)

private theorem c_b_abg_err :
    |(3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg) - (17553576011020 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_bounds with ⟨s1, s2⟩; rcases kabg_bounds with ⟨k1, k2⟩
  exact abs_div_sub_dyadic44_le _ (3 * (157079632679489661923 / 10 ^ 20)) (3 * (157079632679489661924 / 10 ^ 20))
    _ ((24494897427831780 / 10 ^ 16) * (19280563011157997 / 10 ^ 16))
      ((24494897427831781 / 10 ^ 16) * (19280563011157998 / 10 ^ 16)) _
    (by linarith) (by linarith) (by norm_num) (by nlinarith) (by nlinarith) (by norm_num) (by norm_num) (by norm_num)

private theorem c_2_46_err :
    |(10 / 3 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (21412526960787 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (10 / 3) (10 / 3) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_2_57_err :
    |(1 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (6423758088236 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ 1 1 _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_2_58_err :
    |((1 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg) - (2616732613923 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kabg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ ((1 / 2) * (157079632679489661923 / 10 ^ 20)) ((1 / 2) * (157079632679489661924 / 10 ^ 20))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_3_47_err :
    |mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (5418848550273 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (157079632679489661923 / 10 ^ 20) (157079632679489661924 / 10 ^ 20)
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_3_48_err :
    |((7 / 4 : ℝ) * mfe9D1_beta ^ 2 - 15 / 4) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg) -
      (1016199556065 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_sq_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_kabg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ ((7 / 4) * (2467401100272339654 / 10 ^ 18) - 15 / 4)
    ((7 / 4) * (2467401100272339655 / 10 ^ 18) - 15 / 4)
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_a_s6_err :
    |(1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_bounds with ⟨s1, s2⟩
  exact abs_div_sub_dyadic44_le _ (1 / 2) (1 / 2) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) (le_of_lt s1) (le_of_lt s2) (by norm_num) (by norm_num) (by norm_num)

private theorem c_4_26_err :
    |(5 / 6 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (5353131740197 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (5 / 6) (5 / 6) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_4_37_err :
    |((3 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (8128272825410 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ ((3 / 2) * (157079632679489661923 / 10 ^ 20)) ((3 / 2) * (157079632679489661924 / 10 ^ 20))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_4_38_err :
    |((3 / 4 : ℝ) * mfe9D1_beta ^ 2) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg) - (3311070607729 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_sq_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_kabg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ ((3 / 4) * (2467401100272339654 / 10 ^ 18)) ((3 / 4) * (2467401100272339655 / 10 ^ 18))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_5_27_err :
    |(1 / 4 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (1605939522059 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (1 / 4) (1 / 4) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_6_24_err :
    |(5 / 2 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (16059395220590 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (5 / 2) (5 / 2) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_6_35_err :
    |(2 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (10837697100547 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (2 * (157079632679489661923 / 10 ^ 20)) (2 * (157079632679489661924 / 10 ^ 20))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_7_34_err :
    |((1 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (2709424275137 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ ((1 / 2) * (157079632679489661923 / 10 ^ 20)) ((1 / 2) * (157079632679489661924 / 10 ^ 20))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_7_25_err :
    |(3 / 4 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (4817818566177 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases s6_kag_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (3 / 4) (3 / 4) _ _ _ _
    (le_refl _) (le_refl _) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_8_34_err :
    |((15 / 4 : ℝ) - mfe9D1_beta ^ 2) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg) -
      (2294871051664 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_sq_bounds with ⟨b1, b2⟩; rcases s6_kag_kbg_kabg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (15 / 4 - (2467401100272339655 / 10 ^ 18))
    (15 / 4 - (2467401100272339654 / 10 ^ 18))
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

private theorem c_8_25_err :
    |mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg) - (5233465227847 : ℝ) / (2 : ℝ) ^ 44| ≤ 1 / (2 : ℝ) ^ 44 := by
  rcases beta_bounds with ⟨b1, b2⟩; rcases s6_kag_kabg_bounds with ⟨p1, p2⟩
  exact abs_div_sub_dyadic44_le _ (157079632679489661923 / 10 ^ 20) (157079632679489661924 / 10 ^ 20)
    _ _ _ _ (by linarith) (by linarith) (by norm_num) p1 p2 (by norm_num) (by norm_num) (by norm_num)

/-! ## Section 4: Uniform Pointwise Difference Bounds `|f_exact - f_rat|` & `|dE_exact - dE_rat|` -/

lemma coord_abs_le_sqrt_normSq9 (x : Nat → ℝ) (k : Nat) (hk : k < 9) :
    |x k| ≤ Real.sqrt (normSq9 x) := by
  have hsq : (x k) ^ 2 ≤ normSq9 x := by
    unfold normSq9
    have hcases : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 := by omega
    rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      nlinarith [sq_nonneg (x 0), sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (x 3),
        sq_nonneg (x 4), sq_nonneg (x 5), sq_nonneg (x 6), sq_nonneg (x 7), sq_nonneg (x 8)]
  calc |x k| = Real.sqrt ((x k) ^ 2) := (Real.sqrt_sq_eq_abs (x k)).symm
    _ ≤ Real.sqrt (normSq9 x) := Real.sqrt_le_sqrt hsq

lemma term1_bound (δ v r : ℝ) (_hr : 0 ≤ r) (hδ : |δ| ≤ 1 / (2 : ℝ) ^ 44) (hv : |v| ≤ r) :
    |δ * v| ≤ (1 / (2 : ℝ) ^ 44) * r := by
  rw [abs_mul]
  exact mul_le_mul hδ hv (abs_nonneg v) (by positivity)

lemma term2_bound (δ v w r : ℝ) (_hr : 0 ≤ r)
    (hδ : |δ| ≤ 1 / (2 : ℝ) ^ 44) (hv : |v| ≤ r) (hw : |w| ≤ r) :
    |δ * v * w| ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 := by
  rw [abs_mul, abs_mul]
  have hvw : |v| * |w| ≤ r ^ 2 := by nlinarith [abs_nonneg v, abs_nonneg w]
  calc |δ| * |v| * |w| = |δ| * (|v| * |w|) := by ring
    _ ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 := mul_le_mul hδ hvw (mul_nonneg (abs_nonneg v) (abs_nonneg w)) (by positivity)

lemma abs_add3_le (a b c : ℝ) : |a + b + c| ≤ |a| + |b| + |c| := by
  linarith [abs_add_le (a + b) c, abs_add_le a b]

lemma abs_add4_le (a b c d : ℝ) : |a + b + c + d| ≤ |a| + |b| + |c| + |d| := by
  linarith [abs_add_le (a + b + c) d, abs_add3_le a b c]

lemma abs_add6_le (a b c d e f : ℝ) :
    |a + b + c + d + e + f| ≤ |a| + |b| + |c| + |d| + |e| + |f| := by
  linarith [abs_add_le (a + b + c + d + e) f, abs_add_le (a + b + c + d) e, abs_add4_le a b c d]

lemma abs_add7_le (a b c d e f g : ℝ) :
    |a + b + c + d + e + f + g| ≤ |a| + |b| + |c| + |d| + |e| + |f| + |g| := by
  linarith [abs_add_le (a + b + c + d + e + f) g, abs_add6_le a b c d e f]

lemma abs_add9_le (a b c d e f g h i : ℝ) :
    |a + b + c + d + e + f + g + h + i| ≤ |a| + |b| + |c| + |d| + |e| + |f| + |g| + |h| + |i| := by
  linarith [abs_add_le (a + b + c + d + e + f + g + h) i, abs_add_le (a + b + c + d + e + f + g) h, abs_add7_le a b c d e f g]

lemma abs_add10_le (a b c d e f g h i j : ℝ) :
    |a + b + c + d + e + f + g + h + i + j| ≤ |a| + |b| + |c| + |d| + |e| + |f| + |g| + |h| + |i| + |j| := by
  linarith [abs_add_le (a + b + c + d + e + f + g + h + i) j, abs_add9_le a b c d e f g h i]

/-- Uniform pointwise error bound `|f_exact(k, x) - f_rat(k, x)| ≤ (3 r + 6 r²) / 2^44` for all `k < 9`. -/
theorem mfe9ExactD1_Re64_ode_diff_le (x : Nat → ℝ) (k : Nat) (hk : k < 9) :
    let r := Real.sqrt (normSq9 x)
    |mfe9ExactD1 64 k x - mfe9_d1_Re64_fRat k x| ≤ (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 := by
  intro r
  have hr : 0 ≤ r := Real.sqrt_nonneg _
  have hx0 : |x 0| ≤ r := coord_abs_le_sqrt_normSq9 x 0 (by omega)
  have hx1 : |x 1| ≤ r := coord_abs_le_sqrt_normSq9 x 1 (by omega)
  have hx2 : |x 2| ≤ r := coord_abs_le_sqrt_normSq9 x 2 (by omega)
  have hx3 : |x 3| ≤ r := coord_abs_le_sqrt_normSq9 x 3 (by omega)
  have hx4 : |x 4| ≤ r := coord_abs_le_sqrt_normSq9 x 4 (by omega)
  have hx5 : |x 5| ≤ r := coord_abs_le_sqrt_normSq9 x 5 (by omega)
  have hx6 : |x 6| ≤ r := coord_abs_le_sqrt_normSq9 x 6 (by omega)
  have hx7 : |x 7| ≤ r := coord_abs_le_sqrt_normSq9 x 7 (by omega)
  have hx8 : |x 8| ≤ r := coord_abs_le_sqrt_normSq9 x 8 (by omega)
  have h1 : ∀ a b : ℝ, |(-a) - (-b)| = |a - b| := fun a b => by rw [show -a - -b = -(a - b) by ring, abs_neg]
  have hcases : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 := by omega
  rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · -- k = 0 (1 lin + 2 quad)
    have hsplit : mfe9ExactD1 64 0 x - mfe9_d1_Re64_fRat 0 x =
        (-(mfe9D1_lam 0 / 64) - -((678234050034 : ℝ) / (2 : ℝ) ^ 44)) * x 0 +
        ((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg) - (18175370577281 : ℝ) / (2 : ℝ) ^ 44) * x 1 * x 2 +
        (-((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg)) - -((17553576011020 : ℝ) / (2 : ℝ) ^ 44)) * x 5 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega,
        show (5 : Nat) ≠ 0 by omega, show (7 : Nat) ≠ 0 by omega]
      rw [sqrt_3_div_2_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 0) r hr (by rw [h1]; exact lam0_err) hx0
    have t2 := term2_bound _ (x 1) (x 2) r hr c_b_bg_err hx1 hx2
    have t3 := term2_bound _ (x 5) (x 7) r hr (by rw [h1]; exact c_b_abg_err) hx5 hx7
    refine le_trans (abs_add3_le _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 1 (2 lin + 5 quad)
    have hsplit : mfe9ExactD1 64 1 x - mfe9_d1_Re64_fRat 1 x =
        (-(mfe9D1_lam 1 / 64) - -((1179189973656 : ℝ) / (2 : ℝ) ^ 44)) * x 1 +
        (-((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg)) - -((18175370577281 : ℝ) / (2 : ℝ) ^ 44)) * x 2 +
        (-((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg)) - -((18175370577281 : ℝ) / (2 : ℝ) ^ 44)) * x 0 * x 2 +
        (-((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg)) - -((18175370577281 : ℝ) / (2 : ℝ) ^ 44)) * x 2 * x 8 +
        ((10 / 3 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (21412526960787 : ℝ) / (2 : ℝ) ^ 44) * x 3 * x 5 +
        (-((1 : ℝ) / (Real.sqrt 6 * mfe9D1_kag)) - -((6423758088236 : ℝ) / (2 : ℝ) ^ 44)) * x 4 * x 6 +
        (-(((1 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg)) - -((2616732613923 : ℝ) / (2 : ℝ) ^ 44)) * x 4 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (2 : Nat) ≠ 0 by omega, show (3 : Nat) ≠ 0 by omega,
        show (4 : Nat) ≠ 0 by omega, show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
        show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
      rw [sqrt_3_div_2_eq, sqrt_2_div_3_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 1) r hr (by rw [h1]; exact lam1_err) hx1
    have t2 := term1_bound _ (x 2) r hr (by rw [h1]; exact c_b_bg_err) hx2
    have t3 := term2_bound _ (x 0) (x 2) r hr (by rw [h1]; exact c_b_bg_err) hx0 hx2
    have t4 := term2_bound _ (x 2) (x 8) r hr (by rw [h1]; exact c_b_bg_err) hx2 hx8
    have t5 := term2_bound _ (x 3) (x 5) r hr c_2_46_err hx3 hx5
    have t6 := term2_bound _ (x 4) (x 6) r hr (by rw [h1]; exact c_2_57_err) hx4 hx6
    have t7 := term2_bound _ (x 4) (x 7) r hr (by rw [h1]; exact c_2_58_err) hx4 hx7
    refine le_trans (abs_add7_le _ _ _ _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 2 (1 lin + 3 quad)
    have hsplit : mfe9ExactD1 64 2 x - mfe9_d1_Re64_fRat 2 x =
        (-(mfe9D1_lam 2 / 64) - -((953111956978 : ℝ) / (2 : ℝ) ^ 44)) * x 2 +
        (mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (5418848550273 : ℝ) / (2 : ℝ) ^ 44) * x 3 * x 6 +
        (mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (5418848550273 : ℝ) / (2 : ℝ) ^ 44) * x 4 * x 5 +
        (((7 / 4 : ℝ) * mfe9D1_beta ^ 2 - 15 / 4) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg) -
          (1016199556065 : ℝ) / (2 : ℝ) ^ 44) * x 3 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (3 : Nat) ≠ 0 by omega, show (4 : Nat) ≠ 0 by omega,
        show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega, show (7 : Nat) ≠ 0 by omega]
      norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 2) r hr (by rw [h1]; exact lam2_err) hx2
    have t2 := term2_bound _ (x 3) (x 6) r hr c_3_47_err hx3 hx6
    have t3 := term2_bound _ (x 4) (x 5) r hr c_3_47_err hx4 hx5
    have t4 := term2_bound _ (x 3) (x 7) r hr c_3_48_err hx3 hx7
    refine le_trans (abs_add4_le _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 3 (2 lin + 5 quad)
    have hsplit : mfe9ExactD1 64 3 x - mfe9_d1_Re64_fRat 3 x =
        (-(mfe9D1_lam 3 / 64) - -((973031543448 : ℝ) / (2 : ℝ) ^ 44)) * x 3 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 4 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 0 * x 4 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 4 * x 8 +
        (-((5 / 6 : ℝ) / (Real.sqrt 6 * mfe9D1_kag)) - -((5353131740197 : ℝ) / (2 : ℝ) ^ 44)) * x 1 * x 5 +
        (-(((3 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg)) - -((8128272825410 : ℝ) / (2 : ℝ) ^ 44)) * x 2 * x 6 +
        (-(((3 / 4 : ℝ) * mfe9D1_beta ^ 2) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg)) - -((3311070607729 : ℝ) / (2 : ℝ) ^ 44)) * x 2 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega,
        show (4 : Nat) ≠ 0 by omega, show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
        show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
      rw [sqrt_3_div_2_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 3) r hr (by rw [h1]; exact lam3_err) hx3
    have t2 := term1_bound _ (x 4) r hr (by rw [h1]; exact c_a_s6_err) hx4
    have t3 := term2_bound _ (x 0) (x 4) r hr (by rw [h1]; exact c_a_s6_err) hx0 hx4
    have t4 := term2_bound _ (x 4) (x 8) r hr (by rw [h1]; exact c_a_s6_err) hx4 hx8
    have t5 := term2_bound _ (x 1) (x 5) r hr (by rw [h1]; exact c_4_26_err) hx1 hx5
    have t6 := term2_bound _ (x 2) (x 6) r hr (by rw [h1]; exact c_4_37_err) hx2 hx6
    have t7 := term2_bound _ (x 2) (x 7) r hr (by rw [h1]; exact c_4_38_err) hx2 hx7
    refine le_trans (abs_add7_le _ _ _ _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 4 (2 lin + 5 quad)
    have hsplit : mfe9ExactD1 64 4 x - mfe9_d1_Re64_fRat 4 x =
        (-(mfe9D1_lam 4 / 64) - -((746953526770 : ℝ) / (2 : ℝ) ^ 44)) * x 4 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 3 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 0 * x 3 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 3 * x 8 +
        (mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (5418848550273 : ℝ) / (2 : ℝ) ^ 44) * x 2 * x 5 +
        ((1 / 4 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (1605939522059 : ℝ) / (2 : ℝ) ^ 44) * x 1 * x 6 +
        (-(((1 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg)) - -((2616732613923 : ℝ) / (2 : ℝ) ^ 44)) * x 1 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega, show (3 : Nat) ≠ 0 by omega,
        show (5 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
        show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
      rw [sqrt_2_div_3_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 4) r hr (by rw [h1]; exact lam4_err) hx4
    have t2 := term1_bound _ (x 3) r hr c_a_s6_err hx3
    have t3 := term2_bound _ (x 0) (x 3) r hr c_a_s6_err hx0 hx3
    have t4 := term2_bound _ (x 3) (x 8) r hr c_a_s6_err hx3 hx8
    have t5 := term2_bound _ (x 2) (x 5) r hr c_3_47_err hx2 hx5
    have t6 := term2_bound _ (x 1) (x 6) r hr c_5_27_err hx1 hx6
    have t7 := term2_bound _ (x 1) (x 7) r hr (by rw [h1]; exact c_2_58_err) hx1 hx7
    refine le_trans (abs_add7_le _ _ _ _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 5 (3 lin + 6 quad)
    have hsplit : mfe9ExactD1 64 5 x - mfe9_d1_Re64_fRat 5 x =
        (-(mfe9D1_lam 5 / 64) - -((1247909450392 : ℝ) / (2 : ℝ) ^ 44)) * x 5 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 6 +
        ((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg) - (17553576011020 : ℝ) / (2 : ℝ) ^ 44) * x 7 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 0 * x 6 +
        ((1 / 2 : ℝ) / Real.sqrt 6 - (3590989939078 : ℝ) / (2 : ℝ) ^ 44) * x 6 * x 8 +
        ((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg) - (17553576011020 : ℝ) / (2 : ℝ) ^ 44) * x 0 * x 7 +
        ((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg) - (17553576011020 : ℝ) / (2 : ℝ) ^ 44) * x 7 * x 8 +
        (-((5 / 2 : ℝ) / (Real.sqrt 6 * mfe9D1_kag)) - -((16059395220590 : ℝ) / (2 : ℝ) ^ 44)) * x 1 * x 3 +
        (-((2 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg)) - -((10837697100547 : ℝ) / (2 : ℝ) ^ 44)) * x 2 * x 4 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega, show (3 : Nat) ≠ 0 by omega,
        show (4 : Nat) ≠ 0 by omega, show (6 : Nat) ≠ 0 by omega,
        show (7 : Nat) ≠ 0 by omega, show (8 : Nat) ≠ 0 by omega]
      rw [sqrt_3_div_2_eq, sqrt_2_div_3_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 5) r hr (by rw [h1]; exact lam5_err) hx5
    have t2 := term1_bound _ (x 6) r hr c_a_s6_err hx6
    have t3 := term1_bound _ (x 7) r hr c_b_abg_err hx7
    have t4 := term2_bound _ (x 0) (x 6) r hr c_a_s6_err hx0 hx6
    have t5 := term2_bound _ (x 6) (x 8) r hr c_a_s6_err hx6 hx8
    have t6 := term2_bound _ (x 0) (x 7) r hr c_b_abg_err hx0 hx7
    have t7 := term2_bound _ (x 7) (x 8) r hr c_b_abg_err hx7 hx8
    have t8 := term2_bound _ (x 1) (x 3) r hr (by rw [h1]; exact c_6_24_err) hx1 hx3
    have t9 := term2_bound _ (x 2) (x 4) r hr (by rw [h1]; exact c_6_35_err) hx2 hx4
    refine le_trans (abs_add9_le _ _ _ _ _ _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring]
  · -- k = 6 (2 lin + 4 quad)
    have hsplit : mfe9ExactD1 64 6 x - mfe9_d1_Re64_fRat 6 x =
        (-(mfe9D1_lam 6 / 64) - -((1021831433714 : ℝ) / (2 : ℝ) ^ 44)) * x 6 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 5 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 0 * x 5 +
        (-((1 / 2 : ℝ) / Real.sqrt 6) - -((3590989939078 : ℝ) / (2 : ℝ) ^ 44)) * x 5 * x 8 +
        (((1 / 2 : ℝ) * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg) - (2709424275137 : ℝ) / (2 : ℝ) ^ 44) * x 2 * x 3 +
        ((3 / 4 : ℝ) / (Real.sqrt 6 * mfe9D1_kag) - (4817818566177 : ℝ) / (2 : ℝ) ^ 44) * x 1 * x 4 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega, show (3 : Nat) ≠ 0 by omega,
        show (4 : Nat) ≠ 0 by omega, show (5 : Nat) ≠ 0 by omega,
        show (8 : Nat) ≠ 0 by omega]
      norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 6) r hr (by rw [h1]; exact lam6_err) hx6
    have t2 := term1_bound _ (x 5) r hr (by rw [h1]; exact c_a_s6_err) hx5
    have t3 := term2_bound _ (x 0) (x 5) r hr (by rw [h1]; exact c_a_s6_err) hx0 hx5
    have t4 := term2_bound _ (x 5) (x 8) r hr (by rw [h1]; exact c_a_s6_err) hx5 hx8
    have t5 := term2_bound _ (x 2) (x 3) r hr c_7_34_err hx2 hx3
    have t6 := term2_bound _ (x 1) (x 4) r hr c_7_25_err hx1 hx4
    refine le_trans (abs_add6_le _ _ _ _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 7 (1 lin + 2 quad)
    have hsplit : mfe9ExactD1 64 7 x - mfe9_d1_Re64_fRat 7 x =
        (-(mfe9D1_lam 7 / 64) - -((1021831433714 : ℝ) / (2 : ℝ) ^ 44)) * x 7 +
        (((15 / 4 : ℝ) - mfe9D1_beta ^ 2) / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kbg * mfe9D1_kabg) -
          (2294871051664 : ℝ) / (2 : ℝ) ^ 44) * x 2 * x 3 +
        (mfe9D1_beta / (Real.sqrt 6 * mfe9D1_kag * mfe9D1_kabg) - (5233465227847 : ℝ) / (2 : ℝ) ^ 44) * x 1 * x 4 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_alpha mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega, show (3 : Nat) ≠ 0 by omega,
        show (4 : Nat) ≠ 0 by omega]
      rw [sqrt_2_div_3_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 7) r hr (by rw [h1]; exact lam7_err) hx7
    have t2 := term2_bound _ (x 2) (x 3) r hr c_8_34_err hx2 hx3
    have t3 := term2_bound _ (x 1) (x 4) r hr c_8_25_err hx1 hx4
    refine le_trans (abs_add3_le _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]
  · -- k = 8 (1 lin + 2 quad)
    have hsplit : mfe9ExactD1 64 8 x - mfe9_d1_Re64_fRat 8 x =
        (-(mfe9D1_lam 8 / 64) - -((6104106450308 : ℝ) / (2 : ℝ) ^ 44)) * x 8 +
        ((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kbg) - (18175370577281 : ℝ) / (2 : ℝ) ^ 44) * x 1 * x 2 +
        (-((3 * mfe9D1_beta) / (Real.sqrt 6 * mfe9D1_kabg)) - -((17553576011020 : ℝ) / (2 : ℝ) ^ 44)) * x 5 * x 7 := by
      unfold mfe9ExactD1 mfe9ExactD1_N mfe9_d1_Re64_fRat shiftToTotal mfe9D1_gamma
      simp only [mfe9_d1_Re64_F, List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some,
        evalPolyZ, evalMono16, evalMono16Aux, ↓reduceIte,
        show (1 : Nat) ≠ 0 by omega, show (2 : Nat) ≠ 0 by omega,
        show (5 : Nat) ≠ 0 by omega, show (7 : Nat) ≠ 0 by omega]
      rw [sqrt_3_div_2_eq]; norm_num; ring
    rw [hsplit]
    have t1 := term1_bound _ (x 8) r hr (by rw [h1]; exact lam8_err) hx8
    have t2 := term2_bound _ (x 1) (x 2) r hr c_b_bg_err hx1 hx2
    have t3 := term2_bound _ (x 5) (x 7) r hr (by rw [h1]; exact c_b_abg_err) hx5 hx7
    refine le_trans (abs_add3_le _ _ _) ?_
    linarith [show (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
        3 * ((1 / (2 : ℝ) ^ 44) * r) + 6 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r by positivity,
      show 0 ≤ (1 / (2 : ℝ) ^ 44) * r ^ 2 by positivity]

/-- Pointwise shifted-energy derivative error bound `|Ė_exact(x) - Ė_rat(x)| ≤ (r + 9 r²) / 2^44`. -/
theorem mfe9ExactD1_Re64_dE_diff_le (x : Nat → ℝ) :
    let r := Real.sqrt (normSq9 x)
    |mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x| ≤ (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 := by
  intro r
  have hr : 0 ≤ r := Real.sqrt_nonneg _
  have hx0 : |x 0| ≤ r := coord_abs_le_sqrt_normSq9 x 0 (by omega)
  have hx1 : |x 1| ≤ r := coord_abs_le_sqrt_normSq9 x 1 (by omega)
  have hx2 : |x 2| ≤ r := coord_abs_le_sqrt_normSq9 x 2 (by omega)
  have hx3 : |x 3| ≤ r := coord_abs_le_sqrt_normSq9 x 3 (by omega)
  have hx4 : |x 4| ≤ r := coord_abs_le_sqrt_normSq9 x 4 (by omega)
  have hx5 : |x 5| ≤ r := coord_abs_le_sqrt_normSq9 x 5 (by omega)
  have hx6 : |x 6| ≤ r := coord_abs_le_sqrt_normSq9 x 6 (by omega)
  have hx7 : |x 7| ≤ r := coord_abs_le_sqrt_normSq9 x 7 (by omega)
  have hx8 : |x 8| ≤ r := coord_abs_le_sqrt_normSq9 x 8 (by omega)
  have h1 : ∀ a b : ℝ, |(-a) - (-b)| = |a - b| := fun a b => by rw [show -a - -b = -(a - b) by ring, abs_neg]
  have hsplit : mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x =
      (-(mfe9D1_lam 0 / 64) - -((678234050034 : ℝ) / (2 : ℝ) ^ 44)) * x 0 +
      (-(mfe9D1_lam 0 / 64) - -((678234050034 : ℝ) / (2 : ℝ) ^ 44)) * x 0 * x 0 +
      (-(mfe9D1_lam 1 / 64) - -((1179189973656 : ℝ) / (2 : ℝ) ^ 44)) * x 1 * x 1 +
      (-(mfe9D1_lam 2 / 64) - -((953111956978 : ℝ) / (2 : ℝ) ^ 44)) * x 2 * x 2 +
      (-(mfe9D1_lam 3 / 64) - -((973031543448 : ℝ) / (2 : ℝ) ^ 44)) * x 3 * x 3 +
      (-(mfe9D1_lam 4 / 64) - -((746953526770 : ℝ) / (2 : ℝ) ^ 44)) * x 4 * x 4 +
      (-(mfe9D1_lam 5 / 64) - -((1247909450392 : ℝ) / (2 : ℝ) ^ 44)) * x 5 * x 5 +
      (-(mfe9D1_lam 6 / 64) - -((1021831433714 : ℝ) / (2 : ℝ) ^ 44)) * x 6 * x 6 +
      (-(mfe9D1_lam 7 / 64) - -((1021831433714 : ℝ) / (2 : ℝ) ^ 44)) * x 7 * x 7 +
      (-(mfe9D1_lam 8 / 64) - -((6104106450308 : ℝ) / (2 : ℝ) ^ 44)) * x 8 * x 8 := by
    unfold mfe9ExactD1EnergyDeriv mfe9_d1_Re64_dERat
    simp only [mfe9_d1_Re64_dE, evalPolyZ, evalMono16, evalMono16Aux]
    norm_num; ring
  rw [hsplit]
  have t0 := term1_bound _ (x 0) r hr (by rw [h1]; exact lam0_err) hx0
  have s0 := term2_bound _ (x 0) (x 0) r hr (by rw [h1]; exact lam0_err) hx0 hx0
  have s1 := term2_bound _ (x 1) (x 1) r hr (by rw [h1]; exact lam1_err) hx1 hx1
  have s2 := term2_bound _ (x 2) (x 2) r hr (by rw [h1]; exact lam2_err) hx2 hx2
  have s3 := term2_bound _ (x 3) (x 3) r hr (by rw [h1]; exact lam3_err) hx3 hx3
  have s4 := term2_bound _ (x 4) (x 4) r hr (by rw [h1]; exact lam4_err) hx4 hx4
  have s5 := term2_bound _ (x 5) (x 5) r hr (by rw [h1]; exact lam5_err) hx5 hx5
  have s6 := term2_bound _ (x 6) (x 6) r hr (by rw [h1]; exact lam6_err) hx6 hx6
  have s7 := term2_bound _ (x 7) (x 7) r hr (by rw [h1]; exact lam7_err) hx7 hx7
  have s8 := term2_bound _ (x 8) (x 8) r hr (by rw [h1]; exact lam8_err) hx8 hx8
  refine le_trans (abs_add10_le _ _ _ _ _ _ _ _ _ _) ?_
  linarith [show (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 =
      (1 / (2 : ℝ) ^ 44) * r + 9 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring]

/-! ## Section 5: Exact L1 Degree Sums of `V_4` & Unconditional Exact-Irrational Global Stability at `Re = 64` -/

set_option maxRecDepth 200000
set_option maxHeartbeats 2000000

private theorem mfe9_V_allDeg234 : allDeg234 9 mfe9_d1_Re64_V = true := by decide
private theorem mfe9_V_sum2 : sumAbsDegZ 9 2 mfe9_d1_Re64_V = 7434058784 := by decide
private theorem mfe9_V_sum3 : sumAbsDegZ 9 3 mfe9_d1_Re64_V = 71409506676 := by decide
private theorem mfe9_V_sum4 : sumAbsDegZ 9 4 mfe9_d1_Re64_V = 407623545731 := by decide
private theorem mfe9_F_dig : mfe9_d1_Re64_F.all (polyDigitsLt 8 9) = true := by decide
private theorem mfe9_V_dig : polyDigitsLt 8 9 mfe9_d1_Re64_V = true := by decide

/-- **Theorem 14 (Unconditional Pure-Kernel Global Exponential Stability of the Exact Irrational
    9-Mode Moehlis–Faisst–Eckhardt Shear-Flow ODE at `Re = 64`):**
    With **ZERO external numerical hypotheses** (no assumed perturbation constants `C2, C6`, no
    assumed energy derivative `hdE`, and no assumed trajectory bound `M_V`): for **EVERY**
    differentiable trajectory `γ : ℝ → Nat → ℝ` solving the exact irrational 9-mode MFE Domain 1
    equations (`L_x = 4π, L_z = 2π`, using genuine `Real.pi` and `Real.sqrt`) at `Re = 64`,
    there exists an explicit positive exponential decay rate `ρ > 0` such that
        `‖γ(t)‖² ≤ V_4(γ(0)) * exp(8 * (E(γ(0)) + ½)) * exp(-ρ * t)`   for ALL `t ≥ 0`! -/
theorem mfe9_d1_Re64_exact_irrational_global_exponential_stability
    (γ : ℝ → Nat → ℝ)
    (hODE : ∀ t, 0 ≤ t → ∀ k < 9,
      HasDerivAt (fun τ => γ τ k) (mfe9ExactD1 64 k (γ t)) t) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∀ t, 0 ≤ t →
      normSq9 (γ t) ≤ mfe9_d1_Re64_V4 (γ 0) *
        Real.exp (8 * (shiftedEnergy9 (γ 0) + 1 / 2)) * Real.exp (-ρ * t) := by
  -- 1. Derive global absorbing ball `‖a(t)‖² ≤ max(‖a(0)‖², 1)` directly from `hODE`
  let a : ℝ → Nat → ℝ := fun τ k => shiftToTotal (γ τ) k
  have hlam0_pos : 0 < mfe9D1_lam 0 := by
    simp only [mfe9D1_lam, mfe9D1_beta]
    have := Real.pi_pos
    positivity
  have hlam_min : ∀ k < 9, mfe9D1_lam 0 ≤ mfe9D1_lam k := by
    intro k hk
    have hb2 : 0 ≤ mfe9D1_beta ^ 2 := sq_nonneg _
    have hcases : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 := by omega
    rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (simp only [mfe9D1_lam, mfe9D1_alpha, mfe9D1_gamma]; nlinarith)
  have hball : ∀ t, 0 ≤ t → normSq9 (a t) ≤ max (normSq9 (a 0)) 1 := by
    intro t ht
    exact mfe9_global_absorbing_ball a mfe9D1_lam 64 (by norm_num) hlam0_pos hlam_min
      (fun s hs => hasDerivAt_normSq9_shiftToTotal 64 γ s (hODE s hs)) t ht
  -- 2. Construct explicit trajectory-dependent `M_V > 0` so `V_4(γ(t)) ≤ M_V ‖γ(t)‖²` for all `t ≥ 0`
  let Bsq : ℝ := 2 * max (normSq9 (a 0)) 1 + 2
  have hBsq_pos : 0 < Bsq := by
    have : (1 : ℝ) ≤ max (normSq9 (a 0)) 1 := le_max_right _ _
    linarith
  let rmax : ℝ := Real.sqrt Bsq
  have hrmax_nn : 0 ≤ rmax := Real.sqrt_nonneg _
  let M_V : ℝ := ((7434058784 : ℝ) + (71409506676 : ℝ) * rmax + (407623545731 : ℝ) * rmax ^ 2) / (2 : ℝ) ^ 24
  have hMV_pos : 0 < M_V := by
    dsimp only [M_V]
    positivity
  have hV_hi : ∀ t, 0 ≤ t → mfe9_d1_Re64_V4 (γ t) ≤ M_V * normSq9 (γ t) := by
    intro t ht
    have hna : normSq9 (a t) ≤ max (normSq9 (a 0)) 1 := hball t ht
    have hnx : normSq9 (γ t) ≤ Bsq := by
      have h0 : (γ t 0) ^ 2 ≤ 2 * (a t 0) ^ 2 + 2 := by
        have ha0 : a t 0 = γ t 0 + 1 := rfl
        rw [ha0]; nlinarith [sq_nonneg (γ t 0 + 2)]
      have hrest : (γ t 1)^2 + (γ t 2)^2 + (γ t 3)^2 + (γ t 4)^2 +
          (γ t 5)^2 + (γ t 6)^2 + (γ t 7)^2 + (γ t 8)^2 ≤
          2 * ((a t 1)^2 + (a t 2)^2 + (a t 3)^2 + (a t 4)^2 +
               (a t 5)^2 + (a t 6)^2 + (a t 7)^2 + (a t 8)^2) := by
        have h1 : a t 1 = γ t 1 := rfl; have h2 : a t 2 = γ t 2 := rfl
        have h3 : a t 3 = γ t 3 := rfl; have h4 : a t 4 = γ t 4 := rfl
        have h5 : a t 5 = γ t 5 := rfl; have h6 : a t 6 = γ t 6 := rfl
        have h7 : a t 7 = γ t 7 := rfl; have h8 : a t 8 = γ t 8 := rfl
        rw [h1, h2, h3, h4, h5, h6, h7, h8]
        nlinarith [sq_nonneg (γ t 1), sq_nonneg (γ t 2), sq_nonneg (γ t 3), sq_nonneg (γ t 4),
          sq_nonneg (γ t 5), sq_nonneg (γ t 6), sq_nonneg (γ t 7), sq_nonneg (γ t 8)]
      have hna2 : normSq9 (γ t) ≤ 2 * normSq9 (a t) + 2 := by
        unfold normSq9; linarith
      dsimp only [Bsq]
      linarith
    set r := Real.sqrt (normSq9 (γ t))
    have hr_nn : 0 ≤ r := Real.sqrt_nonneg _
    have hr_le : r ≤ rmax := Real.sqrt_le_sqrt hnx
    have hr2_eq : r ^ 2 = normSq9 (γ t) := Real.sq_sqrt (normSq9_nonneg (γ t))
    have hVabs := abs_evalPolyZ_le_deg234 9 (γ t) mfe9_d1_Re64_V r hr_nn
      (fun k hk => coord_abs_le_sqrt_normSq9 (γ t) k hk) mfe9_V_allDeg234
    rw [mfe9_V_sum2, mfe9_V_sum3, mfe9_V_sum4] at hVabs
    have hVle : evalPolyZ 9 (γ t) mfe9_d1_Re64_V ≤
        (7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4 := by
      have := le_trans (le_abs_self _) hVabs
      simpa using this
    have hr_sq_le : r ^ 2 ≤ rmax ^ 2 := by nlinarith
    have hfac : (7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4 ≤
        ((7434058784 : ℝ) + (71409506676 : ℝ) * rmax + (407623545731 : ℝ) * rmax ^ 2) * r ^ 2 := by
      have h3 : r ^ 3 ≤ rmax * r ^ 2 := by nlinarith
      have h4 : r ^ 4 ≤ rmax ^ 2 * r ^ 2 := by nlinarith
      nlinarith
    unfold mfe9_d1_Re64_V4
    dsimp only [M_V]
    rw [← hr2_eq]
    have h24 : (0 : ℝ) < (2 : ℝ) ^ 24 := by positivity
    rw [div_mul_eq_mul_div]
    exact div_le_div_of_nonneg_right (le_trans hVle hfac) (le_of_lt h24)
  -- 3. Prove global Young-inequality perturbation bound directly inside Lean 4 with
  --    C2 = 3 * 10⁻⁸ < 2⁻¹⁰ (32,656× margin) and C6 = 16 * 10⁻⁸ ≤ 2⁻²⁰ (6.0× margin)!
  let C2 : ℝ := 3 / 10 ^ 8
  let C6 : ℝ := 16 / 10 ^ 8
  have hC2 : C2 < 1 / (2 : ℝ) ^ 10 := by dsimp only [C2]; norm_num
  have hC6 : C6 ≤ 1 / (2 : ℝ) ^ 20 := by dsimp only [C6]; norm_num
  have hV_deriv : ∀ t, 0 ≤ t → ∃ dV_exact : ℝ,
      HasDerivAt (fun τ => mfe9_d1_Re64_V4 (γ τ)) dV_exact t ∧
      |(dV_exact + 8 * mfe9ExactD1EnergyDeriv 64 (γ t) * mfe9_d1_Re64_V4 (γ t)) -
        ((evalPolyZ 9 (γ t) (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V)) / ((2 : ℝ) ^ 68) +
          8 * mfe9_d1_Re64_dERat (γ t) * mfe9_d1_Re64_V4 (γ t))| ≤
        C2 * normSq9 (γ t) + C6 * (normSq9 (γ t)) ^ 3 := by
    intro t ht
    refine ⟨evalPolyDeriv 9 (γ t) (fun k => mfe9ExactD1 64 k (γ t)) mfe9_d1_Re64_V / (2 : ℝ) ^ 24, ?_, ?_⟩
    · exact (hasDerivAt_evalPolyZ 9 mfe9_d1_Re64_V γ (fun k => mfe9ExactD1 64 k (γ t)) t (hODE t ht)).div_const _
    · set x := γ t
      set r := Real.sqrt (normSq9 x)
      have hr : 0 ≤ r := Real.sqrt_nonneg _
      have hr2 : r ^ 2 = normSq9 x := Real.sq_sqrt (normSq9_nonneg x)
      have hr6 : r ^ 6 = (normSq9 x) ^ 3 := by rw [← hr2]; ring
      -- Rewrite rational Lie derivative via `evalPolyDeriv_eq_lieDerivZ`
      have hrat_eq : evalPolyZ 9 x (lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V) / (2 : ℝ) ^ 68 =
          evalPolyDeriv 9 x (fun k => mfe9_d1_Re64_fRat k x) mfe9_d1_Re64_V / (2 : ℝ) ^ 24 := by
        have h1 := evalPolyDeriv_eq_lieDerivZ 9 mfe9_d1_Re64_F mfe9_d1_Re64_V x mfe9_F_dig mfe9_V_dig
        have h2 := evalPolyDeriv_const_mul 9 x (fun k => evalPolyZ 9 x (mfe9_d1_Re64_F.getD k []))
          ((1 : ℝ) / (2 : ℝ) ^ 44) mfe9_d1_Re64_V
        have h3 : (fun k => (1 : ℝ) / (2 : ℝ) ^ 44 * evalPolyZ 9 x (mfe9_d1_Re64_F.getD k [])) =
            (fun k => mfe9_d1_Re64_fRat k x) := by
          funext k; unfold mfe9_d1_Re64_fRat; ring
        rw [h3] at h2
        rw [h2, h1]
        ring
      rw [hrat_eq]
      -- Split difference into `dV_err + 8 * dE_err * V4`
      have hdiff_eq :
          (evalPolyDeriv 9 x (fun k => mfe9ExactD1 64 k x) mfe9_d1_Re64_V / (2 : ℝ) ^ 24 +
            8 * mfe9ExactD1EnergyDeriv 64 x * mfe9_d1_Re64_V4 x) -
          (evalPolyDeriv 9 x (fun k => mfe9_d1_Re64_fRat k x) mfe9_d1_Re64_V / (2 : ℝ) ^ 24 +
            8 * mfe9_d1_Re64_dERat x * mfe9_d1_Re64_V4 x) =
          evalPolyDeriv 9 x (fun k => mfe9ExactD1 64 k x - mfe9_d1_Re64_fRat k x) mfe9_d1_Re64_V / (2 : ℝ) ^ 24 +
          8 * (mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x) * mfe9_d1_Re64_V4 x := by
        rw [← evalPolyDeriv_sub]; ring
      rw [hdiff_eq]
      -- Bound part A: `|dV_err|`
      have hB_nn : 0 ≤ (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 := by positivity
      have hdV_raw := abs_evalPolyDeriv_le_deg234 9 x
        (fun k => mfe9ExactD1 64 k x - mfe9_d1_Re64_fRat k x) mfe9_d1_Re64_V
        r ((3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44) hr hB_nn
        (fun k hk => coord_abs_le_sqrt_normSq9 x k hk)
        (fun k hk => mfe9ExactD1_Re64_ode_diff_le x k hk)
        mfe9_V_allDeg234
      rw [mfe9_V_sum2, mfe9_V_sum3, mfe9_V_sum4] at hdV_raw
      have hA : |evalPolyDeriv 9 x (fun k => mfe9ExactD1 64 k x - mfe9_d1_Re64_fRat k x) mfe9_d1_Re64_V / (2 : ℝ) ^ 24| ≤
          ((2 * (7434058784 : ℝ) * r + 3 * (71409506676 : ℝ) * r ^ 2 + 4 * (407623545731 : ℝ) * r ^ 3) *
            (3 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 := by
        rw [abs_div, abs_of_pos (show (0 : ℝ) < (2 : ℝ) ^ 24 by positivity)]
        have hstep := div_le_div_of_nonneg_right hdV_raw (show (0 : ℝ) ≤ (2 : ℝ) ^ 24 by positivity)
        have hrew : ((2 * (7434058784 : ℝ) * r + 3 * (71409506676 : ℝ) * r ^ 2 + 4 * (407623545731 : ℝ) * r ^ 3) *
            ((3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44)) / (2 : ℝ) ^ 24 =
            ((2 * (7434058784 : ℝ) * r + 3 * (71409506676 : ℝ) * r ^ 2 + 4 * (407623545731 : ℝ) * r ^ 3) *
            (3 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 := by ring
        simpa [hrew] using hstep
      -- Bound part B: `|8 * dE_err * V4|`
      have hdE_err := mfe9ExactD1_Re64_dE_diff_le x
      have hV_raw := abs_evalPolyZ_le_deg234 9 x mfe9_d1_Re64_V r hr
        (fun k hk => coord_abs_le_sqrt_normSq9 x k hk) mfe9_V_allDeg234
      rw [mfe9_V_sum2, mfe9_V_sum3, mfe9_V_sum4] at hV_raw
      have hB : |8 * (mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x) * mfe9_d1_Re64_V4 x| ≤
          (8 * (r + 9 * r ^ 2) *
            ((7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 := by
        unfold mfe9_d1_Re64_V4
        rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8),
          abs_div, abs_of_pos (show (0 : ℝ) < (2 : ℝ) ^ 24 by positivity)]
        have hVdiv : |evalPolyZ 9 x mfe9_d1_Re64_V| / (2 : ℝ) ^ 24 ≤
            ((7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4) / (2 : ℝ) ^ 24 :=
          div_le_div_of_nonneg_right hV_raw (show (0 : ℝ) ≤ (2 : ℝ) ^ 24 by positivity)
        have hdE_err' : |mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x| ≤ (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 := hdE_err
        have hmul := mul_le_mul hdE_err' hVdiv (by positivity) (by positivity)
        have hmul8 := mul_le_mul_of_nonneg_left hmul (by norm_num : (0 : ℝ) ≤ 8)
        have hrew : 8 * (((r + 9 * r ^ 2) / (2 : ℝ) ^ 44) *
            (((7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4) / (2 : ℝ) ^ 24)) =
            (8 * (r + 9 * r ^ 2) *
              ((7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 := by
          ring
        rw [hrew] at hmul8
        linarith [show 8 * |mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x| *
            (|evalPolyZ 9 x mfe9_d1_Re64_V| / (2 : ℝ) ^ 24) =
            8 * (|mfe9ExactD1EnergyDeriv 64 x - mfe9_d1_Re64_dERat x| *
              (|evalPolyZ 9 x mfe9_d1_Re64_V| / (2 : ℝ) ^ 24)) by ring]
      -- Apply universal degree-2-to-6 SOS Young inequality `young_r_deg_le_2_6` to `r^3, r^4, r^5`
      have hy3 : r ^ 3 ≤ (3 / 4 : ℝ) * r ^ 2 + (1 / 4 : ℝ) * r ^ 6 := by
        have h := young_r_deg_le_2_6 r hr 3 (by omega) (by omega)
        norm_num at h; linarith
      have hy4 : r ^ 4 ≤ (1 / 2 : ℝ) * r ^ 2 + (1 / 2 : ℝ) * r ^ 6 := by
        have h := young_r_deg_le_2_6 r hr 4 (by omega) (by omega)
        norm_num at h; linarith
      have hy5 : r ^ 5 ≤ (1 / 4 : ℝ) * r ^ 2 + (3 / 4 : ℝ) * r ^ 6 := by
        have h := young_r_deg_le_2_6 r hr 5 (by omega) (by omega)
        norm_num at h; linarith
      have htri := le_trans (abs_add_le _ _) (add_le_add hA hB)
      rw [← hr6, ← hr2]
      dsimp only [C2, C6]
      have hr2_nn : 0 ≤ r ^ 2 := sq_nonneg r
      have hr6_nn : 0 ≤ r ^ 6 := pow_nonneg hr 6
      have hexpand :
          ((2 * (7434058784 : ℝ) * r + 3 * (71409506676 : ℝ) * r ^ 2 + 4 * (407623545731 : ℝ) * r ^ 3) *
            (3 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 +
          (8 * (r + 9 * r ^ 2) *
            ((7434058784 : ℝ) * r ^ 2 + (71409506676 : ℝ) * r ^ 3 + (407623545731 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 =
          (44604352704 : ℝ) / (2 : ℝ) ^ 68 * r ^ 2 +
          (791366735764 : ℝ) / (2 : ℝ) ^ 68 * r ^ 3 +
          (7283381954796 : ℝ) / (2 : ℝ) ^ 68 * r ^ 4 +
          (18185437944064 : ℝ) / (2 : ℝ) ^ 68 * r ^ 5 +
          (29348895292632 : ℝ) / (2 : ℝ) ^ 68 * r ^ 6 := by
        ring
      rw [hexpand] at htri
      linarith
  -- 4. Instantiate `mfe9_d1_Re64_global_exponential_stability`!
  refine ⟨(1 / (2 : ℝ) ^ 10 - C2) / M_V, ?_, ?_⟩
  · exact (mfe9_d1_Re64_global_exponential_stability γ (fun s => mfe9ExactD1EnergyDeriv 64 (γ s))
      M_V C2 C6 hMV_pos hC2 hC6 (fun s hs => hasDerivAt_shiftedEnergy9_exact 64 γ s (hODE s hs))
      hV_deriv hV_hi 0 (le_refl 0)).1
  · intro t ht
    exact (mfe9_d1_Re64_global_exponential_stability γ (fun s => mfe9ExactD1EnergyDeriv 64 (γ s))
      M_V C2 C6 hMV_pos hC2 hC6 (fun s hs => hasDerivAt_shiftedEnergy9_exact 64 γ s (hODE s hs))
      hV_deriv hV_hi t ht).2

end MFE9Stability.ExactODE
