import NonIIDBerryEsseen

/-!
# Standalone Axiom Audit (`NonIIDBerryEsseen.Audit`)

Run via:
  `lake build NonIIDBerryEsseen && lake env lean NonIIDBerryEsseen/Audit.lean`

Confirms that all 28 public theorems in `NonIIDBerryEsseen` depend exclusively on
standard Lean 4 / Mathlib axioms `[propext, Classical.choice, Quot.sound]`
(zero `sorryAx`, zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`).
-/

#print axioms NonIIDBerryEsseen.cos_sub_arc_decomp
#print axioms NonIIDBerryEsseen.polygon_weights_sum
#print axioms NonIIDBerryEsseen.complex_re_sector_bound
#print axioms NonIIDBerryEsseen.regular_polygon_norm_le
#print axioms NonIIDBerryEsseen.regular_polygon_half_symmetry
#print axioms NonIIDBerryEsseen.cubic_tail_pos
#print axioms NonIIDBerryEsseen.exp_linear_tangent_lower
#print axioms NonIIDBerryEsseen.lemmaM_supporting_hyperplane
#print axioms NonIIDBerryEsseen.lemmaE_supporting_hyperplane
#print axioms NonIIDBerryEsseen.abs_sub_cube_le_add_mul_sq
#print axioms NonIIDBerryEsseen.three_mul_sq_le_cubes
#print axioms NonIIDBerryEsseen.symmetrization_third_moment_le_four
#print axioms NonIIDBerryEsseen.one_sub_cos_eq_two_sin_sq_half
#print axioms NonIIDBerryEsseen.sin_sub_self_abs_le_cube_div_six
#print axioms NonIIDBerryEsseen.cos_sub_quad_nonneg
#print axioms NonIIDBerryEsseen.cexp_taylor_quad_bound
#print axioms NonIIDBerryEsseen.exp_neg_sub_linear_bounds
#print axioms NonIIDBerryEsseen.lyapunov_third_ge_one
#print axioms NonIIDBerryEsseen.lemmaM_small_v_analytic
#print axioms NonIIDBerryEsseen.lemmaM_large_v_analytic
#print axioms NonIIDBerryEsseen.cf_product_telescoping
#print axioms NonIIDBerryEsseen.weighted_avg_le_bound
#print axioms NonIIDBerryEsseen.variance_lyapunov_coupling
#print axioms NonIIDBerryEsseen.cantelli_finite_tail
#print axioms NonIIDBerryEsseen.prawitz_diff_im_identity
#print axioms NonIIDBerryEsseen.prawitz_u_Kim_le_inv_pi
#print axioms NonIIDBerryEsseen.sin_pi_mul_ge_two_mul
#print axioms NonIIDBerryEsseen.norm_sq_le_of_re_im_bounds
