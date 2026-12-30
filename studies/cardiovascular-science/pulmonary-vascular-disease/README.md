# Pulmonary Hypertension Research Program

**From Molecular Audits and Explicit-Solvent 3D Protein Physics to Multi-Scale Organ Models and Machine-Verified Proofs**

Read the **[Synthesis Paper (PDF)](manuscripts/pulmonary_hypertension_complete_synthesis.pdf)** ([LaTeX](manuscripts/pulmonary_hypertension_complete_synthesis.tex)) — machine-verified theoretical work uniting all **three** studies below, separating real human/experimental measurements, formal mathematical bounds and disproofs, and labeled simulations.

> **Scope note:** Nothing in this folder is medical advice or clinical dosing guidance. All analyses use mathematics, simulations, public human datasets, public crystal structures, and posted clinical trial safety tables. Wet-lab binding assays, cell tests, and clinical cohorts remain required before clinical use.

---

## Studies and Papers

| Study | Scope | Main PDF | Formal Proofs |
| :--- | :--- | :--- | :--- |
| **[Pulmonary hypertension (40-question audit)](pulmonary-hypertension/README.md)** | 40 questions, 481 claims, 640 linked tables, complete 142/142 raw small-RNA resolution, and formalization of all 154 proof claims. | [PH-Research.pdf](pulmonary-hypertension/output/pdf/PH-Research.pdf) · [PH-Methods.pdf](pulmonary-hypertension/output/pdf/PH-Methods.pdf) | [`PH_AllProofs.lean`](pulmonary-hypertension/formal/PH_AllProofs.lean) (46 main) |
| **[Positive frontiers (Waves 1–8)](pulmonary-hypertension-positive-frontiers/README.md)** | Explicit-solvent `ActRIIA-Fc` 3D MD (`TYR51` + `I83N+Y51S`), charge-unbiased `BMPR2` folding (`3G2F`), right-heart meta-replication, ChEMBL potencies, `ZENITH` safety, and leak-free ASPIRE landmarking. | [ph_positive_frontiers.pdf](pulmonary-hypertension-positive-frontiers/paper/ph_positive_frontiers.pdf) | [`PositiveFrontiers.lean`](pulmonary-hypertension-positive-frontiers/formal/PositiveFrontiers.lean) (26 main) |
| **[Theoretical frontiers](pulmonary-hypertension-theoretical-frontiers/README.md)** | Seven core medical walls (200,000+ virtual entities), nine-cohort human `BMPR2` shield discovery (16,006 genes), and sixteen open and deep frontiers (`Q1–Q8`, `D1–D8`). | [ph_seven_walls_and_shield.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_seven_walls_and_shield.pdf) · [ph_sixteen_open_frontiers.pdf](pulmonary-hypertension-theoretical-frontiers/paper/ph_sixteen_open_frontiers.pdf) | [`PHTheoreticalLaws.lean`](pulmonary-hypertension-theoretical-frontiers/formal/PHTheoreticalLaws.lean) (7) · [`PHOpenFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/open_frontiers/formal/PHOpenFrontiers.lean) (8) · [`PHDeepFrontiers.lean`](pulmonary-hypertension-theoretical-frontiers/deep_frontiers/formal/PHDeepFrontiers.lean) (8) |

---

## Established Results and Bounds

1. **Small-RNA orientation resolved (142/142 files):** `hsa-miR-550a-3p` matches 20,695 exact starts (`A22_start`) while `hsa-miR-550b-2-5p` matches zero (`B22_start`). Primary drop holds per total reads (`p = 0.00012`), per panel reads (`p = 0.00008`), and in the later remainder (`p = 0.00004`), with no systematic counting bias (`p = 0.352`).
2. **`ActRIIA-Fc` explicit-solvent physics:** Charge-neutral `TYR51` makes zero contacts with `Activin A` (`6.15 Å`), 9 with `BMP10`, and 6 with `BMP9`. Across 4.5 ns of unperturbed water-box MD, `I83N+Y51S` gains `+9.3` `Activin A` contacts while dropping `35.4` `BMP10` contacts (`−17%`) and `2.7` polar H-bonds (`−33%`).
3. **Alternative scaffold exit door (`2B0U` Follistatin):** `BMP9` shares 77.8% of `Activin A`'s `ActRIIA` residues (`cosine = 0.900`) versus 66.7% for `BMP10`. The non-overlapping Follistatin wrist face spans 32 residues (vs. 18 on `ActRIIA`) with only 31.2% sequence identity to both `BMP9` and `BMP10`.
4. **Nine-cohort `BMPR2` shield discovery (`16,006` genes, `p = 0.0005`):** `PDE8A` and `LTBP1` rise in sick samples in 9 of 9 cohorts (`PDE8A` links to dipyridamole, pentoxifylline, and flavoxate). `TMEM38A`, `SNAP25`, and `PRX` carry fine-mapped `GTEx v11 SuSiE` causal switches (`PIP 0.87–1.00`) with `0.000` prior OpenTargets PAH score.
5. **Exact mechanical and physiological laws:** Zero-load scar–epigenetic lock (`G > 0.70`), Starling `PVOD` exit-vein flooding (`R_v/R_a ≥ 0.60`), biventricular septal-squeeze fluid-bolus backfire (`32.7% → 93.7%`), and bulk-tissue EC dilution (`61–83%` across 60,790 real nuclei; EC is 8.3% of bulk).
6. **Hybrid genetic architecture (`n = 467` GTEx lungs):** Across 14 major PH genes, `PC1 = 30.3%` captures a shared `BMPR2/SMAD9/ENG/TBX4/KDR/AQP1/ACVRL1` core while `PC2–PC4 = 33.6%` separate orthogonal subtypes (`EIF2AK4` `r = −0.070`, `GDF2` `r = +0.023`, `ABCC8` `r = +0.073`).
7. **Complete Lean 4 verification:** Five zero-dependency Lean 4 files contain **95 main theorems** (169 total declarations) compiling with zero errors, zero warnings, zero `sorry`, and zero custom axioms.

## Falsified and Quarantined Hypotheses

- **`ActRIIA N84F`:** Rejected (`+10.5 kcal/mol` `Activin A` loss in explicit solvent).
- **`I83N BMP9` `48,400×` forward-only claim:** Retracted (hid a `9.80 kcal/mol` reverse salt-bridge trap).
- **Neutral `F102A` and charged `K75E` third-site tweaks:** Both fail in explicit moving salty water (`F102A`: `−8.9` `Activin A`, `+0.4` `BMP9`; `K75E`: `+23.4` stickier `BMP9`, `100%` latch closed).
- **`BIRC3` carrier shield favorite:** Fails cross-cohort validation (opposite sign in 6 of 9 cohorts, `q = 0.087`).
- **`HBA2` lung signal:** Flagged as probable red-blood-cell or hypoxia signal rather than vascular shield.
- **`GSE14323` portopulmonary claim:** Quarantined (hepatitis C cirrhosis cohort without confirmed PoPH).
- **Pure glycolysis surge in end-stage failing nuclei:** Reversed in 45,000+ real human nuclei (`CM −0.10`, `EC −0.12`, `FB −0.18`; global bioenergetic depression).
- **Right-heart single-cohort FDR claim:** Zero of 417 concordant right-ventricle genes pass individual-cohort `q < 0.05`.

---

## Real Human and Structural Data Used

| Dataset / Archive | Scale | Role |
| :--- | :--- | :--- |
| Raw ENA small-RNA (`ph-audit`) | 142 complete files | Orientation check and primary permutation test |
| `GTEx v11 SuSiE` + paired Lung/Blood | `n = 467` paired donors | Fine-mapped causal switches, sex shifts, 14-gene PCA |
| Human heart single-nucleus RNA (`sn_*.parquet`) | `60,790` nuclei (11 hearts) | `EndMT` potential, metabolic shifts, bulk EC dilution |
| Nine PH expression cohorts | `16,006` stitched genes | Cross-cohort `BMPR2` modifier discovery |
| `GSE256539`, `GSE236251`, `GSE33463`, `GSE113439` | Vessel, PH-LHD, SSc-PAH, lung | Scar axes, Group 2 arteries, immune-clot window |
| `ZENITH` (`NCT04896008`), ASPIRE, CMR | Posted trial + survival + scans | Bleeding rates, landmarked calibration, RV coupling |
| OpenTargets v4 (`MONDO_0015924`) & ChEMBL | Live GraphQL + potency tables | Prior PAH genetics, druggability, $\mathrm{IC}_{50}$ anchors |
| RCSB PDB (`7U5P`, `7PPA`, `4FAO`, `2B0U`, `3G2F`) | High-resolution structures | Explicit-solvent MD, epitope proof, folding cycle |

---

## Verification

```sh
# 40-question audit verifier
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
