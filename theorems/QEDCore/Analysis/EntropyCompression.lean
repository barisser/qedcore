import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

open MeasureTheory intervalIntegral
open scoped Interval
namespace QEDCore.EntropyCompression

def mix (x y t : ℝ) := (y-x)*t+x
noncomputable def kernel (x y u t : ℝ) := (x*u^2) * ((y-x) * (mix x y t)⁻¹) * (-1)
def trial (x y u v t : ℝ) :=
  (x-y)*u^2 + t*(2*(x-y)*u*v - mix x y t*v^2)

def Valid (x y u : ℝ) : Prop := 0 ≤ x ∧ 0 ≤ y ∧ (0 < y ∨ x = 0 ∨ u = 0)

private theorem mix_pos {x y t : ℝ} (hx : 0 < x) (hy : 0 < y)
    (ht : t ∈ Set.Icc (0:ℝ) 1) : 0 < mix x y t := by
  unfold mix
  rcases lt_or_eq_of_le ht.2 with h|h
  · nlinarith [mul_pos hx (sub_pos.mpr h), mul_nonneg hy.le ht.1]
  · rw [h]; linarith

private theorem integrate {x y u : ℝ} (h : Valid x y u) :
    IntervalIntegrable (kernel x y u) volume 0 1 ∧
    (∫ t in (0:ℝ)..1, kernel x y u t) = x*u^2*(Real.log x-Real.log y) := by
  by_cases hz : x = 0 ∨ u = 0
  · have h0 : kernel x y u = fun _ => 0 := by
      funext t; rcases hz with rfl|rfl <;> simp [kernel]
    rw [h0]; rcases hz with rfl|rfl <;> simp
  have hx := lt_of_le_of_ne h.1 (Ne.symm (fun a => hz (.inl a)))
  have hy := h.2.2.resolve_right hz
  constructor
  · apply ContinuousOn.intervalIntegrable
    rw [Set.uIcc_of_le zero_le_one]
    have hi : ContinuousOn (fun t => (mix x y t)⁻¹) (Set.Icc 0 1) :=
      (show ContinuousOn (mix x y) _ by unfold mix; fun_prop).inv₀
        (fun t ht => (mix_pos hx hy ht).ne')
    exact (continuousOn_const.mul (continuousOn_const.mul hi)).mul continuousOn_const
  · unfold kernel mix
    rw [intervalIntegral.integral_mul_const, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
      mul_integral_comp_mul_add (f := fun z : ℝ => z⁻¹)]
    simp only [mul_zero, zero_add, mul_one, sub_add_cancel]
    rw [integral_inv_of_pos hx hy, Real.log_div hy.ne' hx.ne']
    ring

private theorem opt {x y u t : ℝ} (h : Valid x y u) (ht : t ∈ Set.Ioo (0:ℝ) 1) (v : ℝ) :
    trial x y u v t ≤ kernel x y u t ∧
    trial x y u ((x-y)*u / mix x y t) t = kernel x y u t := by
  have hx := h.1
  have hy := h.2.1
  have hd : 0 ≤ mix x y t := by
    unfold mix
    nlinarith [mul_nonneg hx (sub_nonneg.mpr ht.2.le),mul_nonneg hy ht.1.le]
  rcases hd.eq_or_lt with hz|hd
  · unfold mix at hz
    have h0 : x=0 := by
      by_contra hn
      nlinarith [mul_nonneg hy ht.1.le,mul_pos (lt_of_le_of_ne hx (Ne.symm hn)) (sub_pos.mpr ht.2)]
    have h1 : y=0 := by rw [h0] at hz; simpa [ht.1.ne'] using hz.symm
    simp [h0,h1,trial,kernel,mix]
  · unfold trial kernel
    constructor
    · apply le_of_mul_le_mul_left _ hd
      have hh := mul_nonneg ht.1.le (sq_nonneg ((x-y)*u - mix x y t*v))
      field_simp
      unfold mix at *
      linarith only [hh]
    · field_simp
      unfold mix
      ring

variable {ι κ : Type} [Fintype ι] [Fintype κ]

noncomputable def form (x u v : ι → ℝ) := ∑ i, x i * u i * v i

private theorem trial_sum (x y u v : ι → ℝ) (t : ℝ) :
    (∑ i, trial (x i) (y i) (u i) (v i) t) =
    form x u u - form y u u +
    t*(2*(form x u v - form y u v) - ((form y v v - form x v v)*t + form x v v)) := by
  unfold form
  simp only [Finset.mul_sum, Finset.sum_mul, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  unfold trial mix
  ring

noncomputable def rate (x y u : ι → ℝ) :=
  ∑ i, x i * u i ^ 2 * (Real.log (x i) - Real.log (y i))

private theorem total (x y u : ι → ℝ) (h : ∀ i, Valid (x i) (y i) (u i)) :
    IntervalIntegrable (fun t => ∑ i, kernel (x i) (y i) (u i) t) volume 0 1 ∧
    (∫ t in (0:ℝ)..1, ∑ i, kernel (x i) (y i) (u i) t) = rate x y u := by
  have hi := fun i (_ : i ∈ Finset.univ) => (integrate (h i)).1
  constructor
  · convert IntervalIntegrable.sum Finset.univ hi using 1
    funext t; simp
  · rw [intervalIntegral.integral_finsetSum hi]
    exact Finset.sum_congr rfl fun i _ => (integrate (h i)).2

/-- A simultaneous compression of source and target population forms
can only decrease the directed entropy rate. Vanishing source populations
are allowed. A positive transition into a zero population is excluded. -/
theorem compression
    (x y : ι → ℝ) (a b u : κ → ℝ) (T : (κ → ℝ) → (ι → ℝ))
    (hx : ∀ v w, form x (T v) (T w) = form a v w)
    (hy : ∀ v w, form y (T v) (T w) = form b v w)
    (hf : ∀ i, Valid (x i) (y i) (T u i))
    (hc : ∀ j, Valid (a j) (b j) (u j)) :
    rate a b u ≤ rate x y (T u) := by
  obtain ⟨ha,ea⟩ := total a b u hc
  obtain ⟨hb,eb⟩ := total x y (T u) hf
  rw [← ea, ← eb]
  apply intervalIntegral.integral_mono_on_of_le_Ioo zero_le_one ha hb
  intro t ht
  let v := fun j => (a j-b j)*u j / mix (a j) (b j) t
  calc
    _ = ∑ j, trial (a j) (b j) (u j) (v j) t :=
        Finset.sum_congr rfl fun j _ => (opt (hc j) ht 0).2.symm
    _ = ∑ i, trial (x i) (y i) (T u i) (T v i) t := by
      rw [trial_sum,trial_sum,hx,hy,hx,hy,hy,hx]
    _ ≤ _ := Finset.sum_le_sum fun i _ => (opt (hf i) ht (T v i)).1

end QEDCore.EntropyCompression
