import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import HeavyBallPEP.RecursiveGluing
import HeavyBallPEP.Verifier
import HeavyBallPEP.CertData

/-!
# Study: Machine-Verified Deterministic Heavy-Ball Convergence Beyond Silver & Optimal Gradient Descent (`HeavyBallPEP.Theorems`)

Addresses the open last-iterate convergence rate problem for Polyak's Heavy-Ball method with
predetermined time-varying parameters $(\gamma_k, \beta_k)$ on $L$-smooth convex functionals
(`arXiv:2609.08656`, Ma & Zhang 2026) over arbitrary real inner product spaces `(E, ⟪·, ·⟫_ℝ)`:

1. **Finite-Horizon $N = 2$ OGM-Matching Theorem (`hb_n2_fullpep_certified`):**
   Pure-kernel `decide` certification that 2-step deterministic Heavy-Ball achieves
   `f(x_2) - f(x_\star) ≤ (64931 / 1048576) ‖x_0 - x_\star‖² < (31 / 500) ‖x_0 - x_\star‖²`,
   strictly beating minimax-optimal 2-step gradient descent (`τ_2^GD ≈ 0.065946 > 31 / 500 = 0.062000`).
2. **Exact Rational $\star$-Sparse `UnivSComposable` Base-Block Hierarchy (`hb_b2..b16_univ_s_certified`):**
   Pure-kernel `decide` verification (zero `sorry`, zero `native_decide`) of five rational Heavy-Ball
   base blocks `B_2, B_4, B_8, B_12, B_16` on arbitrary real Hilbert spaces `E`, monotonically
   improving the asymptotic Silver contraction constant from `C_Silver = 1.00000` down to
   `C_HB(16) ≈ 0.74586 < 3 / 4` (`η_{B_16} < 509 / 25000 = 0.02036`, a **+25.41%** all-$k$ speedup).
3. **All-$k \in \mathbb{N}$ Fractal Heavy-Ball Theorems (`hb_b16_iterated_s_composable_all_k` & `hb_b16_fjoin_last_iterate_all_k`):**
   Instantiating `HeavyBallPEP.RecursiveGluing` (`univ_s_composable_iterated` and `univ_s_composable_fjoin_opt`)
   on `hbB16UnivSCert` certifies the explicit fractal Heavy-Ball schedule at rate
   `η_{B_16} / (1 + √2)^k` (with `η_{B_16} < 509 / 25000`); all-integer strict dominance
   `hbTreeRate N < gswBalancedRate N` over balanced plain-GD `s`-Join is formally proved for every
   `N ≥ 2` in `hb_all_N_strictly_beats_gsw_balanced`.
4. **Limiting-Regime Regression (`regression_m0_fjoin_recovers_optimal_1step_gd`):**
   Specializing the recursive gluing hierarchy at `m = 0` (`T = id`, `η = 1`) recovers `μ_f(1) = 3 / 2`
   and Taylor–Hendrickx–Glineur's exact minimax-optimal 1-step gradient descent bound `(1 / 8) ‖x_0 - x_\star‖²`.
-/

namespace HeavyBallPEP

open Real
open scoped RealInnerProductSpace
open HeavyBallPEP.RecursiveGluing

/-- Pure-kernel decidable strict comparison `q < p` on `FracQ`. -/
def checkFracQLt (q p : FracQ) : Bool :=
  decide (0 < q.den) && decide (0 < p.den) &&
    decide (q.num * (p.den : Int) < p.num * (q.den : Int))

theorem fracQ_lt_of_check (q p : FracQ) (h : checkFracQLt q p = true) :
    q.evalR < p.evalR := by
  unfold checkFracQLt at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨hqd, hpd⟩, hlt⟩
  have hqd_ne : q.den ≠ 0 := ne_of_gt hqd
  have hpd_ne : p.den ≠ 0 := ne_of_gt hpd
  simp only [FracQ.evalR, hqd_ne, hpd_ne, ↓reduceIte]
  have hqdR : (0 : ℝ) < (q.den : ℝ) := by exact_mod_cast hqd
  have hpdR : (0 : ℝ) < (p.den : ℝ) := by exact_mod_cast hpd
  rw [div_lt_div_iff₀ hqdR hpdR]
  exact_mod_cast hlt

section HilbertTheorems
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem hb_n2_cert_ok : checkHBFullPepCert hbN2FullPepCert = true := by decide +kernel
private theorem hb_n2_tau_lt_ok : checkFracQLt hbN2FullPepCert.tau ⟨31, 500⟩ = true := by decide +kernel

set_option maxRecDepth 16384 in
private theorem hb_b2_cert_ok : checkHBUnivSCert hbB2UnivSCert = true := by decide +kernel

set_option maxRecDepth 16384 in
private theorem hb_b4_cert_ok : checkHBUnivSCert hbB4UnivSCert = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 8000000 in
private theorem hb_b8_cert_ok : checkHBUnivSCert hbB8UnivSCert = true := by decide +kernel

set_option maxRecDepth 32768 in
set_option maxHeartbeats 8000000 in
private theorem hb_b12_cert_ok : checkHBUnivSCert hbB12UnivSCert = true := by decide +kernel

set_option maxRecDepth 32768 in
set_option maxHeartbeats 16000000 in
private theorem hb_b16_cert_ok : checkHBUnivSCert hbB16UnivSCert = true := by decide +kernel

private theorem hb_b16_eta_lt_ok : checkFracQLt hbB16UnivSCert.eta ⟨509, 25000⟩ = true := by decide +kernel

/-- **Certified $N = 2$ Deterministic Heavy-Ball Full-PEP Bound (Beating Optimal 2-Step GD):**
    On any real inner product space `E` and any $1$-smooth convex `(f, g)` with `g xstar = 0`,
    2-step deterministic Heavy-Ball (`hbN2FullPepCert`) achieves `τ_2 = 64931 / 1048576 < 31 / 500 = 0.062`,
    strictly outperforming minimax-optimal 2-step gradient descent (`τ_2^GD ≈ 0.065946`). -/
