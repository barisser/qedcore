import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic

namespace QEDCore.RatioPowers

private theorem exponent {t : ℝ} (lo : 0 ≤ t) (hi : t ≤ 1)
    {m n i j : ℕ} (h : (t ^ m) ^ i < (t ^ n) ^ j) : n * j < m * i := by
  rw [← pow_mul, ← pow_mul] at h
  exact lt_of_not_ge fun hn => h.not_ge (pow_le_pow_of_le_one lo hi hn)

/-- Two rows constrain shared integer powers. The five strict comparisons
are hypotheses about the allowed values at the two rows. No relation
between the row scales is assumed. Even a cap on p alone suffices. -/
theorem forced {p l x k : ℕ} {u v : ℝ}
    (hu : 0 ≤ u) (hu' : u ≤ 1) (hv : 0 ≤ v) (hv' : v ≤ 1)
    (pl : (v ^ p) ^ 9 < (v ^ l) ^ 10)
    (lp : (u ^ l) ^ 11 < (u ^ p) ^ 9)
    (lx : (u ^ l) ^ 8 < (u ^ x) ^ 11)
    (xk : (u ^ x) ^ 2 < (u ^ k) ^ 5)
    (kp : (u ^ k) ^ 6 < (u ^ p) ^ 1)
    (cap : p ≤ 14) :
    p = 14 ∧ l = 12 ∧ x = 8 ∧ k = 3 := by
  have h₁ := exponent hv hv' pl
  have h₂ := exponent hu hu' lp
  have h₃ := exponent hu hu' lx
  have h₄ := exponent hu hu' xk
  have h₅ := exponent hu hu' kp
  have ks : k = 1 ∨ k = 2 ∨ k = 3 := by omega
  rcases ks with rfl | rfl | rfl
  · omega
  · have : l = 9 := by omega
    subst l
    omega
  · omega

end QEDCore.RatioPowers
