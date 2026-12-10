import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import HeavyBallPEP.RecursiveGluing

/-!
# Pure-Kernel Hilbert-Space Heavy-Ball PEP & `UnivSComposable` Certificate Verifier (`HeavyBallPEP.Verifier`)

Zero-`Nat.gcd`, common-denominator pure-integer (`Int` / `Nat`) certificate checker and Hilbert-space
soundness theorems for deterministic time-varying Polyak Heavy-Ball schedules:
- `checkHBUnivSCert_sound`: Pure kernel `decide` (`checkHBUnivSCert cert = true`) certifies
  `UnivSComposable f g (hbBlockOp g cert.paramDen cert.steps) cert.eta.evalR` over **every** real
  inner product space `E` and **every** $1$-smooth convex `(f, g)`.
- `checkHBFullPepCert_sound`: Pure kernel `decide` (`checkHBFullPepCert cert = true`) certifies
  `f (hbBlockOp g cert.paramDen cert.steps x₀) - f xstar ≤ cert.tau.evalR * ‖x₀ - xstar‖ ^ 2`
  over **every** real inner product space `E` and **every** $1$-smooth convex `(f, g)` at `g xstar = 0`.
-/

namespace HeavyBallPEP

/-- Pure kernel-reducible exact rational `(num / den)` with `den > 0`. -/
structure FracQ where
  num : Int
  den : Nat := 1
  deriving DecidableEq, Repr

namespace FracQ

noncomputable def evalR (q : FracQ) : ℝ :=
  (q.num : ℝ) / (if q.den = 0 then 1 else (q.den : ℝ))

def isNonneg (q : FracQ) : Bool := decide (0 ≤ q.num) && decide (0 < q.den)

theorem evalR_nonneg_of_isNonneg (q : FracQ) (h : q.isNonneg = true) : 0 ≤ q.evalR := by
  simp only [isNonneg, Bool.and_eq_true, decide_eq_true_eq] at h
  have hne : q.den ≠ 0 := ne_of_gt h.2
  simp only [evalR, hne, ↓reduceIte]
  have hn : (0 : ℝ) ≤ (q.num : ℝ) := by exact_mod_cast h.1
  have hd : (0 : ℝ) ≤ (q.den : ℝ) := by exact_mod_cast (le_of_lt h.2)
  exact div_nonneg hn hd

end FracQ


open Real
open scoped RealInnerProductSpace
open HeavyBallPEP.RecursiveGluing

/-- Pure-`Bool` kernel-primitive `Nat` comparator avoiding `Decidable`/`dite` proof-term overhead. -/
def cmpNatFast (x y : Nat) : Ordering :=
  if Nat.ble x y then
    if Nat.beq x y then .eq else .lt
  else .gt

theorem cmpNatFast_eq_iff (x y : Nat) : cmpNatFast x y = .eq ↔ x = y := by
  unfold cmpNatFast
  by_cases hle : Nat.ble x y = true
  · by_cases heq : Nat.beq x y = true
    · have hxy : x = y := Nat.beq_eq.mp heq
      subst hxy; simp [hle]
    · have hne : x ≠ y := fun h => heq (Nat.beq_eq.mpr h)
      simp [hle, heq, hne]
  · have hne : x ≠ y := fun h => hle (Nat.ble_eq.mpr (by omega))
    simp [hle, hne]

/-- Deterministic hash bucket balancing `(a, b)` index pairs across `0 .. 63` so `PairTree` height stays `O(log m²)`. -/
def pairBucket (a b : Nat) : Nat := (a * 37 + b * 53) % 64

/-- Balanced total order on `(Nat × Nat)` index pairs using pure `Nat.ble`/`Nat.beq` primitives. -/
def cmpNatPair (a1 b1 a2 b2 : Nat) : Ordering :=
  match cmpNatFast (pairBucket a1 b1) (pairBucket a2 b2) with
  | .eq =>
    match cmpNatFast a1 a2 with
    | .eq => cmpNatFast b1 b2
    | ord => ord
  | ord => ord

theorem cmpNatPair_eq_iff (a1 b1 a2 b2 : Nat) :
    cmpNatPair a1 b1 a2 b2 = .eq ↔ a1 = a2 ∧ b1 = b2 := by
  constructor
  · intro h
    unfold cmpNatPair at h
    cases h0 : cmpNatFast (pairBucket a1 b1) (pairBucket a2 b2) <;> rw [h0] at h
    · contradiction
    · cases h1 : cmpNatFast a1 a2 <;> rw [h1] at h
      · contradiction
      · exact ⟨(cmpNatFast_eq_iff a1 a2).mp h1, (cmpNatFast_eq_iff b1 b2).mp h⟩
      · contradiction
    · contradiction
  · rintro ⟨rfl, rfl⟩
    have h0 : cmpNatFast (pairBucket a1 b1) (pairBucket a1 b1) = .eq := (cmpNatFast_eq_iff _ _).mpr rfl
    have h1 : cmpNatFast a1 a1 = .eq := (cmpNatFast_eq_iff _ _).mpr rfl
    have h2 : cmpNatFast b1 b1 = .eq := (cmpNatFast_eq_iff _ _).mpr rfl
    simp [cmpNatPair, h0, h1, h2]

/-- Pure-`Bool` zero check on `Int` avoiding `DecidableEq` proof objects in kernel WHNF. -/
def isZeroInt : Int → Bool
  | Int.ofNat n => Nat.beq n 0
  | Int.negSucc _ => false

theorem isZeroInt_eq_true_iff (z : Int) : isZeroInt z = true ↔ z = 0 := by
  cases z with
  | ofNat n =>
    cases n with
    | zero => decide
    | succ k =>
      constructor
      · intro h; injection h
      · intro h; injection h with hk; omega
  | negSucc n =>
    constructor
    · intro h; injection h
    · intro h; injection h

/-- Force `z : Int` to a 3-node literal GMP term before passing it to `k`, preventing lazy
    `Int.add`/`Int.mul` expression DAG growth inside tree/list constructors during kernel `decide`. -/
def withStrictInt {α : Type} (z : Int) (k : Int → α) : α :=
  match z with
  | Int.ofNat 0 => k (Int.ofNat 0)
  | Int.ofNat (Nat.succ n) => k (Int.ofNat (Nat.succ n))
  | Int.negSucc 0 => k (Int.negSucc 0)
  | Int.negSucc (Nat.succ n) => k (Int.negSucc (Nat.succ n))

@[simp] theorem withStrictInt_eq {α : Type} (z : Int) (k : Int → α) :
    withStrictInt z k = k z := by
  cases z with
  | ofNat m => cases m <;> rfl
  | negSucc m => cases m <;> rfl

/-- Strict-WHNF binary search tree accumulating integer coefficients of inner products `⟪v a, v b⟫`. -/
inductive PairTree where
  | leaf : PairTree
  | node : PairTree → Nat → Nat → Int → PairTree → PairTree
  deriving Repr

namespace PairTree

section Eval
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

noncomputable def evalR (v : Nat → E) : PairTree → ℝ
  | .leaf => 0
  | .node l a b c r => l.evalR v + (c : ℝ) * ⟪v a, v b⟫ + r.evalR v

end Eval

def mkNodeStrictL (l : PairTree) (a b : Nat) (c : Int) (r : PairTree) : PairTree :=
  match l with
  | .leaf => .node .leaf a b c r
  | .node ll la lb lc lr => .node (.node ll la lb lc lr) a b c r

def mkNodeStrictR (l : PairTree) (a b : Nat) (c : Int) (r : PairTree) : PairTree :=
  match r with
  | .leaf => .node l a b c .leaf
  | .node rl ra rb rc rr => .node l a b c (.node rl ra rb rc rr)

@[simp] theorem mkNodeStrictL_eq (l : PairTree) (a b : Nat) (c : Int) (r : PairTree) :
    mkNodeStrictL l a b c r = .node l a b c r := by
  cases l <;> rfl

@[simp] theorem mkNodeStrictR_eq (l : PairTree) (a b : Nat) (c : Int) (r : PairTree) :
    mkNodeStrictR l a b c r = .node l a b c r := by
  cases r <;> rfl

