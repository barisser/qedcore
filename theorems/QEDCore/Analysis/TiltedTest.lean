import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith

namespace QEDCore.TiltedTest
open Finset Real

/-- A common subprobability and two opposite exponential tilts certify a
lower bound on the sum of testing errors. Works with atoms outside the
common support and arbitrary randomized decisions on the entire sample.
The minorant need not be positive, and neither tilt needs to be exact. -/
theorem product_error {ι : Type*} [Fintype ι] (n : ℕ)
    (p q w L : ι → ℝ) (hw : ∀ i, 0 ≤ w i)
    (hp : ∀ i, w i * exp (L i) ≤ p i)
    (hq : ∀ i, w i * exp (-L i) ≤ q i)
    (h : ℝ → ℝ) (minor : ∀ z, h z ≤ exp (-|z|))
    (test : (Fin n → ι) → ℝ) (ht : ∀ x, test x ∈ Set.Icc (0 : ℝ) 1) :
    (∑ x : Fin n → ι, (∏ j, w (x j)) * h (∑ j, L (x j))) ≤
    ∑ x : Fin n → ι, ((∏ j, p (x j)) * test x +
                     (∏ j, q (x j)) * (1 - test x)) := by
  classical
  refine sum_le_sum fun x _ => ?_
  have prod (r t : ι → ℝ) (hr : ∀ i, w i * exp (t i) ≤ r i)
      (le : -(abs (∑ j, L (x j))) ≤ ∑ j, t (x j)) :
      (∏ j, w (x j)) * h (∑ j, L (x j)) ≤ ∏ j, r (x j) := by
    have pos := prod_nonneg (s := univ) (fun j _ => hw (x j))
    refine (mul_le_mul_of_nonneg_left ((minor _).trans (exp_le_exp.mpr le)) pos).trans ?_
    rw [Real.exp_sum, ← prod_mul_distrib]
    exact prod_le_prod₀ (fun j _ => mul_nonneg (hw _) (exp_pos _).le) fun j _ => hr _
  have a := prod p L hp (neg_abs_le _)
  have b := prod q (fun i => -L i) hq (by
    rw [sum_neg_distrib]
    exact neg_le_neg (le_abs_self _))
  linarith only [mul_le_mul_of_nonneg_right a (ht x).1,
    mul_le_mul_of_nonneg_right b (sub_nonneg.mpr (ht x).2)]

/-- A positive factor per observation yields a product test. Bins need
not be identically distributed. For the other hypothesis use reciprocal
factors with the complementary decision. -/
theorem product_bound {ι : Type*} [Fintype ι] (n : ℕ)
    (p g : Fin n → ι → ℝ) (hp : ∀ i j, 0 ≤ p i j) (hg : ∀ i j, 0 ≤ g i j)
    (c : ℝ) (bound : ∀ i, (∑ j, p i j * g i j) ≤ c)
    (err : (Fin n → ι) → ℝ) (decision : ∀ x, err x ≤ ∏ i, g i (x i)) :
    (∑ x : Fin n → ι, (∏ i, p i (x i)) * err x) ≤ c ^ n := by
  classical
  calc
    _ ≤ ∑ x : Fin n → ι, ∏ i, p i (x i) * g i (x i) := by
      refine sum_le_sum fun x _ => ?_
      rw [prod_mul_distrib]
      exact mul_le_mul_of_nonneg_left (decision x) (prod_nonneg fun i _ => hp _ _)
    _ = ∏ i, ∑ j, p i j * g i j :=
      (Fintype.prod_sum (κ := fun _ : Fin n => ι) (fun i j => p i j * g i j)).symm
    _ ≤ ∏ _ : Fin n, c :=
      prod_le_prod₀ (fun i _ => sum_nonneg fun j _ => mul_nonneg (hp i j) (hg i j))
        (fun i _ => bound i)
    _ = _ := by simp

end QEDCore.TiltedTest
