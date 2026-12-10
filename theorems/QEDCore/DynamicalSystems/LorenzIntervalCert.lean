import QEDCore.DynamicalSystems.LorenzGradientLike
import QEDCore.DynamicalSystems.ChebIntGram

/-!
# Pure-Kernel Bridge: Continuous-Interval Chebyshev SOS Certificates for Lorenz-63

Connects the pure-integer 4D Chebyshev Matrix-Gram verifier (`ChebIntGram`) to the analytical
global convergence theorem (`LorenzGradientLike.lorenz_gradient_like_from_aux`), enabling
zero-`sorry`, zero-`native_decide`, pure-kernel `by decide` certification of Lorenz-63
gradient-like dynamics over continuous parameter intervals `ρ ∈ [ρ_min, ρ_max]`.

## Coordinate Scaling & Exact Integer Identity
For fixed `ρ ∈ [(rMid - rHalf)/rDen, (rMid + rHalf)/rDen]` with `rHalf > 0, rDen > 0`:
* `u₁(t) = x(t) / 10`, `u₂(t) = y(t) / 12`, `u₃(t) = (z(t) - 10) / 12`,
* `w = (rDen * ρ - rMid) / rHalf ∈ [-1, 1]`, so `ρ = (rMid + rHalf * w) / rDen`.

With rescaled integer vector field `F = 180 * rDen * (1/10) * du/dt` and integer-cleared
Chebyshev auxiliary function `V_Z = D_lcm * V_exact`, the scaled Lie derivative satisfies:
`40 * K_B² * LieInt(V_Z) = 2304 * rDen * K_B² * D_lcm * rhsInt`
`  + 7200 * rDen * (G₀ + G₁) + 225 * rDen * (W_fac *₁₆ (G₂ + G₃))`
where `rhsInt` evaluates to `(1/2) * (y - x)²`, `W_fac` evaluates to `2 * (1 - w²) ≥ 0`,
and each `G_b = expandGramBilinear B_b Q_b` is certified PSD via pure-integer two-scale
Cholesky + diagonal dominance.
-/

namespace QEDCore.DynamicalSystems.LorenzIntervalCert

open QEDCore.DynamicalSystems.LorenzGradientLike
open QEDCore.DynamicalSystems.ChebIntGram
open Filter Topology

/-! ## Section 1: Scaled Two-Scale Cholesky + Diagonal-Dominance PSD Soundness -/

/-- Generalized two-scale Cholesky + diagonal-dominance PSD certificate:
    `qScale * Q - cScale * (C C^T)` diagonally dominant with `qScale > 0`, `cScale ≥ 0`
    implies `z^T Q z ≥ 0` for every real vector `z`. Keeping `cCols` unscaled by `D_lcm`
    avoids inflating the Cholesky factor entries. -/
theorem cholesky_dd_hi_nonneg_scaled (qScale cScale : Int) (qHi cCols : List (List Int)) (z : List ℝ)
    (hq : 0 < qScale) (hc : 0 ≤ cScale)
    (hcheck : checkDDHi (subHi (scaleHi qScale qHi) (scaleHi cScale (sumOuterShifted cCols))) = true) :
    0 ≤ evalQuadHi z qHi := by
  have hdd := checkDDHi_nonneg _ z hcheck
  rw [evalQuadHi_subHi, evalQuadHi_scaleHi, evalQuadHi_scaleHi] at hdd
  have hcc := evalQuadHi_sumOuterShifted_nonneg cCols z
  have hqR : (0 : ℝ) < (qScale : ℝ) := by exact_mod_cast hq
  have hcR : (0 : ℝ) ≤ (cScale : ℝ) := by exact_mod_cast hc
  have hprod : 0 ≤ (cScale : ℝ) * evalQuadHi z (sumOuterShifted cCols) := mul_nonneg hcR hcc
  nlinarith

/-! ## Section 2: Uniform Boundedness of `evalCheb4` on Bounded Boxes -/

theorem chebT_abs_bound (n : Nat) {x R : ℝ} (hR : 1 ≤ R) (hx : |x| ≤ R) :
    |chebT n x| ≤ (3 * R) ^ n := by
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    match n with
    | 0 => simp [chebT]
    | 1 =>
      simp only [chebT, pow_one]
      linarith
    | n + 2 =>
      rw [chebT_succ_succ]
      have h1 := ih (n + 1) (by omega)
      have h0 := ih n (by omega)
      have htri : |2 * x * chebT (n + 1) x - chebT n x| ≤
          |2 * x * chebT (n + 1) x| + |chebT n x| := abs_sub _ _
      have hmul : |2 * x * chebT (n + 1) x| ≤ 2 * R * (3 * R) ^ (n + 1) := by
        rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
        have h2R : 0 ≤ 2 * R := by linarith
        have h2x : 2 * |x| ≤ 2 * R := by linarith
        exact mul_le_mul h2x h1 (abs_nonneg _) h2R
      have hpow0 : (3 * R) ^ n ≤ R * (3 * R) ^ (n + 1) := by
        have h3R : 1 ≤ 3 * R := by linarith
        have hnn : 0 ≤ (3 * R) ^ n := by positivity
        have hstep : (3 * R) ^ n * 1 ≤ (3 * R) ^ n * (3 * R * R) :=
          mul_le_mul_of_nonneg_left (by nlinarith) hnn
        simpa [pow_succ, mul_assoc, mul_comm, mul_left_comm] using hstep
      have hfinal : 2 * R * (3 * R) ^ (n + 1) + R * (3 * R) ^ (n + 1) = (3 * R) ^ (n + 2) := by
        rw [pow_succ]; ring
      linarith

