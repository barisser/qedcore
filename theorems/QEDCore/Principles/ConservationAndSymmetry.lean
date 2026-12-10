import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring

/-!
# Mathematical Principle Module: Conservation & Symmetry (`QEDCore.Principles.ConservationAndSymmetry`)

Domain-agnostic formal theorems for:
1. **Conservative Graph-Potential / State-Function Algebra (Ritz / Kirchhoff / Hess):**
   Antisymmetry, self-vanishing, triangle closure, gauge invariance, path telescoping,
   and exact zero-sum conservation on arbitrary closed transition cycles — unifying
   atomic/molecular Ritz spectroscopy, Hess's Law thermochemical reaction cycles, and
   Kirchhoff / electrochemical potential networks.
2. **Multiplicative `ℤ₂` Parity & Selection-Rule Algebra:**
   Laporte odd-parity flip (`p_i ≠ p_k`), even-parity preservation (`p_i = p_k`),
   two-step cascade composition (`odd ∘ odd = even`), and odd/even channel disjointness —
   unifying atomic multipole transitions (`E1/M2` vs `M1/E2`), molecular inversion (`g/u`)
   vibronic rules, and particle `C/P` decay selection rules.
-/

namespace QEDCore.Principles.ConservationAndSymmetry

/-- Pairwise transition observable induced by a scalar state potential `V : α → ℝ`. -/
def potentialDelta {α : Type*} (V : α → ℝ) (u v : α) : ℝ :=
  V v - V u

/-- **Antisymmetry of Conservative State Transitions:** `ΔV(u, v) = -ΔV(v, u)`. -/
theorem potentialDelta_antisymm {α : Type*} (V : α → ℝ) (u v : α) :
    potentialDelta V u v = -potentialDelta V v u := by
  unfold potentialDelta
  ring

/-- **Zero Self-Transition of State Potentials:** `ΔV(u, u) = 0`. -/
theorem potentialDelta_self {α : Type*} (V : α → ℝ) (u : α) :
    potentialDelta V u u = 0 := by
  unfold potentialDelta
  ring

/-- **Conservative Triangle Combination Law (Ritz / Hess Triangle):**
    `ΔV(u, v) + ΔV(v, w) + ΔV(w, u) = 0` for any scalar state function `V`. -/
theorem potentialDelta_triangle {α : Type*} (V : α → ℝ) (u v w : α) :
    potentialDelta V u v + potentialDelta V v w + potentialDelta V w u = 0 := by
  unfold potentialDelta
  ring

/-- **Zero-Point Gauge Invariance of State Potentials:**
    Shifting `V ↦ V + c` leaves every pairwise transition observable invariant. -/
theorem potentialDelta_gauge_invariant {α : Type*} (V : α → ℝ) (c : ℝ) (u v : α) :
    potentialDelta (fun s => V s + c) u v = potentialDelta V u v := by
  unfold potentialDelta
  ring

/-- Sum of pairwise potential transitions along a finite vertex path `u :: rest`. -/
def pathDeltaSum {α : Type*} (V : α → ℝ) : α → List α → ℝ
  | _, [] => 0
  | u, v :: vs => potentialDelta V u v + pathDeltaSum V v vs

/-- Last vertex of a nonempty path `u :: rest`. -/
def pathEnd {α : Type*} : α → List α → α
  | u, [] => u
  | _, v :: vs => pathEnd v vs

/-- **General Path-Telescoping Theorem:** Along ANY finite walk from `u` to `pathEnd u vs`,
    the sum of transition observables depends ONLY on the endpoints `V(end) - V(start)`. -/
theorem potentialDelta_path_telescopes {α : Type*} (V : α → ℝ) (u : α) (vs : List α) :
    pathDeltaSum V u vs = potentialDelta V u (pathEnd u vs) := by
  induction vs generalizing u with
  | nil =>
    simp [pathDeltaSum, pathEnd, potentialDelta]
  | cons v rest ih =>
    simp only [pathDeltaSum, pathEnd]
    rw [ih v]
    unfold potentialDelta
    ring

/-- **General Closed-Cycle Conservation Theorem (Ritz / Kirchhoff / Hess):**
    On ANY closed transition or reaction cycle (`pathEnd u vs = u`), the net sum of
    state-function differences is identically `0`. -/
theorem potentialDelta_closed_cycle_zero {α : Type*} (V : α → ℝ) (u : α) (vs : List α)
    (hclosed : pathEnd u vs = u) :
    pathDeltaSum V u vs = 0 := by
  rw [potentialDelta_path_telescopes, hclosed, potentialDelta_self]

/-- Multiplicative `ℤ₂` parity value predicate over `{-1, +1}`. -/
def isParity (p : Int) : Prop := p = 1 ∨ p = -1

/-- Multiplicative `ℤ₂` parity conservation condition `p_i * p_k * p_q = 1`. -/
def parityAllowed (p_i p_k p_q : Int) : Prop := p_i * p_k * p_q = 1

/-- **General Odd-Parity Flip Selection Rule (Laporte E1 / Vibronic g↔u):**
    Any allowed transition mediated by an odd-parity quantum (`p_q = -1`) MUST connect
    states of strictly opposite parity (`p_i ≠ p_k`). -/
theorem parity_odd_requires_flip {p_i p_k : Int} (hi : isParity p_i) (hk : isParity p_k)
    (h : parityAllowed p_i p_k (-1)) : p_i ≠ p_k := by
  unfold isParity at hi hk
  unfold parityAllowed at h
  rcases hi with rfl | rfl <;> rcases hk with rfl | rfl <;> omega

/-- **General Even-Parity Preservation Selection Rule (M1 / E2 / Raman):**
    Any allowed transition mediated by an even-parity quantum (`p_q = +1`) MUST connect
    states of equal parity (`p_i = p_k`). -/
theorem parity_even_requires_same {p_i p_k : Int} (hi : isParity p_i) (hk : isParity p_k)
    (h : parityAllowed p_i p_k 1) : p_i = p_k := by
  unfold isParity at hi hk
  unfold parityAllowed at h
  rcases hi with rfl | rfl <;> rcases hk with rfl | rfl <;> omega

/-- **Two-Step Cascade Parity Composition Theorem (`odd ∘ odd = even`):**
    Composing two odd-parity transitions (`i → m` and `m → k`) strictly connects
    equal-parity states (`parityAllowed p_i p_k 1`). -/
theorem parity_two_odd_compose_even {p_i p_m p_k : Int}
    (hi : isParity p_i) (hm : isParity p_m) (hk : isParity p_k)
    (h1 : parityAllowed p_i p_m (-1)) (h2 : parityAllowed p_m p_k (-1)) :
    parityAllowed p_i p_k 1 := by
  unfold isParity at hi hm hk
  unfold parityAllowed at h1 h2 ⊢
  rcases hi with rfl | rfl <;> rcases hm with rfl | rfl <;> rcases hk with rfl | rfl <;> omega

/-- **Exact Odd/Even Selection-Channel Disjointness Theorem:**
    No pair of states `(p_i, p_k)` can simultaneously admit both an odd-parity
    and an even-parity transition. -/
theorem parity_odd_even_disjoint {p_i p_k : Int} (hi : isParity p_i) (hk : isParity p_k)
    (hodd : parityAllowed p_i p_k (-1)) (heven : parityAllowed p_i p_k 1) : False := by
  exact parity_odd_requires_flip hi hk hodd (parity_even_requires_same hi hk heven)

end QEDCore.Principles.ConservationAndSymmetry
