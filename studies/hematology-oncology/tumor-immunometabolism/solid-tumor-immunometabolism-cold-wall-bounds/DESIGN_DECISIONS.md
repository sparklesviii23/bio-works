# Design Decisions & Candidate Dataset Audit (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope:** Theoretical modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.

- **Exclusion of `GSE93157` from 35-gene `MERI`:** Raw matrix audit showed `GSE93157` is a targeted NanoString panel missing `15/35` frozen panel genes (`LDHA`, `SLC16A3`, `SLC2A1`, `HK2`, `PFKP`, `GAPDH`, `TDO2`, `KYNU`, `AHR`, `COL1A1`, `FAP`, `POSTN`, `ACTA2`, `TOX`, `SLC16A1`). Only full-RNA-seq cohorts carrying `35/35` genes were retained.
- **Exclusion of `GSE115821` as pre-treatment validation cohort:** After collapsing longitudinal repeats to unique patients, only `6 NR / 2 R` pre-treatment patients remained (severely underpowered). Replaced by `GSE100797` (`n = 25`, `35/35` genes, PFS + OS + continuous tumor shrinkage, adoptive TIL modality).
- **`GSE165252` linear-scale detection:** Despite the GEO filename containing `vst`, the raw matrix spanned `2.66` to `3.64e7` (linear scale). Automatic `max > 100` detection applied `log2(x + 1)` before module scoring and paired `On - Pre` differential calculation.
- **`GSE176307` GEO series-matrix row-shift fix:** Certain samples omitted an intermediate `Sample_characteristics_ch1` row, causing index-based parsers to misalign `pfs`, `progressed`, `overall survival`, `alive`, and `tmb.interpretation`. Parser now splits `key: value` per cell independently of row index.
- **`GSE120575` `_T_enriched` aliquot collapse:** Post-treatment samples included separate `_T_enriched` sequencing aliquots sharing the same patient biopsy. Suffixes were collapsed to match the published `48` unique biopsies without donor duplication.
- **`eLife 44235` murine plasma lactate caveat:** Murine restraint/tail-bleed plasma lactate (`5.36 mM`) exceeds human fasting venous lactate (`1.47 mM` in `eLife 95652`), making human ccRCC TIF (`n = 46`) the primary physiological benchmark for Theorem 1.
- **Collinearity control in `GSE176307` Cox regression:** Because `MERI` subtracts `Tpex_Cytolytic`, multivariable Cox models include the strictly orthogonal `Metabolic_Barrier_z = mean(Warburg, Adenosine, Stroma)` alongside `TMB_high` and `Tpex_Cytolytic_z`.
- **Negative results retained:** Null bulk `MERI` in `GSE165252` (`AUROC = 0.546`), null multivariable `Metabolic_Barrier_z` in `GSE176307` PFS/OS Cox, and weak correlation in `GSE100797` adoptive TIL (`n = 25`) are reported unmodified.
