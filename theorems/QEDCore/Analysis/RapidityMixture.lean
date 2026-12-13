import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

namespace QEDCore.RapidityMixture
open Finset

/-- Eliminate an unbounded local ratio x from a fifth-power certificate. -/
theorem quintic {a b c x : ℝ}
    (ha : 0 ≤ a) (hc : 0 ≤ c) (hx : 0 ≤ x)
    (cert : 256 * b^5 ≤ 3125 * a * c^4) : b*x ≤ a*x^5+c := by
  have aux (u : ℝ) (hu : 0 ≤ u) : 3125*u*c^4 ≤ 256*(u+c)^5 := by
    rw [← sub_nonneg, show 256*(u+c)^5 - 3125*u*c^4 =
      (4*u-c)^2*(16*u^3+88*u^2*c+203*u*c^2+256*c^3) by ring]
    positivity
  have h : 256 * (b*x)^5 ≤ 256 * (a*x^5+c)^5 := by
    rw [mul_pow, ← mul_assoc]
    refine (mul_le_mul_of_nonneg_right cert (pow_nonneg hx 5)).trans ?_
    convert aux (a*x^5) (by positivity) using 1 <;> ring
  by_contra! bad
  exact h.not_gt (mul_lt_mul_of_pos_left (pow_lt_pow_left₀ bad (by positivity)
    (by decide : (5:ℕ) ≠ 0)) (by norm_num))

variable {ι : Type*} [Fintype ι]

noncomputable def score (a b k x f g z : ℝ) : ℝ :=
  x^5 - a + b*z*(k-x) + (1+x^5)*f + z*(1+x)*g

/-- A separating certificate for all mixtures. x is K+/K−, u is the
antiproton share and z is the ratio of K− share to antiproton share.
f and g are tests of the two species' charge-pooled distributions.
Only endpoint tests on z are required because the score is affine. -/
theorem exclude (u z x f g : ι → ℝ)
    {a b k l h m n : ℝ} (hb : 0 ≤ b) (lh : l < h)
    (hu : ∀ i, 0 ≤ u i) (hz : ∀ i, l ≤ z i ∧ z i ≤ h)
    (mass : ∑ i, u i = 1) (mean : ∑ i, u i*z i = 1)
    (px : ∑ i, u i*x i^5 ≤ a) (kx : k ≤ ∑ i, u i*z i*x i)
    (pf : ∑ i, u i*(1+x i^5)*f i ≤ 0)
    (kg : ∑ i, u i*z i*(1+x i)*g i ≤ 0)
    (left : ∀ i, m ≤ score a b k (x i) (f i) (g i) l)
    (right : ∀ i, n ≤ score a b k (x i) (f i) (g i) h)
    (sep : 0 < (h-1)*m + (1-l)*n) : False := by
  let s := fun i => score a b k (x i) (f i) (g i) (z i)
  have top : (∑ i, u i * s i) ≤ 0 := by
    have eq : (∑ i, u i * s i) = (∑ i, u i*x i^5) - (∑ i, u i)*a +
        b*((∑ i, u i*z i)*k - ∑ i, u i*z i*x i) +
        (∑ i, u i*(1+x i^5)*f i) + (∑ i, u i*z i*(1+x i)*g i) := by
      simp only [sum_mul, mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
      refine sum_congr rfl fun i _ => ?_
      dsimp [s, score]
      ring
    rw [eq, mass, mean]
    linarith [mul_nonpos_of_nonneg_of_nonpos hb (sub_nonpos.mpr kx)]
  have low : (h*(∑ i, u i) - ∑ i, u i*z i)*m +
      ((∑ i, u i*z i) - l*(∑ i, u i))*n ≤ (h-l)*(∑ i, u i*s i) := by
    simp only [sum_mul, mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
    refine sum_le_sum fun i _ => ?_
    have l₁ := mul_le_mul_of_nonneg_left (left i)
      (mul_nonneg (hu i) (sub_nonneg.mpr (hz i).2))
    have l₂ := mul_le_mul_of_nonneg_left (right i)
      (mul_nonneg (hu i) (sub_nonneg.mpr (hz i).1))
    dsimp [s, score] at l₁ l₂ ⊢
    linarith
  rw [mass, mean, mul_one, mul_one] at low
  exact sep.not_ge (low.trans (mul_nonpos_of_nonneg_of_nonpos (sub_pos.mpr lh).le top))

/-- Reallocating each pooled yield in a fixed ratio preserves the two
overall yields and every pooled bin. Thus any additional statistic based
on the pooled spectrum alone is invariant under this reallocation. -/
theorem reallocate (p q : ι → ℝ) (r : ℝ)
    (hr : 0 < r) (total : ∑ i, q i = (∑ i, p i)*r) :
    ∃ a b : ι → ℝ, (∑ i, a i) = ∑ i, p i ∧ (∑ i, b i) = ∑ i, q i ∧
      ∀ i, a i + b i = p i + q i ∧ b i = a i*r ∧ (0 < p i + q i → 0 < a i) := by
  let a := fun i => (p i + q i)/(1+r)
  have ha : (∑ i, a i) = ∑ i, p i := by
    dsimp [a]
    simp only [div_eq_mul_inv, ← sum_mul, sum_add_distrib, total]
    field_simp
  refine ⟨a, fun i => a i*r, ha, by rw [← sum_mul, ha, total], fun i => ?_⟩
  refine ⟨?_, rfl, fun h => div_pos h (by positivity)⟩
  dsimp [a]
  field_simp

end QEDCore.RapidityMixture
