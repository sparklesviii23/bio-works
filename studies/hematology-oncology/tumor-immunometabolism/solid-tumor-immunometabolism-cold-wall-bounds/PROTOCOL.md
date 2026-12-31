# Analysis Protocol (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope:** Theoretical modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.

1. **Frozen a-priori gene panel (`35` genes, zero tuning to response labels):** Defined before querying any validation cohort.
   - `Warburg_Lactate`: `LDHA`, `SLC16A3`, `SLC2A1`, `HK2`, `PFKP`, `GAPDH`, `VEGFA`
   - `Tryptophan_Kyn`: `IDO1`, `TDO2`, `KYNU`, `AHR`
   - `Adenosine_Purinergic`: `ENTPD1`, `NT5E`, `ADORA2A`
   - `Stroma_TGFB`: `TGFB1`, `COL1A1`, `COL3A1`, `FAP`, `POSTN`, `ACTA2`
   - `Exhaustion_TOX`: `TOX`, `HAVCR2`, `LAG3`, `TIGIT`
   - `Tpex_Cytolytic`: `TCF7`, `SLAMF6`, `CD8A`, `GZMB`, `PRF1`, `IFNG`, `CXCL9`, `CXCL10`
   - `PD1_PDL1_Baseline`: `PDCD1`, `CD274` (`SLC16A1` included for `MCT1` tracking)
2. **Zero-refit scoring:** Within each bulk cohort, genes are standardized row-wise (`z`-score, Theorem 10 affine invariance). `MERI = mean(Warburg, Adenosine, Stroma) - Tpex_Cytolytic`.
3. **Survival modeling:** Exact Kaplan--Meier estimator, Mantel--Cox log-rank test, and Breslow-ties Newton--Raphson Cox PH regression with orthogonal covariates (`Metabolic_Barrier_z`, `TMB_high`, `Tpex_Cytolytic_z`) to avoid algebraic collinearity.
4. **Single-cell pseudoreplication control (`GSE120575`):** Technical `_T_enriched` aliquots are collapsed back to base biopsy IDs (`48` unique biopsies). Primary inference is strictly biopsy/donor-level (`>= 10` `CD8+` T cells); cell-level statistics are displayed solely to quantify pseudoreplication inflation.
5. **Direct metabolite validation:** Absolute `uM`/`mM` LC-MS concentrations from `eLife 95652` (human ccRCC) and `eLife 44235` (murine PDAC) are evaluated directly against Theorems 1 and 2 without rescaling.
6. **Spatial validation (`GSE240531`):** Both ROI-level (`n = 112`) and scan-level (`n = 4`) statistics are reported for `Vim+FAP+` CAF stroma vs `PanCK+` tumor and `AN`/`TIM`/`TC` zones.
7. **Automated verification gate:** `audit/independent_verify.py` exits with code 1 on any banned claim term, forbidden label, first/second-person pronoun, non-finite JSON value, external URL in offline HTML, missing artifact, or broken relative link.
