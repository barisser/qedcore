import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Pure-Integer Cholesky + Diagonal-Dominance Matrix-Gram SOS Certificate Kernel (`IntGramCert`)

High-throughput, zero-trust pure Lean 4 kernel (`decide`) verifier for large multivariate
Sum-of-Squares (SOS) certificates (ZERO `sorry`, ZERO `native_decide`, ZERO `Nat.gcd`!):

1. **Packed Base-16 Monomials (`Mono16 := Nat`):**
   Up to `n` variables with individual degree `< 8` (product degree `< 16`) pack into a single
   `Nat` (`code = ∑_i e_i * 16^i`). Monomial multiplication is `Nat.add` (zero carry whenever
   `digitsLt 8 n`), and monomial comparison is `Nat.ble`.
2. **Pure-Integer Polynomials (`PolyZ := List (Nat × Int)`):**
   Normalized in `O(N log N)` via structural-fuel bottom-up merge sort (`normalizeZ`), with
   exact symbolic Lie derivatives (`lieDerivZ`) proven equal to `HasDerivAt` along trajectories.
3. **Lower-Triangular Cholesky + Upper-Triangular Diagonal-Dominance Gram Blocks (`GramBlockZ`):**
   Certifies `z^T Q z ≥ 0` by factoring `Q = C C^T + R` in `ℤ^{m × m}` where:
   - `z^T (C C^T) z = ∑_k (∑_i C_{i,k} z_i)^2 ≥ 0`,
   - `R` is diagonally dominant (`R_{ii} ≥ ∑_{j ≠ i} |R_{ij}|`), verified in a single
     index-free sequential `List` sweep (`checkDDHi`) with `O(m^2 / 2)` steps!
-/

namespace MFE9Stability.IntGramCert

/-! ## Section 1: Packed Base-16 Monomials & No-Carry Multiplication -/

/-- Check that `c` has at most `n` base-16 digits and every digit is `< bound`. -/
def digitsLt (bound : Nat) : Nat → Nat → Bool
  | 0, c => c == 0
  | n + 1, c => decide (c % 16 < bound) && digitsLt bound n (c / 16)

/-- Evaluate packed base-16 monomial `c` starting at variable index `i` for `n` variables. -/
noncomputable def evalMono16Aux (xs : Nat → ℝ) (i : Nat) : Nat → Nat → ℝ
  | 0, _ => 1
  | n + 1, c => (xs i) ^ (c % 16) * evalMono16Aux xs (i + 1) n (c / 16)

/-- Evaluate packed base-16 monomial `c` on variables `xs 0, ..., xs (n - 1)`. -/
noncomputable def evalMono16 (n : Nat) (xs : Nat → ℝ) (c : Nat) : ℝ :=
  evalMono16Aux xs 0 n c

