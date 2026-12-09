/-
One fold for a whole interval of temperatures: the statement, and the reduction to its two ends.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.ThermalMcCaskill
namespace Frontiers
open FullTurner
open Turner (Base SS site)

theorem T20_eq : T20 = (5863 : Int) / (6203 : Int) * T37 := by unfold T20 T37; norm_num
theorem T42_eq : T42 = (6303 : Int) / (6203 : Int) * T37 := by unfold T42 T37; norm_num
theorem T20_pos : 0 < T20 := by unfold T20; norm_num
theorem T42_pos : 0 < T42 := by unfold T42; norm_num

/-- **One fold for all temperatures from 20 °C to 42 °C**: `T` is the unique optimum with a gap of at least `gap` (dcal/mol), and it has probability at least `p`, at
every real temperature of the interval. -/
def ThermallyStable (w : List Base) (T : SS) (gap p : ℝ) : Prop := ∀ t ∈ Set.Icc T20 T42, UniqueAt t w T gap ∧ p ≤ PAt t T w

/-- The two endpoint theorems together. -/
theorem stable_of_ends {w : List Base} {T : SS} {g g' p : ℝ} (hg : g' ≤ g) (hp : 0 < p) (a1 : UniqueAt T20 w T g) (a2 : UniqueAt T42 w T g') (b1 : p ≤ PAt T20 T w)
    (b2 : p ≤ PAt T42 T w) : ThermallyStable w T g' p := fun t ht => by
  have h := unique_on_interval a1 a2 t ht
  rw [min_eq_right hg] at h
  exact ⟨h, prob_on_interval T20_pos hp a1.2.1 b1 b2 t ht⟩

end Frontiers