theorem evalCheb4_bounded_on_box (p : ChebPolyZ) (R : ℝ) (hR : 1 ≤ R) :
    ∃ M : ℝ, ∀ u1 u2 u3 w : ℝ, |u1| ≤ R → |u2| ≤ R → |u3| ≤ R → |w| ≤ R →
      |evalCheb4 u1 u2 u3 w p| ≤ M := by
  induction p with
  | nil =>
    exact ⟨0, fun _ _ _ _ _ _ _ _ => by simp [evalCheb4]⟩
  | cons hd tl ih =>
    rcases hd with ⟨k, c⟩
    obtain ⟨Mtl, hMtl⟩ := ih
    refine ⟨|(c : ℝ)| * ((3 * R) ^ (keyA k) * (3 * R) ^ (keyB k) * (3 * R) ^ (keyC k) * (3 * R) ^ (keyD k)) + Mtl, ?_⟩
    intro u1 u2 u3 w h1 h2 h3 hw
    simp only [evalCheb4, evalKey4]
    have ha := chebT_abs_bound (keyA k) hR h1
    have hb := chebT_abs_bound (keyB k) hR h2
    have hc := chebT_abs_bound (keyC k) hR h3
    have hd_b := chebT_abs_bound (keyD k) hR hw
    have hkey : |chebT (keyA k) u1 * chebT (keyB k) u2 * chebT (keyC k) u3 * chebT (keyD k) w| ≤
        (3 * R) ^ (keyA k) * (3 * R) ^ (keyB k) * (3 * R) ^ (keyC k) * (3 * R) ^ (keyD k) := by
      rw [abs_mul, abs_mul, abs_mul]
      have h12 : |chebT (keyA k) u1| * |chebT (keyB k) u2| ≤ (3 * R) ^ (keyA k) * (3 * R) ^ (keyB k) :=
        mul_le_mul ha hb (abs_nonneg _) (by positivity)
      have h123 : |chebT (keyA k) u1| * |chebT (keyB k) u2| * |chebT (keyC k) u3| ≤
          (3 * R) ^ (keyA k) * (3 * R) ^ (keyB k) * (3 * R) ^ (keyC k) :=
        mul_le_mul h12 hc (abs_nonneg _) (by positivity)
      exact mul_le_mul h123 hd_b (abs_nonneg _) (by positivity)
    have hterm : |(c : ℝ) * (chebT (keyA k) u1 * chebT (keyB k) u2 * chebT (keyC k) u3 * chebT (keyD k) w)| ≤
        |(c : ℝ)| * ((3 * R) ^ (keyA k) * (3 * R) ^ (keyB k) * (3 * R) ^ (keyC k) * (3 * R) ^ (keyD k)) := by
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left hkey (abs_nonneg _)
    have htail := hMtl u1 u2 u3 w h1 h2 h3 hw
    exact le_trans (abs_add_le _ _) (add_le_add hterm htail)

/-! ## Section 3: Exact Lorenz-63 Integer Vector Field & Certificate Structure -/

/-- Exact integer Chebyshev vector field `F = 180 * rDen * (1/10) * du/dt`
    under scaling `x = 10 u₁, y = 12 u₂, z = 10 + 12 u₃, ρ = (rMid + rHalf * w) / rDen`. -/
def lorenzF1 (rDen : Int) : ChebPolyZ :=
  [(key4 0 1 0 0, 216 * rDen), (key4 1 0 0 0, -180 * rDen)]

def lorenzF2 (rMid rHalf rDen : Int) : ChebPolyZ :=
  [(key4 1 0 0 0, 15 * (rMid - 10 * rDen)),
   (key4 1 0 1 0, -180 * rDen),
   (key4 0 1 0 0, -18 * rDen),
   (key4 1 0 0 1, 15 * rHalf)]

def lorenzF3 (rDen : Int) : ChebPolyZ :=
  [(key4 1 1 0 0, 180 * rDen),
   (key4 0 0 1 0, -48 * rDen),
   (key4 0 0 0 0, -40 * rDen)]

/-- `rhsInt` evaluates to `2 * (6 u₂ - 5 u₁)² = (1/2) * (y - x)²`. -/
def lorenzRhsInt : ChebPolyZ :=
  [(key4 0 0 0 0, 61), (key4 2 0 0 0, 25), (key4 0 2 0 0, 36), (key4 1 1 0 0, -120)]

/-- `wFacInt` evaluates to `1 - T₂(w) = 2 * (1 - w²) ≥ 0` on `w ∈ [-1, 1]`. -/
def lorenzWFacInt : ChebPolyZ :=
  [(key4 0 0 0 0, 1), (key4 0 0 0 2, -1)]

