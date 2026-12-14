import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.NetworkPolarization
open Filter Topology

/-- After loss of excitation probability q, the averaged spin has
longitudinal polarization m + q(1-m) and squared transverse components
scaled by 1-q. If normalized purity growth has vanishing lower slack,
the limiting spin lies inside the stationary ellipsoid. -/
theorem ellipsoid (m x y q err : ℕ → ℝ) (a b c : ℝ)
    (hm : Tendsto m atTop (𝓝 a)) (hx : Tendsto x atTop (𝓝 b))
    (hy : Tendsto y atTop (𝓝 c)) (he : Tendsto err atTop (𝓝 0))
    (hlim : Tendsto q atTop (𝓝 0)) (hq : ∀ n, 0 < q n)
    (growth : ∀ n, (m n + q n * (1 - m n))^2 +
      (1 - q n) * (x n ^ 2 + y n ^ 2) ≥
      m n ^ 2 + (x n ^ 2 + y n ^ 2) - q n * err n) :
    b^2 + c^2 ≤ 2 * a * (1-a) := by
  have h : ∀ n, x n^2 + y n^2 ≤ 2 * m n * (1-m n) + q n * (1-m n)^2 + err n := by
    intro n
    apply le_of_mul_le_mul_left _ (hq n)
    linarith only [growth n]
  have ht := (hm.const_mul 2).mul (tendsto_const_nhds (x := (1:ℝ)) |>.sub hm)
  have hv := (ht.add (hlim.mul ((tendsto_const_nhds (x := (1:ℝ)) |>.sub hm).pow 2))).add he
  simpa using le_of_tendsto_of_tendsto ((hx.pow 2).add (hy.pow 2)) hv (Eventually.of_forall h)

/-- The longitudinal balance divided by total decay rate gives a sharp
lower bound even at zero drive or full polarization. -/
theorem bound (m x y R : ℝ)
    (h : x^2 + y^2 ≤ 2*m*(1-m)) (balance : (1-m)^2 ≤ R^2*x^2) :
    1 ≤ (1+2*R^2)*m := by
  have hz : 0 ≤ 1-m := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg (m-1)]
  rcases hz.eq_or_lt with he|hp
  · have : m=1 := by linarith
    rw [this]
    nlinarith [sq_nonneg R]
  apply le_of_mul_le_mul_left _ hp
  have h1 := mul_le_mul_of_nonneg_left h (sq_nonneg R)
  nlinarith [sq_nonneg (R*y)]

end QEDCore.NetworkPolarization
