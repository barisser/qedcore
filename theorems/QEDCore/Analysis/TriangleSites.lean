import QEDCore.Analysis.TriangleSum

namespace QEDCore.TriangleSites
open TriangleSum TrianglePorts TrianglePorts.Link TriangleLabels
noncomputable section
variable {L : ℕ}

/-- Ambient names. Only labels in the finite transition list are wired. -/
inductive Site (L : ℕ) where
  | h (i j : ℕ) (a : 1 ≤ j) (b : j < i) (d : i ≤ 2*L) (z : Word)
  | v (i j : ℕ) (a : 1 ≤ j) (b : j ≤ i) (d : i < 2*L) (z : Word)
  | port (k : ℕ) (a : 1 ≤ k) (b : k ≤ L) (o : k % 2 = 1) (z : Word)
  | west (k : ℕ) (a : 1 ≤ k) (b : 2*k < L)
  | southBuf (k : ℕ) (a : 1 ≤ k) (b : 2*k < L)
  | start
  | finish

def H (L i j : ℕ) (D : Word → Bool) (w : Word) :=
  view (horizontal L i j) (before L i D w)

def V (L i j : ℕ) (D : Word → Bool) (w : Word) :=
  view (vertical L j i) (before L (i+1) D w)

def state (D : Word → Bool) (w : Word) (f : Front (2*L)) : Site L → Prop
  | .h i j a b d z => z = H L i j D w ∧ (east i j a b d).inside f
  | .v i j a b d z => z = V L i j D w ∧ (south i j a b d).inside f
  | .port k a b _ z => (shared L k a b).outside f
      (z = H L k 0 D w) (z = V L (2*L) (2*L+1-k) D w)
  | .west k a b => (westStore L k a b).inside f
  | .southBuf k a b => (southStore L k a b).inside f
  | .start => ¬f.done 1 1
  | .finish => f.done (2*L) (2*L)

def atCell (c : Cell L) (i j : ℕ) := i = c.i ∧ j = c.j

def lower (c : Cell L) (p : Label) : Site L → Prop
  | .h i j _ _ _ z => z = p.1 ∧ atCell c i (j+1)
  | .v i j _ _ _ z => z = p.2 ∧ atCell c (i+1) j
  | .port k _ _ _ z => z = p.1 ∧ atCell c k 1
  | .west k _ _ => atCell c (L+2*k) 1
  | .southBuf k _ _ => atCell c (2*L) (2*L+1-2*k)
  | .start => atCell c 1 1
  | .finish => False

def outV (i j : ℕ) (p : Label) := if j < i then p.2 else p.1

def raiseSite (c : Cell L) (p : Label) : Site L → Prop
  | .h i j _ _ _ z => z = p.1 ∧ atCell c i j
  | .v i j _ _ _ z => z = outV i j p ∧ atCell c i j
  | .port k _ _ _ z => z = outV (2*L) (2*L+1-k) p ∧ atCell c (2*L) (2*L+1-k)
  | .west k _ _ => atCell c (2*k) 1
  | .southBuf k _ _ => atCell c (2*L) (2*L+1-(L+2*k))
  | .start => False
  | .finish => atCell c (2*L) (2*L)

def inLab (c : Cell L) (D : Word → Bool) (w : Word) := src c (before L c.i D w)
def outLab (c : Cell L) (D : Word → Bool) (w : Word) := dst c D (before L c.i D w)

private theorem outgoing (c : Cell L) (D : Word → Bool) (w : Word)
    (odd : L % 2 = 1) :
    outV c.i c.j (outLab c D w) = V L c.i c.j D w := by
  by_cases h : c.j < c.i
  · simp only [outV,outLab,dst,ite_eq_left h,output,V,across L c.i c.j h]
  have e := le_antisymm c.mid (Nat.le_of_not_gt h)
  rw [outV,ite_eq_right h,outLab,lookup c e odd,V,e]

private theorem mask (p x y a b : Prop) (h : spin x y a b) :
    spin (p ∧ x) (p ∧ y) (p ∧ a) (p ∧ b) := by
  by_cases t : p <;> simp [spin,t] at h ⊢
  exact h

