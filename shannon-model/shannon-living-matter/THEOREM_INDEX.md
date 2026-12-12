# Theorem index

**Pomirleanu Vlad-Andrei** · December 2026

The paper also contains exact-integer results outside this Lean index. Exact-integer result 3 combines the [R5 lower and finite-length proof](capacity_tightening_r5/verify_all_certificates_r5.py) and the [R4 upper proof](capacity_tightening_r4/verify_all_certificates_r4.py). The latter also checks the constants of exact-integer result 4. Proposition 1 is conditional.

Every headline declaration of the axiom audits of Phases 1–6 (`formal/audit/Headline.lean` of each phase folder),
with its folder, Lean module, declaration name, axioms and the theorem of `paper/main.pdf` that states it.
Axioms are copied from `formal/audit/axioms.txt` of each phase, the output of step 3 (axiom audit) of
`formal/verify_all.sh`. "none" means that `#print axioms` reports no axiom. "§2" marks model-level lemmas that the
paper uses in its definitions rather than states as a theorem.

**Verification.** Every phase passes all six steps of `formal/verify_all.sh` (clean build, `leanchecker` replay,
axiom audit, source and authorship scans, byte-for-byte regeneration of generated Lean files, sibling-folder check).
Phases 4, 5 and 6 were re-verified on 2026-12-12, in that order, so that the sibling check of each run covers the
final state of the folders it reads. Every declaration below depends at most on `propext`, `Classical.choice` and
`Quot.sound`.

## Phase 1 — `shannon-living-matter/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `DNA.SantaLucia` | `DNA.st_values` | none | §2 |
| `DNA.SantaLucia` | `DNA.st_symm` | none | §2 |
| `DNA.SantaLucia` | `DNA.hp_table` | none | §2 |
| `DNA.SantaLucia` | `DNA.hp_ge` | Quot.sound, propext | §2 |
| `DNA.SantaLucia` | `DNA.adm_of_check` | Quot.sound, propext | §2 |
| `DNA.CrossCheck` | `DNA.hairpin_cc0` | propext | §2 |
| `DNA.CrossCheck` | `DNA.hairpin_cc7` | propext | §2 |
| `DNA.CrossCheck` | `DNA.duplex_cc0` | propext | §2 |
| `DNA.CrossCheck` | `DNA.duplex_cc4` | propext | §2 |
| `DNA.Counting` | `DNA.cnt_upper` | Quot.sound, propext | Thm 1 |
| `DNA.Counting` | `DNA.cnt_lower` | Quot.sound, propext | Thm 1 |
| `DNA.CapacityBounds` | `DNA.stem_le_four` | Quot.sound, propext | Thm 1 |
| `DNA.CapacityBounds` | `DNA.lower_bound` | Classical.choice, Quot.sound, propext | Thm 1 |
| `DNA.CapacityBounds` | `DNA.capacity_lower_0` | Classical.choice, Quot.sound, propext | Thm 1 |
| `DNA.CapacityBounds` | `DNA.capacity_lower_400` | Classical.choice, Quot.sound, propext | Thm 1 |
| `DNA.CapacityBounds` | `DNA.floor_sharp` | propext | Thm 1 |
| `DNA.UpperCore` | `DNA.acc_of_clean` | Quot.sound, propext | Thm 1 |
| `DNA.CapacityUpper` | `DNA.capacity_upper_0` | Classical.choice, Quot.sound, propext | Thm 1 |
| `DNA.Codebooks` | `DNA.seg_le_four` | Quot.sound, propext | Thm 10 |
| `DNA.Codebooks` | `DNA.dup_floor` | Quot.sound, propext | Thm 10 |
| `DNA.Codebooks` | `DNA.dupFloor0_sharp` | propext | Thm 10 |
| `DNA.Codebooks` | `DNA.DelCert.sound` | Quot.sound, propext | Thm 10 |
| `DNA.CodebookCheck` | `DNA.codebook_del10` | Quot.sound, propext | Thm 10 |
| `DualCoding.GeneticCode` | `DualCoding.mem_syn` | Quot.sound, propext | Thm 17 |
| `DualCoding.StructuralCapacity` | `DualCoding.unique_det` | Classical.choice, Quot.sound, propext | Thm 17 |
| `DualCoding.StructuralCapacity` | `DualCoding.card_le_syn` | Classical.choice, Quot.sound, propext | Thm 17 |
| `DualCoding.StructuralCapacity` | `DualCoding.obstruction` | Quot.sound, propext | Thm 18 |
| `DualCoding.StructuralCapacity` | `DualCoding.r5_lower` | Classical.choice, Quot.sound, propext | Thm 19 |
| `DualCoding.StructuralCapacity` | `DualCoding.no_unique_of_tie` | Classical.choice, Quot.sound, propext | Thm 19 |
| `DualCoding.StructuralCapacity` | `DualCoding.pwgg_exact` | Classical.choice, Quot.sound, propext | Thm 19 |
| `DualCoding.CodeOptimality` | `DualCoding.invariance` | Quot.sound, propext | Thm 33 |
| `DualCoding.CodeOptimality` | `DualCoding.ms_standard` | none | Thm 33 |
| `DualCoding.CodeOptimality` | `DualCoding.earth_dominated` | Quot.sound, propext | Thm 33 |
| `DualCoding.CodeOptimality` | `DualCoding.ms_best` | none | Thm 33 |
| `DualCoding.OverlapFrames` | `DualCoding.forced_plus1` | Quot.sound, propext | Thm 36 |
| `DualCoding.OverlapFrames` | `DualCoding.no_forced_plus2` | Quot.sound, propext | Thm 36 |
| `DualCoding.OverlapFrames` | `DualCoding.overlap_obstruction` | Quot.sound, propext | Thm 36 |
| `DualCoding.OverlapFrames` | `DualCoding.frame2_feasible` | Quot.sound, propext | Thm 36 |

