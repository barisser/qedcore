import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A scalar test for rank-one versus rank-two attainment.
A list is any finite collection of incoherently summed real components.
For real quadratic forms two entries suffice to encode one complex vector.
A certificate gives a supporting inequality and its equality plane.
No assumption that stationary points have one-dimensional kernels is needed. -/
namespace QEDCore.PhaseRank
noncomputable section
set_option maxHeartbeats 800000

structure Binary where
  ff : ℝ
  hh : ℝ
  fh : ℝ

def Binary.eval (b : Binary) (x y c : ℝ) : ℝ := b.ff*x + b.hh*y + b.fh*c

variable {A : Type}

structure System (A : Type) where
  f : A → ℝ
  h : A → ℝ
  D : A → ℝ
  R : A → ℝ
  L : A → ℝ

structure Plane (s : System A) where
  a : ℝ
  b : ℝ
  i : ℝ
  j : ℝ
  strict : 0 < j
  lift : ℝ → ℝ → A
  fst : ∀ f h, s.f (lift f h) = f
  snd : ∀ f h, s.h (lift f h) = h
  d : Binary
  r : Binary
  detects : d.fh ≠ 0 ∨ r.fh ≠ 0
  rd : ∀ f h, s.D (lift f h) = d.eval (f^2) (h^2) (f*h)
  rr : ∀ f h, s.R (lift f h) = r.eval (f^2) (h^2) (f*h)
  support : ∀ z, s.L z ≤ a*s.D z + b*s.R z - i*(s.f z)^2 + j*(s.h z)^2
  tight : ∀ z, s.L z = a*s.D z + b*s.R z - i*(s.f z)^2 + j*(s.h z)^2 ↔
    z = lift (s.f z) (s.h z)

def total (g : A → ℝ) : List A → ℝ
  | [] => 0
  | z :: l => g z + total g l

variable {s : System A} (p : Plane s)

def X (s : System A) := total fun z => (s.f z)^2
def Y (s : System A) := total fun z => (s.h z)^2
def C (s : System A) := total fun z => s.f z * s.h z

def Plane.limit (p : Plane s) (x y c : ℝ) :=
  p.a*p.d.eval x y c + p.b*p.r.eval x y c - p.i*x + p.j*y

def Plane.fits (p : Plane s) (x y c : ℝ) (l : List A) :=
  X s l = x ∧ Y s l ≤ y ∧ total s.D l = p.d.eval x y c ∧ total s.R l = p.r.eval x y c

private def value (p : Plane s) (l : List A) :=
  p.a*total s.D l + p.b*total s.R l - p.i*X s l + p.j*Y s l

private theorem bound (l : List A) : total s.L l ≤ value p l := by
  induction l with
  | nil => simp [value, X, Y, total]
  | cons z l ih =>
    simp only [value, X, Y, total] at ih ⊢
    linarith only [ih, p.support z]

private theorem restrict (l : List A) (he : total s.L l = value p l) :
    total s.D l = p.d.eval (X s l) (Y s l) (C s l) ∧
    total s.R l = p.r.eval (X s l) (Y s l) (C s l) := by
  induction l with
  | nil => simp [X,Y,C,total,Binary.eval]
  | cons z l ih =>
    have step : value p (z::l) = p.a*s.D z + p.b*s.R z -
        p.i*(s.f z)^2 + p.j*(s.h z)^2 + value p l := by
      simp only [value, X, Y, total]
      ring
    rw [step, total] at he
    have eq := (p.tight z).mp (by linarith only [he, bound p l, p.support z])
    obtain ⟨hd,hr⟩ := ih (by linarith only [he, bound p l, p.support z])
    have dz := (congrArg s.D eq).trans (p.rd _ _)
    have rz := (congrArg s.R eq).trans (p.rr _ _)
    simp only [X,Y,C,total,Binary.eval] at hd hr dz rz ⊢
    constructor <;> linarith only [hd,hr,dz,rz]

