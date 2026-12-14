import QEDCore.Analysis.TriangleCount

namespace QEDCore.TriangleDegree
open TriangleSum TriangleSites TriangleFinite TriangleLabels TriangleBalance TriangleCount Finset
open scoped Classical
noncomputable section
variable {L d : ℕ}

abbrev Term (L : ℕ) := Cell L × Label × Label
def listTerms (L : ℕ) (W : Finset Word) : Finset (Term L) :=
  (cells L).biUnion fun c => (rules W c).image (Prod.mk c)

def touches (s : Site L) (dir : Bool) (c : Cell L) (r : Label × Label) : Prop :=
  if dir then lower c r.1 s else raiseSite c r.2 s

private theorem uniqueCell (s : Site L) (dir : Bool) (c e : Cell L)
    (p q : Label × Label) (a : touches s dir c p) (b : touches s dir e q) : c = e := by
  cases c; cases e
  cases dir <;> cases s <;>
    simp [touches,lower,raiseSite,atCell] at a b <;> congr <;> grind

def horiz (dir : Bool) : Site L → Bool
  | .h .. | .west .. => true
  | .port .. => dir
  | _ => false

private theorem west (c : Cell L) (j : c.j = 1) (o : L < c.i ∨ c.i % 2 = 0)
    (u v : Word) : (input L c.i c.j u).1 = (input L c.i c.j v).1 := by
  have lo := c.lo
  have mid := c.mid
  funext k
  simp [input,j,view,(omitted L c.i k (by omega) c.hi o).1]

private theorem south (c : Cell L) (i : c.i = 2*L)
    (o : L < 2*L+1-c.j ∨ (2*L+1-c.j) % 2 = 0)
    (u v : Word) : (output L c.i c.j u).2 = (output L c.i c.j v).2 := by
  have lo := c.lo
  have mid := c.mid
  funext k
  have z := (omitted L (2*L+1-c.j) k (by omega) (by omega) o).2
  rw [show 2*L+1-(2*L+1-c.j)=c.j by omega] at z
  simp [output,i,view,z]

private theorem strict (s : Site L) (dir : Bool) (c : Cell L) (h : c.j < c.i)
    (u v : Word) (b e : Bool)
    (a : touches s dir c (rule c u b)) (z : touches s dir c (rule c v e))
    (bit : u (if horiz dir s then foldAt L c.j else foldAt L c.i) =
      v (if horiz dir s then foldAt L c.j else foldAt L c.i)) :
    rule c u b = rule c v e := by
  have lo := c.lo
  have hi := c.hi
  simp only [rule,src,dst,ite_eq_left h] at a z ⊢
  suffices p : input L c.i c.j u = input L c.i c.j v ∧
      output L c.i c.j u = output L c.i c.j v from Prod.ext p.1 p.2
  apply incidence _ _ _ lo h hi
  cases dir <;> cases s <;>
      simp [touches,lower,raiseSite,atCell,horiz] at a z bit
  all_goals
      first
      | exact Or.inl ⟨Or.inl (west c (by grind) (by grind) u v),bit⟩
      | exact Or.inr ⟨Or.inr (south c (by grind) (by grind) u v),bit⟩
      | unfold outV at *; grind

private theorem flag (c : Cell L) (h : c.j = c.i) (big : 1 < L)
    (endpt : c.i = 1 ∨ c.i = 2*L) (u v : Word) (b e : Bool)
    (eq : u 1 = v 1) : rule c u b = rule c v e := by
  have ne : c.i ≠ L := by omega
  have lt : ¬c.j < c.i := by omega
  have a : view (horizontal L c.i (c.i-1)) u = view (horizontal L c.i (c.i-1)) v := by
    funext k
    by_cases p : horizontal L c.i (c.i-1) k
    · have t := (turn L c.i k (by omega) c.hi).1.mp p
      unfold foldAt at t
      simp [view,show k = 1 by omega,eq]
    · simp [view,p]
  simp only [rule,src,dst,ite_eq_right lt,ite_eq_right ne,a]

def witness (dir : Bool) (s : Site L) (c : Cell L) (w : Word) (b : Bool) : Bool :=
  if c.j < c.i then w (if horiz dir s then foldAt L c.j else foldAt L c.i)
  else if c.i = L then b else w 1

