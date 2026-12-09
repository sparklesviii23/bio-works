/-
Robustness of the safe words for the small motifs: the exact radius for the unique optimum, and probabilities for all tables within a smaller radius.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsRobust
import FullTurner.PrefixSafeDesigns
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

private theorem hairpin18_mfe : robustCheck 126 hairpin18_word hairpin18T 1 Certs.safeHairpin18_A Certs.safeHairpin18_B Certs.safeHairpin18_rz none = true := by decide +kernel
private theorem bulge23_mfe : robustCheck 112 bulge23_word bulge23 1 Certs.safeBulge23_A Certs.safeBulge23_B Certs.safeBulge23_rz none = true := by decide +kernel
private theorem loop24_mfe : robustCheck 108 loop24_word loop24 1 Certs.safeLoop24_A Certs.safeLoop24_B Certs.safeLoop24_rz none = true := by decide +kernel
private theorem loop26_mfe : robustCheck 104 loop26_word loop26 1 Certs.safeLoop26_A Certs.safeLoop26_B Certs.safeLoop26_rz none = true := by decide +kernel

/-- Radius 126 dcal/mol = 1.26 kcal/mol for every loop, exact. -/
theorem hairpin18_radius : RadiusIs hairpin18_word hairpin18T 126 :=
  radius_of_check (S := ss! "..(((((....)))))..") (u := -127) hairpin18_mfe (by decide +kernel)
/-- Radius 112 dcal/mol = 1.12 kcal/mol for every loop, exact. -/
theorem bulge23_radius : RadiusIs bulge23_word bulge23 112 := radius_of_check (S := ss! ".((...)..((...)).....).") (u := -113) bulge23_mfe (by decide +kernel)
/-- Radius 108 dcal/mol = 1.08 kcal/mol for every loop, exact. -/
theorem loop24_radius : RadiusIs loop24_word loop24 108 := radius_of_check (S := ss! ".((.((..........))))....") (u := -109) loop24_mfe (by decide +kernel)
/-- Radius 104 dcal/mol = 1.04 kcal/mol for every loop, exact. -/
theorem loop26_radius : RadiusIs loop26_word loop26 104 := radius_of_check (S := ss! "......(((..(((......))))))") (u := -105) loop26_mfe (by decide +kernel)

theorem hairpin18_robust : RobustUnique 126 hairpin18_word.length (full hairpin18_word) hairpin18T 1 := robust_of_check hairpin18_mfe
theorem bulge23_robust : RobustUnique 112 bulge23_word.length (full bulge23_word) bulge23 1 := robust_of_check bulge23_mfe
theorem loop24_robust : RobustUnique 108 loop24_word.length (full loop24_word) loop24 1 := robust_of_check loop24_mfe
theorem loop26_robust : RobustUnique 104 loop26_word.length (full loop26_word) loop26 1 := robust_of_check loop26_mfe

/-- `P ≥ 90.59 %` for all loop energies within 0.70 kcal/mol. -/
theorem hairpin18_robust_prob : RobustProb 70 hairpin18_word hairpin18T ((9059 : Nat) / (10000 : Nat)) :=
  robustProb_of_check (A := Certs.safeHairpin18_A) (B := Certs.safeHairpin18_B) (c := Certs.safeHairpin18_rm) (c' := none) (by decide +kernel)
/-- `P ≥ 90.06 %` for all loop energies within 0.60 kcal/mol. -/
theorem bulge23_robust_prob : RobustProb 60 bulge23_word bulge23 ((9006 : Nat) / (10000 : Nat)) :=
  robustProb_of_check (A := Certs.safeBulge23_A) (B := Certs.safeBulge23_B) (c := Certs.safeBulge23_rm) (c' := none) (by decide +kernel)
/-- `P ≥ 90.40 %` for all loop energies within 0.50 kcal/mol. -/
theorem loop24_robust_prob : RobustProb 50 loop24_word loop24 ((9040 : Nat) / (10000 : Nat)) :=
  robustProb_of_check (A := Certs.safeLoop24_A) (B := Certs.safeLoop24_B) (c := Certs.safeLoop24_rm) (c' := none) (by decide +kernel)
/-- `P ≥ 92.51 %` for all loop energies within 0.50 kcal/mol. -/
theorem loop26_robust_prob : RobustProb 50 loop26_word loop26 ((9251 : Nat) / (10000 : Nat)) :=
  robustProb_of_check (A := Certs.safeLoop26_A) (B := Certs.safeLoop26_B) (c := Certs.safeLoop26_rm) (c' := none) (by decide +kernel)

end FullTurner