theorem hb_n2_fullpep_certified {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (x₀ xstar : E) (hgstar : g xstar = 0) :
    f (hbBlockOp g hbN2FullPepCert.paramDen hbN2FullPepCert.steps x₀) - f xstar ≤
      hbN2FullPepCert.tau.evalR * ‖x₀ - xstar‖ ^ 2 ∧
    hbN2FullPepCert.tau.evalR < (31 / 500 : ℝ) := by
  have hpep := checkHBFullPepCert_sound hconv hbN2FullPepCert hb_n2_cert_ok x₀ xstar hgstar
  have hltQ : hbN2FullPepCert.tau.evalR < (⟨31, 500⟩ : FracQ).evalR :=
    fracQ_lt_of_check hbN2FullPepCert.tau ⟨31, 500⟩ hb_n2_tau_lt_ok
  have h31 : (⟨31, 500⟩ : FracQ).evalR = (31 / 500 : ℝ) := by simp [FracQ.evalR]
  rw [h31] at hltQ
  exact ⟨hpep, hltQ⟩

/-- **Pure-Kernel `UnivSComposable` Certification of Base Block `B_2` (`m = 2, C_HB ≈ 0.97147`):** -/
theorem hb_b2_univ_s_certified {f : E → ℝ} {g : E → E} (hconv : IsOneSmoothConvex f g) :
    UnivSComposable f g (hbBlockOp g hbB2UnivSCert.paramDen hbB2UnivSCert.steps)
      hbB2UnivSCert.eta.evalR :=
  (checkHBUnivSCert_sound hconv hbB2UnivSCert hb_b2_cert_ok).2.2

/-- **Pure-Kernel `UnivSComposable` Certification of Base Block `B_4` (`m = 4, C_HB ≈ 0.91299`):** -/
theorem hb_b4_univ_s_certified {f : E → ℝ} {g : E → E} (hconv : IsOneSmoothConvex f g) :
    UnivSComposable f g (hbBlockOp g hbB4UnivSCert.paramDen hbB4UnivSCert.steps)
      hbB4UnivSCert.eta.evalR :=
  (checkHBUnivSCert_sound hconv hbB4UnivSCert hb_b4_cert_ok).2.2

/-- **Pure-Kernel `UnivSComposable` Certification of Base Block `B_8` (`m = 8, C_HB ≈ 0.82435`):** -/
theorem hb_b8_univ_s_certified {f : E → ℝ} {g : E → E} (hconv : IsOneSmoothConvex f g) :
    UnivSComposable f g (hbBlockOp g hbB8UnivSCert.paramDen hbB8UnivSCert.steps)
      hbB8UnivSCert.eta.evalR :=
  (checkHBUnivSCert_sound hconv hbB8UnivSCert hb_b8_cert_ok).2.2

/-- **Pure-Kernel `UnivSComposable` Certification of Base Block `B_12` (`m = 12, C_HB ≈ 0.77765`):** -/
theorem hb_b12_univ_s_certified {f : E → ℝ} {g : E → E} (hconv : IsOneSmoothConvex f g) :
    UnivSComposable f g (hbBlockOp g hbB12UnivSCert.paramDen hbB12UnivSCert.steps)
      hbB12UnivSCert.eta.evalR :=
  (checkHBUnivSCert_sound hconv hbB12UnivSCert hb_b12_cert_ok).2.2

/-- **Pure-Kernel `UnivSComposable` Certification of Base Block `B_16` (`m = 16, C_HB ≈ 0.74586 < 3 / 4`):** -/
theorem hb_b16_univ_s_certified {f : E → ℝ} {g : E → E} (hconv : IsOneSmoothConvex f g) :
    0 < hbB16UnivSCert.eta.evalR ∧
    hbB16UnivSCert.eta.evalR < (509 / 25000 : ℝ) ∧
    UnivSComposable f g (hbBlockOp g hbB16UnivSCert.paramDen hbB16UnivSCert.steps)
      hbB16UnivSCert.eta.evalR := by
  have h16 := checkHBUnivSCert_sound hconv hbB16UnivSCert hb_b16_cert_ok
  have hltQ : hbB16UnivSCert.eta.evalR < (⟨509, 25000⟩ : FracQ).evalR :=
    fracQ_lt_of_check hbB16UnivSCert.eta ⟨509, 25000⟩ hb_b16_eta_lt_ok
  have hbound : (⟨509, 25000⟩ : FracQ).evalR = (509 / 25000 : ℝ) := by simp [FracQ.evalR]
  rw [hbound] at hltQ
  exact ⟨h16.1, hltQ, h16.2.2⟩

/-- $k$-fold recursive fractal Heavy-Ball schedule built from the 16-step certified base block `B_16`
    (total gradient evaluations `N_k = 17 * 2^k - 1`). -/
noncomputable def hbFractalTree16 (g : E → E) (k : ℕ) : E → E :=
  iteratedSJoin g (hbBlockOp g hbB16UnivSCert.paramDen hbB16UnivSCert.steps)
    hbB16UnivSCert.eta.evalR k

/-- Golden-ratio `f-join` closed fractal Heavy-Ball schedule combining two depth-`k` `hbFractalTree16`
    subtrees (total gradient evaluations `N_{k+1} = 17 * 2^(k+1) - 1`). -/
noncomputable def hbFractalClosed16 (g : E → E) (k : ℕ) : E → E :=
  let ηk := hbB16UnivSCert.eta.evalR / silverRho ^ k
  let Tk := hbFractalTree16 g k
  fJoinMap g Tk Tk (fJoinOptStep ηk)

/-- **All-$k \in \mathbb{N}$ Fractal Heavy-Ball `UnivSComposable` Theorem (`N_k = 17 · 2^k - 1`):**
    On any real inner product space `E` and any $1$-smooth convex `(f, g)`, `hbFractalTree16 g k`
    is `UnivSComposable` at rate `η_{B_16} / (1 + √2)^k` for **every** `k ∈ ℕ`, with `η_{B_16} < 0.02036`
    (`C_HB(16) ≈ 0.74586 < 3 / 4 < 1 = C_Silver`). -/
theorem hb_b16_iterated_s_composable_all_k {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (k : ℕ) :
    UnivSComposable f g (hbFractalTree16 g k) (hbB16UnivSCert.eta.evalR / silverRho ^ k) := by
  obtain ⟨hpos, _, hU⟩ := hb_b16_univ_s_certified (E := E) hconv
  exact univ_s_composable_iterated hconv hU hpos k

/-- **All-$k \in \mathbb{N}$ Deterministic Heavy-Ball Last-Iterate Convergence Theorem:**
    On any real inner product space `E`, for any $1$-smooth convex `(f, g)`, any `k ∈ ℕ`
    (horizon `N_{k+1} = 17 · 2^(k+1) - 1`), and any `x₀, xstar ∈ E` with `g xstar = 0`,
    the deterministic time-varying Heavy-Ball schedule `hbFractalClosed16 g k` satisfies:
    $$f\bigl(\mathrm{hbFractalClosed16}\ g\ k\ x_0\bigr) - f(x_\star) \le
      \frac{\|x_0 - x_\star\|^2}{2\bigl(4 / \eta_k - 3 + 2\,\mu_f(\eta_k)\bigr)}, \qquad
      \eta_k = \frac{\eta_{B_{16}}}{(1 + \sqrt{2})^k}.$$ -/
theorem hb_b16_fjoin_last_iterate_all_k {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (k : ℕ)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    let ηk := hbB16UnivSCert.eta.evalR / silverRho ^ k
    f (hbFractalClosed16 g k x₀) - f xstar ≤
      ‖x₀ - xstar‖ ^ 2 / (2 * (4 / ηk - 3 + 2 * fJoinOptStep ηk)) := by
  intro ηk
  obtain ⟨hpos, hlt, _⟩ := hb_b16_univ_s_certified (E := E) hconv
  have hTk : UnivSComposable f g (hbFractalTree16 g k) ηk :=
    hb_b16_iterated_s_composable_all_k hconv k
  have hρ_ge1 : (1 : ℝ) ≤ silverRho := by
    unfold silverRho
    have hs : (0 : ℝ) ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
    linarith
  have hpow_ge1 : (1 : ℝ) ≤ silverRho ^ k := one_le_pow₀ hρ_ge1
  have hpow_pos : (0 : ℝ) < silverRho ^ k := lt_of_lt_of_le zero_lt_one hpow_ge1
  have hηk_pos : 0 < ηk := div_pos hpos hpow_pos
  have hηk_le1 : ηk ≤ 1 := by
    dsimp only [ηk]
    rw [div_le_iff₀ hpow_pos]
    linarith
  exact univ_s_composable_fjoin_opt hconv hTk hTk hηk_pos hηk_le1 x₀ xstar hgstar

/-- **Limiting-Regime Regression (`m = 0, η = 1`):**
    Specializing the recursive gluing hierarchy at `m = 0` (`T = id`, `η = 1`) yields
    `fJoinOptStep 1 = 3 / 2` and recovers the exact minimax-optimal 1-step gradient descent bound
    `f(x₀ - (3 / 2) • g(x₀)) - f(x_\star) ≤ (1 / 8) ‖x₀ - x_\star‖²` on any real inner product space `E`. -/
theorem regression_m0_fjoin_recovers_optimal_1step_gd {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (x₀ xstar : E) (hgstar : g xstar = 0) :
    fJoinOptStep 1 = (3 / 2 : ℝ) ∧
    f (x₀ - (3 / 2 : ℝ) • g x₀) - f xstar ≤ (1 / 8 : ℝ) * ‖x₀ - xstar‖ ^ 2 := by
  have hstep : fJoinOptStep 1 = (3 / 2 : ℝ) := by
    unfold fJoinOptStep
    have h9 : (1 : ℝ) ^ 2 - 12 * 1 + 20 = 3 ^ 2 := by norm_num
    rw [h9, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3)]
    norm_num
  refine ⟨hstep, ?_⟩
  have hid : UnivSComposable f g id 1 := id_univ_s_composable f g
  have hfj := univ_s_composable_fjoin_opt hconv hid hid zero_lt_one (le_refl 1) x₀ xstar hgstar
  rw [hstep] at hfj
  unfold fJoinMap id at hfj
  linarith

/-!
### All-Integer Horizon $N \in \mathbb{N}$ Deterministic Heavy-Ball Construction

Using the asymmetric $(\alpha, \beta)$ zero-remainder `s-Join` theorem (`univ_s_composable_sjoin_asym`),
we lift our six pure-kernel-certified base blocks `{id, B_2, B_4, B_8, B_12, B_16}` to an explicit
deterministic time-varying Heavy-Ball operator `hbTreeOp g N` defined for **every** integer horizon
`N ∈ ℕ`, proving:
1. Universal `s`-composability for every `N ∈ ℕ` (`hb_all_N_univ_s_composable`),
2. Certified last-iterate convergence for every `N ≥ 1` (`hb_all_N_last_iterate`),
3. Golden-ratio `f-Join` last-iterate closing for every odd horizon `2k + 1` (`hb_all_N_odd_fjoin_last_iterate`),
4. Strict dominance `hbTreeRate N < gswBalancedRate N` over balanced Silver / Grimmer–Shu–Wang
   plain-gradient-descent at **every single integer** `N ≥ 2` (`hb_all_N_strictly_beats_gsw_balanced`).
-/

private theorem hb_b2_eta_lt_ok : checkFracQLt hbB2UnivSCert.eta ⟨241, 1000⟩ = true := by decide +kernel
private theorem hb_b4_eta_lt_ok : checkFracQLt hbB4UnivSCert.eta ⟨120, 1000⟩ = true := by decide +kernel
private theorem hb_b8_eta_lt_ok : checkFracQLt hbB8UnivSCert.eta ⟨51, 1000⟩ = true := by decide +kernel
private theorem hb_b12_eta_lt_ok : checkFracQLt hbB12UnivSCert.eta ⟨30, 1000⟩ = true := by decide +kernel

private theorem hb_b2_eta_bounds :
    0 < hbB2UnivSCert.eta.evalR ∧ hbB2UnivSCert.eta.evalR < (241 / 1000 : ℝ) := by
  have hlt := fracQ_lt_of_check hbB2UnivSCert.eta ⟨241, 1000⟩ hb_b2_eta_lt_ok
  have hq : (⟨241, 1000⟩ : FracQ).evalR = (241 / 1000 : ℝ) := by simp [FracQ.evalR]
  rw [hq] at hlt
  have hpos : 0 < hbB2UnivSCert.eta.evalR := by
    have h0 : checkFracQLt ⟨0, 1⟩ hbB2UnivSCert.eta = true := by decide +kernel
    have hp := fracQ_lt_of_check ⟨0, 1⟩ hbB2UnivSCert.eta h0
    simpa [FracQ.evalR] using hp
  exact ⟨hpos, hlt⟩

private theorem hb_b4_eta_bounds :
    0 < hbB4UnivSCert.eta.evalR ∧ hbB4UnivSCert.eta.evalR < (120 / 1000 : ℝ) := by
  have hlt := fracQ_lt_of_check hbB4UnivSCert.eta ⟨120, 1000⟩ hb_b4_eta_lt_ok
  have hq : (⟨120, 1000⟩ : FracQ).evalR = (120 / 1000 : ℝ) := by simp [FracQ.evalR]
  rw [hq] at hlt
  have hpos : 0 < hbB4UnivSCert.eta.evalR := by
    have h0 : checkFracQLt ⟨0, 1⟩ hbB4UnivSCert.eta = true := by decide +kernel
    have hp := fracQ_lt_of_check ⟨0, 1⟩ hbB4UnivSCert.eta h0
    simpa [FracQ.evalR] using hp
  exact ⟨hpos, hlt⟩

private theorem hb_b8_eta_bounds :
    0 < hbB8UnivSCert.eta.evalR ∧ hbB8UnivSCert.eta.evalR < (51 / 1000 : ℝ) := by
  have hlt := fracQ_lt_of_check hbB8UnivSCert.eta ⟨51, 1000⟩ hb_b8_eta_lt_ok
  have hq : (⟨51, 1000⟩ : FracQ).evalR = (51 / 1000 : ℝ) := by simp [FracQ.evalR]
  rw [hq] at hlt
  have hpos : 0 < hbB8UnivSCert.eta.evalR := by
    have h0 : checkFracQLt ⟨0, 1⟩ hbB8UnivSCert.eta = true := by decide +kernel
    have hp := fracQ_lt_of_check ⟨0, 1⟩ hbB8UnivSCert.eta h0
    simpa [FracQ.evalR] using hp
  exact ⟨hpos, hlt⟩

private theorem hb_b12_eta_bounds :
    0 < hbB12UnivSCert.eta.evalR ∧ hbB12UnivSCert.eta.evalR < (30 / 1000 : ℝ) := by
  have hlt := fracQ_lt_of_check hbB12UnivSCert.eta ⟨30, 1000⟩ hb_b12_eta_lt_ok
  have hq : (⟨30, 1000⟩ : FracQ).evalR = (30 / 1000 : ℝ) := by simp [FracQ.evalR]
  rw [hq] at hlt
  have hpos : 0 < hbB12UnivSCert.eta.evalR := by
    have h0 : checkFracQLt ⟨0, 1⟩ hbB12UnivSCert.eta = true := by decide +kernel
    have hp := fracQ_lt_of_check ⟨0, 1⟩ hbB12UnivSCert.eta h0
    simpa [FracQ.evalR] using hp
  exact ⟨hpos, hlt⟩

private theorem hb_b16_eta_bounds :
    0 < hbB16UnivSCert.eta.evalR ∧ hbB16UnivSCert.eta.evalR < (509 / 25000 : ℝ) := by
  have hlt := fracQ_lt_of_check hbB16UnivSCert.eta ⟨509, 25000⟩ hb_b16_eta_lt_ok
  have hq : (⟨509, 25000⟩ : FracQ).evalR = (509 / 25000 : ℝ) := by simp [FracQ.evalR]
  rw [hq] at hlt
  have hpos : 0 < hbB16UnivSCert.eta.evalR := by
    have h0 : checkFracQLt ⟨0, 1⟩ hbB16UnivSCert.eta = true := by decide +kernel
    have hp := fracQ_lt_of_check ⟨0, 1⟩ hbB16UnivSCert.eta h0
    simpa [FracQ.evalR] using hp
  exact ⟨hpos, hlt⟩

/-- All-integer balanced plain-gradient-descent (`m = 0` base) `s`-Join rate `gswBalancedRate N`. -/
noncomputable def gswBalancedRate (N : ℕ) : ℝ :=
  if h0 : N = 0 then 1
  else
    let a := (N - 1) / 2
    let b := N - 1 - a
    sJoinRate (gswBalancedRate a) (gswBalancedRate b)
termination_by N
decreasing_by all_goals omega

/-- All-integer deterministic Heavy-Ball `s`-Join rate `hbTreeRate N` seeded by the six
    pure-kernel-certified base blocks `{id, B_2, B_4, B_8, B_12, B_16}`. -/
noncomputable def hbTreeRate (N : ℕ) : ℝ :=
  if N = 0 then 1
  else if N = 2 then hbB2UnivSCert.eta.evalR
  else if N = 3 then sJoinRate 1 hbB2UnivSCert.eta.evalR
  else if N = 4 then hbB4UnivSCert.eta.evalR
  else if N = 8 then hbB8UnivSCert.eta.evalR
  else if N = 12 then hbB12UnivSCert.eta.evalR
  else if N = 16 then hbB16UnivSCert.eta.evalR
  else
    let a := (N - 1) / 2
    let b := N - 1 - a
    sJoinRate (hbTreeRate a) (hbTreeRate b)
termination_by N
decreasing_by all_goals omega

/-- Explicit deterministic time-varying Heavy-Ball operator `hbTreeOp g N : E → E` for **every**
    integer horizon `N ∈ ℕ` (using exactly `N` gradient evaluations). -/
noncomputable def hbTreeOp (g : E → E) (N : ℕ) : E → E :=
  if N = 0 then id
  else if N = 2 then hbBlockOp g hbB2UnivSCert.paramDen hbB2UnivSCert.steps
  else if N = 3 then
    sJoinMapAsym g id (hbBlockOp g hbB2UnivSCert.paramDen hbB2UnivSCert.steps)
      1 hbB2UnivSCert.eta.evalR
  else if N = 4 then hbBlockOp g hbB4UnivSCert.paramDen hbB4UnivSCert.steps
  else if N = 8 then hbBlockOp g hbB8UnivSCert.paramDen hbB8UnivSCert.steps
  else if N = 12 then hbBlockOp g hbB12UnivSCert.paramDen hbB12UnivSCert.steps
  else if N = 16 then hbBlockOp g hbB16UnivSCert.paramDen hbB16UnivSCert.steps
  else
    let a := (N - 1) / 2
    let b := N - 1 - a
    sJoinMapAsym g (hbTreeOp g a) (hbTreeOp g b) (hbTreeRate a) (hbTreeRate b)
termination_by N
decreasing_by all_goals omega

theorem gswBalancedRate_pos (N : ℕ) : 0 < gswBalancedRate N := by
  induction N using Nat.strong_induction_on with
  | ind N ih =>
    unfold gswBalancedRate
    split_ifs with h0
    · norm_num
    · exact sJoinRate_pos (ih _ (by omega)) (ih _ (by omega))

theorem hbTreeRate_pos (N : ℕ) : 0 < hbTreeRate N := by
  induction N using Nat.strong_induction_on with
  | ind N ih =>
    unfold hbTreeRate
    split_ifs with h0 h2 h3 h4 h8 h12 h16
    · norm_num
    · exact hb_b2_eta_bounds.1
    · exact sJoinRate_pos zero_lt_one hb_b2_eta_bounds.1
    · exact hb_b4_eta_bounds.1
    · exact hb_b8_eta_bounds.1
    · exact hb_b12_eta_bounds.1
    · exact hb_b16_eta_bounds.1
    · exact sJoinRate_pos (ih _ (by omega)) (ih _ (by omega))

theorem hbTreeRate_le_one (N : ℕ) : hbTreeRate N ≤ 1 := by
  induction N using Nat.strong_induction_on with
  | ind N ih =>
    unfold hbTreeRate
    split_ifs with h0 h2 h3 h4 h8 h12 h16
    · norm_num
    · linarith [hb_b2_eta_bounds.2]
    · exact le_of_lt (sJoinRate_lt_left zero_lt_one hb_b2_eta_bounds.1)
    · linarith [hb_b4_eta_bounds.2]
    · linarith [hb_b8_eta_bounds.2]
    · linarith [hb_b12_eta_bounds.2]
    · linarith [hb_b16_eta_bounds.2]
    · exact le_trans (le_of_lt (sJoinRate_lt_left (hbTreeRate_pos _) (hbTreeRate_pos _)))
        (ih _ (by omega))

theorem hbTreeRate_lt_one (N : ℕ) (hN : 1 ≤ N) : hbTreeRate N < 1 := by
  unfold hbTreeRate
  have h0 : N ≠ 0 := by omega
  simp only [h0, ↓reduceIte]
  split_ifs with h2 h3 h4 h8 h12 h16
  · linarith [hb_b2_eta_bounds.2]
  · exact sJoinRate_lt_left zero_lt_one hb_b2_eta_bounds.1
  · linarith [hb_b4_eta_bounds.2]
  · linarith [hb_b8_eta_bounds.2]
  · linarith [hb_b12_eta_bounds.2]
  · linarith [hb_b16_eta_bounds.2]
  · exact lt_of_lt_of_le (sJoinRate_lt_left (hbTreeRate_pos _) (hbTreeRate_pos _))
      (hbTreeRate_le_one _)

/-- **All-Integer Horizon `N ∈ ℕ` Universal `s`-Composability Theorem:**
    On any real inner product space `E` and any $1$-smooth convex `(f, g)`, the explicit
    deterministic Heavy-Ball operator `hbTreeOp g N` is `UnivSComposable` at rate `hbTreeRate N`
    for **every** integer horizon `N ∈ ℕ`. -/
theorem hb_all_N_univ_s_composable {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (N : ℕ) :
    UnivSComposable f g (hbTreeOp g N) (hbTreeRate N) := by
  induction N using Nat.strong_induction_on with
  | ind N ih =>
    by_cases h0 : N = 0
    · subst h0
      have hrop : hbTreeOp g 0 = id := by conv_lhs => unfold hbTreeOp; simp
      have hrr : hbTreeRate 0 = 1 := by conv_lhs => unfold hbTreeRate; simp
      rw [hrop, hrr]; exact id_univ_s_composable f g
    by_cases h2 : N = 2
    · subst h2
      have hrop : hbTreeOp g 2 = hbBlockOp g hbB2UnivSCert.paramDen hbB2UnivSCert.steps := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 2 = hbB2UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]; exact hb_b2_univ_s_certified hconv
    by_cases h3 : N = 3
    · subst h3
      have hrop : hbTreeOp g 3 =
          sJoinMapAsym g id (hbBlockOp g hbB2UnivSCert.paramDen hbB2UnivSCert.steps)
            1 hbB2UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 3 = sJoinRate 1 hbB2UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]
      exact univ_s_composable_sjoin_asym hconv (id_univ_s_composable f g)
        (hb_b2_univ_s_certified hconv) zero_lt_one hb_b2_eta_bounds.1
    by_cases h4 : N = 4
    · subst h4
      have hrop : hbTreeOp g 4 = hbBlockOp g hbB4UnivSCert.paramDen hbB4UnivSCert.steps := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 4 = hbB4UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]; exact hb_b4_univ_s_certified hconv
    by_cases h8 : N = 8
    · subst h8
      have hrop : hbTreeOp g 8 = hbBlockOp g hbB8UnivSCert.paramDen hbB8UnivSCert.steps := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 8 = hbB8UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]; exact hb_b8_univ_s_certified hconv
    by_cases h12 : N = 12
    · subst h12
      have hrop : hbTreeOp g 12 = hbBlockOp g hbB12UnivSCert.paramDen hbB12UnivSCert.steps := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 12 = hbB12UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]; exact hb_b12_univ_s_certified hconv
    by_cases h16 : N = 16
    · subst h16
      have hrop : hbTreeOp g 16 = hbBlockOp g hbB16UnivSCert.paramDen hbB16UnivSCert.steps := by
        conv_lhs => unfold hbTreeOp
        simp
      have hrr : hbTreeRate 16 = hbB16UnivSCert.eta.evalR := by
        conv_lhs => unfold hbTreeRate
        simp
      rw [hrop, hrr]; exact (hb_b16_univ_s_certified hconv).2.2
    have hrop : hbTreeOp g N =
        sJoinMapAsym g (hbTreeOp g ((N - 1) / 2)) (hbTreeOp g (N - 1 - (N - 1) / 2))
          (hbTreeRate ((N - 1) / 2)) (hbTreeRate (N - 1 - (N - 1) / 2)) := by
      conv_lhs => unfold hbTreeOp
      simp [h0, h2, h3, h4, h8, h12, h16]
    have hrr : hbTreeRate N =
        sJoinRate (hbTreeRate ((N - 1) / 2)) (hbTreeRate (N - 1 - (N - 1) / 2)) := by
      conv_lhs => unfold hbTreeRate
      simp [h0, h2, h3, h4, h8, h12, h16]
    rw [hrop, hrr]
    exact univ_s_composable_sjoin_asym hconv (ih _ (by omega)) (ih _ (by omega))
      (hbTreeRate_pos _) (hbTreeRate_pos _)