private theorem uniqueRule (big : 1 < L) (s : Site L) (dir : Bool) (c : Cell L)
    (u v : Word) (b e : Bool)
    (a : touches s dir c (rule c u b)) (z : touches s dir c (rule c v e))
    (bit : witness dir s c u b = witness dir s c v e) :
    rule c u b = rule c v e := by
  by_cases t : c.j < c.i
  · exact strict s dir c t u v b e a z (by simpa [witness,t] using bit)
  have h := le_antisymm c.mid (Nat.le_of_not_gt t)
  have flagEq (p : c.i = 1 ∨ c.i = 2*L) : rule c u b = rule c v e :=
    flag c h big p u v b e (by simpa [witness,t,show c.i ≠ L by omega] using bit)
  have lo := c.lo
  have hi := c.hi
  have alt : c.i = 1 ∨ c.i = 2*L ∨
      (src c u).1 = (src c v).1 ∨
      (dst c (fun _ => b) u).1 = (dst c (fun _ => e) v).1 := by
    cases dir <;> cases s <;>
      simp [touches,lower,raiseSite,atCell,rule,outV] at a z <;> grind
  rcases alt with p | p | p
  · exact flagEq (.inl p)
  · exact flagEq (.inr p)
  have snd : (src c u).2 = (src c v).2 := by simp [src,t]
  by_cases readAt : c.i = L
  · have be : b = e := by simpa only [witness,ite_eq_right t,ite_eq_left readAt] using bit
    subst e
    have eq : src c u = src c v := by
      apply Prod.ext _ snd
      rcases p with r|r
      · exact r
      simp only [dst,ite_eq_right t,ite_eq_left readAt] at r
      have q := congrArg (TriangleLabels.read L (fun _ => b)) r
      simpa only [(readInverse L _ _).2] using q
    simp only [rule,dst,ite_eq_right t,ite_eq_left readAt,eq]
  · simp only [dst,ite_eq_right t,ite_eq_right readAt,or_self] at p
    simp only [rule,dst,ite_eq_right t,ite_eq_right readAt,Prod.ext p snd]

private theorem four {α : Type} (S : Finset α)
    (P : α → Bool × Bool → Prop) (existsKey : ∀ x ∈ S, ∃ k, P x k)
    (unique : ∀ x y k, P x k → P y k → x = y) : S.card ≤ 4 := by
  have pick (x : ↥S) := existsKey x.val x.property
  let key (x : ↥S) := Classical.choose (pick x)
  have inj : Function.Injective key := by
    intro x y h
    have p : P x.val (key x) := Classical.choose_spec (pick x)
    rw [h] at p
    exact Subtype.ext (unique _ _ _ p (Classical.choose_spec (pick y)))
  simpa using Fintype.card_le_of_injective key inj

private theorem reprTerm {W : Finset Word} {r : Term L} (h : r ∈ listTerms L W) :
    ∃ w b, r.2 = rule r.1 w b := by
  obtain ⟨c,_,hc⟩ := mem_biUnion.mp h
  obtain ⟨p,hp,rfl⟩ := mem_image.mp hc
  obtain ⟨⟨w,b⟩,_,rfl⟩ := mem_image.mp hp
  exact ⟨w,b,rfl⟩

theorem routing (big : 1 < L) (W : Finset Word) (s : Site L) :
    ((listTerms L W).filter fun r => s ∈ supp r.1 r.2.1 r.2.2).card ≤ 4 := by
  apply four _ (fun r k => ∃ w b, r.2 = rule r.1 w b ∧ touches s k.1 r.1 r.2 ∧
      witness k.1 s r.1 w b = k.2)
  · intro r h
    obtain ⟨hr,hs⟩ := mem_filter.mp h
    obtain ⟨w,b,e⟩ := reprTerm hr
    rcases hs with a|a
    · exact ⟨(true,witness true s r.1 w b),w,b,e,a,rfl⟩
    · exact ⟨(false,witness false s r.1 w b),w,b,e,a,rfl⟩
  · rintro ⟨c,p⟩ ⟨e,q⟩ ⟨dir,k⟩ ⟨u,b,a,h,t⟩ ⟨v,r,z,g,w⟩
    dsimp only at *
    have eq := uniqueCell s dir c e _ _ h g
    subst e p q
    exact Prod.ext rfl (uniqueRule big s dir c u v b r h g (t.trans w.symm))

def controls (a : Addr d) (r : Term (2*d+1)) :=
  r.1.i = 2*d+1 ∧ r.1.j = 2*d+1 ∧
  (fun k : Fin d => r.2.1.1 (2*k.val+1)) = a

private theorem center (c : Cell (2*d+1)) (i : c.i = 2*d+1) (j : c.j = 2*d+1)
    (u v : Word) (bus : u (2*d+1) = v (2*d+1))
    (e : (fun k : Fin d => (src c u).1 (2*k.val+1)) =
         (fun k : Fin d => (src c v).1 (2*k.val+1))) :
    src c u = src c v := by
  have t : ¬c.j < c.i := by omega
  refine Prod.ext ?_ (by simp [src,t])
  funext k
  by_cases a : k < 2*d+1 ∧ k%2=1
  · have p := congrFun e ⟨k/2,by omega⟩
    dsimp only at p
    rwa [show 2*(k/2)+1=k by omega] at p
  simp only [src,ite_eq_right t,view]
  split
  · rename_i h
    have p := (turn _ _ _ (by omega : 1 ≤ c.i) c.hi).1.mp h
    unfold foldAt at p
    rwa [show k = 2*d+1 by omega]
  · rfl

