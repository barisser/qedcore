import Mathlib.Data.Nat.Basic

/-! Clock occupancy in the shared-port triangle. A port is occupied
either before its west tile or after its south tile. -/
namespace QEDCore.TrianglePorts

structure Front (m : ℕ) where
  done : ℕ → ℕ → Prop
  closed : ∀ {i j r c}, 1 ≤ j → j ≤ i → i ≤ r → j ≤ c → c ≤ r → r ≤ m →
    done r c → done i j

variable {m : ℕ} (f : Front m)

def port (k : ℕ) := ¬f.done k 1 ∨ f.done m (m+1-k)

def addable (i j : ℕ) := ¬f.done i j ∧
    (1 < j → f.done i (j-1)) ∧ (j < i → f.done (i-1) j)

def removable (i j : ℕ) := f.done i j ∧
    (j < i → ¬f.done i (j+1)) ∧ (i < m → ¬f.done (i+1) j)

/-- Physical input rails, including the start token. Dummy west rails
are omitted. Prefix and payload checks are separate. -/
def inputs (L i j : ℕ) :=
    (1 < j → f.done i (j-1) ∧ ¬f.done i j) ∧
    (j < i → f.done (i-1) j ∧ ¬f.done i j) ∧
    (j = 1 → i ≤ L → port f i) ∧ (i = 1 → ¬f.done 1 1)

/-- Physical output rails, including the end token. -/
def outputs (L i j : ℕ) :=
    (j < i → f.done i j ∧ ¬f.done i (j+1)) ∧
    (i < m → f.done i j ∧ ¬f.done (i+1) j) ∧
    (i = m → L < j → port f (m+1-j)) ∧ (j = m → f.done m m)

/-- Only legal corners can have all the consuming rails occupied.
The opposite shared port is empty when a flip needs to create it. -/
theorem corners (L i j : ℕ) (hm : m = 2*L) (hj : 1 ≤ j)
    (hji : j ≤ i) (hi : i ≤ m) :
    (inputs f L i j ↔ addable f i j) ∧
    (outputs f L i j ↔ removable f i j) ∧
    (addable f i j → i = m → L < j → ¬port f (m+1-j)) ∧
    (removable f i j → j = 1 → i ≤ L → ¬port f i) := by
  refine ⟨⟨?_,?_⟩,⟨?_,?_⟩,?_,?_⟩
  · rintro ⟨a,b,_,s⟩
    refine ⟨?_,fun h => (a h).1,fun h => (b h).1⟩
    by_cases h : 1 < j
    · exact (a h).2
    by_cases k : j < i
    · exact (b k).2
    have u : i=1 := by omega
    have v : j=1 := by omega
    rw [u,v]
    exact s u
  · rintro ⟨a,b,c⟩
    refine ⟨fun h => ⟨b h,a⟩,fun h => ⟨c h,a⟩,?_,?_⟩
    · rintro rfl _
      exact Or.inl a
    · intro h
      have v : j=1 := by omega
      rwa [h,v] at a
  · rintro ⟨a,b,_,e⟩
    refine ⟨?_,fun h => (a h).2,fun h => (b h).2⟩
    by_cases h : j < i
    · exact (a h).1
    by_cases k : i < m
    · exact (b k).1
    have u : i=m := by omega
    have v : j=m := by omega
    rw [u,v]
    exact e v
  · rintro ⟨a,b,c⟩
    refine ⟨fun h => ⟨a,b h⟩,fun h => ⟨a,c h⟩,?_,?_⟩
    · intro u _
      right
      rw [show m+1-(m+1-j)=j by omega]
      rw [u] at a
      exact a
    · intro v
      have u : i=m := by omega
      rwa [u,v] at a
  · rintro ⟨a,b,_⟩ u h
    have v : m+1-(m+1-j)=j := by omega
    rintro (p|p)
    · exact p (f.closed (by omega) (by omega) (by omega) (by omega)
        (by omega) hi (b (by omega)))
    · rw [v] at p
      rw [u] at a
      exact a p
  · rintro ⟨a,_,c⟩ v h (p|p)
    · rw [v] at a
      exact p a
    · exact c (by omega) (f.closed (by omega) (by omega) (by omega) (by omega)
        (by omega) le_rfl p)

end QEDCore.TrianglePorts
