import Mathlib.Data.Nat.Basic

namespace QEDCore.TriangleReservoir

def vertical (L i : ℕ) : ℕ :=
  if i % 2 = 1 then 4 else if i ≤ L then 1 else 3

def word (L i : ℕ) : ℕ :=
  if i ≤ L ∧ i % 2 = 1 then (if i = 1 then 3 else 4) else 0

def store (L i : ℕ) : ℕ :=
  if i ≤ L ∧ i % 2 = 0 then i / 2 else 0

def spend (L i : ℕ) : ℕ :=
  if L < i ∧ i < 2*L ∧ i % 2 = 1 then (i-L) / 2 else 0

def cost (id : ℕ) := if id = 0 then 0 else 2

/-- The first column starts with one trigger and a word rail.
Every interior row emits a unit horizontal token. The last row
turns the last vertical token into the first token of the reflected
schedule. Both sides of each equality are in units of the minimum gap. -/
theorem balance (d i : ℕ) (hd : 0 < d)
    (lo : 1 ≤ i) (hi : i < 2*(2*d+1)) :
    let L := 2*d+1
    1 ≤ vertical L i ∧ vertical L i ≤ 4 ∧
    (if i = 1 then 1 else vertical L (i-1)) + word L i + cost (spend L i) =
      vertical L i + (if i = 1 then 0 else 1) + cost (store L i) ∧
    store L i ≤ d ∧ spend L i ≤ d := by
  dsimp only [vertical, word, cost, spend, store]
  split_ifs <;> omega

/-- Every temporary rail has a unique producer and a unique consumer.
These are strictly ordered, even when the rest of the grid advances
asynchronously. -/
theorem pairing (d i k : ℕ) (hk : 1 ≤ k) (ub : k ≤ d)
    (_lo : 1 ≤ i) (hi : i < 2*(2*d+1)) :
    let L := 2*d+1
    (store L i = k ↔ i = 2*k) ∧
    (spend L i = k ↔ i = L+2*k) ∧
    1 < 2*k ∧ 2*k < L+2*k ∧ L+2*k < 2*L := by
  dsimp only [store, spend]
  split_ifs <;> omega

/-- A schedule executed through position t has a unit of occupancy
on rail k precisely between its two events. -/
def held (L t k : ℕ) : Prop := 2*k ≤ t ∧ t < L+2*k

theorem guard (d i k : ℕ) (hk : 1 ≤ k) (ub : k ≤ d)
    (lo : 1 ≤ i) (hi : i < 2*(2*d+1)) :
    let L := 2*d+1
    (store L i = k ↔ ¬ held L (i-1) k ∧ held L i k) ∧
    (spend L i = k ↔ held L (i-1) k ∧ ¬ held L i k) := by
  have h := pairing d i k hk ub lo hi
  dsimp only [held] at *
  omega

end QEDCore.TriangleReservoir
