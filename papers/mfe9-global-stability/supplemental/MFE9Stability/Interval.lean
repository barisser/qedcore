import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import MFE9Stability.IntGramCert
import MFE9Stability.CertData
import MFE9Stability.Theorems
import MFE9Stability.ExactODE
import MFE9Stability.IntervalCertData

/-!
# Global Exponential Stability of the Exact 9-Mode MFE Model for EVERY `Re ∈ [64/9, 64]`

A single quartic Lyapunov polynomial `V` (with `W = V · exp(8 E)`) certifies global exponential
stability of the laminar state of the exact irrational Moehlis–Faisst–Eckhardt equations
(`L_x = 4π, L_z = 2π`) **simultaneously for all Reynolds numbers in `[64/9, 64]`**.

Key structural fact: in shifted coordinates the field is `f_ν = F₀ + ν G` with `G_k = -λ_k x_k`
and the energy derivative is `Ė = ν h(x)`, `ν = 1/Re`. The lifted dissipation
`D_ν = ∇V · f_ν + 8 Ė_ν V` is therefore affine in `ν`, so two kernel-checked integer
Matrix-Gram SOS certificates at the endpoints `ν = 1/64` and `ν = 9/64` give the rational
dissipation inequality on the whole interval. Rational-to-irrational transfer reuses the exact
`2^-44` enclosures of `MFE9Stability.ExactODE` and adds `2^-50` enclosures of the viscous rates.

Below `Re = 64/9 < Re_E ≈ 7.466` global stability follows from the classical energy method
(monotone decay of `‖x‖²`), which is elementary and stated in prose in the manuscript.

Zero `sorry`, zero `native_decide`; all integer certificates are checked by `decide`.
-/

namespace MFE9Stability.Interval

open Real
open MFE9Stability.IntGramCert
open MFE9Stability.CertData
open MFE9Stability.Theorems
open MFE9Stability.ExactODE
open MFE9Stability.IntervalCertData

set_option maxRecDepth 200000
set_option maxHeartbeats 8000000

/-! ## Section 1: Integer endpoint fields over `2^56` and kernel-checked certificates -/

/-- Endpoint field at `ν = i/64`, scaled by `2^56`:
    `F_i[k] = 2^12 · F64[k] + (2^12 c_k - i L_k) x_k`. -/
def mfe9_int_Fi (i : Int) : List PolyZ :=
  (List.range 9).map (fun k => scalePolyZ (2 ^ 12) (mfe9_d1_Re64_F.getD k []) ++
    [(16 ^ k, 2 ^ 12 * mfe9_int_c44.getD k 0 - i * mfe9_int_L50.getD k 0)])

/-- `H = -(L_0 x_0 + ∑ L_k x_k²)` over `2^50`, so `Ė_ν = ν H / 2^50`. -/
def mfe9_int_H : PolyZ :=
  [(1, -2778046668940015), (2, -2778046668940015), (32, -4829962132095978),
   (512, -3903946575782639), (8192, -3985537201964010), (131072, -3059521645650671),
   (2097152, -5111437108806634), (33554432, -4185421552493295),
   (536870912, -4185421552493295), (8589934592, -25002420020460137)]

/-- Floors at scale `2^82`: `2^82 (‖x‖² + 2^-14 ‖x‖⁴)` and `2^82 (2^-10 ‖x‖² + 2^-20 ‖x‖⁶)`. -/
def mfe9_int_floorV_Z : PolyZ :=
  scalePolyZ (2 ^ 82) normSq9Z ++ scalePolyZ (2 ^ 68) normSq9Z_sq

def mfe9_int_floorD_Z : PolyZ :=
  scalePolyZ (2 ^ 72) normSq9Z ++ scalePolyZ (2 ^ 62) normSq9Z_cu

/-- `P_V = 2^82 (V₄ - ‖x‖² - 2^-14 ‖x‖⁴)` with `V₄ = 2^-24 V`. -/
def mfe9_int_targetV_Z : PolyZ :=
  scalePolyZ (2 ^ 58) mfe9_int_V ++ negPolyZ mfe9_int_floorV_Z

/-- `P_{D,i} = 2^82 (-(∇V₄ · f_{i/64} + 8 Ė_{i/64} V₄) - floor_D)`. -/
def mfe9_int_targetD_Z (i : Int) : PolyZ :=
  negPolyZ (scalePolyZ 4 (lieDerivZ 9 (mfe9_int_Fi i) mfe9_int_V) ++
    scalePolyZ (32 * i) (mulPolyZRaw mfe9_int_H mfe9_int_V)) ++ negPolyZ mfe9_int_floorD_Z

theorem mfe9_int_V_dig : polyDigitsLt 8 9 mfe9_int_V = true := by decide
theorem mfe9_int_H_dig : polyDigitsLt 8 9 mfe9_int_H = true := by decide
theorem mfe9_int_F1_dig : (mfe9_int_Fi 1).all (polyDigitsLt 8 9) = true := by decide
theorem mfe9_int_F9_dig : (mfe9_int_Fi 9).all (polyDigitsLt 8 9) = true := by decide

theorem mfe9_int_blksV_psd : mfe9_int_blksV.all (GramBlockZ.checkPSD 9) = true := by decide
theorem mfe9_int_blksV_eq :
    normalizeZ (blocksToPolyZ mfe9_int_blksV ++ negPolyZ mfe9_int_targetV_Z) = [] := by decide
theorem mfe9_int_blksD1_psd : mfe9_int_blksD1.all (GramBlockZ.checkPSD 9) = true := by decide
theorem mfe9_int_blksD1_eq :
    normalizeZ (blocksToPolyZ mfe9_int_blksD1 ++ negPolyZ (mfe9_int_targetD_Z 1)) = [] := by decide