## Phase 2 — `shannon-living-matter-v2/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `DualCodingV2.ChainPotential` | `DualCodingV2.chain_unique` | Classical.choice, Quot.sound, propext | Thm 20 |
| `DualCodingV2.InfiniteRate` | `DualCodingV2.chain_unique_mfe` | Classical.choice, Quot.sound, propext | Thm 20 |
| `DualCodingV2.InfiniteRate` | `DualCodingV2.chain_count` | Classical.choice, Quot.sound, propext | Thm 20 |
| `DualCodingV2.InfiniteRate` | `DualCodingV2.infinite_rate` | Classical.choice, Quot.sound, propext | Thm 20 |
| `DualCodingV2.Bridge` | `DualCodingV2.infinite_rate_phase1` | Classical.choice, Quot.sound, propext | Thm 20 |
| `DNAV2.Lower30` | `DNAV2.capacity_lower_block30` | Classical.choice, Quot.sound, propext | Thm 2 |
| `DNAV2.Upper10` | `DNAV2.capacity_upper10` | Classical.choice, Quot.sound, propext | Thm 2 |
| `DNAV2.Upper10` | `DNAV2.clean_upper10` | Classical.choice, Quot.sound, propext | Thm 2 |
| `DNAV2.NoisyChannel` | `DNAV2.deletion_converse` | Classical.choice, Quot.sound, propext | Thm 12 |
| `DNAV2.NoisyChannel` | `DNAV2.substitution_converse` | Classical.choice, Quot.sound, propext | Thm 12 |
| `DNAV2.CodebooksFinal` | `DNAV2.codebook_del2_n12` | Quot.sound, propext | Thm 11 |
| `DNAV2.CodebooksFinal` | `DNAV2.codebook_ham5_n12` | Quot.sound, propext | Thm 11 |
| `DualCodingV2.ModifiedDual` | `DualCodingV2.two_way_separation` | Classical.choice, Quot.sound, propext | Thm 26 |
| `DualCodingV2.ModifiedDual` | `DualCodingV2.tie_rescue` | Classical.choice, Quot.sound, propext | Thm 26 |
| `DualCodingV2.ModifiedDual` | `DualCodingV2.cmmm_m1psi_exact` | Classical.choice, Quot.sound, propext | Thm 26 |
| `DualCodingV2.ModifiedDual` | `DualCodingV2.hmww_std_exact` | Classical.choice, Quot.sound, propext | Thm 26 |