theorem evalCheb4_lorenzF1 (rDen : Int) (u1 u2 u3 w : ℝ) :
    evalCheb4 u1 u2 u3 w (lorenzF1 rDen) =
      18 * (rDen : ℝ) * (12 * u2 - 10 * u1) := by
  simp [lorenzF1, evalCheb4, evalKey4, key4, keyA, keyB, keyC, keyD, chebT]
  ring

theorem evalCheb4_lorenzF2 (rMid rHalf rDen : Int) (u1 u2 u3 w : ℝ) :
    evalCheb4 u1 u2 u3 w (lorenzF2 rMid rHalf rDen) =
      15 * (10 * u1 * ((rMid : ℝ) + (rHalf : ℝ) * w - (rDen : ℝ) * (10 + 12 * u3)) -
            (rDen : ℝ) * (12 * u2)) / 10 := by
  simp [lorenzF2, evalCheb4, evalKey4, key4, keyA, keyB, keyC, keyD, chebT]
  ring

theorem evalCheb4_lorenzF3 (rDen : Int) (u1 u2 u3 w : ℝ) :
    evalCheb4 u1 u2 u3 w (lorenzF3 rDen) =
      15 * (rDen : ℝ) * ((10 * u1) * (12 * u2) - (8 / 3 : ℝ) * (10 + 12 * u3)) / 10 := by
  simp [lorenzF3, evalCheb4, evalKey4, key4, keyA, keyB, keyC, keyD, chebT]
  ring

theorem evalCheb4_lorenzRhsInt (u1 u2 u3 w : ℝ) :
    evalCheb4 u1 u2 u3 w lorenzRhsInt = (1 / 2 : ℝ) * (12 * u2 - 10 * u1) ^ 2 := by
  simp [lorenzRhsInt, evalCheb4, evalKey4, key4, keyA, keyB, keyC, keyD, chebT]
  ring

theorem evalCheb4_lorenzWFacInt (u1 u2 u3 w : ℝ) :
    evalCheb4 u1 u2 u3 w lorenzWFacInt = 2 * (1 - w ^ 2) := by
  simp [lorenzWFacInt, evalCheb4, evalKey4, key4, keyA, keyB, keyC, keyD, chebT]
  ring

/-- Complete pure-integer certificate for a continuous Lorenz-63 parameter interval
    `ρ ∈ [(rMid - rHalf)/rDen, (rMid + rHalf)/rDen]`. -/
structure LorenzIntervalCert where
  rMid : Int
  rHalf : Int
  rDen : Int
  dLcm : Int
  kB : Int
  cScaleSq : Int
  vPoly : ChebPolyZ
  b0 : List ChebPolyZ
  q0 : List (List Int)
  c0 : List (List Int)
  b1 : List ChebPolyZ
  q1 : List (List Int)
  c1 : List (List Int)
  b2 : List ChebPolyZ
  q2 : List (List Int)
  c2 : List (List Int)
  b3 : List ChebPolyZ
  q3 : List (List Int)
  c3 : List (List Int)

/-- Pure-integer scaled Lie derivative `LieInt(V) = F₁ *₁₆ ∂₀V + F₂ *₁₆ ∂₁V + F₃ *₁₆ ∂₂V`. -/
def lorenzLieInt (rMid rHalf rDen : Int) (vPoly : ChebPolyZ) : ChebPolyZ :=
  normalizeCheb4 (
    mulCheb4Scale16 (lorenzF1 rDen) (derivCheb4 0 vPoly) ++
    mulCheb4Scale16 (lorenzF2 rMid rHalf rDen) (derivCheb4 1 vPoly) ++
    mulCheb4Scale16 (lorenzF3 rDen) (derivCheb4 2 vPoly))

/-- Pure-integer decidable checker for `LorenzIntervalCert`:
    1. Positivity of scaling parameters (`rHalf, rDen, dLcm, kB, cScaleSq > 0`),
    2. Key-packing bounds (`V` keys `< 15`, all basis keys `< 16`, so no base-32 overflow),
    3. Exact two-scale Cholesky + diagonal-dominance PSD check on all 4 Gram blocks,
    4. Exact zero-residual polynomial identity check across all 4D Chebyshev monomials. -/
