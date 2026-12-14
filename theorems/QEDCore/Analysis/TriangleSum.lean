import Mathlib.Analysis.Complex.Basic
import QEDCore.Analysis.TriangleStep
import QEDCore.Analysis.TriangleLabels

namespace QEDCore.TriangleSum
open TrianglePorts.Link TriangleLabels
open scoped Classical
noncomputable section

variable {A B W S : Type}

/-- A tile sums distinct pairs of local labels, regardless of how many
full words induce the same pair. The second term is the adjoint for
a real coupling. Arguments x and y are source and destination. -/
def tile (rules : Finset (A × B)) (P : A → S → Prop) (Q : B → S → Prop)
    (t : ℝ) (x y : S → Prop) : ℂ :=
  ∑ r ∈ rules,
    ((if ∀ k, spin (x k) (y k) (P r.1 k) (Q r.2 k) then (t : ℂ) else 0) +
     (if ∀ k, spin (x k) (y k) (Q r.2 k) (P r.1 k) then (t : ℂ) else 0))

/-- Local evidence on the source suffices. No restriction on the
destination, so the equality also tests leakage off the clock. -/
def sourceMatch (labels : Finset A) (P : A → S → Prop) (Q : B → S → Prop) (a : A) (b : B)
    (x : S → Prop) (legal : Prop) (next : S → Prop) :=
  (∀ u ∈ labels, (∀ k, P u k → x k) → legal ∧ u = a) ∧
  (legal → ∀ k, spin (x k) (next k) (P a k) (Q b k))

theorem column [DecidableEq A] [DecidableEq B] (words : Finset W) (p : W → A) (q : W → B)
    (det : ∀ u v, p u = p v ↔ q u = q v)
    (P : A → S → Prop) (Q : B → S → Prop)
    (w : W) (hw : w ∈ words) (x up down : S → Prop) (add drop : Prop)
    (f : sourceMatch (words.image p) P Q (p w) (q w) x add up)
    (g : sourceMatch (words.image q) Q P (q w) (p w) x drop down) (t : ℝ) (y : S → Prop) :
    tile (words.image fun u => (p u,q u)) P Q t x y =
      (if add ∧ y = up then (t : ℂ) else 0) +
      (if drop ∧ y = down then (t : ℂ) else 0) := by
  unfold tile
  rw [Finset.sum_eq_single_of_mem (p w,q w) (Finset.mem_image_of_mem (fun u => (p u,q u)) hw)]
  · have exactStep {C D : Type} {R : C → S → Prop} {T : D → S → Prop}
        {a : C} {b : D} {l : Prop} {z : S → Prop}
        {labels : Finset C} (ha : a ∈ labels) (h : sourceMatch labels R T a b x l z) :
        (∀ k, spin (x k) (y k) (R a k) (T b k)) ↔ l ∧ y = z := by
      constructor
      · intro e
        have hl := (h.1 a ha (fun k hk => ((e k).1 hk).1)).1
        exact ⟨hl,(uniqueStep _ _ _ _ (h.2 hl) y).1.mp e⟩
      · rintro ⟨hl,rfl⟩
        exact h.2 hl
    simp only [exactStep (Finset.mem_image_of_mem p hw) f,exactStep (Finset.mem_image_of_mem q hw) g]
  · intro r hr ne
    obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp hr
    have noF : ¬∀ k, spin (x k) (y k) (P (p u) k) (Q (q u) k) := by
      intro h
      have e := (f.1 _ (Finset.mem_image_of_mem p hu) (fun k hk => ((h k).1 hk).1)).2
      exact ne (Prod.ext e ((det u w).mp e))
    have noR : ¬∀ k, spin (x k) (y k) (Q (q u) k) (P (p u) k) := by
      intro h
      have e := (g.1 _ (Finset.mem_image_of_mem q hu) (fun k hk => ((h k).1 hk).1)).2
      exact ne (Prod.ext ((det u w).mpr e) e)
    simp only [ite_eq_right noF,ite_eq_right noR,add_zero]

abbrev Label := Word × Word

structure Cell (L : ℕ) where
  i : ℕ
  j : ℕ
  lo : 1 ≤ j
  mid : j ≤ i
  hi : i ≤ 2*L

variable {L : ℕ}

