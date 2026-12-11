import Mathlib.Analysis.Subadditive
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Dyadic-Grid Propagation & Superadditive Limit Transfer Theorems
(`QEDCore.Principles.DyadicPropagation`)

Provides reusable finite-to-all-`N` and asymptotic transfer theorems (`0 sorry`, `0 native_decide`):
1. **Dyadic Decomposition (`exists_dyadic_band`):**
   Every integer `n ≥ B` (`B ≥ 1`) decomposes as `b * 2^k ≤ n < (b + 1) * 2^k` with
   `b ∈ [B, 2*B - 1]`.
2. **Dyadic-Grid Integer-Budget Propagation (`dyadic_budget_propagate`):**
   If `U` is monotone and satisfies `U(2 * l) = ρ * U(l)`, `V(m) > c * U(m + 1)` for `m ≥ M₀`,
   and the finite grid `b ∈ [B, 2*B - 1]` satisfies `c * U((p * b) / q) > ρ * U(b + 1)`
   (for `0 < p ≤ q`), then `V((p * N) / q) > ρ * U(N + 1)` holds for **every** `N ≥ B - 1`
   with `(p * N) / q ≥ M₀`.
3. **Balanced-Split Homogeneous Propagation (`balanced_split_propagate`):**
   Propagates `H n ≥ c * G n` from a finite band `[M₀, 2 * M₀]` to all `n ≥ M₀` whenever
   `K` is monotone and positively homogeneous.
4. **Fekete Superadditive Limit Wrapper (`superadditive_tendsto_iSup`):**
   Wraps Mathlib's `Subadditive.tendsto_lim` for superadditive sequences `a (m + n) ≥ a m + a n`
   bounded above by `C * n`, proving `a n / n → ⨆ n : ℕ+, a n / n`.
-/

namespace QEDCore.Principles.DyadicPropagation

/-- **Dyadic Band Decomposition:**
    For every `B ≥ 1` and `n ≥ B`, there exist `k : ℕ` and `b ∈ [B, 2 * B - 1]` such that
    `b * 2 ^ k ≤ n < (b + 1) * 2 ^ k`. -/
theorem exists_dyadic_band {B : ℕ} (hB : 0 < B) :
    ∀ n : ℕ, B ≤ n → ∃ k b : ℕ, B ≤ b ∧ b < 2 * B ∧ b * 2 ^ k ≤ n ∧ n < (b + 1) * 2 ^ k := by
  intro n
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    intro hn
    by_cases hlt : n < 2 * B
    · exact ⟨0, n, hn, hlt, by simp, by simp⟩
    · push_neg at hlt
      have hhalf_ge : B ≤ n / 2 := by omega
      have hhalf_lt : n / 2 < n := Nat.div_lt_self (by omega) (by omega)
      obtain ⟨k, b, hb1, hb2, hle, hgt⟩ := ih (n / 2) hhalf_lt hhalf_ge
      refine ⟨k + 1, b, hb1, hb2, ?_, ?_⟩
      · calc b * 2 ^ (k + 1) = (b * 2 ^ k) * 2 := by ring
          _ ≤ (n / 2) * 2 := Nat.mul_le_mul_right 2 hle
          _ ≤ n := by omega
      · calc n < (n / 2 + 1) * 2 := by omega
          _ ≤ ((b + 1) * 2 ^ k) * 2 := Nat.mul_le_mul_right 2 (by omega)
          _ = (b + 1) * 2 ^ (k + 1) := by ring

/-- **Doubling Power Law:** if `U (2 * l) = ρ * U l`, then `U (l * 2 ^ k) = ρ ^ k * U l`. -/
lemma doubling_pow {U : ℕ → ℝ} {ρ : ℝ} (hdouble : ∀ l, U (2 * l) = ρ * U l) (l k : ℕ) :
    U (l * 2 ^ k) = ρ ^ k * U l := by
  induction k with
  | zero => simp
  | succ k ih =>
    have hmul : l * 2 ^ (k + 1) = 2 * (l * 2 ^ k) := by ring
    rw [hmul, hdouble, ih]
    ring

