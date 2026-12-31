# Design Decisions

**Author:** Pomirleanu Vlad-Andrei

1. **Finite-Drive Branching Optimum (`Theorem 1`):** Symbolic algebra revealed that pushing proofreading exit ratio $c = k_{3,R}/k_{-2,R} \to \infty$ at finite chemical drive $\gamma = e^{\Delta\mu/k_B T}$ returns the error rate to the equilibrium limit $1/d$ via reverse exit flux $k_{-3}$. `Module 1` therefore derives and verifies the exact finite stationary point $c^* = \sqrt{\gamma/d}$ and corresponding minimum error bound.
2. **Exact Separation of Live-Parsed vs Curated Ribosome Sources (`Module 2`):** Every entry records its exact `provenance` tag (`live_parsed_OA`, `live_parsed_OA_PDF`, or `published_table_curated`), primary DOI, buffer, and temperature. Live-parsed records (`Holm 2019 eLife`, `Rodnina 2023 Nat Commun`, `Holm 2023 Nature MOESM1`) are downloaded directly from NCBI BioC and Springer ESM.
3. **TCR Variable-Domain Chain Identification (`Module 5`):** Inspection of `1AO7` showed that TCR V$\alpha$ chain `D` contains only `115` residues (variable domain only), causing naive full-length thresholds (`>= 170` aa) to drop chain `D`. Chain selection was replaced by peptide-proximity filtering (`< 8.0` Å from peptide), recovering complete `alpha`/`beta` interfaces across `2BNR`, `2BNQ`, and `1AO7`.
4. **Honest Reporting of Null and Negative Tests:** `Module 3` reports the negative test of pure intercept-shift invariance on `1G4` `+CD58`/`+ICAM1` plate curves; `Module 4` reports null stem-pair rescue at `[1, 71]` and `[27, 43]` alongside strong rescue at `[6, 66]` and `[2, 70]`.
5. **Cold-Cache Compact Packaging:** Primary downloads are cached inside `.cache_data/` during `bash run.sh` execution and excluded from git so the committed study remains compact and fully reproducible.
