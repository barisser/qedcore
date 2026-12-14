import QEDCore.Analysis.TriangleSites
import Mathlib.Data.Set.Finite.Basic
import Mathlib.LinearAlgebra.Matrix.Hermitian

namespace QEDCore.TriangleFinite
open TriangleSum TriangleSites TriangleLabels TrianglePorts
open scoped Classical
noncomputable section
variable {L : ℕ}

/-- Two input slots and two output slots. Buffers reuse absent boundary
slots regardless of the sign of the buffer operation. -/
def slot (c : Cell L) : Site L → Fin 4
  | .h _ j _ _ _ _ => if j = c.j then 2 else 0
  | .v i _ _ _ _ _ => if i = c.i then 3 else 1
  | .port k _ _ _ _ => if k = c.i then 0 else 3
  | .west .. => 0
  | .southBuf .. => 3
  | .start => 1
  | .finish => 2

def supp (c : Cell L) (p q : Label) := {s | lower c p s ∨ raiseSite c q s}

set_option maxHeartbeats 1500000 in
theorem locality (c : Cell L) (p q : Label) :
    Set.InjOn (slot c) (supp c p q) := by
  have lo := c.lo
  have mid := c.mid
  have hi := c.hi
  intro x hx y hy eq
  cases x <;> cases y <;>
    simp only [supp,Set.mem_ofPred_eq,lower,raiseSite,atCell,slot,Site.h.injEq,
      Site.v.injEq,Site.port.injEq,Site.west.injEq,Site.southBuf.injEq] at hx hy eq ⊢ <;>
    grind

variable {ι : Type} [Fintype ι]

structure Layout (L : ℕ) (ι : Type) where
  cells : Finset (Cell L)
  words : Finset Word
  index : Word → ι
  weight : Cell L → ℝ

variable (B : Layout L ι)

def wires : Set (Site L) :=
  ⋃ c ∈ B.cells, ⋃ w ∈ B.words, ⋃ D : ι → Bool,
    supp c (src c w) (dst c (D ∘ B.index) w)

instance : Finite (wires B) := by
  change Set.Finite _
  unfold wires
  apply Set.Finite.biUnion B.cells.finite_toSet
  intro c _
  apply Set.Finite.biUnion B.words.finite_toSet
  intro w _
  apply Set.finite_iUnion
  intro D
  exact Set.Finite.of_injOn (fun _ _ => Set.mem_univ _) (locality c _ _) (Set.toFinite _)

abbrev Basis := (ι → Bool) × (wires B → Prop)

def matrix : Matrix (Basis B) (Basis B) ℂ :=
  Matrix.of fun y x =>
    if y.1 = x.1 then
      ∑ c ∈ B.cells, tile
        (B.words.image fun u => (src c u,dst c (x.1 ∘ B.index) u))
        (fun p s => lower c p s.val) (fun q s => raiseSite c q s.val)
        (B.weight c) x.2 y.2
    else 0

def encode (D : ι → Bool) (w : Word) (f : Front (2*L)) : Basis B :=
  (D,fun s => state (D ∘ B.index) w f s.val)

omit [Fintype ι] in
private theorem connected (D : ι → Bool) (c : Cell L) (hc : c ∈ B.cells)
    (u : Word) (hu : u ∈ B.words) (s : Site L)
    (h : lower c (src c u) s ∨ raiseSite c (dst c (D ∘ B.index) u) s) :
    s ∈ wires B :=
  Set.mem_iUnion.mpr ⟨c,Set.mem_iUnion.mpr ⟨hc,Set.mem_iUnion.mpr
    ⟨u,Set.mem_iUnion.mpr ⟨hu,Set.mem_iUnion.mpr ⟨D,h⟩⟩⟩⟩⟩

