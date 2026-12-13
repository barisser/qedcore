import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.CorrelationRepair
open Matrix
variable {ι : Type*} [Fintype ι]

/-- For entrywise bounds in coordinates where every off-diagonal upper
bound is nonpositive, the upper matrix decides feasibility. In particular,
one may fix all diagonal entries and allow different error budgets on
each pair. A simultaneous sign change of rows and columns can be made
before setting the bounds. -/
theorem upper_iff (L U : Matrix ι ι ℝ) (sym : U.IsHermitian)
    (ord : ∀ i j, L i j ≤ U i j) (neg : ∀ i j, i ≠ j → U i j ≤ 0) :
    (∃ M : Matrix ι ι ℝ, M.PosSemidef ∧ ∀ i j, L i j ≤ M i j ∧ M i j ≤ U i j) ↔
    U.PosSemidef := by
  refine ⟨?_, fun h => ⟨U, h, fun i j => ⟨ord i j, le_rfl⟩⟩⟩
  rintro ⟨M, psd, bound⟩
  apply Matrix.PosSemidef.of_dotProduct_mulVec_nonneg sym
  intro x
  have h := psd.dotProduct_mulVec_nonneg (fun i => |x i|)
  simp only [dotProduct, mulVec, Pi.star_apply, star_trivial, Finset.mul_sum] at h ⊢
  refine h.trans (Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_)
  calc
    |x i| * (M i j * |x j|) ≤ |x i| * (U i j * |x j|) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (bound i j).2
        (abs_nonneg _)) (abs_nonneg _)
    _ = |x i * x j| * U i j := by rw [abs_mul, mul_comm (U i j), mul_assoc]
    _ ≤ (x i * x j) * U i j := by
      by_cases eq : i = j
      · subst j
        rw [abs_of_nonneg (mul_self_nonneg _)]
      exact mul_le_mul_of_nonpos_right (le_abs_self _) (neg i j eq)
    _ = x i * (U i j * x j) := by rw [mul_assoc, mul_comm (x j)]

end QEDCore.CorrelationRepair
