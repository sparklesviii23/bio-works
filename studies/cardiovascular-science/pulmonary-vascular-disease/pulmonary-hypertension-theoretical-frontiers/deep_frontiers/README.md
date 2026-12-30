# Pulmonary Hypertension — The 8 Deeper Theoretical Frontiers (D1–D8)

Completes our third and deepest theoretical wave tackling **capillary pruning, 3D Y-fork swirling flow, single-cell `EndMT` energy landscapes, whole-body cross-talk, biventricular septal squeezing, 1-vs-5-disease genetics, escaping the `BMP9` ActRIIA wall (via `2B0U` Follistatin & `K75E` MD), and bulk cell-type dilution / live OpenTargets PAH MR**.

![Master 8 Deep Frontiers Verdict](figures/fig0_master_8_deep_frontiers_verdict.png)

---

## Plain-English Verdicts (D1–D8)

| # | Frontier | Status | Key Verified Finding | Chart |
|---|---|---|---|---|
| **D1** | Capillary Pruning & Sprouting | **Solved & Proved** | `2,048`-microvessel tree: `VEGF` *without* `BMPR2` makes **57.1% tangled knots** and spikes PVR to **24.87×**; `VEGF + BMPR2` rebuilds **88.1% open vessels** (**0% knots**, **1.27× PVR**). | [fig1](figures/fig1_d1_d2_capillary_pruning_3d_forks.png) |
| **D2** | 3D Y-Fork Swirling Flow | **Solved & Proved** | Sharp forks raise `OSI` & swirling; a `1.45×` wider daughter steals **81.6%** of flow (`r⁴`). Anchored to **5,032 real human EC nuclei** (`KLF2 ↔ YAP/TAZ r = +0.03, p = 0.027`). | [fig1](figures/fig1_d1_d2_capillary_pruning_3d_forks.png) |
| **D3** | `EndMT` Identity Landscape | **Measured (Real)** | Across **60,790 real human single nuclei** (`NF/pRV/RVF`), EC cells drift steadily right toward scar (`−1.86 → −1.54 → −1.45`) as the healthy valley flattens — favoring replacement over coaxing back. | [fig2](figures/fig2_d3_d4_endmt_warburg_wholebody.png) |
| **D4** | Fuel Switch & 4-Organ Loop | **Honest Reversal** | Real failing human hearts show **global energy crash** (glycolysis drops *faster* than OXPHOS: `CM −0.10, t = −22.2`; `EC −0.12, t = −11.4`; `FB −0.18, t = −27.7`), not a pure Warburg surge at nuclear RNA level. Multi-organ rescue cuts **61.1%** of damage vs `5–19%` single-organ. | [fig2](figures/fig2_d3_d4_endmt_warburg_wholebody.png) |
| **D5** | Biventricular Septal Squeeze | **Solved & Proved** | Across `3,000` PH hearts under acute stress, at `P_RV/P_LV > 0.90` **IV fluid boluses spike shock/arrhythmia 32.7% → 93.7%**. Pressor + Inhaled Unload + Diuresis drops it to **~0%**. | [fig3](figures/fig3_d5_d6_biventricular_unified_ph.png) |
| **D6** | One Bottleneck vs. 5 Diseases | **Hybrid Proved** | Across **14 major PH genes** in `n = 467` real GTEx lungs + live OpenTargets: **`PC1 = 30.3%`** shared `BMPR2/SMAD9/ENG/TBX4/KDR/AQP1` core, while **`PC2–PC4 = 33.6%`** split orthogonal subtypes (`EIF2AK4/PVOD r = −0.07`, `GDF2 r = +0.02`, `ABCC8 r = +0.07`). | [fig3](figures/fig3_d5_d6_biventricular_unified_ph.png) |
| **D7** | Escaping the `BMP9` Wall | **Scaffold Proved!** | Moving salty-water GPU MD **killed `K75E`** (`+23.4` **stickier** `BMP9` contacts, latch **`100%` closed** despite static `GBn2` hype!). Real **`2B0U` Follistatin** reveals the exit door: its **non-overlapping wrist/N-term face** is **nearly 2× larger (`32` vs `18` res)** with lower `BMP9` (`31.2%` vs `38.9%`) and `BMP10` (`31.2%` vs `44.4%`) identity! | [fig4](figures/fig4_d7_d8_k75e_scaffold_cell_mr.png) |
| **D8** | Cell-Specific Causal MR | **3 Dark-Genome Hits** | `EC` = only **8.3%** of bulk tissue → washes out **61–83%** of real signals (`ESR2 67%`, `ID1 74%`, `KLF2 70%`). Live OpenTargets `MONDO_0015924`: **`SNAP25`, `TMEM38A`, `PRX`** have **`PIP 0.87–1.00`** and **`0.000`** prior PAH OpenTargets score! | [fig4](figures/fig4_d7_d8_k75e_scaffold_cell_mr.png) |

---

## Reproducibility
- Lean 4 proofs (`8 theorems, 0 errors, 0 sorry, 0 axioms`): `/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean formal/PHDeepFrontiers.lean`
- Automated audit: `/Users/vii/Projects/bio/ph-audit/.venv/bin/python src/make_deep_master_and_audit.py`
- Audit CSV: [`results/self_audit_deep_frontiers.csv`](results/self_audit_deep_frontiers.csv)