private theorem localEq (c : Cell L) (i j : ℕ) (z u v : Word)
    (e : i = c.i → j = c.j → u = v) :
    (z = u ∧ atCell c i j) = (z = v ∧ atCell c i j) := by
  unfold atCell
  grind

theorem update (c : Cell L) (D : Word → Bool) (w : Word)
    (odd : L % 2 = 1) (f : Front (2*L)) (h : addable f c.i c.j) (s : Site L) :
    spin (state D w f s) (state D w (advance f c.i c.j h) s)
      (lower c (inLab c D w) s) (raiseSite c (outLab c D w) s) := by
  have inp : (inLab c D w).1 = H L c.i (c.j-1) D w := by
    unfold inLab src
    split
    · rfl
    · rename_i e
      rw [le_antisymm c.mid (Nat.le_of_not_gt e)]
      rfl
  have out := outgoing c D w odd
  cases s with
  | h i j a b d z =>
    simp only [state,lower,raiseSite]
    rw [localEq c i (j+1) z _ (H L i j D w) (by
          intro r t
          rw [inp,← r,← t,Nat.add_sub_cancel]),
        localEq c i j z _ (H L i j D w) (by
          intro r t
          have lt : c.j < c.i := by omega
          simp only [outLab,dst,ite_eq_left lt,output,H,r,t])]
    exact mask _ _ _ _ _ ((east i j a b d).step f _ _ h True True).1
  | v i j a b d z =>
    simp only [state,lower,raiseSite]
    rw [localEq c (i+1) j z _ (V L i j D w) (by
          intro r t
          have lt : c.j < c.i := by omega
          rw [inLab,src,ite_eq_left lt,input,V,← r,← t,Nat.add_sub_cancel]),
        localEq c i j z _ (V L i j D w) (by intro r t; rw [r,t,out])]
    exact mask _ _ _ _ _ ((south i j a b d).step f _ _ h True True).1
  | port k a b o z =>
    simp only [state,lower,raiseSite]
    rw [localEq c k 1 z _ (H L k 0 D w) (by intro r t; rw [inp,← r,← t]),
        localEq c (2*L) (2*L+1-k) z _ (V L (2*L) (2*L+1-k) D w)
          (by intro r t; exact (show ∀ i j, i = c.i → j = c.j →
            outV i j (outLab c D w) = V L i j D w from
              fun i j u v => by rw [u,v,out]) _ _ r t)]
    exact ((shared L k a b).step f _ _ h _ _).2
  | west k a b => exact ((westStore L k a b).step f _ _ h True True).1
  | southBuf k a b => exact ((southStore L k a b).step f _ _ h True True).1
  | start | finish =>
    have nd := h.1
    simp only [state,lower,raiseSite,spin,advance,atCell]
    grind

def retreat (c : Cell L) (f : Front (2*L)) (h : removable f c.i c.j) :
    Front (2*L) where
  done i j := f.done i j ∧ ¬atCell c i j
  closed := by
    rintro i j r k lo mid ir jk kr hi ⟨p,q⟩
    refine ⟨f.closed lo mid ir jk kr hi p,?_⟩
    rintro ⟨a,b⟩
    unfold atCell at q
    by_cases t : c.i < r
    · exact h.2.2 (by omega) (f.closed c.lo (by omega) t (by omega) kr hi p)
    exact h.2.1 (by omega) (f.closed (by omega) (by omega) (by omega) (by omega) kr hi p)

private theorem previous (c : Cell L) (f : Front (2*L)) (h : removable f c.i c.j) :
    addable (retreat c f h) c.i c.j := by
  refine ⟨fun p => p.2 ⟨rfl,rfl⟩,?_,?_⟩
  · intro j
    exact ⟨f.closed (by omega) (by have := c.mid; omega) le_rfl
      (by omega) c.mid c.hi h.1,by unfold atCell; omega⟩
  · intro i
    exact ⟨f.closed c.lo (by omega) (by omega) le_rfl c.mid c.hi h.1,
      by unfold atCell; omega⟩

