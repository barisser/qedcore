import Mathlib.Analysis.Normed.Group.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A random insertion can be moved to the output using an approximate
intertwiner. The index need not have any particular geometry. -/
namespace QEDCore.FaultDeletion
open Finset

/-- Compare an insertion L before U to a label shift S after U. The
auxiliary propagation V only has to intertwine on a single vector y.
The score p can be any nonexpansive nonnegative readout. -/
theorem insertion_bound
    {X Y ι : Type*} [PseudoMetricSpace X] [PseudoMetricSpace Y]
    (s : Finset ι) (x y : X) (U V : X → Y)
    (L R : ι → X → X) (S : ι → Y → Y) (p : ι → Y → ℝ)
    (ε : ℝ) (prefix_err : dist x y ≤ ε)
    (prop : ∀ a b, dist (U a) (U b) ≤ dist a b)
    (right : ∀ i ∈ s, ∀ a b, dist (R i a) (R i b) ≤ dist a b)
    (shift : ∀ i ∈ s, ∀ a b, dist (S i a) (S i b) ≤ dist a b)
    (base : dist (U y) (V y) ≤ ε)
    (inserted : ∀ i ∈ s, dist (U (R i y)) (V (R i y)) ≤ ε)
    (move : ∀ i ∈ s, V (R i y) = S i (V y))
    (readout : ∀ i ∈ s, ∀ a b, p i a ≤ p i b + dist a b)
    (pos : ∀ i ∈ s, 0 ≤ p i (U (L i x))) :
    ∑ i ∈ s, p i (U (L i x)) ^ 2 ≤
      3 * (∑ i ∈ s, p i (S i (U x)) ^ 2) +
      3 * (∑ i ∈ s, dist (L i x) (R i x) ^ 2) + 48 * s.card * ε^2 := by
  have aux : 48 * (s.card : ℝ) * ε^2 = ∑ _i ∈ s, 48 * ε^2 := by
    rw [sum_const, nsmul_eq_mul]
    ring
  rw [aux, mul_sum, mul_sum, ← sum_add_distrib, ← sum_add_distrib]
  apply sum_le_sum
  intro i hi
  have h : p i (U (L i x)) ≤ p i (S i (U x)) + dist (L i x) (R i x) + 4 * ε := by
    have h1 := readout i hi (U (L i x)) (U (R i x))
    have h2 := readout i hi (U (R i x)) (U (R i y))
    have h3 := readout i hi (U (R i y)) (V (R i y))
    rw [move i hi] at h3
    have h4 := readout i hi (S i (V y)) (S i (U x))
    have h5 := inserted i hi
    rw [move i hi] at h5
    have h6 := dist_triangle (V y) (U y) (U x)
    rw [dist_comm (V y) (U y), dist_comm (U y) (U x)] at h6
    linarith only [h1,h2,h3,h4,h5,h6,base,prefix_err,prop x y,
      prop (L i x) (R i x),prop (R i x) (R i y),right i hi x y,
      shift i hi (V y) (U x)]
  apply le_trans (pow_le_pow_left₀ (pos i hi) h 2)
  nlinarith only [sq_nonneg (p i (S i (U x)) - dist (L i x) (R i x)),
    sq_nonneg (p i (S i (U x)) - 4*ε), sq_nonneg (dist (L i x) (R i x) - 4*ε)]

end QEDCore.FaultDeletion
