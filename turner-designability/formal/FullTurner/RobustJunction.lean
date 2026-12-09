/-
Robustness of the safe word for the three-way junction with 43 sites.  (Separate module, to keep the memory of the kernel small.)
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsRobustJunction
import FullTurner.PrefixSafeJunction
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

private theorem marks : markCheck junction_word.length junction43 Certs.safeJunction_A Certs.safeJunction_B = true := by decide +kernel

private theorem mfe_minus : uniqueCheck (shiftBy 50 (-50) (tableMark Certs.safeJunction_A Certs.safeJunction_B) (full junction_word)) junction_word.length junction43 1
    Certs.safeJunction_rz = true := by decide +kernel

private theorem mfe_plus : uniqueCheck (shiftBy 50 50 (tableMark Certs.safeJunction_A Certs.safeJunction_B) (full junction_word)) junction_word.length junction43 1
    Certs.safeJunction_rz' = true := by decide +kernel

private theorem prob_minus : probCheck (shiftBy 20 (-20) (tableMark Certs.safeJunction_A Certs.safeJunction_B) (full junction_word)) junction_word.length junction43 9449 10000
    Certs.safeJunction_rm = true := by decide +kernel

private theorem prob_plus : probCheck (shiftBy 20 20 (tableMark Certs.safeJunction_A Certs.safeJunction_B) (full junction_word)) junction_word.length junction43 9449 10000
    Certs.safeJunction_rm' = true := by decide +kernel

private theorem rival : rivalReaches (50 + 1) 51 junction_word junction43 (ss! ".(((((.((.((....(((....)))......)))).))))).") Certs.safeJunction_A Certs.safeJunction_B = true := by
  decide +kernel

private theorem mfe : robustCheck 50 junction_word junction43 1 Certs.safeJunction_A Certs.safeJunction_B Certs.safeJunction_rz (some Certs.safeJunction_rz') = true := by
  simp only [robustCheck, marks, mfe_minus, mfe_plus, Bool.and_true]

/-- The junction is the unique optimum for all loop energies within `±50` dcal/mol. -/
theorem junction_robust : RobustUnique 50 junction_word.length (full junction_word) junction43 1 := robust_of_check mfe

/-- The radius is exact for independent errors of the loops. -/
theorem junction_radius : RadiusIs junction_word junction43 50 := radius_of_check mfe rival

/-- The junction has probability at least 94.49 % for all loop energies within `±20` dcal/mol. -/
theorem junction_robust_prob : RobustProb 20 junction_word junction43 ((9449 : Nat) / (10000 : Nat)) :=
  robustProb_of_check (A := Certs.safeJunction_A) (B := Certs.safeJunction_B) (c := Certs.safeJunction_rm) (c' := some Certs.safeJunction_rm') (by
    simp only [robustProbCheck, marks, prob_minus, prob_plus, Bool.and_true])

end FullTurner
