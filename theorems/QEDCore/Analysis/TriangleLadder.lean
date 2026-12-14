import QEDCore.Analysis.TriangleBalance

namespace QEDCore.TriangleLadder
open TrianglePorts TriangleOperator TriangleSum TriangleBalance TriangleSites Finset
open scoped Classical
noncomputable section
variable {L : ℕ} (f : Ideal L) (x y : Cell L)

private theorem swap (ne : x ≠ y) (a : addable f.val x.i x.j)
    (b : removable f.val y.i y.j) :
    removable (up f x a).val y.i y.j ↔ addable (down f y b).val x.i x.j := by
  have xy : ¬(x.i = y.i ∧ x.j = y.j) := by cases x; cases y; simp_all
  have xl := x.lo
  have xm := x.mid
  have xh := x.hi
  have yl := y.lo
  have ym := y.mid
  have yh := y.hi
  simp only [removable,addable,up,down,advance,retreat,atCell] at a b ⊢
  grind

private theorem same (g : Ideal L)
    (h : ∀ i j, f.val.done i j ↔ g.val.done i j) : f = g := by
  apply Subtype.ext
  have ext (u v : Front (2*L)) (e : u.done = v.done) : u = v := by
    cases u; cases v; congr
  exact ext _ _ (funext fun i => funext fun j => propext (h i j))

private theorem undoUp (a : addable f.val x.i x.j) :
    ∃ b : removable (up f x a).val x.i x.j, down (up f x a) x b = f := by
  have b : removable (up f x a).val x.i x.j := by
    have lo := x.lo
    have mid := x.mid
    have hi := x.hi
    have nd := a.1
    simp only [removable,up,advance]
    refine ⟨Or.inr ⟨trivial,trivial⟩,?_,?_⟩
    · rintro h (p|p)
      · exact nd (f.val.closed lo mid le_rfl (by omega) h hi p)
      · omega
    · rintro h (p|p)
      · exact nd (f.val.closed lo mid (by omega) le_rfl (by omega) h p)
      · omega
  refine ⟨b,same _ _ ?_⟩
  intro i j
  have nd := a.1
  simp only [down,retreat,atCell,up,advance]
  grind

private theorem undoDown (b : removable f.val x.i x.j) :
    ∃ a : addable (down f x b).val x.i x.j, up (down f x b) x a = f := by
  have lo := x.lo
  have mid := x.mid
  have hi := x.hi
  have h := b.1
  have a : addable (down f x b).val x.i x.j := by
    simp only [addable,down,retreat,atCell]
    refine ⟨by grind,?_,?_⟩
    · intro e
      exact ⟨f.val.closed (by omega) (by omega) le_rfl (by omega) mid hi h,by omega⟩
    · intro e
      exact ⟨f.val.closed lo (by omega) (by omega) le_rfl mid hi h,by omega⟩
  refine ⟨a,same _ _ ?_⟩
  intro i j
  simp only [down,retreat,atCell,up,advance]
  grind

abbrev Mat (L : ℕ) := Matrix (Ideal L) (Ideal L) ℂ

def U (c : Cell L) : Mat L := Matrix.of fun g f =>
  if a : addable f.val c.i c.j then if g = up f c a then (weight c : ℂ) else 0 else 0
def V (c : Cell L) : Mat L := Matrix.of fun g f =>
  if b : removable f.val c.i c.j then if g = down f c b then (weight c : ℂ) else 0 else 0

private theorem mulU (A : Mat L) (g : Ideal L) :
    (A * U x) g f = if a : addable f.val x.i x.j then
      A g (up f x a) * (weight x : ℂ) else 0 := by
  rw [Matrix.mul_apply]
  by_cases a : addable f.val x.i x.j <;> simp [U,a,mul_ite]

private theorem mulV (A : Mat L) (g : Ideal L) :
    (A * V x) g f = if b : removable f.val x.i x.j then
      A g (down f x b) * (weight x : ℂ) else 0 := by
  rw [Matrix.mul_apply]
  by_cases b : removable f.val x.i x.j <;> simp [V,b,mul_ite]