theorem finiteColumn (D : ι → Bool) (w : Word) (odd : L % 2 = 1)
    (f : Front (2*L)) (hw : w ∈ B.words)
    (hr : TriangleLabels.read L (D ∘ B.index) w ∈ B.words) (y : Basis B) :
    matrix B y (encode B D w f) =
      if y.1 = D then
        ∑ c ∈ B.cells,
          ((if addable f c.i c.j ∧ y.2 = fun s => next (D ∘ B.index) w f c s.val
            then (B.weight c : ℂ) else 0) +
           (if removable f c.i c.j ∧ y.2 = fun s => prev (D ∘ B.index) w f c s.val
            then (B.weight c : ℂ) else 0))
      else 0 := by
  simp only [matrix,Matrix.of_apply,encode]
  split
  · apply assembly B.cells B.words (D ∘ B.index) w
      (fun c p (s : wires B) => lower c p s.val)
      (fun c p (s : wires B) => raiseSite c p s.val)
      (fun s => state (D ∘ B.index) w f s.val)
      (fun c s => next (D ∘ B.index) w f c s.val)
      (fun c s => prev (D ∘ B.index) w f c s.val)
      (fun c => addable f c.i c.j) (fun c => removable f c.i c.j) B.weight
    · intro c _
      unfold before
      split <;> assumption
    · intro c hc
      constructor
      · intro a ha used
        obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp ha
        apply enabled c _ w u odd f
        intro s hs
        exact used ⟨s,connected B D c hc u hu s (.inl hs)⟩ hs
      · intro a s
        rw [next,dite_eq_left a]
        exact update c _ w odd f a s.val
    · intro c hc
      constructor
      · intro a ha used
        obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp ha
        apply reversible c _ w u odd f
        intro s hs
        exact used ⟨s,connected B D c hc u hu s (.inr hs)⟩ hs
      · intro a s
        rw [prev,dite_eq_left a]
        exact undo c _ w odd f a s.val
  · rfl

private theorem flip {S : Type} (x y p q : S → Prop) :
    (∀ s, Link.spin (x s) (y s) (p s) (q s)) ↔
    (∀ s, Link.spin (y s) (x s) (q s) (p s)) := by
  apply forall_congr'
  intro s
  unfold Link.spin
  grind

theorem hermitian : (matrix B).IsHermitian := by
  ext y x
  simp only [Matrix.conjTranspose_apply,matrix,Matrix.of_apply]
  by_cases h : x.1 = y.1
  · rw [ite_eq_left h,ite_eq_left h.symm,h,star_sum]
    apply Finset.sum_congr rfl
    intro c _
    unfold tile
    rw [star_sum]
    apply Finset.sum_congr rfl
    intro r _
    rw [star_add,flip y.2 x.2,flip y.2 x.2]
    simp [apply_ite (star : ℂ → ℂ),add_comm]
  · rw [ite_eq_right h,ite_eq_right (Ne.symm h),star_zero]

omit [Fintype ι] in
/-- Only the central turn requires a memory control. Its routing
support is contained in the incoming and outgoing diagonal rails. -/
theorem control (c : Cell L) (u : Word) (D E : ι → Bool)
    (large : 1 < L) :
    ((c.i = L → c.j = L →
        D (B.index (address L (src c u).1)) = E (B.index (address L (src c u).1))) →
      dst c (D ∘ B.index) u = dst c (E ∘ B.index) u) ∧
    (c.i = L → c.j = L → ∀ s ∈ supp c (src c u) (dst c (D ∘ B.index) u),
      slot c s = 0 ∨ slot c s = 3) := by
  constructor
  · intro h
    unfold dst
    split
    · rfl
    rename_i t
    split
    · rename_i a
      have eq := h a (by have := c.mid; omega)
      refine Prod.ext ?_ rfl
      funext k
      simp only [TriangleLabels.read,Function.comp_apply,eq]
    · rfl
  · intro i j s hs
    cases s <;> simp only [supp,Set.mem_ofPred_eq,lower,raiseSite,atCell,slot] at hs ⊢ <;>
      grind

instance : Finite (Cell L) :=
  Finite.of_injective
    (fun c : Cell L => (⟨c.i, Nat.lt_succ_of_le c.hi⟩,
      ⟨c.j,Nat.lt_succ_of_le (c.mid.trans c.hi)⟩) : Cell L → Fin (2*L+1) × Fin (2*L+1))
    (by
      rintro ⟨i,j,a,b,c⟩ ⟨r,s,d,e,f⟩ h
      simp at h
      obtain ⟨rfl,rfl⟩ := h
      rfl)

