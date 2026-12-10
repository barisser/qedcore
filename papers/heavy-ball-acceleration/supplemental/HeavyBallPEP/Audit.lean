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
