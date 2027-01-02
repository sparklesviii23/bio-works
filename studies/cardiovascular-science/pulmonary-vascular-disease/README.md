# Pulmonary Hypertension and Right Ventricular Failure

**Hemodynamics, Receptor Binding Physics, Structural Stability, Transcriptomics, Single-Nucleus Pathology, Clinical Risk Models, and Machine-Verified Proofs**

Read the **[Complete Synthesis (PDF)](manuscripts/pulmonary_hypertension_complete_synthesis.pdf)** ([LaTeX](manuscripts/pulmonary_hypertension_complete_synthesis.tex)), which consolidates the three studies below and separates empirical human and structural observations, formal mathematical bounds and falsifications, and parameterized simulations.

> **Scope note:** Nothing in this folder is medical advice or clinical dosing guidance. All analyses use mathematics, simulations, public human datasets, public crystal structures, and posted clinical trial safety tables. Laboratory binding assays, cellular perturbation experiments, and clinical cohorts remain required before clinical use.

---

## Studies and Papers

| Study | Questions Investigated | Main PDF | Formal Proofs |
| :--- | :--- | :--- | :--- |
| **[Pulmonary hemodynamics, receptor binding, blood–lung concordance, and small-RNA orientation](pulmonary-hypertension/README.md)** | How much of right-ventricular load is captured by mean pulmonary pressure versus full pulsatile waveforms? Can scale shifts reconcile 77 ligand-affinity measurements, or can rounding explain isolated pulmonary-artery force discrepancies? Do 7-gene blood scores track lung expression across 467 paired GTEx donors, do repeat six-minute walk tests improve 36-month prognosis (`n = 177`), and does reverse-complement mapping explain the `hsa-miR-550a-3p` versus `hsa-miR-550b-2-5p` assignment across all 142/142 exposed raw small-RNA intermediate JSON records? | [PH-Research.pdf](pulmonary-hypertension/output/pdf/PH-Research.pdf) (187 pp.) · [PH-Methods.pdf](pulmonary-hypertension/output/pdf/PH-Methods.pdf) | [`PH_AllProofs.lean`](pulmonary-hypertension/formal/PH_AllProofs.lean) (46 main / 70 decl.) |
| **[ActRIIA-Fc ligand selectivity, BMPR2 kinase stability, donor-disjoint RV transcriptomics, and clinical trial safety](pulmonary-hypertension-positive-frontiers/README.md)** | Which `ActRIIA-Fc` point mutations (`N84F`, `I83N`, `TYR51`, `I83N+Y51S`) alter static Baker–Hubbard H-bonds and explicit saline contacts (disclosing `500 ps` per-system legacy sampling and `7PPA` superposition uncertainty)? Does a charge-unbiased folding cycle (`3G2F`) separate destabilizing from catalytic `BMPR2` mutations? How do RV genes replicate across `3` independent bulk cohorts (`N = 214`) and donor-disjoint 4-layer pseudobulk (`GSE345645` minus `11` overlapping snRNA hearts)? What do ChEMBL potencies, `ZENITH` safety rates, and inconclusive ASPIRE landmarking (`p = 0.074, 0.356, 0.592`) show? | [ph_positive_frontiers.pdf](pulmonary-hypertension-positive-frontiers/paper/ph_positive_frontiers.pdf) | [`PositiveFrontiers.lean`](pulmonary-hypertension-positive-frontiers/formal/PositiveFrontiers.lean) (30 main / 64 decl.) |
| **[Multi-scale vascular remodeling, donor-level BMPR2 modifier analysis, sex-stratified mortality, Group 2/3 and PVOD hemodynamics, GCST007228 MR, single-nucleus EndMT, and scaffold divergence](pulmonary-hypertension-theoretical-frontiers/README.md)** | Why do vasodilators fail to reverse fibrotic vascular lesions, and how does dimensionless $\tilde{G}_{\mathrm{crit}} = 2$ (Hill $n = 2$) govern zero-load locking? What survives in `BMPR2` modifier analysis after collapsing `GSE256539` to `5 vs 11` donors, pairing `GSE79613` across `3` families, and applying $9\times 9$ $\Sigma$-adjustment (`VIF = 1.276`)? What does real two-sample MR against `GCST007228` (`11.37M` SNPs) show for `BMPR2`, `SNAP25`, `PRX`, and `TMEM38A`? How do `F102A`/`K75E` MD falsification, `2B0U` Follistatin geometry, `60,790`-nucleus `EndMT`/bioenergetics, septal shift, and 14-gene lung PCA behave? | [ph_seven_walls_and_shield.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_seven_walls_and_shield.pdf) · [ph_sixteen_open_frontiers.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_sixteen_open_frontiers.pdf) | [`PHTheoreticalLaws.lean`](pulmonary-hypertension-theoretical-frontiers/formal/PHTheoreticalLaws.lean) (9 main) · [`PHOpenFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/open_frontiers/formal/PHOpenFrontiers.lean) (13 main) · [`PHDeepFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/deep_frontiers/formal/PHDeepFrontiers.lean) (10 main) |