theorem mfe9_int_blksD9_psd : mfe9_int_blksD9.all (GramBlockZ.checkPSD 9) = true := by decide
theorem mfe9_int_blksD9_eq :
    normalizeZ (blocksToPolyZ mfe9_int_blksD9 ++ negPolyZ (mfe9_int_targetD_Z 9)) = [] := by decide

/-! ## Section 2: Real-valued rational field family `f_ν`, `Ė_ν` -/

noncomputable def mfe9_int_V4 (xs : Nat → ℝ) : ℝ := evalPolyZ 9 xs mfe9_int_V / (2 : ℝ) ^ 24

noncomputable def cR (k : Nat) : ℝ := (mfe9_int_c44.getD k 0 : ℝ) / (2 : ℝ) ^ 44
noncomputable def LR (k : Nat) : ℝ := (mfe9_int_L50.getD k 0 : ℝ) / (2 : ℝ) ^ 50

/-- Rational field family `f_ν[k] = f64[k] + (c_k 2^-44 - ν L_k 2^-50) x_k`. -/
noncomputable def fNu (ν : ℝ) (k : Nat) (xs : Nat → ℝ) : ℝ :=
  mfe9_d1_Re64_fRat k xs + (cR k - ν * LR k) * xs k

noncomputable def hR (xs : Nat → ℝ) : ℝ :=
  -(LR 0 * xs 0 + LR 0 * xs 0 ^ 2 + LR 1 * xs 1 ^ 2 + LR 2 * xs 2 ^ 2 + LR 3 * xs 3 ^ 2 +
    LR 4 * xs 4 ^ 2 + LR 5 * xs 5 ^ 2 + LR 6 * xs 6 ^ 2 + LR 7 * xs 7 ^ 2 + LR 8 * xs 8 ^ 2)

noncomputable def dENu (ν : ℝ) (xs : Nat → ℝ) : ℝ := ν * hR xs

/-- Rational lifted dissipation `D_ν = ∇V₄ · f_ν + 8 Ė_ν V₄`. -/
noncomputable def Dnu (ν : ℝ) (xs : Nat → ℝ) : ℝ :=
  evalPolyDeriv 9 xs (fun k => fNu ν k xs) mfe9_int_V / (2 : ℝ) ^ 24 + 8 * dENu ν xs * mfe9_int_V4 xs

theorem evalMono16_unit (xs : Nat → ℝ) (k : Nat) (hk : k < 9) :
    evalMono16 9 xs (16 ^ k) = xs k := by
  have hcases : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 := by omega
  rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [evalMono16, evalMono16Aux]

theorem mfe9_int_Fi_eval (i : Int) (k : Nat) (xs : Nat → ℝ) :
    evalPolyZ 9 xs ((mfe9_int_Fi i).getD k []) = (2 : ℝ) ^ 56 * fNu ((i : ℝ) / 64) k xs := by
  by_cases hk : k < 9
  · have hget : (mfe9_int_Fi i).getD k [] = scalePolyZ (2 ^ 12) (mfe9_d1_Re64_F.getD k []) ++
        [(16 ^ k, 2 ^ 12 * mfe9_int_c44.getD k 0 - i * mfe9_int_L50.getD k 0)] := by
      simp [mfe9_int_Fi, List.getD_eq_getElem?_getD, List.getElem?_range hk]
    rw [hget, evalPolyZ_append, evalPolyZ_scalePolyZ]
    simp only [evalPolyZ, evalMono16_unit xs k hk]
    unfold fNu mfe9_d1_Re64_fRat cR LR
    push_cast
    field_simp
    ring
  · have hlen1 : (mfe9_int_Fi i).length ≤ k := by simp [mfe9_int_Fi]; omega
    have hlen2 : mfe9_d1_Re64_F.length ≤ k := by
      rw [show mfe9_d1_Re64_F.length = 9 from rfl]; omega
    have hlen3 : mfe9_int_c44.length ≤ k := by rw [show mfe9_int_c44.length = 9 from rfl]; omega
    have hlen4 : mfe9_int_L50.length ≤ k := by rw [show mfe9_int_L50.length = 9 from rfl]; omega
    have e1 : (mfe9_int_Fi i).getD k [] = [] := by
      rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none hlen1]; rfl
    have e2 : mfe9_d1_Re64_F.getD k [] = [] := by
      rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none hlen2]; rfl
    have e3 : mfe9_int_c44.getD k 0 = 0 := by
      rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none hlen3]; rfl
    have e4 : mfe9_int_L50.getD k 0 = 0 := by
      rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none hlen4]; rfl
    rw [e1]
    unfold fNu mfe9_d1_Re64_fRat cR LR
    rw [e2, e3, e4]
    simp [evalPolyZ]

theorem mfe9_int_H_eval (xs : Nat → ℝ) :
    evalPolyZ 9 xs mfe9_int_H = (2 : ℝ) ^ 50 * hR xs := by
  unfold hR LR
  simp only [mfe9_int_H, mfe9_int_L50, evalPolyZ, evalMono16, evalMono16Aux, List.getD,
    List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some]
  norm_num
  ring

/-- Linearity of `evalPolyDeriv` in the direction field. -/
theorem evalPolyDeriv_affine (xs u w : Nat → ℝ) (a b : ℝ) (p : PolyZ) :
    evalPolyDeriv 9 xs (fun k => a * u k + b * w k) p =
      a * evalPolyDeriv 9 xs u p + b * evalPolyDeriv 9 xs w p := by
  have h := evalPolyDeriv_sub 9 xs (fun k => a * u k) (fun k => (-b) * w k) p
  rw [evalPolyDeriv_const_mul, evalPolyDeriv_const_mul] at h
  have hf : (fun k => a * u k - (-b) * w k) = (fun k => a * u k + b * w k) := by
    funext k; ring
  rw [hf] at h
  linarith

/-! ## Section 3: Endpoint certificates and interval interpolation -/

