import QEDCore.Analysis.FaultRadius

namespace QEDCore.SpectralPath

variable {V I : Type*}

/-- Edges are undirected for propagation of absolute errors. -/
def Step (a b : I → V) (u : I → ℝ) (keep : I → Prop) (x y : V) (w : ℝ) : Prop :=
  ∃ i, keep i ∧ u i = w ∧ ((a i = x ∧ b i = y) ∨ (a i = y ∧ b i = x))

inductive Path (a b : I → V) (u : I → ℝ) (keep : I → Prop) (s : V) : V → ℝ → Prop
  | start : Path a b u keep s s 0
  | next {x y d w} : Path a b u keep s x d → Step a b u keep x y w →
      Path a b u keep s y (d+w)

private theorem path_dual (a b : I → V) (u : I → ℝ) (keep : I → Prop)
    (hu : ∀ i, keep i → 0 ≤ u i) (s t : V) (r : ℝ) (hr : 0 ≤ r) :
    (∀ p : V → ℝ, (∀ i, keep i → |p (a i) - p (b i)| ≤ u i) → |p t - p s| ≤ r) ↔
    (∀ ε : ℝ, 0 < ε → ∃ d, Path a b u keep s t d ∧ d < r + ε) := by
  constructor
  · intro bound ε he
    let costs (v : V) := {d : ℝ | Path a b u keep s v d ∨ d = r + ε}
    have nn (v) : ∀ d ∈ costs v, 0 ≤ d := by
      intro d hd
      rcases hd with hp | eq
      · induction hp with
        | start => exact le_rfl
        | next _ h ih =>
          obtain ⟨i, hi, rfl, _⟩ := h
          exact add_nonneg ih (hu i hi)
      · exact eq.symm ▸ add_nonneg hr he.le
    let p (v : V) := sInf (costs v)
    have le (v) (d) (hd : d ∈ costs v) : p v ≤ d := csInf_le ⟨0, nn v⟩ hd
    have cap (v) : p v ≤ r + ε := le v _ (Or.inr rfl)
    have ext (x y w) (h : Step a b u keep x y w) : p y - w ≤ p x := by
      apply le_csInf (show (costs x).Nonempty from ⟨_, Or.inr rfl⟩)
      intro d hd
      rw [sub_le_iff_le_add]
      rcases hd with hp | eq
      · exact le _ _ (Or.inl (Path.next hp h))
      · obtain ⟨i, hi, rfl, _⟩ := h
        exact (cap y).trans (by linarith [hu i hi])
    have ht := bound p (by
      intro i hi
      have h₁ := ext (a i) (b i) (u i) ⟨i, hi, rfl, Or.inl ⟨rfl, rfl⟩⟩
      have h₂ := ext (b i) (a i) (u i) ⟨i, hi, rfl, Or.inr ⟨rfl, rfl⟩⟩
      rw [abs_le]
      constructor <;> linarith)
    have hs : p s ≤ 0 := le _ _ (Or.inl Path.start)
    by_contra! bad
    have h : r + ε ≤ p t := by
      apply le_csInf (show (costs t).Nonempty from ⟨_, Or.inr rfl⟩)
      intro d hd
      exact Or.elim hd (bad d) (fun eq => eq.ge)
    linarith [(abs_le.mp ht).2]
  · intro paths p hp
    by_contra! bad
    obtain ⟨d, path, hd⟩ := paths (|p t - p s| - r) (by linarith)
    have h : |p t - p s| ≤ d := by
      clear bad hd paths
      induction path with
      | start => simp
      | next _ step ih =>
        obtain ⟨i, hi, rfl, hxy⟩ := step
        have hh := abs_le.mp (hp i hi)
        rw [abs_le] at ih ⊢
        rcases hxy with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ <;> constructor <;> linarith
    linarith

/-- Any estimator of a difference of two potentials, including nonlinear
ones, can attain radius r iff paths of length arbitrarily close to r or
shorter survive the union of any two possible fault sets. -/
theorem recovery_iff (a b : I → V) (u : I → ℝ)
    (S : Finset I) (k : ℕ) (j : I) (r : ℝ) (hr : 0 ≤ r) (hu : ∀ i ∈ S, 0 ≤ u i) :
    (∃ A : (I → ℝ) → ℝ, ∀ y (p : V → ℝ),
      FaultRadius.Consistent S k u y (fun i => p (a i) - p (b i)) →
        |A y - (p (a j) - p (b j))| ≤ r) ↔
    (∀ E F : Finset I, E.card ≤ k → F.card ≤ k → ∀ ε : ℝ, 0 < ε →
      ∃ d, Path a b u (fun i => i ∈ S ∧ i ∉ E ∧ i ∉ F) (b j) (a j) d ∧ d < r + ε) := by
  let M (f : I → ℝ) := ∃ p : V → ℝ, f = fun i => p (a i) - p (b i)
  have h := FaultRadius.radius_iff S k u M j r hu (by
    rintro f ⟨p, rfl⟩
    refine ⟨fun v => -p v, ?_⟩
    funext i
    dsimp
    linarith) (by
    rintro f g ⟨p,rfl⟩ ⟨q,rfl⟩
    refine ⟨fun v => (p v - q v) / 2, ?_⟩
    funext i
    dsimp
    linarith)
  constructor
  · rintro ⟨A,hA⟩ E F he hf
    apply (path_dual a b u _ (fun i hi => hu i hi.1) (b j) (a j) r hr).mp
    intro p hp
    have hh := h.mp ⟨A, by
      rintro y f ⟨q,rfl⟩
      exact hA y q⟩
    exact hh E F he hf _ ⟨p,rfl⟩ (fun i hi hie hif => hp i ⟨hi,hie,hif⟩)
  · intro paths
    obtain ⟨A,hA⟩ := h.mpr (by
      rintro E F he hf f ⟨p,rfl⟩ hp
      let keep := fun i => i ∈ S ∧ i ∉ E ∧ i ∉ F
      exact (path_dual a b u keep (fun i hi => hu i hi.1) (b j) (a j) r hr).mpr
        (paths E F he hf) p (fun i hi => hp i hi.1 hi.2.1 hi.2.2))
    exact ⟨A,fun y p => hA y _ ⟨p,rfl⟩⟩

end QEDCore.SpectralPath
