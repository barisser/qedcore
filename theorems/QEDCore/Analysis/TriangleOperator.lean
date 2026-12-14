import QEDCore.Analysis.TriangleFinite
import QEDCore.Analysis.CoherentRead
import Mathlib.Analysis.CStarAlgebra.Matrix

namespace QEDCore.TriangleOperator
open TriangleSum TriangleSites TriangleFinite TrianglePorts
open scoped Classical
noncomputable section
variable {L : ℕ}

/-- Remove irrelevant values of a front outside the triangle. -/
abbrev Ideal (L : ℕ) := { f : Front (2*L) //
  ∀ i j, f.done i j → 1 ≤ j ∧ j ≤ i ∧ i ≤ 2*L }

instance : Finite (Ideal L) := by
  apply Finite.of_injective (fun f : Ideal L => fun c : Cell L => f.val.done c.i c.j)
  intro f g h
  have ext (x y : Front (2*L)) (e : x.done = y.done) : x = y := by
    cases x; cases y; congr
  apply Subtype.ext
  apply ext
  funext i j
  by_cases a : 1 ≤ j ∧ j ≤ i ∧ i ≤ 2*L
  · exact congrFun h ⟨i,j,a.1,a.2.1,a.2.2⟩
  exact propext ⟨fun p => (a (f.property i j p)).elim,fun p => (a (g.property i j p)).elim⟩

def up (f : Ideal L) (c : Cell L) (h : addable f.val c.i c.j) : Ideal L :=
  ⟨advance f.val c.i c.j h,by
    rintro i j (p|⟨rfl,rfl⟩)
    · exact f.property _ _ p
    · exact ⟨c.lo,c.mid,c.hi⟩⟩

def down (f : Ideal L) (c : Cell L) (h : removable f.val c.i c.j) : Ideal L :=
  ⟨retreat c f.val h,fun i j p => f.property i j p.1⟩

def empty (L : ℕ) : Ideal L :=
  ⟨⟨fun _ _ => False,by intros; contradiction⟩,by intros; contradiction⟩

def full (L : ℕ) : Ideal L :=
  ⟨⟨fun i j => 1 ≤ j ∧ j ≤ i ∧ i ≤ 2*L,by intros; exact ⟨by assumption,by assumption,by omega⟩⟩,
    fun _ _ h => h⟩

def clock (t : Cell L → ℝ) : Matrix (Ideal L) (Ideal L) ℂ :=
  Matrix.of fun g f =>
    ∑ c ∈ (Set.finite_univ : (Set.univ : Set (Cell L)).Finite).toFinset,
      ((if h : addable f.val c.i c.j then
         if g = up f c h then (t c : ℂ) else 0 else 0) +
       (if h : removable f.val c.i c.j then
         if g = down f c h then (t c : ℂ) else 0 else 0))

variable {d : ℕ} (t : Cell (2*d+1) → ℝ)
abbrev Query (d : ℕ) := (Addr d → Bool) × Addr d × Bool
abbrev Device := Basis (layout d t)

def code (q : Query d) (f : Ideal (2*d+1)) : Device t :=
  encode (layout d t) q.1 (pad q.2.1 q.2.2) f.val

def J (q : Query d) : Matrix (Device t) (Ideal (2*d+1)) ℂ :=
  Matrix.of fun y f => if y = code t q f then 1 else 0

scoped instance idealFintype : Fintype (Ideal L) := Fintype.ofFinite _
scoped instance deviceFintype : Fintype (Device t) := Fintype.ofFinite _

theorem intertwine (q : Query d) :
    matrix (layout d t) * J t q = J t q * clock t := by
  ext y f
  rw [Matrix.mul_apply,Matrix.mul_apply]
  simp only [J,Matrix.of_apply,mul_ite,mul_one,mul_zero,Finset.sum_ite_eq',
    Finset.mem_univ,ite_true]
  rw [code,binaryColumn]
  simp only [clock,Matrix.of_apply,Finset.mul_sum]
  rw [Finset.sum_comm (s := Finset.univ)]
  apply Finset.sum_congr rfl
  intro c _
  simp only [mul_add,Finset.sum_add_distrib]
  by_cases a : addable f.val c.i c.j <;> by_cases b : removable f.val c.i c.j <;>
    simp [a,b] <;> rfl

