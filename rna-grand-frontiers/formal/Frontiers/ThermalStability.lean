/-
FRONTIER 3.  Certified folds for a continuum of temperatures (Full Turner 2004, dangles -d2, energies `ΔH - (t / 310.15 K) (ΔH - ΔG37)`).

* `unique_on_interval`, `prob_on_interval` (`Thermal.lean`): two finite certificates at 20 °C and 42 °C decide the fold and bound its probability at
  **every real temperature** between them.
* `hairpin18_stable`, `bulge23_stable`, `internal26_stable`, `junction43_stable`: four motifs with one fold from 20 °C to 42 °C.  The probability is at least 99.5 percent for
  the first three and at least 98.6 percent for the junction, at every temperature of the interval.
* `thermal_flip`: the word `GUUUGUGGCUACUCUGGGGUUUAGAUCG` has three different unique optima at 20 °C, 37 °C and 42 °C.
* `phase_diagram`: its complete phase diagram.  The transitions are at exactly 310.15 · 214/219 K (29.92 °C) and 310.15 · 135/134 K (39.31 °C).
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.ThermalJunction
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000
set_option Elab.async false

/-! ## Three motifs; the junction is in `ThermalJunction.lean` -/

def hairpin18 : List Base := rna! "CGGCGGCCUCGGCCGCCA"
def hairpin18_fold : SS := ss! ".((((((....))))))."

/-- Unique optimum at 20 °C with a gap of at least 4.32 kcal/mol. -/
theorem hairpin18_unique20 : UniqueAt T20 hairpin18 hairpin18_fold 432 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 5863) (g := 2679696) (w := hairpin18) (T := hairpin18_fold) (by decide) T20_eq
    (unique_of_check (c := Certs.hairpin18_z20) (by decide +kernel))
  have e : ((2679696 : Int) : ℝ) / (6203 : Int) = 432 := by norm_num
  rwa [e] at h

private theorem hairpin18_pairs20a : pairsCheck2 (wUp step20) (full hairpin18) (enthalpy hairpin18) hairpin18.length Certs.hairpin18_m20 0 18 = true := by decide +kernel

private theorem hairpin18_rows20 : rowsCheck2 (wUp step20) (full hairpin18) (enthalpy hairpin18) hairpin18.length Certs.hairpin18_m20 = true := by decide +kernel

/-- Probability at least 99.93 percent at 20 °C. -/
theorem hairpin18_prob20 : (9993 : ℝ) / 10000 ≤ PAt T20 hairpin18_fold hairpin18 := by
  have h := probAt_of_check T20_pos step20_ok (w := hairpin18) (T := hairpin18_fold) (c := Certs.hairpin18_m20) (p := 9993) (q := 10000) (by decide +kernel)
    (hairpin18_pairs20a) hairpin18_rows20 (by decide +kernel)
  exact_mod_cast h

/-- Unique optimum at 42 °C with a gap of at least 3.64 kcal/mol. -/
theorem hairpin18_unique42 : UniqueAt T42 hairpin18 hairpin18_fold 364 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 6303) (g := 2257892) (w := hairpin18) (T := hairpin18_fold) (by decide) T42_eq
    (unique_of_check (c := Certs.hairpin18_z42) (by decide +kernel))
  have e : ((2257892 : Int) : ℝ) / (6203 : Int) = 364 := by norm_num
  rwa [e] at h

private theorem hairpin18_pairs42a : pairsCheck2 (wUp step42) (full hairpin18) (enthalpy hairpin18) hairpin18.length Certs.hairpin18_m42 0 18 = true := by decide +kernel

private theorem hairpin18_rows42 : rowsCheck2 (wUp step42) (full hairpin18) (enthalpy hairpin18) hairpin18.length Certs.hairpin18_m42 = true := by decide +kernel

