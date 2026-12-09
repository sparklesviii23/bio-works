/-
Headline theorems on transcription and uncertain parameters.  `verify_all.sh` checks that each of them uses standard axioms only.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ForcedTrap
import FullTurner.PrefixLimits
import FullTurner.RobustInfinite
import FullTurner.TripleCertified
open FullTurner

-- transcription: model and certificates
#print axioms FullTurner.mem_arcs_prefix
#print axioms FullTurner.native_add_trap
#print axioms FullTurner.PrefixSafe.no_trap
#print axioms FullTurner.inside_take
#print axioms FullTurner.prefixSafe_of_check
#print axioms FullTurner.must_break
#print axioms FullTurner.path_level
#print axioms FullTurner.cut_bound
#print axioms FullTurner.escape_barrier
-- 4A
#print axioms FullTurner.bulge_trap
#print axioms FullTurner.bulge_trap_disjoint
#print axioms FullTurner.bulge_trap_full_length
#print axioms FullTurner.bulge_trap_path
#print axioms FullTurner.bulge_separation
#print axioms FullTurner.junction_trap
#print axioms FullTurner.junction_trap_path
#print axioms FullTurner.junction_separation
-- 4B
#print axioms FullTurner.hairpin18_safe
#print axioms FullTurner.bulge23_safe
#print axioms FullTurner.loop24_safe
#print axioms FullTurner.loop26_safe
#print axioms FullTurner.junction_safe
-- 4C
#print axioms FullTurner.first_pair_energy
#print axioms FullTurner.nucleation_lag
#print axioms FullTurner.literal_safety_impossible
#print axioms FullTurner.forced_letters
#print axioms FullTurner.forced_designable
#print axioms FullTurner.forced_trap
#print axioms FullTurner.forced_never_safe
-- uncertain parameters: model and soundness
#print axioms FullTurner.perturbed_turner
#print axioms FullTurner.robust_diff
#print axioms FullTurner.robust_unique
#print axioms FullTurner.robust_unique_iff
#print axioms FullTurner.robust_zuker
#print axioms FullTurner.robust_shifted
#print axioms FullTurner.robust_mccaskill
#print axioms FullTurner.radius_le_stacked
-- 5A
#print axioms FullTurner.bulge_fragile
#print axioms FullTurner.bulge_robust_separation
#print axioms FullTurner.junction_fragile
#print axioms FullTurner.junction_robust_separation
-- 5B
#print axioms FullTurner.hairpin18_triple
#print axioms FullTurner.bulge23_triple
#print axioms FullTurner.loop24_triple
#print axioms FullTurner.loop26_triple
#print axioms FullTurner.junction_triple
#print axioms FullTurner.hairpin18_nominal
#print axioms FullTurner.bulge23_nominal
#print axioms FullTurner.loop24_nominal
#print axioms FullTurner.loop26_nominal
#print axioms FullTurner.junction_nominal
-- 5C
#print axioms FullTurner.hp_robust
#print axioms FullTurner.hp_fails_74
#print axioms FullTurner.hp_radius
