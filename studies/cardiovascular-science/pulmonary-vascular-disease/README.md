# Pulmonary Hypertension and Right Ventricular Failure

**Hemodynamics, Receptor Binding Physics, Structural Stability, Transcriptomics, Single-Nucleus Pathology, Clinical Risk Models, and Machine-Verified Proofs**

Read the **[Complete Synthesis (PDF)](manuscripts/pulmonary_hypertension_complete_synthesis.pdf)** ([LaTeX](manuscripts/pulmonary_hypertension_complete_synthesis.tex)), which consolidates the three studies below and separates empirical human and structural observations, formal mathematical bounds and falsifications, and parameterized simulations.

> **Scope note:** Nothing in this folder is medical advice or clinical dosing guidance. All analyses use mathematics, simulations, public human datasets, public crystal structures, and posted clinical trial safety tables. Laboratory binding assays, cellular perturbation experiments, and clinical cohorts remain required before clinical use.

---

## Studies and Papers

| Study | Questions Investigated | Main PDF | Formal Proofs |
| :--- | :--- | :--- | :--- |
| **[Pulmonary hemodynamics, receptor competition, blood–lung concordance, and small-RNA orientation](pulmonary-hypertension/README.md)** | How much of right-ventricular load is captured by mean pulmonary pressure versus full pulsatile waveforms? Can scale shifts reconcile 77 ligand-affinity measurements, or can rounding explain isolated pulmonary-artery force discrepancies? Do 7-gene blood scores track lung expression across 467 paired GTEx donors, do repeat six-minute walk tests improve 36-month prognosis (`n = 177`), and does reverse-complement mapping explain the `hsa-miR-550a-3p` versus `hsa-miR-550b-2-5p` assignment across all 142 raw small-RNA files? | [PH-Research.pdf](pulmonary-hypertension/output/pdf/PH-Research.pdf) · [PH-Methods.pdf](pulmonary-hypertension/output/pdf/PH-Methods.pdf) | [`PH_AllProofs.lean`](pulmonary-hypertension/formal/PH_AllProofs.lean) (46 main theorems) |
| **[ActRIIA-Fc ligand selectivity, BMPR2 kinase stability, right-ventricular transcriptomics, and clinical trial safety](pulmonary-hypertension-positive-frontiers/README.md)** | Which `ActRIIA-Fc` point mutations (`N84F`, `I83N`, `TYR51`, `I83N+Y51S`) preserve `Activin A` binding while weakening `BMP10` and `BMP9` contacts in explicit saline molecular dynamics? Does a charge-unbiased folding cycle (`3G2F`) separate destabilizing from catalytic `BMPR2` mutations? Which right-ventricular failure genes replicate across two human cohorts under meta-analysis versus single-cohort false-discovery control, what are ChEMBL human target potencies and posted `ZENITH` bleeding rates, and do landmarked walk updates improve ASPIRE survival calibration? | [ph_positive_frontiers.pdf](pulmonary-hypertension-positive-frontiers/paper/ph_positive_frontiers.pdf) | [`PositiveFrontiers.lean`](pulmonary-hypertension-positive-frontiers/formal/PositiveFrontiers.lean) (26 main theorems) |
| **[Multi-scale vascular remodeling, incomplete BMPR2 penetrance, sex-stratified mortality, Group 2/3 and PVOD hemodynamics, single-nucleus EndMT, and scaffold divergence](pulmonary-hypertension-theoretical-frontiers/README.md)** | Why do vasodilators fail to reverse fibrotic vascular lesions, and what bifurcation threshold locks scar–epigenetic state at zero load? Which of 16,006 human genes replicate across nine cohorts and carry fine-mapped `GTEx v11 SuSiE` regulatory variants (`TMEM38A`, `SNAP25`, `PRX`)? Why do `F102A` and `K75E` fail to disrupt `BMP9` on `ActRIIA` while the `2B0U` Follistatin wrist epitope lowers sequence identity? Why do pressure-matched right ventricles diverge in survival, why do systemic vasodilators worsen Group 2/3 PH and `PVOD` capillary pressure, why do IV fluid boluses precipitate septal-shift shock, how do capillary pruning, Y-fork shear, `EndMT`, and nuclear bioenergetics (`60,790` nuclei) behave, and do 14 PH genes form one pathway or orthogonal subtypes? | [ph_seven_walls_and_shield.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_seven_walls_and_shield.pdf) · [ph_sixteen_open_frontiers.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_sixteen_open_frontiers.pdf) | [`PHTheoreticalLaws.lean`](pulmonary-hypertension-theoretical-frontiers/formal/PHTheoreticalLaws.lean) (7) · [`PHOpenFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/open_frontiers/formal/PHOpenFrontiers.lean) (8) · [`PHDeepFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/deep_frontiers/formal/PHDeepFrontiers.lean) (8) |

---

## Established Results and Bounds