/-- Probability at least 99.64 percent at 42 °C. -/
theorem hairpin18_prob42 : (9964 : ℝ) / 10000 ≤ PAt T42 hairpin18_fold hairpin18 := by
  have h := probAt_of_check T42_pos step42_ok (w := hairpin18) (T := hairpin18_fold) (c := Certs.hairpin18_m42) (p := 9964) (q := 10000) (by decide +kernel)
    (hairpin18_pairs42a) hairpin18_rows42 (by decide +kernel)
  exact_mod_cast h

/-- **A hairpin with a special tetraloop, 18 nt**: unique optimum with a gap of at least 3.64 kcal/mol and probability at least 99.64 percent at every temperature from 20 °C to 42 °C. -/
theorem hairpin18_stable : ThermallyStable hairpin18 hairpin18_fold 364 (9964 / 10000) :=
  stable_of_ends (by norm_num) (by norm_num) hairpin18_unique20 hairpin18_unique42 (le_trans (by norm_num) hairpin18_prob20) hairpin18_prob42

def bulge23 : List Base := rna! "CGCGGACCGCCUCGGCGGCCGCA"
def bulge23_fold : SS := ss! ".((((.((((....))))))))."

/-- Unique optimum at 20 °C with a gap of at least 4.32 kcal/mol. -/
theorem bulge23_unique20 : UniqueAt T20 bulge23 bulge23_fold 432 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 5863) (g := 2679696) (w := bulge23) (T := bulge23_fold) (by decide) T20_eq
    (unique_of_check (c := Certs.bulge23_z20) (by decide +kernel))
  have e : ((2679696 : Int) : ℝ) / (6203 : Int) = 432 := by norm_num
  rwa [e] at h

private theorem bulge23_pairs20a : pairsCheck2 (wUp step20) (full bulge23) (enthalpy bulge23) bulge23.length Certs.bulge23_m20 0 23 = true := by decide +kernel

private theorem bulge23_rows20 : rowsCheck2 (wUp step20) (full bulge23) (enthalpy bulge23) bulge23.length Certs.bulge23_m20 = true := by decide +kernel

/-- Probability at least 99.92 percent at 20 °C. -/
theorem bulge23_prob20 : (9992 : ℝ) / 10000 ≤ PAt T20 bulge23_fold bulge23 := by
  have h := probAt_of_check T20_pos step20_ok (w := bulge23) (T := bulge23_fold) (c := Certs.bulge23_m20) (p := 9992) (q := 10000) (by decide +kernel)
    (bulge23_pairs20a) bulge23_rows20 (by decide +kernel)
  exact_mod_cast h

/-- Unique optimum at 42 °C with a gap of at least 3.64 kcal/mol. -/
theorem bulge23_unique42 : UniqueAt T42 bulge23 bulge23_fold 364 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 6303) (g := 2257892) (w := bulge23) (T := bulge23_fold) (by decide) T42_eq
    (unique_of_check (c := Certs.bulge23_z42) (by decide +kernel))
  have e : ((2257892 : Int) : ℝ) / (6203 : Int) = 364 := by norm_num
  rwa [e] at h

private theorem bulge23_pairs42a : pairsCheck2 (wUp step42) (full bulge23) (enthalpy bulge23) bulge23.length Certs.bulge23_m42 0 23 = true := by decide +kernel

private theorem bulge23_rows42 : rowsCheck2 (wUp step42) (full bulge23) (enthalpy bulge23) bulge23.length Certs.bulge23_m42 = true := by decide +kernel

/-- Probability at least 99.54 percent at 42 °C. -/
theorem bulge23_prob42 : (9954 : ℝ) / 10000 ≤ PAt T42 bulge23_fold bulge23 := by
  have h := probAt_of_check T42_pos step42_ok (w := bulge23) (T := bulge23_fold) (c := Certs.bulge23_m42) (p := 9954) (q := 10000) (by decide +kernel)
    (bulge23_pairs42a) bulge23_rows42 (by decide +kernel)
  exact_mod_cast h