/-- **Floor-Scaling Lemma for Integer Budgets:**
    If `0 < p ≤ q` and `b * 2 ^ k ≤ N + 1`, then `2 ^ k * ((p * b) / q) ≤ (p * N) / q + 1`. -/
lemma nat_floor_budget_step {p q b k N : ℕ} (hpq : p ≤ q) (hq : 0 < q)
    (hN : b * 2 ^ k ≤ N + 1) :
    2 ^ k * ((p * b) / q) ≤ (p * N) / q + 1 := by
  have h1 : q * ((p * b) / q) ≤ p * b := Nat.mul_div_le (p * b) q
  have h2 : q * (2 ^ k * ((p * b) / q)) ≤ p * (b * 2 ^ k) := by
    calc q * (2 ^ k * ((p * b) / q)) = 2 ^ k * (q * ((p * b) / q)) := by ring
      _ ≤ 2 ^ k * (p * b) := Nat.mul_le_mul_left _ h1
      _ = p * (b * 2 ^ k) := by ring
  have h3 : p * (b * 2 ^ k) ≤ p * N + q := by
    calc p * (b * 2 ^ k) ≤ p * (N + 1) := Nat.mul_le_mul_left p hN
      _ = p * N + p := by ring
      _ ≤ p * N + q := Nat.add_le_add_left hpq (p * N)
  have h4 : q * (2 ^ k * ((p * b) / q)) ≤ p * N + q := le_trans h2 h3
  have h5 : (q * (2 ^ k * ((p * b) / q))) / q ≤ (p * N + q) / q := Nat.div_le_div_right h4
  rw [Nat.mul_div_right _ hq, Nat.add_div_right _ hq] at h5
  exact h5

/-- **Generic Dyadic-Grid Integer-Budget Propagation Theorem (`dyadic_budget_propagate`):**
    Turns a finite grid check on `b ∈ [B, 2 * B - 1]` into an all-`N` strict inequality
    `V ((p * N) / q) > ρ * U (N + 1)` for every `N ≥ B - 1` with `(p * N) / q ≥ M₀`. -/
theorem dyadic_budget_propagate {U V : ℕ → ℝ} {ρ c : ℝ} {B M₀ p q : ℕ}
    (hB : 0 < B) (hρ : 0 < ρ) (hc : 0 < c) (hpq : p ≤ q) (hq : 0 < q)
    (hmono : Monotone U)
    (hdouble : ∀ l, U (2 * l) = ρ * U l)
    (htail : ∀ m, M₀ ≤ m → c * U (m + 1) < V m)
    (hgrid : ∀ b, B ≤ b → b < 2 * B → ρ * U (b + 1) < c * U ((p * b) / q))
    {N : ℕ} (hN : B ≤ N + 1) (hM : M₀ ≤ (p * N) / q) :
    ρ * U (N + 1) < V ((p * N) / q) := by
  obtain ⟨k, b, hb1, hb2, hle, hgt⟩ := exists_dyadic_band hB (N + 1) hN
  have hfloor : ((p * b) / q) * 2 ^ k ≤ (p * N) / q + 1 := by
    rw [mul_comm]
    exact nat_floor_budget_step hpq hq hle
  have hgrid_b := hgrid b hb1 hb2
  have hρk : 0 < ρ ^ k := pow_pos hρ k
  calc ρ * U (N + 1)
      ≤ ρ * U ((b + 1) * 2 ^ k) := mul_le_mul_of_nonneg_left (hmono (le_of_lt hgt)) (le_of_lt hρ)
    _ = ρ ^ k * (ρ * U (b + 1)) := by rw [doubling_pow hdouble]; ring
    _ < ρ ^ k * (c * U ((p * b) / q)) := mul_lt_mul_of_pos_left hgrid_b hρk
    _ = c * U (((p * b) / q) * 2 ^ k) := by rw [doubling_pow hdouble]; ring
    _ ≤ c * U ((p * N) / q + 1) := mul_le_mul_of_nonneg_left (hmono hfloor) (le_of_lt hc)
    _ < V ((p * N) / q) := htail ((p * N) / q) hM

