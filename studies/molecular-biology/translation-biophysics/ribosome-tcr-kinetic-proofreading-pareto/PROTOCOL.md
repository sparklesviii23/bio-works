# Analysis Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis. Not medical advice.

## 1. Epistemic Tiering
Every quantitative claim is tagged as `[CONDITIONAL MATH]` (symbolic identities and bounds), `[OBSERVED DATA]` (direct calculations on published empirical records), or `[EXPLORATORY SIMULATION]` (parameterized sensitivity ensembles).

## 2. Anti-Circularity & Stratification
1. Zero parameter refitting between symbolic derivations (`Module 1`) and empirical projections (`Modules 2–5`).
2. Strict temperature and buffer stratification in `Module 2` (`Ecoli_20C`, `Ecoli_37C`, `Eukaryote_80S`); pooled mixed-temperature slope is computed solely as a confounding diagnostic (`Theorem 8`).
3. Explicit separation of powered significant TCR fits (`n >= 4`, non-degenerate SE) from underpowered historical fits (`n <= 3` or degenerate `"Perfect line"`) in `Module 3`.
4. Out-of-sample 5-fold cross-validation across all `4,176` genotypes in `Module 4` comparing additive, 1D global-nonlinearity sigmoid, and sigmoid + Watson–Crick stem-pair models.
5. Automated RCSB GraphQL mutation hygiene screening before measuring cryo-EM and crystallographic contact distances in `Module 5`.

## 3. Verification Gate
`audit/independent_verify.py` exits with code `1` if any artifact contains banned overclaiming vocabulary, forbidden labels, first- or second-person prose outside math/code, non-finite JSON values, missing figures/PDF, external URLs in `interactive/explorer.html`, broken relative markdown links, or total directory size exceeding `30 MB`.
