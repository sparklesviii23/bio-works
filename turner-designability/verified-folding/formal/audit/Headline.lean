/-
Headline theorems.  `verify_all.sh` checks that each of them uses standard axioms only.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.TraceSound
import Tier1.McCaskill
import Tier1.Unique
import Tier1.Examples
import Tier1.Families
import Tier1.SharpStem
import Tier1.Length
open Tier1

-- bijection between derivation trees and structures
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
-- Zuker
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
-- McCaskill
#print axioms Tier1.mccaskill_Z_exact
#print axioms Tier1.mccaskill_Z
#print axioms Tier1.mccaskill_steps
#print axioms Tier1.density_exact
#print axioms Tier1.density_count
#print axioms Tier1.Z_density
#print axioms Tier1.mccaskill_bounds
#print axioms Tier1.mccaskillI_has
#print axioms Tier1.density_crosscheck
-- universal ceiling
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
-- length and number of pairs
#print axioms Tier1.open_chain_one
#print axioms Tier1.tail_prob
#print axioms Tier1.no_maximal_length
#print axioms Tier1.pairs_le_of_prob
#print axioms Tier1.stem_sharp
#print axioms Tier1.stem_half
#print axioms Tier1.stem_ninety
#print axioms Tier1.helix_half
#print axioms Tier1.certified_range
-- designability is in NP
#print axioms Tier1.turner_in_NP
#print axioms Tier1.verifyT_iff
#print axioms Tier1.verifyT_steps
