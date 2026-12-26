# Record: how the results were obtained

**Pomirleanu Vlad-Andrei** · December 2026

Status and evidence: `RESULTS.md`; all numbers: `PAPER_DATA_PACKET.md`. This page records how the results were found. Programs are in `tools/`; each has its usage and build line in its header. Heavy runs hold `/tmp/bio-works-heavy.lock`.

## Programs

| File | Purpose |
|---|---|
| `fold_batch.cpp` | reference engine (`../methods/include/full_turner.hpp`) with the cap of 30 |
| `../methods/include/` | vectorized folding with the two lowest energies, folding of motifs, the prover (`fast.hpp` and `motif.hpp` in `tools/` only include them) |
| `fast_test.cpp`, `motif_test.cpp` | tests against the reference engine and against enumeration |
| `check_rnafold.py`, `check_cap.py`, `triage.py` | comparison with ViennaRNA; sample solutions |
| `motif_scan.cpp`, `motif_max.cpp`, `motif_walk.cpp`, `cut_motif.py` | find and study motifs that resist design |
| `motif_exhaust.cpp`, `motif_refute.cpp` | certificates: all words of a motif; decision trees |
| `check_cert.py`, `check_tree.py` | independent checks with ViennaRNA energies, no code shared with the C++ tools |
| `design.cpp`, `margins.cpp`, `hairpin_enum.cpp`, `p68_*` | design searches |
| `strict_words.cpp`, `lib_anneal.cpp`, `strict.hpp`, `p90_p99.sh` | complete lists of strict words of growing motifs; annealing with blocks from such lists; the searches for #90-V2 and #99-V2 |
| `partition_test.cpp`, `check_partition.py` | energy-shifted partition function against ViennaRNA on long words |
| `verify_design.py` | final check of a design |
| `prior_words.py`, `compare_fastmotif.py` | earlier public words; comparison with the FastMotif tables and motif libraries |
| `export_tables.py`, `archive_summary.py`, `make_packet.py` | readable tables; `PAPER_DATA_PACKET.md` |
| `setup.sh`, `replay.sh` | third-party files and programs at fixed versions; check of all results |

## Steps

1. Engine against ViennaRNA: 20 words of 100 nt, no mismatch in energy or gap.
2. Triage of all sample solutions. #68 has only ties, #97 V2 has a unique-MFE sample, #97 V1 and both versions of #100 have no usable sample for this model.
3. Calibration. The scan of motifs with up to 4 loops finds 1 motif for #78 V1 and 3 for #91 V1 without a design. One motif for each puzzle was refuted on all its words and again with a tree.
4. #68. The 13-nt hairpin has designs with a gap up to 240 alone. `p68_ends` lists the pairs of first and last hairpin around ten contracted branches; `p68_beam` places the other hairpins inward. Opening a contracted branch only adds rivals, so margins can only fall and pruning is safe up to the letters used for the contracted pairs. All 60 assignments have margin 20; with three different central domains, 172 of 180 full words keep it.
5. #97 V1. The scan up to 5 loops finds one motif with 4 loops; the tree has 6 leaves.
6. #100. The critical part is the 7-way junction with its last arm. V1: refuted, 298 leaves. V2: the prover met a word with margin 10 instead. A walk among such words shows that the letters next to the pairs of this arm are forced. With the arm fixed, annealing of the rest reached margin 10 in about 90 s with both seeds.

7. Lean. `formal/Motif/Decomposition.lean` proves that the energy splits at the boundary of a motif; `MotifSoundness.lean` contains the checker for trees with joint bounds and its soundness. `methods/joint_motif_refuter/lean_export.py` writes a module from a tree; `tools/gen_lean_certs.py` writes all eight.
8. Ties for #100-V1. The V2 motif has margin 10 and differs by one site, which suggested a tie; `motif_walk` found words with margin 0 and `design` with the arm fixed extended one to 382 nt in 88 s. `p100_tie_walk.py` reduced the number of optima to two.
9. Command line: `validate_cli.sh` (stock 2.6.4, a build with `MAXLOOP` 400, eterna-validator).
10. Classification: `classify.py` collects a word or a certificate for each puzzle. Six targets with tied samples only were designed by annealing from the sample. #87-V2 resisted, and a motif with 7 loops explains why.
11. Methods: `methods/`. Ablations: `ablation.py`, `ablation_long.py`, `joint_ablation.cpp`. ArchiveII: `archive_prep.py`, `archive_run.sh`, `archive_summary.py`.
12. Partition function. ln Z of long stable words overflowed at low temperature (for the sample of #90-V2 at rt = 20 dcal/mol, MFE −169 kcal/mol). Every site now carries the factor exp(E_MFE / (n rt)), which shifts all energies by the MFE; `lnPartition` returns the true ln Z. `fast_test` and `check_partition.py` test it. The ablation runs were made before this change and were not repeated.
13. #90-V2. The chain of four units in the right arm was settled by complete lists (`strict_words`): 16, 1,635, 88,676 and 2,362,547 strict words for one to four units. So the chain is no obstruction, and its words can be used as blocks. With them annealing finds strict words of the right arm (147 nt), without any list strict words of the left arm (136 nt), and with both lists as blocks a word of the complete target.
14. #99-V2. The dataset sample has two optima. The second one lacks only the pair 93-121, which stands alone between two bulges of one site. The motif around it, `((.[]).)`, has 6 strict words out of 3,456. The sample with such a word in this place was repaired by annealing. An attempt to build the same arm from lists alone failed: words that are strict for the loops 74 to 105 refold when the junction is added (none of 8.6 million was strict). The sample was needed as a start.

## Failed attempts and corrections

* The first note on #100-V1 gave −20 as the best margin of its motif. The maximum is 0. Annealing does not bound a margin.
* The first packaged version of forced-arm seeding failed on #100-V2 with all five seeds, because the critical motif was tested on one thread and an easy arm was fixed instead. Corrected; both versions are in `results/ablation_summary.tsv`. With 180 s the corrected version succeeds with 1 of 5 seeds, with 360 s with 3 of 5; the longer budget was chosen after the first result.
* Beam search: seed 3 fails for #68, also with restarts.
* Junction motifs refute nothing on ArchiveII.
* #90-V2 and #99-V2 resisted annealing without lists (margin 0). See steps 13 and 14.
* The partition function overflowed for long stable words at low temperature (step 12). ViennaRNA's partition function smooths dangling ends and does not round the term of hairpin loops with more than 30 sites; `check_partition.py` takes this into account.
* One step of `formal/verify_all.sh` compared nothing in an early revision: the comparison of the three natural trees with the benchmark read the motif as a regular expression, found no file and reported success. It now matches literally, requires a file for each tree and refuses a changed tree. The three trees are equal.
* The first export to Lean was rejected by the kernel: a group may read only one end of a decided pair. The mask now covers whole pairs. A single check of the #100-V1 tree exceeded 10 GB; the tree is now checked in parts (4 GB).

## Regenerate the certificates (from `tools/`)

```
./motif_exhaust 'R(..([][]..)..)' OUT
./motif_exhaust '((....)[]..)' OUT
./motif_refute 'R..(.((..[][][].[]...))..)...[]' OUT 1
./motif_refute "$(cat ../results/p100_V1_junction_motif.txt)" OUT 1
```

The last two reproduce `results/p97_V1.tree` and `results/p100_V1.tree` byte for byte.
