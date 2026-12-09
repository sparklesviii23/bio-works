/-
Axiom audit of the headline theorems.   Author: Pomirleanu Vlad-Andrei
-/
import Switches.BistableDesigns
import Switches.MaskedDesigns
import Switches.Impossibility
import Switches.InfiniteSwitch
import Pseudoknots.PKDesigns
import Pseudoknots.PKImpossibility
import Pseudoknots.PKInfinite
import Pseudoknots.PKFaithful
import Pseudoknots.PKCrossCheck
import Pseudoknots.CrossingFamilies

-- A. two-state and masked designs: soundness
#print axioms Switches.no_conflict
#print axioms Switches.twoState_of_cut
#print axioms Switches.twoState_of_check
#print axioms Switches.crosses_reverse
#print axioms Switches.bistable_of_check
#print axioms Switches.maskedP_eq
#print axioms Switches.maskedSwitch_of_check
#print axioms Switches.impossible_of_tree
-- S1
#print axioms Switches.hairpin26_switch
#print axioms Switches.rod35_switch
#print axioms Switches.junction43_switch
#print axioms Switches.three_switches
-- S2
#print axioms Switches.mask26_switch
#print axioms Switches.mask43_switch
#print axioms Switches.masked_switches_95
-- S3
#print axioms Switches.shift9_impossible
#print axioms Switches.shift13_impossible
#print axioms Switches.exchange_impossible
#print axioms Switches.twice26_impossible
-- S4
#print axioms Switches.switch_family
#print axioms Switches.switch_family_barrier
-- B. combinatorial crossing models
#print axioms Pseudoknots.Crossing.unrestricted_bound
#print axioms Pseudoknots.Crossing.unrestricted_iff
#print axioms Pseudoknots.Crossing.twoPage_unpaired
#print axioms Pseudoknots.Crossing.htype_designable
#print axioms Pseudoknots.Crossing.htype_iff
#print axioms Pseudoknots.Crossing.htype_separation
#print axioms Pseudoknots.Crossing.perfect_htype
#print axioms Pseudoknots.Crossing.perfect_htype_three
#print axioms Pseudoknots.Crossing.four_pairs_undesignable
#print axioms Pseudoknots.Crossing.three_pairs_designable
#print axioms Pseudoknots.Crossing.m5_undesignable
#print axioms Pseudoknots.Crossing.m3dot_undesignable
#print axioms Pseudoknots.Crossing.motifs_unrestricted
#print axioms Pseudoknots.Crossing.helix_designable
#print axioms Pseudoknots.Crossing.helix_separation
-- B. the integer H-type model: foundations
#print axioms Pseudoknots.KLoops.energy_ofSS
#print axioms Pseudoknots.designable_of_pk
#print axioms Pseudoknots.mem_knotsAt
#print axioms Pseudoknots.arcs_injective
#print axioms Pseudoknots.pk_ext
#print axioms Pseudoknots.pk_crosscheck
#print axioms Pseudoknots.pk_energy_ge
#print axioms Pseudoknots.pkUnique_of_check
#print axioms Pseudoknots.KLoops.mem_ensemblePK
#print axioms Pseudoknots.KLoops.partition_le_partitionPK
#print axioms Pseudoknots.partition_le_pk
#print axioms Pseudoknots.pkProb_of_check
#print axioms Pseudoknots.pk_undesignable_of_tree
-- PK1
#print axioms Pseudoknots.knot12
#print axioms Pseudoknots.knot19
#print axioms Pseudoknots.knot23
#print axioms Pseudoknots.knot35
-- PK2
#print axioms Pseudoknots.short_stem_undesignable
#print axioms Pseudoknots.short23_spec
#print axioms Pseudoknots.tight15_undesignable
#print axioms Pseudoknots.frustrated18_spec
#print axioms Pseudoknots.three_is_sharp
#print axioms Pseudoknots.smallest_knot
-- PK3
#print axioms Pseudoknots.knot_family
#print axioms Pseudoknots.knot_family_designable
