import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.BellFidelity

/-- For cross-block row lengths x,y, w is the real overlap of v with its
flipped conjugate and z the length of 6 c v + H Jv. The determinant test
at aligned phase, with upper bounds C, K, controls every phase. -/
theorem phase_elimination (A B c H r C K x y w z : ℝ)
    (ha : 0 < A) (hc : 0 ≤ c) (hh : 0 ≤ H) (hr : 0 ≤ r)
    (hc' : c ≤ C) (hh' : H ≤ K) (hy : 0 ≤ y)
    (hw : w ≤ y^2) (hz : z^2 = (36*c^2+H^2)*y^2+12*c*H*w)
    (hs : 2*A ≤ 3*H)
    (det : (6*C+K+2*r)^2 < 4*A*(B+2*C))
    (nonzero : 0 < x ∨ 0 < y) :
    0 < A*x^2+B*y^2+2*c*w-x*(z+2*r*y) := by
  have h1 : (6*c+H+2*r)^2 < 4*A*(B+2*c) := by
    have h2 : (6*C+H+2*r)^2 ≤ (6*C+K+2*r)^2 := by
      nlinarith only [mul_nonneg (sub_nonneg.mpr hh')
        (show 0 ≤ 12*C+K+H+4*r by linarith)]
    nlinarith only [h2, det, mul_nonneg (sub_nonneg.mpr hc')
      (show 0 ≤ 36*(C+c)+12*H+24*r-8*A by linarith)]
  have h3 : z^2 ≤ ((6*c+H)*y)^2 := by
    nlinarith only [hz, mul_nonneg (mul_nonneg hc hh) (sub_nonneg.mpr hw)]
  have h4 : z ≤ (6*c+H)*y := by
    nlinarith only [h3, mul_nonneg (show 0 ≤ 6*c+H by linarith) hy]
  by_cases h : y = 0
  · subst y
    have hx' : 0 < x := nonzero.resolve_right (lt_irrefl _)
    have hz' : z = 0 := by nlinarith only [h3, sq_nonneg z]
    have hw' : c*w = 0 := by
      have he : H*(c*w) = 0 := by nlinarith only [hz, hz']
      exact (mul_eq_zero.mp he).resolve_left (by linarith)
    nlinarith only [hz', hw', mul_pos ha (pow_pos hx' 2), congrArg (fun t : ℝ => x*t) hz']
  have h5 : (z+2*r*y)^2 < 4*A*(B*y^2+2*c*w) := by
    nlinarith only [hz, mul_lt_mul_of_pos_right h1 (sq_pos_of_ne_zero h),
      mul_nonneg (mul_nonneg hr hy) (sub_nonneg.mpr h4),
      mul_nonneg (mul_nonneg hc (sub_nonneg.mpr hs)) (sub_nonneg.mpr hw)]
  apply pos_of_mul_pos_right _ (show 0 ≤ 4*A by linarith)
  nlinarith only [h5, sq_nonneg (2*A*x-(z+2*r*y))]

end QEDCore.BellFidelity
