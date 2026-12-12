import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.Convex.Function
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace QEDCore.Algebra.BandCurvature

/-- An interior observation above the highest admissible chord rules out
every convex interpolant on any convex domain containing the endpoints. -/
theorem excludes_convex {s : Set ℝ} {f : ℝ → ℝ} (x y z a b u l v : ℝ)
    (hx : x ∈ s) (hz : z ∈ s) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : a+b = 1) (he : a*x+b*z = y) (gap : a*u+b*v < l)
    (h₁ : f x ≤ u) (h₂ : l ≤ f y) (h₃ : f z ≤ v) : ¬ ConvexOn ℝ s f := by
  intro h
  have hc := h.2 hx hz ha hb hs
  simp only [smul_eq_mul, he] at hc
  exact gap.not_ge (h₂.trans (hc.trans
    (add_le_add (mul_le_mul_of_nonneg_left h₁ ha) (mul_le_mul_of_nonneg_left h₃ hb))))

/-- The sign-reversed certificate excludes every concave interpolant. -/
theorem excludes_concave {s : Set ℝ} {f : ℝ → ℝ} (x y z a b l u m : ℝ)
    (hx : x ∈ s) (hz : z ∈ s) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : a+b = 1) (he : a*x+b*z = y) (gap : u < a*l+b*m)
    (h₁ : l ≤ f x) (h₂ : f y ≤ u) (h₃ : m ≤ f z) : ¬ ConcaveOn ℝ s f := by
  intro h
  have hc := h.2 hx hz ha hb hs
  simp only [smul_eq_mul, he] at hc
  exact gap.not_ge ((add_le_add (mul_le_mul_of_nonneg_left h₁ ha)
    (mul_le_mul_of_nonneg_left h₃ hb)).trans (hc.trans h₂))

end QEDCore.Algebra.BandCurvature
