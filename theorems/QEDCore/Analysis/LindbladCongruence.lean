import Mathlib.Analysis.Matrix.PosDef
import Mathlib.LinearAlgebra.Matrix.Gershgorin
import Mathlib.LinearAlgebra.Eigenspace.Matrix

open Matrix

namespace QEDCore.LindbladCongruence
variable {n : Type} [Fintype n] [DecidableEq n]

/-- The rounding procedure for R is arbitrary. Strict diagonal dominance
of the congruence with positive diagonal also proves R nonsingular. -/
theorem certificate (A R : Matrix n n ℝ)
    (ha : A.IsHermitian)
    (hd : ∀ i, ∑ j ∈ Finset.univ.erase i, ‖(star R * A * R) i j‖ <
      (star R * A * R) i i) : A.PosDef := by
  have hh : (star R * A * R).IsHermitian :=
    isHermitian_conjTranspose_mul_mul _ ha
  have hp : (star R * A * R).PosDef := by
    rw [hh.posDef_iff_eigenvalues_pos]
    intro i
    have he := hh.eigenvalues_mem_spectrum_real i
    have ht : Module.End.HasEigenvalue (Matrix.toLin' (star R * A * R)) (hh.eigenvalues i) := by
      rw [Module.End.hasEigenvalue_iff_mem_spectrum]
      rwa [Matrix.spectrum_toLin']
    obtain ⟨j,hj⟩ := eigenvalue_mem_ball ht
    rw [Metric.mem_closedBall, Real.dist_eq] at hj
    linarith [(abs_le.mp hj).1, hd j]
  have hr : IsUnit R := by
    rw [← Matrix.mulVec_injective_iff_isUnit]
    intro x y hx
    apply hp.mulVec_injective
    simp only [← Matrix.mulVec_mulVec, hx]
  exact (Matrix.IsUnit.posDef_star_left_conjugate_iff hr).mp hp

end QEDCore.LindbladCongruence
