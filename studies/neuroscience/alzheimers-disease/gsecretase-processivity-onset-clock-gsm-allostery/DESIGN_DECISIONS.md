# Design Decisions and Audit Record

## 1. Anti-Circularity and Zero-Refit Freezing
- Cohort 1 (`Liu 2023`, `PMC9464800` `Table 1`, `n = 131` `PSEN1` variants, `120` non-zero, `11` LOD-imputed) was fitted once inside `src/module1_discovery_psen1_clock.py` and serialized to `results/module1_frozen_psen1_clock.json`.
- `src/module2_blind_human_holdouts.py` loads only the frozen JSON file; zero slopes, intercepts, or harmonization parameters were tuned on `H1` (`Petit 2022`), `H2` (`PSEN2`), `H3` (`Sun 2017`/`Pillai`), or `H4` (living human CSF).

## 2. Programmatic Input Audits Caught During Development
- **`GSE138852` gene-matrix dropout:** The filtered `GSE138852` count matrix retains `APH1A`, `APH1B`, `APP`, `NCSTN`, and `PSEN1`, but omits `PSEN2` and `PSENEN`. Consequently, `P1` stoichiometry uses `GTEx v8` `Brain_Cortex` (`0.521`) and `Brain_Hippocampus` (`0.322`) rather than misinterpreting missing matrix rows as zero expression.
- **`6IYC` engineered crosslink:** Programmatic residue checking against UniProt `P49768` caught the engineered `Q112C` disulfide mutation in `6IYC`, whereas `7D8X` Chain B (`307` residues) matched UniProt wild-type with zero mismatches.
- **`PMC9464800` `Table 3` XML `rowspan`:** Carrying forward the active diagnosis label on 6-cell rows restored exact demographic counts (`38 CN`, `25 MCI`, `16 AD`).
- **Exact `TM3` alignment:** Global Needleman-Wunsch alignment verified `3` of `6` differing residues in `PSEN1 176–181 (FFSFIY)` versus `PSEN2 182–187 (LFTYIY)` and `6` total paralog differences within `8.0 Å` of `7D8X` `GZR`.
- **Opposite physical sign in sporadic CSF (`H4`):** Mutant cells secrete less `Aβ37/Aβ42`, whereas sporadic AD CSF selectively loses aggregating `Aβ42`, raising `CSF Aβ37/Aβ42`. The sign difference is explicitly modeled and reported.
- **Boundary-clipped homologous weight:** Under the linear single-slope shift model, the `21` homologous `PSEN2`–`PSEN1` pairs hit the lower grid boundary `w = 0.01`, signaling that an additive paralog-compartment offset (not dilution alone) may contribute to the `+16.7` yr delay.

## 3. Epistemic and Packaging Standards
- Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
- Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
- Automated checks in `audit/independent_verify.py` enforce finite JSONs, zero banned words, zero forbidden labels, zero first- or second-person pronouns, offline zero-CDN HTML, valid relative links, and a `< 30 MB` directory ceiling.
