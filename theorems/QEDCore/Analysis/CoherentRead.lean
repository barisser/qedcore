import Mathlib.Tactic.Module
import QEDCore.Analysis.PassiveClock
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Complex.Basic

namespace QEDCore.CoherentRead
open NormedSpace ContinuousLinearMap
variable {E F : Type} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    [NormedAddCommGroup F] [InnerProductSpace ℂ F] [CompleteSpace F]

private theorem intertwine (A : E →L[ℂ] E) (B : F →L[ℂ] F)
    (J : E →L[ℂ] F) (h : ∀ v, B (J v) = J (A v)) (x : E) :
    exp B (J x) = J (exp A x) := by
  have hp (n : ℕ) : (B^n) (J x) = J ((A^n) x) := by
    induction n with
    | zero => simp
    | succ n ih => rw [pow_succ', pow_succ', mul_apply_eq_comp, mul_apply_eq_comp, ih, h]
  have ha := expSeries_summable' (𝕂 := ℂ) A
  have hb := expSeries_summable' (𝕂 := ℂ) B
  let evalA := ContinuousLinearMap.apply ℂ E x
  let evalB := ContinuousLinearMap.apply ℂ F (J x)
  change evalB (exp B) = (J.comp evalA) (exp A)
  rw [exp_eq_tsum ℂ, evalB.map_tsum hb, exp_eq_tsum ℂ, (J.comp evalA).map_tsum ha]
  apply tsum_congr
  intro n
  simp only [evalA, evalB, comp_apply, apply_apply, hp, map_smul]

omit [CompleteSpace E] in
open Complex in
private theorem brackets (R D Z : E →L[ℂ] E)
    (z : D * R - R * D = Z)
    (r : Z * R - R * Z = (-2 : ℂ) • R)
    (d : Z * D - D * Z = (2 : ℂ) • D) :
    let K := (-I) • (R + D)
    let Y := (-I) • (R - D)
    K * Z - Z * K = (2 : ℝ) • Y ∧ K * Y - Y * K = (-2 : ℝ) • Z := by
  dsimp only
  constructor
  · rw [smul_mul_assoc, mul_smul_comm, ← smul_sub]
    rw [show (R+D)*Z - Z*(R+D) = -((Z*R-R*Z)+(Z*D-D*Z)) by
          rw [add_mul, mul_add]; abel, r, d]
    module
  · rw [smul_mul_assoc, mul_smul_comm, smul_mul_assoc, mul_smul_comm,
        smul_smul, smul_smul, neg_mul_neg, I_mul_I, ← smul_sub, ← z]
    rw [add_mul,mul_sub,mul_sub,sub_mul,mul_add,mul_add]
    module


open Complex in
/-- All embedded copies of a clock transfer with the same phase. -/
theorem coherent {ι : Type} (J : ι → E →L[ℂ] F)
    (H : F →L[ℂ] F) (s : ℝ) (R D Z : E →L[ℂ] E)
    (z : D * R - R * D = Z)
    (r : Z * R - R * Z = (-2 : ℂ) • R)
    (d : Z * D - D * Z = (2 : ℂ) • D)
    (hself : IsSelfAdjoint (R + D))
    (embed : ∀ i v, s • H (J i v) = J i ((R+D) v))
    (x y : E) (nx : ‖x‖ = 1) (ny : ‖y‖ = 1)
    (μ : ℂ) (hx : Z x = μ • x)
    (last : ∀ v, Z v = (-μ) • v → ∃ a : ℂ, v = a • y) :
    ∃ a : ℂ, ‖a‖ = 1 ∧ ∀ (S : Finset ι) (c : ι → ℂ),
      exp (((Real.pi/2)*s) • ((-I) • H)) (∑ i ∈ S, c i • J i x) =
        a • ∑ i ∈ S, c i • J i y := by
  let : NormedAlgebra ℚ (E →L[ℂ] E) := .restrictScalars ℚ ℂ _
  let K := (-I) • (R+D)
  let U := exp ((Real.pi/2) • K)
  have br := brackets R D Z z r d
  have h := QEDCore.PassiveClock.mirror K Z ((-I) • (R-D)) br.1 br.2
  change U * Z = -(Z * U) at h
  have e := congrArg (fun A : E →L[ℂ] E => A x) h
  simp only [mul_apply_eq_comp, neg_apply, hx, map_smul] at e
  obtain ⟨a,ha⟩ := last (U x) (by rw [neg_smul,e,neg_neg])
  have skew : K ∈ skewAdjoint (E →L[ℂ] E) :=
    hself.smul_mem_skewAdjoint (by rw [skewAdjoint.mem_iff]; simp)
  have hu : U ∈ unitary (E →L[ℂ] E) := by
    apply exp_mem_unitary_of_mem_skewAdjoint
    rw [skewAdjoint.mem_iff,star_smul,skewAdjoint.mem_iff.mp skew]
    simp
  have un := ContinuousLinearMap.norm_map_of_mem_unitary hu x
  rw [ha,norm_smul,ny,mul_one,nx] at un
  refine ⟨a,un,?_⟩
  intro S c
  simp only [map_sum,map_smul,Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro i _
  have t := intertwine ((Real.pi/2) • K) (((Real.pi/2)*s) • ((-I) • H)) (J i) (by
    intro v
    simp only [K, smul_apply, mul_smul, map_smul_of_tower, map_smul]
    rw [smul_comm s, embed]) x
  change _ = J i (U x) at t
  rw [t,ha,map_smul,smul_comm]

end QEDCore.CoherentRead