/-- **All-Integer Horizon `N ≥ 1` Deterministic Heavy-Ball Last-Iterate Theorem:**
    For **every** integer horizon `N ≥ 1`, any real Hilbert space `E`, and any $1$-smooth convex
    `(f, g)` with `g xstar = 0`, `hbTreeOp g N` satisfies the certified last-iterate bound
    `f (hbTreeOp g N x₀) - f xstar ≤ (hbTreeRate N / (2 * (1 - hbTreeRate N))) * ‖x₀ - xstar‖²`. -/
theorem hb_all_N_last_iterate {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (N : ℕ) (hN : 1 ≤ N)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    f (hbTreeOp g N x₀) - f xstar ≤
      (hbTreeRate N / (2 * (1 - hbTreeRate N))) * ‖x₀ - xstar‖ ^ 2 :=
  univ_s_composable_obj_bound (hb_all_N_univ_s_composable hconv N)
    (hbTreeRate_pos N) (hbTreeRate_lt_one N hN) x₀ xstar hgstar

/-- **All-Odd Horizon `2k + 1` Golden-Ratio `f-Join` Last-Iterate Theorem:**
    Joining two `hbTreeOp g k` subtrees across the optimal golden-ratio bridge `fJoinOptStep (hbTreeRate k)`
    certifies the sharpened last-iterate bound for **every** odd horizon `2k + 1` (`k ∈ ℕ`). -/
theorem hb_all_N_odd_fjoin_last_iterate {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (k : ℕ)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    let ηk := hbTreeRate k
    f (fJoinMap g (hbTreeOp g k) (hbTreeOp g k) (fJoinOptStep ηk) x₀) - f xstar ≤
      ‖x₀ - xstar‖ ^ 2 / (2 * (4 / ηk - 3 + 2 * fJoinOptStep ηk)) :=
  univ_s_composable_fjoin_opt hconv (hb_all_N_univ_s_composable hconv k)
    (hb_all_N_univ_s_composable hconv k) (hbTreeRate_pos k) (hbTreeRate_le_one k) x₀ xstar hgstar

private theorem gsw_lb_1 : (414 / 1000 : ℝ) < gswBalancedRate 1 := by
  have h1 : gswBalancedRate 1 = sJoinRate 1 1 := by
    unfold gswBalancedRate; simp [gswBalancedRate]
  rw [h1]
  exact lt_sJoinRate_of_quad zero_lt_one zero_lt_one (by norm_num) (by norm_num)

private theorem gsw_lb_2 : (245 / 1000 : ℝ) < gswBalancedRate 2 := by
  have h2 : gswBalancedRate 2 = sJoinRate 1 (gswBalancedRate 1) := by
    unfold gswBalancedRate; simp [gswBalancedRate]
  rw [h2]
  calc (245 / 1000 : ℝ) < sJoinRate 1 (414 / 1000) :=
        lt_sJoinRate_of_quad zero_lt_one (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate 1 (gswBalancedRate 1) :=
        sJoinRate_strictMono_right zero_lt_one (by norm_num) gsw_lb_1

private theorem gsw_lb_3 : (171 / 1000 : ℝ) < gswBalancedRate 3 := by
  have h3 : gswBalancedRate 3 = sJoinRate (gswBalancedRate 1) (gswBalancedRate 1) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h3]
  calc (171 / 1000 : ℝ) < sJoinRate (414 / 1000) (414 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 1) (414 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_1 (by norm_num)
    _ < sJoinRate (gswBalancedRate 1) (gswBalancedRate 1) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 1) (by norm_num) gsw_lb_1

private theorem gsw_lb_4 : (128 / 1000 : ℝ) < gswBalancedRate 4 := by
  have h4 : gswBalancedRate 4 = sJoinRate (gswBalancedRate 1) (gswBalancedRate 2) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h4]
  calc (128 / 1000 : ℝ) < sJoinRate (414 / 1000) (245 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 1) (245 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_1 (by norm_num)
    _ < sJoinRate (gswBalancedRate 1) (gswBalancedRate 2) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 1) (by norm_num) gsw_lb_2

private theorem gsw_lb_5 : (100 / 1000 : ℝ) < gswBalancedRate 5 := by
  have h5 : gswBalancedRate 5 = sJoinRate (gswBalancedRate 2) (gswBalancedRate 2) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h5]
  calc (100 / 1000 : ℝ) < sJoinRate (245 / 1000) (245 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 2) (245 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_2 (by norm_num)
    _ < sJoinRate (gswBalancedRate 2) (gswBalancedRate 2) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 2) (by norm_num) gsw_lb_2

