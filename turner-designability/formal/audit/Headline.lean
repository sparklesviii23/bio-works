/-
Headline theorems.  `verify_all.sh` checks that each of them uses standard axioms only.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Separation
import Turner.CrossCheck
open Turner

-- model
#print axioms parse_render
#print axioms render_parse
#print axioms crosscheck
#print axioms stack_symm
-- certificate soundness
#print axioms unique_of_check
#print axioms no_gap_of_check
#print axioms undesignable_of_check
#print axioms avoid_inflate
#print axioms counting_deflate
-- 1. designs with exact gaps
#print axioms hairpin16_design
#print axioms hairpin16_gap_optimal
#print axioms bulge21_design
#print axioms bulge21_gap_optimal
#print axioms internal24_design
#print axioms internal24_gap_optimal
#print axioms junction41_design
#print axioms junction41_gap_optimal
#print axioms five55_design
-- 2. undesignable targets
#print axioms bulged17_undesignable
#print axioms bulged17m_undesignable
#print axioms bulged17_negative
#print axioms frustrated22_spec
#print axioms frustrated21_spec
-- 3. separation
#print axioms frustrated_counting
#print axioms five55_separation
#print axioms junction41_separation
#print axioms three_family
#print axioms bulged_family
-- 4. all sizes
#print axioms hairpin_unique
#print axioms hairpin_exact_gap
#print axioms triloop_designable_iff
#print axioms three_design
#print axioms short_hairpin_undesignable
#print axioms bulge_undesignable
#print axioms bulge_undesignable_mirror
#print axioms gap_ceiling
