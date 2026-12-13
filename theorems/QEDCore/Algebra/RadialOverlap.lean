import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

/-! Comparison of radial data about two centers at distance h.
A common point has distances forming a triangle with h. In spaces realizing
every such triangle, this gives the full comparison graph for complete shells. -/
namespace QEDCore.Algebra.RadialOverlap

/-- Two radii can meet when they and the center distance form a triangle. -/
def meets (h x y : ℝ) : Prop := x - y ≤ h ∧ y - x ≤ h ∧ h ≤ x + y

/-- Each round goes from a shell around the first center to a shell around
the second center and back. Every intermediate radius stays in the band. -/
def rounds (a b h : ℝ) : ℕ → ℝ → ℝ → Prop
  | 0, x, y => x = y
  | n + 1, x, y => ∃ z w, a ≤ z ∧ z ≤ b ∧ a ≤ w ∧ w ≤ b ∧
      rounds a b h n x z ∧ meets h z w ∧ meets h y w

private theorem bridge {a b h x y : ℝ} (ha : 0 ≤ a) (hh : 0 ≤ h)
    (span : h ≤ a + b) (xa : a ≤ x) (xb : x ≤ b) (ya : a ≤ y) (yb : y ≤ b)
    (xy : x - y ≤ 2*h) (yx : y - x ≤ 2*h) :
    ∃ w, a ≤ w ∧ w ≤ b ∧ meets h x w ∧ meets h y w := by
  let w := min b (min (x + h) (y + h))
  have lower (v : ℝ) (vb : v ≤ b) (vx : v ≤ x+h) (vy : v ≤ y+h) : v ≤ w :=
    le_min vb (le_min vx vy)
  have wx : w ≤ x+h := (min_le_right _ _).trans (min_le_left _ _)
  have wy : w ≤ y+h := (min_le_right _ _).trans (min_le_right _ _)
  have hx := lower (x-h) (by linarith) (by linarith) (by linarith)
  have hy := lower (y-h) (by linarith) (by linarith) (by linarith)
  have h1 := lower (h-x) (by linarith) (by linarith) (by linarith)
  have h2 := lower (h-y) (by linarith) (by linarith) (by linarith)
  exact ⟨w, lower a (by linarith) (by linarith) (by linarith), min_le_left _ _,
    ⟨by linarith, by linarith, by linarith⟩, ⟨by linarith, by linarith, by linarith⟩⟩

/-- Exact reach of alternating comparisons on a complete closed band.
The span hypothesis is sharp since h > a+b isolates radius a.
The conclusion includes coincident centers, which allow no radial transfer. -/
theorem rounds_iff {a b h : ℝ} (ha : 0 ≤ a) (hh : 0 ≤ h)
    (span : h ≤ a + b) (n : ℕ) {x y : ℝ} (xa : a ≤ x) (xb : x ≤ b)
    (ya : a ≤ y) (yb : y ≤ b) :
    rounds a b h n x y ↔ |x-y| ≤ 2*n*h := by
  induction n generalizing y with
  | zero => simp [rounds, sub_eq_zero]
  | succ n ih =>
    rw [rounds, abs_le, Nat.cast_succ]
    have hn : 0 ≤ 2*(n : ℝ)*h := mul_nonneg
      (mul_nonneg (by norm_num) (Nat.cast_nonneg _)) hh
    constructor
    · rintro ⟨z, w, za, zb, _, _, path, ⟨hz, hw, _⟩, ⟨hy, hv, _⟩⟩
      obtain ⟨l, r⟩ := abs_le.mp ((ih za zb).mp path)
      constructor <;> linarith
    · rintro ⟨l, r⟩
      suffices ∃ z, a ≤ z ∧ z ≤ b ∧ |x-z| ≤ 2*n*h ∧ z-y ≤ 2*h ∧ y-z ≤ 2*h by
        obtain ⟨z, za, zb, dist, zy, yz⟩ := this
        obtain ⟨w, wa, wb, zw, yw⟩ := bridge ha hh span za zb ya yb zy yz
        exact ⟨z, w, za, zb, wa, wb, (ih za zb).mpr dist, zw, yw⟩
      by_cases hi : x > y + 2*h
      · exact ⟨y+2*h, by linarith, by linarith, abs_le.mpr ⟨by linarith, by linarith⟩,
          by linarith, by linarith⟩
      by_cases lo : x < y - 2*h
      · exact ⟨y-2*h, by linarith, by linarith, abs_le.mpr ⟨by linarith, by linarith⟩,
          by linarith, by linarith⟩
      exact ⟨x, xa, xb, by simpa using hn, by linarith, by linarith⟩

/-- Stability for two families of shell offsets. An error bound per intersection
accumulates over the shortest alternating path, with no smoothness assumption. -/
theorem offset_bound {a b h ε : ℝ} (ha : 0 ≤ a) (hh : 0 ≤ h)
    (span : h ≤ a + b) (f g : ℝ → ℝ)
    (matchAt : ∀ x w, a ≤ x → x ≤ b → a ≤ w → w ≤ b → meets h x w →
      |f x - g w| ≤ ε)
    (n : ℕ) {x y : ℝ} (xa : a ≤ x) (xb : x ≤ b) (ya : a ≤ y) (yb : y ≤ b)
    (dist : |x-y| ≤ 2*n*h) : |f x - f y| ≤ 2*n*ε := by
  have path := (rounds_iff ha hh span n xa xb ya yb).mpr dist
  clear dist
  induction n generalizing y with
  | zero =>
    change x = y at path
    simp [path]
  | succ n ih =>
    obtain ⟨z, w, za, zb, wa, wb, prev, zw, yw⟩ := path
    obtain ⟨l, r⟩ := abs_le.mp (ih za zb prev)
    obtain ⟨l₁, r₁⟩ := abs_le.mp (matchAt z w za zb wa wb zw)
    obtain ⟨l₂, r₂⟩ := abs_le.mp (matchAt y w ya yb wa wb yw)
    rw [abs_le, Nat.cast_succ]
    constructor <;> linarith

end QEDCore.Algebra.RadialOverlap