/-- Every maximizer reaching the bound must exhaust the cap and
have the prescribed interference, even for arbitrarily many components. -/
@[trunk_theorem] theorem rigidity {x y c : ℝ} {l : List A} (hl : p.fits x y c l) :
    total s.L l ≤ p.limit x y c ∧
    (total s.L l = p.limit x y c → Y s l = y ∧ C s l = c) := by
  obtain ⟨hf,hh,hd,hr⟩ := hl
  have gap : p.limit x y c - value p l = p.j*(y-Y s l) := by
    unfold Plane.limit value
    rw [hf,hd,hr]
    ring
  have hnon := mul_nonneg p.strict.le (sub_nonneg.mpr hh)
  refine ⟨by linarith only [bound p l, gap, hnon], fun he => ?_⟩
  have hy : Y s l = y := by
    by_contra! h
    have pos := mul_pos p.strict (sub_pos.mpr (lt_of_le_of_ne hh h))
    linarith only [he, gap, bound p l, pos]
  obtain ⟨d,r⟩ := restrict p l (by rw [hy] at gap; linarith only [gap,he])
  rw [hf,hy,hd] at d
  rw [hf,hy,hr] at r
  unfold Binary.eval at d r
  refine ⟨hy,?_⟩
  rcases p.detects with h | h
  · exact mul_left_cancel₀ h (by linarith only [d])
  · exact mul_left_cancel₀ h (by linarith only [r])

private theorem moments (l : List A) (f h : ℝ) :
    0 ≤ h^2 * X s l - 2*f*h*C s l + f^2 * Y s l := by
  induction l with
  | nil => simp [X,Y,C,total]
  | cons z l ih =>
    simp only [X,Y,C,total] at ih ⊢
    linarith only [ih, sq_nonneg (h*s.f z-f*s.h z)]

private def onPlane (p : Plane s) (l : List A) :=
  ∀ z ∈ l, z = p.lift (s.f z) (s.h z)

private theorem lift_mem (f h : ℝ) :
    p.lift f h = p.lift (s.f (p.lift f h)) (s.h (p.lift f h)) := by
  rw [p.fst,p.snd]

private theorem attain {l : List A} (hl : onPlane p l) :
    p.fits (X s l) (Y s l) (C s l) l ∧
    total s.L l = p.limit (X s l) (Y s l) (C s l) := by
  have he : total s.L l = value p l := by
    induction l with
    | nil => simp [value,X,Y,total]
    | cons z l ih =>
      have htail := ih (fun t ht => hl t (List.mem_cons_of_mem _ ht))
      have hhead := (p.tight z).mpr (hl z (by simp))
      simp only [value, X, Y, total] at htail ⊢
      linarith only [htail,hhead]
  obtain ⟨hd,hr⟩ := restrict p l he
  refine ⟨⟨rfl,le_rfl,hd,hr⟩,?_⟩
  unfold Plane.limit
  rw [← hd,← hr]
  exact he

private theorem columns {x c : ℝ} (hx : 0 < x) :
    ∃ f h : ℝ, f^2 = x ∧ f*h = c ∧ h^2 = c^2/x := by
  let f := Real.sqrt x
  have hf : f^2 = x := Real.sq_sqrt hx.le
  have hn : f ≠ 0 := by intro h; rw [h] at hf; linarith
  exact ⟨f,c/f,hf,mul_div_cancel₀ _ hn,by rw [div_pow,hf]⟩