/-- **Coercivity:** `V₄(x) ≥ ‖x‖² + 2^-14 ‖x‖⁴` on all of `ℝ⁹`. -/
theorem mfe9_int_V_coercive (xs : Nat → ℝ) :
    normSq9 xs + (1 / (2 : ℝ) ^ 14) * (normSq9 xs) ^ 2 ≤ mfe9_int_V4 xs := by
  have hcert := int_gram_cert_nonneg 9 mfe9_int_targetV_Z mfe9_int_blksV
    mfe9_int_blksV_psd mfe9_int_blksV_eq xs
  unfold mfe9_int_targetV_Z mfe9_int_floorV_Z at hcert
  rw [evalPolyZ_append, evalPolyZ_scalePolyZ, evalPolyZ_negPolyZ, evalPolyZ_append,
    evalPolyZ_scalePolyZ, evalPolyZ_scalePolyZ, evalPolyZ_normSq9Z, evalPolyZ_normSq9Z_sq] at hcert
  unfold mfe9_int_V4
  have hcast58 : (((2 ^ 58 : Int) : ℝ)) = (2 : ℝ) ^ 58 := by norm_num
  have hcast82 : (((2 ^ 82 : Int) : ℝ)) = (2 : ℝ) ^ 82 := by norm_num
  have hcast68 : (((2 ^ 68 : Int) : ℝ)) = (2 : ℝ) ^ 68 := by norm_num
  rw [hcast58, hcast82, hcast68] at hcert
  have hpow1 : (2 : ℝ) ^ 58 = (2 : ℝ) ^ 82 / (2 : ℝ) ^ 24 := by norm_num
  have hpow2 : (2 : ℝ) ^ 68 = (2 : ℝ) ^ 82 * (1 / (2 : ℝ) ^ 14) := by norm_num
  rw [hpow1, hpow2] at hcert
  nlinarith