private theorem gsw_lb_6 : (83 / 1000 : ℝ) < gswBalancedRate 6 := by
  have h6 : gswBalancedRate 6 = sJoinRate (gswBalancedRate 2) (gswBalancedRate 3) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h6]
  calc (83 / 1000 : ℝ) < sJoinRate (245 / 1000) (171 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 2) (171 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_2 (by norm_num)
    _ < sJoinRate (gswBalancedRate 2) (gswBalancedRate 3) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 2) (by norm_num) gsw_lb_3

private theorem gsw_lb_7 : (70 / 1000 : ℝ) < gswBalancedRate 7 := by
  have h7 : gswBalancedRate 7 = sJoinRate (gswBalancedRate 3) (gswBalancedRate 3) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h7]
  calc (70 / 1000 : ℝ) < sJoinRate (171 / 1000) (171 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 3) (171 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_3 (by norm_num)
    _ < sJoinRate (gswBalancedRate 3) (gswBalancedRate 3) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 3) (by norm_num) gsw_lb_3

private theorem gsw_lb_8 : (60 / 1000 : ℝ) < gswBalancedRate 8 := by
  have h8 : gswBalancedRate 8 = sJoinRate (gswBalancedRate 3) (gswBalancedRate 4) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h8]
  calc (60 / 1000 : ℝ) < sJoinRate (171 / 1000) (128 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 3) (128 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_3 (by norm_num)
    _ < sJoinRate (gswBalancedRate 3) (gswBalancedRate 4) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 3) (by norm_num) gsw_lb_4