private theorem off (ne : x ≠ y) : V y * U x = U x * V y := by
  have xy : ¬(x.i = y.i ∧ x.j = y.j) := by cases x; cases y; simp_all
  ext g f
  rw [mulU,mulV]
  by_cases a : addable f.val x.i x.j
  · by_cases b : removable f.val y.i y.j
    · rw [dite_eq_left a,dite_eq_left b]
      have e := swap f x y ne a b
      by_cases h : removable (up f x a).val y.i y.j
      · have eq : down (up f x a) y h = up (down f y b) x (e.mp h) := by
          apply same
          intro i j
          simp only [down,retreat,atCell,up,advance]
          grind
        simp only [V,U,Matrix.of_apply,dite_eq_left h,dite_eq_left (e.mp h),eq]
        split <;> ring
      · simp [V,U,h,mt e.mpr h]
    · have n : ¬removable (up f x a).val y.i y.j := by
        simp only [removable,up,advance] at b ⊢
        grind
      simp [a,b,V,n]
  · by_cases b : removable f.val y.i y.j
    · have n : ¬addable (down f y b).val x.i x.j := by
        simp only [addable,down,retreat,atCell] at a ⊢
        grind
      simp [a,b,U,n]
    · simp [a,b]

private theorem diag (g : Ideal L) :
    (V x * U x - U x * V x) g f =
      if g = f then ((weight x ^ 2 *
        (bit (addable f.val x.i x.j) - bit (removable f.val x.i x.j)) : ℝ) : ℂ) else 0 := by
  rw [Matrix.sub_apply,mulU,mulV]
  by_cases a : addable f.val x.i x.j
  · obtain ⟨b,h⟩ := undoUp f x a
    have n : ¬removable f.val x.i x.j := fun p => a.1 p.1
    simp [a,n,V,b,h,bit,pow_two]
  by_cases b : removable f.val x.i x.j
  · obtain ⟨p,h⟩ := undoDown f x b
    simp [a,b,U,p,h,bit,pow_two]; split <;> simp
  simp [a,b,bit]

def R (L : ℕ) : Mat L := ∑ c ∈ cells L, U c
def D (L : ℕ) : Mat L := ∑ c ∈ cells L, V c
def level (f : Ideal L) : ℂ := ↑(mass L - 2 * rank f)
def Z (L : ℕ) : Mat L := Matrix.diagonal level

theorem bracket (h : 0 < 2*L) :
    D L * R L - R L * D L = Z L := by
  have e : D L * R L - R L * D L =
      ∑ x ∈ cells L, (V x * U x - U x * V x) := by
    unfold D R
    rw [Finset.mul_sum,Finset.sum_mul,← Finset.sum_sub_distrib]
    apply sum_congr rfl
    intro x hx
    rw [Finset.sum_mul,Finset.mul_sum,← Finset.sum_sub_distrib]
    apply sum_eq_single_of_mem x hx
    intro y _ ne
    exact sub_eq_zero.mpr (off x y ne.symm)
  rw [e]
  ext g f
  rw [Matrix.sum_apply,Z,Matrix.diagonal_apply]
  simp only [diag]
  by_cases eq : g = f
  · simp only [eq,ite_true,level]
    rw [← Complex.ofReal_sum,divergence f h]
  · simp [eq]

private theorem adj (x : Cell L) : star (U x) = V x := by
  ext g f
  rw [Matrix.star_apply]
  by_cases a : addable g.val x.i x.j
  · by_cases e : f = up g x a
    · obtain ⟨b,h⟩ := undoUp g x a
      subst f
      simp [U,V,a,b,h]
    · have n (b : removable f.val x.i x.j) : g ≠ down f x b := by
        intro eq
        subst g
        exact e (undoDown f x b).choose_spec.symm
      simp [U,V,a,e]
      exact fun b eq => (n b eq).elim
  · have n (b : removable f.val x.i x.j) : g ≠ down f x b := by
      intro eq
      subst g
      exact a (undoDown f x b).choose
    simp [U,V,a]
    exact fun b eq => (n b eq).elim

theorem adjoint : star (R L) = D L := by simp only [R,D,star_sum,adj]

theorem raiseLevel : Z L * R L - R L * Z L = (-2 : ℂ) • R L := by
  unfold R
  rw [Finset.mul_sum,Finset.sum_mul,← Finset.sum_sub_distrib,Finset.smul_sum]
  apply sum_congr rfl
  intro x _
  ext g f
  rw [Z,Matrix.sub_apply,Matrix.diagonal_mul,Matrix.mul_diagonal,Matrix.smul_apply]
  by_cases a : addable f.val x.i x.j
  · by_cases e : g = up f x a
    · subst g
      simp [U,a,level,(ranks f x).1 a]
      ring
    · simp [U,a,e]
  · simp [U,a]

