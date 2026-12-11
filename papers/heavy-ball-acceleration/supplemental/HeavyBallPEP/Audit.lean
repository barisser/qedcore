import HeavyBallPEP

/-!
# Standalone Axiom Audit (`HeavyBallPEP.Audit`)

Run via:
  `lake build HeavyBallPEP && lake env lean HeavyBallPEP/Audit.lean`

Confirms that every core theorem in `HeavyBallPEP` depends exclusively on standard
Lean/Mathlib axioms `[propext, Classical.choice, Quot.sound]` (zero `sorryAx`,
zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`).
-/

#print axioms HeavyBallPEP.RecursiveGluing.id_univ_s_composable
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_obj_bound
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_sjoin_identity
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_sjoin
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_iterated
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_fjoin_identity
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_fjoin
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_fjoin_opt
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_sjoin_asym_identity
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_sjoin_asym
#print axioms HeavyBallPEP.RecursiveGluing.sharpObjCoeff_strictMono
#print axioms HeavyBallPEP.RecursiveGluing.univ_s_composable_obj_bound_sharp
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_base
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_obj_bound
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_fjoin_identity
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_fjoin
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_from_univ_s
#print axioms HeavyBallPEP.RecursiveGluing.objWitness_of_univSComposable
#print axioms HeavyBallPEP.RecursiveGluing.hb_b2_compact_worked_certified
#print axioms HeavyBallPEP.checkHBUnivSCert_sound
#print axioms HeavyBallPEP.checkHBFullPepCert_sound
#print axioms HeavyBallPEP.hb_n2_fullpep_certified
#print axioms HeavyBallPEP.hb_b2_univ_s_certified
#print axioms HeavyBallPEP.hb_b4_univ_s_certified
#print axioms HeavyBallPEP.hb_b8_univ_s_certified
#print axioms HeavyBallPEP.hb_b12_univ_s_certified
#print axioms HeavyBallPEP.hb_b16_univ_s_certified
#print axioms HeavyBallPEP.hb_b16_iterated_s_composable_all_k
#print axioms HeavyBallPEP.hb_b16_fjoin_last_iterate_all_k
#print axioms HeavyBallPEP.regression_m0_fjoin_recovers_optimal_1step_gd
#print axioms HeavyBallPEP.hb_all_N_univ_s_composable
#print axioms HeavyBallPEP.hb_all_N_last_iterate
#print axioms HeavyBallPEP.hb_all_N_odd_fjoin_last_iterate
#print axioms HeavyBallPEP.hb_all_N_strictly_beats_gsw_balanced
#print axioms HeavyBallPEP.hb_all_N_sharp_obj_beats_gsw_balanced
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_univ_sjoin_asym
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_univ_iterated
#print axioms HeavyBallPEP.StronglyConvexGluing.gd1_sc_univ_composable
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_univ_closing
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_univ_c2_closing
#print axioms HeavyBallPEP.StronglyConvexGluing.hb_n2_item_matching
#print axioms HeavyBallPEP.StronglyConvexGluing.scScaledFunctional_eq_mul
#print axioms HeavyBallPEP.StronglyConvexGluing.scScaledFunctional_id_at_q
#print axioms HeavyBallPEP.StronglyConvexGluing.id_sc_scaled_composable
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_scaled_sjoin_identity
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_scaled_sjoin
#print axioms HeavyBallPEP.StronglyConvexGluing.sc_n2_item_beats_gd2
#print axioms HeavyBallPEP.StronglyConvexHB.exists_b2_root_gt_sil2
#print axioms HeavyBallPEP.StronglyConvexHB.b2_params_and_duals_pos
#print axioms HeavyBallPEP.StronglyConvexHB.hb_b2_sc_univ_composable
#print axioms HeavyBallPEP.StronglyConvexHB.hb_b2_all_kappa_all_k_dominates_silver
#print axioms HeavyBallPEP.StronglyConvexHB.b2_descartes_coeffs
#print axioms HeavyBallPEP.StronglyConvexHB.existsUnique_b2_root_gt_psi
