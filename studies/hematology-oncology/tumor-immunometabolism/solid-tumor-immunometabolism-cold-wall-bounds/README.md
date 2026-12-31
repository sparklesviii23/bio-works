# Tumor Microenvironment Biochemistry, Metabolic-Exhaustion Barriers, and Checkpoint-Blockade Bounds in Solid Tumors

**Author:** Pomirleanu Vlad-Andrei  
**Scope Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Core Biochemical Question

Anti-PD-1 and CAR-T therapies produce durable remissions in only a minority of solid-tumor patients. Here, ten exact symbolic theorems, four independent human anti-PD-1/ICI transcriptomic cohorts (`180` pre-treatment patients; `240` total biopsies across melanoma, NSCLC, and urothelial bladder cancer), twelve RCSB PDB crystal and cryo-EM complexes, non-circular enzyme kinetics, and a `2,000`-draw reprogramming ensemble test how **Warburg lactate acidification (`LDHA`/`MCT1`)**, **tryptophan parallel redundancy (`IDO1`/`TDO2`)**, **purinergic adenosine (`CD39`/`CD73`/`A2AR`)**, **`TGF-β`/collagen stroma**, and **`TOX` epigenetic exhaustion** cap checkpoint blockade.

---

## Main Findings by Epistemic Tier

### 1. Exact Symbolic Theorems (`[CONDITIONAL MATH]`)
All ten theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) verified in `SymPy` (`all_symbolic_residuals_zero = true`) across **5,000 random numerical draws**:

| Theorem | Residual | Draws | Max Error |
|---|---:|---:|---:|
| Theorem 1 — Warburg Lactate-MCT1 Export Reversal Threshold | `0` | 500 | `1.18e-21` |
| Theorem 2 — Interstitial Glucose Competition Starvation Bound | `0` | 500 | `3.52e-16` |
| Theorem 3 — IDO1-TDO2 Parallel Redundancy Bypass Floor | `0` | 500 | `8.88e-12` |
| Theorem 4 — CD39-CD73-A2AR Residual Ceiling Under Full PD-1 Blockade | `0` | 500 | `1.67e-16` |
| Theorem 5 — Collagen Stroma Diffusion-Exclusion Penetration Bound | `0` | 500 | `7.23e-10` |
| Theorem 6 — Irreversible TOX Epigenetic Lock Rescue Fraction | `0` | 500 | `1.67e-16` |
| Theorem 7 — Metabolic Self-Shielding Saddle-Node Eradication Peak | `0` | 500 | `5.06e-16` |
| Theorem 8 — Multi-Barrier Super-Additive Combination Synergy | `0` | 500 | `1.67e-16` |
| Theorem 9 — Inducible Adaptive Resistance Sign-Flip Condition | `0` | 500 | `4.35e-09` |
| Theorem 10 — Affine Platform-Invariance of Standardized MERI Score | `0` | 500 | `2.44e-15` |

![Symbolic TME biochemistry bounds](figures/fig1_tme_biochemistry_symbolic_bounds.png)

### 2. Four Independent Human Anti-PD-1 / ICI Cohorts (`[OBSERVED DATA]`)
Zero-refit evaluation of six a-priori frozen biochemical modules (35/35 genes present in every cohort):

| Cohort | Cancer / Regimen | `n` (NR/R) | `MERI` AUROC | `-PD1/PDL1` | `-Tpex/Cyto` | `IDO1–IFNG ρ` | `TDO2` Frac. |
|---|---|---:|---:|---:|---:|---:|---:|
| `GSE78220` | Melanoma (Pembrolizumab) | 28 (13 NR / 15 R) | **0.651** | 0.544 | 0.462 | +0.54 | 0.41 |
| `GSE91061` | Melanoma (Nivolumab, Pre) | 49 (39 NR / 10 R) | **0.585** | 0.592 | 0.628 | +0.86 | 0.36 |
| `GSE126044` | NSCLC (anti-PD-1) | 16 (11 NR / 5 R) | **0.836** | 0.836 | 0.982 | +0.49 | 0.47 |
| `GSE176307` | Urothelial Bladder (Atezolizumab/Pembro) | 87 (71 NR / 16 R) | **0.675** | 0.653 | 0.594 | +0.65 | 0.33 |
| **Pooled (weighted)** | **3 solid cancers** | **180** | **0.661** | **0.636** | **0.617** | — | — |

- **Key honesty & heterogeneity note:** Frozen `MERI` outperforms both `-PD-1/PD-L1` (`0.636`) and `-Tpex/Cytolytic` (`0.617`) overall — driven strongly by `GSE176307` bladder (`0.675`, `p = 0.030`, `+0.081` over cytolytic) and `GSE78220` melanoma (`0.651`, `+0.189` over cytolytic) — while `GSE126044` NSCLC is small (`n = 16`, underpowered, where `-Tpex/Cytolytic` reaches `0.982`) and `GSE91061` melanoma pre-treatment is modest (`0.585`, `p = 0.420`).
- **Inducible `IDO1` feedback (`ECHO-301` mechanism):** Across **all four cohorts**, `IDO1` correlates positively with `IFNG` (**`ρ = +0.49` to `+0.86`**), consistent with `IDO1` acting primarily as an `IFN-γ`-inducible counter-regulatory marker rather than an isolated cold-tumor driver (Theorem 9).

