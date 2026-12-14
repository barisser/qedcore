import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

namespace QEDCore.IsotopeResponse

/-- A full-column-rank observation map built from fewer nuisance coordinates
than inputs and one separable term determines a contrast for the electronic
response. The contrast kills every nuisance coordinate, even if the isotope
dependence of the separable term was not specified in advance. -/
theorem recover_response {K V U W : Type*} [Field K]
    [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    [AddCommGroup U] [Module K U] [FiniteDimensional K U]
    [AddCommGroup W] [Module K W]
    (T : V →ₗ[K] W) (N : V →ₗ[K] U) (A : U →ₗ[K] W)
    (p : V →ₗ[K] K) (X : W)
    (small : Module.finrank K U < Module.finrank K V)
    (full : Function.Injective T)
    (model : ∀ v, T v = A (N v) + p v • X) :
    ∃! w, T w = X ∧ N w = 0 ∧ p w = 1 := by
  obtain ⟨v, hv, hn⟩ := Submodule.exists_mem_ne_zero_of_ne_bot
    (LinearMap.ker_ne_bot_of_finrank_lt (f := N) small)
  have nv : N v = 0 := LinearMap.mem_ker.mp hv
  have tv : T v = p v • X := by simp [model, nv]
  have hp : p v ≠ 0 := by
    intro h
    apply hn
    apply full
    simp [tv, h]
  refine ⟨(p v)⁻¹ • v, ?_, ?_⟩
  · simp [map_smul, nv, tv, smul_smul, hp]
  · intro u hu
    apply full
    simp [hu.1, map_smul, tv, smul_smul, hp]

end QEDCore.IsotopeResponse
