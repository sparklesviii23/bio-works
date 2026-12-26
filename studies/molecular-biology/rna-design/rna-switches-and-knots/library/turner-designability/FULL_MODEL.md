# The Full Turner 2004 model

**Pomirleanu Vlad-Andrei** · December 2026

Exact integers in dcal/mol (0.01 kcal/mol) at 37 °C. Lean: `formal/FullTurner/Model.lean`, `Params.lean`. C++: `tools/full_turner.hpp`.

## Provenance

* Tables: `data/vienna/rna_turner2004.par`, the official ViennaRNA file (GitHub tag v2.8.0), with checksum in `data/vienna/SHA256SUMS`. The file of v2.7.0 differs only in section names.
* `tools/gen_full_tables.py` writes the Lean tables. `tools/check_full_params.py` decodes them again and compares all 12,849 entries with the file.
* Rules: ViennaRNA 2.8.0, `vrna_E_hairpin`, `E_IntLoop`, `vrna_E_multibranch_stem`, `vrna_E_exterior_stem`.

## Conventions

* **Dangles: `-d2`**, the default of RNAfold (`full`). Every helix in a multiloop or in the exterior loop gets the mismatch of its two neighbours, paired or not; at an end of the word the single dangling end is used. The convention `-d0` is available as `full0` in Lean and `-d0` in C++. All theorems about `P`, `UniqueMFE` and `Designable` use `-d2`.
* Pairs AU, UA, CG, GC, GU, UG; at least three sites in a hairpin loop; no pseudoknots.
* Hairpins: initiation, terminal mismatch, 22 special loops (total energy); loops of three sites have the AU/GU penalty and no mismatch.
* Bulges: one site keeps the stack; longer bulges have the AU/GU penalty at both ends.
* Internal loops: complete tables for 1×1, 1×2, 2×2; otherwise initiation + min(300, 60·|a−b|) + mismatches (separate tables for 1×n and 2×3).
* Multiloops: 930 for the loop, −90 for each helix (the closing one included), 0 for each unpaired site.
* Beyond 30 sites: `⌊⌊1869·log₂(l/30)⌋/25⌋`, equal to ViennaRNA's `(int)(107.856·ln(l/30))` for 31 ≤ l ≤ 5198.
* No limit for interior loops. RNAfold does not consider interior loops with more than 30 unpaired sites; this can matter only for words with at least 38 sites.
* RT = 310.15 · 1.98717 / 10 = 61.63207755 dcal/mol.

## Cross-checks (`data/full_crosscheck_log.txt`)

* RNAfold is not installed on this machine. The engine was compared with the reference outputs of the ViennaRNA test suite (50 words of 100 nt): all MFE energies for `-d0` and `-d2`, all ensemble free energies and all MFE frequencies of `RNAfold -p` agree to the printed digits.
* For the `-p` comparison two details of RNAfold are switched on that are not part of the model: an untruncated logarithm for hairpins beyond 30 sites, and smoothing of dangling ends with energy 0. Without them `RNAfold -p` can differ from the model in the third digit of a probability.
* Dynamic programs against enumeration of all structures, n = 8..16, 3,600 words for each convention: no mismatch in MFE, gap, Z, P and ensemble defect; largest deviation below 1e-12.
* `tools/full_model.py` is a second implementation in Python. Its energies enter the certificates, which the Lean kernel checks against the Lean definition.
