import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith

namespace QEDCore.ReadSparsity
open Finset

/-- Rows are data spins, columns are distinct incident Pauli strings.
Entries represent scaled time integrals of absolute coefficients. -/
theorem budget {ι κ : Type*} (s : Finset ι)
    (terms : ι → Finset κ) (w : ι → κ → ℝ)
    (read : ∀ i ∈ s, 1 ≤ ∑ j ∈ terms i, w i j) :
    (s.card : ℝ)^3 ≤ (∑ i ∈ s, ((terms i).card : ℝ)) *
      (∑ i ∈ s, Real.sqrt (∑ j ∈ terms i, (w i j)^2))^2 := by
  let d := fun i => Real.sqrt ((terms i).card : ℝ)
  let r := fun i => Real.sqrt (∑ j ∈ terms i, (w i j)^2)
  have dn (i) : 0 ≤ d i := Real.sqrt_nonneg _
  have rn (i) : 0 ≤ r i := Real.sqrt_nonneg _
  have ds (i) : d i ^ 2 = ((terms i).card : ℝ) := Real.sq_sqrt (by positivity)
  have row (i) (hi : i ∈ s) : 1 ≤ d i * r i := by
    have h := sum_mul_sq_le_sq_mul_sq (terms i) (fun _ => (1 : ℝ)) (w i)
    simp only [one_mul, one_pow, sum_const, nsmul_eq_mul, mul_one] at h
    have he : (d i * r i)^2 = ((terms i).card : ℝ) * ∑ j ∈ terms i, (w i j)^2 := by
      rw [mul_pow, ds, show r i ^ 2 = _ from Real.sq_sqrt (sum_nonneg
        (fun j _ => sq_nonneg (w i j)) : 0 ≤ ∑ j ∈ terms i, (w i j)^2)]
    nlinarith [read i hi, mul_nonneg (dn i) (rn i)]
  have a : (s.card : ℝ) ≤ ∑ i ∈ s, Real.sqrt (d i) * Real.sqrt (r i) := by
    simpa using sum_le_sum (s := s) (f := fun _ => (1 : ℝ))
      (g := fun i => Real.sqrt (d i) * Real.sqrt (r i)) (fun i hi => by
        rw [← Real.sqrt_mul (dn i)]
        exact Real.one_le_sqrt.mpr (row i hi))
  have b := sum_mul_sq_le_sq_mul_sq s (fun i => Real.sqrt (d i)) (fun i => Real.sqrt (r i))
  simp only [Real.sq_sqrt (dn _), Real.sq_sqrt (rn _)] at b
  have c := sum_mul_sq_le_sq_mul_sq s (fun _ => (1 : ℝ)) d
  simp only [one_mul, one_pow, sum_const, nsmul_eq_mul, mul_one, ds] at c
  rcases s.eq_empty_or_nonempty with e | e
  · simp [e]
  have p : 0 < (s.card : ℝ) := by exact_mod_cast card_pos.mpr e
  have h := pow_le_pow_left₀ (sq_nonneg _) ((pow_le_pow_left₀ p.le a 2).trans b) 2
  rw [mul_pow] at h
  apply le_of_mul_le_mul_left _ p
  rw [← mul_assoc]
  convert h.trans (mul_le_mul_of_nonneg_right c (sq_nonneg _)) using 1
  ring

