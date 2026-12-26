/-
Certified designs in the Full Turner 2004 model (dangles -d2) at 37 °C.

Each theorem states for a word `w` and a target `T`: the exact energy, that `T` is the unique minimum-free-energy structure with
the exact gap, a rational lower bound for the equilibrium probability `P(T | w)` in the complete ensemble of all secondary
structures, and the resulting upper bound for the ensemble defect.  No floating-point number is involved.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsDesigns
import FullTurner.Local
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

/-- `T` is the unique optimum of `w` with energy `E` and gap exactly `gap` (the structure `S` attains it), and `T` has equilibrium
probability at least `p / q`. -/
structure CertifiedDesign (w : List Base) (T S : SS) (E gap : Int) (p q : Nat) : Prop where
  energy_eq : energy w T = E
  unique : UniqueMFE w T gap
  attained : Compat w S ∧ S ≠ T ∧ energy w S = E + gap
  prob : (p : ℝ) / q ≤ P T w
  defect : ED T w ≤ w.length * (1 - (p : ℝ) / q)

/-- All parts of a certified design are checked by evaluation. -/
theorem certified {w : List Base} {T S : SS} {E gap : Int} {p q : Nat} (c : Cert) (d : NCert)
    (h0 : (decide (energy w T = E) && decide (Compat w S) && decide (S ≠ T) && decide (energy w S = E + gap)) = true)
    (h1 : uniqueCheck (full w) w.length T gap c = true) (h2 : probCheck (full w) w.length T p q d = true) :
    CertifiedDesign w T S E gap p q := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  have h3 := prob_ge_of_check h2
  exact ⟨h0.1.1.1, unique_of_check h1, ⟨h0.1.1.2, h0.1.2, h0.2⟩, h3.2.1, h3.2.2⟩

/-! ## The largest possible gaps -/

/-- **The gap ceilings are sharp.**  No word has a gap above 410 for a target with a stacked outermost pair (`gap_le_stacked`), and none above 240 if
the stem closes the whole word (`gap_le_blunt`).  The words `GUACCAAGGUGCA` and `GUACCAAGGUGC` attain the two values. -/
theorem gap_ceilings_attained :
    UniqueMFE (rna! "GUACCAAGGUGCA") (ss! "((((....)))).") 410 ∧ UniqueMFE (rna! "GUACCAAGGUGC") (ss! "((((....))))") 240 :=
  ⟨unique_of_check (c := Certs.sharp13_dp) (by decide +kernel), unique_of_check (c := Certs.sharp12_dp) (by decide +kernel)⟩

/-! ## Hairpins with special and GNRA tetraloops -/

/-- A `C(UUCG)G` hairpin of 18 nt: `P ≥ 99.61 %`. -/
theorem uucg18_design : CertifiedDesign (rna! "AGGCGGCUUCGGCCGCCA") (ss! ".((((((....)))))).") (ss! "..(((((....)))))..") (-1360) 380 9961 10000 :=
  certified Certs.uucg18_dp Certs.uucg18_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A GNRA hairpin (`C(GAAA)G`) of 18 nt: `P ≥ 99.70 %`. -/
theorem gnra18_design : CertifiedDesign (rna! "AGGCCCCGAAAGGGGCCA") (ss! ".((((((....)))))).") (ss! "..(((((....)))))..") (-1480) 380 9970 10000 :=
  certified Certs.gnra18_dp Certs.gnra18_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A hairpin without sites outside, 16 nt: `P ≥ 97.61 %`. -/
theorem blunt16_design : CertifiedDesign (rna! "GGCGGCCUCGGCCGCC") (ss! "((((((....))))))") (ss! ".(((((....))))).") (-1330) 230 9761 10000 :=
  certified Certs.blunt16_dp Certs.blunt16_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## A bulged stem -/

/-- A stem with a bulge of one site, 23 nt: `P ≥ 99.69 %`. -/
theorem bulge23_design : CertifiedDesign (rna! "AGCGGACCGCCUCGGCGGCCGCA") (ss! ".((((.((((....)))))))).") (ss! "..(((.((((....)))))))..") (-1680) 380 9969 10000 :=
  certified Certs.bulge23_dp Certs.bulge23_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## Internal loops from the tables `int11`, `int21`, `int22` -/

/-- A `1 x 1` internal loop, 24 nt: `P ≥ 99.69 %`. -/
theorem loop11_design : CertifiedDesign (rna! "AGGGCGCCGCCUCGGCGGGGCCCA") (ss! ".((((.((((....)))).)))).") (ss! "..(((.((((....)))).)))..") (-2030) 380 9969 10000 :=
  certified Certs.loop11_dp Certs.loop11_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A `1 x 2` internal loop, 25 nt: `P ≥ 99.53 %`. -/
theorem loop12_design : CertifiedDesign (rna! "AGGGCACCGCUCCGGCGGCCGCCCA") (ss! ".((((.((((....))))..)))).") (ss! "..(((.((((....))))..)))..") (-1620) 380 9953 10000 :=
  certified Certs.loop12_dp Certs.loop12_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A `2 x 2` internal loop, 26 nt: `P ≥ 99.74 %`. -/
theorem loop22_design : CertifiedDesign (rna! "AGGCGGACCGCCUCGGCGGGACGCCA") (ss! ".((((..((((....))))..)))).") (ss! "..(((..((((....))))..)))..") (-1980) 380 9974 10000 :=
  certified Certs.loop22_dp Certs.loop22_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## A three-way junction -/

/-- The Y-shaped target of 43 nt. -/
def junction43 : SS := ss! ".(((((.(((((....))))).(((((....))))).)))))."

def junction43_word : List Base := rna! "AGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA"

private theorem junction43_energies : (decide (energy junction43_word junction43 = -3350) &&
    decide (Compat junction43_word (ss! "..((((.(((((....))))).(((((....))))).))))..")) &&
    decide (ss! "..((((.(((((....))))).(((((....))))).)))).." ≠ junction43) &&
    decide (energy junction43_word (ss! "..((((.(((((....))))).(((((....))))).))))..") = -3350 + 380)) = true := by decide +kernel

private theorem junction43_unique :
    uniqueCheck (full junction43_word) junction43_word.length junction43 380 Certs.junction43_dp = true := by decide +kernel

private theorem junction43_prob :
    probCheck (full junction43_word) junction43_word.length junction43 9908 10000 Certs.junction43_mc = true := by decide +kernel

/-- A three-way junction with 43 nt: `P ≥ 99.08 %`. -/
theorem junction43_design : CertifiedDesign junction43_word junction43
    (ss! "..((((.(((((....))))).(((((....))))).))))..") (-3350) 380 9908 10000 :=
  certified Certs.junction43_dp Certs.junction43_mc junction43_energies junction43_unique junction43_prob

end FullTurner
