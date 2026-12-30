import Std

/- Tier 2. Observable consequences conditional on the specified reading of
the input axis. All errors are in common integer subdivisions. -/
namespace Readout

def fits (prediction value ε : Int) : Prop :=
  value - ε ≤ prediction ∧ prediction ≤ value + ε

theorem single_input_bound (f : Int → Int) (x early later ε : Int)
    (a : fits (f x) early ε) (b : fits (f x) later ε) :
    early - later ≤ 2*ε ∧ later - early ≤ 2*ε := by
  unfold fits at *
  omega

theorem single_input_iff (early later ε : Int) :
    (∃ pred, fits pred early ε ∧ fits pred later ε) ↔
    0 ≤ ε ∧ early-later ≤ 2*ε ∧ later-early ≤ 2*ε := by
  unfold fits
  constructor
  · intro h
    obtain ⟨pred,left,right⟩ := h
    omega
  · intro h
    exact ⟨max (early-ε) (later-ε),by omega⟩

theorem near_match_bound (f : Int → Int) (x y early later ε radius : Int)
    (a : fits (f x) early ε) (b : fits (f y) later ε)
    (smooth : f x - f y ≤ radius) :
    early - later ≤ 2*ε + radius := by
  unfold fits at *
  omega

/- A mediator can itself have dynamics. A current response can therefore
be single-valued in bound occupancy but multivalued in free ligand. -/
theorem hidden_occupancy_witness :
    ∃ (response : Int → Int) (early later free₁ free₂ : Int),
    free₁ = free₂ ∧ response early ≠ response later := by
  exact ⟨fun x => 100 - x, 12, 8, 1, 1, rfl, by decide⟩

def ready (z peak rise total nadir H bound : Int) :=
  z+peak < H ∧ rise < H ∧ max (z+total) (total-nadir) < bound

theorem functional_cutoff (z peak rise total nadir H bound : Int) :
    ready z peak rise total nadir H bound ↔
      rise < H ∧ total-nadir < bound ∧ z < min (H-peak) (bound-total) := by
  unfold ready
  omega

theorem ordered_interval (z forward reverse sham : Int) :
    (z < forward ∧ ¬ z < reverse ∧ ¬ z < sham) ↔
    max reverse sham ≤ z ∧ z < forward := by omega

theorem interval_exists (forward reverse sham : Int) :
    (∃ z, 0 ≤ z ∧ z < forward ∧ ¬ z < reverse ∧ ¬ z < sham) ↔
    max 0 (max reverse sham) < forward := by
  constructor
  · intro h
    obtain ⟨z,hz⟩ := h
    omega
  · intro h
    exact ⟨max 0 (max reverse sham),by omega⟩

/- If restoring function requires persistence of the same contact, the
number of unobserved restorations may be any count up to the number
retained. A retained/disappeared census cannot distinguish these worlds. -/
def compatible (survived recovered : Nat) := ∃ silent : Nat, survived = recovered + silent

theorem sharp_structural_bound (survived recovered : Nat) :
    compatible survived recovered ↔ recovered ≤ survived := by
  unfold compatible
  constructor
  · intro h
    obtain ⟨s,hs⟩ := h
    omega
  · intro h
    exact ⟨survived-recovered,by omega⟩

theorem public_ambiguity :
    compatible 224 0 ∧ compatible 224 224 ∧ ¬ compatible 224 225 := by
  simp [sharp_structural_bound]

end Readout