theorem undo (c : Cell L) (D : Word → Bool) (w : Word)
    (odd : L % 2 = 1) (f : Front (2*L)) (h : removable f c.i c.j) (s : Site L) :
    spin (state D w f s) (state D w (retreat c f h) s)
      (raiseSite c (outLab c D w) s) (lower c (inLab c D w) s) := by
  have eq : advance (retreat c f h) c.i c.j (previous c f h) = f := by
    have ext (x y : Front (2*L)) (e : x.done = y.done) : x = y := by
      cases x; cases y; congr
    apply ext
    funext i j
    apply propext
    simp only [advance,retreat,atCell]
    have d := h.1
    grind
  have p := update c D w odd _ (previous c f h) s
  rw [eq] at p
  unfold spin at p ⊢
  grind

theorem enabled (c : Cell L) (D : Word → Bool) (w u : Word)
    (odd : L % 2 = 1) (f : Front (2*L))
    (h : ∀ s, lower c (src c u) s → state D w f s) :
    addable f c.i c.j ∧ src c u = inLab c D w := by
  have lo := c.lo
  have mid := c.mid
  have hi := c.hi
  have west (t : 1 < c.j) :
      (src c u).1 = H L c.i (c.j-1) D w ∧ f.done c.i (c.j-1) ∧ ¬f.done c.i c.j := by
    have p := h (.h c.i (c.j-1) (by omega) (by omega) hi (src c u).1)
      ⟨rfl,rfl,by omega⟩
    simp only [state,inside,east,Nat.sub_add_cancel lo] at p
    exact p
  have portIn (e : c.j = 1) (a : c.i ≤ L) (b : c.i % 2 = 1) :=
    h (.port c.i (by omega) a b (src c u).1) ⟨rfl,rfl,e.symm⟩
  by_cases t : c.j < c.i
  · apply (forward f c t (before L c.i D w) u).mp
    have n := h (.v (c.i-1) c.j lo (by omega) (by omega) (src c u).2)
      ⟨rfl,by omega,rfl⟩
    simp only [state,V,inside,south,Nat.sub_add_cancel (show 1 ≤ c.i by omega)] at n
    refine ⟨⟨n.2.1,n.2.2,n.1⟩,?_,?_⟩
    · intro j
      exact ⟨(west j).2.1,(west j).2.2,(west j).1⟩
    · intro e a b
      rcases portIn e a b with p | p
      · left
        exact ⟨p.2,by rw [input,e]; exact p.1⟩
      · exact Or.inr p.2
  have e : c.j = c.i := by omega
  have face : (src c u).1 = H L c.i (c.j-1) D w ∧ ¬f.done c.i c.j := by
    by_cases j : 1 < c.j
    · exact ⟨(west j).1,(west j).2.2⟩
    have nd : ¬f.done 1 1 := h .start ⟨by omega,by omega⟩
    rcases portIn (by omega) (by omega) (by omega) with p | p
    · rw [show c.j = 1 by omega]
      exact ⟨p.1,by rwa [show c.i = 1 by omega]⟩
    have z : f.done (2*L) (2*L+1-c.i) := p.2
    exact False.elim (nd (f.closed le_rfl le_rfl (by omega) (by omega)
      (by omega) le_rfl z))
  refine ⟨⟨face.2,fun j => (west j).2.1,fun k => (t k).elim⟩,?_⟩
  have a := face.1
  simp only [src,inLab,lt_self_iff_false,ite_false,H,e] at a ⊢
  rw [a]

