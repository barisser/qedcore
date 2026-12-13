import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Prod
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

namespace QEDCore.AffineWalk
open Finset
variable {V : Type*}

structure Arc (V : Type*) where
  src : V
  dst : V
  m : ℝ
  c : ℝ

noncomputable def price (e : Arc V) (q : ℝ) := e.m * q + e.c

noncomputable def join (e f : Arc V) : Arc V :=
  ⟨e.src, f.dst, e.m + f.m, e.c + f.c⟩

/-- Paths may repeat vertices. Parallel edges retain their distinct costs. -/
inductive Walk (E : Finset (Arc V)) : Arc V → Prop
  | edge {e} (h : e ∈ E) : Walk E e
  | step {e f} (a : Walk E e) (b : Walk E f) (h : e.dst = f.src) : Walk E (join e f)

def Fits (E : Finset (Arc V)) (q : ℝ) (p : V → ℝ) :=
  ∀ e ∈ E, p e.dst - p e.src ≤ price e q

private theorem along {E : Finset (Arc V)} {q : ℝ} {p : V → ℝ} (h : Fits E q p)
    {e} (w : Walk E e) : p e.dst - p e.src ≤ price e q := by
  induction w with
  | edge g => exact h _ g
  | @step e f a b link he hf =>
    rw [link] at he
    simp only [price, join] at *
    linarith

def Pairs (E : Finset (Arc V)) :=
  ∀ e f, Walk E e → Walk E f → e.src = e.dst → f.src = f.dst →
    ∃ q : ℝ, 0 ≤ q ∧ 0 ≤ price e q ∧ 0 ≤ price f q

private theorem diagonal {E : Finset (Arc V)} (d : ∀ e ∈ E, e.src = e.dst)
    (pair : Pairs E) : ∃ q : ℝ, 0 ≤ q ∧ ∀ e ∈ E, 0 ≤ price e q := by
  classical
  by_cases ne : E.Nonempty
  · let low := fun e : Arc V => if 0 < e.m then max 0 (-e.c / e.m) else 0
    obtain ⟨i,hi,top⟩ := E.exists_max_image low ne
    have pos : 0 ≤ low i := by unfold low; split <;> simp
    refine ⟨low i,pos,fun j hj => ?_⟩
    obtain ⟨q,hq,qi,qj⟩ := pair i j (.edge hi) (.edge hj) (d i hi) (d j hj)
    unfold price at *
    have h : low i ≤ q := by
      unfold low
      split
      · rename_i hm
        exact max_le hq ((div_le_iff₀ hm).mpr (by linarith))
      exact hq
    by_cases hjm : 0 < j.m
    · have t := top j hj
      rw [show low j = max 0 (-j.c / j.m) by simp [low,hjm]] at t
      have u := (div_le_iff₀ hjm).mp ((le_max_right _ _).trans t)
      linarith
    linarith [mul_le_mul_of_nonpos_left h (le_of_not_gt hjm)]
  exact ⟨0,le_rfl,fun i hi => (ne ⟨i,hi⟩).elim⟩

private theorem between (L U : Finset (Arc V)) (l u : Arc V → ℝ)
    (h : ∀ i ∈ L, ∀ j ∈ U, l i ≤ u j) :
    ∃ t, (∀ i ∈ L, l i ≤ t) ∧ ∀ j ∈ U, t ≤ u j := by
  by_cases hl : L.Nonempty
  · obtain ⟨i,hi,top⟩ := L.exists_max_image l hl
    exact ⟨l i,top,h i hi⟩
  by_cases hu : U.Nonempty
  · obtain ⟨j,_,bot⟩ := U.exists_min_image u hu
    exact ⟨u j,fun i hi => (hl ⟨i,hi⟩).elim,bot⟩
  exact ⟨0,fun i hi => (hl ⟨i,hi⟩).elim,fun j hj => (hu ⟨j,hj⟩).elim⟩