def src (c : Cell L) (w : Word) : Label :=
  if c.j < c.i then input L c.i c.j w
  else (view (horizontal L c.i (c.i-1)) w,fun _ => false)

def dst (c : Cell L) (D : Word → Bool) (w : Word) : Label :=
  if c.j < c.i then output L c.i c.j w
  else if c.i = L then (read L D (src c w).1,(src c w).2)
  else src c w

/-- Reading the physical prefix agrees with reading the full word
and then restricting to the outgoing rail. -/
theorem lookup (c : Cell L) (e : c.j = c.i) (odd : L % 2 = 1)
    (D : Word → Bool) (w : Word) :
    (dst c D (before L c.i D w)).1 =
      view (vertical L c.i c.i) (before L (c.i+1) D w) := by
  have lo : 1 ≤ c.i := e ▸ c.lo
  rw [diagonal L c.i lo c.hi]
  simp only [dst,src,e,lt_self_iff_false,ite_false]
  by_cases h : c.i = L
  · have pos : 0 < L := by omega
    have incl (k : ℕ) (a : 0 < k) (b : k % 2 = 1) (d : k ≤ L) :
        horizontal L L (L-1) k :=
      (turn L L k pos (by omega)).1.mpr ⟨a,b,by unfold foldAt; omega⟩
    have addr (v : Word) : address L (view (horizontal L L (L-1)) v) = address L v := by
      funext k
      unfold address view
      split
      · rename_i hk
        rw [ite_eq_left (incl k hk.1 hk.2.1 hk.2.2.le)]
      · rfl
    rw [ite_eq_left h,ite_eq_left h,h]
    funext k
    by_cases a : k = L
    · subst k
      simp [TriangleLabels.read,addr,view,incl L pos odd le_rfl]
    · simp [TriangleLabels.read,view,a]
  · rw [ite_eq_right h,ite_eq_right h]

private theorem bij (c : Cell L) (D : Word → Bool) (u v : Word) :
    src c u = src c v ↔ dst c D u = dst c D v := by
  by_cases b : c.j < c.i
  · simpa only [src,dst,ite_eq_left b] using deterministic L c.i c.j c.lo b c.hi u v
  simp only [dst,ite_eq_right b]
  by_cases h : c.i = L
  · rw [ite_eq_left h,ite_eq_left h]
    constructor
    · intro a
      rw [a]
    · intro a
      have t := congrArg (fun p : Label => read L D p.1) a
      simp only [(readInverse L D _).2] at t
      have snd := congrArg Prod.snd a
      exact Prod.ext t snd
  · rw [ite_eq_right h,ite_eq_right h]

/-- Matrix column on a fixed data sector. The physical site predicates
can include storage and shared ports. -/
theorem assembly (cells : Finset (Cell L)) (words : Finset Word)
    (D : Word → Bool) (w : Word) (P Q : Cell L → Label → S → Prop)
    (x : S → Prop) (up down : Cell L → S → Prop) (add drop : Cell L → Prop)
    (t : Cell L → ℝ)
    (hw : ∀ c ∈ cells, before L c.i D w ∈ words)
    (f : ∀ c ∈ cells, sourceMatch (words.image (src c)) (P c) (Q c)
      (src c (before L c.i D w)) (dst c D (before L c.i D w)) x (add c) (up c))
    (g : ∀ c ∈ cells, sourceMatch (words.image (dst c D)) (Q c) (P c)
      (dst c D (before L c.i D w)) (src c (before L c.i D w)) x (drop c) (down c))
    (y : S → Prop) :
    (∑ c ∈ cells, tile (words.image fun u => (src c u,dst c D u)) (P c) (Q c) (t c) x y) =
      ∑ c ∈ cells, ((if add c ∧ y = up c then (t c : ℂ) else 0) +
                    (if drop c ∧ y = down c then (t c : ℂ) else 0)) := by
  apply Finset.sum_congr rfl
  intro c hc
  exact column words _ _ (bij c D) _ _ _ (hw c hc) _ _ _ _ _ (f c hc) (g c hc) _ _

open TrianglePorts