theorem lowerLevel : Z L * D L - D L * Z L = (2 : ℂ) • D L := by
  have eq := congrArg star (raiseLevel (L := L))
  have sz : star (Z L) = Z L := by
    ext i j
    by_cases e : i = j
    · subst i; simp [Z,level]
    · simp [Z,e,Ne.symm e]
  rw [star_sub,star_mul,star_mul,adjoint,sz,star_smul] at eq
  simpa [adjoint] using congrArg Neg.neg eq

theorem scaled :
    (speed L : ℂ) • clock (L := L) coupling = R L + D L := by
  ext g f
  simp only [clock,Matrix.smul_apply,Matrix.of_apply,R,D,Matrix.add_apply,Matrix.sum_apply,
    U,V,smul_eq_mul,Finset.mul_sum,← Finset.sum_add_distrib]
  apply sum_congr rfl
  intro c _
  have a : (speed L : ℂ) * (coupling c : ℂ) = (weight c : ℂ) := by
    exact_mod_cast (normalized c).2.2
  simp only [mul_add]
  split_ifs <;> simp [a]

def op (A : Mat L) := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Ideal L) A

private theorem act (v : Space (Ideal L)) (i : Ideal L) :
    op (Z L) v i = level i * v i := by
  change (Z L).mulVec v.ofLp i = _
  simp [Z,Matrix.mulVec_diagonal]

private theorem first : op (Z L) (ket (empty L)) = (mass L : ℂ) • ket (empty L) := by
  ext i
  rw [act]
  by_cases e : i = empty L
  · subst i
    simp [level,rank,empty,bit]
  · simp [ket,EuclideanSpace.single,e]

private theorem last (v : Space (Ideal L))
    (h : op (Z L) v = -(mass L : ℂ) • v) :
    ∃ a : ℂ, v = a • ket (full L) := by
  refine ⟨v (full L),?_⟩
  ext i
  by_cases e : i = full L
  · subst i; simp [ket,EuclideanSpace.single]
  have eq := congrArg (fun u : Space (Ideal L) => u i) h
  change op (Z L) v i = -(mass L : ℂ) * v i at eq
  rw [act] at eq
  have ne : level i ≠ -(mass L : ℂ) := by
    intro p
    have q : mass L - 2 * rank i = -mass L := by exact_mod_cast (show
        ((mass L - 2 * rank i : ℝ) : ℂ) = -(mass L : ℂ) from p)
    exact e ((terminal i).mp (by linarith))
  have z := (mul_eq_zero.mp (show (level i - -(mass L : ℂ)) * v i = 0 by
    rw [sub_mul,eq,sub_self])).resolve_left (sub_ne_zero.mpr ne)
  simp [z,ket,EuclideanSpace.single,e]

open NormedSpace Complex in
/-- Exact passive XOR read, with one global phase across memory tables,
addresses and answer bits. For d address bits the triangle has 4d+2 rows. -/
theorem exactRead (d : ℕ) :
    let L := 2*d+1
    let t : Cell L → ℝ := coupling
    ∃ a : ℂ, ‖a‖ = 1 ∧ ∀ (Q : Finset (Query d)) (b : Query d → ℂ),
      exp (((Real.pi/2)*speed L) • ((-I) • TriangleOperator.H t))
        (∑ q ∈ Q, b q • ket (io t q false)) =
        a • ∑ q ∈ Q, b q • ket (io t (xorRead q) true) := by
  let n := 2*d+1
  let F := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Ideal n)
  refine readout coupling (speed n) (F (R n)) (F (D n)) (F (Z n))
    ?_ ?_ ?_ ?_ ?_ (mass n) first last
  · rw [← map_add,← scaled,map_smul]
    ext v i
    simp only [smul_apply,PiLp.smul_apply,Complex.real_smul,smul_eq_mul]
    rfl
  · rw [← map_mul,← map_mul,← map_sub,bracket (by unfold n; omega)]
  · rw [← map_mul,← map_mul,← map_sub,raiseLevel,map_smul]
  · rw [← map_mul,← map_mul,← map_sub,lowerLevel,map_smul]
  · rw [← map_add]
    have h : IsSelfAdjoint (R n + D n) := by
      have e : star (D n) = R n := by rw [← adjoint,star_star]
      rw [IsSelfAdjoint,star_add,adjoint,e,add_comm]
    exact h.map F

end
end QEDCore.TriangleLadder
