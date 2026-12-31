# Pre-Registered Protocol: Occult Neuronal TDP-43 (LATE) and Retromer (VPS35/VPS29) Arrest Across Human Cortical Cohorts and Living CSF Proteomics

**Verification Statement:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** All analyses constitute theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

## 1. Research Question

Does a directional gene-expression signature frozen strictly on human iPSC-neuron `TARDBP` depletion — without fitting to any Alzheimer's disease (AD) or Huntington's disease (HD) brain — isolate a reproducible occult neuronal TDP-43 and retromer (`VPS35`/`VPS29`) arrest stratum across four independent human cortical transcriptomic datasets (`1,225` cortical profiles; `1,136` unique donors after Banner `caseid` deduplication) while remaining attenuated or absent in `157` HD prefrontal cortex brains after pan-neuronal/pan-synaptic residualization? Furthermore, which secreted synaptic, dense-core, lysosomal, and retromer-cargo proteins measured by open 2026 human cerebrospinal fluid (CSF) mass spectrometry remain detectable during life?

## 2. Frozen Causal Discovery Anchors (Zero AD/HD Exposure)

1. `GSE252892` (`PMC12768243`, PLoS Biology 2026): Day-7 human NGN2 iNeurons (`shControl` vs `shTDP-43`, `n = 3 vs 3`).
2. `GSE121569` (Klim et al., 2019): Human stem-cell neurons (`siScr` vs `siTDP43`, `n = 6 vs 6`).
3. `GSE122069` (Melamed et al., 2019): Human neurons (`siControl` vs `siTDP-43`, `n = 10` samples).

Weights are frozen in `results/module1_frozen_tardbp_regulon.json` before loading any AD or HD cohort.

## 3. Ground-Truth Human Positive Controls

1. `GSE126542` (Liu et al., 2019): Paired FACS-sorted human postmortem `NeuN+/TDP-43-negative` vs `NeuN+/TDP-43-positive` frontal cortical neuronal nuclei (`n = 7` paired FTD/FTD-ALS donors).
2. `PMC12768243` (`pbio.3003573.s016.xlsx`): Direct postmortem FTLD-TDP measurements of `VPS35` alternative polyadenylation (APA), `VPS35` protein, `VPS29` protein, `STMN2` cryptic exon (`STMN2-CE`), and `pTDP-43`.

## 4. Blind Multi-Region Human Holdouts & Red-Team Controls

1. `GSE33000` (PFC, `n = 624`: `310 AD`, `157 HD`, `157 Control`).
2. `GSE125583` (FG, `n = 289`: `219 AD`, `70 Control`, with `case id`, `braak.score`, `age`, `Sex`).
3. `GSE132903` (MTG, `n = 195`: `97 AD`, `98 Control`, with `age`, `sex`).
4. `GSE95587` (FG, `n = 117`: `84 AD`, `33 Control`, with `caseid`, `braak score`, `rin_score`, `post_mortem_interval`, `age`, `Sex`).

Pre-specified controls:
- **Banner deduplication:** Exact `caseid` overlap between `GSE125583` and `GSE95587` is quantified and excluded from pooled prevalence counts; the shared donors provide an independent technical-reproducibility audit (Pearson `r`, Spearman `rho`, Cohen's `kappa`).
- **Pan-neuronal/pan-synaptic residualization:** OLS removal of `RBFOX3`, `ENO2`, `MAP2`, `SNAP25`, `SYP`, `age`, and `sex` (plus `RIN`/`PMI` sensitivity in `GSE95587`).
- **Two-tier `1,000x` permutation nulls:** (a) Unrestricted matched-size random sets drawn from `400` shared background genes; (b) **neuron-enriched random sets** drawn from the top `120` background genes most correlated with pan-neuronal `N_idx`.
- **Rival mixture null:** `1-component Gaussian` vs `2-component Gaussian Mixture Model` (`Delta BIC = BIC_2 - BIC_1`) on AD donor residualized scores to separate discrete bimodality from a continuous unimodal tail.
- **Disease-specificity control:** `157` HD prefrontal cortex brains in `GSE33000`.

## 5. Living Human CSF Mass-Spectrometry Bridge & Conditional Trial Bounds

- `PMC13071172` (2026): Discovery (`n = 110`), Replication 1 (`n = 112`), and Replication 2 (`n = 78`) across `SCD/CN`, `MCI_Ab-`, `MCI_Ab+`, `AD`, `DLB`, and `FTD`.
- `PMC13846432` (2026): `n = 1,104` ADNI TMT-MS (`Table S4`), targeted SRM (`Table S5`), and SomaLogic (`Table S6`).
- **Non-circular ceiling bounds:** Partial-identification intervals `[lower, upper]` and a seeded `500`-draw `+/-35%` Monte Carlo ensemble map the observed occult arrest fraction to algebraic Phase 3 efficacy ceilings without calibrating parameters on trial outcomes.
