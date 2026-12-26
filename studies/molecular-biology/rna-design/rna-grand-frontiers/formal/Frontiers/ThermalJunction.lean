/-
A three-way junction with one fold from 20 °C to 42 °C.  The checks for 43 sites are split into parts.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.ThermalStable
import Frontiers.CertsThermal
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000
set_option Elab.async false

def junction43 : List Base := rna! "CGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA"
def junction43_fold : SS := ss! ".(((((.(((((....))))).(((((....))))).)))))."

private theorem z20_0 : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 0 2 = true := by decide +kernel
private theorem z20_1 : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 2 3 = true := by decide +kernel
private theorem z20_2 : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 5 5 = true := by decide +kernel
private theorem z20_3 : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 10 9 = true := by decide +kernel
private theorem z20_4 : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 19 24 = true := by decide +kernel
private theorem z20_pairs : validPairs (mix 340 5863 junction43) 43 Certs.junction43_z20 0 43 = true := by
  have h := pairs_append z20_0 rfl (pairs_append z20_1 rfl (pairs_append z20_2 rfl (pairs_append z20_3 rfl z20_4)))
  exact h
private theorem z20_head : validHead (mix 340 5863 junction43) 43 Certs.junction43_z20 = true := by decide +kernel
private theorem z20_avoid : avoidForest (mix 340 5863 junction43) Certs.junction43_z20 88 (mix 340 5863 junction43).extCtx (fun _ i => Certs.junction43_z20.W i) 0 0 junction43_fold ((mix 340 5863 junction43).energy junction43_fold + 2679696) = true := by
  decide +kernel
private theorem z20_unique : (mix 340 5863 junction43).Unique 43 junction43_fold 2679696 :=
  unique_of_parts (by decide +kernel) z20_head z20_pairs z20_avoid

/-- Unique optimum at 20 °C with a gap of at least 4.32 kcal/mol. -/
theorem junction43_unique20 : UniqueAt T20 junction43 junction43_fold 432 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 5863) (g := 2679696) (w := junction43) (T := junction43_fold) (by decide) T20_eq
    z20_unique
  have e : ((2679696 : Int) : ℝ) / (6203 : Int) = 432 := by norm_num
  rwa [e] at h

private theorem junction43_pairs20a : pairsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 0 3 = true := by decide +kernel

private theorem junction43_pairs20b : pairsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 3 4 = true := by decide +kernel

private theorem junction43_pairs20c : pairsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 7 6 = true := by decide +kernel

private theorem junction43_pairs20d : pairsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 13 30 = true := by decide +kernel

private theorem junction43_pairs20 : pairsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 0 43 = true := by
  have h := pairs2_append junction43_pairs20a rfl (pairs2_append junction43_pairs20b rfl (pairs2_append junction43_pairs20c rfl junction43_pairs20d))
  exact h

private theorem junction43_rows20 : rowsCheck2 (wUp step20) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m20 = true := by decide +kernel

/-- Probability at least 99.79 percent at 20 °C. -/
theorem junction43_prob20 : (9979 : ℝ) / 10000 ≤ PAt T20 junction43_fold junction43 := by
  have h := probAt_of_check T20_pos step20_ok (w := junction43) (T := junction43_fold) (c := Certs.junction43_m20) (p := 9979) (q := 10000) (by decide +kernel)
    junction43_pairs20 junction43_rows20 (by decide +kernel)
  exact_mod_cast h

private theorem z42_0 : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 0 2 = true := by decide +kernel
private theorem z42_1 : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 2 3 = true := by decide +kernel
private theorem z42_2 : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 5 5 = true := by decide +kernel
private theorem z42_3 : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 10 9 = true := by decide +kernel
private theorem z42_4 : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 19 24 = true := by decide +kernel
private theorem z42_pairs : validPairs (mix (-100) 6303 junction43) 43 Certs.junction43_z42 0 43 = true := by
  have h := pairs_append z42_0 rfl (pairs_append z42_1 rfl (pairs_append z42_2 rfl (pairs_append z42_3 rfl z42_4)))
  exact h
private theorem z42_head : validHead (mix (-100) 6303 junction43) 43 Certs.junction43_z42 = true := by decide +kernel
private theorem z42_avoid : avoidForest (mix (-100) 6303 junction43) Certs.junction43_z42 88 (mix (-100) 6303 junction43).extCtx (fun _ i => Certs.junction43_z42.W i) 0 0 junction43_fold ((mix (-100) 6303 junction43).energy junction43_fold + 2226877) = true := by
  decide +kernel
private theorem z42_unique : (mix (-100) 6303 junction43).Unique 43 junction43_fold 2226877 :=
  unique_of_parts (by decide +kernel) z42_head z42_pairs z42_avoid

/-- Unique optimum at 42 °C with a gap of at least 3.59 kcal/mol. -/
theorem junction43_unique42 : UniqueAt T42 junction43 junction43_fold 359 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 6303) (g := 2226877) (w := junction43) (T := junction43_fold) (by decide) T42_eq
    z42_unique
  have e : ((2226877 : Int) : ℝ) / (6203 : Int) = 359 := by norm_num
  rwa [e] at h

private theorem junction43_pairs42a : pairsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 0 3 = true := by decide +kernel

private theorem junction43_pairs42b : pairsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 3 4 = true := by decide +kernel

private theorem junction43_pairs42c : pairsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 7 6 = true := by decide +kernel

private theorem junction43_pairs42d : pairsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 13 30 = true := by decide +kernel

private theorem junction43_pairs42 : pairsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 0 43 = true := by
  have h := pairs2_append junction43_pairs42a rfl (pairs2_append junction43_pairs42b rfl (pairs2_append junction43_pairs42c rfl junction43_pairs42d))
  exact h

private theorem junction43_rows42 : rowsCheck2 (wUp step42) (full junction43) (enthalpy junction43) junction43.length Certs.junction43_m42 = true := by decide +kernel

/-- Probability at least 98.6 percent at 42 °C. -/
theorem junction43_prob42 : (9860 : ℝ) / 10000 ≤ PAt T42 junction43_fold junction43 := by
  have h := probAt_of_check T42_pos step42_ok (w := junction43) (T := junction43_fold) (c := Certs.junction43_m42) (p := 9860) (q := 10000) (by decide +kernel)
    junction43_pairs42 junction43_rows42 (by decide +kernel)
  exact_mod_cast h

/-- **A three-way junction, 43 nt**: unique optimum with a gap of at least 3.59 kcal/mol and probability at least 98.6 percent at every temperature from 20 °C to 42 °C. -/
theorem junction43_stable : ThermallyStable junction43 junction43_fold 359 (9860 / 10000) :=
  stable_of_ends (by norm_num) (by norm_num) junction43_unique20 junction43_unique42 (le_trans (by norm_num) junction43_prob20) junction43_prob42

end Frontiers
