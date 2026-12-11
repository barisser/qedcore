import HeavyBallLowerBound

/-!
# Executable Axiom Audit for `HeavyBallLowerBound`

Run `lake env lean HeavyBallLowerBound/Audit.lean` after `lake build HeavyBallLowerBound`
to verify that all 20 core theorems depend exclusively on standard Lean/Mathlib axioms
`[propext, Classical.choice, Quot.sound]` (zero `sorryAx`, zero `Lean.ofReduceBool`,
zero `Lean.trustCompiler`).
-/

#print axioms HeavyBallLowerBound.symplectic_modified_energy_identity
#print axioms HeavyBallLowerBound.trapezoidal_residual_le_eighth
#print axioms HeavyBallLowerBound.symplectic_energy_step_bound
#print axioms HeavyBallLowerBound.bare_max_growth_rate_optimal
#print axioms HeavyBallLowerBound.cradle_zero_recoil_and_gain
#print axioms HeavyBallLowerBound.cradle_link_one_smooth_bound
#print axioms HeavyBallLowerBound.cradle_chain_one_smooth
#print axioms HeavyBallLowerBound.cradle_telescoping_rho
#print axioms HeavyBallLowerBound.discrete_picone_identity
#print axioms HeavyBallLowerBound.discrete_picone_nonneg
#print axioms HeavyBallLowerBound.discrete_picone_interior_sum
#print axioms HeavyBallLowerBound.sturm_wronskian_invariant
#print axioms HeavyBallLowerBound.sturm_wronskian_const
#print axioms HeavyBallLowerBound.sturm_greens_symmetry
#print axioms HeavyBallLowerBound.strictMonoOn_mul_coth
#print axioms HeavyBallLowerBound.capacity_nu_general_c
#print axioms HeavyBallLowerBound.capacity_c2_and_c54_corollaries
#print axioms HeavyBallLowerBound.hb_turning_slope_step
#print axioms HeavyBallLowerBound.hb_turning_sigma_monotone
#print axioms HeavyBallLowerBound.hb_discrete_bernoulli_telescoping