---

## Established Results and Bounds

1. **Small-RNA orientation resolved (142/142 exposed JSONs):** All `142/142` intermediate records in `derived/whole/` and `derived/first_check/` sum identically to `2,111,389,468` reads (`hsa-miR-550a-3p` `20,695` exact starts vs. `hsa-miR-550b-2-5p` `0`). Primary reduction holds per total reads (`p = 0.00012`), per panel reads (`p = 0.00008`), and in the later remainder (`p = 0.00004`), with no counting bias (`p = 0.352`).
2. **Real `GCST007228` two-sample MR (`11.37M` SNPs):** Whole-blood `BMPR2` IVW MR yields `OR = 0.493 [0.343, 0.710]` (`p = 1.42e-4`, `PP.H4 = 0.982`). Sporadic-PAH MR is a powered null for `SNAP25` (`OR = 1.010`, `p = 0.447`, `MDOR_80 = 1.04`) and null for `PRX` (`0.935`, `p = 0.659`) and `TMEM38A` (`1.460`, `p = 0.382`).
3. **Donor-disjoint human RV validation:** `3` independent bulk cohorts (`N = 214` RVs) give `3,593` meta `q < 0.05` genes (`OSMR`, `NOX4`, `ANGPT2`, `CA4`, `STAT3` pass single-cohort `GSE198618 q < 0.05`). Excluding the `11` overlapping snRNA donors from `GSE345645` (`n = 131` remaining RVs) gives `3,427` donor-disjoint 4-layer meta `q < 0.05` genes.
4. **Donor-level, $\Sigma$-adjusted `BMPR2` analysis (`7` independent datasets, `9` contrasts, `VIF = 1.276`):** Collapsing `GSE256539` to `5 vs 11` donors (`1.24x` inflation removed) and pairing `GSE79613` across `3` families dissolves global carrier-to-tissue enrichment (`723 vs 726.6`, `p = 0.5747`; `0` standalone `q_carriers < 0.05`). `189` genes reach Tier 1 (`p_carriers < 0.05` + indep-5 FDR, e.g. `TM7SF2`, `ITSN1`); `PDE8A` (`p_c = 0.061`) and `LTBP1` (`p_c = 0.304`) are Tier-2 multi-tissue remodeling associations with unestablished penetrance causality.
5. **`ActRIIA-Fc` multi-seed MD, 21-window FEP audit, and provenance boundaries:** Across `n = 3` independent `500 ps` seeds (`9.0 ns` total), `I83N+Y51S` reproduces an `Activin A` polar H-bond gain (`+2.00 ± 0.43`, `p = 0.011`), while single-seed `BMP10` contact loss (`−35.4`) weakens to `−12.7 ± 12.0` (`p = 0.351`) and `BMP9` stays `−9.4 ± 8.8` (`p = 0.343`). Staged 21-window `Y51S` FEP closes `TYR` electrostatics (`0.01–1.00 kcal/mol`) and `Activin A` (`−0.63`), but buried-pocket LJ/hydration hysteresis remains `+7.49` (`BMP10`) and `+3.72 kcal/mol` (`BMP9`). Static Baker–Hubbard H-bonds ($\ge 120^\circ$) are separated from `< 3.5 Å` polar pairs in `actriia_starting_structure_provenance.csv`; experimental $K_d$, folding, and clinical bleeding remain open.
6. **Dimensionless bifurcation and Lean 4 verification:** Five zero-dependency Lean 4 files contain **108 main theorems** (`195` total declarations) compiling cleanly (`0 errors, 0 sorry, 0 axioms`), certifying deductive consequences of the specified equations (including 2D Routh–Hurwitz Jacobian stability, pleiotropy bias decomposition, correlated Stouffer variance inflation, steady-state ODE non-identifiability, random-effects variance widening, and strict pulsatile hydraulic power excess). Dimensionless $\tilde{G}_{\mathrm{crit}} = 2$ (Hill $n = 2$) replaces any universal physiological reading of $0.70$.
7. **Worldwide evidence inventory, cohort overlaps, and external replication:** Logged `63` REST API queries across 8 public sources (`evidence_inventory/worldwide_dataset_and_evidence_inventory.csv`, `66` relevance-filtered rows × `17` columns; `master_gap_register.csv`, `42` gaps; `COMPREHENSIVE_SCIENTIFIC_AUDIT_AND_PI_DOSSIER.md`). Discovered two major overlaps: `GSE254617` shares `68/83` `PHBI_###` donors with `GSE117261` (leaving `80` strictly disjoint donors, where `r = +0.600` and `L2 LogReg` achieves `AUC = 0.920`), and `GSE113439` shares `22/23` exact duplicate samples with `GSE53408` (`r = 0.99917–0.99933`). Live paired human EC hemodynamic stress (`GSE303084`, `n = 72`) confirmed flow-regulation of `KLF2/KLF4/NOS3/BMPR2/SOX17/ID1/ANGPT2/EDN1` while `YAP1/WWTR1` mRNA stayed flat (`p = 0.38–0.45`). Explicit-solvent GPU MD completed for `2B0U` Follistatin (`6/6`) and `3G2F` `BMPR2` kinase variants (`5/5`, `500 ps` each).