/-- A strict tile tests the north rail and, unless omitted, the west
rail. Even a shared input port cannot enable a stale backwards label
because north occupancy forces the tile to be unfinished. -/
def consumes (f : Front (2*L)) (c : Cell L) (w : Word) (a : Label) :=
  (f.done (c.i-1) c.j ∧ ¬f.done c.i c.j ∧ a.2 = (input L c.i c.j w).2) ∧
  (1 < c.j → f.done c.i (c.j-1) ∧ ¬f.done c.i c.j ∧ a.1 = (input L c.i c.j w).1) ∧
  (c.j = 1 → c.i ≤ L → c.i % 2 = 1 →
    ((¬f.done c.i 1 ∧ a.1 = (input L c.i c.j w).1) ∨ f.done (2*L) (2*L+1-c.i)))

theorem forward (f : Front (2*L)) (c : Cell L) (h : c.j < c.i)
    (w u : Word) :
    consumes f c w (src c u) ↔ addable f c.i c.j ∧ src c u = src c w := by
  have lo := c.lo
  have hi := c.hi
  simp only [src,ite_eq_left h,consumes]
  constructor
  · rintro ⟨⟨n,nd,e⟩,p,q⟩
    refine ⟨⟨nd,fun t => (p t).1,fun _ => n⟩,Prod.ext ?_ e⟩
    by_cases t : 1 < c.j
    · exact (p t).2.2
    have j : c.j = 1 := by omega
    by_cases skip : L < c.i ∨ c.i % 2 = 0
    · simp only [input,j,Nat.sub_self]
      funext k
      simp [view,(omitted L c.i k (by omega) hi skip).1]
    rcases q j (by omega) (by omega) with a | a
    · exact a.2
    exact False.elim (nd (f.closed lo h.le hi (by omega) (by omega) le_rfl a))
  · rintro ⟨⟨nd,p,n⟩,e⟩
    rw [e]
    exact ⟨⟨n h,nd,rfl⟩,fun t => ⟨p t,nd,rfl⟩,fun j _ _ =>
      Or.inl ⟨by rwa [← j],rfl⟩⟩

/-- Reverse test, allowing arbitrary stale labels at the west end of
shared ports just as the forward test allows them at the south end. -/
def returns (f : Front (2*L)) (c : Cell L) (w : Word) (a : Label) :=
  (f.done c.i c.j ∧ ¬f.done c.i (c.j+1) ∧ a.1 = (output L c.i c.j w).1) ∧
  (c.i < 2*L → f.done c.i c.j ∧ ¬f.done (c.i+1) c.j ∧ a.2 = (output L c.i c.j w).2) ∧
  (c.i = 2*L → L < c.j → (2*L+1-c.j) % 2 = 1 →
    ((f.done (2*L) c.j ∧ a.2 = (output L c.i c.j w).2) ∨ ¬f.done (2*L+1-c.j) 1))

theorem backward (f : Front (2*L)) (c : Cell L) (h : c.j < c.i)
    (D : Word → Bool) (w u : Word) :
    returns f c w (dst c D u) ↔ removable f c.i c.j ∧ dst c D u = dst c D w := by
  have lo := c.lo
  have hi := c.hi
  simp only [dst,ite_eq_left h,returns]
  constructor
  · rintro ⟨⟨n,nd,e⟩,p,q⟩
    refine ⟨⟨n,fun _ => nd,fun t => (p t).2.1⟩,Prod.ext e ?_⟩
    by_cases t : c.i < 2*L
    · exact (p t).2.2
    have i : c.i = 2*L := by omega
    by_cases skip : L < 2*L+1-c.j ∨ (2*L+1-c.j) % 2 = 0
    · simp only [output,i]
      funext k
      have z := (omitted L (2*L+1-c.j) k (by omega) (by omega) skip).2
      rw [show 2*L+1-(2*L+1-c.j) = c.j by omega] at z
      simp [view,z]
    rcases q i (by omega) (by omega) with a | a
    · exact a.2
    exact False.elim (a (f.closed le_rfl (by omega) (by omega) lo h.le hi n))
  · rintro ⟨⟨n,p,s⟩,e⟩
    rw [e]
    exact ⟨⟨n,p h,rfl⟩,fun t => ⟨n,s t,rfl⟩,fun i _ _ =>
      Or.inl ⟨by rwa [i] at n,rfl⟩⟩

end
end QEDCore.TriangleSum