1. **Small-RNA orientation resolved (142/142 files):** `hsa-miR-550a-3p` matches 20,695 exact starts (`A22_start`) while `hsa-miR-550b-2-5p` matches zero (`B22_start`). Primary reduction holds per total reads (`p = 0.00012`), per panel reads (`p = 0.00008`), and in the later remainder (`p = 0.00004`), with no systematic counting bias (`p = 0.352`).
2. **`ActRIIA-Fc` explicit-solvent selectivity:** Charge-neutral `TYR51` forms zero contacts with `Activin A` (`6.15 Å`), 9 with `BMP10`, and 6 with `BMP9`. Across 4.5 ns of unperturbed water-box MD, `I83N+Y51S` gains `+9.3` `Activin A` contacts while dropping `35.4` `BMP10` contacts (`−17%`) and `2.7` polar H-bonds (`−33%`).
3. **Alternative scaffold geometry (`2B0U` Follistatin):** `BMP9` shares 77.8% of `Activin A`'s `ActRIIA` residues (`cosine = 0.900`) versus 66.7% for `BMP10`. The non-overlapping Follistatin wrist face spans 32 residues (vs. 18 on `ActRIIA`) with 31.2% sequence identity to both `BMP9` and `BMP10`.
4. **Nine-cohort `BMPR2` incomplete penetrance modifier analysis (`16,006` genes, `p = 0.0005`):** `PDE8A` and `LTBP1` rise in affected samples in 9 of 9 cohorts (`PDE8A` links to dipyridamole, pentoxifylline, and flavoxate). `TMEM38A`, `SNAP25`, and `PRX` carry fine-mapped `GTEx v11 SuSiE` regulatory variants (`PIP 0.87–1.00`) and represent previously unassociated PAH loci (`0.000` prior OpenTargets PAH score).
5. **Mechanical and physiological bounds:** Zero-load scar–epigenetic locking (`G > 0.70`), Starling `PVOD` capillary pressure elevation (`R_v/R_a ≥ 0.60`), fluid-bolus hemodynamic decompensation during septal shift (`32.7% → 93.7%`), and bulk-tissue endothelial signal dilution (`61–83%` across 60,790 real nuclei; endothelial cells represent 8.3% of bulk tissue).
6. **Hybrid genetic architecture (`n = 467` GTEx lungs):** Across 14 major PH genes, `PC1 = 30.3%` captures a shared `BMPR2/SMAD9/ENG/TBX4/KDR/AQP1/ACVRL1` core while `PC2–PC4 = 33.6%` separate orthogonal subtypes (`EIF2AK4` `r = −0.070`, `GDF2` `r = +0.023`, `ABCC8` `r = +0.073`).
7. **Complete Lean 4 verification:** Five zero-dependency Lean 4 files contain **95 main theorems** (169 total declarations) compiling with zero errors, zero warnings, zero `sorry`, and zero custom axioms.

## Falsified and Quarantined Hypotheses

- **`ActRIIA N84F`:** Rejected (`+10.5 kcal/mol` `Activin A` loss in explicit solvent).
- **`I83N BMP9` `48,400×` forward-only claim:** Retracted (hid a `9.80 kcal/mol` reverse salt-bridge trap).
- **Neutral `F102A` and charged `K75E` third-site substitutions:** Both fail in explicit moving saline (`F102A`: `−8.9` `Activin A`, `+0.4` `BMP9`; `K75E`: `+23.4` stickier `BMP9`, `100%` latch closed).
- **`BIRC3` carrier modifier candidate:** Fails cross-cohort validation (opposite sign in 6 of 9 cohorts, `q = 0.087`).
- **`HBA2` lung signal:** Flagged as probable red-blood-cell or hypoxia signal rather than a vascular modifier.
- **`GSE14323` portopulmonary claim:** Quarantined (hepatitis C cirrhosis cohort without confirmed portopulmonary hypertension).
- **Pure glycolysis surge in end-stage failing nuclei:** Reversed in 45,000+ real human nuclei (`CM −0.10`, `EC −0.12`, `FB −0.18`; global bioenergetic depression).
- **Right-heart single-cohort FDR claim:** Zero of 417 concordant right-ventricle genes pass individual-cohort `q < 0.05`.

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

# All 5 Lean 4 proof files (95 main theorems, 0 sorry, 0 axioms)
lean pulmonary-hypertension/formal/PH_AllProofs.lean
lean pulmonary-hypertension-positive-frontiers/formal/PositiveFrontiers.lean
lean pulmonary-hypertension-theoretical-frontiers/formal/PHTheoreticalLaws.lean
lean pulmonary-hypertension-theoretical-frontiers/open_frontiers/formal/PHOpenFrontiers.lean
lean pulmonary-hypertension-theoretical-frontiers/deep_frontiers/formal/PHDeepFrontiers.lean
```

## Credit and reuse

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../LICENSE) · [CC BY 4.0 for original text and figures](https://creativecommons.org/licenses/by/4.0/)

[↑ Bio Works · Study index](../../../README.md#study-index)
