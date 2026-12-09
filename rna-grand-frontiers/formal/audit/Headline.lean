/-
Axiom audit of all headline theorems: only `propext`, `Classical.choice` and `Quot.sound` may occur (checked by verify_all.sh).
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.All
open Frontiers

-- Frontier 1: neutral networks
#print axioms hdist_eq_hammingDist
#print axioms orientation
#print axioms disconnected_of_orientation
#print axioms components_ge
#print axioms card_components_of_list
#print axioms classify
#print axioms network11_complete
#print axioms network11_card
#print axioms network11_components
#print axioms network11x_components
#print axioms valleyLeft_isolated
#print axioms valley11
#print axioms network11_disconnected
#print axioms hairpin16_components
#print axioms walk23_gap
#print axioms neutral_walk23
#print axioms complete_divergence

-- Frontier 2: landscapes
#print axioms mem_nbrs
#print axioms move_of_nbrs
#print axioms mem_enum
#print axioms escape_of_basin
#print axioms saddle_of_basin
#print axioms funnel_of_check
#print axioms glassy_prob
#print axioms trap_energy
#print axioms trap_localMin
#print axioms trap_disjoint
#print axioms trap_barrier
#print axioms funnel_prob
#print axioms funnel_funnel
#print axioms funnel_sharp
#print axioms funnel_constant
#print axioms glassy_no_funnel
#print axioms landscape_separation

-- Frontier 3: temperature
#print axioms energyAt_T37
#print axioms energyAt_affine
#print axioms PAt_T37
#print axioms unique_on_interval
#print axioms prob_on_interval
#print axioms uniqueAt_of_mix
#print axioms optimalAt_of_mix
#print axioms probAt_of_check
#print axioms step20_ok
#print axioms step42_ok
#print axioms hairpin18_stable
#print axioms bulge23_stable
#print axioms internal26_stable
#print axioms junction43_stable
#print axioms thermal_flip
#print axioms transitions
#print axioms phase_diagram

-- Frontier 4: dimers
#print axioms dimer_bound
#print axioms interior_rotate
#print axioms swap_energy
#print axioms swap_gain
#print axioms always_dimer
#print axioms no_antidimer
#print axioms positive_gap_impossible
#print axioms ratio_lt_one
#print axioms micromolar_le
#print axioms le_nanomolar
#print axioms trap_unique
#print axioms dimer_trap
#print axioms hairpin20_unique
#print axioms hairpin20_antidimer
#print axioms bulge25_unique
#print axioms bulge25_antidimer
#print axioms internal26_unique
#print axioms internal26_antidimer
#print axioms internal28_unique
#print axioms internal28_antidimer
#print axioms junction43d_unique
#print axioms junction43d_antidimer
#print axioms optimal_gaps
#print axioms dimer_separation

-- Frontier 5: synonymous design
#print axioms mem_synList
#print axioms run_le
#print axioms noGQuadruplex_of_count
#print axioms no_synonymous_design
#print axioms protease_space
#print axioms protease_design
#print axioms tag_design
#print axioms free_design
#print axioms no_protease_hairpin
#print axioms compatible_words
#print axioms code_impossibility

-- Comparison with the C++ engine
#print axioms enthalpy_crosscheck
#print axioms dimer_crosscheck