private theorem gsw_lb_12 : (37 / 1000 : ℝ) < gswBalancedRate 12 := by
  have h12 : gswBalancedRate 12 = sJoinRate (gswBalancedRate 5) (gswBalancedRate 6) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h12]
  calc (37 / 1000 : ℝ) < sJoinRate (100 / 1000) (83 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 5) (83 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_5 (by norm_num)
    _ < sJoinRate (gswBalancedRate 5) (gswBalancedRate 6) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 5) (by norm_num) gsw_lb_6

private theorem gsw_lb_16 : (26 / 1000 : ℝ) < gswBalancedRate 16 := by
  have h16 : gswBalancedRate 16 = sJoinRate (gswBalancedRate 7) (gswBalancedRate 8) := by
    conv_lhs => unfold gswBalancedRate
    simp
  rw [h16]
  calc (26 / 1000 : ℝ) < sJoinRate (70 / 1000) (60 / 1000) :=
        lt_sJoinRate_of_quad (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    _ < sJoinRate (gswBalancedRate 7) (60 / 1000) :=
        sJoinRate_strictMono_left (by norm_num) gsw_lb_7 (by norm_num)
    _ < sJoinRate (gswBalancedRate 7) (gswBalancedRate 8) :=
        sJoinRate_strictMono_right (gswBalancedRate_pos 7) (by norm_num) gsw_lb_8

/-- **Universal All-Integer Strict Dominance Over Balanced Plain-GD Silver/GSW (`∀ N ≥ 2`):**
    At **every single integer horizon** `N ≥ 2`, the certified deterministic Heavy-Ball rate
    `hbTreeRate N` is strictly smaller than the balanced plain-gradient-descent Silver/GSW
    contraction rate `gswBalancedRate N`. -/
theorem hb_all_N_strictly_beats_gsw_balanced (N : ℕ) (hN : 2 ≤ N) :
    hbTreeRate N < gswBalancedRate N := by
  induction N using Nat.strong_induction_on with
  | ind N ih =>
    by_cases h2 : N = 2
    · subst h2
      have hhb : hbTreeRate 2 = hbB2UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]; linarith [hb_b2_eta_bounds.2, gsw_lb_2]
    by_cases h3 : N = 3
    · subst h3
      have hhb : hbTreeRate 3 = sJoinRate 1 hbB2UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]
      have hlt : sJoinRate 1 hbB2UnivSCert.eta.evalR < (171 / 1000 : ℝ) :=
        lt_trans (sJoinRate_strictMono_right zero_lt_one hb_b2_eta_bounds.1 hb_b2_eta_bounds.2)
          (sJoinRate_lt_of_quad zero_lt_one (by norm_num) (by norm_num) (by norm_num))
      exact lt_trans hlt gsw_lb_3
    by_cases h4 : N = 4
    · subst h4
      have hhb : hbTreeRate 4 = hbB4UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]; linarith [hb_b4_eta_bounds.2, gsw_lb_4]
    by_cases h8 : N = 8
    · subst h8
      have hhb : hbTreeRate 8 = hbB8UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]; linarith [hb_b8_eta_bounds.2, gsw_lb_8]
    by_cases h12 : N = 12
    · subst h12
      have hhb : hbTreeRate 12 = hbB12UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]; linarith [hb_b12_eta_bounds.2, gsw_lb_12]
    by_cases h16 : N = 16
    · subst h16
      have hhb : hbTreeRate 16 = hbB16UnivSCert.eta.evalR := by unfold hbTreeRate; simp
      rw [hhb]; linarith [hb_b16_eta_bounds.2, gsw_lb_16]
    -- All remaining integers N ≥ 5 split into a ≥ 2, b ≥ 2; strict monotonicity closes induction!
    have h0 : N ≠ 0 := by omega
    have ha_ge2 : 2 ≤ (N - 1) / 2 := by omega
    have hb_ge2 : 2 ≤ N - 1 - (N - 1) / 2 := by omega
    have hha := ih ((N - 1) / 2) (by omega) ha_ge2
    have hhb := ih (N - 1 - (N - 1) / 2) (by omega) hb_ge2
    have hrec_hb : hbTreeRate N =
        sJoinRate (hbTreeRate ((N - 1) / 2)) (hbTreeRate (N - 1 - (N - 1) / 2)) := by
      conv_lhs => unfold hbTreeRate
      simp [h0, h2, h3, h4, h8, h12, h16]
    have hrec_gsw : gswBalancedRate N =
        sJoinRate (gswBalancedRate ((N - 1) / 2)) (gswBalancedRate (N - 1 - (N - 1) / 2)) := by
      conv_lhs => unfold gswBalancedRate
      simp [h0]
    rw [hrec_hb, hrec_gsw]
    exact lt_trans
      (sJoinRate_strictMono_left (hbTreeRate_pos _) hha (hbTreeRate_pos _))
      (sJoinRate_strictMono_right (gswBalancedRate_pos _) (hbTreeRate_pos _) hhb)

