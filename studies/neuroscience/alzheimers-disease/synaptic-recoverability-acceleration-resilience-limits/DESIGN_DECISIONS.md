# Design Decisions Log

| # | Module | Decision | Alternatives Considered | Rationale |
| :- | :- | :- | :- | :- |
| 1 | M1 | Freeze `DLBS` weights (`results/module1_frozen_dlbs_model.json`) before evaluating `OASIS-2` Visit 3..5 | Pooling `DLBS` + `OASIS-2` or refitting on `OASIS-2` | Guarantees genuine zero-refit external validation with zero data leakage. |
| 2 | M1 | Harmonize MRI (`mean_thick`+`CortWM` vs `nWBV`) and `MMSE` via baseline healthy-control z-scores | Requiring identical FreeSurfer ROI columns | Enables cross-cohort external testing while disclosing harmonization limits transparently. |
| 3 | M1 | Stratify `OASIS-2` by `Delta_t < 1.5 yr` vs `>= 1.5 yr` | Single pooled AUROC only | Directly tests the analytical noise-floor prediction `Delta_t_crit = sqrt(2) * sigma_eps / sigma_v`. |
| 4 | M2 | Evaluate all 5 functional synaptic dimensions separately in 500 `+/-35%` MC draws | Single structural survival metric | Distinguishes physical persistence from electrical, energetic, plasticity, and partner-weight recovery. |
| 5 | M3 | Stream full `GPL10558` Illumina probe table from NCBI GEO FTP to map 6 resilience systems | Using local 30-probe subset only | Expands `GSE118553` coverage to `46` genes across 112 unique donors with `Cerebellum` as internal control. |
| 6 | M3 | Report `SEA-AD` continuous `CPS_Global_pTau` / `CPS_Global_ABeta` inside `High-ADNC` | Comparing binary `High-ADNC` labels unadjusted | Exposes pathology-load confounding rather than overclaiming binary resilience. |
| 7 | M3 | Compare discrete matched-cognition subtypes vs 1D continuous-severity rival null | Subtype labels without null model | Tests whether discrete grouping adds predictive signal beyond a single severity score. |
| 8 | M4 | Pair Fano-Shannon erasure bounds with `roy.csv` and `restoration.csv` anchors | Purely qualitative memory taxonomy | Grounds 4-state diagnostic separation in explicit information-theoretic limits. |
