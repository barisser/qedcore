import QEDCore.DynamicalSystems.LorenzGradientLike
import QEDCore.DynamicalSystems.LorenzIntervalCert
import QEDCore.DynamicalSystems.LorenzCert01
import QEDCore.DynamicalSystems.LorenzCert02
import QEDCore.DynamicalSystems.LorenzCert03
import QEDCore.DynamicalSystems.LorenzCert04

/-!
# Headline Pure-Kernel Theorems: Global Stability of Lorenz-63 for EVERY `ρ ∈ [0, 13]`

Combines:
1. Classical global Lyapunov stability on `ρ ∈ [0, 1)` (`lorenz_global_stability_lt_one`), and
2. Four contiguous, pure-kernel verified (`rfl`, zero `sorry`, zero `native_decide`)
   Chebyshev Matrix-Gram SOS interval certificates covering:
   - `[1, 6]` (`cert01`, `deg_V = 8`),
   - `[6, 10]` (`cert02`, `deg_V = 8`),
   - `[10, 12]` (`cert03`, `deg_V = 10`),
   - `[12, 13]` (`cert04`, `deg_V = 10`),

to prove inside Lean 4's pure kernel that for **every real parameter `ρ ∈ [0, 13]`**, the
classical Lorenz-63 system (`σ = 10, β = 8/3`) is globally gradient-like (every global
trajectory converges to an equilibrium in `{O, C_+(ρ), C_-(ρ)}`) and admits no nonconstant
periodic orbits.
-/

namespace QEDCore.DynamicalSystems.LorenzMainTheorems

open QEDCore.DynamicalSystems.LorenzGradientLike
open QEDCore.DynamicalSystems.LorenzIntervalCert
open QEDCore.DynamicalSystems.LorenzCerts
open Filter Topology

/-- **Headline Theorem (Global Gradient-Like Stability of Lorenz-63 on `[0, 13]`):**
    For every real `ρ ∈ [0, 13]` and every global solution `(x, y, z)` of the classical
    Lorenz-63 equations (`σ = 10, β = 8/3`), `(x(t), y(t), z(t))` converges as `t → ∞`
    to one of the equilibria `{O, C_+(ρ), C_-(ρ)}`. -/
theorem lorenz_globally_stable_0_to_13 {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ13 : ρ ≤ 13)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z) :
    ∃ a b c : ℝ, IsLorenzEquilibrium ρ a b c ∧
      Tendsto x atTop (nhds a) ∧ Tendsto y atTop (nhds b) ∧ Tendsto z atTop (nhds c) := by
  by_cases h1 : ρ < 1
  · obtain ⟨hx, hy, hz⟩ := lorenz_global_stability_lt_one hρ0 h1 hsol
    exact ⟨0, 0, 0, ⟨by norm_num, by norm_num, by norm_num⟩, hx, hy, hz⟩
  · have hρ1 : 1 ≤ ρ := le_of_not_gt h1
    by_cases h6 : ρ ≤ 6
    · have hm : cert01.rMid = 7 := rfl
      have hh : cert01.rHalf = 5 := rfl
      have hd : cert01.rDen = 2 := rfl
      exact lorenz_interval_cert_sound cert01 cert01_valid hρ1
        (by rw [hm, hh, hd]; norm_num; linarith) (by rw [hm, hh, hd]; norm_num; linarith) hsol
    · by_cases h10 : ρ ≤ 10
      · have hm : cert02.rMid = 8 := rfl
        have hh : cert02.rHalf = 2 := rfl
        have hd : cert02.rDen = 1 := rfl
        exact lorenz_interval_cert_sound cert02 cert02_valid hρ1
          (by rw [hm, hh, hd]; norm_num; linarith) (by rw [hm, hh, hd]; norm_num; linarith) hsol
      · by_cases h12 : ρ ≤ 12
        · have hm : cert03.rMid = 11 := rfl
          have hh : cert03.rHalf = 1 := rfl
          have hd : cert03.rDen = 1 := rfl
          exact lorenz_interval_cert_sound cert03 cert03_valid hρ1
            (by rw [hm, hh, hd]; norm_num; linarith) (by rw [hm, hh, hd]; norm_num; linarith) hsol
        · have hm : cert04.rMid = 25 := rfl
          have hh : cert04.rHalf = 1 := rfl
          have hd : cert04.rDen = 2 := rfl
          exact lorenz_interval_cert_sound cert04 cert04_valid hρ1
            (by rw [hm, hh, hd]; norm_num; linarith) (by rw [hm, hh, hd]; norm_num; linarith) hsol

/-- **Corollary (Nonexistence of Periodic Orbits for Lorenz-63 on `[0, 13]`):**
    For every real `ρ ∈ [0, 13]`, every periodic global solution of the classical Lorenz-63
    system (`σ = 10, β = 8/3`) with period `T > 0` is constant (an equilibrium). -/
theorem lorenz_no_periodic_orbits_0_to_13 {ρ T : ℝ} (hρ0 : 0 ≤ ρ) (hρ13 : ρ ≤ 13) (hT : 0 < T)
    {x y z : ℝ → ℝ} (hsol : LorenzSol ρ x y z)
    (hper : ∀ t, x (t + T) = x t ∧ y (t + T) = y t ∧ z (t + T) = z t) :
    ∀ t, x t = x 0 ∧ y t = y 0 ∧ z t = z 0 := by
  obtain ⟨a, b, c, _, hx, hy, hz⟩ := lorenz_globally_stable_0_to_13 hρ0 hρ13 hsol
  exact lorenz_no_periodic_orbits hT hper ⟨a, b, c, hx, hy, hz⟩

end QEDCore.DynamicalSystems.LorenzMainTheorems