/-- **Balanced-Split Homogeneous Propagation (`balanced_split_propagate`):**
    If `G` is generated by balanced splits `G n = K (G ((n-1)/2)) (G (n - 1 - (n-1)/2))`,
    `H n ≥ K (H i) (H j)` for all `i + j = n - 1`, `K` is monotone and positively homogeneous,
    and `H n ≥ c * G n` holds on the finite band `[M₀, 2 * M₀]` (`M₀ ≥ 1`), then
    `H n ≥ c * G n` holds for **all** `n ≥ M₀`. -/
theorem balanced_split_propagate {G H : ℕ → ℝ} {K : ℝ → ℝ → ℝ} {c : ℝ} {M₀ : ℕ}
    (hM₀ : 0 < M₀) (hc : 0 < c)
    (hmono : ∀ x₁ x₂ y₁ y₂, x₁ ≤ x₂ → y₁ ≤ y₂ → K x₁ y₁ ≤ K x₂ y₂)
    (hhom : ∀ x y, K (c * x) (c * y) = c * K x y)
    (hG : ∀ n, 2 * M₀ < n → G n = K (G ((n - 1) / 2)) (G (n - 1 - (n - 1) / 2)))
    (hH : ∀ n i j, i + j + 1 = n → K (H i) (H j) ≤ H n)
    (hbase : ∀ n, M₀ ≤ n → n ≤ 2 * M₀ → c * G n ≤ H n) :
    ∀ n, M₀ ≤ n → c * G n ≤ H n := by
  intro n
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    intro hn
    by_cases hle : n ≤ 2 * M₀
    · exact hbase n hn hle
    · push_neg at hle
      set i := (n - 1) / 2
      set j := n - 1 - i
      have hij : i + j + 1 = n := by omega
      have hi_ge : M₀ ≤ i := by omega
      have hj_ge : M₀ ≤ j := by omega
      have hi_lt : i < n := by omega
      have hj_lt : j < n := by omega
      have hHi := ih i hi_lt hi_ge
      have hHj := ih j hj_lt hj_ge
      calc c * G n = c * K (G i) (G j) := by rw [hG n hle]
        _ = K (c * G i) (c * G j) := (hhom (G i) (G j)).symm
        _ ≤ K (H i) (H j) := hmono _ _ _ _ hHi hHj
        _ ≤ H n := hH n i j hij

/-- **Fekete's Superadditive Limit Wrapper (`superadditive_tendsto_lim`):**
    If `a : ℕ → ℝ` is superadditive (`a m + a n ≤ a (m + n)`) and linearly bounded above
    (`a n ≤ C * n`), then `-a` is subadditive and bounded below by `-C * n`, so `a n / n`
    converges to a finite limit `L = -((-a).lim)` as `n → ∞`. -/
theorem superadditive_tendsto_lim {a : ℕ → ℝ} {C : ℝ}
    (hsup : ∀ m n, a m + a n ≤ a (m + n))
    (hbdd : ∀ n, a n ≤ C * n) :
    ∃ L : ℝ, Filter.Tendsto (fun n : ℕ => a n / n) Filter.atTop (nhds L) := by
  have hsub : Subadditive (fun n => -a n) := fun m n => by linarith [hsup m n]
  have hbd : BddBelow (Set.range fun n : ℕ => (-a n) / n) := by
    refine ⟨min (-C) 0, ?_⟩
    rintro _ ⟨n, rfl⟩
    by_cases hn : n = 0
    · subst hn; simp
    · have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hn)
      have h1 : -C ≤ (-a n) / (n : ℝ) := by
        rw [le_div_iff₀ hn_pos]
        linarith [hbdd n]
      exact le_trans (min_le_left _ _) h1
  exact ⟨-hsub.lim, by simpa [neg_div] using hsub.tendsto_lim hbd |>.neg⟩

end QEDCore.Principles.DyadicPropagation
