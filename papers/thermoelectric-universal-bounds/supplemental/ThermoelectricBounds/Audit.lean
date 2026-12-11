import ThermoelectricBounds

/-!
# Executable Axiom Audit for `ThermoelectricBounds`

Run `lake env lean ThermoelectricBounds/Audit.lean` after `lake build ThermoelectricBounds`
to verify that all 19 core theorems depend exclusively on standard Lean/Mathlib axioms
`[propext, Classical.choice, Quot.sound]` (zero `sorryAx`, zero `Lean.ofReduceBool`,
zero `Lean.trustCompiler`).
-/

#print axioms ThermoelectricBounds.fermiWindow_pos
#print axioms ThermoelectricBounds.fermiWindow_even
#print axioms ThermoelectricBounds.fermiWindow_eq_exp
#print axioms ThermoelectricBounds.hasDerivAt_fermiDirac
#print axioms ThermoelectricBounds.effectiveLorenz_ge_lorenz
#print axioms ThermoelectricBounds.thermoelectric_zT_le_sq_div_L
#print axioms ThermoelectricBounds.effectiveLorenz_eq_sq_div_zT
#print axioms ThermoelectricBounds.eta_eq_zT_div_one_add_zT
#print axioms ThermoelectricBounds.figureOfMerit_le_of_eta_le
#print axioms ThermoelectricBounds.boltzmann_law_of_total_variance
#print axioms ThermoelectricBounds.boltzmann_mixture_lorenz_ge_min
#print axioms ThermoelectricBounds.boltzmann_mixture_second_moment_convex
#print axioms ThermoelectricBounds.boltzmann_integral_mixture_tangent
#print axioms ThermoelectricBounds.boltzmann_convex_sommerfeld_floor
#print axioms ThermoelectricBounds.pointwise_power_factor_step
#print axioms ThermoelectricBounds.global_bounded_tdf_power_factor_step
#print axioms ThermoelectricBounds.pointwise_zT_boxcar
#print axioms ThermoelectricBounds.global_bounded_tdf_zT_boxcar
#print axioms ThermoelectricBounds.step_slope_deriv_gt_one
#print axioms ThermoelectricBounds.inductive_slope_deriv_pos
#print axioms ThermoelectricBounds.bathtub_boxcar_endpoints_pos_and_vieta
#print axioms ThermoelectricBounds.kane_acoustic_bounded_monotone_concave
#print axioms ThermoelectricBounds.matthiessen_acoustic_optical_convex
#print axioms ThermoelectricBounds.matthiessen_acoustic_impurity_inflection
