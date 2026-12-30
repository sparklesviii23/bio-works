import Std

/- Tier 2. Each coordinate has its own measurement unit. A panel is a
function on the set of measurements, which may include different times.
Coordinates and uncertainty budgets are in integer subdivisions. -/
namespace Discrimination

variable {ι : Type}

def compatible (x r z : ι → Int) : Prop :=
  ∀ i, x i - r i ≤ z i ∧ z i ≤ x i + r i

def apart (x y r : ι → Int) : Prop :=
  ∃ i, x i - y i > 2 * r i ∨ y i - x i > 2 * r i

def separates (x y r : ι → Int) (f : (ι → Int) → Bool) : Prop :=
  (∀ z, compatible x r z → f z = true) ∧ (∀ z, compatible y r z → f z = false)

/- Coordinate errors can vary independently and touch their endpoints.
Independent choice is necessary for the reverse implication. -/
theorem common_panel_iff (x y r : ι → Int) (nonneg : ∀ i, 0 ≤ r i) :
    (∃ z, compatible x r z ∧ compatible y r z) ↔ ¬apart x y r := by
  constructor
  · rintro ⟨z, hx, hy⟩ ⟨i, h⟩
    have := hx i
    have := hy i
    omega
  · intro hn
    have point : ∀ i, x i - y i ≤ 2 * r i ∧ y i - x i ≤ 2 * r i := by
      intro i
      have m : ¬(x i - y i > 2 * r i ∨ y i - x i > 2 * r i) :=
        fun h => hn ⟨i,h⟩
      omega
    refine ⟨fun i => max (x i - r i) (y i - r i), ?_, ?_⟩
    · intro i
      have := point i
      have := nonneg i
      dsimp only
      omega
    · intro i
      have := point i
      have := nonneg i
      dsimp only
      omega

/- For two fixed mechanisms, arbitrary nonlinear classification buys
nothing over a single well-separated coordinate in this error model. -/
theorem robust_test_iff (x y r : ι → Int) (nonneg : ∀ i, 0 ≤ r i) :
    (∃ f, separates x y r f) ↔ apart x y r := by
  constructor
  · rintro ⟨f, hx, hy⟩
    apply Classical.byContradiction
    intro hn
    obtain ⟨z,xz,yz⟩ := (common_panel_iff x y r nonneg).mpr hn
    have e := (hx z xz).symm.trans (hy z yz)
    contradiction
  · rintro ⟨i, h | h⟩
    · refine ⟨fun z => decide (y i + r i < z i), ?_, ?_⟩
      · intro z hz
        have := hz i
        exact decide_eq_true (by omega)
      · intro z hz
        have := hz i
        exact decide_eq_false (by omega)
    · refine ⟨fun z => decide (z i < y i - r i), ?_, ?_⟩
      · intro z hz
        have := hz i
        exact decide_eq_true (by omega)
      · intro z hz
        have := hz i
        exact decide_eq_false (by omega)

/- A new statistic computed only from an ambiguous panel cannot recover
the missing contrast. The statistic may have any codomain. -/
theorem postprocessing_limit {α : Type} (x y r : ι → Int)
    (nonneg : ∀ i, 0 ≤ r i) (overlap : ¬apart x y r)
    (transform : (ι → Int) → α) (rule : α → Bool) :
    ¬separates x y r (rule ∘ transform) :=
  fun success => overlap ((robust_test_iff x y r nonneg).mp ⟨_,success⟩)

/- The two labels are defined by exclusive reversals in an intervention
experiment. A strict sign margin protects the labels from rounding error. -/
def tauOnly (control afterTau afterStructure : Int) :=
  control < 0 ∧ 0 < afterTau ∧ afterStructure ≤ 0

def near (a b e : Int) := a-e ≤ b ∧ b ≤ a+e

theorem reset_stability (c t s c' t' s' e : Int)
    (neg : c < -e) (pos : e < t) (other : s ≤ -e)
    (e₁ : near c c' e) (e₂ : near t t' e) (e₃ : near s s' e) :
    tauOnly c' t' s' ∧ ¬tauOnly c' s' t' := by
  unfold tauOnly
  unfold near at *
  omega

end Discrimination
