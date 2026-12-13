import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.DecayCut

/-- Squared margin at daughter mass squared u. The scaled momentum uses
beam energy B and h bounds the parent energy plus momentum magnitude. -/
def gap (h B t u : ℝ) : ℝ :=
  4*h^2*t^2*(B^2-u) - (h^2-u)^2

/-- Two endpoint tests exclude a scaled-momentum cut for a whole
mass range. The daughter has energy e and momentum magnitude p.
The residual system has energy r and momentum magnitude q. Only
the momentum triangle inequality and a causal residual are needed,
so the bound also applies to multibody decays. -/
theorem exclude {h B t a b u E P e p r q : ℝ}
    (budget : E + P ≤ h) (energy : e + r = E)
    (triangle : p ≤ P + q) (causal : q ≤ r)
    (he : 0 ≤ e) (hp : 0 ≤ p) (shell : e^2 - p^2 = u)
    (lo : a ≤ u) (hi : u ≤ b)
    (left : 0 < gap h B t a) (right : 0 < gap h B t b) :
    p^2 < t^2 * (B^2 - u) := by
  have forward : e + p ≤ h := by linarith only [budget, energy, triangle, causal]
  have hh : 0 ≤ h := by linarith only [he, hp, forward]
  have bound : 2*h*p ≤ h^2-u := by
    have aux : 0 ≤ h-p+e := by linarith only [he, forward]
    linarith only [shell, mul_nonneg (sub_nonneg.mpr forward) aux]
  have pos : 0 < gap h B t u := by
    unfold gap at *
    rcases le_total 0 (2*h^2 - 4*h^2*t^2 - (a+b)) with h' | h'
    · linarith only [left, mul_nonneg (sub_nonneg.mpr lo) h',
        mul_nonneg (sub_nonneg.mpr lo) (sub_nonneg.mpr hi)]
    · linarith only [right, mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hi) h',
        mul_nonneg (sub_nonneg.mpr lo) (sub_nonneg.mpr hi)]
  unfold gap at pos
  have hn : 0 ≤ 2*h*p := mul_nonneg (mul_nonneg (by norm_num) hh) hp
  by_contra! le
  linarith only [pos, mul_self_le_mul_self hn bound, mul_le_mul_of_nonneg_left le
    (show 0 ≤ 4*h^2 from mul_nonneg (by norm_num) (sq_nonneg h))]

end QEDCore.DecayCut
