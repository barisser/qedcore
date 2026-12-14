import QEDCore.Analysis.TriangleOperator

namespace QEDCore.TriangleBalance
open TrianglePorts TriangleOperator TriangleSum Finset
open scoped Classical
noncomputable section
variable {L : ℕ} (f : Ideal L)

def bit (P : Prop) : ℝ := if P then 1 else 0
def entry (p k : ℕ) := bit (f.val.done (p+k+1) (k+1))
def pop (p : ℕ) := ∑ k ∈ range (2*L-p), entry f p k
def flux (p k : ℕ) := bit (addable f.val (p+k+1) (k+1)) -
  bit (removable f.val (p+k+1) (k+1))
def carry (p k : ℕ) :=
  bit (f.val.done (p+k) (k+1) ∧ 0 < k ∧ ¬f.val.done (p+k+1) k)

private theorem localFlux (p k : ℕ) (hi : p+k+1 ≤ 2*L) :
    flux f p k =
      bit ((0 < k → f.val.done (p+k+1) k) ∧ (0 < p → f.val.done (p+k) (k+1))) +
      bit ((0 < p ∧ f.val.done (p+k+1) (k+2)) ∨ f.val.done (p+k+2) (k+1)) -
      2 * entry f p k := by
  have before : f.val.done (p+k+1) (k+1) →
      ((0 < k → f.val.done (p+k+1) k) ∧ (0 < p → f.val.done (p+k) (k+1))) := by
    intro h
    constructor <;> intro t <;>
      exact f.val.closed (by omega) (by omega) (by omega) (by omega) (by omega) hi h
  have after : ((0 < p ∧ f.val.done (p+k+1) (k+2)) ∨ f.val.done (p+k+2) (k+1)) →
      f.val.done (p+k+1) (k+1) := by
    rintro (⟨t,h⟩|h) <;> obtain ⟨a,b,c⟩ := f.property _ _ h <;>
      exact f.val.closed (by omega) (by omega) (by omega) (by omega) b c h
  have bd : f.val.done (p+k+2) (k+1) → p+k+1 < 2*L :=
    fun h => (f.property _ _ h).2.2
  unfold flux entry addable removable bit
  simp only [Nat.add_sub_cancel]
  grind

private theorem bulk (p k : ℕ) (hi : p+1+k+1 ≤ 2*L) :
    flux f (p+1) k = entry f p k + entry f (p+2) k - 2 * entry f (p+1) k +
      (carry f (p+1) (k+1) - carry f (p+1) k) := by
  rw [localFlux f _ _ hi]
  unfold entry carry bit
  simp only [show p+1+k = p+k+1 by omega,show p+2+k+1 = p+k+1+2 by omega,
    show p+1+(k+1) = p+k+1+1 by omega]
  grind

private theorem diag (k : ℕ) (hi : k+1 ≤ 2*L) :
    flux f 0 k = 2 * entry f 1 k - 2 * entry f 0 k +
      (bit (0 < k → f.val.done (k+1) k) - bit (0 < k+1 → f.val.done (k+2) (k+1))) := by
  rw [localFlux f _ _ (by omega)]
  simp [entry,bit,show 1+k+1=k+2 by omega]
  grind

private theorem extend (p n : ℕ) (hn : n = 2*L-p+1) :
    (∑ k ∈ range n, entry f p k) = pop f p := by
  have z : ¬f.val.done (p+(2*L-p)+1) (2*L-p+1) := by
    intro h
    have := (f.property _ _ h).2.2
    omega
  rw [hn,sum_range_succ]
  simp [pop,entry,bit,z]

def total (p : ℕ) := ∑ k ∈ range (2*L-p), flux f p k

private theorem bulkSum (p : ℕ) (h : p+1 < 2*L) :
    total f (p+1) = pop f p - 2 * pop f (p+1) + pop f (p+2) := by
  let n := 2*L-(p+1)
  have z : ¬f.val.done (p+1+n+1) n := by
    intro e
    have := (f.property _ _ e).2.2
    omega
  have last : carry f (p+1) n = entry f p n := by
    unfold carry entry
    rw [show p+1+n = p+n+1 by omega]
    simp [show 0 < n by omega,show p+n+1+1=p+1+n+1 by omega,z]
  have first : carry f (p+1) 0 = 0 := by simp [carry,bit]
  have u : pop f p = (∑ k ∈ range n, entry f p k) + entry f p n := by
    rw [pop,show 2*L-p=n+1 by omega,sum_range_succ]
  unfold total
  rw [sum_congr rfl (fun k hk => bulk f p k (by have := mem_range.mp hk; omega)),
      sum_add_distrib,sum_sub_distrib,sum_add_distrib,← mul_sum,sum_range_sub,
      extend f (p+2) _ (by omega),first,u]
  change _ + (carry f (p+1) n - 0) = _
  rw [last]
  unfold pop
  dsimp [n]
  ring