![Four human GEO ICI cohorts](figures/fig2_geo4_human_ici_cohort_validation.png)

### 3. Twelve-PDB Checkpoint & Enzyme Structural Audit (`[OBSERVED DATA]`)
Automated mmCIF coordinate auditing tracked UniProt identity, ligand contacts, and engineered mutations (`4ZQK, 5GGS, 4H2I, 5IU4`):

| PDB | Target | Complex | Method | Res. | Mut. |
|---|---|---|---|---:|---:|
| `4ZQK` | `PD-1/PD-L1` | Human PD-1 + PD-L1 | `X-RAY DIFFRACTION` | `2.45` Å | `1` |
| `5GGS` | `PD-1/Pembro` | Human PD-1 + Pembrolizumab Fab | `X-RAY DIFFRACTION` | `1.997` Å | `1` |
| `5WT9` | `PD-1/Nivo` | Human PD-1 + Nivolumab Fab | `X-RAY DIFFRACTION` | `2.401` Å | `0` |
| `1I10` | `LDHA` | Human LDHA + NADH + oxamate | `X-RAY DIFFRACTION` | `2.3` Å | `0` |
| `6LZ0` | `MCT1` | Human MCT1/CD147 + lactate | `ELECTRON MICROSCOPY` | `3.3` Å | `0` |
| `7CKO` | `MCT1` | Human MCT1/CD147 + AZD3965 | `ELECTRON MICROSCOPY` | `2.95` Å | `0` |
| `5WN8` | `IDO1` | Human IDO1 + epacadostat | `X-RAY DIFFRACTION` | `2.5` Å | `0` |
| `6E40` | `IDO1` | Human IDO1 + BMS-986205 | `X-RAY DIFFRACTION` | `2.306` Å | `0` |
| `4H2I` | `CD73` | Human CD73 + AMPCP (Zn2+) | `X-RAY DIFFRACTION` | `2.0` Å | `4` |
| `2YDO` | `A2AR` | Human A2AR + adenosine | `X-RAY DIFFRACTION` | `3.0` Å | `0` |
| `5IU4` | `A2AR` | Human A2AR + ZM241385 | `X-RAY DIFFRACTION` | `1.72` Å | `1` |
| `6TXZ` | `TIM-3` | Human TIM-3 IgV domain | `X-RAY DIFFRACTION` | `3.06` Å | `0` |

![12-PDB structural audit](figures/fig3_pdb12_tme_enzymes_and_checkpoints_audit.png)

### 4. Warburg `MCT1`, `ECHO-301`, and Adenosine Kinetic Evaluation (`[OBSERVED DATA] + [CONDITIONAL MATH]`)
- **Proton-coupled `MCT1` reversal (Theorem 1):** At intracellular `L_in = 4 mM` (`pH_in = 7.2`), extracellular acidification from `pH 7.4` to `6.5` drops the lactate export ceiling from **`6.34 mM`** to **`0.80 mM`**, causing typical tumor lactate (`10–30 mM`) to stall effector glycolytic export.
- **`ECHO-301` `TDO2` parallel bypass (Theorem 3):** Median `TDO2/(IDO1+TDO2)` spans **`0.33–0.47`**, leaving **`14.4%–22.9%`** residual kynurenine flux even at saturating `1 μM` epacadostat (`100× K_i`).
- **`CD39–CD73–A2AR` orthogonal brake (Theorem 4):** At `5 μM` extracellular adenosine under **100% `PD-1` blockade**, `A2AR` leaves **`63.2%` residual T-cell suppression**.

![Warburg, ECHO-301, and adenosine kinetics](figures/fig4_warburg_echo301_adenosine_kinetics.png)

### 5. Cold-to-Hot Reprogramming Scenario Ensemble (`[EXPLORATORY SIMULATION]`)
60-day regression rates (`V_60d ≤ 0.70 V_0`) across `2,000` jittered ODE draws (`±30%`, not clinical predictions):

| Archetype | Untreated | PD-1 Mono | PD-1 + IDO1i | PD-1 + Lactate | PD-1 + Adeno | Triplet |
|---|---:|---:|---:|---:|---:|---:|
| Hot Tpex-Rich | 85.9% | 100.0% | 100.0% | 100.0% | 100.0% | 100.0% |
| Warburg Lactate-Acidotic | 0.2% | 9.6% | 13.6% | 91.0% | 20.8% | 100.0% |
| Adenosine/Stroma-Excluded | 0.0% | 0.1% | 0.0% | 0.4% | 5.7% | 92.8% |
| TOX-Locked Cold Desert | 0.0% | 0.0% | 0.0% | 0.0% | 0.0% | 0.1% |

![Cold-to-hot combination reprogramming](figures/fig5_cold_to_hot_combination_reprogramming.png)

---

## Reproducibility

```bash
bash run.sh
```

- Manuscript: [paper/solid_tumor_immunometabolism_cold_wall_bounds.pdf](paper/solid_tumor_immunometabolism_cold_wall_bounds.pdf) ([LaTeX](paper/solid_tumor_immunometabolism_cold_wall_bounds.tex))
- Offline explorer: [interactive/explorer.html](interactive/explorer.html) (zero external URLs)
- Protocol & design decisions: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Tests & audit: [tests/test_study.py](tests/test_study.py) · [audit/independent_verify.py](audit/independent_verify.py)