abbrev Space (n : Type) [Fintype n] := EuclideanSpace ℂ n

def embed (q : Query d) : Space (Ideal (2*d+1)) →L[ℂ] Space (Device t) :=
  (Matrix.toEuclideanLin (J t q)).toContinuousLinearMap

def H := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Device t) (matrix (layout d t))
def K := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Ideal (2*d+1)) (clock t)

theorem action (q : Query d) (v : Space (Ideal (2*d+1))) :
    H t (embed t q v) = embed t q (K t v) := by
  apply WithLp.ofLp_injective 2
  change (matrix (layout d t)).mulVec ((J t q).mulVec v.ofLp) =
    (J t q).mulVec ((clock t).mulVec v.ofLp)
  rw [Matrix.mulVec_mulVec,intertwine,Matrix.mulVec_mulVec]

def ket {n : Type} [Fintype n] [DecidableEq n] (i : n) : Space n := EuclideanSpace.single i 1

private theorem point (q : Query d) (f : Ideal (2*d+1)) :
    embed t q (ket f) = ket (code t q f) := by
  apply WithLp.ofLp_injective 2
  change (J t q).mulVec (ket f).ofLp = (ket (code t q f)).ofLp
  simp only [ket,EuclideanSpace.single,PiLp.ofLp_single]
  rw [Matrix.mulVec_single_one]
  funext y
  simp [Matrix.col,J,Pi.single_apply]

def portState (w : TriangleLabels.Word) (done : Bool) : Site L → Prop
  | .port k _ _ _ z => z = TriangleLabels.view (fun j => j = k ∧ j % 2 = 1) w
  | .start => done = false
  | .finish => done = true
  | _ => False

private theorem ends (pos : 0 < L) (D : TriangleLabels.Word → Bool)
    (w : TriangleLabels.Word) (s : Site L) :
    (state D w (empty L).val s ↔ portState w false s) ∧
    (state D w (full L).val s ↔ portState (TriangleLabels.read L D w) true s) := by
  cases s with
  | port k a b o z =>
    have e := TriangleLabels.ports L k a b D w
    simp only [portState,state,Link.outside,Link.shared,TriangleSites.H,V,e.1,e.2,empty,full]
    grind
  | _ =>
    simp only [portState,state,Link.inside,Link.east,Link.south,Link.westStore,
      Link.southStore,empty,full]
    grind

def io (q : Query d) (done : Bool) : Device t :=
  (q.1,fun s => portState (pad q.2.1 q.2.2) done s.val)

def xorRead (q : Query d) : Query d := (q.1,q.2.1,xor q.2.2 (q.1 q.2.1))

private theorem initial (q : Query d) : code t q (empty _) = io t q false := by
  refine Prod.ext rfl ?_
  funext s
  exact propext (ends (by omega : 0 < 2*d+1) (q.1 ∘ (layout d t).index)
    (pad q.2.1 q.2.2) s.val).1

private theorem finalState (q : Query d) : code t q (full _) = io t (xorRead q) true := by
  refine Prod.ext rfl ?_
  funext s
  have e := (ends (by omega : 0 < 2*d+1) (q.1 ∘ (layout d t).index)
    (pad q.2.1 q.2.2) s.val).2
  rw [(binary t q.1 q.2.1 q.2.2).2.1] at e
  exact propext e

private theorem portMem (q : Query d) (k : ℕ) (lo : 1 ≤ k) (hi : k ≤ 2*d+1)
    (odd : k%2 = 1) :
    Site.port k lo hi odd (TriangleLabels.view (fun j => j = k ∧ j % 2 = 1)
      (pad q.2.1 q.2.2)) ∈ wires (layout d t) := by
  let c : Cell (2*d+1) := ⟨k,1,le_rfl,lo,by omega⟩
  have hc : c ∈ (layout d t).cells := by simp [layout]
  have hw := (binary t q.1 q.2.1 q.2.2).1
  refine Set.mem_iUnion.mpr ⟨c,Set.mem_iUnion.mpr ⟨hc,Set.mem_iUnion.mpr
    ⟨_,Set.mem_iUnion.mpr ⟨hw,Set.mem_iUnion.mpr ⟨q.1,Or.inl ⟨?_,rfl,rfl⟩⟩⟩⟩⟩⟩
  have p := (TriangleLabels.ports _ k lo hi (q.1 ∘ (layout d t).index)
    (pad q.2.1 q.2.2)).1
  simp only [TriangleLabels.before,ite_eq_left hi] at p
  unfold src
  split
  · exact p.symm
  · rename_i h
    have a : k = 1 := by change ¬1 < k at h; omega
    simp only [c,show k-1 = 0 by omega]
    exact p.symm