private theorem diagSum (h : 0 < 2*L) :
    total f 0 = 1 - 2*(pop f 0 - pop f 1) := by
  let b := fun k : ℕ => bit (0 < k → f.val.done (k+1) k)
  have first : b 0 = 1 := by simp [b,bit]
  have last : b (2*L) = 0 := by
    have z : ¬f.val.done (2*L+1) (2*L) := by
      intro e
      have := (f.property _ _ e).2.2
      omega
    simp [b,bit,h,z]
  unfold total
  rw [Nat.sub_zero,sum_congr rfl (fun k hk => diag f k (mem_range.mp hk)),
    sum_add_distrib,sum_sub_distrib,← mul_sum,← mul_sum,
    extend f 1 _ (by omega),sum_range_sub' b,first,last]
  unfold pop
  simp only [Nat.sub_zero]
  ring

def cells (L : ℕ) := (Set.finite_univ : (Set.univ : Set (Cell L)).Finite).toFinset

theorem byDiagonal (g : ℕ → ℕ → ℝ) :
    (∑ c ∈ cells L, g (c.i-c.j) (c.j-1)) =
      ∑ p ∈ range (2*L), ∑ k ∈ range (2*L-p), g p k := by
  have maps : ∀ c ∈ cells L, c.i-c.j ∈ range (2*L) := by
    intro c _
    have := c.lo
    have := c.mid
    have := c.hi
    exact mem_range.mpr (by omega)
  rw [← sum_fiberwise_of_maps_to (g := fun c : Cell L => c.i-c.j) maps]
  apply sum_congr rfl
  intro p _
  apply sum_bij (fun c _ => c.j-1)
  · intro c hc
    have := c.lo
    have := c.mid
    have := c.hi
    have := (mem_filter.mp hc).2
    exact mem_range.mpr (by omega)
  · rintro ⟨i,j,a,b,e⟩ h ⟨r,s,d,u,v⟩ h' eq
    simp only [mem_filter] at h h'
    dsimp at *
    congr <;> omega
  · intro k hk
    have := mem_range.mp hk
    refine ⟨⟨p+k+1,k+1,by omega,by omega,by omega⟩,?_,rfl⟩
    simp [cells]
  · intro c hc
    rw [(mem_filter.mp hc).2]

def rank (f : Ideal L) := ∑ c ∈ cells L, bit (f.val.done c.i c.j)

private theorem rankSum :
    rank f = ∑ p ∈ range (2*L), ((p:ℝ)+1)*(pop f p - pop f (p+1)) := by
  have e : rank f = ∑ p ∈ range (2*L), pop f p := by
    unfold rank pop
    rw [← byDiagonal (entry f)]
    apply sum_congr rfl
    intro c _
    have := c.lo
    have := c.mid
    unfold entry
    rw [show c.i-c.j+(c.j-1)+1=c.i by omega,Nat.sub_add_cancel (by omega)]
  let b := fun p => (p:ℕ) * pop f p
  have t := sum_range_sub' b (2*L)
  have z : b 0 - b (2*L) = 0 := by simp [b,pop]
  rw [e,← add_zero (∑ p ∈ range (2*L), pop f p),← z,← t,← sum_add_distrib]
  apply sum_congr rfl
  intro p _
  unfold b
  push_cast
  ring

def scaleSq (L : ℕ) : ℝ := (↑(2*L : ℕ) : ℝ) * (↑(2*L : ℕ) + 1)
def mass (L : ℕ) := scaleSq L / 2
def square (L p : ℕ) := if p = 0 then mass L else scaleSq L - (p:ℝ)*(p+1)
def weight (c : Cell L) := Real.sqrt (square L (c.i-c.j))

private theorem weighted (h : 0 < 2*L) :
    (∑ p ∈ range (2*L), square L p * total f p) = mass L - 2 * rank f := by
  let n := fun p => pop f (p-1) - pop f p
  have zero : square L (2*L) = 0 := by simp [square,h.ne',scaleSq]
  have e := PassiveClock.balance (2*L) n
  simp only [n,Nat.add_sub_cancel,Nat.reduceSub] at e
  rw [rankSum,← add_zero (∑ p ∈ range (2*L), square L p * total f p),
    ← show square L (2*L) * total f (2*L) = 0 by rw [zero,zero_mul],
    ← sum_range_succ,sum_range_succ',add_comm]
  refine Eq.trans ?_ e
  congr 1
  · rw [diagSum f h]
    simp [square,mass,scaleSq]
  · apply sum_congr rfl
    intro p hp
    have := mem_range.mp hp
    by_cases lt : p+1 < 2*L
    · rw [bulkSum f p lt,show p+2-1=p+1 by omega]
      simp only [square,Nat.succ_ne_zero,ite_false,scaleSq, Nat.cast_add,Nat.cast_one]
      ring
    · have a : p+1 = 2*L := by omega
      rw [a,zero,zero_mul]
      rw [← a]
      push_cast
      ring

theorem divergence (h : 0 < 2*L) :
    (∑ c ∈ cells L, weight c ^ 2 *
      (bit (addable f.val c.i c.j) - bit (removable f.val c.i c.j))) =
      mass L - 2 * rank f := by
  rw [← weighted f h]
  simp only [total,mul_sum]
  rw [← byDiagonal (fun p k => square L p * flux f p k)]
  apply sum_congr rfl
  intro c _
  have lo := c.lo
  have mid := c.mid
  have hi := c.hi
  have a : (↑(c.i-c.j : ℕ) : ℝ) ≤ ↑(2*L : ℕ) := by exact_mod_cast (by omega : c.i-c.j ≤ 2*L)
  have pos : 0 ≤ square L (c.i-c.j) := by
    unfold square mass scaleSq
    split
    · positivity
    · exact sub_nonneg.mpr (mul_le_mul a (by linarith) (by positivity) (by positivity))
  rw [weight,Real.sq_sqrt pos,flux,show c.i-c.j+(c.j-1)+1=c.i by omega,
    Nat.sub_add_cancel lo]

theorem ranks (c : Cell L) :
    (∀ h : addable f.val c.i c.j, rank (up f c h) = rank f + 1) ∧
    (∀ h : removable f.val c.i c.j, rank (down f c h) = rank f - 1) := by
  have eq (x : Cell L) : (x.i = c.i ∧ x.j = c.j) ↔ x = c := by
    cases x; cases c; simp
  have hc : c ∈ cells L := by simp [cells]
  constructor
  · intro h
    unfold rank
    rw [← sum_ite_eq' (cells L) c (fun _ => (1:ℝ)) |>.trans (ite_eq_left hc) ,
        ← sum_add_distrib]
    apply sum_congr rfl
    intro x _
    by_cases e : x = c
    · subst x
      simp [up,advance,bit,h.1]
    · simp [up,advance,bit,eq,e]
  · intro h
    unfold rank
    rw [← sum_ite_eq' (cells L) c (fun _ => (1:ℝ)) |>.trans (ite_eq_left hc),
        ← sum_sub_distrib]
    apply sum_congr rfl
    intro x _
    by_cases e : x = c
    · subst x
      simp [down,TriangleSites.retreat,TriangleSites.atCell,bit,h.1]
    · have ne : ¬TriangleSites.atCell c x.i x.j := fun h => e ((eq x).mp h)
      simp [down,TriangleSites.retreat,bit,ne,e]

private theorem count :
    (∑ _c ∈ cells L, (1:ℝ)) = mass L := by
  rw [byDiagonal (fun _ _ => (1:ℝ))]
  have e (m : ℕ) : (∑ p ∈ range m, (↑(m-p : ℕ) : ℝ)) = (m:ℝ)*(m+1)/2 := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [sum_range_succ']
      simp only [Nat.add_sub_add_right,ih,Nat.sub_zero,Nat.cast_add,Nat.cast_one]
      ring
  simpa [mass,scaleSq] using e (2*L)

theorem terminal : rank f = mass L ↔ f = full L := by
  rw [rank,← count]
  have eq := sum_eq_sum_iff_of_le (s := cells L)
    (f := fun c => bit (f.val.done c.i c.j)) (g := fun _ => (1:ℝ))
    (by intro c _; unfold bit; split <;> norm_num)
  rw [eq]
  constructor
  · intro h
    apply Subtype.ext
    have ext (x y : Front (2*L)) (e : x.done = y.done) : x = y := by
      cases x; cases y; congr
    apply ext
    funext i j
    apply propext
    refine ⟨f.property i j,?_⟩
    rintro ⟨a,b,d⟩
    have p := h ⟨i,j,a,b,d⟩ (by simp [cells])
    simpa [bit] using p
  · rintro rfl c _
    simp [full,bit,c.lo,c.mid,c.hi]

def speed (L : ℕ) := Real.sqrt (scaleSq L)
def coupling (c : Cell L) := weight c / speed L

theorem normalized (c : Cell L) :
    0 ≤ coupling c ∧ coupling c ≤ 1 ∧ speed L * coupling c = weight c := by
  have a := c.lo
  have b := c.mid
  have d := c.hi
  have h : 0 < 2*L := by omega
  have pos : 0 < speed L := by unfold speed scaleSq; positivity
  have le : weight c ≤ speed L := by
    apply Real.sqrt_le_sqrt
    unfold square mass
    split
    · have u : 0 ≤ scaleSq L := by unfold scaleSq; positivity
      linarith
    · exact sub_le_self _ (by positivity)
  unfold coupling
  exact ⟨div_nonneg (Real.sqrt_nonneg _) pos.le, (div_le_one pos).mpr le,
    mul_div_cancel₀ _ pos.ne'⟩

end
end QEDCore.TriangleBalance
