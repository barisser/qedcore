import Mathlib.Algebra.Group.Commute.Basic

/-! Words of faults interspersed with an involution. A control flip is
`none`. The product order is matrix order, latest event first. -/
namespace QEDCore.FlagParity

variable {ι A : Type*} [Monoid A]

def parity : List (Option ι) → Bool
  | [] => false
  | none :: w => !(parity w)
  | some _ :: w => parity w

def product (u : A) (e : ι → A) : List (Option ι) → A
  | [] => 1
  | none :: w => u * product u e w
  | some i :: w => e i * product u e w

/-- Only faults preceded in time by an odd number of flips enter. -/
def phase (c : ι → A) : List (Option ι) → A
  | [] => 1
  | none :: w => phase c w
  | some i :: w => phase c w * (if parity w then c i else 1)

private theorem phase_commutes (c : ι → A) (x : A)
    (h : ∀ i, Commute x (c i)) (w : List (Option ι)) :
    Commute x (phase c w) := by
  induction w with
  | nil => exact Commute.one_right _
  | cons a w ih =>
    cases a with
    | none => exact ih
    | some i =>
      apply ih.mul_right
      cases parity w
      · exact Commute.one_right _
      · exact h i

/-- No commutation assumption between different faults is needed.
The flag determines the entire surviving involution, with exactly
the displayed phase and the original ordered fault product. -/
theorem word_form (u : A) (e c : ι → A)
    (square : u * u = 1)
    (cross : ∀ i, e i * u = c i * (u * e i))
    (cu : ∀ i, Commute u (c i))
    (ce : ∀ i j, Commute (e i) (c j))
    (w : List (Option ι)) :
    product u e w = phase c w * ((if parity w then u else 1) * product 1 e w) := by
  induction w with
  | nil => simp [product, phase, parity]
  | cons a w ih =>
    cases a with
    | none =>
      simp only [product, phase, parity, ih, ← mul_assoc, (phase_commutes c u cu w).eq]
      rcases Bool.eq_false_or_eq_true (parity w) with hp|hp <;> simp [hp]
      rw [mul_assoc (phase c w) u u, square, mul_one]
    | some i =>
      simp only [product, phase, parity, ih, ← mul_assoc,
        (phase_commutes c (e i) (ce i) w).eq]
      rcases Bool.eq_false_or_eq_true (parity w) with hp|hp <;> simp [hp]
      rw [mul_assoc (phase c w) (e i) u, cross]
      simp only [mul_assoc]

end QEDCore.FlagParity