/-- Eliminate a vertex by composing incoming and outgoing edges. Retain
every loop, even at an eliminated vertex, as a constraint on q. -/
private theorem extend (s : Finset V) (E : Finset (Arc V))
    (supp : ∀ e ∈ E, e.src = e.dst ∨ (e.src ∈ s ∧ e.dst ∈ s)) (pair : Pairs E) :
    ∃ q : ℝ, 0 ≤ q ∧ ∃ p, Fits E q p := by
  classical
  induction s using Finset.induction_on generalizing E with
  | empty =>
    obtain ⟨q,hq,h⟩ := diagonal (E := E) (by simpa using supp) pair
    exact ⟨q,hq,fun _ => 0,fun e he => by simpa using h e he⟩
  | @insert x s _ ih =>
    let L := E.filter fun e => e.src = x ∧ e.dst ≠ x
    let U := E.filter fun e => e.dst = x ∧ e.src ≠ x
    let R := E.filter fun e => e.src = e.dst ∨ (e.src ≠ x ∧ e.dst ≠ x)
    let F := R ∪ (U ×ˢ L).image (fun ij => join ij.1 ij.2)
    have walk {e} (he : e ∈ F) : Walk E e := by
      rcases mem_union.mp he with hr|hc
      · exact .edge (mem_filter.mp hr).1
      obtain ⟨⟨u,l⟩,h,rfl⟩ := mem_image.mp hc
      obtain ⟨hu,hl⟩ := mem_product.mp h
      exact .step (.edge (mem_filter.mp hu).1) (.edge (mem_filter.mp hl).1)
        ((mem_filter.mp hu).2.1.trans (mem_filter.mp hl).2.1.symm)
    have lift {e} (h : Walk F e) : Walk E e := by
      induction h with
      | edge g => exact walk g
      | step _ _ link a b => exact .step a b link
    have hs (e) (he : e ∈ F) : e.src = e.dst ∨ (e.src ∈ s ∧ e.dst ∈ s) := by
      rcases mem_union.mp he with hr|hc
      · obtain ⟨h,eq|⟨a,b⟩⟩ := mem_filter.mp hr
        · exact .inl eq
        simpa [a,b] using supp e h
      obtain ⟨⟨u,l⟩,h,rfl⟩ := mem_image.mp hc
      obtain ⟨hu,hl⟩ := mem_product.mp h
      obtain ⟨hu,a,b⟩ := mem_filter.mp hu
      obtain ⟨hl,c,d⟩ := mem_filter.mp hl
      right
      exact ⟨(mem_insert.mp ((supp u hu).resolve_left (fun t => b (t.trans a))).1).resolve_left b,
        (mem_insert.mp ((supp l hl).resolve_left (fun t => d (t.symm.trans c))).2).resolve_left d⟩
    obtain ⟨q,hq,p,hp⟩ := ih F hs (fun e f g h => pair e f (lift g) (lift h))
    have meet (l) (hl : l ∈ L) (u) (hu : u ∈ U) :
        p l.dst - price l q ≤ p u.src + price u q := by
      have edge : join u l ∈ F := mem_union_right _ (mem_image.mpr
        ⟨(u,l),mem_product.mpr ⟨hu,hl⟩,rfl⟩)
      have h := hp _ edge
      simp only [join, price] at h ⊢
      linarith
    obtain ⟨t,lo,hi⟩ := between L U (fun l => p l.dst - price l q)
      (fun u => p u.src + price u q) meet
    refine ⟨q,hq,fun y => if y = x then t else p y,fun e he => ?_⟩
    by_cases eq : e.src = e.dst
    · have h := hp e (mem_union_left _ (mem_filter.mpr ⟨he,.inl eq⟩))
      simpa [eq] using h
    by_cases a : e.src = x
    · have b : e.dst ≠ x := fun v => eq (a.trans v.symm)
      simp [a,b]
      linarith [lo e (mem_filter.mpr ⟨he,a,b⟩)]
    by_cases b : e.dst = x
    · simp [a,b]
      linarith [hi e (mem_filter.mpr ⟨he,b,a⟩)]
    simpa [a,b] using hp e (mem_union_left _ (mem_filter.mpr ⟨he,.inr ⟨a,b⟩⟩))

/-- A finite family of affine difference constraints admits a common
nonnegative parameter and arbitrary vertex potentials iff each pair
of closed walks admits a common nonnegative parameter. A walk may be
paired with itself. No connectedness or boundedness assumption. -/
theorem two_walks (E : Finset (Arc V)) :
    (∃ q : ℝ, 0 ≤ q ∧ ∃ p, Fits E q p) ↔ Pairs E := by
  classical
  constructor
  · rintro ⟨q,hq,p,hp⟩ e f we wf he hf
    refine ⟨q,hq,?_,?_⟩
    · simpa [he] using along hp we
    · simpa [hf] using along hp wf
  exact extend (E.image Arc.src ∪ E.image Arc.dst) E
    (fun e he => .inr ⟨mem_union_left _ (mem_image_of_mem _ he),
      mem_union_right _ (mem_image_of_mem _ he)⟩)

end QEDCore.AffineWalk
