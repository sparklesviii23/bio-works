# Eterna100 under unique minimum free energy: results

**Pomirleanu Vlad-Andrei** · December 2026

Model: ViennaRNA 2 defaults (Turner 2004, `-d2`, 37 °C, bulges and internal loops with at most 30 unpaired sites). Criterion: the target is the **unique** minimum-free-energy structure; a tie does not count. Margins in dcal/mol (0.01 kcal/mol).

**Lean**: theorem checked by the Lean 4 kernel and replayed with `leanchecker`. **Computed**: program output with an independent check. All tables, words and limitations are in `PAPER_DATA_PACKET.md`.

## The three puzzles, and the calibration

| Puzzle | Version | Status | Label | Evidence | Independent checks | Replay (from `tools/`) |
|---|---|---|---|---|---|---|
| #68 | V1 = V2, 282 nt | **designed**, gap 20 | Computed | `designs/p68.txt` | RNAfold and RNAsubopt 2.6.4, library 2.8.0, eterna-validator, two engines | `./validate_cli.sh` |
| #97 | V1, 400 nt | **proven impossible**, not even a tied MFE | Lean: `Motif.P97V1.target_never_mfe` | `results/p97_V1.tree` | `check_tree.py` (ViennaRNA energies) | `../formal/verify_all.sh` |
| #97 | V2, 400 nt | **designed** by the dataset sample, gap 50 | Computed | `designs/p97_V2_dataset_sample.txt` | as #68 | `./validate_cli.sh` |
| #100 | V1, 382 nt | **proven impossible** as unique MFE; a tied MFE exists | Lean: `Motif.P100V1.target_never_unique`; tie: Computed | `results/p100_V1.tree`, `designs/p100_V1_tied.txt` | `check_tree.py`; RNAsubopt 2.6.4 for the tie | `../formal/verify_all.sh` |
| #100 | V2, 381 nt | **designed**, gap 10 | Computed | `designs/p100_V2.txt` | as #68; word 2 only with the cap of 30 | `./validate_cli.sh` |
| #90 | V2, 400 nt | **designed**, gap 10 | Computed | `designs/p90_V2.txt` | as #68 | `./validate_cli.sh`; search: `./p90_p99.sh 90` |
| #99 | V2, 370 nt | **designed**, gap 10 | Computed | `designs/p99_V2.txt` | as #68 | `./validate_cli.sh`; search: `./p90_p99.sh 99` |
| #78 | V1, 284 nt | **proven impossible**, not even tied (≤ −240) | Lean: `Motif.P78V1.target_never_mfe` | `results/p78_V1.tree`, `.cert` | all 5,308,416 motif words with ViennaRNA | `../formal/verify_all.sh` |
| #91 | V1, 392 nt | **proven impossible**, not even tied (≤ −40; with a second rival ≤ −80) | Lean: `Motif.P91V1.target_never_mfe` | `results/p91_V1.tree`, `.cert` | all 884,736 motif words with ViennaRNA | `../formal/verify_all.sh` |
| #87 | V2, 100 nt | **proven impossible** as unique MFE | Lean: `Motif.P87V2.target_never_unique` | `results/p87_V2.tree` | `check_tree.py` | `../formal/verify_all.sh` |

## All puzzles

* **V1: 80 designable, 20 impossible, none open.**
* **V2: 98 designable, 2 impossible (#72, #87), none open.**
* **Together: 178 designable, 22 impossible, none open (200 targets).**

`results/classification.tsv` has the word or the certificate for each puzzle. Designs are Computed. Certificates other than the five Lean ones are Computed and checked by `methods/joint_motif_refuter/check_certificates.py`.

Earlier public words (`results/prior_words.tsv`): for #68, #90-V2, #99-V2 and #100-V2 none of the 22 to 27 distinct public words has a unique MFE. For the other targets with a word of this project (#16, #31, #63, #82, #50-V2, #78-V2) an earlier one exists.

## General results

* **Lean**: `Motif.exists_rival`, `never_mfe`, `never_unique`. A decision tree for a motif excludes every target that contains the motif, for all contexts and all words, with RNAfold's limit of 30.
* **Computed**: ArchiveII, 2,183 distinct pseudoknot-free structures inside the model: 507 have no design, 494 by motifs with at most 3 loops and 13 only by motifs with 4 or 5 loops. Three of the 13 are certified in Lean (`NatTRNA`, `Nat5S`, `NatSRP`).
* **Computed**: joint bounds reduce the total number of leaves from 39,654 to 3,636 on 328 motifs.

## Replay

```
tools/setup.sh          # once after a clone
tools/replay.sh         # everything except the Lean build
tools/replay.sh lean    # with the complete Lean verification
```
