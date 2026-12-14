import QEDCore.Analysis.TriangleBalance

namespace QEDCore.TriangleCount
open TriangleSum TriangleSites TriangleFinite TriangleLabels TriangleBalance Finset
open scoped Classical
noncomputable section
variable {L d : ℕ}

/-- Union over the two possible values of the single memory control.
At ordinary cells the two copies collapse to one. -/
def rule (c : Cell L) (w : Word) (b : Bool) :=
  (src c w, dst c (fun _ => b) w)

def rules (W : Finset Word) (c : Cell L) :=
  (W ×ˢ (univ : Finset Bool)).image (fun z => rule c z.1 z.2)

theorem cover (W : Finset Word) (c : Cell L) (w : Word) (hw : w ∈ W)
    (D : Word → Bool) : (src c w,dst c D w) ∈ rules W c := by
  refine mem_image.mpr ⟨(w,D (address L (src c w).1)),by simp [hw],?_⟩
  unfold rule dst
  split
  · rfl
  split
  · rfl
  · rfl

def depth (c : Cell L) := min c.j (2*L+1-c.i)
def layer (c : Cell L) := (depth c - 1)/2
def extra (c : Cell L) := if c.i ≤ L then c.i else foldAt L c.j

def decode (c : Cell L) (z : (Fin (layer c + 1) → Bool) × Bool) : Word :=
  fun k => if k = extra c then z.2 else
    if h : k/2 < layer c + 1 then z.1 ⟨k/2,h⟩ else false

private theorem compress (c : Cell L) (w : Word) (b : Bool) :
    let z := (fun i : Fin (layer c+1) => w (2*i.val+1), w (extra c))
    rule c (decode c z) b = rule c w b := by
  intro z
  have lo := c.lo
  have mid := c.mid
  have hi := c.hi
  have agree (k : ℕ) (odd : k%2=1) (a : k ≤ depth c ∨ k = extra c) :
      decode c z k = w k := by
    unfold decode
    split
    · rename_i e
      exact congrArg w e.symm
    · have h : k/2 < layer c + 1 := by unfold layer; omega
      rw [dite_eq_left h]
      exact congrArg w (show 2*(k/2)+1=k by omega)
  have restrict (P : ℕ → Prop)
      (p : ∀ k, P k → k%2=1 ∧ (k ≤ depth c ∨ k = extra c)) :
      view P (decode c z) = view P w := by
    funext k
    by_cases h : P k
    · simp [view,h,agree k (p k h).1 (p k h).2]
    · simp [view,h]
  by_cases h : c.j < c.i
  · have vis (k : ℕ) (e : visible L c.i c.j k) :
        k%2=1 ∧ (k ≤ depth c ∨ k = extra c) := by
      unfold visible foldAt at e
      unfold depth extra foldAt
      split <;> omega
    have eq : input L c.i c.j (decode c z) = input L c.i c.j w :=
      Prod.ext (restrict _ (fun k a => vis k ((coverage _ _ _ k lo h hi).1.mp (.inl a))))
        (restrict _ (fun k a => vis k ((coverage _ _ _ k lo h hi).1.mp (.inr a))))
    simp only [rule,src,dst,ite_eq_left h,eq,(deterministic _ _ _ lo h hi _ _).mp eq]
  · have eq := restrict (horizontal L c.i (c.i-1)) (by
      intro k a
      have p := (turn L c.i k (by omega) hi).1.mp a
      unfold foldAt at p
      unfold depth
      omega)
    simp only [rule,src,dst,ite_eq_right h,eq]

theorem perCell (W : Finset Word) (c : Cell L) :
    (rules W c).card ≤ 8 * 2 ^ layer c := by
  let C := ((Fin (layer c+1) → Bool) × Bool) × Bool
  have h : (rules W c).card ≤ (univ : Finset C).card := by
    apply card_le_card_of_surjOn (fun z => rule c (decode c z.1) z.2)
    intro r hr
    obtain ⟨⟨w,b⟩,_,rfl⟩ := mem_image.mp hr
    exact ⟨(((fun i => w (2*i.val+1)),w (extra c)),b),mem_univ _,compress c w b⟩
  refine h.trans ?_
  simp [C,pow_succ]
  exact le_of_eq (by ring)

private theorem band (c : Cell (2*d+1)) :
    layer c ≤ d ∧
    2*layer c+1 ≤ c.j ∧ 2*layer c+1 ≤ 2*(2*d+1)+1-c.i ∧
    depth c ≤ 2*layer c+2 := by
  have := c.lo
  have := c.mid
  have := c.hi
  unfold layer depth
  omega