theorem reversible (c : Cell L) (D : Word → Bool) (w u : Word)
    (odd : L % 2 = 1) (f : Front (2*L))
    (h : ∀ s, raiseSite c (dst c D u) s → state D w f s) :
    removable f c.i c.j ∧ dst c D u = outLab c D w := by
  have lo := c.lo
  have mid := c.mid
  have hi := c.hi
  let z := outV c.i c.j (dst c D u)
  have below (t : c.i < 2*L) :
      z = V L c.i c.j D w ∧ f.done c.i c.j ∧ ¬f.done (c.i+1) c.j :=
    h (.v c.i c.j lo mid t z) ⟨rfl,rfl,rfl⟩
  have portOut (e : c.i = 2*L) (a : L < c.j) (b : (2*L+1-c.j) % 2 = 1) :
      (z = H L (2*L+1-c.j) 0 D w ∧ ¬f.done (2*L+1-c.j) 1) ∨
      (z = V L c.i c.j D w ∧ f.done c.i c.j) := by
    have j : 2*L+1-(2*L+1-c.j) = c.j := by omega
    have p := h (.port (2*L+1-c.j) (by omega) (by omega) b z)
      ⟨by unfold z; rw [j,e],e.symm,j⟩
    simp only [state,outside,shared,j] at p
    rw [e]
    exact p
  by_cases t : c.j < c.i
  · apply (backward f c t D (before L c.i D w) u).mp
    have n := h (.h c.i c.j lo t hi (dst c D u).1) ⟨rfl,rfl,rfl⟩
    have zv : z = (dst c D u).2 := ite_eq_left t
    have v : V L c.i c.j D w = (output L c.i c.j (before L c.i D w)).2 :=
      (across L c.i c.j t D w).symm
    refine ⟨⟨n.2.1,n.2.2,n.1⟩,?_,?_⟩
    · intro i
      exact ⟨(below i).2.1,(below i).2.2,zv.symm.trans ((below i).1.trans v)⟩
    · intro e a b
      rcases portOut e a b with p | p
      · exact Or.inr p.2
      exact Or.inl ⟨by have d := p.2; rwa [e] at d,zv.symm.trans (p.1.trans v)⟩
  have face : z = V L c.i c.j D w ∧ f.done c.i c.j := by
    by_cases i : c.i < 2*L
    · exact ⟨(below i).1,(below i).2.1⟩
    have done : f.done (2*L) (2*L) := h .finish ⟨by omega,by omega⟩
    rcases portOut (by omega) (by omega) (by omega) with p | p
    · exact False.elim (p.2 (f.closed le_rfl (by omega) (by omega) (by omega)
        le_rfl le_rfl done))
    exact p
  refine ⟨⟨face.2,fun k => (t k).elim,fun i => (below i).2.2⟩,Prod.ext ?_ ?_⟩
  · have a := face.1.trans (outgoing c D w odd).symm
    simp only [z,outV,ite_eq_right t] at a
    exact a
  · simp only [outLab,dst,src,ite_eq_right t]
    split <;> rfl

open scoped Classical

def next (D : Word → Bool) (w : Word) (f : Front (2*L)) (c : Cell L) :=
  if h : addable f c.i c.j then state D w (advance f c.i c.j h) else state D w f

def prev (D : Word → Bool) (w : Word) (f : Front (2*L)) (c : Cell L) :=
  if h : removable f c.i c.j then state D w (retreat c f h) else state D w f

/-- Exact physical rule column for every target configuration, in a fixed
memory sector. No source matching or legal transition assumptions. -/
theorem physical (cells : Finset (Cell L)) (words : Finset Word)
    (D : Word → Bool) (w : Word) (odd : L % 2 = 1) (f : Front (2*L))
    (hw : w ∈ words) (hr : TriangleLabels.read L D w ∈ words)
    (t : Cell L → ℝ) (y : Site L → Prop) :
    (∑ c ∈ cells, tile (words.image fun u => (src c u,dst c D u))
        (lower c) (raiseSite c) (t c) (state D w f) y) =
      ∑ c ∈ cells, ((if addable f c.i c.j ∧ y = next D w f c then (t c : ℂ) else 0) +
                    (if removable f c.i c.j ∧ y = prev D w f c then (t c : ℂ) else 0)) := by
  apply assembly cells words D w lower raiseSite (state D w f) (next D w f) (prev D w f)
    (fun c => addable f c.i c.j) (fun c => removable f c.i c.j) t
  · intro c _
    unfold before
    split <;> assumption
  · intro c _
    constructor
    · intro a ha
      obtain ⟨u,_,rfl⟩ := Finset.mem_image.mp ha
      exact enabled c D w u odd f
    · intro a s
      rw [next,dite_eq_left a]
      exact update c D w odd f a s
  · intro c _
    constructor
    · intro a ha
      obtain ⟨u,_,rfl⟩ := Finset.mem_image.mp ha
      exact reversible c D w u odd f
    · intro a s
      rw [prev,dite_eq_left a]
      exact undo c D w odd f a s

end
end QEDCore.TriangleSites
