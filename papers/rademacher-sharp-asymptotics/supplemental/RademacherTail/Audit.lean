import RademacherTail

/-!
# Standalone Axiom Audit (`RademacherTail.Audit`)

Run via:
  `lake build RademacherTail && lake env lean RademacherTail/Audit.lean`

Confirms that all 48 public theorems in `RademacherTail` depend exclusively on
standard Lean 4 / Mathlib axioms `[propext, Classical.choice, Quot.sound]`
(zero `sorryAx`, zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`).
-/

#print axioms RademacherTail.amgm_exp_contraction
#print axioms RademacherTail.amgm_exp_contraction_scaled
#print axioms RademacherTail.one_sub_half_div_sqrt_ge_one
#print axioms RademacherTail.cubic_envelope_32_27
#print axioms RademacherTail.sharp_constant_three
#print axioms RademacherTail.optimal_n_balance
#print axioms RademacherTail.optimal_n_balance_eq
#print axioms RademacherTail.graham_vaaler_bernoulli_bound
#print axioms RademacherTail.graham_vaaler_integral_bound
#print axioms RademacherTail.psi_zero
#print axioms RademacherTail.psi_even
#print axioms RademacherTail.cosh_three_mul
#print axioms RademacherTail.sinh_three_mul
#print axioms RademacherTail.hasDerivAt_tanh'
#print axioms RademacherTail.hasDerivAt_psi
#print axioms RademacherTail.self_le_sinh
#print axioms RademacherTail.tanh_le_self
#print axioms RademacherTail.psi_nonneg
#print axioms RademacherTail.lemma5_mean_shift
#print axioms RademacherTail.hasSum_real_exp
#print axioms RademacherTail.hasSum_cosh_even
#print axioms RademacherTail.hasSum_sinh_odd
#print axioms RademacherTail.hasSum_u2_sinh
#print axioms RademacherTail.hasSum_u3_cosh
#print axioms RademacherTail.hasSum_u4_sinh
#print axioms RademacherTail.hasSum_u_cosh_mul
#print axioms RademacherTail.hasSum_sinh_mul
#print axioms RademacherTail.lemma2_taylor_coeff_pos
#print axioms RademacherTail.lemma2_variance_deficit
#print axioms RademacherTail.lemma3_taylor_coeff_pos
#print axioms RademacherTail.lemma3_mills_shift
#print axioms RademacherTail.lemma4a_taylor_coeff_pos
#print axioms RademacherTail.lemma4a_tilted_var
#print axioms RademacherTail.lemma4b_third_moment
#print axioms RademacherTail.esscher_variance_lower_bound
#print axioms RademacherTail.esscher_mean_shift_lower_bound
#print axioms RademacherTail.esscher_mills_arg_lower_bound
#print axioms RademacherTail.esscher_lyapunov_rho3_bound
#print axioms RademacherTail.graham_vaaler_markov_variance_split
#print axioms RademacherTail.lower_bound_kernel_second_deriv_nonneg
#print axioms RademacherTail.hasSum_u5_cosh
#print axioms RademacherTail.psi_lower_bound_quartic_sextic
#print axioms RademacherTail.exp_add_linear_le_exp_sum
#print axioms RademacherTail.gv_outer_decay_lower
#print axioms RademacherTail.exp_neg_mul_sqrt_le
#print axioms RademacherTail.cosh_ge_quartic
#print axioms RademacherTail.lemma4b_sharp_small_u
#print axioms RademacherTail.lemma4b_sharp_large_u