/-- Generic endpoint dissipation from a kernel-checked certificate at `ν = i/64`. -/
theorem mfe9_int_D_endpoint (i : Int) (blks : List GramBlockZ)
    (hFdig : (mfe9_int_Fi i).all (polyDigitsLt 8 9) = true)
    (hpsd : blks.all (GramBlockZ.checkPSD 9) = true)
    (heq : normalizeZ (blocksToPolyZ blks ++ negPolyZ (mfe9_int_targetD_Z i)) = [])
    (xs : Nat → ℝ) :
    (1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3 ≤
      -Dnu ((i : ℝ) / 64) xs := by
  have hcert := int_gram_cert_nonneg 9 (mfe9_int_targetD_Z i) blks hpsd heq xs
  unfold mfe9_int_targetD_Z mfe9_int_floorD_Z at hcert
  rw [evalPolyZ_append, evalPolyZ_negPolyZ, evalPolyZ_append, evalPolyZ_scalePolyZ,
    evalPolyZ_scalePolyZ, evalPolyZ_mulPolyZRaw 9 xs mfe9_int_H mfe9_int_V
      mfe9_int_H_dig mfe9_int_V_dig,
    evalPolyZ_negPolyZ, evalPolyZ_append, evalPolyZ_scalePolyZ, evalPolyZ_scalePolyZ,
    evalPolyZ_normSq9Z, evalPolyZ_normSq9Z_cu] at hcert
  rw [← evalPolyDeriv_eq_lieDerivZ 9 (mfe9_int_Fi i) mfe9_int_V xs hFdig mfe9_int_V_dig] at hcert
  have hdir : (fun k => evalPolyZ 9 xs ((mfe9_int_Fi i).getD k [])) =
      (fun k => (2 : ℝ) ^ 56 * fNu ((i : ℝ) / 64) k xs) := by
    funext k; exact mfe9_int_Fi_eval i k xs
  rw [hdir, evalPolyDeriv_const_mul, mfe9_int_H_eval] at hcert
  unfold Dnu dENu mfe9_int_V4
  have hc72 : (((2 ^ 72 : Int) : ℝ)) = (2 : ℝ) ^ 72 := by norm_num
  have hc62 : (((2 ^ 62 : Int) : ℝ)) = (2 : ℝ) ^ 62 := by norm_num
  have hc4 : (((4 : Int) : ℝ)) = 4 := by norm_num
  have hc32 : (((32 * i : Int) : ℝ)) = 32 * (i : ℝ) := by push_cast; ring
  rw [hc72, hc62, hc4, hc32] at hcert
  have h82 : (0 : ℝ) < (2 : ℝ) ^ 82 := by positivity
  have hscale : (2 : ℝ) ^ 82 *
      (-(evalPolyDeriv 9 xs (fun k => fNu ((i : ℝ) / 64) k xs) mfe9_int_V / (2 : ℝ) ^ 24 +
        8 * ((i : ℝ) / 64 * hR xs) * (evalPolyZ 9 xs mfe9_int_V / (2 : ℝ) ^ 24)) -
       ((1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3)) =
      -(4 * ((2 : ℝ) ^ 56 * evalPolyDeriv 9 xs (fun k => fNu ((i : ℝ) / 64) k xs) mfe9_int_V) +
        32 * (i : ℝ) * ((2 : ℝ) ^ 50 * hR xs * evalPolyZ 9 xs mfe9_int_V)) +
      -((2 : ℝ) ^ 72 * normSq9 xs + (2 : ℝ) ^ 62 * (normSq9 xs) ^ 3) := by
    ring_nf
  nlinarith

theorem mfe9_int_D1 (xs : Nat → ℝ) :
    (1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3 ≤ -Dnu (1 / 64) xs := by
  have h := mfe9_int_D_endpoint 1 mfe9_int_blksD1 mfe9_int_F1_dig mfe9_int_blksD1_psd
    mfe9_int_blksD1_eq xs
  simpa using h

theorem mfe9_int_D9 (xs : Nat → ℝ) :
    (1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3 ≤ -Dnu (9 / 64) xs := by
  have h := mfe9_int_D_endpoint 9 mfe9_int_blksD9 mfe9_int_F9_dig mfe9_int_blksD9_psd
    mfe9_int_blksD9_eq xs
  have h9 : ((9 : Int) : ℝ) / 64 = 9 / 64 := by norm_num
  rwa [h9] at h

/-- `D_ν` is affine in `ν`. -/
theorem Dnu_interp (ν : ℝ) (xs : Nat → ℝ) :
    Dnu ν xs = (1 - (8 * ν - 1 / 8)) * Dnu (1 / 64) xs + (8 * ν - 1 / 8) * Dnu (9 / 64) xs := by
  have hf : (fun k => fNu ν k xs) = (fun k => (1 - (8 * ν - 1 / 8)) * fNu (1 / 64) k xs +
      (8 * ν - 1 / 8) * fNu (9 / 64) k xs) := by
    funext k; unfold fNu; ring
  unfold Dnu
  rw [hf, evalPolyDeriv_affine]
  unfold dENu
  ring

/-- **Theorem I1 (Kernel-certified rational dissipation on the whole interval `ν ∈ [1/64, 9/64]`).** -/
theorem mfe9_int_D_interval (ν : ℝ) (hlo : 1 / 64 ≤ ν) (hhi : ν ≤ 9 / 64) (xs : Nat → ℝ) :
    (1 / (2 : ℝ) ^ 10) * normSq9 xs + (1 / (2 : ℝ) ^ 20) * (normSq9 xs) ^ 3 ≤ -Dnu ν xs := by
  rw [Dnu_interp ν xs]
  have h1 := mfe9_int_D1 xs
  have h9 := mfe9_int_D9 xs
  have hθ0 : 0 ≤ 8 * ν - 1 / 8 := by linarith
  have hθ1 : 0 ≤ 1 - (8 * ν - 1 / 8) := by linarith
  nlinarith [mul_le_mul_of_nonneg_left h1 hθ1, mul_le_mul_of_nonneg_left h9 hθ0]

/-! ## Section 4: Exact-to-rational transfer for every `Re ≥ 1` -/

theorem lam_codes (k : Nat) (hk : k < 9) :
    |mfe9D1_lam k / 64 - cR k| ≤ 1 / (2 : ℝ) ^ 44 ∧ |mfe9D1_lam k - LR k| ≤ 1 / (2 : ℝ) ^ 50 := by
  have hcases : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 := by omega
  rcases beta_sq_bounds with ⟨b1, b2⟩
  rcases hcases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  · simp only [cR, LR, mfe9_int_c44, mfe9_int_L50, List.getD, List.getElem?_cons_succ,
      List.getElem?_cons_zero, Option.getD_some]
    push_cast
    refine ⟨?_, ?_⟩
    · first | exact lam0_err | exact lam1_err | exact lam2_err | exact lam3_err | exact lam4_err
            | exact lam5_err | exact lam6_err | exact lam7_err | exact lam8_err
    · simp only [mfe9D1_lam, mfe9D1_alpha, mfe9D1_gamma]
      rw [abs_le]; constructor <;> norm_num <;> linarith

theorem exact_split (Re : ℝ) (k : Nat) (xs : Nat → ℝ) :
    mfe9ExactD1 Re k xs - fNu (1 / Re) k xs =
      (mfe9ExactD1 64 k xs - mfe9_d1_Re64_fRat k xs) + (mfe9D1_lam k / 64 - cR k) * xs k -
        (1 / Re) * ((mfe9D1_lam k - LR k) * xs k) := by
  unfold mfe9ExactD1 fNu; ring

/-- `|f_exact,Re - f_ν| ≤ (5 r + 6 r²) 2^-44` for every `Re ≥ 1`, `ν = 1/Re`. -/
theorem ode_diff_interval (Re : ℝ) (hRe : 1 ≤ Re) (xs : Nat → ℝ) (k : Nat) (hk : k < 9) :
    |mfe9ExactD1 Re k xs - fNu (1 / Re) k xs| ≤
      (5 * Real.sqrt (normSq9 xs) + 6 * Real.sqrt (normSq9 xs) ^ 2) / (2 : ℝ) ^ 44 := by
  set r := Real.sqrt (normSq9 xs) with hr_def
  have hr : 0 ≤ r := Real.sqrt_nonneg _
  have hxk : |xs k| ≤ r := coord_abs_le_sqrt_normSq9 xs k hk
  have h64 : |mfe9ExactD1 64 k xs - mfe9_d1_Re64_fRat k xs| ≤ (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 :=
    mfe9ExactD1_Re64_ode_diff_le xs k hk
  obtain ⟨hc, hL⟩ := lam_codes k hk
  have hν0 : 0 < 1 / Re := by positivity
  have hν1 : 1 / Re ≤ 1 := by rw [div_le_one (by linarith)]; exact hRe
  have t1 : |(mfe9D1_lam k / 64 - cR k) * xs k| ≤ (1 / (2 : ℝ) ^ 44) * r := by
    rw [abs_mul]; exact mul_le_mul hc hxk (abs_nonneg _) (by positivity)
  have t2 : |(1 / Re) * ((mfe9D1_lam k - LR k) * xs k)| ≤ (1 / (2 : ℝ) ^ 44) * r := by
    rw [abs_mul, abs_mul, abs_of_pos hν0]
    have hm : |mfe9D1_lam k - LR k| * |xs k| ≤ (1 / (2 : ℝ) ^ 50) * r :=
      mul_le_mul hL hxk (abs_nonneg _) (by positivity)
    have hm' : (1 / Re) * (|mfe9D1_lam k - LR k| * |xs k|) ≤ 1 * ((1 / (2 : ℝ) ^ 50) * r) :=
      mul_le_mul hν1 hm (by positivity) (by norm_num)
    have h5044 : (1 / (2 : ℝ) ^ 50) * r ≤ (1 / (2 : ℝ) ^ 44) * r :=
      mul_le_mul_of_nonneg_right (by norm_num) hr
    linarith
  rw [exact_split]
  have htri := abs_add_le (mfe9ExactD1 64 k xs - mfe9_d1_Re64_fRat k xs + (mfe9D1_lam k / 64 - cR k) * xs k)
    (-((1 / Re) * ((mfe9D1_lam k - LR k) * xs k)))
  rw [abs_neg, ← sub_eq_add_neg] at htri
  have htri2 := abs_add_le (mfe9ExactD1 64 k xs - mfe9_d1_Re64_fRat k xs) ((mfe9D1_lam k / 64 - cR k) * xs k)
  have hsum : (5 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 =
      (3 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 + (1 / (2 : ℝ) ^ 44) * r + (1 / (2 : ℝ) ^ 44) * r := by ring
  linarith

theorem dE_split (Re : ℝ) (xs : Nat → ℝ) :
    mfe9ExactD1EnergyDeriv Re xs - dENu (1 / Re) xs =
      (1 / Re) * (-((mfe9D1_lam 0 - LR 0) * xs 0) - (mfe9D1_lam 0 - LR 0) * xs 0 * xs 0 -
        (mfe9D1_lam 1 - LR 1) * xs 1 * xs 1 - (mfe9D1_lam 2 - LR 2) * xs 2 * xs 2 -
        (mfe9D1_lam 3 - LR 3) * xs 3 * xs 3 - (mfe9D1_lam 4 - LR 4) * xs 4 * xs 4 -
        (mfe9D1_lam 5 - LR 5) * xs 5 * xs 5 - (mfe9D1_lam 6 - LR 6) * xs 6 * xs 6 -
        (mfe9D1_lam 7 - LR 7) * xs 7 * xs 7 - (mfe9D1_lam 8 - LR 8) * xs 8 * xs 8) := by
  unfold mfe9ExactD1EnergyDeriv dENu hR; ring

/-- `|Ė_exact,Re - Ė_ν| ≤ (r + 9 r²) 2^-44` for every `Re ≥ 1`. -/
theorem dE_diff_interval (Re : ℝ) (hRe : 1 ≤ Re) (xs : Nat → ℝ) :
    |mfe9ExactD1EnergyDeriv Re xs - dENu (1 / Re) xs| ≤
      (Real.sqrt (normSq9 xs) + 9 * Real.sqrt (normSq9 xs) ^ 2) / (2 : ℝ) ^ 44 := by
  set r := Real.sqrt (normSq9 xs) with hr_def
  have hr : 0 ≤ r := Real.sqrt_nonneg _
  have hx : ∀ k, k < 9 → |xs k| ≤ r := fun k hk => coord_abs_le_sqrt_normSq9 xs k hk
  have hν0 : 0 < 1 / Re := by positivity
  have hν1 : 1 / Re ≤ 1 := by rw [div_le_one (by linarith)]; exact hRe
  have hδ : ∀ k, k < 9 → |mfe9D1_lam k - LR k| ≤ 1 / (2 : ℝ) ^ 44 := fun k hk =>
    le_trans (lam_codes k hk).2 (by norm_num)
  have t0 := term1_bound _ (xs 0) r hr (hδ 0 (by norm_num)) (hx 0 (by norm_num))
  have s0 := term2_bound _ (xs 0) (xs 0) r hr (hδ 0 (by norm_num)) (hx 0 (by norm_num)) (hx 0 (by norm_num))
  have s1 := term2_bound _ (xs 1) (xs 1) r hr (hδ 1 (by norm_num)) (hx 1 (by norm_num)) (hx 1 (by norm_num))
  have s2 := term2_bound _ (xs 2) (xs 2) r hr (hδ 2 (by norm_num)) (hx 2 (by norm_num)) (hx 2 (by norm_num))
  have s3 := term2_bound _ (xs 3) (xs 3) r hr (hδ 3 (by norm_num)) (hx 3 (by norm_num)) (hx 3 (by norm_num))
  have s4 := term2_bound _ (xs 4) (xs 4) r hr (hδ 4 (by norm_num)) (hx 4 (by norm_num)) (hx 4 (by norm_num))
  have s5 := term2_bound _ (xs 5) (xs 5) r hr (hδ 5 (by norm_num)) (hx 5 (by norm_num)) (hx 5 (by norm_num))
  have s6 := term2_bound _ (xs 6) (xs 6) r hr (hδ 6 (by norm_num)) (hx 6 (by norm_num)) (hx 6 (by norm_num))
  have s7 := term2_bound _ (xs 7) (xs 7) r hr (hδ 7 (by norm_num)) (hx 7 (by norm_num)) (hx 7 (by norm_num))
  have s8 := term2_bound _ (xs 8) (xs 8) r hr (hδ 8 (by norm_num)) (hx 8 (by norm_num)) (hx 8 (by norm_num))
  have hneg : ∀ a : ℝ, |-a| = |a| := fun a => abs_neg a
  set inner := -((mfe9D1_lam 0 - LR 0) * xs 0) - (mfe9D1_lam 0 - LR 0) * xs 0 * xs 0 -
        (mfe9D1_lam 1 - LR 1) * xs 1 * xs 1 - (mfe9D1_lam 2 - LR 2) * xs 2 * xs 2 -
        (mfe9D1_lam 3 - LR 3) * xs 3 * xs 3 - (mfe9D1_lam 4 - LR 4) * xs 4 * xs 4 -
        (mfe9D1_lam 5 - LR 5) * xs 5 * xs 5 - (mfe9D1_lam 6 - LR 6) * xs 6 * xs 6 -
        (mfe9D1_lam 7 - LR 7) * xs 7 * xs 7 - (mfe9D1_lam 8 - LR 8) * xs 8 * xs 8 with hinner
  have hin : |inner| ≤ (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 := by
    have h10 := abs_add10_le (-((mfe9D1_lam 0 - LR 0) * xs 0)) (-((mfe9D1_lam 0 - LR 0) * xs 0 * xs 0))
      (-((mfe9D1_lam 1 - LR 1) * xs 1 * xs 1)) (-((mfe9D1_lam 2 - LR 2) * xs 2 * xs 2))
      (-((mfe9D1_lam 3 - LR 3) * xs 3 * xs 3)) (-((mfe9D1_lam 4 - LR 4) * xs 4 * xs 4))
      (-((mfe9D1_lam 5 - LR 5) * xs 5 * xs 5)) (-((mfe9D1_lam 6 - LR 6) * xs 6 * xs 6))
      (-((mfe9D1_lam 7 - LR 7) * xs 7 * xs 7)) (-((mfe9D1_lam 8 - LR 8) * xs 8 * xs 8))
    simp only [hneg] at h10
    have heq : inner = -((mfe9D1_lam 0 - LR 0) * xs 0) + -((mfe9D1_lam 0 - LR 0) * xs 0 * xs 0) +
      -((mfe9D1_lam 1 - LR 1) * xs 1 * xs 1) + -((mfe9D1_lam 2 - LR 2) * xs 2 * xs 2) +
      -((mfe9D1_lam 3 - LR 3) * xs 3 * xs 3) + -((mfe9D1_lam 4 - LR 4) * xs 4 * xs 4) +
      -((mfe9D1_lam 5 - LR 5) * xs 5 * xs 5) + -((mfe9D1_lam 6 - LR 6) * xs 6 * xs 6) +
      -((mfe9D1_lam 7 - LR 7) * xs 7 * xs 7) + -((mfe9D1_lam 8 - LR 8) * xs 8 * xs 8) := by
      rw [hinner]; ring
    rw [heq]
    refine le_trans h10 ?_
    linarith [show (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 =
      (1 / (2 : ℝ) ^ 44) * r + 9 * ((1 / (2 : ℝ) ^ 44) * r ^ 2) by ring]
  rw [dE_split, abs_mul, abs_of_pos hν0]
  have hB : 0 ≤ (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 := by positivity
  calc 1 / Re * |inner| ≤ 1 * ((r + 9 * r ^ 2) / (2 : ℝ) ^ 44) :=
        mul_le_mul hν1 hin (abs_nonneg _) (by norm_num)
    _ = (r + 9 * r ^ 2) / (2 : ℝ) ^ 44 := one_mul _

/-! ## Section 5: Main theorem — exact irrational MFE-9, every `Re ∈ [64/9, 64]` -/

theorem mfe9_int_V_allDeg234 : allDeg234 9 mfe9_int_V = true := by decide
theorem mfe9_int_V_sum2 : sumAbsDegZ 9 2 mfe9_int_V = 6094210804 := by decide
theorem mfe9_int_V_sum3 : sumAbsDegZ 9 3 mfe9_int_V = 58494018444 := by decide
theorem mfe9_int_V_sum4 : sumAbsDegZ 9 4 mfe9_int_V = 364955549144 := by decide

/-- **Theorem I2 (Reynolds-interval global exponential stability of the exact MFE-9 model).**
    For EVERY `Re ∈ [64/9, 64]` and EVERY differentiable solution `γ` of the exact irrational
    9-mode Moehlis–Faisst–Eckhardt equations (`L_x = 4π, L_z = 2π`), one and the same quartic
    `V₄` gives an explicit rate `ρ > 0` with
        `‖γ(t)‖² ≤ V₄(γ(0)) · exp(8 (E(γ(0)) + ½)) · exp(-ρ t)`   for all `t ≥ 0`. -/
theorem mfe9_interval_exact_global_exponential_stability
    (Re : ℝ) (hRe_lo : 64 / 9 ≤ Re) (hRe_hi : Re ≤ 64)
    (γ : ℝ → Nat → ℝ)
    (hODE : ∀ t, 0 ≤ t → ∀ k < 9, HasDerivAt (fun τ => γ τ k) (mfe9ExactD1 Re k (γ t)) t) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∀ t, 0 ≤ t →
      normSq9 (γ t) ≤ mfe9_int_V4 (γ 0) *
        Real.exp (8 * (shiftedEnergy9 (γ 0) + 1 / 2)) * Real.exp (-ρ * t) := by
  have hRe_pos : 0 < Re := by linarith
  have hRe1 : 1 ≤ Re := by linarith
  have hν_lo : 1 / 64 ≤ 1 / Re := one_div_le_one_div_of_le hRe_pos hRe_hi
  have hν_hi : 1 / Re ≤ 9 / 64 := by
    have h := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 64 / 9) hRe_lo
    norm_num at h ⊢; linarith
  -- 1. Absorbing ball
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
    exact mfe9_global_absorbing_ball a mfe9D1_lam Re hRe_pos hlam0_pos hlam_min
      (fun s hs => hasDerivAt_normSq9_shiftToTotal Re γ s (hODE s hs)) t ht
  -- 2. Trajectory bound `V₄(γ(t)) ≤ M_V ‖γ(t)‖²`
  let Bsq : ℝ := 2 * max (normSq9 (a 0)) 1 + 2
  let rmax : ℝ := Real.sqrt Bsq
  have hrmax_nn : 0 ≤ rmax := Real.sqrt_nonneg _
  let M_V : ℝ := ((6094210804 : ℝ) + (58494018444 : ℝ) * rmax + (364955549144 : ℝ) * rmax ^ 2) / (2 : ℝ) ^ 24
  have hMV_pos : 0 < M_V := by
    dsimp only [M_V]
    positivity
  have hV_hi : ∀ t, 0 ≤ t → mfe9_int_V4 (γ t) ≤ M_V * normSq9 (γ t) := by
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
    have hVabs := abs_evalPolyZ_le_deg234 9 (γ t) mfe9_int_V r hr_nn
      (fun k hk => coord_abs_le_sqrt_normSq9 (γ t) k hk) mfe9_int_V_allDeg234
    rw [mfe9_int_V_sum2, mfe9_int_V_sum3, mfe9_int_V_sum4] at hVabs
    have hVle : evalPolyZ 9 (γ t) mfe9_int_V ≤
        (6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4 := by
      have := le_trans (le_abs_self _) hVabs
      simpa using this
    have hfac : (6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4 ≤
        ((6094210804 : ℝ) + (58494018444 : ℝ) * rmax + (364955549144 : ℝ) * rmax ^ 2) * r ^ 2 := by
      have h3 : r ^ 3 ≤ rmax * r ^ 2 := by nlinarith
      have h4 : r ^ 4 ≤ rmax ^ 2 * r ^ 2 := by nlinarith
      nlinarith
    unfold mfe9_int_V4
    dsimp only [M_V]
    rw [← hr2_eq]
    have h24 : (0 : ℝ) < (2 : ℝ) ^ 24 := by positivity
    rw [div_mul_eq_mul_div]
    exact div_le_div_of_nonneg_right (le_trans hVle hfac) (le_of_lt h24)
  -- 3. Perturbation bound (exact vs rational lifted dissipation)
  let C2 : ℝ := 5 / 10 ^ 8
  let C6 : ℝ := 16 / 10 ^ 8
  have hC2 : C2 < 1 / (2 : ℝ) ^ 10 := by dsimp only [C2]; norm_num
  have hC6 : C6 ≤ 1 / (2 : ℝ) ^ 20 := by dsimp only [C6]; norm_num
  have hpert : ∀ x : Nat → ℝ,
      |(evalPolyDeriv 9 x (fun k => mfe9ExactD1 Re k x) mfe9_int_V / (2 : ℝ) ^ 24 +
          8 * mfe9ExactD1EnergyDeriv Re x * mfe9_int_V4 x) - Dnu (1 / Re) x| ≤
        C2 * normSq9 x + C6 * (normSq9 x) ^ 3 := by
    intro x
    set r := Real.sqrt (normSq9 x)
    have hr : 0 ≤ r := Real.sqrt_nonneg _
    have hr2 : r ^ 2 = normSq9 x := Real.sq_sqrt (normSq9_nonneg x)
    have hr6 : r ^ 6 = (normSq9 x) ^ 3 := by rw [← hr2]; ring
    have hdiff_eq :
        (evalPolyDeriv 9 x (fun k => mfe9ExactD1 Re k x) mfe9_int_V / (2 : ℝ) ^ 24 +
          8 * mfe9ExactD1EnergyDeriv Re x * mfe9_int_V4 x) - Dnu (1 / Re) x =
        evalPolyDeriv 9 x (fun k => mfe9ExactD1 Re k x - fNu (1 / Re) k x) mfe9_int_V / (2 : ℝ) ^ 24 +
        8 * (mfe9ExactD1EnergyDeriv Re x - dENu (1 / Re) x) * mfe9_int_V4 x := by
      unfold Dnu
      rw [← evalPolyDeriv_sub]; ring
    rw [hdiff_eq]
    have hB_nn : 0 ≤ (5 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44 := by positivity
    have hdV_raw := abs_evalPolyDeriv_le_deg234 9 x
      (fun k => mfe9ExactD1 Re k x - fNu (1 / Re) k x) mfe9_int_V
      r ((5 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44) hr hB_nn
      (fun k hk => coord_abs_le_sqrt_normSq9 x k hk)
      (fun k hk => ode_diff_interval Re hRe1 x k hk)
      mfe9_int_V_allDeg234
    rw [mfe9_int_V_sum2, mfe9_int_V_sum3, mfe9_int_V_sum4] at hdV_raw
    have hA : |evalPolyDeriv 9 x (fun k => mfe9ExactD1 Re k x - fNu (1 / Re) k x) mfe9_int_V /
        (2 : ℝ) ^ 24| ≤
        ((2 * (6094210804 : ℝ) * r + 3 * (58494018444 : ℝ) * r ^ 2 + 4 * (364955549144 : ℝ) * r ^ 3) *
          (5 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 := by
      rw [abs_div, abs_of_pos (show (0 : ℝ) < (2 : ℝ) ^ 24 by positivity)]
      have hstep := div_le_div_of_nonneg_right hdV_raw (show (0 : ℝ) ≤ (2 : ℝ) ^ 24 by positivity)
      have hrew : ((2 * (6094210804 : ℝ) * r + 3 * (58494018444 : ℝ) * r ^ 2 + 4 * (364955549144 : ℝ) * r ^ 3) *
          ((5 * r + 6 * r ^ 2) / (2 : ℝ) ^ 44)) / (2 : ℝ) ^ 24 =
          ((2 * (6094210804 : ℝ) * r + 3 * (58494018444 : ℝ) * r ^ 2 + 4 * (364955549144 : ℝ) * r ^ 3) *
          (5 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 := by ring
      simpa [hrew] using hstep
    have hdE_err := dE_diff_interval Re hRe1 x
    have hV_raw := abs_evalPolyZ_le_deg234 9 x mfe9_int_V r hr
      (fun k hk => coord_abs_le_sqrt_normSq9 x k hk) mfe9_int_V_allDeg234
    rw [mfe9_int_V_sum2, mfe9_int_V_sum3, mfe9_int_V_sum4] at hV_raw
    have hB : |8 * (mfe9ExactD1EnergyDeriv Re x - dENu (1 / Re) x) * mfe9_int_V4 x| ≤
        (8 * (r + 9 * r ^ 2) *
          ((6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 := by
      unfold mfe9_int_V4
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 8),
        abs_div, abs_of_pos (show (0 : ℝ) < (2 : ℝ) ^ 24 by positivity)]
      have hVdiv : |evalPolyZ 9 x mfe9_int_V| / (2 : ℝ) ^ 24 ≤
          ((6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4) / (2 : ℝ) ^ 24 :=
        div_le_div_of_nonneg_right hV_raw (show (0 : ℝ) ≤ (2 : ℝ) ^ 24 by positivity)
      have hmul := mul_le_mul hdE_err hVdiv (by positivity) (by positivity)
      have hmul8 := mul_le_mul_of_nonneg_left hmul (by norm_num : (0 : ℝ) ≤ 8)
      have hrew : 8 * (((r + 9 * r ^ 2) / (2 : ℝ) ^ 44) *
          (((6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4) / (2 : ℝ) ^ 24)) =
          (8 * (r + 9 * r ^ 2) *
            ((6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 := by
        ring
      rw [hrew] at hmul8
      linarith [show 8 * |mfe9ExactD1EnergyDeriv Re x - dENu (1 / Re) x| *
          (|evalPolyZ 9 x mfe9_int_V| / (2 : ℝ) ^ 24) =
          8 * (|mfe9ExactD1EnergyDeriv Re x - dENu (1 / Re) x| *
            (|evalPolyZ 9 x mfe9_int_V| / (2 : ℝ) ^ 24)) by ring]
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
        ((2 * (6094210804 : ℝ) * r + 3 * (58494018444 : ℝ) * r ^ 2 + 4 * (364955549144 : ℝ) * r ^ 3) *
          (5 * r + 6 * r ^ 2)) / (2 : ℝ) ^ 68 +
        (8 * (r + 9 * r ^ 2) *
          ((6094210804 : ℝ) * r ^ 2 + (58494018444 : ℝ) * r ^ 3 + (364955549144 : ℝ) * r ^ 4)) / (2 : ℝ) ^ 68 =
        (60942108040 : ℝ) / (2 : ℝ) ^ 68 * r ^ 2 +
        (999294492740 : ℝ) / (2 : ℝ) ^ 68 * r ^ 3 +
        (9258738640312 : ℝ) / (2 : ℝ) ^ 68 * r ^ 4 +
        (15890146900576 : ℝ) / (2 : ℝ) ^ 68 * r ^ 5 +
        (26276799538368 : ℝ) / (2 : ℝ) ^ 68 * r ^ 6 := by
      ring
    rw [hexpand] at htri
    linarith
  -- 4. Lifted dissipation along the exact trajectory, then exponential-energy lifting
  have hepsD : 0 < 1 / (2 : ℝ) ^ 10 - C2 := by linarith
  let V' : ℝ → ℝ := fun s =>
    evalPolyDeriv 9 (γ s) (fun k => mfe9ExactD1 Re k (γ s)) mfe9_int_V / (2 : ℝ) ^ 24
  have hV_hd : ∀ s, 0 ≤ s → HasDerivAt (fun τ => mfe9_int_V4 (γ τ)) (V' s) s := by
    intro s hs
    exact (hasDerivAt_evalPolyZ 9 mfe9_int_V γ (fun k => mfe9ExactD1 Re k (γ s)) s (hODE s hs)).div_const _
  have hdiss : ∀ s, 0 ≤ s →
      V' s + 2 * 4 * mfe9ExactD1EnergyDeriv Re (γ s) * mfe9_int_V4 (γ s) ≤
        -(1 / (2 : ℝ) ^ 10 - C2) * normSq9 (γ s) := by
    intro s _
    have hrat := mfe9_int_D_interval (1 / Re) hν_lo hν_hi (γ s)
    have habs := irrational_ode_perturbation_global_decay
      (Dnu (1 / Re) (γ s))
      (V' s + 8 * mfe9ExactD1EnergyDeriv Re (γ s) * mfe9_int_V4 (γ s))
      (normSq9 (γ s)) (1 / (2 : ℝ) ^ 10) (1 / (2 : ℝ) ^ 20) C2 C6
      (normSq9_nonneg (γ s)) hC6 hrat (hpert (γ s))
    linarith
  have hV_lo : ∀ s, 0 ≤ s → 1 * normSq9 (γ s) ≤ mfe9_int_V4 (γ s) := by
    intro s _
    have hcoerc := mfe9_int_V_coercive (γ s)
    have hsq_nn : 0 ≤ (1 / (2 : ℝ) ^ 14) * (normSq9 (γ s)) ^ 2 := by positivity
    linarith
  refine ⟨(1 / (2 : ℝ) ^ 10 - C2) / M_V, div_pos hepsD hMV_pos, ?_⟩
  intro t ht
  have hmain := exp_energy_lifting_global_stability
    (fun τ => mfe9_int_V4 (γ τ)) V'
    (fun τ => shiftedEnergy9 (γ τ))
    (fun s => mfe9ExactD1EnergyDeriv Re (γ s))
    (fun τ => normSq9 (γ τ))
    4 1 M_V (1 / (2 : ℝ) ^ 10 - C2) (-(1 / 2))
    (by norm_num) one_pos hMV_pos hepsD
    hV_hd (fun s hs => hasDerivAt_shiftedEnergy9_exact Re γ s (hODE s hs))
    (fun s _ => mfe9_shifted_energy_ge_neg_half (γ s))
    (fun s _ => normSq9_nonneg (γ s))
    hV_lo hV_hi hdiss t ht
  have hR := hmain.2
  have hsimp : mfe9_int_V4 (γ 0) / 1 * Real.exp (2 * 4 * (shiftedEnergy9 (γ 0) - -(1 / 2))) *
      Real.exp (-((1 / (2 : ℝ) ^ 10 - C2) / M_V) * t) =
      mfe9_int_V4 (γ 0) * Real.exp (8 * (shiftedEnergy9 (γ 0) + 1 / 2)) *
      Real.exp (-((1 / (2 : ℝ) ^ 10 - C2) / M_V) * t) := by
    ring_nf
  linarith

end MFE9Stability.Interval