def checkLorenzIntervalCert (cert : LorenzIntervalCert) : Bool :=
  let hpos :=
    decide (0 < cert.rHalf) &&
    decide (0 < cert.rDen) &&
    decide (0 < cert.dLcm) &&
    decide (0 < cert.kB) &&
    decide (0 < cert.cScaleSq)
  let hkeys :=
    allKeysLt 15 cert.vPoly &&
    cert.b0.all (allKeysLt 16) &&
    cert.b1.all (allKeysLt 16) &&
    cert.b2.all (allKeysLt 16) &&
    cert.b3.all (allKeysLt 16)
  let hpsd :=
    checkDDHi (subHi (scaleHi cert.cScaleSq cert.q0) (scaleHi cert.dLcm (sumOuterShifted cert.c0))) &&
    checkDDHi (subHi (scaleHi cert.cScaleSq cert.q1) (scaleHi cert.dLcm (sumOuterShifted cert.c1))) &&
    checkDDHi (subHi (scaleHi cert.cScaleSq cert.q2) (scaleHi cert.dLcm (sumOuterShifted cert.c2))) &&
    checkDDHi (subHi (scaleHi cert.cScaleSq cert.q3) (scaleHi cert.dLcm (sumOuterShifted cert.c3)))
  let kB2 := cert.kB * cert.kB
  let lhs := scaleCheb4 (40 * kB2) (lorenzLieInt cert.rMid cert.rHalf cert.rDen cert.vPoly)
  let g0 := expandGramBilinear cert.b0 cert.q0
  let g1 := expandGramBilinear cert.b1 cert.q1
  let g2 := expandGramBilinear cert.b2 cert.q2
  let g3 := expandGramBilinear cert.b3 cert.q3
  let g23 := normalizeCheb4 (g2 ++ g3)
  let wg23 := mulCheb4Scale16 lorenzWFacInt g23
  let rhs :=
    scaleCheb4 (2304 * cert.rDen * kB2 * cert.dLcm) lorenzRhsInt ++
    scaleCheb4 (7200 * cert.rDen) (g0 ++ g1) ++
    scaleCheb4 (225 * cert.rDen) wg23
  let diff := normalizeCheb4 (lhs ++ scaleCheb4 (-1) rhs)
  hpos && hkeys && hpsd && allKeysLt 16 g23 && diff.isEmpty

/-! ## Section 4: Key-Bound Helpers & Soundness Theorem -/

theorem allKeysLt_mono {b1 b2 : Nat} (h : b1 ≤ b2) (p : ChebPolyZ)
    (hp : allKeysLt b1 p = true) : allKeysLt b2 p = true := by
  induction p with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k, c⟩
    simp only [allKeysLt, List.all_cons, Bool.and_eq_true] at hp ⊢
    refine ⟨?_, ih hp.2⟩
    have hk := hp.1
    simp only [key4Lt, Bool.and_eq_true, decide_eq_true_eq] at hk ⊢
    omega

theorem allKeysLt_deriv1D_map (f : Nat → Nat) (ts : List (Nat × Int)) (c : Int)
    (hf : ∀ n < 16, key4Lt 16 (f n) = true)
    (hts : ts.all (fun x => decide (x.1 < 16)) = true) :
    allKeysLt 16 (ts.map (fun x => (f x.1, c * x.2))) = true := by
  induction ts with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨n, dc⟩
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hts
    simp only [List.map_cons, allKeysLt, List.all_cons, Bool.and_eq_true]
    exact ⟨hf n hts.1, ih hts.2⟩

theorem allKeysLt_derivCheb4 (var : Nat) (p : ChebPolyZ) (hp : allKeysLt 15 p = true) :
    allKeysLt 16 (derivCheb4 var p) = true := by
  induction p with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k, c⟩
    simp only [allKeysLt, List.all_cons, Bool.and_eq_true] at hp
    have hk := hp.1
    simp only [key4Lt, Bool.and_eq_true, decide_eq_true_eq] at hk
    rcases hk with ⟨⟨⟨ha, hb⟩, hc⟩, hd_lt⟩
    simp only [derivCheb4]
    apply allKeysLt_append
    · split
      · refine allKeysLt_deriv1D_map (fun n => key4 n (keyB k) (keyC k) (keyD k)) _ c ?_
          (chebDeriv1DExact_lt (keyA k) 16 (by omega))
        intro na hna
        have hcmp := key4_components na (keyB k) (keyC k) (keyD k) (by omega) (by omega) (by omega)
        simp only [key4Lt, hcmp.1, hcmp.2.1, hcmp.2.2.1, hcmp.2.2.2, Bool.and_eq_true, decide_eq_true_eq]
        omega
      · split
        · refine allKeysLt_deriv1D_map (fun n => key4 (keyA k) n (keyC k) (keyD k)) _ c ?_
            (chebDeriv1DExact_lt (keyB k) 16 (by omega))
          intro nb hnb
          have hcmp := key4_components (keyA k) nb (keyC k) (keyD k) (by omega) (by omega) (by omega)
          simp only [key4Lt, hcmp.1, hcmp.2.1, hcmp.2.2.1, hcmp.2.2.2, Bool.and_eq_true, decide_eq_true_eq]
          omega
        · refine allKeysLt_deriv1D_map (fun n => key4 (keyA k) (keyB k) n (keyD k)) _ c ?_
            (chebDeriv1DExact_lt (keyC k) 16 (by omega))
          intro nc hnc
          have hcmp := key4_components (keyA k) (keyB k) nc (keyD k) (by omega) (by omega) (by omega)
          simp only [key4Lt, hcmp.1, hcmp.2.1, hcmp.2.2.1, hcmp.2.2.2, Bool.and_eq_true, decide_eq_true_eq]
          omega
    · exact ih hp.2

theorem allKeysLt_lorenzF1 (rDen : Int) : allKeysLt 16 (lorenzF1 rDen) = true := by
  simp [lorenzF1, allKeysLt, key4Lt, key4, keyA, keyB, keyC, keyD]

theorem allKeysLt_lorenzF2 (rMid rHalf rDen : Int) :
    allKeysLt 16 (lorenzF2 rMid rHalf rDen) = true := by
  simp [lorenzF2, allKeysLt, key4Lt, key4, keyA, keyB, keyC, keyD]