## Phase 3 — `shannon-living-matter-v3/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `DNAV3.TightUpper` | `DNAV3.capacity_upperW` | Classical.choice, Quot.sound, propext | Thm 3 |
| `DNAV3.TightUpper` | `DNAV3.clean_upperW` | Classical.choice, Quot.sound, propext | Thm 3 |
| `DNAV3.Interval` | `DNAV3.capacity_interval` | Classical.choice, Quot.sound, propext | Thm 3 |
| `DNAV3.MultiStem` | `DNAV3.loopsWith_rna` | propext | Thm 7 |
| `DNAV3.MultiStem` | `DNAV3.mfe_AC` | Quot.sound, propext | Thm 7 |
| `DNAV3.MultiStemLocal` | `DNAV3.factor_bad` | Classical.choice, Quot.sound, propext | Thm 7 |
| `DNAV3.MultiStemUpper` | `DNAV3.capacity_upper_full` | Classical.choice, Quot.sound, propext | Thm 7 |
| `DNAV3.AsymptoticCodebook` | `DNAV3.capacity_lower_full` | Classical.choice, Quot.sound, propext | Thm 7 |
| `DNAV3.AsymptoticCodebook` | `DNAV3.asymptotic_codebook` | Classical.choice, Quot.sound, propext | Thm 13 |
| `DNAV3.AsymptoticCodebook` | `DNAV3.rate_constant` | none | Thm 13 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.forbidden2_iff` | propext | Thm 37 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.targets_safe2_fatal1` | propext | Thm 37 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.share_increases` | Quot.sound, propext | Thm 37 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.uniform_law` | propext | Thm 37 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.uniform_odds` | none | Thm 37 |
| `DualCodingV3.OverlapBias` | `DualCodingV3.ctrl_odds` | Quot.sound, propext | Thm 37 |

## Phase 4 — `shannon-living-matter-v4/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `DNAV4.Bounds` | `DNAV4.capacity_lower_v4` | Classical.choice, Quot.sound, propext | Thm 4 |
| `DNAV4.Bounds` | `DNAV4.rate_v4` | none | Thm 4 |
| `DNAV4.Bounds` | `DNAV4.rate_v4_decimal` | none | Thm 4 |
| `DNAV4.SFT` | `DNAV4.hf_of_contextT` | Quot.sound, propext | Thm 4 |
| `DNAV4.MultiStem4` | `DNAV4.MS4.no_stack` | Quot.sound, propext | Thm 9 |
| `DNAV4.MultiStem4` | `DNAV4.MS4.D_rate` | none | Thm 9 |
| `DualCodingV4.RateBounds` | `DualCodingV4.dual_ceiling` | Classical.choice, Quot.sound, propext | Thm 17 |
| `DualCodingV4.RateBounds` | `DualCodingV4.single_switch_below_sixth` | Quot.sound, propext | Thm 21 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.gibbs_strict` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.mi_le_of_kl_le` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.capacity_le_log_sub_minH` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.capacity_lt_log_card` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.capacity_pos` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.capacity_det` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.ChannelCore` | `ShannonV4.Channel.capacity_const` | Classical.choice, Quot.sound, propext | Thm 28 |
| `ShannonV4.BoltzmannChannel` | `ShannonV4.Boltz.ymw_unique` | Classical.choice, Quot.sound, propext | Thm 31 |
| `ShannonV4.BoltzmannChannel` | `ShannonV4.Boltz.ymmww_strict_loss` | Classical.choice, Quot.sound, propext | Thm 31 |
| `ShannonV4.BoltzmannChannel` | `ShannonV4.Boltz.mwck_unique` | Classical.choice, Quot.sound, propext | Thm 32 |
| `ShannonV4.BoltzmannChannel` | `ShannonV4.Boltz.mwck_thermal_gain` | Classical.choice, Quot.sound, propext | Thm 32 |
| `ShannonV4.RandomIndel` | `ShannonV4.Pool.pool_overhead` | Classical.choice, Quot.sound, propext | Thm 16 |
| `ShannonV4.RandomIndel` | `ShannonV4.Pool.overhead_le` | propext | Thm 16 |
| `ShannonV4.RandomIndel` | `ShannonV4.Pool.overhead_ge` | Classical.choice, Quot.sound, propext | Thm 16 |
| `ShannonV4.RandomIndel` | `ShannonV4.Pool.coverage` | Classical.choice, Quot.sound, propext | Thm 16 |
| `ShannonV4.TripleCoding` | `ShannonV4.CAI.ymmww_cai_collapse` | Classical.choice, Quot.sound, propext | Thm 23 |
| `ShannonV4.TripleCoding` | `ShannonV4.CAI.high_cai_family` | Classical.choice, Quot.sound, propext | Thm 23 |
| `ShannonV4.TripleCoding` | `ShannonV4.CAI.high_cai_rate` | Classical.choice, Quot.sound, propext | Thm 23 |
| `ShannonV4.UniversalCodes` | `ShannonV4.Codes.sgc_forced` | propext | Thm 34 |
| `ShannonV4.UniversalCodes` | `ShannonV4.Codes.free_min` | propext | Thm 34 |
| `ShannonV4.UniversalCodes` | `ShannonV4.Codes.block_invariant` | Classical.choice, Quot.sound, propext | Thm 34 |
| `ShannonV4.CodeFrontier` | `ShannonV4.Frontier.frontier_dominates` | Classical.choice, Quot.sound, propext | Thm 35 |
| `ShannonV4.CodeFrontier` | `ShannonV4.Frontier.piDom_perm` | Classical.choice, Quot.sound, propext | Thm 35 |
| `ShannonV4.KineticConc` | `ShannonV4.Conc.monomer_safe_all` | Classical.choice, Quot.sound, propext | Thm 15 |
| `ShannonV4.KineticConc` | `ShannonV4.Conc.monomer_safe_listed` | Classical.choice, Quot.sound, propext | Thm 15 |
| `ShannonV4.KineticConc` | `ShannonV4.Conc.unsafe_above` | Classical.choice, Quot.sound, propext | Thm 15 |
| `ShannonV4.KineticSep` | `ShannonV4.Kin.eq_trap` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV4.KineticSep` | `ShannonV4.Kin.eq_safe` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV4.KineticSep` | `ShannonV4.Kin.not_cotx_trap` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV4.KineticSep` | `ShannonV4.Kin.cotx_strict` | Classical.choice, Quot.sound, propext | Thm 27 |

