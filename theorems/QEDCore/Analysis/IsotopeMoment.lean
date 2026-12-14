import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace QEDCore.IsotopeMoment

/-- Incompatible first and second moments after elimination of a common
response. x, y, z are the three remaining radius differences. The last
two hypotheses normalize the contrast against the quadratic response. -/
theorem moment_obstruction
    (a b c l h x y z t : ℝ)
    (lead : 0 < (a-b*l)^2 + b*l^2 - a)
    (disc : 0 < b*(a*h-c*l)^2 + c*(a-b*l)^2 + b*c*l^2 -
      a*(b*h-c)^2 - a*b*h^2 - a*c)
    (moment : (a*x-b*y-c*z)^2 = a*x^2-b*y^2-c*z^2)
    (first : -l*x+y+h*z = 0)
    (second : t*(-l*x^2+y^2+h*z^2) = 1) : False := by
  have hy : y = l*x-h*z := by linarith
  rw [hy] at moment second
  let A := (a-b*l)^2 + b*l^2 - a
  let B := (a-b*l)*(b*h-c)-b*l*h
  let D := b*(a*h-c*l)^2 + c*(a-b*l)^2 + b*c*l^2 -
    a*(b*h-c)^2 - a*b*h^2 - a*c
  change 0 < A at lead
  change 0 < D at disc
  have id : (A*x+B*z)^2 + D*z^2 = 0 := by
    calc
      _ = A*((a*x-b*(l*x-h*z)-c*z)^2 -
          (a*x^2-b*(l*x-h*z)^2-c*z^2)) := by unfold A B D; ring
      _ = 0 := by rw [moment, sub_self, mul_zero]
  have hz : z = 0 := by
    by_contra hn
    have pos := mul_pos disc (sq_pos_of_ne_zero hn)
    linarith [sq_nonneg (A*x+B*z)]
  rw [hz] at id
  have hx : x = 0 := by
    by_contra hn
    have pos := sq_pos_of_ne_zero (mul_ne_zero lead.ne' hn)
    have eq : (A*x)^2 = 0 := by simpa using id
    linarith
  simp [hx, hz] at second

end QEDCore.IsotopeMoment
