import Mathlib.Basic.Real.Basic

/-! Scalar transport on one connected component of exterior equations.
Each oriented edge represents x(v) = a x(u). Include the reverse edge
with reciprocal gain. A singleton equation pins one vertex to zero. -/
namespace QEDCore.BoundaryKernel
variable {V : Type}

def Solves (edge : V → V → ℝ → Prop) (pin : V → Prop) (x : V → ℝ) : Prop :=
  (∀ u v a, edge u v a → x v = a * x u) ∧ ∀ v, pin v → x v = 0

inductive Walk (edge : V → V → ℝ → Prop) (root : V) : V → ℝ → Prop
  | start : Walk edge root root 1
  | step {u v a t} : Walk edge root u t → edge u v a → Walk edge root v (a*t)

/-- A chosen nonzero path gain to each vertex gives a complete kernel
description. A failed edge or pin test forces the entire component to zero. -/
theorem component (edge : V → V → ℝ → Prop) (pin : V → Prop)
    (root : V) (w : V → ℝ) (path : ∀ v, Walk edge root v (w v))
    (x : V → ℝ) :
    Solves edge pin x ↔ x = 0 ∨ (Solves edge pin w ∧ ∃ c : ℝ, ∀ v, x v = w v * c) := by
  constructor
  · intro hx
    have h : ∀ v t, Walk edge root v t → x v = t * x root := by
      intro v t hv
      induction hv with
      | start => simp
      | step _ e ih => rw [hx.1 _ _ _ e, ih, mul_assoc]
    have eq (v : V) := h v _ (path v)
    by_cases hz : x root = 0
    · left
      funext v
      simp [eq v, hz]
    right
    refine ⟨⟨?_, ?_⟩, x root, eq⟩
    · intro u v a e
      apply mul_right_cancel₀ hz
      rw [← eq v, hx.1 _ _ _ e, mul_assoc, ← eq u]
    · intro v p
      apply mul_right_cancel₀ hz
      rw [← eq v, hx.2 v p, zero_mul]
  · rintro (rfl | ⟨hw,c,eq⟩)
    · simp [Solves]
    constructor
    · intro u v a e
      rw [eq v, hw.1 _ _ _ e, eq u, mul_assoc]
    · intro v p
      rw [eq v, hw.2 v p, zero_mul]

end QEDCore.BoundaryKernel