theorem allKeysLt_lorenzF3 (rDen : Int) : allKeysLt 16 (lorenzF3 rDen) = true := by
  simp [lorenzF3, allKeysLt, key4Lt, key4, keyA, keyB, keyC, keyD]

theorem allKeysLt_lorenzWFacInt : allKeysLt 16 lorenzWFacInt = true := by
  simp [lorenzWFacInt, allKeysLt, key4Lt, key4, keyA, keyB, keyC, keyD]

/-- **Master Continuous-Interval Soundness Theorem for Lorenz-63:**
    If `checkLorenzIntervalCert cert = true`, then for EVERY real parameter
    `ρ ∈ [max(1, (rMid - rHalf)/rDen), (rMid + rHalf)/rDen]` and EVERY global Lorenz-63
    solution `(x, y, z)`, the trajectory converges as `t → ∞` to one of the equilibria
    `{O, C_+(ρ), C_-(ρ)}` (gradient-like dynamics — ruling out periodic orbits and chaos!). -/
theorem lorenz_interval_cert_sound (cert : LorenzIntervalCert)
    (hcert : checkLorenzIntervalCert cert = true)
    {ρ : ℝ} (hρ1 : 1 ≤ ρ)
    (hρ_lo : ((cert.rMid - cert.rHalf : Int) : ℝ) / (cert.rDen : ℝ) ≤ ρ)
    (hρ_hi : ρ ≤ ((cert.rMid + cert.rHalf : Int) : ℝ) / (cert.rDen : ℝ))
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z) :
    ∃ a b c : ℝ, IsLorenzEquilibrium ρ a b c ∧
      Tendsto x atTop (nhds a) ∧ Tendsto y atTop (nhds b) ∧ Tendsto z atTop (nhds c) := by
  -- 1. Unpack boolean checks cleanly
  unfold checkLorenzIntervalCert at hcert
  dsimp only at hcert
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hcert
  rcases hcert with ⟨⟨⟨⟨hpos, hkeys⟩, hpsd⟩, hg23Keys⟩, hdiffEmpty⟩
  rcases hpos with ⟨⟨⟨⟨hrHalf_pos, hrDen_pos⟩, hdLcm_pos⟩, hkB_pos⟩, hcScale_pos⟩
  rcases hkeys with ⟨⟨⟨⟨hvKeys, hb0Keys⟩, hb1Keys⟩, hb2Keys⟩, hb3Keys⟩
  rcases hpsd with ⟨⟨⟨hpsd0, hpsd1⟩, hpsd2⟩, hpsd3⟩
  have hrHalfR : (0 : ℝ) < (cert.rHalf : ℝ) := by exact_mod_cast hrHalf_pos
  have hrDenR : (0 : ℝ) < (cert.rDen : ℝ) := by exact_mod_cast hrDen_pos
  have hdLcmR : (0 : ℝ) < (cert.dLcm : ℝ) := by exact_mod_cast hdLcm_pos
  have hkBR : (0 : ℝ) < (cert.kB : ℝ) := by exact_mod_cast hkB_pos
  -- 2. Define scaled coordinates u₁, u₂, u₃ and parameter w ∈ [-1, 1]
  let u1 : ℝ → ℝ := fun t => x t / 10
  let u2 : ℝ → ℝ := fun t => y t / 12
  let u3 : ℝ → ℝ := fun t => (z t - 10) / 12
  let w : ℝ := ((cert.rDen : ℝ) * ρ - (cert.rMid : ℝ)) / (cert.rHalf : ℝ)
  have hρ_eq : (cert.rDen : ℝ) * ρ = (cert.rMid : ℝ) + (cert.rHalf : ℝ) * w := by
    dsimp only [w]; field_simp [hrHalfR.ne']; ring
  have hw_lo : -1 ≤ w := by
    dsimp only [w]
    rw [le_div_iff₀ hrHalfR]
    have hlo : ((cert.rMid - cert.rHalf : Int) : ℝ) ≤ (cert.rDen : ℝ) * ρ := by
      have := (div_le_iff₀ hrDenR).mp hρ_lo
      linarith
    push_cast at hlo; linarith
  have hw_hi : w ≤ 1 := by
    dsimp only [w]
    rw [div_le_iff₀ hrHalfR]
    have hhi : (cert.rDen : ℝ) * ρ ≤ ((cert.rMid + cert.rHalf : Int) : ℝ) := by
      have := (le_div_iff₀ hrDenR).mp hρ_hi
      linarith
    push_cast at hhi; linarith
  have h1mw2 : 0 ≤ 1 - w ^ 2 := by nlinarith
  -- 3. Trajectory derivatives in u-coordinates
  let du1 : ℝ → ℝ := fun t => (10 * (y t - x t)) / 10
  let du2 : ℝ → ℝ := fun t => (x t * (ρ - z t) - y t) / 12
  let du3 : ℝ → ℝ := fun t => (x t * y t - (8 / 3 : ℝ) * z t) / 12
  have hu1_d : ∀ t, HasDerivAt u1 (du1 t) t := fun t => (hsol.hx t).div_const 10
  have hu2_d : ∀ t, HasDerivAt u2 (du2 t) t := fun t => (hsol.hy t).div_const 12
  have hu3_d : ∀ t, HasDerivAt u3 (du3 t) t := fun t => ((hsol.hz t).sub_const 10).div_const 12
  -- 4. Auxiliary trajectory V_traj(t) = evalCheb4 (u1 t) (u2 t) (u3 t) w cert.vPoly
  let V_traj : ℝ → ℝ := fun t => evalCheb4 (u1 t) (u2 t) (u3 t) w cert.vPoly
  let D_traj : ℝ → ℝ := fun t =>
    evalCheb4 (u1 t) (u2 t) (u3 t) w (derivCheb4 0 cert.vPoly) * du1 t +
    evalCheb4 (u1 t) (u2 t) (u3 t) w (derivCheb4 1 cert.vPoly) * du2 t +
    evalCheb4 (u1 t) (u2 t) (u3 t) w (derivCheb4 2 cert.vPoly) * du3 t
  have hV_deriv : ∀ t ≥ 0, HasDerivAt V_traj (D_traj t) t := fun t _ =>
    hasDerivAt_evalCheb4_traj (hu1_d t) (hu2_d t) (hu3_d t) cert.vPoly
      (allKeysLt_mono (by omega) cert.vPoly hvKeys)
  -- 5. Boundedness of V_traj on [0, ∞) from Lorenz absorbing ellipsoid
  have hV_bdd : ∃ M, ∀ t ≥ 0, V_traj t ≤ M := by
    obtain ⟨B, hB_pos, hB⟩ := lorenz_coord_bounded hsol
    let R : ℝ := B + 2
    have hR : 1 ≤ R := by dsimp only [R]; linarith
    obtain ⟨M, hM⟩ := evalCheb4_bounded_on_box cert.vPoly R hR
    refine ⟨M, fun t ht => ?_⟩
    rcases hB t ht with ⟨hx, hy, hz⟩
    have h1 : |u1 t| ≤ R := by
      dsimp only [u1, R]
      rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 10)]; linarith
    have h2 : |u2 t| ≤ R := by
      dsimp only [u2, R]
      rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 12)]; linarith
    have h3 : |u3 t| ≤ R := by
      dsimp only [u3, R]
      rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 12)]
      have : |z t - 10| ≤ B + 10 := le_trans (abs_sub _ _) (by norm_num; linarith)
      linarith
    have hwR : |w| ≤ R := by
      rw [abs_le]; constructor <;> linarith
    exact (le_abs_self _).trans (hM (u1 t) (u2 t) (u3 t) w h1 h2 h3 hwR)
  -- 6. Coercivity bound D_traj t ≥ (dLcm / 10) * (y t - x t)^2 from pure-integer identity + PSD!
  have hD_ge : ∀ t ≥ 0, ((cert.dLcm : ℝ) / 10) * (y t - x t) ^ 2 ≤ D_traj t := by
    intro t _
    -- Connect LieInt to D_traj
    have hF1 : evalCheb4 (u1 t) (u2 t) (u3 t) w (lorenzF1 cert.rDen) = 18 * (cert.rDen : ℝ) * du1 t := by
      rw [evalCheb4_lorenzF1]
      dsimp only [u1, u2, du1]; ring
    have hF2 : evalCheb4 (u1 t) (u2 t) (u3 t) w (lorenzF2 cert.rMid cert.rHalf cert.rDen) =
        18 * (cert.rDen : ℝ) * du2 t := by
      rw [evalCheb4_lorenzF2]
      dsimp only [u1, u2, u3, du2]
      have hsub : (cert.rMid : ℝ) + (cert.rHalf : ℝ) * w - (cert.rDen : ℝ) * (10 + 12 * ((z t - 10) / 12)) =
          (cert.rDen : ℝ) * (ρ - z t) := by linarith [hρ_eq]
      rw [hsub]; ring
    have hF3 : evalCheb4 (u1 t) (u2 t) (u3 t) w (lorenzF3 cert.rDen) = 18 * (cert.rDen : ℝ) * du3 t := by
      rw [evalCheb4_lorenzF3]
      dsimp only [u1, u2, u3, du3]; ring
    have hLie : evalCheb4 (u1 t) (u2 t) (u3 t) w (lorenzLieInt cert.rMid cert.rHalf cert.rDen cert.vPoly) =
        288 * (cert.rDen : ℝ) * D_traj t := by
      unfold lorenzLieInt
      rw [evalCheb4_normalizeCheb4, evalCheb4_append, evalCheb4_append,
          evalCheb4_mulCheb4Scale16 _ _ _ _ _ _ (allKeysLt_lorenzF1 _) (allKeysLt_derivCheb4 0 _ hvKeys),
          evalCheb4_mulCheb4Scale16 _ _ _ _ _ _ (allKeysLt_lorenzF2 _ _ _) (allKeysLt_derivCheb4 1 _ hvKeys),
          evalCheb4_mulCheb4Scale16 _ _ _ _ _ _ (allKeysLt_lorenzF3 _) (allKeysLt_derivCheb4 2 _ hvKeys),
          hF1, hF2, hF3]
      dsimp only [D_traj]; ring
    -- Evaluate zero-residual identity `diff = []`
    have hdiff_nil :
        normalizeCheb4 (
          scaleCheb4 (40 * (cert.kB * cert.kB)) (lorenzLieInt cert.rMid cert.rHalf cert.rDen cert.vPoly) ++
          scaleCheb4 (-1) (
            scaleCheb4 (2304 * cert.rDen * (cert.kB * cert.kB) * cert.dLcm) lorenzRhsInt ++
            scaleCheb4 (7200 * cert.rDen) (expandGramBilinear cert.b0 cert.q0 ++ expandGramBilinear cert.b1 cert.q1) ++
            scaleCheb4 (225 * cert.rDen) (mulCheb4Scale16 lorenzWFacInt
              (normalizeCheb4 (expandGramBilinear cert.b2 cert.q2 ++ expandGramBilinear cert.b3 cert.q3))))) = [] :=
      List.isEmpty_iff.mp hdiffEmpty
    have heval0 : evalCheb4 (u1 t) (u2 t) (u3 t) w
        (scaleCheb4 (40 * (cert.kB * cert.kB)) (lorenzLieInt cert.rMid cert.rHalf cert.rDen cert.vPoly) ++
          scaleCheb4 (-1) (
            scaleCheb4 (2304 * cert.rDen * (cert.kB * cert.kB) * cert.dLcm) lorenzRhsInt ++
            scaleCheb4 (7200 * cert.rDen) (expandGramBilinear cert.b0 cert.q0 ++ expandGramBilinear cert.b1 cert.q1) ++
            scaleCheb4 (225 * cert.rDen) (mulCheb4Scale16 lorenzWFacInt
              (normalizeCheb4 (expandGramBilinear cert.b2 cert.q2 ++ expandGramBilinear cert.b3 cert.q3))))) = 0 := by
      rw [← evalCheb4_normalizeCheb4, hdiff_nil]; rfl
    rw [evalCheb4_append, evalCheb4_scaleCheb4, evalCheb4_scaleCheb4,
        evalCheb4_append, evalCheb4_append,
        evalCheb4_scaleCheb4, evalCheb4_scaleCheb4, evalCheb4_scaleCheb4,
        evalCheb4_append,
        evalCheb4_mulCheb4Scale16 _ _ _ _ _ _ allKeysLt_lorenzWFacInt hg23Keys,
        evalCheb4_normalizeCheb4, evalCheb4_append,
        evalCheb4_lorenzRhsInt, evalCheb4_lorenzWFacInt,
        evalCheb4_expandGramBilinear _ _ _ _ _ _ hb0Keys,
        evalCheb4_expandGramBilinear _ _ _ _ _ _ hb1Keys,
        evalCheb4_expandGramBilinear _ _ _ _ _ _ hb2Keys,
        evalCheb4_expandGramBilinear _ _ _ _ _ _ hb3Keys,
        hLie] at heval0
    -- Nonnegativity of all 4 Gram blocks via two-scale Cholesky + DD
    have hQ0 : 0 ≤ evalQuadHi (cert.b0.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q0 :=
      cholesky_dd_hi_nonneg_scaled cert.cScaleSq cert.dLcm cert.q0 cert.c0 _ hcScale_pos hdLcm_pos.le hpsd0
    have hQ1 : 0 ≤ evalQuadHi (cert.b1.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q1 :=
      cholesky_dd_hi_nonneg_scaled cert.cScaleSq cert.dLcm cert.q1 cert.c1 _ hcScale_pos hdLcm_pos.le hpsd1
    have hQ2 : 0 ≤ evalQuadHi (cert.b2.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q2 :=
      cholesky_dd_hi_nonneg_scaled cert.cScaleSq cert.dLcm cert.q2 cert.c2 _ hcScale_pos hdLcm_pos.le hpsd2
    have hQ3 : 0 ≤ evalQuadHi (cert.b3.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q3 :=
      cholesky_dd_hi_nonneg_scaled cert.cScaleSq cert.dLcm cert.q3 cert.c3 _ hcScale_pos hdLcm_pos.le hpsd3
    have hyx : 12 * u2 t - 10 * u1 t = y t - x t := by dsimp only [u1, u2]; ring
    rw [hyx] at heval0
    push_cast at heval0
    have hpos_scale : 0 < (cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ)) := by positivity
    have hsum01 : 0 ≤ (7200 * (cert.rDen : ℝ)) *
        (16 * evalQuadHi (cert.b0.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q0 +
         16 * evalQuadHi (cert.b1.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q1) := by
      positivity
    have hsum23 : 0 ≤ (225 * (cert.rDen : ℝ)) *
        (16 * (2 * (1 - w ^ 2)) *
          (16 * evalQuadHi (cert.b2.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q2 +
           16 * evalQuadHi (cert.b3.map (evalCheb4 (u1 t) (u2 t) (u3 t) w)) cert.q3)) := by
      positivity
    have hineq : 1152 * (cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ)) * (cert.dLcm : ℝ) * (y t - x t) ^ 2 ≤
        11520 * (cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ)) * D_traj t := by
      linarith
    have hfactor : 11520 * ((cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ))) *
        (((cert.dLcm : ℝ) / 10) * (y t - x t) ^ 2) ≤
        11520 * ((cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ))) * D_traj t := by
      linarith
    have h11520 : 0 < 11520 * ((cert.rDen : ℝ) * ((cert.kB : ℝ) * (cert.kB : ℝ))) := by positivity
    exact le_of_mul_le_mul_left hfactor h11520
  -- 7. Invoke the analytical convergence theorem!
  exact lorenz_gradient_like_from_aux hρ1 (by positivity : (0 : ℝ) < (cert.dLcm : ℝ) / 10)
    hsol hV_deriv hD_ge hV_bdd

/-! ## Section 5: Modular Split Checkers (Low-Memory Pure-Kernel Reduction) -/

def checkCertPos (cert : LorenzIntervalCert) : Bool :=
  decide (0 < cert.rHalf) && decide (0 < cert.rDen) &&
  decide (0 < cert.dLcm) && decide (0 < cert.kB) && decide (0 < cert.cScaleSq)

def checkCertKeys (cert : LorenzIntervalCert) : Bool :=
  allKeysLt 15 cert.vPoly &&
  cert.b0.all (allKeysLt 16) && cert.b1.all (allKeysLt 16) &&
  cert.b2.all (allKeysLt 16) && cert.b3.all (allKeysLt 16)

def checkCertPSD0 (cert : LorenzIntervalCert) : Bool :=
  checkDDHi (subHi (scaleHi cert.cScaleSq cert.q0) (scaleHi cert.dLcm (sumOuterShifted cert.c0)))

def checkCertPSD1 (cert : LorenzIntervalCert) : Bool :=
  checkDDHi (subHi (scaleHi cert.cScaleSq cert.q1) (scaleHi cert.dLcm (sumOuterShifted cert.c1)))

def checkCertPSD2 (cert : LorenzIntervalCert) : Bool :=
  checkDDHi (subHi (scaleHi cert.cScaleSq cert.q2) (scaleHi cert.dLcm (sumOuterShifted cert.c2)))

def checkCertPSD3 (cert : LorenzIntervalCert) : Bool :=
  checkDDHi (subHi (scaleHi cert.cScaleSq cert.q3) (scaleHi cert.dLcm (sumOuterShifted cert.c3)))

def checkCertDiff (cert : LorenzIntervalCert) (g0 g1 g2 g3 : ChebPolyZ) : Bool :=
  let kB2 := cert.kB * cert.kB
  let lhs := scaleCheb4 (40 * kB2) (lorenzLieInt cert.rMid cert.rHalf cert.rDen cert.vPoly)
  let g23 := normalizeCheb4 (g2 ++ g3)
  let wg23 := mulCheb4Scale16 lorenzWFacInt g23
  let rhs :=
    scaleCheb4 (2304 * cert.rDen * kB2 * cert.dLcm) lorenzRhsInt ++
    scaleCheb4 (7200 * cert.rDen) (g0 ++ g1) ++
    scaleCheb4 (225 * cert.rDen) wg23
  allKeysLt 16 g23 && (normalizeCheb4 (lhs ++ scaleCheb4 (-1) rhs)).isEmpty

/-- Modular assembly of `checkLorenzIntervalCert cert = true` from per-block pure-kernel checks,
    allowing the Lean 4 kernel to reclaim its reduction cache between blocks (~5× lower peak RAM). -/
theorem checkLorenzIntervalCert_of_split (cert : LorenzIntervalCert)
    (g0 g1 g2 g3 : ChebPolyZ)
    (hpos : checkCertPos cert = true)
    (hkeys : checkCertKeys cert = true)
    (hpsd0 : checkCertPSD0 cert = true)
    (hpsd1 : checkCertPSD1 cert = true)
    (hpsd2 : checkCertPSD2 cert = true)
    (hpsd3 : checkCertPSD3 cert = true)
    (hg0 : expandGramBilinear cert.b0 cert.q0 = g0)
    (hg1 : expandGramBilinear cert.b1 cert.q1 = g1)
    (hg2 : expandGramBilinear cert.b2 cert.q2 = g2)
    (hg3 : expandGramBilinear cert.b3 cert.q3 = g3)
    (hdiff : checkCertDiff cert g0 g1 g2 g3 = true) :
    checkLorenzIntervalCert cert = true := by
  unfold checkLorenzIntervalCert
  dsimp only
  rw [hg0, hg1, hg2, hg3]
  unfold checkCertPos at hpos
  unfold checkCertKeys at hkeys
  unfold checkCertPSD0 at hpsd0
  unfold checkCertPSD1 at hpsd1
  unfold checkCertPSD2 at hpsd2
  unfold checkCertPSD3 at hpsd3
  unfold checkCertDiff at hdiff
  dsimp only at hdiff
  simp only [Bool.and_eq_true] at hpos hkeys hdiff ⊢
  exact ⟨⟨⟨⟨hpos, hkeys⟩, ⟨⟨⟨hpsd0, hpsd1⟩, hpsd2⟩, hpsd3⟩⟩, hdiff.1⟩, hdiff.2⟩

end QEDCore.DynamicalSystems.LorenzIntervalCert