/-- **Sharp Last-Iterate Objective Bound and Strict Dominance over `OBS-S` for All $N \ge 2$:**
    Combining `univ_s_composable_obj_bound_sharp` (`τ(η) = η / (2 * (2 - η))`) with
    `hb_all_N_strictly_beats_gsw_balanced` proves that for every integer `N ≥ 2`, the certified
    operator `hbTreeOp g N` satisfies the sharp objective guarantee with coefficient strictly
    smaller than the sharp balanced `OBS-S` guarantee `τ(gswBalancedRate N)`. -/
theorem hb_all_N_sharp_obj_beats_gsw_balanced {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (N : ℕ) (hN : 2 ≤ N)
    (x₀ xstar : E) (hg : g xstar = 0) :
    f (hbTreeOp g N x₀) - f xstar ≤ sharpObjCoeff (hbTreeRate N) * ‖x₀ - xstar‖ ^ 2 ∧
    sharpObjCoeff (hbTreeRate N) < sharpObjCoeff (gswBalancedRate N) := by
  have hcomp := hb_all_N_univ_s_composable hconv N
  have hpos := hbTreeRate_pos N
  have hlt := hb_all_N_strictly_beats_gsw_balanced N hN
  have hgsw_le1 : gswBalancedRate N ≤ 1 := by
    have h0 : N ≠ 0 := by omega
    have hrec : gswBalancedRate N =
        sJoinRate (gswBalancedRate ((N - 1) / 2)) (gswBalancedRate (N - 1 - (N - 1) / 2)) := by
      conv_lhs => unfold gswBalancedRate
      simp [h0]
    have ha_le : gswBalancedRate ((N - 1) / 2) ≤ 1 := by
      -- Every gswBalancedRate k ≤ 1 by induction
      suffices ∀ m : ℕ, gswBalancedRate m ≤ 1 from this _
      intro m
      induction m using Nat.strong_induction_on with
      | ind m ih =>
        by_cases hm : m = 0
        · subst hm; unfold gswBalancedRate; simp
        · have hrm : gswBalancedRate m =
              sJoinRate (gswBalancedRate ((m - 1) / 2)) (gswBalancedRate (m - 1 - (m - 1) / 2)) := by
            conv_lhs => unfold gswBalancedRate; simp [hm]
          rw [hrm]
          have h1 := sJoinRate_lt_left (gswBalancedRate_pos ((m - 1) / 2))
            (gswBalancedRate_pos (m - 1 - (m - 1) / 2))
          have h2 := ih ((m - 1) / 2) (by omega)
          linarith
    rw [hrec]
    have h1 := sJoinRate_lt_left (gswBalancedRate_pos ((N - 1) / 2))
      (gswBalancedRate_pos (N - 1 - (N - 1) / 2))
    linarith
  have hhb_le1 : hbTreeRate N ≤ 1 := le_of_lt (lt_of_lt_of_le hlt hgsw_le1)
  exact ⟨univ_s_composable_obj_bound_sharp hconv hcomp hpos hhb_le1 x₀ xstar hg,
    sharpObjCoeff_strictMono hpos hlt hgsw_le1⟩

end HilbertTheorems

end HeavyBallPEP
