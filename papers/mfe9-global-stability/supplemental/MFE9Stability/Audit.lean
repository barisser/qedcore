import MFE9Stability

/-!
# Executable Axiom Audit for `MFE9Stability`

Run `lake env lean MFE9Stability/Audit.lean` after `lake build MFE9Stability`
to verify that all 13 core theorems depend exclusively on standard Lean/Mathlib
axioms `[propext, Classical.choice, Quot.sound]` (zero `sorryAx`,
zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`).
-/

#print axioms MFE9Stability.IntGramCert.int_gram_cert_nonneg
#print axioms MFE9Stability.IntGramCert.hasDerivAt_evalPolyZ_lieDerivZ
#print axioms MFE9Stability.Theorems.exp_energy_lifting_global_stability
#print axioms MFE9Stability.Theorems.mfe9_global_absorbing_ball
#print axioms MFE9Stability.Theorems.mfe9_shifted_energy_ge_neg_half
#print axioms MFE9Stability.Theorems.young_r_deg_le_2_6
#print axioms MFE9Stability.Theorems.irrational_ode_perturbation_global_decay
#print axioms MFE9Stability.Theorems.mfe9_d1_Re64_V_coercive
#print axioms MFE9Stability.Theorems.mfe9_d1_Re64_D_dissipative
#print axioms MFE9Stability.Theorems.mfe9_d1_Re64_global_exponential_stability
#print axioms MFE9Stability.ExactODE.mfe9_d1_Re64_exact_irrational_global_exponential_stability
#print axioms MFE9Stability.Interval.mfe9_int_D_interval
#print axioms MFE9Stability.Interval.mfe9_interval_exact_global_exponential_stability
