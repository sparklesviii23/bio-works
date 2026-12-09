/-
Certified designs of H-type pseudoknots in the integer model of PK_MODEL.md at 37 °C.

Each theorem states for a word `w` and an H-type pseudoknot `T`: the exact energy, that `T` is better than **all** other noncrossing structures and **all** other
structures with H-type pseudoknots, with the exact gap, and a rational lower bound for the equilibrium probability of `T` in the ensemble of all these structures.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKCerts
namespace Pseudoknots
open Turner (Base SS)
open FullTurner
set_option maxRecDepth 100000

/-- `T` is the unique optimum of `w` with energy `E` and gap exactly `gap` (the structure `S` attains it), and `T` has equilibrium probability at least `p / q`. -/
structure CertifiedKnot (w : List Base) (T S : PS) (E gap : Int) (p q : Nat) : Prop where
  energy_eq : pkEnergy w T = E
  unique : PKUniqueMFE w T gap
  attained : PKCompat w S ∧ S ≠ T ∧ pkEnergy w S = E + gap
  prob : (p : ℝ) / q ≤ PKP T w

/-- All parts are checked by evaluation. -/
theorem certifiedKnot {w : List Base} {T S : PS} {E gap : Int} {p q : Nat} (c : Cert) (d : NCert)
    (h0 : (decide (pkEnergy w T = E) && decide (PKCompat w S) && decide (S ≠ T) && decide (pkEnergy w S = E + gap)) = true)
    (h1 : pkUniqueCheck (pkFull w) w.length c T gap = true) (h2 : pkProbCheck (pkFull w) w.length T p q d = true) : CertifiedKnot w T S E gap p q := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact ⟨h0.1.1.1, pkUnique_of_check h1, ⟨h0.1.1.2, h0.1.2, h0.2⟩, pkProb_of_check h2⟩

/-- The smallest H-type pseudoknot with a design has 12 sites: two stems with three pairs and no unpaired site (no stem can be shorter, see
`PKImpossibility.lean`).  Gap 1.8 kcal/mol, `P ≥ 84 %`. -/
theorem knot12 : CertifiedKnot (rna! "CCCGGGGGGCCC") (pk! "((([[[)))]]]") (pk! "(((...)))...") (-340) 180 8469 10000 :=
  certifiedKnot Certs.min12_dp Certs.min12_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **Compact symmetric H-type pseudoknot**, 19 sites: two stems with four pairs and three loops with one site. -/
theorem knot19 : CertifiedKnot (rna! "CCGGUGGGCCCCGGUGCCC") (pk! "((((.[[[[.)))).]]]]") (pk! ".(((.[[[[.)))..]]]]") (-890) 340 9789 10000 :=
  certifiedKnot Certs.sym19_dp Certs.sym19_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **Symmetric H-type pseudoknot**, 23 sites: two stems with five pairs. -/
theorem knot23 : CertifiedKnot (rna! "GCCCCAGCCGCAGGGGCCGCGGC") (pk! "(((((.[[[[[.))))).]]]]]") (pk! ".((((.[[[[[.))))..]]]]]") (-1570) 350 9867 10000 :=
  certifiedKnot Certs.sym23_dp Certs.sym23_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## A long asymmetric pseudoknot -/

def knot35_word : List Base := rna! "AGCACUGCCCGCGGCAGCAGUGCAGAUUAGCCGCC"
def knot35_target : PS := pk! ".(((((((..[[[[[.)))))))......]]]]]."
def knot35_second : PS := pk! "..((((((..[[[[[.)))))).......]]]]]."

private theorem knot35_energies : (decide (pkEnergy knot35_word knot35_target = -1710) && decide (PKCompat knot35_word knot35_second) &&
    decide (knot35_second ≠ knot35_target) && decide (pkEnergy knot35_word knot35_second = -1710 + 350)) = true := by decide +kernel

private theorem knot35_unique : pkUniqueCheck (pkFull knot35_word) knot35_word.length Certs.asym35_dp knot35_target 350 = true := by decide +kernel

private theorem knot35_prob : pkProbCheck (pkFull knot35_word) knot35_word.length knot35_target 9868 10000 Certs.asym35_mc = true := by decide +kernel

/-- **Long asymmetric H-type pseudoknot**, 35 sites: stems with seven and five pairs, loops with two, one and six sites, one site on each side. -/
theorem knot35 : CertifiedKnot knot35_word knot35_target knot35_second (-1710) 350 9868 10000 :=
  certifiedKnot Certs.asym35_dp Certs.asym35_mc knot35_energies knot35_unique knot35_prob

end Pseudoknots
