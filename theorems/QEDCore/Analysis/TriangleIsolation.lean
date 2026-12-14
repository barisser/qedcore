import Mathlib.Data.Nat.Basic

namespace QEDCore.TriangleIsolation

/-- Prefix lengths on horizontal and vertical rails of the triangular grid. -/
def depth (L k t : ℕ) := min (min k (2*L+1-k)-1) (min t (2*L-t))

/-- b is the first differing address index (L if none). A strict tile
whose prefixes straddle that index has an inside guard in BOTH directions.
The guard carries precisely the wrong b-th bit, and is not a deleted port. -/
theorem guard (L i j b : ℕ) (lo : 1 ≤ j) (lt : j < i)
    (hi : i ≤ 2*L) (pos : 1 ≤ b) (bound : b ≤ L)
    (near : depth L i (j-1) < b ∨ depth L i j < b ∨
            depth L j (i-1) < b ∨ depth L j i < b)
    (far : b ≤ depth L i (j-1) ∨ b ≤ depth L i j ∨
           b ≤ depth L j (i-1) ∨ b ≤ depth L j i) :
    b < L ∧
    ((b = min i (2*L+1-i) ∧ depth L i (j-1) < b ∧ depth L i j < b ∧
        (i ≤ L ∨ j-1 ≥ b) ∧ (i ≤ L ∨ 1 < j)) ∨
     (b = min j (2*L+1-j) ∧ depth L j (i-1) < b ∧ depth L j i < b ∧
        (j > L ∨ i ≤ 2*L-j) ∧ (j > L ∨ i < 2*L))) := by
  have dist (k t : ℕ) : b ≤ depth L k t ↔
      b < k ∧ b+k ≤ 2*L ∧ b ≤ t ∧ b+t ≤ 2*L := by
    unfold depth
    simp only [le_min_iff]
    omega
  simp only [← not_le, dist] at near
  simp only [dist] at far
  simp only [show ∀ k t, depth L k t < b ↔ ¬(b < k ∧ b+k ≤ 2*L ∧ b ≤ t ∧ b+t ≤ 2*L)
    from fun k t => by rw [← not_le,dist]]
  by_cases a : i ≤ L
  · omega
  by_cases c : j ≤ L
  · rcases lt_trichotomy j (2*L+1-i) with h|h|h <;> omega
  omega

end QEDCore.TriangleIsolation
