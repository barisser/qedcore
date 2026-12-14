import Mathlib.Algebra.Quaternion
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Unit quaternions with i,j,k represented by -iX,-iY,-iZ. -/
namespace QEDCore.AddressPulse
noncomputable section
open Real
abbrev Q := Quaternion ℝ

def rx (a : ℝ) : Q := ⟨cos a, sin a, 0, 0⟩
def ry (b : ℝ) : Q := ⟨cos b, 0, sin b, 0⟩
def bisector (b : ℝ) : Q := ⟨cos b, sin b * √2 / 2, sin b * √2 / 2, 0⟩
def sandwich (a b : ℝ) := rx a * ry b * rx a
def pulse (a b : ℝ) := sandwich a b * bisector b * star (sandwich a b) * star (bisector b)

private theorem form (a b : ℝ) :
    sandwich a b = (⟨cos (2*a)*cos b, sin (2*a)*cos b, sin b, 0⟩ : Q) := by
  ext <;> simp [sandwich, rx, ry, sin_two_mul, cos_two_mul] <;>
    first | ring1 | linear_combination (sin b) * sin_sq_add_cos_sq a |
      linear_combination (-cos b) * sin_sq_add_cos_sq a

private theorem unitA (a b : ℝ) : sandwich a b * star (sandwich a b) = 1 := by
  rw [form]
  ext <;> simp <;> first | ring1 |
    linear_combination (cos b)^2 * sin_sq_add_cos_sq (2*a) + sin_sq_add_cos_sq b

private theorem unitB (b : ℝ) : bisector b * star (bisector b) = 1 := by
  have h : (√2)^2 = 2 := sq_sqrt (by norm_num)
  ext <;> simp [bisector] <;> first | ring1 |
    linear_combination (sin b)^2/2 * h + sin_sq_add_cos_sq b

private theorem cancel (a b : ℝ) (h : sin (2*a)*cos b = sin b) : pulse a b = 1 := by
  have comm : sandwich a b * bisector b = bisector b * sandwich a b := by
    rw [form,h]
    ext <;> simp [bisector] <;> ring
  unfold pulse
  rw [comm, mul_assoc (bisector b), unitA, mul_one, unitB]

theorem selected (a : ℝ) : pulse a (π/2) = (⟨0,0,0,1⟩ : Q) := by
  unfold pulse
  rw [form]
  have h : (√2)^2 = 2 := sq_sqrt (by norm_num)
  ext <;> simp [bisector]
  linear_combination h/2

def angle (q : ℝ) : ℝ := q/2 * arcsin (tan (π/(2*q)))

theorem reject (q t : ℝ) (hq : 4 ≤ q)
    (ht : t = 0 ∨ t = 1/q ∨ t = -(1/q)) :
    pulse (angle q * t) (π/2 * t) = 1 := by
  have qpos : 0 < q := by linarith
  have hp := pi_pos
  have lo : 0 < π/(2*q) := by positivity
  have hi : π/(2*q) ≤ π/4 := div_le_div_of_nonneg_left hp.le (by norm_num) (by linarith)
  have ht1 : tan (π/(2*q)) ≤ 1 := by
    rw [← tan_pi_div_four]
    exact strictMonoOn_tan.monotoneOn ⟨by linarith, by linarith⟩
      ⟨by linarith, by linarith⟩ hi
  have ht0 := tan_nonneg_of_nonneg_of_le_pi_div_two lo.le (by linarith)
  have ha : sin (2 * (angle q * (1/q))) * cos (π/2 * (1/q)) = sin (π/2 * (1/q)) := by
    rw [show π/2 * (1/q) = π/(2*q) by ring,
      show 2 * (angle q * (1/q)) = arcsin (tan (π/(2*q))) by unfold angle; field_simp,
      sin_arcsin (by linarith) ht1, tan_eq_sin_div_cos]
    exact div_mul_cancel₀ _ (cos_pos_of_mem_Ioo ⟨by linarith, by linarith⟩).ne'
  apply cancel
  rcases ht with rfl|rfl|rfl
  · simp
  · exact ha
  · simp only [mul_neg, sin_neg, cos_neg, neg_mul, ha]

end
end QEDCore.AddressPulse
