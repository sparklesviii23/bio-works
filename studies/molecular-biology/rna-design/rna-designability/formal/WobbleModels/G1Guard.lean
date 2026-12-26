import Std
namespace SixPair.BackboneGuard

/-- Heights are measured on the oriented path. Extending the height function
past the final vertex is harmless; only indices on the finite path are used. -/
structure PathHeight where
  length : Nat
  height : Nat → Nat
  mono : ∀ {i j}, i ≤ j → height i ≤ height j

def Flat (p : PathHeight) (i : Nat) : Prop :=
  i < p.length ∧ p.height i = p.height (i+1)

def Clear (p : PathHeight) (v : Nat) : Prop :=
  (∀ i, i+1 = v → ¬ Flat p i) ∧ ¬ Flat p v

def Guarded (p : PathHeight) (v : Nat) : Prop :=
  (∀ i, i+1 = v → Flat p i) ∧ (v < p.length → Flat p v)

/-- An undotted plateau includes its two ends. An actual path dot at a face
with no horizontal incidences cannot partner any path G. -/
theorem dot_height_ne (p : PathHeight) {i v : Nat} (hi : Flat p i)
    (hv : v ≤ p.length) (clear : Clear p v) : p.height i ≠ p.height v := by
  intro eq
  by_cases dir : i < v
  · have step : v-1+1 = v := by omega
    apply clear.1 _ step
    refine ⟨by omega, ?_⟩
    rw [step]
    have lo := p.mono (i := i) (j := v-1) (by omega)
    have hi' := p.mono (i := v-1) (j := v) (by omega)
    omega
  · apply clear.2
    refine ⟨by have := hi.1; omega, ?_⟩
    have le := p.mono (i := v+1) (j := i+1) (by omega)
    have lo := p.mono (i := v) (j := v+1) (by omega)
    have := hi.2
    omega

/-- Distinct heights guarantee a strictly intervening horizontal edge on
the actual path, in either direction. -/
theorem attachment_guard (p : PathHeight) {i v : Nat} (hi : Flat p i)
    (g : Guarded p v) (diff : p.height i ≠ p.height v) :
    ∃ j, Flat p j ∧
      ((2*i+1 < 2*j+1 ∧ 2*j+1 < 2*v) ∨ (2*v < 2*j+1 ∧ 2*j+1 < 2*i+1)) := by
  by_cases dir : i < v
  · have step : v-1+1 = v := by omega
    have ne : i+1 ≠ v := fun eq => diff (eq ▸ hi.2)
    exact ⟨v-1,g.1 _ step,Or.inl ⟨by omega,by omega⟩⟩
  · have ne : i ≠ v := fun e => diff (congrArg _ e)
    exact ⟨v,g.2 (by have := hi.1; omega),Or.inr ⟨by omega,by omega⟩⟩

#print axioms dot_height_ne
#print axioms attachment_guard
end SixPair.BackboneGuard
