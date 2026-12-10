/-
Headline theorems.  `verify_all.sh` checks that each of them uses standard axioms only.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.All
open Tier1

-- Track 3A: bijection between derivation trees and structures
#print axioms Tier1.derivW
#print axioms Tier1.derivV
#print axioms Tier1.derivM
#print axioms Tier1.derivM2
#print axioms Tier1.derivM1
#print axioms Tier1.D.toSS_inj
#print axioms Tier1.D.toSS_parseW
#print axioms Tier1.D.cost_W
#print axioms Tier1.D.valid_W
#print axioms Tier1.derivation
#print axioms Tier1.energy_derivation
-- recurrences and program
#print axioms Tier1.genV_step
#print axioms Tier1.rec_trees
#print axioms Tier1.sum_structures
#print axioms Tier1.total_rel
#print axioms Tier1.total_exact
#print axioms Tier1.turner_exact
#print axioms Tier1.total_steps
-- Track 3B: Zuker
#print axioms Tier1.zuker_mfe_exact
#print axioms Tier1.zuker_mfe_min
#print axioms Tier1.zukerB_exact
#print axioms Tier1.zuker_steps
#print axioms Tier1.zuker_fold_exact
#print axioms Tier1.zukerFoldB_exact
#print axioms Tier1.zukerFold_steps
#print axioms Tier1.optimum_exact
#print axioms Tier1.uniqueMFE_iff
#print axioms Tier1.zuker_crosscheck
-- Track 3C: McCaskill
#print axioms Tier1.mccaskill_Z_exact
#print axioms Tier1.mccaskill_Z
#print axioms Tier1.mccaskill_steps
#print axioms Tier1.density_exact
#print axioms Tier1.density_count
#print axioms Tier1.Z_density
#print axioms Tier1.mccaskill_bounds
#print axioms Tier1.mccaskillI_has
#print axioms Tier1.density_crosscheck
-- Track 2A: universal ceiling
#print axioms Tier1.merge_interior
#print axioms Tier1.merge_hairpin
#print axioms Tier1.D.vars_spec
#print axioms Tier1.prob_le_opens
#print axioms Tier1.energy_ge
#print axioms Tier1.universal_ceiling
#print axioms Tier1.universal_exp
#print axioms Tier1.Pmax_le
#print axioms Tier1.occupancy_vanishes
#print axioms Tier1.stem_ceiling
#print axioms Tier1.tree_ceiling
#print axioms Tier1.comb_ceiling
#print axioms Tier1.star_ceiling
#print axioms Tier1.star1_ceiling
#print axioms Tier1.stem_vanishes
#print axioms Tier1.tree_vanishes
#print axioms Tier1.comb_vanishes
-- Track 2B: length and number of pairs
#print axioms Tier1.open_chain_one
#print axioms Tier1.tail_prob
#print axioms Tier1.no_maximal_length
#print axioms Tier1.pairs_le_of_prob
#print axioms Tier1.stem_sharp
#print axioms Tier1.stem_half
#print axioms Tier1.stem_ninety
#print axioms Tier1.helix_half
#print axioms Tier1.certified_range
-- Track 1A: canonical structures
#print axioms Tier1.Canonical.unique_core
#print axioms Tier1.Canonical.exists_labels
#print axioms Tier1.Canonical.canonical_collapse
#print axioms Tier1.Canonical.canonical_decision
#print axioms Tier1.Canonical.canonical_wc
#print axioms Tier1.Canonical.canonical_unit
#print axioms Tier1.Canonical.canonical_weighted
-- minimum span 0, and loops with five helices
#print axioms Tier1.Canonical.selectLab_ok
#print axioms Tier1.Canonical.Good.unique
#print axioms Tier1.Canonical.loops_ok
#print axioms Tier1.Canonical.letters_good
#print axioms Tier1.Canonical.saturate
#print axioms Tier1.Canonical.canonical_design
#print axioms Tier1.Canonical.canonical_zero
#print axioms Tier1.Canonical.canonical_five
-- stacked versions of the hard targets
#print axioms Tier1.Canonical.str_ofTree
#print axioms Tier1.Canonical.tree_yes
#print axioms Tier1.Canonical.stk_str
#print axioms Tier1.Canonical.stk_canon
#print axioms Tier1.Canonical.stacked_zero
#print axioms Tier1.Canonical.stacked_theta
#print axioms Tier1.Canonical.stacked_contrast
#print axioms Tier1.Canonical.stacked_contrast_zero
-- large loops
#print axioms Tier1.Canonical.canonical_degree
-- Track 1B: Full Turner designability
#print axioms Tier1.turner_in_NP
#print axioms Tier1.verifyT_iff
#print axioms Tier1.verifyT_steps
#print axioms Tier1.loose_energy
#print axioms Tier1.loose_undesignable
#print axioms Tier1.designable_openings
#print axioms Tier1.gadget_collapse
#print axioms Tier1.reduce_collapse
#print axioms Tier1.gadget_contrast
#print axioms Tier1.gadget_contrast_zero