theorem memory (W : Finset Word) (a : Addr d) :
    ((listTerms (2*d+1) W).filter (controls a)).card ≤ 4 := by
  apply four _ (fun r k => controls a r ∧
    ∃ w, r.2 = rule r.1 w k.2 ∧ w (2*d+1) = k.1)
  · intro r h
    obtain ⟨hr,hs⟩ := mem_filter.mp h
    obtain ⟨w,b,e⟩ := reprTerm hr
    exact ⟨(w (2*d+1),b),hs,w,e,rfl⟩
  · rintro ⟨c,p⟩ ⟨e,q⟩ ⟨k,b⟩ ⟨⟨i,j,h⟩,u,up,hu⟩ ⟨⟨l,m,g⟩,v,vq,hv⟩
    dsimp only at *
    have eq : c = e := by cases c; cases e; simp_all
    subst e p q
    have se := center c i j u v (hu.trans hv.symm) (h.trans g.symm)
    have t : ¬c.j < c.i := by omega
    simp only [rule,dst,ite_eq_right t,se]

/-- A controlled rule is present exactly when its bus change equals
the stored bit. All noncentral terms have an empty control set. -/
def active (D : Addr d → Bool) (r : Term (2*d+1)) : Prop :=
  ∀ a, controls a r → D a = xor (r.2.1.1 (2*d+1)) (r.2.2.1 (2*d+1))

private theorem addr (t : Cell (2*d+1) → ℝ) (p : Word) :
    (layout d t).index (address (2*d+1) p) = (fun k : Fin d => p (2*k.val+1)) := by
  funext k
  have b : (2*k.val+1)%2 = 1 := by omega
  simp [layout,address,view,b]

theorem sector (t : Cell (2*d+1) → ℝ) (W : Finset Word)
    (c : Cell (2*d+1)) (D : Addr d → Bool) :
    (rules W c).filter (fun r => active D (c,r)) =
      W.image (fun u => (src c u,dst c (D ∘ (layout d t).index) u)) := by
  have xx (p q : Bool) : xor p (xor p q) = q := by cases p <;> cases q <;> rfl
  ext r
  constructor
  · intro h
    obtain ⟨p,a⟩ := mem_filter.mp h
    obtain ⟨⟨w,b⟩,hw,rfl⟩ := mem_image.mp p
    refine mem_image.mpr ⟨w,(mem_product.mp hw).1,?_⟩
    change (_,_) = rule c w b
    unfold rule dst
    split
    · rfl
    rename_i n
    split
    · rename_i e
      have j : c.j = 2*d+1 := by have := c.mid; omega
      have eq := a _ ⟨e,j,rfl⟩
      simp only [rule,dst,ite_eq_right n,ite_eq_left e,TriangleLabels.read,
        ite_true,xx] at eq
      refine Prod.ext rfl (Prod.ext ?_ rfl)
      funext k
      simp only [TriangleLabels.read,Function.comp_apply,addr,eq]
    · rfl
  · intro h
    obtain ⟨w,hw,rfl⟩ := mem_image.mp h
    refine mem_filter.mpr ⟨cover W c w hw _,?_⟩
    rintro a ⟨i,j,rfl⟩
    dsimp only at i j
    have n : ¬c.j < c.i := by omega
    simp only [dst,ite_eq_right n,ite_eq_left i,TriangleLabels.read,ite_true,
      Function.comp_apply,addr,xx]

/-- No raising and lowering at the same site. A directed rule
therefore acts as an ordinary product of single-site spin operators. -/
theorem separate (c : Cell L) (p q : Label) (s : Site L) :
    ¬(lower c p s ∧ raiseSite c q s) := by
  cases s <;> simp only [lower,raiseSite,atCell] <;> grind

/-- Every rule flips a site, so its domain and range are disjoint. -/
theorem nonempty (c : Cell L) (p : Label) :
    ∃ s, lower c p s := by
  have a := c.lo
  have b := c.mid
  have h := c.hi
  by_cases j : 1 < c.j
  · exact ⟨.h c.i (c.j-1) (by omega) (by omega) h p.1,rfl,rfl,by omega⟩
  by_cases i : c.j < c.i
  · exact ⟨.v (c.i-1) c.j a (by omega) (by omega) p.2,rfl,by omega,rfl⟩
  exact ⟨.start,by omega,by omega⟩

end
end QEDCore.TriangleDegree
