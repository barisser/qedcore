import LorenzGradientLike

/-!
# Executable Axiom Audit for `LorenzGradientLike`

Run `lake env lean LorenzGradientLike/Audit.lean` after `lake build LorenzGradientLike`
to verify that all core theorems depend exclusively on standard Lean/Mathlib axioms
`[propext, Classical.choice, Quot.sound]` (zero `sorryAx`, zero `Lean.ofReduceBool`,
zero `Lean.trustCompiler`).
-/

#print axioms LorenzGradientLike.Dynamics.lorenz_global_absorbing_ellipsoid
#print axioms LorenzGradientLike.Dynamics.lorenz_global_stability_lt_one
#print axioms LorenzGradientLike.Dynamics.lorenz_gradient_like_from_aux
#print axioms LorenzGradientLike.Dynamics.lorenz_no_periodic_orbits
#print axioms LorenzGradientLike.ChebIntGram.hasDerivAt_evalCheb4_traj
#print axioms LorenzGradientLike.ChebIntGram.evalCheb4_expandGramBilinear
#print axioms LorenzGradientLike.IntervalCert.cholesky_dd_hi_nonneg_scaled
#print axioms LorenzGradientLike.IntervalCert.lorenz_interval_cert_sound
#print axioms LorenzGradientLike.Certs.cert01_valid
#print axioms LorenzGradientLike.Certs.cert02_valid
#print axioms LorenzGradientLike.Certs.cert03_valid
#print axioms LorenzGradientLike.Certs.cert04_valid
#print axioms LorenzGradientLike.MainTheorems.lorenz_globally_stable_0_to_13
#print axioms LorenzGradientLike.MainTheorems.lorenz_no_periodic_orbits_0_to_13
#print axioms LorenzGradientLike.HybridReduction.lorenz_absorbing_cylinder_gronwall
#print axioms LorenzGradientLike.HybridReduction.lorenz_absorbing_cylinder
#print axioms LorenzGradientLike.HybridReduction.lorenz_upper_halfspace_descent
#print axioms LorenzGradientLike.HybridReduction.lorenz_upper_halfspace_converges
#print axioms LorenzGradientLike.HybridReduction.lorenz_lower_Qpp_monotone
#print axioms LorenzGradientLike.HybridReduction.lorenz_lower_Qpm_decay
#print axioms LorenzGradientLike.HybridReduction.lorenz_shifted_field_eq
#print axioms LorenzGradientLike.HybridReduction.lorenz_shifted_affine_in_c
#print axioms LorenzGradientLike.HybridReduction.chim_xy_lower_bound
#print axioms LorenzGradientLike.HybridReduction.lorenz_chimney_stay_converges
#print axioms LorenzGradientLike.HybridReduction.lorenz_chimney_exit_through_xi
#print axioms LorenzGradientLike.HybridReduction.chimneyBand1
#print axioms LorenzGradientLike.HybridReduction.chimneyBand2
#print axioms LorenzGradientLike.HybridReduction.chimneyBand3