/-- **A stem with a bulge, 23 nt**: unique optimum with a gap of at least 3.64 kcal/mol and probability at least 99.54 percent at every temperature from 20 °C to 42 °C. -/
theorem bulge23_stable : ThermallyStable bulge23 bulge23_fold 364 (9954 / 10000) :=
  stable_of_ends (by norm_num) (by norm_num) bulge23_unique20 bulge23_unique42 (le_trans (by norm_num) bulge23_prob20) bulge23_prob42

def internal26 : List Base := rna! "CGGCGGACCGCCUCGGCGGGACGCCA"
def internal26_fold : SS := ss! ".((((..((((....))))..))))."

/-- Unique optimum at 20 °C with a gap of at least 4.32 kcal/mol. -/
theorem internal26_unique20 : UniqueAt T20 internal26 internal26_fold 432 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 5863) (g := 2679696) (w := internal26) (T := internal26_fold) (by decide) T20_eq
    (unique_of_check (c := Certs.internal26_z20) (by decide +kernel))
  have e : ((2679696 : Int) : ℝ) / (6203 : Int) = 432 := by norm_num
  rwa [e] at h

private theorem internal26_pairs20a : pairsCheck2 (wUp step20) (full internal26) (enthalpy internal26) internal26.length Certs.internal26_m20 0 26 = true := by decide +kernel

private theorem internal26_rows20 : rowsCheck2 (wUp step20) (full internal26) (enthalpy internal26) internal26.length Certs.internal26_m20 = true := by decide +kernel

/-- Probability at least 99.93 percent at 20 °C. -/
theorem internal26_prob20 : (9993 : ℝ) / 10000 ≤ PAt T20 internal26_fold internal26 := by
  have h := probAt_of_check T20_pos step20_ok (w := internal26) (T := internal26_fold) (c := Certs.internal26_m20) (p := 9993) (q := 10000) (by decide +kernel)
    (internal26_pairs20a) internal26_rows20 (by decide +kernel)
  exact_mod_cast h

/-- Unique optimum at 42 °C with a gap of at least 3.64 kcal/mol. -/
theorem internal26_unique42 : UniqueAt T42 internal26 internal26_fold 364 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 6303) (g := 2257892) (w := internal26) (T := internal26_fold) (by decide) T42_eq
    (unique_of_check (c := Certs.internal26_z42) (by decide +kernel))
  have e : ((2257892 : Int) : ℝ) / (6203 : Int) = 364 := by norm_num
  rwa [e] at h

private theorem internal26_pairs42a : pairsCheck2 (wUp step42) (full internal26) (enthalpy internal26) internal26.length Certs.internal26_m42 0 26 = true := by decide +kernel

private theorem internal26_rows42 : rowsCheck2 (wUp step42) (full internal26) (enthalpy internal26) internal26.length Certs.internal26_m42 = true := by decide +kernel

/-- Probability at least 99.61 percent at 42 °C. -/
theorem internal26_prob42 : (9961 : ℝ) / 10000 ≤ PAt T42 internal26_fold internal26 := by
  have h := probAt_of_check T42_pos step42_ok (w := internal26) (T := internal26_fold) (c := Certs.internal26_m42) (p := 9961) (q := 10000) (by decide +kernel)
    (internal26_pairs42a) internal26_rows42 (by decide +kernel)
  exact_mod_cast h

/-- **A stem with a 2 x 2 internal loop, 26 nt**: unique optimum with a gap of at least 3.64 kcal/mol and probability at least 99.61 percent at every temperature from 20 °C to 42 °C. -/
theorem internal26_stable : ThermallyStable internal26 internal26_fold 364 (9961 / 10000) :=
  stable_of_ends (by norm_num) (by norm_num) internal26_unique20 internal26_unique42 (le_trans (by norm_num) internal26_prob20) internal26_prob42

/-! ## A word with three folds -/

def flip : List Base := rna! "GUUUGUGGCUACUCUGGGGUUUAGAUCG"
def cold : SS := ss! "(.((..((((.......))))..)).)."
def warm : SS := ss! "(((((.(.((......)).).))))).."
def hot : SS := ss! "............((((.....))))..."