theorem evalMono16Aux_add (xs : Nat → ℝ) (i n c1 c2 : Nat)
    (h1 : digitsLt 8 n c1 = true) (h2 : digitsLt 8 n c2 = true) :
    evalMono16Aux xs i n (c1 + c2) = evalMono16Aux xs i n c1 * evalMono16Aux xs i n c2 := by
  induction n generalizing i c1 c2 with
  | zero =>
    simp [evalMono16Aux]
  | succ n ih =>
    simp only [digitsLt, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
    have hmod : (c1 + c2) % 16 = c1 % 16 + c2 % 16 := by omega
    have hdiv : (c1 + c2) / 16 = c1 / 16 + c2 / 16 := by omega
    simp only [evalMono16Aux, hmod, hdiv, pow_add, ih (i + 1) (c1 / 16) (c2 / 16) h1.2 h2.2]
    ring

theorem evalMono16_add (n : Nat) (xs : Nat → ℝ) (c1 c2 : Nat)
    (h1 : digitsLt 8 n c1 = true) (h2 : digitsLt 8 n c2 = true) :
    evalMono16 n xs (c1 + c2) = evalMono16 n xs c1 * evalMono16 n xs c2 :=
  evalMono16Aux_add xs 0 n c1 c2 h1 h2

theorem evalMono16Aux_split (xs : Nat → ℝ) (start a b c : Nat) :
    evalMono16Aux xs start (a + b) c =
      evalMono16Aux xs start a c * evalMono16Aux xs (start + a) b (c / 16 ^ a) := by
  induction a generalizing start c with
  | zero =>
    simp [evalMono16Aux]
  | succ a ih =>
    have hadd : a + 1 + b = (a + b) + 1 := by omega
    have hpow : 16 ^ (a + 1) = 16 * 16 ^ a := by ring
    have hidx : start + 1 + a = start + (a + 1) := by omega
    rw [hadd, evalMono16Aux, evalMono16Aux, ih (start + 1) (c / 16)]
    rw [hidx, Nat.div_div_eq_div_mul, ← hpow]
    ring

theorem evalMono16Aux_mod_eq (xs : Nat → ℝ) (start a c1 c2 : Nat)
    (h : c1 % 16 ^ a = c2 % 16 ^ a) :
    evalMono16Aux xs start a c1 = evalMono16Aux xs start a c2 := by
  induction a generalizing start c1 c2 with
  | zero => simp [evalMono16Aux]
  | succ a ih =>
    have hpow : 16 ^ (a + 1) = 16 * 16 ^ a := by ring
    have hmod16 : c1 % 16 = c2 % 16 := by
      have h1 : (c1 % (16 * 16 ^ a)) % 16 = c1 % 16 := Nat.mod_mul_right_mod c1 16 (16 ^ a)
      have h2 : (c2 % (16 * 16 ^ a)) % 16 = c2 % 16 := Nat.mod_mul_right_mod c2 16 (16 ^ a)
      rw [hpow] at h
      rw [← h1, h, h2]
    have hdivmod : (c1 / 16) % 16 ^ a = (c2 / 16) % 16 ^ a := by
      rw [hpow] at h
      have h1 : c1 % (16 * 16 ^ a) = c1 % 16 + 16 * ((c1 / 16) % 16 ^ a) := by rw [Nat.mod_mul]
      have h2 : c2 % (16 * 16 ^ a) = c2 % 16 + 16 * ((c2 / 16) % 16 ^ a) := by rw [Nat.mod_mul]
      omega
    simp only [evalMono16Aux, hmod16, ih (start + 1) (c1 / 16) (c2 / 16) hdivmod]

/-! ## Section 2: Pure-Integer Polynomials (`PolyZ`) & Bottom-Up Merge Normalization -/

abbrev PolyZ := List (Nat × Int)

noncomputable def evalPolyZ (n : Nat) (xs : Nat → ℝ) : PolyZ → ℝ
  | [] => 0
  | (c, coeff) :: rest => (coeff : ℝ) * evalMono16 n xs c + evalPolyZ n xs rest

theorem evalPolyZ_append (n : Nat) (xs : Nat → ℝ) (a b : PolyZ) :
    evalPolyZ n xs (a ++ b) = evalPolyZ n xs a + evalPolyZ n xs b := by
  induction a with
  | nil => simp [evalPolyZ]
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    simp [evalPolyZ, ih]
    ring

def negPolyZ (p : PolyZ) : PolyZ :=
  p.map (fun (c, v) => (c, -v))

theorem evalPolyZ_negPolyZ (n : Nat) (xs : Nat → ℝ) (p : PolyZ) :
    evalPolyZ n xs (negPolyZ p) = -(evalPolyZ n xs p) := by
  induction p with
  | nil => simp [negPolyZ, evalPolyZ]
  | cons hd tl ih =>
    rcases hd with ⟨c, v⟩
    unfold negPolyZ at ih ⊢
    simp only [List.map_cons, evalPolyZ, ih, Int.cast_neg]
    ring

def scalePolyZ (s : Int) (p : PolyZ) : PolyZ :=
  if s == 0 then [] else p.map (fun (c, v) => (c, s * v))

theorem evalPolyZ_scalePolyZ (n : Nat) (xs : Nat → ℝ) (s : Int) (p : PolyZ) :
    evalPolyZ n xs (scalePolyZ s p) = (s : ℝ) * evalPolyZ n xs p := by
  unfold scalePolyZ
  by_cases hs : s = 0
  · subst hs; simp [evalPolyZ]
  · have hsb : (s == 0) = false := beq_false_of_ne hs
    simp only [hsb, Bool.false_eq_true, ↓reduceIte]
    induction p with
    | nil => simp [evalPolyZ]
    | cons hd tl ih =>
      rcases hd with ⟨c, v⟩
      simp [evalPolyZ, ih]
      ring

/-- Structurally-recursive fuel merge of two `Nat`-sorted `PolyZ` lists, combining equal keys
    and dropping zero sums. Zero `WellFounded.fix`, so pure Lean 4 kernel `decide` reduces it
    directly at full speed! -/
def mergePolyZAux : Nat → PolyZ → PolyZ → PolyZ
  | 0, xs, ys => xs ++ ys
  | _ + 1, [], ys => ys
  | _ + 1, xs, [] => xs
  | fuel + 1, (k1, v1) :: xs, (k2, v2) :: ys =>
    if k1 < k2 then
      (k1, v1) :: mergePolyZAux fuel xs ((k2, v2) :: ys)
    else if k2 < k1 then
      (k2, v2) :: mergePolyZAux fuel ((k1, v1) :: xs) ys
    else
      let s := v1 + v2
      if s == 0 then mergePolyZAux fuel xs ys
      else (k1, s) :: mergePolyZAux fuel xs ys

def mergePolyZ (a b : PolyZ) : PolyZ :=
  mergePolyZAux (a.length + b.length) a b

theorem evalPolyZ_mergePolyZAux (n : Nat) (xs : Nat → ℝ) (fuel : Nat) (a b : PolyZ) :
    evalPolyZ n xs (mergePolyZAux fuel a b) = evalPolyZ n xs a + evalPolyZ n xs b := by
  induction fuel generalizing a b with
  | zero =>
    simp [mergePolyZAux, evalPolyZ_append]
  | succ f ih =>
    cases a with
    | nil => simp [mergePolyZAux, evalPolyZ]
    | cons hd1 xs' =>
      cases b with
      | nil => simp [mergePolyZAux, evalPolyZ]
      | cons hd2 ys' =>
        rcases hd1 with ⟨k1, v1⟩
        rcases hd2 with ⟨k2, v2⟩
        simp only [mergePolyZAux]
        by_cases h1 : k1 < k2
        · simp only [h1, ↓reduceIte, evalPolyZ, ih xs' ((k2, v2) :: ys')]
          ring
        · by_cases h2 : k2 < k1
          · simp only [h1, h2, ↓reduceIte, evalPolyZ, ih ((k1, v1) :: xs') ys']
            ring
          · have hk : k1 = k2 := by omega
            subst hk
            simp only [h1, ↓reduceIte]
            by_cases hz : v1 + v2 = 0
            · have hzb : (v1 + v2 == 0) = true := beq_iff_eq.mpr hz
              have hvR : (v1 : ℝ) + (v2 : ℝ) = 0 := by exact_mod_cast hz
              simp only [hzb, ↓reduceIte, ih xs' ys', evalPolyZ]
              calc evalPolyZ n xs xs' + evalPolyZ n xs ys'
                  = ((v1 : ℝ) + (v2 : ℝ)) * evalMono16 n xs k1 + evalPolyZ n xs xs' + evalPolyZ n xs ys' := by
                      rw [hvR]; ring
                _ = (v1 : ℝ) * evalMono16 n xs k1 + evalPolyZ n xs xs' +
                    ((v2 : ℝ) * evalMono16 n xs k1 + evalPolyZ n xs ys') := by ring
            · have hzb : (v1 + v2 == 0) = false := beq_false_of_ne hz
              simp only [hzb, Bool.false_eq_true, ↓reduceIte, evalPolyZ, ih xs' ys', Int.cast_add]
              ring

theorem evalPolyZ_mergePolyZ (n : Nat) (xs : Nat → ℝ) (a b : PolyZ) :
    evalPolyZ n xs (mergePolyZ a b) = evalPolyZ n xs a + evalPolyZ n xs b :=
  evalPolyZ_mergePolyZAux n xs (a.length + b.length) a b

/-- Pairwise merge pass for bottom-up merge sort. -/
def mergePairs : List PolyZ → List PolyZ
  | [] => []
  | [p] => [p]
  | p1 :: p2 :: rest => mergePolyZ p1 p2 :: mergePairs rest

noncomputable def evalPolyZList (n : Nat) (xs : Nat → ℝ) : List PolyZ → ℝ
  | [] => 0
  | p :: ps => evalPolyZ n xs p + evalPolyZList n xs ps

theorem evalPolyZList_mergePairs (n : Nat) (xs : Nat → ℝ) (ps : List PolyZ) :
    evalPolyZList n xs (mergePairs ps) = evalPolyZList n xs ps := by
  fun_induction mergePairs ps with
  | case1 => rfl
  | case2 p => rfl
  | case3 p1 p2 rest ih =>
    simp only [evalPolyZList, evalPolyZ_mergePolyZ, ih]
    ring

/-- Structural-fuel bottom-up merge all (reduces in Lean 4 kernel with zero WF overhead). -/
def mergeAll : Nat → List PolyZ → PolyZ
  | 0, ps => ps.foldl mergePolyZ []
  | _ + 1, [] => []
  | _ + 1, [p] => p
  | fuel + 1, ps => mergeAll fuel (mergePairs ps)

theorem evalPolyZ_foldl_merge (n : Nat) (xs : Nat → ℝ) (acc : PolyZ) (ps : List PolyZ) :
    evalPolyZ n xs (ps.foldl mergePolyZ acc) = evalPolyZ n xs acc + evalPolyZList n xs ps := by
  induction ps generalizing acc with
  | nil => simp [evalPolyZList]
  | cons p ps ih =>
    simp only [List.foldl_cons, ih, evalPolyZ_mergePolyZ, evalPolyZList]
    ring

theorem evalPolyZ_mergeAll (n : Nat) (xs : Nat → ℝ) (fuel : Nat) (ps : List PolyZ) :
    evalPolyZ n xs (mergeAll fuel ps) = evalPolyZList n xs ps := by
  induction fuel generalizing ps with
  | zero =>
    simp only [mergeAll, evalPolyZ_foldl_merge, evalPolyZ, zero_add]
  | succ f ih =>
    cases ps with
    | nil => simp [mergeAll, evalPolyZ, evalPolyZList]
    | cons p rest =>
      cases rest with
      | nil => simp [mergeAll, evalPolyZList]
      | cons p2 rest2 =>
        simp only [mergeAll, ih, evalPolyZList_mergePairs]

def toSingletons : PolyZ → List PolyZ
  | [] => []
  | (k, v) :: rest =>
    if v == 0 then toSingletons rest
    else [(k, v)] :: toSingletons rest

theorem evalPolyZList_toSingletons (n : Nat) (xs : Nat → ℝ) (p : PolyZ) :
    evalPolyZList n xs (toSingletons p) = evalPolyZ n xs p := by
  induction p with
  | nil => simp [toSingletons, evalPolyZList, evalPolyZ]
  | cons hd tl ih =>
    rcases hd with ⟨k, v⟩
    simp only [toSingletons]
    by_cases hv : v = 0
    · subst hv; simp [evalPolyZ, ih]
    · have hvb : (v == 0) = false := beq_false_of_ne hv
      simp only [hvb, Bool.false_eq_true, ↓reduceIte, evalPolyZList, evalPolyZ, ih]
      ring

/-- Fast `O(N log N)` pure-integer canonical polynomial normalizer. -/
def normalizeZ (p : PolyZ) : PolyZ :=
  mergeAll 24 (toSingletons p)

theorem evalPolyZ_normalizeZ (n : Nat) (xs : Nat → ℝ) (p : PolyZ) :
    evalPolyZ n xs (normalizeZ p) = evalPolyZ n xs p := by
  unfold normalizeZ
  rw [evalPolyZ_mergeAll, evalPolyZList_toSingletons]

/-! ## Section 3: Exact Symbolic Product & Lie Derivative for `PolyZ` -/

/-- All monomials in `p` have base-16 digits `< bound` across `n` variables. -/
def polyDigitsLt (bound n : Nat) (p : PolyZ) : Bool :=
  p.all (fun (c, _) => digitsLt bound n c)

/-- Multiply two `PolyZ` polynomials (no carry when both satisfy `polyDigitsLt 8 n`). -/
def mulPolyZRaw (p q : PolyZ) : PolyZ :=
  p.foldl (fun acc (c1, v1) =>
    q.foldl (fun a2 (c2, v2) =>
      let v := v1 * v2
      if v == 0 then a2 else (c1 + c2, v) :: a2) acc) []

theorem evalPolyZ_mulPolyZRaw (n : Nat) (xs : Nat → ℝ) (p q : PolyZ)
    (hp : polyDigitsLt 8 n p = true) (hq : polyDigitsLt 8 n q = true) :
    evalPolyZ n xs (mulPolyZRaw p q) = evalPolyZ n xs p * evalPolyZ n xs q := by
  unfold mulPolyZRaw
  have hinner : ∀ (l a : PolyZ) (c1 : Nat) (v1 : Int),
      digitsLt 8 n c1 = true →
      polyDigitsLt 8 n l = true →
      evalPolyZ n xs (l.foldl (fun a2 (t : Nat × Int) =>
        let v := v1 * t.2
        if v == 0 then a2 else (c1 + t.1, v) :: a2) a) =
      evalPolyZ n xs a + (v1 : ℝ) * evalMono16 n xs c1 * evalPolyZ n xs l := by
    intro l
    induction l with
    | nil => intro a c1 v1 _ _; simp [evalPolyZ]
    | cons hd tl ih =>
      intro a c1 v1 hc1 hl
      rcases hd with ⟨c2, v2⟩
      simp only [polyDigitsLt, List.all_cons, Bool.and_eq_true] at hl
      simp only [List.foldl_cons]
      by_cases hv : v1 * v2 = 0
      · have hvb : (v1 * v2 == 0) = true := beq_iff_eq.mpr hv
        simp only [hvb, ↓reduceIte, ih a c1 v1 hc1 hl.2, evalPolyZ]
        have hvR : (v1 : ℝ) * (v2 : ℝ) = 0 := by exact_mod_cast hv
        calc evalPolyZ n xs a + (v1 : ℝ) * evalMono16 n xs c1 * evalPolyZ n xs tl
            = evalPolyZ n xs a + ((v1 : ℝ) * (v2 : ℝ)) * evalMono16 n xs c1 * evalMono16 n xs c2 +
              (v1 : ℝ) * evalMono16 n xs c1 * evalPolyZ n xs tl := by rw [hvR]; ring
          _ = evalPolyZ n xs a + (v1 : ℝ) * evalMono16 n xs c1 *
              ((v2 : ℝ) * evalMono16 n xs c2 + evalPolyZ n xs tl) := by ring
      · have hvb : (v1 * v2 == 0) = false := beq_false_of_ne hv
        simp only [hvb, Bool.false_eq_true, ↓reduceIte, ih _ c1 v1 hc1 hl.2, evalPolyZ,
          evalMono16_add n xs c1 c2 hc1 hl.1, Int.cast_mul]
        ring
  have houter : ∀ (l a : PolyZ),
      polyDigitsLt 8 n l = true →
      evalPolyZ n xs (l.foldl (fun acc (t : Nat × Int) =>
        q.foldl (fun a2 (t2 : Nat × Int) =>
          let v := t.2 * t2.2
          if v == 0 then a2 else (t.1 + t2.1, v) :: a2) acc) a) =
      evalPolyZ n xs a + evalPolyZ n xs l * evalPolyZ n xs q := by
    intro l
    induction l with
    | nil => intro a _; simp [evalPolyZ]
    | cons hd tl ih =>
      intro a hl
      rcases hd with ⟨c1, v1⟩
      simp only [polyDigitsLt, List.all_cons, Bool.and_eq_true] at hl
      simp only [List.foldl_cons, ih _ hl.2, hinner q a c1 v1 hl.1 hq, evalPolyZ]
      ring
  simpa [evalPolyZ] using houter p [] hp

private theorem sub_pow16_mod (c k : Nat) (hk : 1 ≤ (c / (16 ^ (k + 1))) % 16) :
    (c - 16 ^ (k + 1)) % 16 = c % 16 := by
  have h16 : 16 ^ (k + 1) = 16 * 16 ^ k := by ring
  have hle : 16 ^ (k + 1) ≤ c := by
    have hpos : 1 ≤ c / 16 ^ (k + 1) := le_trans hk (Nat.mod_le _ _)
    have hpow_pos : 0 < 16 ^ (k + 1) := by positivity
    simpa using (Nat.le_div_iff_mul_le hpow_pos).mp hpos
  have hdiv16 : 16 ∣ 16 ^ (k + 1) := by rw [h16]; exact Nat.dvd_mul_right 16 _
  rcases hdiv16 with ⟨m, hm⟩
  have hsub : c - 16 * m + 16 * m = c := Nat.sub_add_cancel (hm ▸ hle)
  rw [hm]
  omega

private theorem sub_pow16_div (c k : Nat) (hk : 1 ≤ (c / (16 ^ (k + 1))) % 16) :
    (c - 16 ^ (k + 1)) / 16 = c / 16 - 16 ^ k := by
  have h16 : 16 ^ (k + 1) = 16 * 16 ^ k := by ring
  have hle : 16 ^ (k + 1) ≤ c := by
    have hpos : 1 ≤ c / 16 ^ (k + 1) := le_trans hk (Nat.mod_le _ _)
    have hpow_pos : 0 < 16 ^ (k + 1) := by positivity
    simpa using (Nat.le_div_iff_mul_le hpow_pos).mp hpos
  rw [h16] at hle ⊢
  omega

private theorem digitsLt_sub_pow16 (bound n k c : Nat)
    (hc : digitsLt bound n c = true) (hk : k < n) (he : 1 ≤ (c / 16 ^ k) % 16) :
    digitsLt bound n (c - 16 ^ k) = true := by
  induction n generalizing k c with
  | zero => omega
  | succ n ih =>
    simp only [digitsLt, Bool.and_eq_true, decide_eq_true_eq] at hc ⊢
    cases k with
    | zero =>
      simp only [pow_zero, Nat.div_one] at he ⊢
      have hmod : (c - 1) % 16 = c % 16 - 1 := by omega
      have hdiv : (c - 1) / 16 = c / 16 := by omega
      rw [hmod, hdiv]
      exact ⟨by omega, hc.2⟩
    | succ k' =>
      have hk' : k' < n := by omega
      have hpow_eq : 16 ^ (k' + 1) = 16 * 16 ^ k' := by ring
      have he' : 1 ≤ ((c / 16) / 16 ^ k') % 16 := by
        rwa [Nat.div_div_eq_div_mul, ← hpow_eq]
      rw [sub_pow16_mod c k' he, sub_pow16_div c k' he]
      exact ⟨hc.1, ih k' (c / 16) hc.2 hk' he'⟩

/-- Evaluate the directional derivative of monomial `c` along velocity `v : Nat → ℝ`
    over variables `i, ..., i + n - 1`. -/
noncomputable def evalMonoDerivAux (xs v : Nat → ℝ) (i : Nat) : Nat → Nat → ℝ
  | 0, _ => 0
  | n + 1, c =>
    let e := c % 16
    let headTerm := if e = 0 then 0 else (e : ℝ) * evalMono16Aux xs i (n + 1) (c - 1) * v i
    headTerm + (xs i) ^ e * evalMonoDerivAux xs v (i + 1) n (c / 16)

theorem hasDerivAt_evalMono16Aux (γ : ℝ → Nat → ℝ) (v : Nat → ℝ) (t : ℝ) (i n c : Nat)
    (hγ : ∀ k, i ≤ k → k < i + n → HasDerivAt (fun τ => γ τ k) (v k) t) :
    HasDerivAt (fun τ => evalMono16Aux (γ τ) i n c) (evalMonoDerivAux (γ t) v i n c) t := by
  induction n generalizing i c with
  | zero =>
    simpa [evalMono16Aux, evalMonoDerivAux] using hasDerivAt_const t (1 : ℝ)
  | succ n ih =>
    have hi : HasDerivAt (fun τ => γ τ i) (v i) t := hγ i (le_refl i) (by omega)
    have hrest : HasDerivAt (fun τ => evalMono16Aux (γ τ) (i + 1) n (c / 16))
        (evalMonoDerivAux (γ t) v (i + 1) n (c / 16)) t :=
      ih (i + 1) (c / 16) (fun k hk1 hk2 => hγ k (by omega) (by omega))
    have hpow := hi.pow (c % 16)
    have hprod := hpow.mul hrest
    convert hprod using 1
    · funext τ; rfl
    · simp only [evalMonoDerivAux, Pi.pow_apply]
      by_cases he : c % 16 = 0
      · simp [he]
      · have hge : 1 ≤ c % 16 := Nat.pos_of_ne_zero he
        have hmod : (c - 1) % 16 = c % 16 - 1 := by omega
        have hdiv : (c - 1) / 16 = c / 16 := by omega
        simp only [he, ↓reduceIte, evalMono16Aux, hmod, hdiv]
        ring

/-- Symbolic Lie derivative of a single monomial `(c, coeff)` along `F : List PolyZ`
    over variables `i, ..., i + m - 1`, using `p16 = 16^i`. -/
def lieDerivMonoShift (F : List PolyZ) (i p16 : Nat) : Nat → Nat → Int → PolyZ
  | 0, _, _ => []
  | m + 1, c, coeff =>
    let e := (c / p16) % 16
    let headPoly : PolyZ :=
      if e == 0 then []
      else
        (F.getD i []).filterMap (fun x =>
          if coeff * (e : Int) * x.2 == 0 then none else some (c - p16 + x.1, coeff * (e : Int) * x.2))
    headPoly ++ lieDerivMonoShift F (i + 1) (p16 * 16) m c coeff

/-- Symbolic Lie derivative of `p : PolyZ` along `F : List PolyZ` over `n` variables. -/
def lieDerivZ (n : Nat) (F : List PolyZ) (p : PolyZ) : PolyZ :=
  p.foldl (fun acc (c, coeff) => lieDerivMonoShift F 0 1 n c coeff ++ acc) []

private theorem evalPolyZ_filterMap_mul (N : Nat) (xs : Nat → ℝ) (base : Nat) (scale : Int)
    (l : PolyZ) (hbase : digitsLt 8 N base = true) (hl : polyDigitsLt 8 N l = true) :
    evalPolyZ N xs (l.filterMap (fun x =>
      if scale * x.2 == 0 then none else some (base + x.1, scale * x.2))) =
    (scale : ℝ) * evalMono16 N xs base * evalPolyZ N xs l := by
  induction l with
  | nil => simp [evalPolyZ]
  | cons hd tl ih =>
    rcases hd with ⟨fc, fv⟩
    simp only [polyDigitsLt, List.all_cons, Bool.and_eq_true] at hl
    simp only [List.filterMap_cons]
    by_cases hw : scale * fv = 0
    · have hwb : (scale * fv == 0) = true := beq_iff_eq.mpr hw
      simp only [hwb, ↓reduceIte, ih hl.2, evalPolyZ]
      have hwR : (scale : ℝ) * (fv : ℝ) = 0 := by exact_mod_cast hw
      calc (scale : ℝ) * evalMono16 N xs base * evalPolyZ N xs tl
          = ((scale : ℝ) * (fv : ℝ)) * evalMono16 N xs base * evalMono16 N xs fc +
            (scale : ℝ) * evalMono16 N xs base * evalPolyZ N xs tl := by rw [hwR]; ring
        _ = (scale : ℝ) * evalMono16 N xs base *
            ((fv : ℝ) * evalMono16 N xs fc + evalPolyZ N xs tl) := by ring
    · have hwb : (scale * fv == 0) = false := beq_false_of_ne hw
      simp only [hwb, Bool.false_eq_true, ↓reduceIte, evalPolyZ, ih hl.2,
        evalMono16_add N xs base fc hbase hl.1, Int.cast_mul]
      ring

private theorem polyDigitsLt_getD (N : Nat) (F : List PolyZ) (i : Nat)
    (hF : F.all (polyDigitsLt 8 N) = true) :
    polyDigitsLt 8 N (F.getD i []) = true := by
  induction F generalizing i with
  | nil => simp [polyDigitsLt]
  | cons hd tl ih =>
    simp only [List.all_cons, Bool.and_eq_true] at hF
    cases i with
    | zero => simpa using hF.1
    | succ i' => simpa using ih i' hF.2

private theorem evalPolyZ_lieDerivMonoShift (N : Nat) (F : List PolyZ) (xs : Nat → ℝ)
    (hF : F.all (polyDigitsLt 8 N) = true)
    (i m c : Nat) (coeff : Int)
    (hN : i + m = N) (hc : digitsLt 8 N c = true) :
    evalPolyZ N xs (lieDerivMonoShift F i (16 ^ i) m c coeff) =
      (coeff : ℝ) * evalMono16Aux xs 0 i c *
        evalMonoDerivAux xs (fun k => evalPolyZ N xs (F.getD k [])) i m (c / 16 ^ i) := by
  induction m generalizing i with
  | zero =>
    simp [lieDerivMonoShift, evalPolyZ, evalMonoDerivAux]
  | succ m ih =>
    have hi_lt : i < N := by omega
    have hpow_succ : 16 ^ i * 16 = 16 ^ (i + 1) := by ring
    have hN' : (i + 1) + m = N := by omega
    simp only [lieDerivMonoShift, evalPolyZ_append, hpow_succ, ih (i + 1) hN', evalMonoDerivAux]
    have htail_split : evalMono16Aux xs 0 (i + 1) c =
        evalMono16Aux xs 0 i c * (xs i) ^ ((c / 16 ^ i) % 16) := by
      have h1 := evalMono16Aux_split xs 0 i 1 c
      simpa [evalMono16Aux] using h1
    have hdiv_step : c / 16 ^ (i + 1) = (c / 16 ^ i) / 16 := by
      rw [Nat.div_div_eq_div_mul, ← hpow_succ]
    rw [htail_split, hdiv_step]
    by_cases he : (c / 16 ^ i) % 16 = 0
    · simp [he, evalPolyZ]
    · have heb : ((c / 16 ^ i) % 16 == 0) = false := beq_false_of_ne he
      have hge : 1 ≤ (c / 16 ^ i) % 16 := Nat.pos_of_ne_zero he
      have hbase_lt : digitsLt 8 N (c - 16 ^ i) = true := digitsLt_sub_pow16 8 N i c hc hi_lt hge
      have hFi : polyDigitsLt 8 N (F.getD i []) = true := polyDigitsLt_getD N F i hF
      simp only [heb, Bool.false_eq_true, ↓reduceIte, he]
      have hfm := evalPolyZ_filterMap_mul N xs (c - 16 ^ i) (coeff * (((c / 16 ^ i) % 16 : Nat) : Int))
        (F.getD i []) hbase_lt hFi
      rw [hfm]
      have hle : 16 ^ i ≤ c := by
        have hpos : 1 ≤ c / 16 ^ i := le_trans hge (Nat.mod_le _ _)
        have hpow_pos : 0 < 16 ^ i := by positivity
        simpa using (Nat.le_div_iff_mul_le hpow_pos).mp hpos
      have hsub_mod : (c - 16 ^ i) % 16 ^ i = c % 16 ^ i := by
        have h1 : c - 16 ^ i + 16 ^ i = c := Nat.sub_add_cancel hle
        conv_rhs => rw [← h1]
        exact (Nat.add_mod_right (c - 16 ^ i) (16 ^ i)).symm
      have hsub_div : (c - 16 ^ i) / 16 ^ i = c / 16 ^ i - 1 := by
        have hpow_pos : 0 < 16 ^ i := by positivity
        have h1 : c - 16 ^ i + 16 ^ i = c := Nat.sub_add_cancel hle
        have h2 : (c - 16 ^ i + 16 ^ i) / 16 ^ i = (c - 16 ^ i) / 16 ^ i + 1 :=
          Nat.add_div_right (c - 16 ^ i) hpow_pos
        rw [h1] at h2
        exact (Nat.sub_eq_of_eq_add h2).symm
      have hmono_split : evalMono16 N xs (c - 16 ^ i) =
          evalMono16Aux xs 0 i c * evalMono16Aux xs i (m + 1) (c / 16 ^ i - 1) := by
        unfold evalMono16
        rw [← hN, evalMono16Aux_split xs 0 i (m + 1) (c - 16 ^ i),
          evalMono16Aux_mod_eq xs 0 i (c - 16 ^ i) c hsub_mod, hsub_div, Nat.zero_add]
      rw [hmono_split]
      simp only [Int.cast_mul, Int.cast_natCast]
      ring

theorem hasDerivAt_evalPolyZ_lieDerivZ (N : Nat) (F : List PolyZ) (p : PolyZ)
    (γ : ℝ → Nat → ℝ) (t : ℝ)
    (hF : F.all (polyDigitsLt 8 N) = true)
    (hp : polyDigitsLt 8 N p = true)
    (hODE : ∀ k, k < N → HasDerivAt (fun τ => γ τ k) (evalPolyZ N (γ t) (F.getD k [])) t) :
    HasDerivAt (fun τ => evalPolyZ N (γ τ) p) (evalPolyZ N (γ t) (lieDerivZ N F p)) t := by
  unfold lieDerivZ
  have hfold : ∀ (l acc : PolyZ),
      polyDigitsLt 8 N l = true →
      HasDerivAt (fun τ => evalPolyZ N (γ τ) l)
        (evalPolyZ N (γ t) (l.foldl (fun a (t : Nat × Int) =>
          lieDerivMonoShift F 0 1 N t.1 t.2 ++ a) acc) - evalPolyZ N (γ t) acc) t := by
    intro l
    induction l with
    | nil =>
      intro acc _
      simpa [evalPolyZ] using hasDerivAt_const t (0 : ℝ)
    | cons hd tl ih =>
      intro acc hl
      rcases hd with ⟨c, coeff⟩
      simp only [polyDigitsLt, List.all_cons, Bool.and_eq_true] at hl
      have hmono : HasDerivAt (fun τ => (coeff : ℝ) * evalMono16 N (γ τ) c)
          ((coeff : ℝ) * evalMonoDerivAux (γ t) (fun k => evalPolyZ N (γ t) (F.getD k [])) 0 N c) t := by
        have h1 := hasDerivAt_evalMono16Aux γ (fun k => evalPolyZ N (γ t) (F.getD k [])) t 0 N c
          (fun k _ hk => hODE k (by simpa using hk))
        exact h1.const_mul (coeff : ℝ)
      have htl := ih (lieDerivMonoShift F 0 1 N c coeff ++ acc) hl.2
      have hsum := hmono.add htl
      have hshift := evalPolyZ_lieDerivMonoShift N F (γ t) hF 0 N c coeff (by omega) hl.1
      simp only [pow_zero, Nat.div_one, evalMono16Aux, mul_one] at hshift
      convert hsum using 1
      · funext τ; rfl
      · rw [List.foldl_cons, evalPolyZ_append]
        linarith
  have hres := hfold p [] hp
  simpa [evalPolyZ] using hres

/-! ## Section 4: Pure-Integer Upper-Triangular Cholesky + Diagonal-Dominance Gram Verifier -/

/-- Exact integer dot product of two rows (stops at the shorter list, ideal for lower-triangular `C`). -/
def dotInt : List Int → List Int → Int
  | [], _ => 0
  | _, [] => 0
  | a :: as, b :: bs => a * b + dotInt as bs

/-- Evaluate real inner product of a vector `zs : List ℝ` and integer vector `cs : List Int`. -/
noncomputable def dotReal : List ℝ → List Int → ℝ
  | [], _ => 0
  | _, [] => 0
  | z :: zs, c :: cs => (c : ℝ) * z + dotReal zs cs

/-- Evaluate upper-triangular symmetric quadratic form `z^T Q z`:
    row `i` of `Q_hi` is `[Q_{i,i}, Q_{i,i+1}, ..., Q_{i,m-1}]`. -/
noncomputable def evalQuadHi : List ℝ → List (List Int) → ℝ
  | [], _ => 0
  | _, [] => 0
  | _ :: _, [] :: _ => 0
  | z :: zs, (qii :: qoff) :: rest =>
    (qii : ℝ) * (z * z) + 2 * z * dotReal zs qoff + evalQuadHi zs rest

/-- Subtract two upper-triangular integer matrices entrywise. -/
def subRowInt : List Int → List Int → List Int
  | [], _ => []
  | a :: as, [] => a :: as
  | a :: as, b :: bs => (a - b) :: subRowInt as bs

def subQuadHi : List (List Int) → List (List Int) → List (List Int)
  | [], _ => []
  | q :: qs, [] => q :: qs
  | q :: qs, p :: ps => subRowInt q p :: subQuadHi qs ps

/-- Compute upper-triangular `C C^T` from list of rows `C : List (List Int)`. -/
def cholGramHi : List (List Int) → List (List Int)
  | [] => []
  | ci :: crest =>
    (dotInt ci ci :: crest.map (fun cj => dotInt ci cj)) :: cholGramHi crest

/-- Compute upper-triangular remainder `R = Q_hi - C C^T` directly with zero indexing. -/
def subCholRow (ci : List Int) : List Int → List (List Int) → List Int
  | [], _ => []
  | q :: qs, [] => q :: qs
  | q :: qs, cj :: crest => (q - dotInt ci cj) :: subCholRow ci qs crest

def subCholHi : List (List Int) → List (List Int) → List (List Int)
  | [], _ => []
  | q :: qs, [] => q :: qs
  | [] :: qs, _ :: crest => [] :: subCholHi qs crest
  | (qii :: qoff) :: qs, ci :: crest =>
    ((qii - dotInt ci ci) :: subCholRow ci qoff crest) :: subCholHi qs crest

theorem subCholRow_eq (ci : List Int) (qoff : List Int) (crest : List (List Int)) :
    subCholRow ci qoff crest = subRowInt qoff (crest.map (fun cj => dotInt ci cj)) := by
  induction qoff generalizing crest with
  | nil => simp [subCholRow, subRowInt]
  | cons q qs ih =>
    cases crest with
    | nil => simp [subCholRow, subRowInt]
    | cons cj cs => simp [subCholRow, subRowInt, ih]

theorem subCholHi_eq (Q C : List (List Int)) :
    subCholHi Q C = subQuadHi Q (cholGramHi C) := by
  induction Q generalizing C with
  | nil => simp [subCholHi, subQuadHi]
  | cons q qs ih =>
    cases C with
    | nil => simp [subCholHi, subQuadHi, cholGramHi]
    | cons ci crest =>
      cases q with
      | nil => simp [subCholHi, subQuadHi, cholGramHi, subRowInt, ih]
      | cons qii qoff =>
        simp [subCholHi, subQuadHi, cholGramHi, subRowInt, subCholRow_eq, ih]

private theorem dotReal_subRowInt (zs : List ℝ) (a b : List Int)
    (hlen : a.length = b.length) :
    dotReal zs (subRowInt a b) = dotReal zs a - dotReal zs b := by
  induction zs generalizing a b with
  | nil => simp [dotReal]
  | cons z zs' ih =>
    cases a with
    | nil =>
      cases b with
      | nil => simp [subRowInt, dotReal]
      | cons _ _ => simp at hlen
    | cons x xs =>
      cases b with
      | nil => simp at hlen
      | cons y ys =>
        simp only [List.length_cons, Nat.succ.injEq] at hlen
        simp only [subRowInt, dotReal, Int.cast_sub, ih xs ys hlen]
        ring

/-- Check exact upper-triangular shape of `Q_hi` for dimension `m`. -/
def checkTriShape : Nat → List (List Int) → Bool
  | 0, [] => true
  | m + 1, row :: rest => (row.length == m + 1) && checkTriShape m rest
  | _, _ => false

theorem checkTriShape_cholGramHi (C : List (List Int)) :
    checkTriShape C.length (cholGramHi C) = true := by
  induction C with
  | nil => rfl
  | cons ci crest ih =>
    simp [cholGramHi, checkTriShape, ih]

theorem evalQuadHi_subQuadHi (zs : List ℝ) (Q P : List (List Int))
    (hQ : checkTriShape zs.length Q = true)
    (hP : checkTriShape zs.length P = true) :
    evalQuadHi zs (subQuadHi Q P) = evalQuadHi zs Q - evalQuadHi zs P := by
  induction zs generalizing Q P with
  | nil =>
    cases Q <;> cases P <;> simp [checkTriShape] at hQ hP
    simp [evalQuadHi]
  | cons z zs' ih =>
    cases Q with
    | nil => simp [checkTriShape] at hQ
    | cons qrow qrest =>
      cases P with
      | nil => simp [checkTriShape] at hP
      | cons prow prest =>
        simp only [List.length_cons, checkTriShape, Bool.and_eq_true, beq_iff_eq] at hQ hP
        cases qrow with
        | nil => simp at hQ
        | cons qii qoff =>
          cases prow with
          | nil => simp at hP
          | cons pii poff =>
            simp only [List.length_cons, Nat.succ.injEq] at hQ hP
            have hlen : qoff.length = poff.length := by omega
            simp only [subQuadHi, subRowInt, evalQuadHi, Int.cast_sub,
              dotReal_subRowInt zs' qoff poff hlen, ih qrest prest hQ.2 hP.2]
            ring

/-! ### Part 4a: Exact Cholesky PSD Proof (`z^T (C C^T) z = ∑_k (∑_i C_{i,k} z_i)^2 ≥ 0`) -/

private theorem dotInt_nil_right (a : List Int) : dotInt a [] = 0 := by
  cases a <;> rfl

private theorem dotInt_peel (a b : List Int) :
    dotInt a b = a.headD 0 * b.headD 0 + dotInt a.tail b.tail := by
  cases a <;> cases b <;> simp [dotInt, dotInt_nil_right]

private theorem dotReal_map_dotInt_peel (ci : List Int) (zs : List ℝ) (crest : List (List Int)) :
    dotReal zs (crest.map (fun cj => dotInt ci cj)) =
      (ci.headD 0 : ℝ) * dotReal zs (crest.map (fun cj => cj.headD 0)) +
      dotReal zs (crest.map (fun cj => dotInt ci.tail cj.tail)) := by
  induction zs generalizing crest with
  | nil => simp [dotReal]
  | cons z zs' ih =>
    cases crest with
    | nil => simp [dotReal]
    | cons cj cs =>
      simp only [List.map_cons, dotReal, dotInt_peel ci cj, Int.cast_add, Int.cast_mul, ih cs]
      ring

private theorem evalQuadHi_cholGramHi_peel (zs : List ℝ) (C : List (List Int)) :
    evalQuadHi zs (cholGramHi C) =
      (dotReal zs (C.map (fun c => c.headD 0))) ^ 2 +
      evalQuadHi zs (cholGramHi (C.map List.tail)) := by
  induction zs generalizing C with
  | nil =>
    simp [evalQuadHi, dotReal]
  | cons z zs' ih =>
    cases C with
    | nil => simp [cholGramHi, evalQuadHi, dotReal]
    | cons ci crest =>
      simp only [List.map_cons, cholGramHi, evalQuadHi, dotReal]
      rw [dotInt_peel ci ci, dotReal_map_dotInt_peel ci zs' crest, ih crest]
      simp only [List.map_map]
      have hcomp : ((fun cj => dotInt ci.tail cj) ∘ List.tail) = (fun cj => dotInt ci.tail cj.tail) := rfl
      rw [hcomp]
      push_cast
      ring

private def maxRowLen : List (List Int) → Nat
  | [] => 0
  | r :: rs => max r.length (maxRowLen rs)

private theorem maxRowLen_map_tail (C : List (List Int)) :
    maxRowLen (C.map List.tail) ≤ maxRowLen C - 1 := by
  induction C with
  | nil => simp [maxRowLen]
  | cons r rs ih =>
    simp only [List.map_cons, maxRowLen, List.length_tail]
    omega

private theorem dotReal_replicate_zero (zs : List ℝ) (k : Nat) :
    dotReal zs (List.replicate k 0) = 0 := by
  induction zs generalizing k with
  | nil => simp [dotReal]
  | cons _ _ ih =>
    cases k with
    | zero => simp [dotReal]
    | succ k' => simp [List.replicate_succ, dotReal, ih k']

private theorem cholGramHi_zero_of_maxRowLen_zero (zs : List ℝ) (C : List (List Int))
    (h : maxRowLen C = 0) :
    evalQuadHi zs (cholGramHi C) = 0 := by
  induction zs generalizing C with
  | nil => simp [evalQuadHi]
  | cons z zs' ih =>
    cases C with
    | nil => simp [cholGramHi, evalQuadHi]
    | cons ci crest =>
      simp only [maxRowLen, Nat.max_eq_zero_iff, List.length_eq_zero_iff] at h
      rcases h with ⟨rfl, hcrest⟩
      simp [cholGramHi, evalQuadHi, dotInt, dotReal_replicate_zero, ih crest hcrest]

theorem evalQuadHi_cholGramHi_nonneg (zs : List ℝ) (C : List (List Int)) :
    0 ≤ evalQuadHi zs (cholGramHi C) := by
  suffices ∀ (k : Nat) (C : List (List Int)), maxRowLen C ≤ k → 0 ≤ evalQuadHi zs (cholGramHi C) from
    this (maxRowLen C) C (le_refl _)
  intro k
  induction k with
  | zero =>
    intro C hC
    have h0 : maxRowLen C = 0 := Nat.eq_zero_of_le_zero hC
    rw [cholGramHi_zero_of_maxRowLen_zero zs C h0]
  | succ k ih =>
    intro C hC
    rw [evalQuadHi_cholGramHi_peel zs C]
    have htail : maxRowLen (C.map List.tail) ≤ k := by
      have := maxRowLen_map_tail C
      omega
    have h1 : 0 ≤ (dotReal zs (C.map (fun c => c.headD 0))) ^ 2 := sq_nonneg _
    have h2 : 0 ≤ evalQuadHi zs (cholGramHi (C.map List.tail)) := ih (C.map List.tail) htail
    linarith

/-! ### Part 4b: Index-Free Diagonal-Dominance PSD Proof (`checkDDHi`) -/

def addAbsList : List Int → List Int → List Int
  | [], ys => ys.map (fun r => (r.natAbs : Int))
  | xs, [] => xs
  | x :: xs, r :: rs => (x + (r.natAbs : Int)) :: addAbsList xs rs

def sumAbsList : List Int → Int
  | [] => 0
  | r :: rs => (r.natAbs : Int) + sumAbsList rs

/-- Single-pass index-free diagonal dominance check on upper-triangular `R_hi`:
    checks `∀ i, R_{ii} ≥ ∑_{j < i} |R_{ji}| + ∑_{j > i} |R_{ij}|`. -/
def checkDDHi : List Int → List (List Int) → Bool
  | _, [] => true
  | _, [] :: _ => false
  | used, (rii :: off) :: rest =>
    let u0 := used.headD 0
    let uRest := used.tail
    decide (u0 + sumAbsList off ≤ rii) && checkDDHi (addAbsList uRest off) rest

noncomputable def evalDiagSq : List ℝ → List Int → ℝ
  | [], _ => 0
  | _ :: zs, [] => evalDiagSq zs []
  | z :: zs, u :: us => (u : ℝ) * (z * z) + evalDiagSq zs us

theorem evalDiagSq_nil (zs : List ℝ) : evalDiagSq zs [] = 0 := by
  induction zs with
  | nil => rfl
  | cons _ _ ih => simp [evalDiagSq, ih]

private theorem evalDiagSq_headD_tail (z : ℝ) (zs : List ℝ) (used : List Int) :
    evalDiagSq (z :: zs) used = (used.headD 0 : ℝ) * (z * z) + evalDiagSq zs used.tail := by
  cases used <;> simp [evalDiagSq]

private theorem evalDiagSq_addAbsList (zs : List ℝ) (used off : List Int) :
    evalDiagSq zs (addAbsList used off) =
      evalDiagSq zs used + evalDiagSq zs (off.map (fun r => (r.natAbs : Int))) := by
  induction zs generalizing used off with
  | nil => simp [evalDiagSq]
  | cons z zs' ih =>
    cases used with
    | nil =>
      cases off with
      | nil => simp [addAbsList, evalDiagSq, evalDiagSq_nil]
      | cons r rs =>
        simp only [addAbsList, List.map_cons, evalDiagSq, evalDiagSq_nil, zero_add]
    | cons u us =>
      cases off with
      | nil => simp [addAbsList, evalDiagSq, evalDiagSq_nil]
      | cons r rs =>
        simp only [addAbsList, List.map_cons, evalDiagSq, Int.cast_add, ih us rs]
        ring

private theorem off_diag_young_nonneg (z : ℝ) (zs : List ℝ) (off : List Int) :
    0 ≤ (sumAbsList off : ℝ) * (z * z) + 2 * z * dotReal zs off +
        evalDiagSq zs (off.map (fun r => (r.natAbs : Int))) := by
  induction zs generalizing off with
  | nil =>
    simp only [dotReal, mul_zero, add_zero, evalDiagSq]
    have hnonneg : (0 : Int) ≤ sumAbsList off := by
      clear z
      induction off with
      | nil => simp [sumAbsList]
      | cons r rs ih =>
        simp only [sumAbsList]
        have hr : (0 : Int) ≤ (r.natAbs : Int) := Int.natCast_nonneg r.natAbs
        omega
    have hR : (0 : ℝ) ≤ (sumAbsList off : ℝ) := by exact_mod_cast hnonneg
    exact mul_nonneg hR (mul_self_nonneg z)
  | cons y ys ih =>
    cases off with
    | nil => simp [sumAbsList, dotReal, evalDiagSq_nil]
    | cons r rs =>
      simp only [sumAbsList, List.map_cons, dotReal, evalDiagSq, Int.cast_add]
      have hpair : 0 ≤ ((r.natAbs : Int) : ℝ) * (z * z) + 2 * z * ((r : ℝ) * y) +
          ((r.natAbs : Int) : ℝ) * (y * y) := by
        have habs : |(r : ℝ)| = ((r.natAbs : Int) : ℝ) := by simp
        have h1 : (r : ℝ) ≤ ((r.natAbs : Int) : ℝ) := by rw [← habs]; exact le_abs_self _
        have h2 : -((r.natAbs : Int) : ℝ) ≤ (r : ℝ) := by rw [← habs]; exact neg_abs_le _
        have h3 : -((r.natAbs : Int) : ℝ) * (z * z + y * y) ≤ 2 * (r : ℝ) * (z * y) := by
          nlinarith [sq_nonneg (z - y), sq_nonneg (z + y)]
        linarith
      have hrest := ih rs
      linarith

theorem evalQuadHi_ge_evalDiagSq (zs : List ℝ) (used : List Int) (R : List (List Int))
    (hlen : R.length = zs.length)
    (h : checkDDHi used R = true) :
    evalDiagSq zs used ≤ evalQuadHi zs R := by
  induction zs generalizing used R with
  | nil =>
    cases R with
    | nil => simp [evalDiagSq, evalQuadHi]
    | cons _ _ => simp at hlen
  | cons z zs' ih =>
    cases R with
    | nil => simp at hlen
    | cons row rest =>
      cases row with
      | nil => simp [checkDDHi] at h
      | cons rii off =>
        simp only [List.length_cons, Nat.succ.injEq] at hlen
        simp only [checkDDHi, Bool.and_eq_true, decide_eq_true_eq] at h
        have hih := ih (addAbsList used.tail off) rest hlen h.2
        rw [evalDiagSq_addAbsList] at hih
        have hyoung := off_diag_young_nonneg z zs' off
        have hdiag_le : ((used.headD 0 : Int) : ℝ) + (sumAbsList off : ℝ) ≤ (rii : ℝ) := by
          exact_mod_cast h.1
        have hslack : 0 ≤ ((rii : ℝ) - ((used.headD 0 : Int) : ℝ) - (sumAbsList off : ℝ)) * (z * z) :=
          mul_nonneg (by linarith) (mul_self_nonneg z)
        rw [evalDiagSq_headD_tail]
        simp only [evalQuadHi]
        linarith

theorem evalQuadHi_dd_nonneg (zs : List ℝ) (R : List (List Int))
    (hlen : R.length = zs.length) (h : checkDDHi [] R = true) :
    0 ≤ evalQuadHi zs R := by
  have h1 := evalQuadHi_ge_evalDiagSq zs [] R hlen h
  rwa [evalDiagSq_nil] at h1

/-! ### Part 4c: Polynomial Expansion & Universal Pure-Kernel Matrix-Gram Certification Theorem -/

/-- Expand upper-triangular symmetric block `(basis, Q_hi)` into raw `PolyZ` terms. -/
def quadRowToPolyZ (bi : Nat) : List Nat → List Int → PolyZ
  | [], _ => []
  | _, [] => []
  | bj :: bjs, q :: qs =>
    let rest := quadRowToPolyZ bi bjs qs
    if q == 0 then rest else (bi + bj, 2 * q) :: rest

def quadHiToPolyZ : List Nat → List (List Int) → PolyZ
  | [], _ => []
  | _, [] => []
  | _ :: _, [] :: _ => []
  | bi :: bs, (qii :: qoff) :: rest =>
    let tailPoly := quadRowToPolyZ bi bs qoff ++ quadHiToPolyZ bs rest
    if qii == 0 then tailPoly else (bi + bi, qii) :: tailPoly

private theorem evalPolyZ_quadRowToPolyZ (n : Nat) (xs : Nat → ℝ) (bi : Nat)
    (hbi : digitsLt 8 n bi = true) (bs : List Nat) (qs : List Int)
    (hbs : bs.all (digitsLt 8 n) = true) :
    evalPolyZ n xs (quadRowToPolyZ bi bs qs) =
      2 * evalMono16 n xs bi * dotReal (bs.map (evalMono16 n xs)) qs := by
  induction bs generalizing qs with
  | nil => simp [quadRowToPolyZ, evalPolyZ, dotReal]
  | cons bj bjs ih =>
    simp only [List.all_cons, Bool.and_eq_true] at hbs
    cases qs with
    | nil => simp [quadRowToPolyZ, evalPolyZ, dotReal]
    | cons q qs' =>
      simp only [quadRowToPolyZ, List.map_cons, dotReal]
      by_cases hq : q = 0
      · subst hq
        simp only [beq_self_eq_true, ↓reduceIte, ih qs' hbs.2, Int.cast_zero, zero_mul, zero_add]
      · have hqb : (q == 0) = false := beq_false_of_ne hq
        simp only [hqb, Bool.false_eq_true, ↓reduceIte, evalPolyZ, ih qs' hbs.2,
          evalMono16_add n xs bi bj hbi hbs.1, Int.cast_mul, Int.cast_ofNat]
        ring

theorem evalPolyZ_quadHiToPolyZ (n : Nat) (xs : Nat → ℝ) (bs : List Nat) (Q : List (List Int))
    (hbs : bs.all (digitsLt 8 n) = true) :
    evalPolyZ n xs (quadHiToPolyZ bs Q) = evalQuadHi (bs.map (evalMono16 n xs)) Q := by
  induction bs generalizing Q with
  | nil => simp [quadHiToPolyZ, evalPolyZ, evalQuadHi]
  | cons bi bs' ih =>
    simp only [List.all_cons, Bool.and_eq_true] at hbs
    cases Q with
    | nil => simp [quadHiToPolyZ, evalPolyZ, evalQuadHi]
    | cons row rest =>
      cases row with
      | nil => simp [quadHiToPolyZ, evalPolyZ, evalQuadHi]
      | cons qii qoff =>
        simp only [quadHiToPolyZ, List.map_cons, evalQuadHi]
        by_cases hq : qii = 0
        · subst hq
          simp only [beq_self_eq_true, ↓reduceIte, evalPolyZ_append,
            evalPolyZ_quadRowToPolyZ n xs bi hbs.1 bs' qoff hbs.2, ih rest hbs.2,
            Int.cast_zero, zero_mul, zero_add]
        · have hqb : (qii == 0) = false := beq_false_of_ne hq
          simp only [hqb, Bool.false_eq_true, ↓reduceIte, evalPolyZ, evalPolyZ_append,
            evalPolyZ_quadRowToPolyZ n xs bi hbs.1 bs' qoff hbs.2, ih rest hbs.2,
            evalMono16_add n xs bi bi hbs.1 hbs.1]
          ring

/-- A single symmetry-block pure-integer Matrix-Gram SOS certificate: `Q_hi = C_lo C_lo^T + R_hi`. -/
structure GramBlockZ where
  basis : List Nat
  Q_hi  : List (List Int)
  C_lo  : List (List Int)

def GramBlockZ.checkPSD (n : Nat) (blk : GramBlockZ) : Bool :=
  blk.basis.all (digitsLt 8 n) &&
  checkTriShape blk.basis.length blk.Q_hi &&
  (blk.C_lo.length == blk.basis.length) &&
  checkDDHi [] (subCholHi blk.Q_hi blk.C_lo)

theorem GramBlockZ.evalPolyZ_nonneg (n : Nat) (xs : Nat → ℝ) (blk : GramBlockZ)
    (h : blk.checkPSD n = true) :
    0 ≤ evalPolyZ n xs (quadHiToPolyZ blk.basis blk.Q_hi) := by
  simp only [checkPSD, Bool.and_eq_true, beq_iff_eq] at h
  rcases h with ⟨⟨⟨hdig, htriQ⟩, hlenC⟩, hdd⟩
  rw [evalPolyZ_quadHiToPolyZ n xs blk.basis blk.Q_hi hdig]
  set zs := blk.basis.map (evalMono16 n xs)
  have hlen_zs : zs.length = blk.basis.length := List.length_map ..
  have htriQ' : checkTriShape zs.length blk.Q_hi = true := hlen_zs.symm ▸ htriQ
  have htriC : checkTriShape zs.length (cholGramHi blk.C_lo) = true := by
    rw [hlen_zs, ← hlenC]
    exact checkTriShape_cholGramHi blk.C_lo
  have hsub := evalQuadHi_subQuadHi zs blk.Q_hi (cholGramHi blk.C_lo) htriQ' htriC
  rw [← subCholHi_eq] at hsub
  have hchol : 0 ≤ evalQuadHi zs (cholGramHi blk.C_lo) := evalQuadHi_cholGramHi_nonneg zs blk.C_lo
  have hlenR : (subCholHi blk.Q_hi blk.C_lo).length = zs.length := by
    rw [subCholHi_eq]
    have hlenQ : blk.Q_hi.length = zs.length := by
      have : ∀ (m : Nat) (M : List (List Int)), checkTriShape m M = true → M.length = m := by
        intro m
        induction m with
        | zero => intro M hM; cases M <;> simp [checkTriShape] at hM ⊢
        | succ m' ihm =>
          intro M hM
          cases M with
          | nil => simp [checkTriShape] at hM
          | cons _ tl =>
            simp only [checkTriShape, Bool.and_eq_true] at hM
            simp [ihm tl hM.2]
      exact this zs.length blk.Q_hi htriQ'
    have hlenSub : ∀ (A B : List (List Int)), (subQuadHi A B).length = A.length := by
      intro A
      induction A with
      | nil => intro B; simp [subQuadHi]
      | cons a as iha =>
        intro B
        cases B <;> simp [subQuadHi, iha]
    rw [hlenSub, hlenQ]
  have hR : 0 ≤ evalQuadHi zs (subCholHi blk.Q_hi blk.C_lo) :=
    evalQuadHi_dd_nonneg zs (subCholHi blk.Q_hi blk.C_lo) hlenR hdd
  linarith

/-- Expand a list of Gram blocks to a single raw `PolyZ`. -/
def blocksToPolyZ : List GramBlockZ → PolyZ
  | [] => []
  | b :: bs => quadHiToPolyZ b.basis b.Q_hi ++ blocksToPolyZ bs

theorem blocksToPolyZ_nonneg (n : Nat) (xs : Nat → ℝ) (blks : List GramBlockZ)
    (h : blks.all (GramBlockZ.checkPSD n) = true) :
    0 ≤ evalPolyZ n xs (blocksToPolyZ blks) := by
  induction blks with
  | nil => simp [blocksToPolyZ, evalPolyZ]
  | cons b bs ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [blocksToPolyZ, evalPolyZ_append]
    have h1 := b.evalPolyZ_nonneg n xs h.1
    have h2 := ih h.2
    linarith

/-- **Universal Pure-Kernel Integer Matrix-Gram SOS Certification Theorem:**
    Verifies `0 ≤ evalPolyZ n xs target` for ALL `xs : Nat → ℝ` using pure kernel `decide`
    (ZERO `sorry`, ZERO `native_decide`, ZERO `Nat.gcd`!). -/
theorem int_gram_cert_nonneg (n : Nat) (target : PolyZ) (blks : List GramBlockZ)
    (hpsd : blks.all (GramBlockZ.checkPSD n) = true)
    (heq : normalizeZ (blocksToPolyZ blks ++ negPolyZ target) = [])
    (xs : Nat → ℝ) :
    0 ≤ evalPolyZ n xs target := by
  have hdiff : evalPolyZ n xs (blocksToPolyZ blks ++ negPolyZ target) = 0 := by
    rw [← evalPolyZ_normalizeZ, heq]
    rfl
  rw [evalPolyZ_append, evalPolyZ_negPolyZ] at hdiff
  have hblk := blocksToPolyZ_nonneg n xs blks hpsd
  linarith

/-! ## Section 5: General Directional Derivative & Norm-Degree L1 Bounds for Exact Irrational ODEs -/

/-- Directional derivative of `p : PolyZ` along an arbitrary velocity vector `v : Nat → ℝ`. -/
noncomputable def evalPolyDeriv (N : Nat) (xs v : Nat → ℝ) : PolyZ → ℝ
  | [] => 0
  | (c, coeff) :: tl =>
      (coeff : ℝ) * evalMonoDerivAux xs v 0 N c + evalPolyDeriv N xs v tl

/-- Exact chain rule for `evalPolyZ` along ANY differentiable trajectory `γ` with velocity `v`. -/
theorem hasDerivAt_evalPolyZ (N : Nat) (p : PolyZ) (γ : ℝ → Nat → ℝ) (v : Nat → ℝ) (t : ℝ)
    (hγ : ∀ k, k < N → HasDerivAt (fun τ => γ τ k) (v k) t) :
    HasDerivAt (fun τ => evalPolyZ N (γ τ) p) (evalPolyDeriv N (γ t) v p) t := by
  induction p with
  | nil => simpa [evalPolyZ, evalPolyDeriv] using hasDerivAt_const t (0 : ℝ)
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    have hmono : HasDerivAt (fun τ => (coeff : ℝ) * evalMono16 N (γ τ) c)
        ((coeff : ℝ) * evalMonoDerivAux (γ t) v 0 N c) t :=
      (hasDerivAt_evalMono16Aux γ v t 0 N c (fun k _ hk => hγ k (by simpa using hk))).const_mul _
    convert hmono.add ih using 1
    · funext τ; rfl
    · rfl

theorem evalMonoDerivAux_sub (xs v w : Nat → ℝ) (i n c : Nat) :
    evalMonoDerivAux xs v i n c - evalMonoDerivAux xs w i n c =
      evalMonoDerivAux xs (fun k => v k - w k) i n c := by
  induction n generalizing i c with
  | zero => simp [evalMonoDerivAux]
  | succ n ih =>
    simp only [evalMonoDerivAux]
    by_cases he : c % 16 = 0
    · simp only [he, ↓reduceIte, zero_add]
      rw [← mul_sub, ih (i + 1) (c / 16)]
    · simp only [he, ↓reduceIte]
      have hih := ih (i + 1) (c / 16)
      linarith [show (xs i) ^ (c % 16) * evalMonoDerivAux xs v (i + 1) n (c / 16) -
          (xs i) ^ (c % 16) * evalMonoDerivAux xs w (i + 1) n (c / 16) =
          (xs i) ^ (c % 16) * evalMonoDerivAux xs (fun k => v k - w k) (i + 1) n (c / 16) by
        rw [← mul_sub, hih]]

theorem evalPolyDeriv_sub (N : Nat) (xs v w : Nat → ℝ) (p : PolyZ) :
    evalPolyDeriv N xs v p - evalPolyDeriv N xs w p =
      evalPolyDeriv N xs (fun k => v k - w k) p := by
  induction p with
  | nil => simp [evalPolyDeriv]
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    simp only [evalPolyDeriv]
    have hm := evalMonoDerivAux_sub xs v w 0 N c
    linarith [show (coeff : ℝ) * evalMonoDerivAux xs v 0 N c -
        (coeff : ℝ) * evalMonoDerivAux xs w 0 N c =
        (coeff : ℝ) * evalMonoDerivAux xs (fun k => v k - w k) 0 N c by
      rw [← mul_sub, hm]]

theorem evalMonoDerivAux_const_mul (xs v : Nat → ℝ) (s : ℝ) (i n c : Nat) :
    evalMonoDerivAux xs (fun k => s * v k) i n c = s * evalMonoDerivAux xs v i n c := by
  induction n generalizing i c with
  | zero => simp [evalMonoDerivAux]
  | succ n ih =>
    simp only [evalMonoDerivAux, ih (i + 1) (c / 16)]
    by_cases he : c % 16 = 0
    · simp [he]
    · simp [he]; ring

theorem evalPolyDeriv_const_mul (N : Nat) (xs v : Nat → ℝ) (s : ℝ) (p : PolyZ) :
    evalPolyDeriv N xs (fun k => s * v k) p = s * evalPolyDeriv N xs v p := by
  induction p with
  | nil => simp [evalPolyDeriv]
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    simp only [evalPolyDeriv, evalMonoDerivAux_const_mul, ih]
    ring

/-- Pointwise equivalence between `evalPolyDeriv` along `F` and symbolic `lieDerivZ`. -/
theorem evalPolyDeriv_eq_lieDerivZ (N : Nat) (F : List PolyZ) (p : PolyZ) (xs : Nat → ℝ)
    (hF : F.all (polyDigitsLt 8 N) = true) (hp : polyDigitsLt 8 N p = true) :
    evalPolyDeriv N xs (fun k => evalPolyZ N xs (F.getD k [])) p =
      evalPolyZ N xs (lieDerivZ N F p) := by
  unfold lieDerivZ
  have hfold : ∀ (l acc : PolyZ),
      polyDigitsLt 8 N l = true →
      evalPolyDeriv N xs (fun k => evalPolyZ N xs (F.getD k [])) l =
        evalPolyZ N xs (l.foldl (fun a (t : Nat × Int) =>
          lieDerivMonoShift F 0 1 N t.1 t.2 ++ a) acc) - evalPolyZ N xs acc := by
    intro l
    induction l with
    | nil => intro acc _; simp [evalPolyDeriv]
    | cons hd tl ih =>
      intro acc hl
      rcases hd with ⟨c, coeff⟩
      simp only [polyDigitsLt, List.all_cons, Bool.and_eq_true] at hl
      have htl := ih (lieDerivMonoShift F 0 1 N c coeff ++ acc) hl.2
      have hshift := evalPolyZ_lieDerivMonoShift N F xs hF 0 N c coeff (by omega) hl.1
      simp only [Nat.pow_zero, evalMono16Aux, Nat.div_one, mul_one,
        evalPolyZ_append, evalPolyDeriv, List.foldl_cons] at hshift htl ⊢
      linarith
  have h0 := hfold p [] hp
  simpa [evalPolyZ] using h0

/-- Total degree of a packed base-16 monomial over `n` variables. -/
def degMono16Aux : Nat → Nat → Nat
  | 0, _ => 0
  | n + 1, c => c % 16 + degMono16Aux n (c / 16)

/-- Sum of absolute integer coefficients of all terms of degree `d` in `p : PolyZ`. -/
def sumAbsDegZ (n d : Nat) : PolyZ → Nat
  | [] => 0
  | (c, coeff) :: tl =>
      (if degMono16Aux n c == d then coeff.natAbs else 0) + sumAbsDegZ n d tl

/-- Check that every term in `p : PolyZ` has total degree in `[2, 4]`. -/
def allDeg234 (n : Nat) (p : PolyZ) : Bool :=
  p.all fun (c, _) =>
    let d := degMono16Aux n c
    2 ≤ d && d ≤ 4

theorem abs_evalMono16Aux_le (xs : Nat → ℝ) (i n c : Nat) (r : ℝ) (hr : 0 ≤ r)
    (hx : ∀ k, i ≤ k → k < i + n → |xs k| ≤ r) :
    |evalMono16Aux xs i n c| ≤ r ^ (degMono16Aux n c) := by
  induction n generalizing i c with
  | zero => simp [evalMono16Aux, degMono16Aux]
  | succ n ih =>
    simp only [evalMono16Aux, degMono16Aux, abs_mul, abs_pow, pow_add]
    have h1 : |xs i| ^ (c % 16) ≤ r ^ (c % 16) :=
      pow_le_pow_left₀ (abs_nonneg _) (hx i (le_refl i) (by omega)) (c % 16)
    have h2 : |evalMono16Aux xs (i + 1) n (c / 16)| ≤ r ^ (degMono16Aux n (c / 16)) :=
      ih (i + 1) (c / 16) (fun k hk1 hk2 => hx k (by omega) (by omega))
    exact mul_le_mul h1 h2 (abs_nonneg _) (pow_nonneg hr _)

theorem abs_evalMonoDerivAux_le (xs v : Nat → ℝ) (i n c : Nat) (r B : ℝ)
    (hr : 0 ≤ r) (_hB : 0 ≤ B)
    (hx : ∀ k, i ≤ k → k < i + n → |xs k| ≤ r)
    (hv : ∀ k, i ≤ k → k < i + n → |v k| ≤ B) :
    |evalMonoDerivAux xs v i n c| ≤
      (degMono16Aux n c : ℝ) * r ^ (degMono16Aux n c - 1) * B := by
  induction n generalizing i c with
  | zero => simp [evalMonoDerivAux, degMono16Aux]
  | succ n ih =>
    simp only [evalMonoDerivAux, degMono16Aux]
    set e := c % 16
    set d' := degMono16Aux n (c / 16)
    have hrest_d := ih (i + 1) (c / 16)
      (fun k hk1 hk2 => hx k (by omega) (by omega))
      (fun k hk1 hk2 => hv k (by omega) (by omega))
    have hpow_i : |xs i| ^ e ≤ r ^ e :=
      pow_le_pow_left₀ (abs_nonneg _) (hx i (le_refl i) (by omega)) e
    have htail : |(xs i) ^ e * evalMonoDerivAux xs v (i + 1) n (c / 16)| ≤
        (d' : ℝ) * r ^ (e + d' - 1) * B := by
      rw [abs_mul, abs_pow]
      by_cases hd' : d' = 0
      · have hzero : |evalMonoDerivAux xs v (i + 1) n (c / 16)| ≤ 0 := by
          have h1 := hrest_d
          change |evalMonoDerivAux xs v (i + 1) n (c / 16)| ≤ (d' : ℝ) * r ^ (d' - 1) * B at h1
          rw [hd'] at h1
          simpa using h1
        have heq0 : |evalMonoDerivAux xs v (i + 1) n (c / 16)| = 0 :=
          le_antisymm hzero (abs_nonneg _)
        simp [hd', heq0]
      · have h1 := mul_le_mul hpow_i hrest_d (abs_nonneg _) (pow_nonneg hr e)
        have hpow_eq : r ^ e * r ^ (d' - 1) = r ^ (e + d' - 1) := by
          rw [← pow_add]
          congr 1
          omega
        calc |xs i| ^ e * |evalMonoDerivAux xs v (i + 1) n (c / 16)|
            ≤ r ^ e * ((d' : ℝ) * r ^ (d' - 1) * B) := h1
          _ = (d' : ℝ) * (r ^ e * r ^ (d' - 1)) * B := by ring
          _ = (d' : ℝ) * r ^ (e + d' - 1) * B := by rw [hpow_eq]
    by_cases he : e = 0
    · simp only [he, ↓reduceIte, zero_add]
      simpa [e, he] using htail
    · simp only [he, ↓reduceIte]
      have hge1 : 1 ≤ e := Nat.pos_of_ne_zero he
      have hsub_deg : degMono16Aux (n + 1) (c - 1) = e + d' - 1 := by
        simp only [degMono16Aux]
        have hmod : (c - 1) % 16 = e - 1 := by omega
        have hdiv : (c - 1) / 16 = c / 16 := by omega
        rw [hmod, hdiv]
        omega
      have hm_le : |evalMono16Aux xs i (n + 1) (c - 1)| ≤ r ^ (e + d' - 1) := by
        rw [← hsub_deg]
        exact abs_evalMono16Aux_le xs i (n + 1) (c - 1) r hr hx
      have hvi : |v i| ≤ B := hv i (le_refl i) (by omega)
      have hhead : |(e : ℝ) * evalMono16Aux xs i (n + 1) (c - 1) * v i| ≤
          (e : ℝ) * r ^ (e + d' - 1) * B := by
        rw [abs_mul, abs_mul, abs_of_nonneg (Nat.cast_nonneg e)]
        have h1 : (e : ℝ) * |evalMono16Aux xs i (n + 1) (c - 1)| ≤ (e : ℝ) * r ^ (e + d' - 1) :=
          mul_le_mul_of_nonneg_left hm_le (Nat.cast_nonneg e)
        exact mul_le_mul h1 hvi (abs_nonneg _) (mul_nonneg (Nat.cast_nonneg e) (pow_nonneg hr _))
      calc |(e : ℝ) * evalMono16Aux xs i (n + 1) (c - 1) * v i +
            (xs i) ^ e * evalMonoDerivAux xs v (i + 1) n (c / 16)|
          ≤ |(e : ℝ) * evalMono16Aux xs i (n + 1) (c - 1) * v i| +
            |(xs i) ^ e * evalMonoDerivAux xs v (i + 1) n (c / 16)| := abs_add_le _ _
        _ ≤ (e : ℝ) * r ^ (e + d' - 1) * B + (d' : ℝ) * r ^ (e + d' - 1) * B :=
            add_le_add hhead htail
        _ = ((e + d' : Nat) : ℝ) * r ^ (e + d' - 1) * B := by
            push_cast; ring

/-- Global L1 norm-degree bound for any degree-2..4 polynomial `p : PolyZ`. -/
theorem abs_evalPolyZ_le_deg234 (n : Nat) (xs : Nat → ℝ) (p : PolyZ) (r : ℝ)
    (hr : 0 ≤ r) (hx : ∀ k, k < n → |xs k| ≤ r) (hdeg : allDeg234 n p = true) :
    |evalPolyZ n xs p| ≤
      (sumAbsDegZ n 2 p : ℝ) * r ^ 2 +
      (sumAbsDegZ n 3 p : ℝ) * r ^ 3 +
      (sumAbsDegZ n 4 p : ℝ) * r ^ 4 := by
  induction p with
  | nil => simp [evalPolyZ, sumAbsDegZ]
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    simp only [allDeg234, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hdeg
    rcases hdeg with ⟨⟨hd2, hd4⟩, htl⟩
    have ihtl := ih htl
    have hm : |evalMono16 n xs c| ≤ r ^ (degMono16Aux n c) :=
      abs_evalMono16Aux_le xs 0 n c r hr (fun k _ hk => hx k (by simpa using hk))
    have hcabs : |(coeff : ℝ)| = (coeff.natAbs : ℝ) := by simp
    have hterm : |(coeff : ℝ) * evalMono16 n xs c| ≤
        (coeff.natAbs : ℝ) * r ^ (degMono16Aux n c) := by
      rw [abs_mul, hcabs]
      exact mul_le_mul_of_nonneg_left hm (Nat.cast_nonneg _)
    have htri : |evalPolyZ n xs ((c, coeff) :: tl)| ≤
        |(coeff : ℝ) * evalMono16 n xs c| + |evalPolyZ n xs tl| := by
      simpa [evalPolyZ] using abs_add_le ((coeff : ℝ) * evalMono16 n xs c) (evalPolyZ n xs tl)
    have hcases : degMono16Aux n c = 2 ∨ degMono16Aux n c = 3 ∨ degMono16Aux n c = 4 := by omega
    rcases hcases with hd | hd | hd <;>
      simp only [sumAbsDegZ, hd, beq_self_eq_true, ↓reduceIte,
        show (2 == 3) = false by decide, show (2 == 4) = false by decide,
        show (3 == 2) = false by decide, show (3 == 4) = false by decide,
        show (4 == 2) = false by decide, show (4 == 3) = false by decide,
        Bool.false_eq_true, Nat.zero_add, Nat.cast_add] at hterm ⊢ <;>
      linarith

/-- Global L1 norm-degree bound for the directional derivative `evalPolyDeriv` of any degree-2..4 `PolyZ`. -/
theorem abs_evalPolyDeriv_le_deg234 (n : Nat) (xs v : Nat → ℝ) (p : PolyZ) (r B : ℝ)
    (hr : 0 ≤ r) (hB : 0 ≤ B)
    (hx : ∀ k, k < n → |xs k| ≤ r) (hv : ∀ k, k < n → |v k| ≤ B)
    (hdeg : allDeg234 n p = true) :
    |evalPolyDeriv n xs v p| ≤
      (2 * (sumAbsDegZ n 2 p : ℝ) * r +
       3 * (sumAbsDegZ n 3 p : ℝ) * r ^ 2 +
       4 * (sumAbsDegZ n 4 p : ℝ) * r ^ 3) * B := by
  induction p with
  | nil => simp [evalPolyDeriv, sumAbsDegZ]
  | cons hd tl ih =>
    rcases hd with ⟨c, coeff⟩
    simp only [allDeg234, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hdeg
    rcases hdeg with ⟨⟨hd2, hd4⟩, htl⟩
    have ihtl := ih htl
    have hm := abs_evalMonoDerivAux_le xs v 0 n c r B hr hB
      (fun k _ hk => hx k (by simpa using hk))
      (fun k _ hk => hv k (by simpa using hk))
    have hcabs : |(coeff : ℝ)| = (coeff.natAbs : ℝ) := by simp
    have hterm : |(coeff : ℝ) * evalMonoDerivAux xs v 0 n c| ≤
        (coeff.natAbs : ℝ) * ((degMono16Aux n c : ℝ) * r ^ (degMono16Aux n c - 1) * B) := by
      rw [abs_mul, hcabs]
      exact mul_le_mul_of_nonneg_left hm (Nat.cast_nonneg _)
    have htri : |evalPolyDeriv n xs v ((c, coeff) :: tl)| ≤
        |(coeff : ℝ) * evalMonoDerivAux xs v 0 n c| + |evalPolyDeriv n xs v tl| := by
      simpa [evalPolyDeriv] using
        abs_add_le ((coeff : ℝ) * evalMonoDerivAux xs v 0 n c) (evalPolyDeriv n xs v tl)
    have hcases : degMono16Aux n c = 2 ∨ degMono16Aux n c = 3 ∨ degMono16Aux n c = 4 := by omega
    rcases hcases with hd | hd | hd
    · simp only [sumAbsDegZ, hd, beq_self_eq_true, ↓reduceIte,
        show (2 == 3) = false by decide, show (2 == 4) = false by decide,
        Bool.false_eq_true, Nat.zero_add, Nat.cast_add] at hterm ⊢
      have hterm' : |(coeff : ℝ) * evalMonoDerivAux xs v 0 n c| ≤ 2 * (coeff.natAbs : ℝ) * r * B := by
        simpa [mul_assoc, mul_left_comm, mul_comm] using hterm
      linarith
    · simp only [sumAbsDegZ, hd, beq_self_eq_true, ↓reduceIte,
        show (3 == 2) = false by decide, show (3 == 4) = false by decide,
        Bool.false_eq_true, Nat.zero_add, Nat.cast_add] at hterm ⊢
      have hterm' : |(coeff : ℝ) * evalMonoDerivAux xs v 0 n c| ≤ 3 * (coeff.natAbs : ℝ) * r ^ 2 * B := by
        simpa [mul_assoc, mul_left_comm, mul_comm] using hterm
      linarith
    · simp only [sumAbsDegZ, hd, beq_self_eq_true, ↓reduceIte,
        show (4 == 2) = false by decide, show (4 == 3) = false by decide,
        Bool.false_eq_true, Nat.zero_add, Nat.cast_add] at hterm ⊢
      have hterm' : |(coeff : ℝ) * evalMonoDerivAux xs v 0 n c| ≤ 4 * (coeff.natAbs : ℝ) * r ^ 3 * B := by
        simpa [mul_assoc, mul_left_comm, mul_comm] using hterm
      linarith

end MFE9Stability.IntGramCert
