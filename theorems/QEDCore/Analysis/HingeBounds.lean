import Mathlib.Basic.Real.Basic
import Mathlib.LinearAlgebra.Basis.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.ObservableCertificate

/-- A positive-part measurement with an uncertain center and amplitude.
Only the zero mean and support of the angular variable are needed.
At fixed center and amplitude, the two bounds are attained by an atom
at zero and an equal mixture of the endpoints, respectively. -/
theorem hinge_bounds {ι : Type*}
    (E : (ι → ℝ) →ₗ[ℝ] ℝ) (hE : Monotone E)
    (one : E (fun _ => 1) = 1) (u : ι → ℝ)
    (mean : E u = 0) (support : ∀ i, |u i| ≤ 1)
    {l a h b B : ℝ} (la : l ≤ a) (ah : a ≤ h) (b0 : 0 ≤ b) (bB : b ≤ B) :
    max 0 l ≤ E (fun i => max 0 (a + b*u i)) ∧
    E (fun i => max 0 (a + b*u i)) ≤ (max 0 (h+B) + max 0 (h-B))/2 := by
  let f : ι → ℝ := fun i => max 0 (a + b*u i)
  let unit : ι → ℝ := fun _ => 1
  change E unit = 1 at one
  have affine (c d : ℝ) : E (c • unit + d • u) = c := by
    rw [map_add, map_smul, map_smul, mean, one, smul_eq_mul, smul_eq_mul]
    ring
  have low : a • unit + b • u ≤ f := by
    intro i
    simp [unit, f]
  refine ⟨max_le ?_ (la.trans ((affine a b).symm.le.trans (hE low))), ?_⟩
  · have hz : (0 : ι → ℝ) ≤ f := fun i => le_max_left _ _
    simpa using hE hz
  let p := max 0 (a+b)
  let m := max 0 (a-b)
  have high : f ≤ ((p+m)/2) • unit + ((p-m)/2) • u := by
    intro i
    obtain ⟨hl, hr⟩ := abs_le.mp (support i)
    change max 0 (a+b*u i) ≤ (p+m)/2 * 1 + (p-m)/2 * u i
    have left (x y : ℝ) (hx : x ≤ p) (hy : y ≤ m) :
        (x+y)/2 + (x-y)/2*u i ≤ (p+m)/2 * 1 + (p-m)/2*u i := by
      linarith [mul_nonneg (sub_nonneg.mpr hx) (show 0 ≤ 1+u i by linarith),
        mul_nonneg (sub_nonneg.mpr hy) (sub_nonneg.mpr hr)]
    apply max_le
    · linarith [left 0 0 (le_max_left _ _) (le_max_left _ _)]
    · linarith [left (a+b) (a-b) (le_max_right _ _) (le_max_right _ _)]
  have hp : p ≤ max 0 (h+B) := max_le_max le_rfl (by linarith)
  have hm : m ≤ max 0 (h-B) ∨ m = a-b := by
    rcases max_choice (0:ℝ) (a-b) with h0 | h1
    · exact .inl (h0.le.trans (le_max_left _ _))
    · exact .inr h1
  apply (hE high).trans
  rw [affine]
  rcases hm with hm | hm
  · linarith
  · have eq : p = a+b := max_eq_right (by
      have hma : 0 ≤ m := le_max_left _ _
      linarith)
    linarith [le_max_right (0:ℝ) (h+B),le_max_right (0:ℝ) (h-B)]

end QEDCore.ObservableCertificate
