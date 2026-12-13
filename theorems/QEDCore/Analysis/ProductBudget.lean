import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A diagonal majorant for a bounded covariance, with weights adapted to a
product constraint. A decreasing denominator needs a curvature check. -/
namespace QEDCore.ProductBudget
open Finset

noncomputable def price (down : Bool) (y : ℝ) : ℝ :=
  if down then y / (1 - y) else y / (1 + y)

noncomputable def factor (down : Bool) (y r : ℝ) : ℝ :=
  if down then (1 - y) / (1 - y*r) else (1 + y*r) / (1 + y)

/-- A shift y*r compared with the candidate y, all in fractional units. -/
private theorem scalar (down : Bool) (y r : ℝ) (hy : 0 < y) (hr : 0 ≤ r)
    (cap : down = true → y * (r + 2) ≤ 1) :
    2 * Real.log (factor down y r) ≤ price down y * (r^2 - 1) := by
  cases down
  · simp only [factor, price, Bool.false_eq_true, ite_false]
    have a : 0 < 1 + y := by linarith
    have b : 0 < 1 + y*r := by linarith [mul_nonneg hy.le hr]
    refine (mul_le_mul_of_nonneg_left (Real.log_le_sub_one_of_pos (div_pos b a))
      (by norm_num : (0:ℝ) ≤ 2)).trans ?_
    field_simp
    nlinarith [mul_nonneg hy.le (sq_nonneg (r - 1))]
  · simp only [factor, price, ite_true]
    have h := cap rfl
    have a : 0 < 1 - y := by nlinarith
    have b : 0 < 1 - y*r := by nlinarith
    refine (mul_le_mul_of_nonneg_left (Real.log_le_sub_one_of_pos (div_pos a b))
      (by norm_num : (0:ℝ) ≤ 2)).trans ?_
    field_simp
    have k := mul_nonneg (sq_nonneg (r - 1)) (sub_nonneg.mpr h)
    nlinarith [mul_nonneg hy.le k]

variable {ι : Type*} [Fintype ι]

private theorem majorant (A : ι → ι → ℝ) (r w : ι → ℝ)
    (symm : ∀ i j, A i j = A j i) (pos : ∀ i j, 0 ≤ A i j)
    (rows : ∀ i, ∑ j, A i j ≤ w i) :
    ∑ i, ∑ j, A i j * (r i * r j) ≤ ∑ i, w i * r i ^ 2 := by
  have h : 2 * (∑ i, ∑ j, A i j * (r i * r j)) ≤
      (∑ i, ∑ j, A i j * r i ^ 2) + (∑ i, ∑ j, A j i * r j ^ 2) := by
    rw [mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    rw [mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun j _ => ?_
    rw [symm j i]
    nlinarith [mul_nonneg (pos i j) (sq_nonneg (r i - r j))]
  have b : (∑ i, ∑ j, A i j * r i ^ 2) ≤ ∑ i, w i * r i ^ 2 := by
    refine sum_le_sum fun i _ => ?_
    rw [← sum_mul]
    exact mul_le_mul_of_nonneg_right (rows i) (sq_nonneg _)
  have e : (∑ i, ∑ j, A j i * r j ^ 2) = ∑ i, ∑ j, A i j * r i ^ 2 := sum_comm
  linarith

/-- For favorable fractional shifts xᵢ = yᵢ rᵢ, take gᵢ = wᵢ/yᵢ,
Aᵢⱼ = λ gᵢ Mᵢⱼ gⱼ and budget = R² / λ. M bounds covariance entries
and R is the joint radius. The support inequality for nonnegative
contrasts allows clipping unfavorable shifts to zero. No matrix inversion
or independence assumption is used. -/
theorem bound (A : ι → ι → ℝ) (r y n : ι → ℝ)
    (down : ι → Bool) (budget : ℝ)
    (hy : ∀ i, 0 < y i) (hr : ∀ i, 0 ≤ r i) (hn : ∀ i, 0 ≤ n i)
    (cap : ∀ i, down i = true → y i * (r i + 2) ≤ 1)
    (symm : ∀ i j, A i j = A j i) (pos : ∀ i j, 0 ≤ A i j)
    (hb : 0 ≤ budget)
    (rows : ∀ i, ∑ j, A i j ≤ n i * price (down i) (y i))
    (size : budget ≤ ∑ i, n i * price (down i) (y i))
    (support : ∀ v : ι → ℝ, (∀ i, 0 ≤ v i) →
      (∑ i, n i * price (down i) (y i) * (r i * v i)) ^ 2 ≤
      budget * ∑ i, ∑ j, A i j * (v i * v j)) :
    ∑ i, n i * Real.log (factor (down i) (y i) (r i)) ≤ 0 := by
  let w := fun i => n i * price (down i) (y i)
  have direction := support r hr
  simp only [← sq] at direction
  have h := direction.trans (mul_le_mul_of_nonneg_left
    (majorant A r w symm pos rows) hb)
  have energy : (∑ i, w i * r i ^ 2) ≤ budget := by
    change (∑ i, w i * r i ^ 2) ^ 2 ≤ budget * (∑ i, w i * r i ^ 2) at h
    by_contra! bad
    nlinarith [mul_pos (hb.trans_lt bad) (sub_pos.mpr bad)]
  have step : 2 * (∑ i, n i * Real.log (factor (down i) (y i) (r i))) ≤
      (∑ i, w i * r i ^ 2) - ∑ i, w i := by
    rw [mul_sum, ← sum_sub_distrib]
    refine sum_le_sum fun i _ => ?_
    have k := mul_le_mul_of_nonneg_left
      (scalar (down i) (y i) (r i) (hy i) (hr i) (cap i)) (hn i)
    dsimp [w]
    linarith
  have l : (∑ i, w i * r i ^ 2) ≤ ∑ i, w i := energy.trans size
  linarith

end QEDCore.ProductBudget
