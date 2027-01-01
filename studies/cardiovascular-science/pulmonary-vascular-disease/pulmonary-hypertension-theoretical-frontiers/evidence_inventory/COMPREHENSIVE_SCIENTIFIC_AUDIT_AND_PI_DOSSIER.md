# Comprehensive Scientific Audit, Evidence Inventory, and PI Dossier

**Project:** Pulmonary Hypertension Computational and Formal Analysis Program  
**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Complete non-wet-lab audit, methodological remediation, worldwide public-evidence search, external cohort replication, formal verification, and preparation for institutional PI review.  
**Tone and epistemic standard:** Impersonal, evidence-linked, ASD-STE100 humble scientific reporting. Every numerical result links directly to its generated CSV, figure, or Lean 4 source file inside this repository.

---

## 1. Successfully Resolved Issues (23 of 42 Master Gaps)

- **Small-RNA intermediate reproducibility (`G-SMRNA-JSON`):** All `142/142` `derived/whole/*.json` and `142/142` `derived/first_check/*.json` files are exposed and sum-verified (`2,111,389,468` total reads; `68,509,749` initial partial reads; `20,695` `miR-550a` exact starts vs `0` `miR-550b` alternative exact starts).
- **Non-independent Stouffer pooling (`G-BMPR2-INDEP`):** Replaced naive 9-contrast Stouffer pooling with `7` strictly independent datasets (`Z_indep_7`), a `9x9` covariance-adjusted statistic (`Z_cov_9`, `VIF = 1.276`), and DerSimonian-Laird random-effects meta-analysis (`Q`, Higgins' `I^2`, `tau^2_DL`, `Z_RE`, `p_RE`, and Leave-One-Dataset-Out sensitivity) in `results/external_meta_heterogeneity_and_lodo.csv`.
- **Two major hidden cohort overlaps (`G-COHORT-OV`):**
  1. `GSE254617` (`n=148` PHBI lung RNA-seq, PMID 39958970) shares **`68` exact `PHBI_###` donor IDs (`81.9%`)** with `GSE117261` (`n=83`), leaving **`80` strictly disjoint new PHBI donors**.
  2. `GSE113439` (`n=26`, Western Univ.) and `GSE53408` (`n=23`, UHN Toronto) share **`22/23` exact duplicate samples** (`11/11` controls + `11/12` PAH; sample-level Pearson **`r = 0.99917-0.99933`**).
- **GeoMx ROI, family, and snRNA pseudoreplication (`G-ROI-PSEUDO`, `G-FAM-PAIR`, `G-SNRNA-PSEUDO`, `G-RV-DISJOINT`):** Collapsed `GSE256539` (`220` ROIs -> `16` donors: `11` IPAH, `5` Ctrl), paired `GSE79613` at family level (`df=2`), applied donor-level Welch/Mann-Whitney/trend/`MixedLM` on `11` snRNA hearts, and excluded the `11` overlapping snRNA hearts (`P01343-P01697`) from `GSE345645` (`n=131` remaining) in the 4-layer RV meta-analysis (`3,427` genes at `q < 0.05`).
- **Quarantined wrong-disease dataset (`G-GSE14323`):** Decoupled HCV cirrhosis `GSE14323` from the 4-organ BMP9 rescue model and replaced it with published human portopulmonary hypertension (PoPH) plasma BMP9 reduction (`-43%`, `p = 0.006`; Rochon et al. 2020, PMID 32312062).
- **Structural H-bond and cystine-knot alignment fixes (`G-ACTRIIA-HB`, `G-2B0U-KNOT`):** Distinguished distance-only `N/O` pairs from Baker-Hubbard (`>= 120 deg`) H-bonds (`BMP10_7PPA`: `7 -> 0`; `ActA_7U5P`: `6 -> 1`; `BMP9_4FAO`: `4 -> 2`), and fixed the `2B0U` Follistatin alignment using the deduplicated last `7` conserved cystine-knot cysteines (Kabsch RMSD `5.1-5.7 A -> 1.315 A` BMP10 / `1.330 A` BMP9).
- **Explicit-solvent GPU MD (`G-B4-FS-MD`, `G-B5-BMPR2-MD`):** Completed `6/6` Follistatin `2B0U` explicit-solvent runs (`B4`) and `5/5` `BMPR2` `3G2F` kinase variant runs (`B5`, `500 ps` each).
- **Mathematical scaling, identifiability, Sobol UQ, and 1D Womersley hemodynamics (`G-BIFURC-GCRIT`, `G-ODE-IDENT`, `G-SOBOL-UQ`, `G-WOMERSLEY`):** Proved dimensionless `G_crit/K_h = 2.0000` (`n=2`), steady-state FIM rank deficiency (`3/5`, `cond = 2.31e20`), Saltelli/Sobol (`N=4,096`, `+/-50%`), and 15-generation 1D pulsatile Womersley oscillatory power (`13.3%-17.2%` of total RV hydraulic power).
- **Formal verification (`G-LEAN-SCOPE`):** Added Epistemic Scope headers across all `5` Lean 4 files and added `3` new theorems (`ode_steady_state_scale_nonidentifiability`, `random_effects_heterogeneity_widens_variance`, `pulsatile_power_strictly_exceeds_steady_mean_power`), totaling **`108` main theorems / `195` total declarations**, `0` errors, `0` `sorry`, `0` axioms under Lean `4.36.0`.
- **Reproducibility & governance (`G-HARDCODE`, `G-WORLD-INV`, `G-CLINGEN`, `G-EXT-REP`, `G-W2-PROBE`, `G-MR-GWAS`):** Zero hardcoded user paths in active scripts, `63` logged REST API queries, `66`-row filtered 17-column evidence inventory, `42`-gap master register, ClinGen PH VCEP `BMPR2` v2.0.0 specification parsed, and full `11.37M`-SNP `GCST007228` MR/colocalization completed.

## 2. Newly Discovered Issues During This Audit

1. **`GSE113439` vs `GSE53408` near-identical duplication:** `22/23` samples match at `r = 0.99917-0.99933` (`11/11` Ctrl + `11/12` PAH).
2. **`GSE254617` vs `GSE117261` PHBI overlap:** `68/83` (`81.9%`) donors share identical `PHBI_###` IDs.
3. **`TYR51` backbone-only crystal contacts:** In both `BMP10_7PPA` and `BMP9_4FAO`, direct `< 4.5 A` contacts from `ActRIIA` `TYR51` arise predominantly from the **main-chain backbone** (`bb=9.4/6.1` vs `sc<4.5A=0.7/0.3` across `50x` pose perturbations; phenolic ring sits at `< 6.5 A` second shell).
4. **`2B0U` 9-Cys alignment offset:** Two extra N-terminal cysteines (`4, 11`) plus a `7PPA` altloc duplicate at `Cys388` previously inflated Kabsch RMSD to `5.1-5.7 A`.
5. **`w2_2` NanoString probe-ID bug:** `GSE256539_matrix_raw.txt.gz` uses `RTS0020877`-style probe IDs rather than HGNC symbols, producing silent `NaN` columns when joined on gene names; resolved via standalone `w2_2a_dual_organ_DONOR_LEVEL_AUDIT.csv` (`4/15` dual-organ genes survive donor `p < 0.05`).
6. **`w3_3a` cross-platform LOSO sign reversal:** Naive `min(|t|)` top-30 selection across heterogeneous platforms yielded `AUC = 0.085-0.489` due to near-zero/negative rank-norm `t`-stat correlations and Winner's Curse.
7. **`GSE240941` HTTP 404:** GEO esummary lists `n=107`, but the FTP series matrix returned HTTP 404.
8. **Zenodo keyword noise:** Automated `OR "cohort"/"dataset"` queries returned non-PH records (e.g., Queensland bushfires/ED metrics); strictly filtered by PH-specific title regex in the curated inventory (`22` genuine PH Zenodo records retained).

## 3. New Datasets and Evidence Sources Identified

- `reproducible_search_log.csv`: `63` queries across Zenodo, GEO, BioStudies, DataCite, Figshare, ClinicalTrials.gov, Europe PMC, and OpenAlex.
- Raw API harvests: `336` Zenodo records (`103` tabular/omics), `144` GEO/BioStudies candidates, `51` DataCite/Figshare items, `29` posted-result clinical trials, `39` Europe PMC quantitative anchors.
- Curated, relevance-filtered `worldwide_dataset_and_evidence_inventory.csv`: `66` entries across `17` standardized columns.
- Key newly downloaded & analyzed public human datasets: `GSE254617` (`80` strictly disjoint PHBI donors + `PVOD` subset), `GSE303084` (`n=72` paired live human EC hemodynamic stress), `GSE53408` (`n=23`, overlap audited), `GSE131793` (`n=20` PBMC tissue-boundary control), `clingen_ph_GN125_2.0.0.json` (Zenodo `21434642`, approved `2026-01-30`).
- Key metadata-audited (pending local probe annotation): `GSE130391` (`n=22` CTEPH/IPAH/Ctrl PA, GPL570), `GSE48149` (`n=53` SSc/IPF/IPAH/NL lung, GPL16221).

## 4. Analyses Performed and Key Results

- **DerSimonian-Laird random effects (`external_meta_heterogeneity_and_lodo.csv`):** Low/moderate heterogeneity preserved `SNAP25` (`I^2=0%`, `Z_RE=-5.44`, `p=5.3e-8`), `PDE8A` (`I^2=33.3%`, `Z_RE=-4.95`, `p=7.5e-7`), `TM7SF2` (`I^2=34.6%`, `Z_RE=+3.79`, `p=1.5e-4`), `TARS2` (`I^2=31.3%`), `S100A6` (`I^2=41.7%`). High heterogeneity attenuated `PRX` (`I^2=78%`, `p=0.079`), `CA4` (`I^2=81%`, `p=0.065`), `BIRC3` (`I^2=79%`, `p=0.20`), `SOX17` (`I^2=75%`, `p=0.51`), `ACVRL1` (`I^2=81%`, `p=0.98`).
- **Disjoint `GSE254617` (`n=80`) replication (`external_disjoint_cohort_replication.csv`, shield-oriented `Healthy > PAH`):** Replicated strongly (`adj_p < 0.05` & same disease sign): `ASPN` (pos control, `2.3e-14`), `ANGPT2` (`8.6e-9`), `SNAP25` (`4.3e-7`), `LTBP1` (`1.0e-5`, `PVOD p=0.006`), `TMEM38A` (`4.6e-5`), `EDN1` (`6.0e-5`), `NOX4` (`3.2e-4`), `PRX` (`6.7e-4`), `ITSN1` (`1.1e-3`, `PVOD p=0.0049`), `CA4` (`0.014`, `PVOD p=0.012`), `PDE8A` (`0.024`, `PVOD p=9.0e-6`), `TM7SF2` (`0.037`). Failed: `FUZ` (`0.99`), `TARS2` (`0.18`), `BIRC3` (`0.39`), `BMPR2` (`0.24`), `SOX17` (`0.73`), `OSMR` (`0.97`).
- **Zero-overlap OOS lung signature AUC (`external_lung_signature_oos_auc.csv`):** Trained strictly on `GSE117261` (`n=83`): `GSE254617_Disjoint80` reached `0.920` (`L2 LogReg`) / `0.834` (`w3_3b` consensus) vs `0.602` (`old7`). PBMC blood negative control (`GSE131793`) failed (`0.190-0.590`).
- **Live human EC hemodynamic stress (`gse303084_ec_hemodynamic_mechanotransduction.csv`, `n=9` paired donors):** `HFLP vs Static` strongly activated `KLF2` (`+1.72`, `p=1.5e-6`), `KLF4` (`+3.06`, `p=5.3e-10`), `NOS3` (`+1.69`, `p=1.1e-7`), `BMPR2` (`+1.15`, `p=1.2e-4`), `SOX17` (`+1.32`, `p=2.6e-4`), `ID1` (`+1.44`, `p=6.1e-5`), `PDE8A` (`+0.72`, `p=4.5e-5`), and suppressed `TM7SF2` (`-1.51`, `p=8.2e-7`) & `FUZ` (`-0.79`, `p=1.2e-5`); `HFLP vs LFHP` suppressed `ANGPT2` (`-1.34`, `p=3.6e-3`) & `ENG` (`-0.42`, `p=2.2e-4`), while **`YAP1` (`p=0.38`) & `WWTR1` (`p=0.45`) mRNA stayed flat**.
- **Structural validation (`v1_*`):** SPR benchmark (`5` ActRIIA complexes): `r=+0.187 (p=0.764)`, `rho=-0.100 (p=0.873)`. `50x` pose perturbation: `Activin A` `TYR51` `96%` zero-contact (`6.25 A`); `BMP10`/`BMP9` backbone-mediated (`bb=9.4/6.1`). `2B0U` Follistatin ND redesign targets (`RMSD 1.315/1.330 A`): `VAL15`, `GLN14`, `LEU16`, `ARG6`, `LYS18`, `MET50`.
- **ODE identifiability, Sobol UQ, trial MLE (`v2_*`):** Steady-state FIM `rank=3/5`, `cond=2.31e20`; dynamic `E(t)` `cond=2.92e6`. Sobol `N=4,096`: sequential > single `95.3%`, sequential > simultaneous `0.4%`. `ZENITH` MLE ORs: epistaxis `11.06 [4.36, 28.10]`, telangiectasia `9.51 [2.73, 33.18]`, elevated Hgb `9.94 [1.23, 80.24]`.
- **1D Womersley vs 0D steady & ASPIRE baselines (`v3_*`):** Oscillatory power `13.3%-17.2%` across healthy -> end-stage PAH (`505.3` steady + `77.4` osc mW at `9.10 WU`). ASPIRE 24m test (`n=294`, `35` ev): `Age+Sex 0.723`, `Full 0.740`, `6MWD 0.665`, `WHO-FC 0.524`.
- **Human `BMPR2` penetrance curve (`v4_*`):** Weibull cure-fraction fit (`Larkin 2012` + `Evans 2016`): female `pi=0.414`, male `pi=0.138`, `lambda=40.3 yr`, `k=2.66` (`3.00x` sex ratio).
- **Explicit-solvent GPU MD (`B4` & `B5`):** `B4` Follistatin core favors Activin A (`-117.5 kcal/mol`) over BMP10 (`-94.9`) & BMP9 (`-93.2`, COM drift `+0.81 A`). `B5` `BMPR2` separates `R491W` (`Arg491-Glu386 8.05 A, 0%`), `K230E` (`Lys230-Glu243 4.61 A, 25%`), `C347Y` (`wat347 0.50->1.05`), and `R332Q` (both bridges intact).

## 5. Key Before-and-After Numerical Comparisons

| Metric | Before Audit | After Audit | Change / Interpretation |
|---|---:|---:|---|
| `BMPR2` global concordance permutation `p` | `0.0005` | `0.5747` | **Dissolved** after donor/family/independence fixes |
| `GSE256539` replicate count | `36/39/37` ROIs | `5/11` donors | `1.24x` median `|Z|` inflation removed |
| Dual-organ `GSE256539` survival (`p<0.05`) | `15` candidate genes | `4/15` donor-level | `ATP5MG`, `AAMDC`, `VEGFA`, `SLC6A6` survive |
| `EC KLF2-YAP/TAZ` snRNA correlation | `p = 0.0266` (pooled) | `p = 0.7046` (donor) | **Null** at donor level (`mean_rho=+0.005`) |
| `CM` Warburg/bioenergetic shift (`snRNA`) | `p = 4.4e-105` | `p = 0.4384` (donor) | **Null** at donor level (`MixedLM p=0.451`) |
| `FB` EndMT/shift (`snRNA`) | `p = 4.1e-156` | `p = 0.0226` (`MixedLM 0.0020`) | **Survives** donor-level testing |
| `2B0U` 7-Cys-knot Kabsch RMSD | `5.1-5.7 A` | `1.315 / 1.330 A` | Fixed extra N-term Cys & altloc duplicate |
| `ActRIIA` `BMP10` H-bond count | `7` (dist-only) | `0` (Baker-Hubbard `>=120 deg`) | Static pairs != strict H-bonds |
| `w3_3` LOSO vs disjoint `GSE254617` AUC | `0.280` (`min|t|` LOSO) | `0.834` / `0.920` (disjoint `n=80`) | Naive `min|t|` failed; L2 LogReg generalized |
| Lean 4 verified main theorems | `105` | `108` (`195` total) | `+3` new non-trivial theorems (`0` errors/`sorry`) |
| Exposed small-RNA whole-file JSONs | `114/142` | `142/142` | Complete sum-verified provenance |

## 6. Findings That Became Stronger
- `SNAP25`, `PDE8A`, `LTBP1`, `ANGPT2`, `ITSN1`, `TMEM38A`, `CA4`, `PRX`, `TM7SF2`, `NOX4`, and `ASPN` replicated in **80 strictly disjoint** `GSE254617` human lungs (`r=+0.600` cross-platform concordance with `GSE117261`).
- `FB` transcriptional remodeling survived strict donor-level and `MixedLM` tests (`p=0.0020`).
- `GSE303084` live paired human EC shear/pressure strongly confirmed flow-regulation of `KLF2`, `KLF4`, `NOS3`, `BMPR2`, `SOX17`, `ID1`, `ANGPT2`, and `EDN1`.
- `B4` Follistatin and `B5` `BMPR2` explicit-solvent MD separated ligand selectivity and mutation classes cleanly at atomistic resolution.
- `142/142` small-RNA provenance is now completely exposed and verified.

## 7. Findings That Became Weaker
- `PDE8A` & `LTBP1` are **remodeling associations**, NOT established causal `BMPR2` penetrance modifiers (`carrier p_c = 0.061 / 0.304`).
- `S100A6` was borderline in disjoint `GSE254617` (`adj_p = 0.061`); `EC` snRNA bioenergetics became borderline (`Welch p=0.125`, `MixedLM p=0.044`).
- `PRX`, `CA4`, `BIRC3`, `SOX17`, and `ACVRL1` suffered high cross-cohort heterogeneity (`I^2 = 75%-81%`).
- `ASPIRE` longitudinal 6MWD improvements over baseline remain inconclusive (`p = 0.074-0.592`); `Age+Sex` (`0.723`) accounts for most 24-month discrimination.
- `TYR51` `< 4.5 A` crystal contacts are backbone-mediated rather than phenolic side-chain contacts.

## 8. Findings That Were Invalidated or Contradicted (5 Gaps)
1. Global `BMPR2` carrier-to-tissue concordance enrichment (`p = 0.0005 -> 0.5747`).
2. Causal penetrance-modifier claims for `PDE8A` and `LTBP1`.
3. Pooled `EC KLF2-YAP/TAZ` mRNA correlation (`p = 0.7046` at donor level; confirmed mRNA-flat in live `GSE303084`).
4. Static heavy-atom contact counts predicting experimental ActRIIA SPR `K_D` (`r = +0.187, p = 0.764`).
5. `w3_3a` naive `min(|t|)` cross-platform LOSO selection rule (`AUC = 0.085-0.489`).

## 9. Remaining Statistical and Methodological Limitations
- Low carrier power (`80%` MDES `d = 1.62-2.14` across only 3 iPSC families + small B-cell set).
- Cross-sectional human lung/RV tissue cannot separate causal drivers from end-stage remodeling.
- `PVOD` subset in `GSE254617` is tiny (`n=3` disjoint / `n=6` total).
- European ancestry predominance in `GCST007228`.
- `GSE130391` (`GPL570`) and `GSE48149` (`GPL16221`) lack locally cached probe annotation maps.

## 10. Remaining Theoretical and Computational Limitations
- ODE kinetic rates are non-identifiable from cross-sectional steady states (`FIM rank 3/5`, `cond 2.31e20`).
- `B4`/`B5` explicit-solvent runs span `400-500 ps` single trajectories per system (adequate for local salt-bridge/water geometry, insufficient for full unfolding or converged binding `dG`).
- `MM-GBSA` is an enthalpy proxy lacking conformational entropy and explicit-solvent displacement free energy.
- 1D Womersley tree lacks patient-specific 3D CT/FSI arterial geometry.

## 11. Inaccessible / Controlled-Access Datasets (`controlled_access_pi_dossier.csv`)
- **PVDOMICS** (BioLINCC/NSRR): ~1,200 Groups 1-5 PH longitudinal RHC/CMR/multi-omics.
- **US PAH Biobank** (`pahbiobank.org`): >2,800 patients + relatives WES/WGS/pedigrees.
- **dbGaP `phs000998`**: primary PAEC RNA-seq in PAH vs Ctrl.
- **EGA `EGAD00001003423`**: >1,000 UK PAH/PVOD WGS cases.
- **UK Biobank**: ~500,000 cohort (~100,000 CMR) for preclinical/Group 2-3 PH.
- **Vivli / YODA**: patient-level Phase 2/3 trial IPD for bleeding risk & longitudinal RHC calibration.

## 12. Unsuccessful Searches and Computational Attempts
- `GSE240941` returned HTTP 404 on NCBI GEO FTP despite esummary metadata (`n=107`).
- Three of six complex Lucene DataCite API queries returned HTTP errors (logged in `reproducible_search_log.csv`).
- Zenodo `OR "cohort"/"dataset"` queries produced substantial off-topic noise (filtered strictly by PH title regex).
- `GSE131793` PBMC blood negative control failed to generalize lung signatures (`AUC = 0.190-0.590`).
- `GPL570`/`GPL16221` annotation files were not available offline for `GSE130391`/`GSE48149`.

## 13. Questions Unresolvable with Currently Available Public Evidence
1. True causal human modifiers of incomplete `BMPR2` penetrance.
2. Whether `I83N+Y51S` folds properly, preserves Activin A affinity, weakens BMP10/BMP9, and reduces human epistaxis/telangiectasia.
3. Empirical human values of remodeling feedback threshold `K_h` and Hill cooperativity `n`.
4. Whether any blood-only biomarker reliably detects preclinical PAH or separates PVOD before catheterization.
5. Disease-modifying therapies for Group 2 (HFpEF-PH) and Group 3 (ILD/COPD-PH).

## 14. Outstanding Computational Work Requiring Additional Resources
- **`B3` (live GPU run active in separate session):** `21`-window bidirectional `Y51S` FEP/BAR + multi-seed `500 ps` MD replicates (`PID 78728`, est. ~2.5-3.5 hr total). Integrate CSV/PNG cleanly once completed.
- Multi-microsecond enhanced-sampling MD (GaMD/Umbrella/REST2) for `BMPR2` `C347Y`/`R491W` unfolding and `ActRIIA`/`Follistatin` unbinding PMFs.
- Patient-specific 3D CFD/FSI once CT/CMR geometries are obtained.

## 15. Action Items for Discussion with PI
1. Submit institutional access applications in priority order: **US PAH Biobank** (penetrance/modifiers), **PVDOMICS** (Groups 2/3, longitudinal RHC/CMR), **EGA `EGAD00001003423`** (WGS/PVOD), and **Vivli/YODA** (trial IPD bleeding risk).
2. Decide wet-lab budget for **ActRIIA-Fc `I83N+Y51S`** and **Follistatin ND** panel (`VAL15`, `GLN14`, `LEU16`): DSF stability + SPR/BLI against Activin A/B, GDF11, BMP9, BMP10 (~$10k-$25k pilot).
3. Plan orthogonal `YAP/TAZ` nuclear translocation imaging/ChIP assay in flow-stressed `BMPR2`-mutant vs WT PAECs (since mRNA is flat).
4. Evaluate splitting publication portfolio into **focused standalone manuscripts** (starting with the `142/142` small-RNA annotation paper, theoretical bifurcation/identifiability paper, and forensic GEO overlap/replication paper).

## 16. Prioritized Roadmap for Remaining Dependencies
1. **Immediate (no new grant):** Wait for `B3` GPU FEP/MD completion; submit **Manuscript 1** (small-RNA orientation, `142/142` verified JSONs) and **Manuscript 2** (bifurcation, FIM identifiability, Sobol UQ, Womersley, Lean 4 proofs).
2. **Short-term (3-6 mo):** Acquire US PAH Biobank + PVDOMICS + EGA controlled access; validate `BMPR2` modifiers, `PVOD` (`EIF2AK4`), and Group 2/3 phenotypes.
3. **Medium-term (6-12 mo):** Wet-lab DSF/SPR for `I83N+Y51S` and Follistatin ND variants; RT-qPCR/Northern check on `miR-550a`; functional siRNA/CRISPR screen for `TM7SF2`, `PDE8A`, `LTBP1`, and `SNAP25`.
4. **Long-term (1-3 yr):** Prospective multicenter longitudinal cohort with matched blood proteomics, CMR, and right-heart catheterization.

## 17. Honest Assessment of Scientific Maturity and Publication Readiness

| Component | Maturity | Publication Readiness |
|---|---|---|
| Small-RNA `miR-550a/b` orientation (`142/142` JSONs) | High (empirical, reproducible) | **Closest to submission** (needs wet-lab confirmation note) |
| Theoretical bifurcation, FIM identifiability, Sobol UQ, Womersley & Lean 4 (`108` main) | High (exact math & verified algebra) | **Ready as theoretical/methods paper** (no clinical threshold claim) |
| Forensic GEO overlap (`GSE254617`/`117261`, `GSE113439`/`53408`) + disjoint replication | High (high-impact meta-science) | **Strong independent methods/replication paper** |
| ASPIRE landmark & clinical baseline negative/modest results | Moderate-High | **Ready as honest negative/incremental-utility note** |
| RV multi-cohort donor-disjoint transcriptomics (`B2` + `snRNA` MixedLM) | Moderate | **Requires careful framing** (associational, FB > EC > CM) |
| `BMPR2` incomplete penetrance modifiers | Low-Moderate (global enrichment dissolved) | **Not ready for causal claim** (associations only; needs Biobank) |
| Engineered `ActRIIA-Fc` (`I83N+Y51S`) & Follistatin ND variants | Low (in silico hypotheses) | **Not ready as therapeutic claim** (requires `B3` + DSF/SPR) |