/-- Recursive inner loop assuming `d` is already a forced nonzero GMP literal. -/
def insertOrdAux (a b : Nat) (d : Int) : PairTree → PairTree
  | .leaf => .node .leaf a b d .leaf
  | .node l a' b' c' r =>
    match cmpNatPair a b a' b' with
    | .lt => mkNodeStrictL (l.insertOrdAux a b d) a' b' c' r
    | .gt => mkNodeStrictR l a' b' c' (r.insertOrdAux a b d)
    | .eq =>
      withStrictInt (c' + d) fun cn =>
        .node l a' b' cn r

/-- Insert `(a, b, δ)` forcing `δ` once at entry and traversing a hash-balanced BST. -/
def insertOrd (a b : Nat) (δ : Int) (tr : PairTree) : PairTree :=
  withStrictInt δ fun d =>
    if isZeroInt d then tr else tr.insertOrdAux a b d

def insertSym (a b : Nat) (δ : Int) (tr : PairTree) : PairTree :=
  if Nat.ble a b then tr.insertOrd a b δ else tr.insertOrd b a δ

def allZero : PairTree → Bool
  | .leaf => true
  | .node l _ _ c r => isZeroInt c && l.allZero && r.allZero

section Lemmas
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem evalR_insertOrdAux (v : Nat → E) (a b : Nat) (d : Int) (tr : PairTree) :
    (tr.insertOrdAux a b d).evalR v = tr.evalR v + (d : ℝ) * ⟪v a, v b⟫ := by
  induction tr with
  | leaf => simp [insertOrdAux, evalR]
  | node l a' b' c' r ihl ihr =>
    simp only [insertOrdAux]
    cases hcmp : cmpNatPair a b a' b'
    · simp only [mkNodeStrictL_eq, evalR, ihl]; ring
    · obtain ⟨ha, hbeq⟩ := (cmpNatPair_eq_iff a b a' b').mp hcmp
      subst ha hbeq
      simp only [withStrictInt_eq, evalR, Int.cast_add]
      ring
    · simp only [mkNodeStrictR_eq, evalR, ihr]; ring

theorem evalR_insertOrd (v : Nat → E) (a b : Nat) (δ : Int) (tr : PairTree) :
    (tr.insertOrd a b δ).evalR v = tr.evalR v + (δ : ℝ) * ⟪v a, v b⟫ := by
  unfold insertOrd
  simp only [withStrictInt_eq]
  cases hz : isZeroInt δ
  · simp [evalR_insertOrdAux]
  · have h0 : δ = 0 := (isZeroInt_eq_true_iff δ).mp hz
    subst h0; simp

theorem evalR_insertSym (v : Nat → E) (a b : Nat) (δ : Int) (tr : PairTree) :
    (tr.insertSym a b δ).evalR v = tr.evalR v + (δ : ℝ) * ⟪v a, v b⟫ := by
  unfold insertSym
  cases hle : Nat.ble a b
  · simp only [Bool.false_eq_true, ↓reduceIte, evalR_insertOrd, real_inner_comm (v a) (v b)]
  · simp only [↓reduceIte, evalR_insertOrd]

theorem evalR_eq_zero_of_allZero (v : Nat → E) (tr : PairTree) (hz : tr.allZero = true) :
    tr.evalR v = 0 := by
  induction tr with
  | leaf => rfl
  | node l a b c r ihl ihr =>
    simp only [allZero, Bool.and_eq_true, isZeroInt_eq_true_iff] at hz
    rcases hz with ⟨⟨hc, hl⟩, hr⟩
    subst hc
    simp [evalR, ihl hl, ihr hr]

end Lemmas
end PairTree

/-- Strict-WHNF binary search tree accumulating integer coefficients of scalar function values `fv p`. -/
inductive FTree where
  | leaf : FTree
  | node : FTree → Nat → Int → FTree → FTree
  deriving Repr

namespace FTree

noncomputable def evalR (fv : Nat → ℝ) : FTree → ℝ
  | .leaf => 0
  | .node l p c r => l.evalR fv + (c : ℝ) * fv p + r.evalR fv

def mkNodeStrictL (l : FTree) (p : Nat) (c : Int) (r : FTree) : FTree :=
  match l with
  | .leaf => .node .leaf p c r
  | .node ll lp lc lr => .node (.node ll lp lc lr) p c r

def mkNodeStrictR (l : FTree) (p : Nat) (c : Int) (r : FTree) : FTree :=
  match r with
  | .leaf => .node l p c .leaf
  | .node rl rp rc rr => .node l p c (.node rl rp rc rr)

@[simp] theorem mkNodeStrictL_eq (l : FTree) (p : Nat) (c : Int) (r : FTree) :
    mkNodeStrictL l p c r = .node l p c r := by
  cases l <;> rfl

@[simp] theorem mkNodeStrictR_eq (l : FTree) (p : Nat) (c : Int) (r : FTree) :
    mkNodeStrictR l p c r = .node l p c r := by
  cases r <;> rfl

def insertF (p : Nat) (δ : Int) : FTree → FTree
  | .leaf =>
    withStrictInt δ fun d =>
      if d == 0 then .leaf else .node .leaf p d .leaf
  | .node l p' c' r =>
    withStrictInt δ fun d =>
      if d == 0 then .node l p' c' r
      else
        match compare p p' with
        | .lt => mkNodeStrictL (l.insertF p d) p' c' r
        | .gt => mkNodeStrictR l p' c' (r.insertF p d)
        | .eq =>
          withStrictInt (c' + d) fun cn =>
            if cn == 0 then .node l p' 0 r else .node l p' cn r

def allZero : FTree → Bool
  | .leaf => true
  | .node l _ c r => (c == 0) && l.allZero && r.allZero

theorem evalR_insertF (fv : Nat → ℝ) (p : Nat) (δ : Int) (tr : FTree) :
    (tr.insertF p δ).evalR fv = tr.evalR fv + (δ : ℝ) * fv p := by
  induction tr with
  | leaf =>
    by_cases h0 : δ = 0
    · subst h0; simp [insertF, evalR]
    · simp [insertF, h0, evalR]
  | node l p' c' r ihl ihr =>
    by_cases h0 : δ = 0
    · subst h0; simp [insertF, evalR]
    · have hb : (δ == 0) = false := beq_false_of_ne h0
      simp only [insertF, withStrictInt_eq, hb, Bool.false_eq_true, ↓reduceIte]
      cases hcmp : compare p p'
      · simp only [mkNodeStrictL_eq, evalR, ihl]; ring
      · have hp : p = p' := Nat.compare_eq_eq.mp hcmp
        subst hp
        by_cases hsum : c' + δ = 0
        · have hsb : (c' + δ == 0) = true := beq_iff_eq.mpr hsum
          simp only [hsb, ↓reduceIte, evalR, Int.cast_zero, zero_mul]
          have hcR : (c' : ℝ) + (δ : ℝ) = 0 := by exact_mod_cast hsum
          calc l.evalR fv + 0 + r.evalR fv
              = l.evalR fv + ((c' : ℝ) + (δ : ℝ)) * fv p + r.evalR fv := by rw [hcR, zero_mul]
            _ = l.evalR fv + (c' : ℝ) * fv p + r.evalR fv + (δ : ℝ) * fv p := by ring
        · have hsb : (c' + δ == 0) = false := beq_false_of_ne hsum
          simp only [hsb, Bool.false_eq_true, ↓reduceIte, evalR, Int.cast_add]
          ring
      · simp only [mkNodeStrictR_eq, evalR, ihr]; ring

theorem evalR_eq_zero_of_allZero (fv : Nat → ℝ) (tr : FTree) (hz : tr.allZero = true) :
    tr.evalR fv = 0 := by
  induction tr with
  | leaf => rfl
  | node l p c r ihl ihr =>
    simp only [allZero, Bool.and_eq_true, beq_iff_eq] at hz
    rcases hz with ⟨⟨hc, hl⟩, hr⟩
    subst hc
    simp [evalR, ihl hl, ihr hr]

end FTree

/-- Strict-WHNF left fold over `PairTree` so intermediate tree updates never accumulate lazy thunks. -/
def foldlPT {α : Type} (f : PairTree → α → PairTree) : PairTree → List α → PairTree
  | .leaf, [] => .leaf
  | .node l a b c r, [] => .node l a b c r
  | acc, x :: xs =>
    match f acc x with
    | .leaf => foldlPT f .leaf xs
    | .node l a b c r => foldlPT f (.node l a b c r) xs

@[simp] theorem foldlPT_eq_foldl {α : Type} (f : PairTree → α → PairTree)
    (acc : PairTree) (xs : List α) :
    foldlPT f acc xs = xs.foldl f acc := by
  induction xs generalizing acc with
  | nil => cases acc <;> rfl
  | cons x xs ih =>
    unfold foldlPT
    cases h : f acc x <;> simp [ih, h]

/-- Sparse integer linear combination of basis vectors `∑ (c : ℝ) • v a`. -/
abbrev LinVec := List (Nat × Int)

def scaleLinVec (s : Int) (u : LinVec) : LinVec :=
  if s == 0 then [] else u.map (fun (a, c) => (a, s * c))

def addLinVec (u w : LinVec) : LinVec := u ++ w

def subLinVec (u w : LinVec) : LinVec := u ++ scaleLinVec (-1) w

/-- Insert `(a, c)` into an index-sorted `LinVec`, forcing GMP integer coefficients strictly. -/
def insertLinTerm (a : Nat) (c : Int) : LinVec → LinVec
  | [] =>
    withStrictInt c fun cs =>
      if cs == 0 then [] else [(a, cs)]
  | (a', c') :: rest =>
    withStrictInt c fun cs =>
      if cs == 0 then (a', c') :: rest
      else
        match compare a a' with
        | .lt => (a, cs) :: (a', c') :: rest
        | .eq =>
          withStrictInt (c' + cs) fun cn =>
            if cn == 0 then rest else (a', cn) :: rest
        | .gt =>
          match insertLinTerm a cs rest with
          | [] => [(a', c')]
          | rhd :: rtl => (a', c') :: rhd :: rtl

/-- Canonicalize a `LinVec` strictly so its length stays bounded by `≤ m + 2` with literal GMP coefficients. -/
def normLinVec : LinVec → LinVec
  | [] => []
  | (a, c) :: rest =>
    match normLinVec rest with
    | [] => insertLinTerm a c []
    | rhd :: rtl => insertLinTerm a c (rhd :: rtl)

def addInnerLinVec (w : Int) (u1 u2 : LinVec) (tr : PairTree) : PairTree :=
  withStrictInt w fun ws =>
    if ws == 0 then tr
    else
      foldlPT (fun acc1 (a1, c1) =>
        withStrictInt (ws * c1) fun wc1 =>
          if wc1 == 0 then acc1
          else foldlPT (fun acc2 (a2, c2) => acc2.insertSym a1 a2 (wc1 * c2)) acc1 u2) tr u1

def addNormSqLinVec (w : Int) (u : LinVec) (tr : PairTree) : PairTree :=
  addInnerLinVec w u u tr

section LinVecLemmas
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

noncomputable def evalLinVec (v : Nat → E) : LinVec → E
  | [] => 0
  | (a, c) :: rest => (c : ℝ) • v a + evalLinVec v rest

theorem evalLinVec_add (v : Nat → E) (u w : LinVec) :
    evalLinVec v (addLinVec u w) = evalLinVec v u + evalLinVec v w := by
  induction u with
  | nil => simp [addLinVec, evalLinVec]
  | cons hd tl ih =>
    rcases hd with ⟨a, c⟩
    simp only [addLinVec, List.cons_append, evalLinVec]
    change (c : ℝ) • v a + evalLinVec v (addLinVec tl w) = _
    rw [ih, add_assoc]

theorem evalLinVec_scale (v : Nat → E) (s : Int) (u : LinVec) :
    evalLinVec v (scaleLinVec s u) = (s : ℝ) • evalLinVec v u := by
  by_cases hs : s = 0
  · subst hs; simp [scaleLinVec, evalLinVec]
  · have hsb : (s == 0) = false := beq_false_of_ne hs
    simp only [scaleLinVec, hsb, Bool.false_eq_true, ↓reduceIte]
    induction u with
    | nil => simp [evalLinVec]
    | cons hd tl ih =>
      rcases hd with ⟨a, c⟩
      simp only [List.map_cons, evalLinVec, ih, Int.cast_mul, smul_add, mul_smul]

theorem evalLinVec_sub (v : Nat → E) (u w : LinVec) :
    evalLinVec v (subLinVec u w) = evalLinVec v u - evalLinVec v w := by
  unfold subLinVec
  change evalLinVec v (addLinVec u (scaleLinVec (-1) w)) = _
  rw [evalLinVec_add, evalLinVec_scale]
  simp [sub_eq_add_neg]

theorem evalLinVec_insertLinTerm (v : Nat → E) (a : Nat) (c : Int) (u : LinVec) :
    evalLinVec v (insertLinTerm a c u) = (c : ℝ) • v a + evalLinVec v u := by
  induction u with
  | nil =>
    by_cases hc : c = 0
    · subst hc; simp [insertLinTerm, evalLinVec]
    · simp [insertLinTerm, hc, evalLinVec]
  | cons hd rest ih =>
    rcases hd with ⟨a', c'⟩
    by_cases hc : c = 0
    · subst hc; simp [insertLinTerm, evalLinVec]
    · have hcb : (c == 0) = false := beq_false_of_ne hc
      simp only [insertLinTerm, withStrictInt_eq, hcb, Bool.false_eq_true, ↓reduceIte]
      cases hcmp : compare a a'
      · simp [evalLinVec]
      · have ha : a = a' := Nat.compare_eq_eq.mp hcmp
        subst ha
        by_cases hsum : c' + c = 0
        · have hsb : (c' + c == 0) = true := beq_iff_eq.mpr hsum
          simp only [hsb, ↓reduceIte, evalLinVec]
          have hcR : (c' : ℝ) + (c : ℝ) = 0 := by exact_mod_cast hsum
          calc evalLinVec v rest
              = ((c' : ℝ) + (c : ℝ)) • v a + evalLinVec v rest := by rw [hcR, zero_smul, zero_add]
            _ = (c : ℝ) • v a + ((c' : ℝ) • v a + evalLinVec v rest) := by rw [add_smul]; abel
        · have hsb : (c' + c == 0) = false := beq_false_of_ne hsum
          simp only [hsb, Bool.false_eq_true, ↓reduceIte, evalLinVec, Int.cast_add, add_smul]
          abel
      · have hsplit : evalLinVec v (match insertLinTerm a c rest with
            | [] => [(a', c')]
            | rhd :: rtl => (a', c') :: rhd :: rtl) =
            (c' : ℝ) • v a' + evalLinVec v (insertLinTerm a c rest) := by
          cases insertLinTerm a c rest <;> simp [evalLinVec]
        rw [hsplit, ih, evalLinVec]
        abel

theorem evalLinVec_normLinVec (v : Nat → E) (u : LinVec) :
    evalLinVec v (normLinVec u) = evalLinVec v u := by
  induction u with
  | nil => rfl
  | cons hd rest ih =>
    rcases hd with ⟨a, c⟩
    simp only [normLinVec]
    have hnr : evalLinVec v (match normLinVec rest with
        | [] => insertLinTerm a c []
        | rhd :: rtl => insertLinTerm a c (rhd :: rtl)) =
        evalLinVec v (insertLinTerm a c (normLinVec rest)) := by
      cases normLinVec rest <;> rfl
    rw [hnr, evalLinVec_insertLinTerm, ih, evalLinVec]

theorem evalR_addInnerLinVec (v : Nat → E) (w : Int) (u1 u2 : LinVec) (tr : PairTree) :
    (addInnerLinVec w u1 u2 tr).evalR v =
      tr.evalR v + (w : ℝ) * ⟪evalLinVec v u1, evalLinVec v u2⟫ := by
  unfold addInnerLinVec
  simp only [withStrictInt_eq]
  by_cases hw : w = 0
  · subst hw; simp
  · have hwb : (w == 0) = false := beq_false_of_ne hw
    simp only [hwb, Bool.false_eq_true, ↓reduceIte, foldlPT_eq_foldl]
    have hinner : ∀ (l2 : LinVec) (acc : PairTree) (a1 : Nat) (wc1 : Int),
        (l2.foldl (fun a2 (p2 : Nat × Int) => a2.insertSym a1 p2.1 (wc1 * p2.2)) acc).evalR v =
          acc.evalR v + (wc1 : ℝ) * ⟪v a1, evalLinVec v l2⟫ := by
      intro l2
      induction l2 with
      | nil => intro acc a1 wc1; simp [evalLinVec]
      | cons hd2 tl2 ih2 =>
        intro acc a1 wc1
        rcases hd2 with ⟨a2, c2⟩
        simp only [List.foldl_cons, ih2, PairTree.evalR_insertSym, evalLinVec,
          inner_add_right, real_inner_smul_right, Int.cast_mul]
        ring
    have houter : ∀ (l1 : LinVec) (acc : PairTree),
        (l1.foldl (fun a1 (p1 : Nat × Int) =>
          let wc1 : Int := w * p1.2
          if wc1 == 0 then a1
          else u2.foldl (fun a2 (p2 : Nat × Int) => a2.insertSym p1.1 p2.1 (wc1 * p2.2)) a1) acc).evalR v =
        acc.evalR v + (w : ℝ) * ⟪evalLinVec v l1, evalLinVec v u2⟫ := by
      intro l1
      induction l1 with
      | nil => intro acc; simp [evalLinVec]
      | cons hd1 tl1 ih1 =>
        intro acc
        rcases hd1 with ⟨a1, c1⟩
        simp only [List.foldl_cons]
        by_cases hwc : w * c1 = 0
        · have hwcb : (w * c1 == 0) = true := beq_iff_eq.mpr hwc
          simp only [hwcb, ↓reduceIte, ih1, evalLinVec, inner_add_left, real_inner_smul_left]
          have hwcR : (w : ℝ) * (c1 : ℝ) = 0 := by exact_mod_cast hwc
          calc acc.evalR v + (w : ℝ) * ⟪evalLinVec v tl1, evalLinVec v u2⟫
              = acc.evalR v + ((w : ℝ) * (c1 : ℝ)) * ⟪v a1, evalLinVec v u2⟫ +
                  (w : ℝ) * ⟪evalLinVec v tl1, evalLinVec v u2⟫ := by rw [hwcR]; ring
            _ = acc.evalR v + (w : ℝ) * ((c1 : ℝ) * ⟪v a1, evalLinVec v u2⟫ +
                  ⟪evalLinVec v tl1, evalLinVec v u2⟫) := by ring
        · have hwcb : (w * c1 == 0) = false := beq_false_of_ne hwc
          simp only [hwcb, Bool.false_eq_true, ↓reduceIte, ih1, hinner, evalLinVec,
            inner_add_left, real_inner_smul_left, Int.cast_mul]
          ring
    exact houter u1 tr

theorem evalR_addNormSqLinVec (v : Nat → E) (w : Int) (u : LinVec) (tr : PairTree) :
    (addNormSqLinVec w u tr).evalR v = tr.evalR v + (w : ℝ) * ‖evalLinVec v u‖ ^ 2 := by
  unfold addNormSqLinVec
  rw [evalR_addInnerLinVec, real_inner_self_eq_norm_sq]

end LinVecLemmas

/-! ## Hilbert-Space Time-Varying Heavy-Ball Trajectory & Exact Integer Basis Rollout -/

section HeavyBallRollout
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Deterministic time-varying Heavy-Ball trajectory on `E` with rational parameters
    `(γ_k, β_k) = (gn / P, bn / P)`:
    `x_0 = x₀`, `x_{k+1} = x_k + (bn / P) • (x_k - x_{prev}) - (gn / P) • g(x_k)`. -/
noncomputable def hbIter (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ : E) : Nat → E
  | 0 => x₀
  | k + 1 =>
    let (gn, bn) := steps.getD k (0, 0)
    let xCur := hbIter g P steps x₀ k
    let xPrev := match k with | 0 => x₀ | k' + 1 => hbIter g P steps x₀ k'
    xCur + ((bn : ℝ) / (P : ℝ)) • (xCur - xPrev) - ((gn : ℝ) / (P : ℝ)) • g xCur

/-- End-to-end `m`-step Heavy-Ball operator `T : E → E` (`m = steps.length`). -/
noncomputable def hbBlockOp (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ : E) : E :=
  hbIter g P steps x₀ steps.length

/-- Basis vector map `[x₀ - z, g(x_0), ..., g(x_m), g(z)]` on `E`. -/
noncomputable def hbBasis (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ z : E) : Nat → E
  | 0 => x₀ - z
  | k + 1 =>
    if k ≤ steps.length then g (hbIter g P steps x₀ k)
    else if k = steps.length + 1 then g z
    else 0

/-- Point index map: `0 .. m` map to `x_0 .. x_m`; `m + 1` maps to reference point `z`. -/
noncomputable def hbPoint (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ z : E) (p : Nat) : E :=
  if p ≤ steps.length then hbIter g P steps x₀ p else z

/-- Function-value map `[f(x_0), ..., f(x_m), f(z)]`. -/
noncomputable def hbFVal (f : E → ℝ) (g : E → E) (P : Nat) (steps : List (Int × Int))
    (x₀ z : E) (p : Nat) : ℝ :=
  f (hbPoint g P steps x₀ z p)

end HeavyBallRollout

/-- Linear-time `O(k)` normalized rollout `(Z_k, Z_{k-1})` keeping `|Z_k| ≤ k + 1` (eliminating Fibonacci blowup). -/
def hbZPair (P : Nat) (steps : List (Int × Int)) : Nat → LinVec × LinVec
  | 0 => ([(0, 1)], [(0, 1)])
  | k + 1 =>
    let (zk, zprev) := hbZPair P steps k
    let (gn, bn) := steps.getD k (0, 0)
    let pI : Int := (P : Int)
    let znext :=
      match k with
      | 0 => normLinVec (addLinVec (scaleLinVec pI zk) [(1, -gn)])
      | k' + 1 =>
        let pk1 : Int := pI ^ (k' + 1)
        normLinVec (addLinVec (subLinVec (scaleLinVec (pI + bn) zk) (scaleLinVec (bn * pI) zprev))
          [(k' + 2, -(gn * pk1))])
    (znext, zk)

/-- Pure-integer rollout `Z_k` satisfying `evalLinVec (hbBasis ...) (hbZVec P steps k) = (P^k) • (x_k - z)`. -/
def hbZVec (P : Nat) (steps : List (Int × Int)) (k : Nat) : LinVec :=
  (hbZPair P steps k).1

private theorem hbZVec_zero (P : Nat) (steps : List (Int × Int)) :
    hbZVec P steps 0 = [(0, 1)] := rfl

private theorem hbZVec_one (P : Nat) (steps : List (Int × Int)) :
    hbZVec P steps 1 =
      normLinVec (addLinVec (scaleLinVec (P : Int) (hbZVec P steps 0))
        [(1, -(steps.getD 0 (0, 0)).1)]) := rfl

private theorem hbZVec_succ_succ (P : Nat) (steps : List (Int × Int)) (k' : Nat) :
    hbZVec P steps (k' + 1 + 1) =
      let (gn, bn) := steps.getD (k' + 1) (0, 0)
      let pI : Int := (P : Int)
      let pk1 : Int := pI ^ (k' + 1)
      normLinVec (addLinVec
        (subLinVec (scaleLinVec (pI + bn) (hbZVec P steps (k' + 1)))
          (scaleLinVec (bn * pI) (hbZVec P steps k')))
        [(k' + 2, -(gn * pk1))]) := rfl

/-- Uniform-scale (`SX = P^m`) canonical integer vector for `hbPoint p - z` (`p = 0 .. m + 1`). -/
def hbPointVec (P : Nat) (steps : List (Int × Int)) (p : Nat) : LinVec :=
  let m := steps.length
  if p ≤ m then normLinVec (scaleLinVec ((P : Int) ^ (m - p)) (hbZVec P steps p)) else []

/-- Unit-scale integer vector for `g(hbPoint p)` (`p = 0 .. m + 1`). -/
def hbGradVec (m p : Nat) : LinVec :=
  if p ≤ m + 1 then [(p + 1, 1)] else []

section RolloutSoundness
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem evalLinVec_hbZVec (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ z : E)
    (hP : 0 < P) :
    ∀ k, k ≤ steps.length →
      evalLinVec (hbBasis g P steps x₀ z) (hbZVec P steps k) =
        ((P : ℝ) ^ k) • (hbIter g P steps x₀ k - z) := by
  intro k
  induction k using Nat.strongRecOn with
  | ind n ih =>
    intro hn
    have hPR : (P : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt hP)
    cases n with
    | zero =>
      simp [hbZVec_zero, evalLinVec, hbBasis, hbIter]
    | succ k0 =>
      cases k0 with
      | zero =>
        rw [hbZVec_one]
        simp only [evalLinVec_normLinVec, hbZVec_zero, evalLinVec_add, evalLinVec_scale,
          evalLinVec, hbBasis, Nat.zero_le, ↓reduceIte, hbIter, sub_self, smul_zero, add_zero,
          Int.cast_natCast, Int.cast_neg, Int.cast_one, one_smul, zero_add, pow_one]
        set gn := (steps.getD 0 (0, 0)).1
        have hdiv : (P : ℝ) * ((gn : ℝ) / (P : ℝ)) = (gn : ℝ) := mul_div_cancel₀ _ hPR
        calc (P : ℝ) • (x₀ - z) + (-(gn : ℝ)) • g x₀
            = (P : ℝ) • (x₀ - z) - ((P : ℝ) * ((gn : ℝ) / (P : ℝ))) • g x₀ := by
                rw [hdiv, neg_smul, ← sub_eq_add_neg]
          _ = (P : ℝ) • ((x₀ - z) - ((gn : ℝ) / (P : ℝ)) • g x₀) := by rw [mul_smul, ← smul_sub]
          _ = (P : ℝ) • (x₀ - ((gn : ℝ) / (P : ℝ)) • g x₀ - z) := by congr 1; abel
      | succ k' =>
        have hk1_lt : k' + 1 < k' + 1 + 1 := Nat.lt_succ_self _
        have hk0_lt : k' < k' + 1 + 1 := Nat.lt_trans (Nat.lt_succ_self _) hk1_lt
        have hk1_le : k' + 1 ≤ steps.length := Nat.le_of_succ_le hn
        have hk0_le : k' ≤ steps.length := Nat.le_of_succ_le hk1_le
        have ih1 := ih (k' + 1) hk1_lt hk1_le
        have ih0 := ih k' hk0_lt hk0_le
        rw [hbZVec_succ_succ]
        dsimp only
        simp only [evalLinVec_normLinVec, evalLinVec_add, evalLinVec_sub, evalLinVec_scale]
        rw [ih1, ih0]
        have hbasis : evalLinVec (hbBasis g P steps x₀ z)
            [(k' + 2, -((steps.getD (k' + 1) (0, 0)).1 * ((P : Int) ^ (k' + 1))))] =
            (-(((steps.getD (k' + 1) (0, 0)).1 : ℝ) * ((P : ℝ) ^ (k' + 1)))) •
              g (hbIter g P steps x₀ (k' + 1)) := by
          have hidx : k' + 2 = (k' + 1) + 1 := by omega
          rw [hidx]
          simp [evalLinVec, hbBasis, hk1_le]
        rw [hbasis]
        set gn : ℝ := ((steps.getD (k' + 1) (0, 0)).1 : ℝ)
        set bn : ℝ := ((steps.getD (k' + 1) (0, 0)).2 : ℝ)
        set xc : E := hbIter g P steps x₀ (k' + 1)
        set xp : E := hbIter g P steps x₀ k'
        have hstep : hbIter g P steps x₀ (k' + 1 + 1) - z =
            (xc - z) + (bn / (P : ℝ)) • ((xc - z) - (xp - z)) - (gn / (P : ℝ)) • g xc := by
          simp only [hbIter]
          change xc + (bn / (P : ℝ)) • (xc - xp) - (gn / (P : ℝ)) • g xc - z = _
          have hsub : xc - xp = (xc - z) - (xp - z) := by abel
          rw [hsub]
          abel
        rw [hstep]
        simp only [Int.cast_add, Int.cast_mul, Int.cast_natCast, smul_smul, smul_sub, smul_add]
        have hc1 : ((P : ℝ) + bn) * (P : ℝ) ^ (k' + 1) =
            (P : ℝ) ^ (k' + 1 + 1) + (P : ℝ) ^ (k' + 1 + 1) * (bn / (P : ℝ)) := by
          rw [pow_succ, pow_succ]; field_simp; ring
        have hc2 : (bn * (P : ℝ)) * (P : ℝ) ^ k' =
            (P : ℝ) ^ (k' + 1 + 1) * (bn / (P : ℝ)) := by
          rw [pow_succ, pow_succ]; field_simp
        have hc3 : -(gn * (P : ℝ) ^ (k' + 1)) = -((P : ℝ) ^ (k' + 1 + 1) * (gn / (P : ℝ))) := by
          rw [pow_succ, pow_succ]; field_simp; ring
        rw [hc1, hc2, hc3]
        simp only [add_smul, neg_smul]
        abel

theorem evalLinVec_hbPointVec (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ z : E)
    (hP : 0 < P) (p : Nat) (_hp : p ≤ steps.length + 1) :
    evalLinVec (hbBasis g P steps x₀ z) (hbPointVec P steps p) =
      ((P : ℝ) ^ steps.length) • (hbPoint g P steps x₀ z p - z) := by
  unfold hbPointVec hbPoint
  by_cases hle : p ≤ steps.length
  · simp only [hle, ↓reduceIte, evalLinVec_normLinVec, evalLinVec_scale,
      evalLinVec_hbZVec g P steps x₀ z hP p hle,
      Int.cast_pow, Int.cast_natCast, smul_smul, ← pow_add, Nat.sub_add_cancel hle]
  · simp [hle, evalLinVec]

theorem evalLinVec_hbGradVec (g : E → E) (P : Nat) (steps : List (Int × Int)) (x₀ z : E)
    (p : Nat) (hp : p ≤ steps.length + 1) :
    evalLinVec (hbBasis g P steps x₀ z) (hbGradVec steps.length p) =
      g (hbPoint g P steps x₀ z p) := by
  unfold hbGradVec hbPoint
  simp only [hp, ↓reduceIte, evalLinVec, Int.cast_one, one_smul, add_zero, hbBasis]
  by_cases hle : p ≤ steps.length
  · simp [hle]
  · have heq : p = steps.length + 1 := by omega
    simp [heq]

end RolloutSoundness

/-! ## Pure-Kernel Exact Integer-Scaled `UnivSComposable` & Full-PEP Certificate Checkers -/

/-- One rational Hilbert-space SOS square `w * ‖(1 / qScale) • evalLinVec v qVec‖²`. -/
structure HBSOSSquare where
  weight : FracQ
  qScale : Nat
  qVec : LinVec
  deriving Repr

/-- Exact rational $\star$-sparse `UnivSComposable` certificate for an `m`-step Heavy-Ball block. -/
structure HBUnivSCert where
  paramDen : Nat
  steps : List (Int × Int)
  eta : FracQ
  commonDen : Nat
  lamStar : List FracQ
  lamInt : List (Nat × Nat × FracQ)
  squares : List HBSOSSquare
  deriving Repr

/-- Exact rational full-PEP certificate for an `N`-step Heavy-Ball schedule (`g xstar = 0`). -/
structure HBFullPepCert where
  paramDen : Nat
  steps : List (Int × Int)
  tau : FracQ
  commonDen : Nat
  lamPairs : List (Nat × Nat × FracQ)
  squares : List HBSOSSquare
  deriving Repr

/-- Convert `num / den` (`den > 0`, `D % den == 0`) to exact `D`-scaled integer `num * (D / den)`. -/
def scaleExactInt (D : Nat) (num : Int) (den : Nat) : Option Int :=
  if decide (0 < den) && (D % den == 0) then
    withStrictInt (num * ((D / den : Nat) : Int)) fun z => some z
  else
    none

theorem scaleExactInt_spec {D : Nat} {num : Int} {den : Nat} {z : Int}
    (h : scaleExactInt D num den = some z) :
    0 < den ∧ (z : ℝ) = (D : ℝ) * ((num : ℝ) / (den : ℝ)) := by
  unfold scaleExactInt at h
  simp only [withStrictInt_eq] at h
  split at h
  · rename_i hcond
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hcond
    injection h with hz
    subst hz
    refine ⟨hcond.1, ?_⟩
    have hdvd : den ∣ D := Nat.dvd_of_mod_eq_zero hcond.2
    have hmul : ((D / den : Nat) : ℝ) * (den : ℝ) = (D : ℝ) := by
      exact_mod_cast Nat.div_mul_cancel hdvd
    have hdenR : (den : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt hcond.1)
    simp only [Int.cast_mul, Int.cast_natCast]
    rw [eq_comm, mul_div_assoc', div_eq_iff hdenR, ← hmul]
    ring
  · contradiction

/-- Subtract `(2 * D * SX^2) * λ * coerciveDefect(pt_i, pt_j)` from `(ft, pt)`. -/
def subDefectScaled (D : Nat) (SX : Int) (Y : Nat → LinVec) (G : Nat → LinVec)
    (m1 i j : Nat) (lam : FracQ) (acc : FTree × PairTree) : Option (FTree × PairTree) :=
  if !(decide (i ≤ m1) && decide (j ≤ m1) && lam.isNonneg) then none
  else
    match scaleExactInt D lam.num lam.den with
    | none => none
    | some L =>
      let sx2 : Int := SX * SX
      let ft1 := (acc.1.insertF j (-(2 * L * sx2))).insertF i (2 * L * sx2)
      let dY := subLinVec (Y j) (Y i)
      let dG := subLinVec (G i) (G j)
      let pt1 := addInnerLinVec (2 * L * SX) (G i) dY acc.2
      let pt2 := addNormSqLinVec (L * sx2) dG pt1
      some (ft1, pt2)

/-- Subtract `(2 * D * SX^2) * sq.weight * ‖(1 / sq.qScale) • qVec‖²` from `pt`. -/
def subSquareScaled (D : Nat) (SX : Int) (sq : HBSOSSquare) (pt : PairTree) : Option PairTree :=
  if !(sq.weight.isNonneg && decide (0 < sq.qScale)) then none
  else
    let denSq : Nat := sq.weight.den * sq.qScale * sq.qScale
    match scaleExactInt D sq.weight.num denSq with
    | none => none
    | some W =>
      let sx2 : Int := SX * SX
      some (addNormSqLinVec (-(2 * W * sx2)) sq.qVec pt)

def foldOption {α β : Type} (f : β → α → Option α) : Option α → List β → Option α
  | none, _ => none
  | some a, [] => some a
  | some a, b :: rest => foldOption f (f b a) rest

/-- Strict-WHNF fold over `List HBSOSSquare` forcing the accumulator `PairTree` after every square. -/
def foldOptionPT (f : HBSOSSquare → PairTree → Option PairTree) :
    Option PairTree → List HBSOSSquare → Option PairTree
  | none, _ => none
  | some pt, [] => some pt
  | some pt, sq :: rest =>
    match f sq pt with
    | none => none
    | some .leaf => foldOptionPT f (some .leaf) rest
    | some (.node l a b c r) => foldOptionPT f (some (.node l a b c r)) rest

@[simp] theorem foldOptionPT_eq (f : HBSOSSquare → PairTree → Option PairTree)
    (opt : Option PairTree) (sqs : List HBSOSSquare) :
    foldOptionPT f opt sqs = foldOption f opt sqs := by
  induction sqs generalizing opt with
  | nil => cases opt <;> rfl
  | cons sq rest ih =>
    cases opt with
    | none => rfl
    | some pt =>
      simp only [foldOptionPT, foldOption]
      cases h : f sq pt with
      | none => cases rest <;> rfl
      | some pt' => cases pt' <;> exact ih _

/-- Strict-WHNF fold over multiplier triples forcing `(FTree × PairTree)` after every defect. -/
def foldOptionFTPT (f : (Nat × Nat × FracQ) → (FTree × PairTree) → Option (FTree × PairTree)) :
    Option (FTree × PairTree) → List (Nat × Nat × FracQ) → Option (FTree × PairTree)
  | none, _ => none
  | some acc, [] => some acc
  | some acc, trp :: rest =>
    match f trp acc with
    | none => none
    | some (.leaf, .leaf) => foldOptionFTPT f (some (.leaf, .leaf)) rest
    | some (.leaf, .node l a b c r) => foldOptionFTPT f (some (.leaf, .node l a b c r)) rest
    | some (.node fl fp fc fr, .leaf) => foldOptionFTPT f (some (.node fl fp fc fr, .leaf)) rest
    | some (.node fl fp fc fr, .node l a b c r) =>
      foldOptionFTPT f (some (.node fl fp fc fr, .node l a b c r)) rest

@[simp] theorem foldOptionFTPT_eq
    (f : (Nat × Nat × FracQ) → (FTree × PairTree) → Option (FTree × PairTree))
    (opt : Option (FTree × PairTree)) (trps : List (Nat × Nat × FracQ)) :
    foldOptionFTPT f opt trps = foldOption f opt trps := by
  induction trps generalizing opt with
  | nil => cases opt <;> rfl
  | cons trp rest ih =>
    cases opt with
    | none => rfl
    | some acc =>
      simp only [foldOptionFTPT, foldOption]
      cases h : f trp acc with
      | none => cases rest <;> rfl
      | some p =>
        rcases p with ⟨ft', pt'⟩
        cases ft' <;> cases pt' <;> exact ih _

/-- Pure-kernel `Bool` verifier for `HBUnivSCert` (zero `Nat.gcd`, 100% GMP `Int`/`Nat` primitives). -/
def checkHBUnivSCert (cert : HBUnivSCert) : Bool :=
  let P := cert.paramDen
  let m := cert.steps.length
  let D := cert.commonDen
  let en := cert.eta.num
  let ed := cert.eta.den
  if !(decide (0 < P) && decide (0 < D) && decide (0 < en) && decide (0 < ed) &&
       decide (en < (ed : Int)) && decide (cert.lamStar.length == m)) then
    false
  else
    match scaleExactInt D 1 (ed * ed) with
    | none => false
    | some Keta =>
      let SX : Int := (P : Int) ^ m
      let sx2 : Int := SX * SX
      let Y := hbPointVec P cert.steps
      let G := hbGradVec m
      let star := m + 1
      let edI : Int := (ed : Int)
      -- Initialize `(ft0, pt0)` to `(2 * D * SX^2) * univSFunctional(x_0, x_m; z)`!
      let c_eta2 : Int := en * en * Keta
      let c_1m : Int := (edI - en) * edI * Keta
      let c_et1m : Int := en * (edI - en) * Keta
      let ft0 := (FTree.leaf.insertF m (-(2 * c_et1m * sx2))).insertF star (2 * c_et1m * sx2)
      let ptA := addNormSqLinVec c_eta2 (Y 0) PairTree.leaf
      let ptB := addNormSqLinVec (-c_eta2) (Y m) ptA
      let ptC := addNormSqLinVec (-(c_1m * sx2)) (G m) ptB
      let ptD := addInnerLinVec (2 * c_eta2 * SX) (subLinVec (Y 0) (Y m)) (G star) ptC
      let pt0 := addNormSqLinVec (-(c_et1m * sx2)) (G star) ptD
      -- Subtract star multipliers `(t, star, lamStar[t])` for `t = 0 .. m - 1`
      let starTriples : List (Nat × Nat × FracQ) :=
        (List.range m).map (fun t => (t, star, cert.lamStar.getD t ⟨0, 1⟩))
      let afterStar := foldOptionFTPT
        (fun (i, j, lam) acc => subDefectScaled D SX Y G star i j lam acc)
        (some (ft0, pt0)) (starTriples ++ cert.lamInt)
      match afterStar with
      | none => false
      | some (ftFinal, ptMid) =>
        if !ftFinal.allZero then false
        else
          match foldOptionPT (subSquareScaled D SX) (some ptMid) cert.squares with
          | none => false
          | some ptFinal => ptFinal.allZero

/-- Pure-kernel `Bool` verifier for `HBFullPepCert` (`g xstar = 0`). -/
def checkHBFullPepCert (cert : HBFullPepCert) : Bool :=
  let P := cert.paramDen
  let m := cert.steps.length
  let D := cert.commonDen
  if !(decide (0 < P) && decide (0 < D) && cert.tau.isNonneg) then false
  else
    match scaleExactInt D cert.tau.num cert.tau.den with
    | none => false
    | some Tint =>
      let SX : Int := (P : Int) ^ m
      let sx2 : Int := SX * SX
      let Y := hbPointVec P cert.steps
      let star := m + 1
      -- When `g xstar = 0`, `G star = []` (zero vector)!
      let Gstar (p : Nat) : LinVec := if p ≤ m then [(p + 1, 1)] else []
      -- Initialize `(ft0, pt0)` to `(2 * D * SX^2) * (tau * ‖x_0 - xstar‖² - (f(x_m) - f(xstar)))`
      let dI : Int := (D : Int)
      let ft0 := (FTree.leaf.insertF m (-(2 * dI * sx2))).insertF star (2 * dI * sx2)
      let pt0 := addNormSqLinVec (2 * Tint) (Y 0) PairTree.leaf
      let afterPairs := foldOptionFTPT
        (fun (i, j, lam) acc => subDefectScaled D SX Y Gstar star i j lam acc)
        (some (ft0, pt0)) cert.lamPairs
      match afterPairs with
      | none => false
      | some (ftFinal, ptMid) =>
        if !ftFinal.allZero then false
        else
          match foldOptionPT (subSquareScaled D SX) (some ptMid) cert.squares with
          | none => false
          | some ptFinal => ptFinal.allZero

/-! ## Hilbert-Space Soundness Theorems for `checkHBUnivSCert` & `checkHBFullPepCert` -/

section VerifierSoundness
variable {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem subDefectScaled_sound {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g)
    (D : Nat) (SX : Int) (_hSX : (SX : ℝ) ≠ 0)
    (v : Nat → E) (pts : Nat → E) (z : E)
    (Y G : Nat → LinVec) (m1 : Nat)
    (hY : ∀ p, p ≤ m1 → evalLinVec v (Y p) = (SX : ℝ) • (pts p - z))
    (hG : ∀ p, p ≤ m1 → evalLinVec v (G p) = g (pts p))
    (i j : Nat) (lam : FracQ) (acc out : FTree × PairTree)
    (hstep : subDefectScaled D SX Y G m1 i j lam acc = some out) :
    ∃ δ : ℝ, 0 ≤ δ ∧
      (out.1.evalR (fun p => f (pts p)) + out.2.evalR v) =
        (acc.1.evalR (fun p => f (pts p)) + acc.2.evalR v) - (2 * (D : ℝ) * (SX : ℝ) ^ 2) * δ := by
  unfold subDefectScaled at hstep
  split at hstep
  · contradiction
  · rename_i hguard
    simp only [Bool.not_eq_true', Bool.and_eq_false_iff, not_or, Bool.not_eq_false,
      decide_eq_true_eq] at hguard
    rcases hguard with ⟨⟨hi, hj⟩, hlam_nn⟩
    cases hsc : scaleExactInt D lam.num lam.den with
    | none => rw [hsc] at hstep; contradiction
    | some L =>
      rw [hsc] at hstep
      injection hstep with hout
      subst hout
      obtain ⟨hden, hLR⟩ := scaleExactInt_spec hsc
      have hlam_eq : lam.evalR = (lam.num : ℝ) / (lam.den : ℝ) := by
        simp [FracQ.evalR, ne_of_gt hden]
      rw [← hlam_eq] at hLR
      have hlamR_nn : 0 ≤ lam.evalR := FracQ.evalR_nonneg_of_isNonneg lam hlam_nn
      refine ⟨lam.evalR * coerciveDefect f g (pts i) (pts j),
        mul_nonneg hlamR_nn (hconv (pts i) (pts j)), ?_⟩
      simp only [FTree.evalR_insertF, evalR_addNormSqLinVec, evalR_addInnerLinVec,
        evalLinVec_sub, hY i hi, hY j hj, hG i hi, hG j hj, Int.cast_mul, Int.cast_neg,
        Int.cast_ofNat]
      have hsubY : (SX : ℝ) • (pts j - z) - (SX : ℝ) • (pts i - z) =
          (SX : ℝ) • (pts j - pts i) := by rw [← smul_sub]; congr 1; abel
      rw [hsubY, real_inner_smul_right, hLR]
      unfold coerciveDefect
      ring

private theorem foldDefect_sound {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g)
    (D : Nat) (SX : Int) (hSX : (SX : ℝ) ≠ 0)
    (v : Nat → E) (pts : Nat → E) (z : E)
    (Y G : Nat → LinVec) (m1 : Nat)
    (hY : ∀ p, p ≤ m1 → evalLinVec v (Y p) = (SX : ℝ) • (pts p - z))
    (hG : ∀ p, p ≤ m1 → evalLinVec v (G p) = g (pts p)) :
    ∀ (triples : List (Nat × Nat × FracQ)) (acc out : FTree × PairTree),
      foldOption (fun (i, j, lam) a => subDefectScaled D SX Y G m1 i j lam a) (some acc) triples = some out →
      ∃ Δ : ℝ, 0 ≤ Δ ∧
        (out.1.evalR (fun p => f (pts p)) + out.2.evalR v) =
          (acc.1.evalR (fun p => f (pts p)) + acc.2.evalR v) - (2 * (D : ℝ) * (SX : ℝ) ^ 2) * Δ := by
  intro triples
  induction triples with
  | nil =>
    intro acc out h
    injection h with hout; subst hout
    exact ⟨0, le_refl 0, by ring⟩
  | cons hd tl ih =>
    intro acc out h
    rcases hd with ⟨i, j, lam⟩
    simp only [foldOption] at h
    cases h1 : subDefectScaled D SX Y G m1 i j lam acc with
    | none => rw [h1] at h; simp [foldOption] at h
    | some mid =>
      rw [h1] at h
      obtain ⟨δ1, hδ1_nn, hδ1_eq⟩ :=
        subDefectScaled_sound hconv D SX hSX v pts z Y G m1 hY hG i j lam acc mid h1
      obtain ⟨δ2, hδ2_nn, hδ2_eq⟩ := ih mid out h
      exact ⟨δ1 + δ2, add_nonneg hδ1_nn hδ2_nn, by linarith⟩

private theorem subSquareScaled_sound (D : Nat) (SX : Int) (v : Nat → E)
    (sq : HBSOSSquare) (pt out : PairTree)
    (hstep : subSquareScaled D SX sq pt = some out) :
    ∃ δ : ℝ, 0 ≤ δ ∧ out.evalR v = pt.evalR v - (2 * (D : ℝ) * (SX : ℝ) ^ 2) * δ := by
  unfold subSquareScaled at hstep
  split at hstep
  · contradiction
  · rename_i hguard
    simp only [Bool.not_eq_true', Bool.and_eq_false_iff, not_or, Bool.not_eq_false,
      decide_eq_true_eq] at hguard
    rcases hguard with ⟨hw_nn, hq_pos⟩
    dsimp only at hstep
    cases hsc : scaleExactInt D sq.weight.num (sq.weight.den * sq.qScale * sq.qScale) with
    | none => rw [hsc] at hstep; contradiction
    | some W =>
      rw [hsc] at hstep
      injection hstep with hout
      subst hout
      obtain ⟨_, hWR⟩ := scaleExactInt_spec hsc
      have hw_den_pos : 0 < sq.weight.den := by
        simp only [FracQ.isNonneg, Bool.and_eq_true, decide_eq_true_eq] at hw_nn
        exact hw_nn.2
      have hw_eq : sq.weight.evalR = (sq.weight.num : ℝ) / (sq.weight.den : ℝ) := by
        simp [FracQ.evalR, ne_of_gt hw_den_pos]
      have hwR_nn : 0 ≤ sq.weight.evalR := FracQ.evalR_nonneg_of_isNonneg sq.weight hw_nn
      have hqsR_pos : (0 : ℝ) < (sq.qScale : ℝ) := by exact_mod_cast hq_pos
      refine ⟨(sq.weight.evalR / (sq.qScale : ℝ) ^ 2) * ‖evalLinVec v sq.qVec‖ ^ 2,
        mul_nonneg (div_nonneg hwR_nn (sq_nonneg _)) (sq_nonneg _), ?_⟩
      simp only [evalR_addNormSqLinVec, Int.cast_neg, Int.cast_mul, Int.cast_ofNat]
      rw [hWR, hw_eq]
      simp only [Nat.cast_mul]
      have hqs_ne : (sq.qScale : ℝ) ≠ 0 := ne_of_gt hqsR_pos
      have hwd_ne : (sq.weight.den : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt hw_den_pos)
      field_simp
      ring

private theorem foldSquare_sound (D : Nat) (SX : Int) (v : Nat → E) :
    ∀ (sqs : List HBSOSSquare) (pt out : PairTree),
      foldOption (subSquareScaled D SX) (some pt) sqs = some out →
      ∃ Δ : ℝ, 0 ≤ Δ ∧ out.evalR v = pt.evalR v - (2 * (D : ℝ) * (SX : ℝ) ^ 2) * Δ := by
  intro sqs
  induction sqs with
  | nil =>
    intro pt out h
    injection h with hout; subst hout
    exact ⟨0, le_refl 0, by ring⟩
  | cons hd tl ih =>
    intro pt out h
    simp only [foldOption] at h
    cases h1 : subSquareScaled D SX hd pt with
    | none => rw [h1] at h; simp [foldOption] at h
    | some mid =>
      rw [h1] at h
      obtain ⟨δ1, hδ1_nn, hδ1_eq⟩ := subSquareScaled_sound D SX v hd pt mid h1
      obtain ⟨δ2, hδ2_nn, hδ2_eq⟩ := ih mid out h
      exact ⟨δ1 + δ2, add_nonneg hδ1_nn hδ2_nn, by linarith⟩

/-- **Hilbert-Space Pure-Kernel `UnivSComposable` Soundness Theorem:**
    Whenever `checkHBUnivSCert cert = true` (discharged via pure kernel `by decide`!),
    the `m`-step deterministic Heavy-Ball operator `hbBlockOp g cert.paramDen cert.steps` is
    `UnivSComposable` at exact rational rate `cert.eta.evalR ∈ (0, 1)` on **every** real inner
    product space `E` and for **every** $1$-smooth convex `(f, g)`. -/
theorem checkHBUnivSCert_sound {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (cert : HBUnivSCert)
    (hcert : checkHBUnivSCert cert = true) :
    0 < cert.eta.evalR ∧ cert.eta.evalR < 1 ∧
      UnivSComposable f g (hbBlockOp g cert.paramDen cert.steps) cert.eta.evalR := by
  unfold checkHBUnivSCert at hcert
  simp only [foldOptionFTPT_eq, foldOptionPT_eq] at hcert
  set P := cert.paramDen
  set m := cert.steps.length
  set D := cert.commonDen
  set en := cert.eta.num
  set ed := cert.eta.den
  split at hcert
  · contradiction
  · rename_i hguard
    simp only [Bool.not_eq_true', Bool.and_eq_false_iff, not_or, Bool.not_eq_false,
      decide_eq_true_eq, beq_iff_eq] at hguard
    rcases hguard with ⟨⟨⟨⟨⟨hP, hD⟩, hen⟩, hed⟩, hen_lt⟩, _hls_len⟩
    have hed_ne : ed ≠ 0 := ne_of_gt hed
    have heta_eq : cert.eta.evalR = (en : ℝ) / (ed : ℝ) := by
      dsimp only [en, ed] at hed_ne ⊢
      simp only [FracQ.evalR, hed_ne, ↓reduceIte]
    have hedR_pos : (0 : ℝ) < (ed : ℝ) := by exact_mod_cast hed
    have henR_pos : (0 : ℝ) < (en : ℝ) := by exact_mod_cast hen
    have heta_pos : 0 < cert.eta.evalR := by rw [heta_eq]; exact div_pos henR_pos hedR_pos
    have heta_lt1 : cert.eta.evalR < 1 := by
      rw [heta_eq, div_lt_one hedR_pos]
      exact_mod_cast hen_lt
    refine ⟨heta_pos, heta_lt1, ?_⟩
    intro x₀ z
    cases hK : scaleExactInt D 1 (ed * ed) with
    | none => rw [hK] at hcert; contradiction
    | some Keta =>
      rw [hK] at hcert
      dsimp only at hcert
      obtain ⟨_, hKetaR⟩ := scaleExactInt_spec hK
      set SX : Int := (P : Int) ^ m
      set sx2 : Int := SX * SX
      set Y := hbPointVec P cert.steps
      set G := hbGradVec m
      set star := m + 1
      set v := hbBasis g P cert.steps x₀ z
      set pts := hbPoint g P cert.steps x₀ z
      have hPR_pos : (0 : ℝ) < (P : ℝ) := by exact_mod_cast hP
      have hSXR_pos : (0 : ℝ) < (SX : ℝ) := by
        dsimp only [SX]; simp only [Int.cast_pow, Int.cast_natCast]; exact pow_pos hPR_pos m
      have hSXR_ne : (SX : ℝ) ≠ 0 := ne_of_gt hSXR_pos
      have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
      have hY_spec : ∀ p, p ≤ star → evalLinVec v (Y p) = (SX : ℝ) • (pts p - z) := by
        intro p hp
        simpa [Y, v, pts, SX, Int.cast_pow, Int.cast_natCast] using
          evalLinVec_hbPointVec g P cert.steps x₀ z hP p hp
      have hG_spec : ∀ p, p ≤ star → evalLinVec v (G p) = g (pts p) :=
        fun p hp => evalLinVec_hbGradVec g P cert.steps x₀ z p hp
      set edI : Int := (ed : Int)
      set c_eta2 : Int := en * en * Keta
      set c_1m : Int := (edI - en) * edI * Keta
      set c_et1m : Int := en * (edI - en) * Keta
      set ft0 := (FTree.leaf.insertF m (-(2 * c_et1m * sx2))).insertF star (2 * c_et1m * sx2)
      set ptA := addNormSqLinVec c_eta2 (Y 0) PairTree.leaf
      set ptB := addNormSqLinVec (-c_eta2) (Y m) ptA
      set ptC := addNormSqLinVec (-(c_1m * sx2)) (G m) ptB
      set ptD := addInnerLinVec (2 * c_eta2 * SX) (subLinVec (Y 0) (Y m)) (G star) ptC
      set pt0 := addNormSqLinVec (-(c_et1m * sx2)) (G star) ptD
      set starTriples : List (Nat × Nat × FracQ) :=
        (List.range m).map (fun t => (t, star, cert.lamStar.getD t ⟨0, 1⟩))
      cases hAfter : foldOption
          (fun (i, j, lam) acc => subDefectScaled D SX Y G star i j lam acc)
          (some (ft0, pt0)) (starTriples ++ cert.lamInt) with
      | none => rw [hAfter] at hcert; contradiction
      | some midPair =>
        rw [hAfter] at hcert
        rcases midPair with ⟨ftFinal, ptMid⟩
        dsimp only at hcert
        split at hcert
        · contradiction
        · rename_i hft_zero
          simp only [Bool.not_eq_true', Bool.not_eq_false] at hft_zero
          cases hSq : foldOption (subSquareScaled D SX) (some ptMid) cert.squares with
          | none => rw [hSq] at hcert; contradiction
          | some ptFinal =>
            rw [hSq] at hcert
            have hft0_val := FTree.evalR_eq_zero_of_allZero (fun p => f (pts p)) ftFinal hft_zero
            have hptF_val := PairTree.evalR_eq_zero_of_allZero v ptFinal hcert
            obtain ⟨Δ1, hΔ1_nn, hΔ1_eq⟩ := foldDefect_sound hconv D SX hSXR_ne v pts z Y G star
              hY_spec hG_spec (starTriples ++ cert.lamInt) (ft0, pt0) (ftFinal, ptMid) hAfter
            obtain ⟨Δ2, hΔ2_nn, hΔ2_eq⟩ := foldSquare_sound D SX v cert.squares ptMid ptFinal hSq
            dsimp only at hΔ1_eq
            rw [hft0_val] at hΔ1_eq
            rw [hptF_val] at hΔ2_eq
            have hinit : ft0.evalR (fun p => f (pts p)) + pt0.evalR v =
                (2 * (D : ℝ) * (SX : ℝ) ^ 2) *
                  univSFunctional f g cert.eta.evalR x₀ (hbBlockOp g P cert.steps x₀) z := by
              have h0_le : 0 ≤ star := Nat.zero_le _
              have hm_le : m ≤ star := Nat.le_succ m
              have hs_le : star ≤ star := le_refl _
              have hpts0 : pts 0 = x₀ := by simp [pts, hbPoint, hbIter]
              have hptsm : pts m = hbBlockOp g P cert.steps x₀ := by simp [pts, hbPoint, hbBlockOp, m]
              have hptss : pts star = z := by simp [pts, hbPoint, star, m]
              simp only [ft0, pt0, ptD, ptC, ptB, ptA, FTree.evalR_insertF, FTree.evalR,
                evalR_addNormSqLinVec, evalR_addInnerLinVec, PairTree.evalR, evalLinVec_sub,
                hY_spec 0 h0_le, hY_spec m hm_le, hG_spec m hm_le, hG_spec star hs_le,
                hpts0, hptsm, hptss]
              have hsub0m : (SX : ℝ) • (x₀ - z) - (SX : ℝ) • (hbBlockOp g P cert.steps x₀ - z) =
                  (SX : ℝ) • (x₀ - hbBlockOp g P cert.steps x₀) := by rw [← smul_sub]; congr 1; abel
              rw [hsub0m]
              simp only [norm_smul, mul_pow, real_inner_smul_left, Real.norm_eq_abs, sq_abs]
              dsimp only [c_eta2, c_1m, c_et1m, edI, sx2]
              simp only [Int.cast_mul, Int.cast_sub, Int.cast_neg, Int.cast_natCast, Int.cast_ofNat,
                Nat.cast_mul, Int.cast_one] at hKetaR ⊢
              rw [hKetaR, heta_eq]
              unfold univSFunctional
              have hedR_ne : (ed : ℝ) ≠ 0 := ne_of_gt hedR_pos
              field_simp
              ring
            have hscale_pos : 0 < 2 * (D : ℝ) * (SX : ℝ) ^ 2 := by positivity
            have htot : (2 * (D : ℝ) * (SX : ℝ) ^ 2) *
                univSFunctional f g cert.eta.evalR x₀ (hbBlockOp g P cert.steps x₀) z =
                (2 * (D : ℝ) * (SX : ℝ) ^ 2) * (Δ1 + Δ2) := by linarith
            have heq_u : univSFunctional f g cert.eta.evalR x₀ (hbBlockOp g P cert.steps x₀) z =
                Δ1 + Δ2 := mul_left_cancel₀ (ne_of_gt hscale_pos) htot
            linarith

/-- **Hilbert-Space Pure-Kernel Finite-Horizon Full-PEP Soundness Theorem:**
    Whenever `checkHBFullPepCert cert = true` (discharged via pure kernel `by decide`!),
    the `N`-step deterministic Heavy-Ball operator `hbBlockOp g cert.paramDen cert.steps` satisfies
    `f (hbBlockOp ... x₀) - f xstar ≤ cert.tau.evalR * ‖x₀ - xstar‖ ^ 2` on **every** real inner
    product space `E` and for **every** $1$-smooth convex `(f, g)` at any minimizer `g xstar = 0`. -/
theorem checkHBFullPepCert_sound {f : E → ℝ} {g : E → E}
    (hconv : IsOneSmoothConvex f g) (cert : HBFullPepCert)
    (hcert : checkHBFullPepCert cert = true)
    (x₀ xstar : E) (hgstar : g xstar = 0) :
    f (hbBlockOp g cert.paramDen cert.steps x₀) - f xstar ≤
      cert.tau.evalR * ‖x₀ - xstar‖ ^ 2 := by
  unfold checkHBFullPepCert at hcert
  simp only [foldOptionFTPT_eq, foldOptionPT_eq] at hcert
  set P := cert.paramDen
  set m := cert.steps.length
  set D := cert.commonDen
  split at hcert
  · contradiction
  · rename_i hguard
    simp only [Bool.not_eq_true', Bool.and_eq_false_iff, not_or, Bool.not_eq_false,
      decide_eq_true_eq] at hguard
    rcases hguard with ⟨⟨hP, hD⟩, _htau_nn⟩
    cases hT : scaleExactInt D cert.tau.num cert.tau.den with
    | none => rw [hT] at hcert; contradiction
    | some Tint =>
      rw [hT] at hcert
      dsimp only at hcert
      obtain ⟨htau_den, hTintR⟩ := scaleExactInt_spec hT
      have htau_ne : cert.tau.den ≠ 0 := ne_of_gt htau_den
      have htau_eq : cert.tau.evalR = (cert.tau.num : ℝ) / (cert.tau.den : ℝ) := by
        simp only [FracQ.evalR, htau_ne, ↓reduceIte]
      rw [← htau_eq] at hTintR
      set SX : Int := (P : Int) ^ m
      set sx2 : Int := SX * SX
      set Y := hbPointVec P cert.steps
      set star := m + 1
      set Gstar : Nat → LinVec := fun p => if p ≤ m then [(p + 1, 1)] else []
      set v := hbBasis g P cert.steps x₀ xstar
      set pts := hbPoint g P cert.steps x₀ xstar
      have hPR_pos : (0 : ℝ) < (P : ℝ) := by exact_mod_cast hP
      have hSXR_pos : (0 : ℝ) < (SX : ℝ) := by
        dsimp only [SX]; simp only [Int.cast_pow, Int.cast_natCast]; exact pow_pos hPR_pos m
      have hSXR_ne : (SX : ℝ) ≠ 0 := ne_of_gt hSXR_pos
      have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
      have hY_spec : ∀ p, p ≤ star → evalLinVec v (Y p) = (SX : ℝ) • (pts p - xstar) := by
        intro p hp
        simpa [Y, v, pts, SX, Int.cast_pow, Int.cast_natCast] using
          evalLinVec_hbPointVec g P cert.steps x₀ xstar hP p hp
      have hGs_spec : ∀ p, p ≤ star → evalLinVec v (Gstar p) = g (pts p) := by
        intro p hp
        dsimp only [Gstar, pts, hbPoint]
        by_cases hle : p ≤ m
        · simp [hle, evalLinVec, v, hbBasis, m]
        · simp [hle, evalLinVec, hgstar, m]
      set dI : Int := (D : Int)
      set ft0 := (FTree.leaf.insertF m (-(2 * dI * sx2))).insertF star (2 * dI * sx2)
      set pt0 := addNormSqLinVec (2 * Tint) (Y 0) PairTree.leaf
      cases hAfter : foldOption
          (fun (i, j, lam) acc => subDefectScaled D SX Y Gstar star i j lam acc)
          (some (ft0, pt0)) cert.lamPairs with
      | none => rw [hAfter] at hcert; contradiction
      | some midPair =>
        rw [hAfter] at hcert
        rcases midPair with ⟨ftFinal, ptMid⟩
        dsimp only at hcert
        split at hcert
        · contradiction
        · rename_i hft_zero
          simp only [Bool.not_eq_true', Bool.not_eq_false] at hft_zero
          cases hSq : foldOption (subSquareScaled D SX) (some ptMid) cert.squares with
          | none => rw [hSq] at hcert; contradiction
          | some ptFinal =>
            rw [hSq] at hcert
            have hft0_val := FTree.evalR_eq_zero_of_allZero (fun p => f (pts p)) ftFinal hft_zero
            have hptF_val := PairTree.evalR_eq_zero_of_allZero v ptFinal hcert
            obtain ⟨Δ1, hΔ1_nn, hΔ1_eq⟩ := foldDefect_sound hconv D SX hSXR_ne v pts xstar Y Gstar
              star hY_spec hGs_spec cert.lamPairs (ft0, pt0) (ftFinal, ptMid) hAfter
            obtain ⟨Δ2, hΔ2_nn, hΔ2_eq⟩ := foldSquare_sound D SX v cert.squares ptMid ptFinal hSq
            dsimp only at hΔ1_eq
            rw [hft0_val] at hΔ1_eq
            rw [hptF_val] at hΔ2_eq
            have hinit : ft0.evalR (fun p => f (pts p)) + pt0.evalR v =
                (2 * (D : ℝ) * (SX : ℝ) ^ 2) *
                  (cert.tau.evalR * ‖x₀ - xstar‖ ^ 2 - (f (hbBlockOp g P cert.steps x₀) - f xstar)) := by
              have h0_le : 0 ≤ star := Nat.zero_le _
              have hpts0 : pts 0 = x₀ := by simp [pts, hbPoint, hbIter]
              have hptsm : pts m = hbBlockOp g P cert.steps x₀ := by simp [pts, hbPoint, hbBlockOp, m]
              have hptss : pts star = xstar := by simp [pts, hbPoint, star, m]
              simp only [ft0, pt0, FTree.evalR_insertF, FTree.evalR, evalR_addNormSqLinVec,
                PairTree.evalR, hY_spec 0 h0_le, hpts0, hptsm, hptss, norm_smul, mul_pow,
                Real.norm_eq_abs, sq_abs]
              dsimp only [dI, sx2]
              simp only [Int.cast_mul, Int.cast_neg, Int.cast_natCast, Int.cast_ofNat]
              rw [hTintR]
              ring
            have hscale_pos : 0 < 2 * (D : ℝ) * (SX : ℝ) ^ 2 := by positivity
            have htot : (2 * (D : ℝ) * (SX : ℝ) ^ 2) *
                (cert.tau.evalR * ‖x₀ - xstar‖ ^ 2 - (f (hbBlockOp g P cert.steps x₀) - f xstar)) =
                (2 * (D : ℝ) * (SX : ℝ) ^ 2) * (Δ1 + Δ2) := by linarith
            have heq_f : cert.tau.evalR * ‖x₀ - xstar‖ ^ 2 -
                (f (hbBlockOp g P cert.steps x₀) - f xstar) = Δ1 + Δ2 :=
              mul_left_cancel₀ (ne_of_gt hscale_pos) htot
            linarith

end VerifierSoundness

end HeavyBallPEP