theorem distinct (done : Bool) : Function.Injective (fun q => io t q done) := by
  intro q r h
  change io t q done = io t r done at h
  have mem := congrArg Prod.fst h
  have bits (k : ℕ) (lo : 1 ≤ k) (hi : k ≤ 2*d+1) (odd : k%2 = 1) :
      pad q.2.1 q.2.2 k = pad r.2.1 r.2.2 k := by
    let s : wires (layout d t) := ⟨_,portMem t q k lo hi odd⟩
    have p : (io t q done).2 s := Eq.refl _
    rw [h] at p
    change TriangleLabels.view (fun j => j = k ∧ j % 2 = 1) (pad q.2.1 q.2.2) =
      TriangleLabels.view (fun j => j = k ∧ j % 2 = 1) (pad r.2.1 r.2.2) at p
    simpa [TriangleLabels.view,odd] using congrFun p k
  refine Prod.ext mem (Prod.ext ?_ ?_)
  · funext i
    simpa [pad,i.isLt.ne,show (2*i.val+1)/2 = i.val by omega,i.isLt,
      show (2*i.val+1)%2 = 1 by omega] using bits (2*i.val+1) (by omega) (by omega) (by omega)
  · simpa [pad] using bits (2*d+1) (by omega) le_rfl (by omega)

open NormedSpace in
/-- Exact reduction at every time, without any bracket or spectral hypotheses. -/
theorem evolution (z : ℂ) (Q : Finset (Query d)) (b : Query d → ℂ) :
    exp (z • H t) (∑ q ∈ Q, b q • ket (io t q false)) =
      ∑ q ∈ Q, b q • embed t q (exp (z • K t) (ket (empty _))) := by
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro q _
  rw [map_smul,← initial,← point]
  exact congrArg (fun v => b q • v) (CoherentRead.expIntertwine
    (z • K t) (z • H t) (embed t q) (by
      intro v
      rw [smul_apply,smul_apply,map_smul,action]) _)

open NormedSpace Complex in
/-- All hypotheses on the dynamics are now confined to the finite clock.
The Hamiltonian and the maps for each binary input are fixed above. -/
theorem readout (s : ℝ)
    (R D Z : Space (Ideal (2*d+1)) →L[ℂ] Space (Ideal (2*d+1)))
    (scale : s • K t = R + D)
    (z : D * R - R * D = Z)
    (r : Z * R - R * Z = (-2 : ℂ) • R)
    (e : Z * D - D * Z = (2 : ℂ) • D)
    (hs : IsSelfAdjoint (R + D))
    (μ : ℂ) (start : Z (ket (empty (2*d+1))) = μ • ket (empty (2*d+1)))
    (last : ∀ v, Z v = (-μ) • v → ∃ a : ℂ, v = a • ket (full (2*d+1))) :
    ∃ a : ℂ, ‖a‖ = 1 ∧ ∀ (Q : Finset (Query d)) (b : Query d → ℂ),
      exp (((Real.pi/2)*s) • ((-I) • H t))
        (∑ q ∈ Q, b q • ket (io t q false)) =
        a • ∑ q ∈ Q, b q • ket (io t (xorRead q) true) := by
  have norm (f : Ideal (2*d+1)) : ‖ket f‖ = 1 := by
    simp [ket,EuclideanSpace.single]
  have h := CoherentRead.coherent (embed t) (H t) s R D Z z r e hs
    (by intro q v; rw [action,← scale,smul_apply,ContinuousLinearMap.map_smul_of_tower])
    _ _ (norm _) (norm _) μ start last
  simpa only [point,initial,finalState] using h

end
end QEDCore.TriangleOperator