abbrev Addr (d : ℕ) := Fin d → Bool

def pad {d : ℕ} (a : Addr d) (b : Bool) : Word := fun k =>
  if k = 2*d+1 then b else
  if h : k / 2 < d then if k % 2 = 1 then a ⟨k/2,h⟩ else false else false

def layout (d : ℕ) (t : Cell (2*d+1) → ℝ) : Layout (2*d+1) (Addr d) where
  cells := (Set.finite_univ : (Set.univ : Set (Cell (2*d+1))).Finite).toFinset
  words := Finset.univ.image (fun x : Addr d × Bool => pad x.1 x.2)
  index w k := w (2*k.val+1)
  weight := t

/-- The hardware word list is independent of data. The selected bit
is at the original binary address, for both values of the answer. -/
theorem binary {d : ℕ} (t : Cell (2*d+1) → ℝ)
    (D : Addr d → Bool) (a : Addr d) (b : Bool) :
    let B := layout d t
    pad a b ∈ B.words ∧
    TriangleLabels.read (2*d+1) (D ∘ B.index) (pad a b) = pad a (xor b (D a)) ∧
    TriangleLabels.read (2*d+1) (D ∘ B.index) (pad a b) ∈ B.words := by
  have addr : (layout d t).index (address (2*d+1) (pad a b)) = a := by
    funext k
    change address (2*d+1) (pad a b) (2*k.val+1) = a k
    have lt : 2*k.val+1 < 2*d+1 := by omega
    have odd : (2*k.val+1)%2 = 1 := by omega
    simp [address,view,pad,lt,odd,k.isLt.ne,show (2*k.val+1)/2 = k.val by omega,k.isLt]
  have mem (v : Bool) : pad a v ∈ (layout d t).words :=
    Finset.mem_image.mpr ⟨(a,v),Finset.mem_univ _,rfl⟩
  dsimp only
  have eq : TriangleLabels.read (2*d+1) (D ∘ (layout d t).index) (pad a b) =
      pad a (xor b (D a)) := by
    funext k
    simp only [TriangleLabels.read,Function.comp_apply,addr]
    by_cases h : k = 2*d+1 <;> simp [pad,h]
  exact ⟨mem b,eq,eq.symm ▸ mem _⟩

/-- Exact full matrix column including the data register. -/
theorem binaryColumn {d : ℕ} (t : Cell (2*d+1) → ℝ)
    (D : Addr d → Bool) (a : Addr d) (b : Bool) (f : Front (2*(2*d+1)))
    (y : Basis (layout d t)) :
    let B := layout d t
    let x := encode B D (pad a b)
    matrix B y (x f) =
      ∑ c ∈ B.cells,
        ((if h : addable f c.i c.j then
           if y = x (advance f c.i c.j h) then (t c : ℂ) else 0 else 0) +
         (if h : removable f c.i c.j then
           if y = x (retreat c f h) then (t c : ℂ) else 0 else 0)) := by
  dsimp only
  have p := binary t D a b
  rw [finiteColumn _ _ _ (by omega) _ p.1 p.2.2]
  by_cases e : y.1 = D
  · rw [ite_eq_left e]
    apply Finset.sum_congr rfl
    intro c _
    have eq (g : Front (2*(2*d+1))) :
        y = encode (layout d t) D (pad a b) g ↔
        y.2 = fun s => state (D ∘ (layout d t).index) (pad a b) g s.val := by
      rw [Prod.ext_iff]
      simp only [encode,e,true_and]
    by_cases u : addable f c.i c.j <;> by_cases v : removable f c.i c.j <;>
      simp [next,prev,u,v,eq] <;> rfl
  · rw [ite_eq_right e]
    symm
    apply Finset.sum_eq_zero
    intro c _
    have ne (g : Front (2*(2*d+1))) : y ≠ encode (layout d t) D (pad a b) g :=
      fun h => e (congrArg Prod.fst h)
    simp [ne]

end
end QEDCore.TriangleFinite