/-- Rows may charge several earlier witness blocks. Each block carries
at most B incidences, all at its own price or less. -/
theorem witnessCharge {ι κ : Type*} (s : Finset ι)
    (blocks : Finset κ) (d r f : ι → ℝ) (count : ι → κ → ℝ) (price : κ → ℝ)
    (B : ℝ) (bn : 0 ≤ B) (pn : ∀ j ∈ blocks, 0 ≤ price j)
    (dn : ∀ i, 0 ≤ d i) (rn : ∀ i, 0 ≤ r i) (fn : ∀ i, 0 ≤ f i)
    (row : ∀ i, f i ≤ d i * r i)
    (cover : ∀ i ∈ s, d i ^ 2 ≤ ∑ j ∈ blocks, count i j)
    (charge : ∀ i ∈ s, ∀ j ∈ blocks, count i j * f i ≤ count i j * price j)
    (load : ∀ j ∈ blocks, ∑ i ∈ s, count i j ≤ B) :
    (∑ i ∈ s, f i)^3 ≤ (B * ∑ j ∈ blocks, price j) * (∑ i ∈ s, r i)^2 := by
  have a : (∑ i ∈ s, f i) ≤ ∑ i ∈ s, Real.sqrt (d i * f i) * Real.sqrt (r i) := by
    apply sum_le_sum
    intro i _
    rw [← Real.sqrt_mul (mul_nonneg (dn i) (fn i))]
    apply Real.le_sqrt (fn i) (mul_nonneg (mul_nonneg (dn i) (fn i)) (rn i)) |>.mpr
    nlinarith [mul_le_mul_of_nonneg_right (row i) (fn i)]
  have b := sum_mul_sq_le_sq_mul_sq s (fun i => Real.sqrt (d i * f i)) (fun i => Real.sqrt (r i))
  have df (i) : 0 ≤ d i * f i := mul_nonneg (dn i) (fn i)
  simp only [Real.sq_sqrt (df _), Real.sq_sqrt (rn _)] at b
  have c := sum_mul_sq_le_sq_mul_sq s (fun i => d i * Real.sqrt (f i)) (fun i => Real.sqrt (f i))
  have simp1 (i) : d i * Real.sqrt (f i) * Real.sqrt (f i) = d i * f i := by
    rw [mul_assoc, Real.mul_self_sqrt (fn i)]
  simp only [simp1, mul_pow, Real.sq_sqrt (fn _)] at c
  have bound : (∑ i ∈ s, d i ^ 2 * f i) ≤ B * ∑ j ∈ blocks, price j := by
    calc
      _ ≤ ∑ i ∈ s, ∑ j ∈ blocks, count i j * price j := by
        apply sum_le_sum
        intro i hi
        apply le_trans (mul_le_mul_of_nonneg_right (cover i hi) (fn i))
        rw [sum_mul]
        exact sum_le_sum fun j hj => charge i hi j hj
      _ ≤ _ := by
        rw [sum_comm, mul_sum]
        apply sum_le_sum
        intro j hj
        rw [← sum_mul]
        exact mul_le_mul_of_nonneg_right (load j hj) (pn j hj)
  have e := c.trans (mul_le_mul_of_nonneg_right bound (sum_nonneg fun i _ => fn i))
  rcases (sum_nonneg (s := s) fun i _ => fn i).eq_or_lt with p | p
  · rw [← p]
    simp only [zero_pow, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true]
    exact mul_nonneg (mul_nonneg bn (sum_nonneg pn)) (sq_nonneg _)
  have h := pow_le_pow_left₀ (sq_nonneg _) ((pow_le_pow_left₀ p.le a 2).trans b) 2
  rw [mul_pow] at h
  apply le_of_mul_le_mul_left _ p
  convert h.trans (mul_le_mul_of_nonneg_right e (sq_nonneg _)) using 1 <;> ring
/-- Normalized commutator sizes f are bounded by one and also by
the root incidence count d times the normalized row norm r. -/
theorem peak {ι : Type*} (s : Finset ι) (d r f : ι → ℝ)
    (dn : ∀ i, 0 ≤ d i) (rn : ∀ i, 0 ≤ r i)
    (fn : ∀ i, 0 ≤ f i) (cap : ∀ i, f i ≤ 1) (row : ∀ i, f i ≤ d i * r i) :
    (∑ i ∈ s, f i)^3 ≤ (∑ i ∈ s, d i ^ 2) * (∑ i ∈ s, r i)^2 := by
  have h := witnessCharge s ({()} : Finset Unit) d r f (fun i _ => d i ^ 2)
    (fun _ => 1) (∑ i ∈ s, d i ^ 2) (sum_nonneg fun i _ => sq_nonneg _)
    (by simp) dn rn fn row (by simp)
    (fun i _ _ _ => mul_le_mul_of_nonneg_left (cap i) (sq_nonneg _)) (by simp)
  simpa using h

end QEDCore.ReadSparsity
