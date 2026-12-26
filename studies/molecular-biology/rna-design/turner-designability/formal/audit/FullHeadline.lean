/-
Headline theorems of phase 2.  `verify_all.sh` checks that each of them uses standard axioms only.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CoreVsFull
import FullTurner.CrossCheck
import FullTurner.EnsembleSeparation
import FullTurner.FamilyBoltzmann
open FullTurner

-- foundations
#print axioms FullTurner.crosscheck
#print axioms FullTurner.tables_symm
#print axioms FullTurner.mem_structures
#print axioms FullTurner.unique_of_check
#print axioms FullTurner.boltz_le_UB
#print axioms FullTurner.boltz_ge_LB
#print axioms FullTurner.Loops.arcZ_eq
#print axioms FullTurner.Loops.forestZ_succ
#print axioms FullTurner.partition_le_of_upper
#print axioms FullTurner.partition_ge_of_lower
#print axioms FullTurner.prob_ge_of_check
#print axioms FullTurner.prob_le_of_check
#print axioms FullTurner.prob_le_of_rivals
#print axioms FullTurner.Loops.defect_le
#print axioms FullTurner.unique_of_majority
#print axioms FullTurner.undesignable_of_tree
-- A
#print axioms FullTurner.phase1_survive
#print axioms FullTurner.phase1_five55
#print axioms FullTurner.word_separation13
#print axioms FullTurner.word_separation21
#print axioms FullTurner.target_separation
#print axioms FullTurner.coreOnly15_undesignable
-- B
#print axioms FullTurner.uucg18_design
#print axioms FullTurner.gnra18_design
#print axioms FullTurner.blunt16_design
#print axioms FullTurner.bulge23_design
#print axioms FullTurner.loop11_design
#print axioms FullTurner.loop12_design
#print axioms FullTurner.loop22_design
#print axioms FullTurner.junction43_design
#print axioms FullTurner.gap_le_stacked
#print axioms FullTurner.gap_le_blunt
#print axioms FullTurner.prob_le_stacked
#print axioms FullTurner.gap_ceilings_attained
-- C
#print axioms FullTurner.crowd43_separation
#print axioms FullTurner.crowd18_separation
#print axioms FullTurner.crowd27_separation
#print axioms FullTurner.gap_does_not_order
-- D
#print axioms FullTurner.frustrated13_spec
#print axioms FullTurner.bulged17_still
#print axioms FullTurner.frustrated22_still
#print axioms FullTurner.frustrated21_still
#print axioms FullTurner.bulge_family_undesignable
#print axioms FullTurner.bulge_undesignable
-- E
#print axioms FullTurner.hp_exact_gap
#print axioms FullTurner.hp_prob_ge
#print axioms FullTurner.hp_prob_ranges
#print axioms FullTurner.prob_le_openings
#print axioms FullTurner.long_helix_limit
#print axioms FullTurner.family_separation