private theorem shell (r : ℕ) :
    ((cells (2*d+1)).filter (fun c => layer c = r)).card ≤ 4 * (4*(d-r)+2) := by
  let key (c : Cell (2*d+1)) :=
    (decide (c.j ≤ 2*(2*d+1)+1-c.i), decide (depth c = 2*r+1), c.i-c.j)
  have h : ((cells (2*d+1)).filter (fun c => layer c = r)).card ≤
      ((univ : Finset Bool) ×ˢ (univ : Finset Bool) ×ˢ range (4*(d-r)+2)).card := by
    apply card_le_card_of_injOn key
    · intro c hc
      have a := (mem_filter.mp hc).2
      have b := band c
      simp [key]
      omega
    · intro x hx y hy e
      have a := (mem_filter.mp hx).2
      have b := (mem_filter.mp hy).2
      have p := band x
      have q := band y
      have := x.mid
      have := y.mid
      have := x.hi
      have := y.hi
      simp only [key,Prod.mk.injEq,decide_eq_decide] at e
      unfold depth at e p q
      have u : x.i = y.i := by omega
      have v : x.j = y.j := by omega
      cases x; cases y; simp_all
  simp at h
  omega

private theorem series (n : ℕ) :
    (∑ r ∈ range (n+1), 4 * (4*(n-r)+2) * (8*2^r)) + 128*n + 320 = 384 * 2^n := by
  induction n with
  | zero => norm_num
  | succ n ih =>
    rw [sum_range_succ']
    simp only [Nat.add_sub_add_right,pow_succ,Nat.sub_zero,pow_zero]
    have e : (∑ r ∈ range (n+1), 4 * (4*(n-r)+2) * (8*(2^r*2))) =
        (∑ r ∈ range (n+1), 4 * (4*(n-r)+2) * (8*2^r)) * 2 := by
      rw [sum_mul]
      apply sum_congr rfl
      intro r _
      ring
    rw [e]
    omega

/-- Counts distinct rules per tile across all possible memory tables. -/
theorem terms (d : ℕ) (W : Finset Word) :
    (∑ c ∈ cells (2*d+1), (rules W c).card) + 128*d + 320 ≤ 384*2^d := by
  have maps : ∀ c ∈ cells (2*d+1), layer c ∈ range (d+1) :=
    fun c _ => mem_range.mpr (Nat.lt_succ_of_le (band c).1)
  rw [← series d,← sum_fiberwise_of_maps_to maps]
  apply Nat.add_le_add_right
  apply Nat.add_le_add_right
  apply sum_le_sum
  intro r _
  let S := (cells (2*d+1)).filter (fun c => layer c = r)
  calc
    _ ≤ ∑ _c ∈ S, 8 * 2^r := by
      apply sum_le_sum
      intro c hc
      rw [← (mem_filter.mp hc).2]
      exact perCell W c
    _ = S.card * (8*2^r) := by simp
    _ ≤ _ := Nat.mul_le_mul_right _ (shell r)

def supportList (c : Cell L) (r : Label × Label) : Finset (Site L) :=
  (Set.Finite.of_injOn (fun _ _ => Set.mem_univ _) (locality c r.1 r.2)
    (Set.toFinite _)).toFinset

private theorem four (c : Cell L) (r : Label × Label) :
    (supportList c r).card ≤ 4 := by
  have e : (supportList c r).card ≤ (univ : Finset (Fin 4)).card := by
    apply card_le_card_of_injOn (slot c) (fun _ _ => mem_univ _)
    simpa [supportList] using locality c r.1 r.2
  simpa using e

def allSites (L : ℕ) (W : Finset Word) :=
  (cells L).biUnion fun c => (rules W c).biUnion (supportList c)

private theorem sitesBound (L : ℕ) (W : Finset Word) :
    (allSites L W).card ≤ (∑ c ∈ cells L, (rules W c).card) * 4 := by
  unfold allSites
  rw [sum_mul]
  refine card_biUnion_le.trans (sum_le_sum ?_)
  intro c _
  refine card_biUnion_le.trans ?_
  simpa using (sum_le_sum (s := rules W c) (fun r _ => four c r))

/-- Includes the N stored qubits and all wired routing sites. -/
theorem hardware (t : Cell (2*d+1) → ℝ) :
    Nat.card (wires (layout d t)) + Nat.card (Addr d) ≤ 1537 * 2^d := by
  let B := layout d t
  have sub : wires B ⊆ ↑(allSites (2*d+1) B.words) := by
    intro s hs
    simp only [wires,Set.mem_iUnion] at hs
    obtain ⟨c,hc,w,hw,D,h⟩ := hs
    exact mem_biUnion.mpr ⟨c,hc,mem_biUnion.mpr
      ⟨_,cover B.words c w hw (D ∘ B.index),by simpa [supportList] using h⟩⟩
  have le := Nat.card_le_card_of_injective (fun s : wires B =>
    (⟨s.val,sub s.property⟩ : ↥(allSites (2*d+1) B.words))) (by
      intro s u h; have eq := congrArg Subtype.val h; exact Subtype.ext eq)
  have sz : Nat.card ↥(allSites (2*d+1) B.words) = (allSites (2*d+1) B.words).card := by simp [Nat.card_eq_fintype_card]
  rw [sz] at le
  have a := le.trans (sitesBound _ _)
  have b := terms d B.words
  have eq : Nat.card (Addr d) = 2^d := by simp [Addr,Nat.card_eq_fintype_card]
  rw [eq]
  change Nat.card (wires B) + 2^d ≤ _
  omega

end
end QEDCore.TriangleCount
