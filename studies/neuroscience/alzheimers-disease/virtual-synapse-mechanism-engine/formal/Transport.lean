import Std

/- Tier 1 constitutive laws in integer units of the two concentrations and
transport. Tier 2 restrictions on what a fit can identify. No division or
rounding is used. Values must be on a common scale. -/
namespace Transport

def intoHead (k head shaft : Int) := k * (shaft - head)
def nextAmounts (a b j : Int) := (a+j,b-j)

theorem conserved_for_any_sign (a b j : Int) :
    (nextAmounts a b j).1 + (nextAmounts a b j).2 = a+b := by
  simp only [nextAmounts]
  omega

theorem swap_is_negative (k head shaft : Int) :
    intoHead k shaft head = -intoHead k head shaft := by
  unfold intoHead
  rw [show head-shaft = -(shaft-head) by omega, Int.mul_neg]

theorem inflow (k head shaft : Int) (conducting : 0 < k) (higher : head < shaft) :
    0 < intoHead k head shaft := by
  exact Int.mul_pos conducting (show 0 < shaft-head by omega)

theorem outflow (k head shaft : Int) (conducting : 0 < k) (higher : shaft < head) :
    intoHead k head shaft < 0 := by
  have := inflow k shaft head conducting higher
  rw [swap_is_negative]
  omega

theorem zero_only_when_equal (k head shaft : Int) (conducting : 0 < k) :
    intoHead k head shaft = 0 ↔ head = shaft := by
  constructor
  · intro h
    by_cases c : head < shaft
    · have := inflow k head shaft conducting c
      omega
    by_cases d : shaft < head
    · have := outflow k head shaft conducting d
      omega
    omega
  · intro h
    simp [intoHead,h]

theorem balanced_uphill_counterexample (a b : Int) :
    let j := intoHead 2 3 1
    (nextAmounts a b (-j)).1 + (nextAmounts a b (-j)).2 = a+b ∧
    0 < -j ∧ j < 0 := by
  exact ⟨conserved_for_any_sign _ _ _,by decide,by decide⟩

/- Population mean conductance G = n * g * duty, with duty in the same
integer subdivisions. Distinct microscopic decompositions predict the
same current for every voltage and hence the same ionic flux. -/
def effective (n g duty : Int) := n*g*duty

theorem indistinguishable_channel_splits (n g duty multiplier : Int) :
    effective (n*multiplier) g duty = effective n g (multiplier*duty) := by
  unfold effective
  rw [Int.mul_assoc n multiplier g, Int.mul_comm multiplier g, ← Int.mul_assoc n g,
      Int.mul_assoc (n*g)]

theorem same_mean_different_stoichiometry (voltage : Int) :
    effective 1 250 2 * voltage = effective 2 250 1 * voltage ∧ (1 : Int) ≠ 2 := by
  exact ⟨by rfl, by decide⟩

theorem local_demand_ambiguous (shaft basal exchange make use offset : Int)
    (steady : exchange * (shaft-basal) + make = use) :
    exchange * (shaft-basal) + (make + offset) = use + offset := by omega

theorem missing_operator_not_required {Model : Type} (known succeeds : Model → Prop)
    (witness : Model) (h : known witness) (ok : succeeds witness) :
    ¬ (∀ m, succeeds m → ¬ known m) := by
  intro wouldRequire
  exact wouldRequire witness ok h

end Transport
