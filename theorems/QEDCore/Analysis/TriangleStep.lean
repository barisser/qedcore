import QEDCore.Analysis.TrianglePorts

namespace QEDCore.TrianglePorts
variable {m : ℕ}

/-- A legal forward move yields a closed front, even on the diagonal. -/
def advance (f : Front m) (i j : ℕ) (h : addable f i j) : Front m where
  done r c := f.done r c ∨ r = i ∧ c = j
  closed := by
    intro a b r c hb hba har hbc hcr hr p
    rcases p with p | ⟨rfl,rfl⟩
    · exact Or.inl (f.closed hb hba har hbc hcr hr p)
    by_cases t : b < c
    · exact Or.inl (f.closed hb hba har (by omega) (by omega) hr (h.2.1 (by omega)))
    by_cases u : a < r
    · exact Or.inl (f.closed hb hba (by omega) hbc (by omega) (by omega)
        (h.2.2 (by omega)))
    exact Or.inr ⟨by omega,by omega⟩

/-- Ordered endpoints of a single rail, in execution order. -/
structure Link (m : ℕ) where
  a : ℕ
  b : ℕ
  r : ℕ
  c : ℕ
  valid : 1 ≤ b ∧ b ≤ a ∧ a ≤ r ∧ b ≤ c ∧ c ≤ r ∧ r ≤ m ∧ (a ≠ r ∨ b ≠ c)

namespace Link
variable (l : Link m)

def inside (f : Front m) := f.done l.a l.b ∧ ¬f.done l.r l.c
def outside (f : Front m) (input output : Prop) :=
  (input ∧ ¬f.done l.a l.b) ∨ (output ∧ f.done l.r l.c)

/-- Matrix element of a product of lowering and raising operators,
on one site. Unused sites carry the identity. -/
def spin (before after lower raise : Prop) :=
  (lower → before ∧ ¬after) ∧ (raise → ¬before ∧ after) ∧
    (¬lower → ¬raise → (before ↔ after))

/-- A valid spin transition determines its destination, and the adjoint
determines the source. This also covers sites untouched by the move. -/
theorem uniqueStep {A : Type} (x y lower raise : A → Prop)
    (h : ∀ k, spin (x k) (y k) (lower k) (raise k)) (v : A → Prop) :
    ((∀ k, spin (x k) (v k) (lower k) (raise k)) ↔ v = y) ∧
    ((∀ k, spin (y k) (v k) (raise k) (lower k)) ↔ v = x) := by
  constructor
  · constructor
    · intro hv
      funext k
      have a := h k
      have b := hv k
      unfold spin at a b
      apply propext
      grind
    · rintro rfl
      exact h
  · constructor
    · intro hv
      funext k
      have a := h k
      have b := hv k
      unfold spin at a b
      apply propext
      grind
    · rintro rfl k
      have a := h k
      unfold spin at a ⊢
      grind

/-- Internal rails (including storage) and shared boundary rails have
exact forward and adjoint matrix elements. The input and output labels
may select different physical sites. -/
theorem step (f : Front m) (i j : ℕ) (h : addable f i j)
    (input output : Prop) :
    let g := advance f i j h
    let start := l.a = i ∧ l.b = j
    let stop := l.r = i ∧ l.c = j
    spin (l.inside f) (l.inside g) stop start ∧
    spin (l.outside f input output) (l.outside g input output)
      (input ∧ start) (output ∧ stop) := by
  obtain ⟨p,q,s,t,u,v,w⟩ := l.valid
  have order (k : Front m) := k.closed p q s t u v
  have old := order f
  have new := order (advance f i j h)
  have left : l.a = i ∧ l.b = j → ¬f.done l.a l.b := by
    rintro ⟨rfl,rfl⟩
    exact h.1
  have right : l.r = i ∧ l.c = j → ¬f.done l.r l.c := by
    rintro ⟨rfl,rfl⟩
    exact h.1
  have dis : l.a = i ∧ l.b = j → ¬(l.r = i ∧ l.c = j) := by omega
  simp only [spin, inside, outside, advance] at new ⊢
  by_cases a : l.a = i ∧ l.b = j <;> by_cases b : l.r = i ∧ l.c = j <;>
    simp only [a,b,true_and,and_true,and_false,or_true,or_false] at * <;> grind

def east (i j : ℕ) (a : 1 ≤ j) (b : j < i) (c : i ≤ m) : Link m :=
  ⟨i,j,i,j+1,by omega⟩

def south (i j : ℕ) (a : 1 ≤ j) (b : j ≤ i) (c : i < m) : Link m :=
  ⟨i,j,i+1,j,by omega⟩

def shared (L k : ℕ) (a : 1 ≤ k) (b : k ≤ L) : Link (2*L) :=
  ⟨k,1,2*L,2*L+1-k,by omega⟩

def westStore (L k : ℕ) (a : 1 ≤ k) (b : 2*k < L) : Link (2*L) :=
  ⟨2*k,1,L+2*k,1,by omega⟩

def southStore (L k : ℕ) (a : 1 ≤ k) (b : 2*k < L) : Link (2*L) :=
  ⟨2*L,2*L+1-(L+2*k),2*L,2*L+1-2*k,by omega⟩

/-- Even after forgetting all labels, the start trigger and internal
occupancies distinguish any two ideals on the triangle. -/
theorem reconstruct (f g : Front m)
    (start : ¬f.done 1 1 ↔ ¬g.done 1 1)
    (e : ∀ i j a b c, (east (m := m) i j a b c).inside f ↔
      (east i j a b c).inside g)
    (s : ∀ i j a b c, (south (m := m) i j a b c).inside f ↔
      (south i j a b c).inside g)
    (i j : ℕ) (lo : 1 ≤ j) (mid : j ≤ i) (hi : i ≤ m) :
    f.done i j ↔ g.done i j := by
  have col (r : ℕ) (a : 1 ≤ r) (b : r ≤ m) : f.done r 1 ↔ g.done r 1 := by
    induction r, a using Nat.le_induction with
    | base => exact not_iff_not.mp start
    | succ r hr ih =>
      have prev := ih (by omega)
      have edge := s r 1 le_rfl hr b
      simp only [inside,south] at edge
      have down (k : Front m) : k.done (r+1) 1 → k.done r 1 :=
        k.closed le_rfl hr (by omega) le_rfl (by omega) b
      have df := down f
      have dg := down g
      grind
  induction j, lo using Nat.le_induction with
  | base => exact col i mid hi
  | succ j hj ih =>
    have prev := ih (by omega)
    have edge := e i j hj mid hi
    simp only [inside,east] at edge
    have back (k : Front m) : k.done i (j+1) → k.done i j :=
      k.closed hj (by omega) le_rfl (by omega) mid hi
    have df := back f
    have dg := back g
    grind

end Link
end QEDCore.TrianglePorts