## Phase 5 — `shannon-living-matter-v5/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `ShannonV5.Fano` | `ShannonV5.Fano.logsum` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.Fano` | `ShannonV5.Fano.mi_fano` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.Fano` | `ShannonV5.Fano.capacity_fano` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.Fano` | `ShannonV5.Fano.capacity_fano_targets` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.Fano` | `ShannonV5.Fano.capacity_fano_bits` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.Fano` | `ShannonV5.Fano.capacity_restrict_le` | Classical.choice, Quot.sound, propext | Thm 29 |
| `ShannonV5.BoltzmannV5` | `ShannonV5.BoltzmannV5.b1_fano_instance` | Classical.choice, Quot.sound, propext | Thm 30 |
| `ShannonV5.BoltzmannV5` | `ShannonV5.BoltzmannV5.b1_bits` | Classical.choice, Quot.sound, propext | Thm 30 |
| `ShannonV5.PKDual` | `ShannonV5.PKDual.b2_nested_exact` | Classical.choice, Quot.sound, propext | Thm 24 |
| `ShannonV5.PKDual` | `ShannonV5.PKDual.b2_class_five` | Classical.choice, Quot.sound, propext | Thm 24 |
| `ShannonV5.PKDual` | `ShannonV5.PKDual.b2_strict` | Classical.choice, Quot.sound, propext | Thm 24 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.pos0_syn` | Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.pos1_syn` | Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.pat_complementary` | Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.local_pattern` | Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.product_barrier` | Classical.choice, Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleBarrier` | `ShannonV5.Triple.chain_route_cap` | Classical.choice, Quot.sound, propext | Thm 25 |
| `ShannonV5.TripleCount` | `ShannonV5.Triple.triple_count` | Classical.choice, Quot.sound, propext | Thm 25 |
| `ShannonV5.CotxAllL` | `ShannonV5.Cotx.prob_le_openings2` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV5.CotxAllL` | `ShannonV5.Cotx.chain_prob_le` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV5.CotxAllL` | `ShannonV5.Cotx.chain_prob_limit` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV5.CotxAllL` | `ShannonV5.Cotx.chain_no_eq_family` | Classical.choice, Quot.sound, propext | Thm 27 |
| `ShannonV5.CotxAllL` | `ShannonV5.Cotx.chain_half` | Classical.choice, Quot.sound, propext | Thm 27 |
| `HardGapsV5.DNAIntervalV5` | `HardGapsV5.capacity_lower_v5` | Classical.choice, Quot.sound, propext | Thm 4 |
| `HardGapsV5.DNAIntervalV5` | `HardGapsV5.rate_v5` | none | Thm 4 |
| `HardGapsV5.MultiStem4V5` | `HardGapsV5.H2.energy_ge` | Classical.choice, Quot.sound, propext | Thm 8 |
| `HardGapsV5.MultiStem4V5` | `HardGapsV5.H2.mfe_lang` | Classical.choice, Quot.sound, propext | Thm 8 |
| `HardGapsV5.H2Bounds` | `HardGapsV5.H2.capacity_lower_h2` | Classical.choice, Quot.sound, propext | Thm 8 |
| `HardGapsV5.H2Bounds` | `HardGapsV5.H2.rate_h2` | none | Thm 8 |
| `HardGapsV5.Codebook4V5` | `HardGapsV5.H2.asymptotic_codebook4` | Classical.choice, Quot.sound, propext | Thm 14 |
| `HardGapsV5.Codebook4V5` | `HardGapsV5.H2.rate_codebook4` | none | Thm 14 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.class_ceiling` | Classical.choice, Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.four_codon_ceiling` | Classical.choice, Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.human_ceiling` | Classical.choice, Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.human_sharp` | Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.ls_strict` | Classical.choice, Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.r_strict` | Classical.choice, Quot.sound, propext | Thm 22 |
| `HardGapsV5.DualBoundsV5` | `HardGapsV5.DualBounds.sepCount_growth` | Classical.choice, Quot.sound, propext | Thm 21 |

## Phase 6 — `shannon-living-matter-v6/`

| Lean module | Declaration | Axioms | Paper |
|---|---|---|---|
| `DNAV6.Radius` | `DNAV6.hp_mono` | Quot.sound, propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.radius_k3` | Quot.sound, propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.radius_k4` | Quot.sound, propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.radius_k5` | Quot.sound, propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.radius_k6` | Quot.sound, propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.sharp_k3` | propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.sharp_k4` | propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.sharp_k5` | propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.sharp_k6` | propext | Thm 5 |
| `DNAV6.Radius` | `DNAV6.stem_safe_beyond` | Quot.sound, propext | Thm 5 |
| `DNAV6.BadExt` | `DNAV6.bad_extension` | Classical.choice, Quot.sound, propext | Thm 6 |
| `DNAV6.GCBound` | `DNAV6.TW_upper` | propext | Thm 6 |
| `DNAV6.TieredCore` | `DNAV6.adm_of_good` | Classical.choice, Quot.sound, propext | Thm 6 |
| `DNAV6.TieredCount` | `DNAV6.cover` | Classical.choice, Quot.sound, propext | Thm 6 |
| `DNAV6.TieredLower` | `DNAV6.tiered_lower` | Classical.choice, Quot.sound, propext | Thm 6 |
| `DNAV6.W1Bound` | `DNAV6.w1_start` | propext | Thm 6 |
| `DNAV6.W1Bound` | `DNAV6.capacity_lower_w1` | Classical.choice, Quot.sound, propext | Thm 6 |
| `DNAV6.W1Bound` | `DNAV6.w1_exponents` | propext | Thm 6 |
| `DNAV6.W1Bound` | `DNAV6.w1_rate` | propext | Thm 6 |

## Counts

| Phase | Audited headline declarations |
|---|---:|
| Phase 1 | 38 |
| Phase 2 | 16 |
| Phase 3 | 16 |
| Phase 4 | 38 |
| Phase 5 | 38 |
| Phase 6 | 19 |
| Total | 165 |