/-- A single real component attains the supporting value exactly on
the rank-one boundary. -/
@[trunk_theorem] theorem real_iff {x y c : ℝ} (hx : 0 < x) :
    (∃ z : A, p.fits x y c [z] ∧ total s.L [z] = p.limit x y c) ↔ c^2 = x*y := by
  constructor
  · rintro ⟨z,fit,he⟩
    obtain ⟨hy,hc⟩ := (rigidity p fit).2 he
    rw [← fit.1,← hy,← hc]
    simp only [X,Y,C,total]
    ring
  · intro h
    obtain ⟨f,g,hf,hc,hg⟩ := columns (c:=c) hx
    rw [h,mul_div_cancel_left₀ _ hx.ne'] at hg
    have he := attain p (l:=[p.lift f g]) (by
      intro z hz
      simp at hz
      exact hz.symm ▸ lift_mem p f g)
    simp only [X,Y,C,total,p.fst,p.snd,add_zero,hf,hc,hg] at he
    refine ⟨p.lift f g, ?_⟩
    simpa only [total,add_zero] using he

/-- Two real components (a complex vector for real quadratic forms)
suffice whenever any finite collection attains the bound. -/
@[trunk_theorem] theorem complex_iff {x y c : ℝ} (hx : 0 < x) :
    ((∃ l : List A, p.fits x y c l ∧ total s.L l = p.limit x y c) ↔ c^2 ≤ x*y) ∧
    (c^2 ≤ x*y → ∃ z w : A, p.fits x y c [z,w] ∧
      total s.L [z,w] = p.limit x y c) := by
  have two (h : c^2 ≤ x*y) : ∃ z w : A, p.fits x y c [z,w] ∧
      total s.L [z,w] = p.limit x y c := by
    obtain ⟨f,g,hf,hc,hg⟩ := columns (c:=c) hx
    let k := Real.sqrt (y - c^2/x)
    have hk : k^2 = y-c^2/x :=
      Real.sq_sqrt (sub_nonneg.mpr ((div_le_iff₀ hx).mpr (by linarith)))
    have he := attain p (l:=[p.lift f g,p.lift 0 k]) (by
      intro z hz
      simp at hz
      rcases hz with rfl | rfl
      · exact lift_mem p _ _
      · exact lift_mem p _ _)
    have hy : g^2 + k^2 = y := by linarith only [hg,hk]
    simp only [X,Y,C,total,p.fst,p.snd,add_zero,zero_pow (by decide : 2 ≠ 0),
      zero_mul,hf,hc,hy] at he
    refine ⟨p.lift f g,p.lift 0 k, ?_⟩
    simpa only [total,add_zero] using he
  refine ⟨⟨?_,?_⟩,two⟩
  · rintro ⟨l,fit,he⟩
    obtain ⟨hy,hc⟩ := (rigidity p fit).2 he
    have hp := moments (s:=s) l x c
    rw [fit.1,hy,hc] at hp
    apply le_of_mul_le_mul_left _ hx
    linarith only [hp]
  · intro h
    obtain ⟨z,w,fit,he⟩ := two h
    exact ⟨[z,w],fit,he⟩

/-- For a single complex optimizer the signed area of the two
amplitudes is fixed up to conjugation, and both components are tight. -/
@[trunk_theorem] theorem pair_area {x y c : ℝ} {z w : A}
    (fit : p.fits x y c [z,w]) (he : total s.L [z,w] = p.limit x y c) :
    z = p.lift (s.f z) (s.h z) ∧ w = p.lift (s.f w) (s.h w) ∧
      (s.f z*s.h w - s.f w*s.h z)^2 = x*y - c^2 := by
  obtain ⟨hy,hc⟩ := (rigidity p fit).2 he
  have hx := fit.1
  have hd := fit.2.2.1
  have hr := fit.2.2.2
  unfold Plane.limit at he
  rw [← hd,← hr,← hx,← hy] at he
  simp only [X,Y,total] at he
  refine ⟨(p.tight z).mp ?_,(p.tight w).mp ?_,?_⟩
  · linarith only [he,p.support z,p.support w]
  · linarith only [he,p.support z,p.support w]
  · rw [← hx,← hy,← hc]
    simp only [X,Y,C,total]
    ring

end
end QEDCore.PhaseRank
