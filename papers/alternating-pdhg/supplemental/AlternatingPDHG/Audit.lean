import AlternatingPDHG.Core

/-!
# Axiom Audit for 2-Step Alternating PDHG

Verifies that all 19 core theorems in `AlternatingPDHG.Core` rely exclusively
on the three standard Lean 4 axioms (`propext`, `Classical.choice`, `Quot.sound`),
with zero `sorryAx` and zero `Lean.ofReduceBool` / `native_decide`.
-/

#print axioms AlternatingPDHG.lyapPhi_nonneg
#print axioms AlternatingPDHG.lyapPhi_eq_shifted_sq
#print axioms AlternatingPDHG.lyapPhi_controls_prox_primal
#print axioms AlternatingPDHG.alt_pdhg_mu0_master_identity
#print axioms AlternatingPDHG.alt_pdhg_mu0_two_step_gap_descent
#print axioms AlternatingPDHG.alt_pdhg_mu0_telescoped_ergodic_rate
#print axioms AlternatingPDHG.h0_quadratic_identities
#print axioms AlternatingPDHG.h0_sq_le_two_iff
#print axioms AlternatingPDHG.alt_pdhg_sc_master_identity
#print axioms AlternatingPDHG.alt_pdhg_sc_two_step_contraction
#print axioms AlternatingPDHG.alt_pdhg_sc_iterated_rate
#print axioms AlternatingPDHG.alt_pdhg_sc_large_mu_contraction
#print axioms AlternatingPDHG.alt_pdhg_asymmetric_scaling_identities
#print axioms AlternatingPDHG.alt_pdhg_strictly_beats_cp_bound
#print axioms AlternatingPDHG.alt_pdhg_asymptotic_three_halves_ratio
#print axioms AlternatingPDHG.bilinear_constant_pdhg_stability_ceiling
#print axioms AlternatingPDHG.pythagorean_8_15_17_orthogonal
#print axioms AlternatingPDHG.arrow_hurwicz_2d_cone_invariant
#print axioms AlternatingPDHG.arrow_hurwicz_2d_exponential_divergence