theorem flip_unique20 : UniqueAt T20 flip cold 70 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 5863) (g := 434210) (w := flip) (T := cold) (by decide) T20_eq (unique_of_check (c := Certs.flip_20) (by decide +kernel))
  have e : ((434210 : Int) : ℝ) / (6203 : Int) = 70 := by norm_num
  rwa [e] at h

theorem flip_unique37 : UniqueMFE flip warm 40 := unique_of_check (c := Certs.flip_37) (by decide +kernel)

theorem flip_uniqueT37 : UniqueAt T37 flip warm 40 := by
  refine ⟨by norm_num, flip_unique37.2.1, fun S hS hne => ?_⟩
  rw [energyAt_T37, energyAt_T37]
  exact_mod_cast flip_unique37.2.2 S hS hne

theorem flip_unique42 : UniqueAt T42 flip hot 41 := by
  have h := uniqueAt_of_mix (N := 6203) (b := 6303) (g := 254323) (w := flip) (T := hot) (by decide) T42_eq (unique_of_check (c := Certs.flip_42) (by decide +kernel))
  have e : ((254323 : Int) : ℝ) / (6203 : Int) = 41 := by norm_num
  rwa [e] at h

/-- **Thermal flip.**  The word is a design of `warm` at 37 °C in the Full Turner 2004 model.  At 20 °C and at 42 °C its unique optimum is a different structure, and
the three structures are pairwise different. -/
theorem thermal_flip : UniqueMFE flip warm 40 ∧ UniqueAt T20 flip cold 70 ∧ UniqueAt T42 flip hot 41 ∧ cold ≠ warm ∧ warm ≠ hot ∧ cold ≠ hot :=
  ⟨flip_unique37, flip_unique20, flip_unique42, by decide, by decide, by decide⟩

/-- The first transition temperature, 29.92 °C. -/
noncomputable def firstT : ℝ := (214 : Int) / (219 : Int) * T37
/-- The second transition temperature, 39.31 °C. -/
noncomputable def secondT : ℝ := (135 : Int) / (134 : Int) * T37

theorem cold_first : OptimalAt firstT flip cold :=
  optimalAt_of_mix (N := 219) (b := 214) (c := Certs.flip_first) (by decide) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem warm_first : OptimalAt firstT flip warm :=
  optimalAt_of_mix (N := 219) (b := 214) (c := Certs.flip_first) (by decide) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem warm_second : OptimalAt secondT flip warm :=
  optimalAt_of_mix (N := 134) (b := 135) (c := Certs.flip_second) (by decide) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem hot_second : OptimalAt secondT flip hot :=
  optimalAt_of_mix (N := 134) (b := 135) (c := Certs.flip_second) (by decide) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem transitions : T20 < firstT ∧ firstT < T37 ∧ T37 < secondT ∧ secondT < T42 := by
  unfold T20 firstT secondT T37 T42; norm_num

/-- **The complete phase diagram from 20 °C to 42 °C.**  Below the first transition temperature `cold` is the unique optimum, between the two transition temperatures
`warm`, above the second one `hot`.  At each transition the two neighbouring structures are both optimal. -/
theorem phase_diagram :
    (∀ t ∈ Set.Ico T20 firstT, ∃ g, UniqueAt t flip cold g) ∧ (OptimalAt firstT flip cold ∧ OptimalAt firstT flip warm) ∧
    (∀ t ∈ Set.Ioo firstT secondT, ∃ g, UniqueAt t flip warm g) ∧ (OptimalAt secondT flip warm ∧ OptimalAt secondT flip hot) ∧
    (∀ t ∈ Set.Ioc secondT T42, ∃ g, UniqueAt t flip hot g) :=
  ⟨unique_Ico flip_unique20 cold_first, ⟨cold_first, warm_first⟩, unique_Ioo warm_first flip_uniqueT37 warm_second, ⟨warm_second, hot_second⟩,
    unique_Ioc flip_unique42 hot_second⟩

end Frontiers
