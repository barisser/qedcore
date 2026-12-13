import Mathlib.LinearAlgebra.Basis.Defs

/-! Local reconstruction of a bilinear form from proportional restrictions.
For three independent plane normals use the basis dual to those normals.
No orthogonality or symmetry is assumed. -/
namespace QEDCore.Algebra.PlaneRigidity

variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V]

/-- The scalar on each plane is forced by any common non-null line.
Three coordinate planes cover all pairs of basis vectors. -/
@[trunk_theorem] theorem proportional (b : Module.Basis (Fin 3) K V)
    (H G : V →ₗ[K] V →ₗ[K] K) (a : Fin 3 → K)
    (nonzero : ∀ i, G (b i) (b i) ≠ 0)
    (plane : ∀ i x y, b.repr x i = 0 → b.repr y i = 0 → H x y = a i * G x y) :
    (∀ i, a i = a 0) ∧ H = a 0 • G := by
  have spare : ∀ i j : Fin 3, ∃ k, k ≠ i ∧ k ≠ j := by decide
  have entry (i j k : Fin 3) (hi : i ≠ k) (hj : j ≠ k) :
      H (b i) (b j) = a k * G (b i) (b j) := by
    apply plane
    · simp [hi]
    · simp [hj]
  have same (i : Fin 3) : a i = a 0 := by
    obtain ⟨k, hk, h0⟩ := spare i 0
    exact mul_right_cancel₀ (nonzero k) ((entry k k i hk hk).symm.trans (entry k k 0 h0 h0))
  refine ⟨same, b.ext fun i => b.ext fun j => ?_⟩
  obtain ⟨k, hi, hj⟩ := spare i j
  simpa [same k] using entry i j k (Ne.symm hi) (Ne.symm hj)

end QEDCore.Algebra.PlaneRigidity
