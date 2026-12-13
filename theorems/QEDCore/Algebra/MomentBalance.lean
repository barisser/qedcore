import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Tactic.Ring

/-! Exact integration on a finite design from a Gram solve. The weights
minimize squared norm among all weights integrating the feature span.
No invertibility assumption is needed given a solution. -/
namespace QEDCore.Algebra.MomentBalance
noncomputable section
variable {I J : Type*} [Fintype I] [Fintype J]

def predict (X : I → J → ℝ) (a : J → ℝ) (i : I) :=
  ∑ j, X i j * a j

def represents (X : I → J → ℝ) (b : J → ℝ) (w : I → ℝ) : Prop :=
  ∀ j, ∑ i, w i * X i j = b j

/-- Any exact rule integrates a density in the feature span.
Taking this sum over the possible locations of the distinguished
observation avoids an independence assumption on the fitted weights. -/
@[trunk_theorem] theorem integrate (X : I → J → ℝ) (b c : J → ℝ) (w : I → ℝ)
    (hw : represents X b w) :
    ∑ i, w i * predict X c i = ∑ j, b j * c j := by
  unfold predict
  simp_rw [Finset.mul_sum]
  rw [Finset.sum_comm]
  unfold represents at hw
  simp_rw [← mul_assoc, ← Finset.sum_mul, hw]

/-- If XᵀX a = b, the excess squared norm of another exact
rule w is precisely the squared distance to X a. -/
@[trunk_theorem] theorem minimum (X : I → J → ℝ) (a b : J → ℝ) (w : I → ℝ)
    (ha : represents X b (predict X a)) (hw : represents X b w) :
    ∑ i, w i ^ 2 = (∑ j, b j * a j) + ∑ i, (w i - predict X a i)^2 := by
  have eq (i : I) : (w i - predict X a i)^2 =
      w i ^ 2 - 2 * (w i * predict X a i) + predict X a i * predict X a i := by ring
  simp_rw [eq, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
    integrate X b a w hw, integrate X b a (predict X a) ha]
  ring

end
end QEDCore.Algebra.MomentBalance