## Falsified and Quarantined Hypotheses

- **`ActRIIA N84F`:** Rejected (`+10.5 kcal/mol` `Activin A` loss in explicit solvent).
- **`I83N BMP9` `48,400×` forward-only claim:** Retracted (hid a `9.80 kcal/mol` reverse salt-bridge trap).
- **Neutral `F102A` and charged `K75E` third-site substitutions:** Both fail in explicit moving saline (`F102A`: `−8.9` `Activin A`, `+0.4` `BMP9`; `K75E`: `+23.4` stickier `BMP9`, `100%` latch closed).
- **`BIRC3` carrier modifier candidate:** Fails cross-cohort validation (opposite sign in 6 of 9 cohorts, `q = 0.087`).
- **`HBA2` lung signal:** Flagged as probable red-blood-cell or hypoxia signal rather than a vascular modifier.
- **`GSE14323` portopulmonary claim:** Quarantined (hepatitis C cirrhosis cohort without confirmed portopulmonary hypertension).
- **Pure glycolysis surge in end-stage failing nuclei:** Reversed in 45,000+ real human nuclei (`CM −0.10`, `EC −0.12`, `FB −0.18`; global bioenergetic depression).
- **Old unadjusted 9-cohort `BMPR2` global permutation enrichment (`p = 0.0005`):** Replaced by donor-collapsed, family-paired, 7-independent-dataset / $\Sigma$-adjusted analysis (`VIF = 1.276`, `p = 0.5747`; `0` standalone `q_carriers < 0.05`).
- **`PDE8A` / `LTBP1` causal penetrance claims:** Neither reaches nominal significance in direct carrier cohorts (`p_c = 0.061, 0.304`); both represent multi-tissue PAH remodeling associations with unestablished penetrance causality.
- **Right-heart single-cohort FDR claim (original 2 cohorts):** Zero of 417 concordant right-ventricle genes pass individual-cohort `q < 0.05` in `GSE240921`/`GSE345645` alone (5 dual-organ genes pass single-cohort `q < 0.05` in the added 3rd cohort `GSE198618`).
- **ASPIRE longitudinal walk improvement:** Point estimates rise slightly, but all three landmarks (`p = 0.074, 0.356, 0.592`) include zero (inconclusive).

---

## Real Human and Structural Data Used

| Dataset / Archive | Scale | Role |
| :--- | :--- | :--- |
| Raw ENA small-RNA (`ph-audit`) | 142 complete files | Orientation check and primary permutation test |
| `GTEx v11 SuSiE` + paired Lung/Blood | `n = 467` paired donors | Fine-mapped regulatory variants, sex shifts, 14-gene PCA |
| Human heart single-nucleus RNA (`sn_*.parquet`) | `60,790` nuclei (11 hearts) | `EndMT` potential, metabolic shifts, bulk EC dilution |
| Nine PH expression cohorts | `16,006` stitched genes | Cross-cohort `BMPR2` modifier analysis |
| `GSE256539`, `GSE236251`, `GSE33463`, `GSE113439` | Vessel, PH-LHD, SSc-PAH, lung | Scar axes, Group 2 arteries, immune-clot window |
| `ZENITH` (`NCT04896008`), ASPIRE, CMR | Posted trial + survival + scans | Bleeding rates, landmarked calibration, RV coupling |
| OpenTargets v4 (`MONDO_0015924`) & ChEMBL | Live GraphQL + potency tables | Prior PAH genetics, druggability, $\mathrm{IC}_{50}$ anchors |
| RCSB PDB (`7U5P`, `7PPA`, `4FAO`, `2B0U`, `3G2F`) | High-resolution structures | Explicit-solvent MD, epitope comparison, folding cycle |

---

## Verification

```sh
# Hemodynamics, binding, blood-lung concordance, and small-RNA audit verifier
(cd pulmonary-hypertension && python3 run.py check)

# All 5 Lean 4 proof files (108 main theorems, 195 total declarations, 0 sorry, 0 axioms)
lean pulmonary-hypertension/formal/PH_AllProofs.lean
lean pulmonary-hypertension-positive-frontiers/formal/PositiveFrontiers.lean
lean pulmonary-hypertension-theoretical-frontiers/formal/PHTheoreticalLaws.lean
lean pulmonary-hypertension-theoretical-frontiers/open_frontiers/formal/PHOpenFrontiers.lean
lean pulmonary-hypertension-theoretical-frontiers/deep_frontiers/formal/PHDeepFrontiers.lean
```

## Credit and reuse

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../LICENSE) · [CC BY 4.0 for original text and figures](https://creativecommons.org/licenses/by/4.0/)

[↑ Bio Works · Study index](../../../README.md#study-index)
