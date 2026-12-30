# Systemic and Cellular Biophysics of Alzheimer's Disease — Summary

Theoretical work, machine-verified. Non-medical computational modeling and public-data falsification across eight open mechanisms.

## 1. Full-Length APOE4 Domain Interaction (`Arg61–Glu255`)
- Programmatic sequence auditing of NMR `2L7B` against WT AlphaFold v6 (`P02649`, mature 1–299) detected all **5** engineered C-terminal solubilizing mutations (`F257A`, `W264R`, `V269A`, `L279Q`, `V287E`), which inflate the apparent `APOE4 − APOE3` electrostatic gap by **`+1.94 k_BT`** (`+2.53` on `2L7B` vs. `+0.59 k_BT` on WT AlphaFold `P02649`).
- At `ε=12` (pH 7.4→5.0), full-length WT `APOE4 − APOE3` yields **`+0.59 k_BT`** versus isolated N-terminal (`1–191`, `H1A`) **`+0.85 k_BT`**.
- The negative-control `APOE4-R61T` mutation shifts the gap to **`+0.51 k_BT`** (`14.1%` electrostatic reduction relative to `APOE4`).

## 2. Biological Basis of Female Alzheimer's Risk
- Under identical sex-specific AD hazard (`H2A`), real adult US SSA survival curves alone yield **`60.5%`** female share of AD cases (`63%` of the excess above 50% relative to 66.7%), leaving a residual biological relative risk of **`1.31×`**.
- Real DLBS entorhinal tau×amyloid regression shows a sign flip between Wave 2 (`n=60`, `b_inter=-0.73`, `p=0.015`) and Wave 3 (`n=63`, `b_inter=+0.70`, `p=0.004`), flagging high-leverage sensitivity in small-`n` community PET cohorts.

## 3. Axonal Traffic Jams and Cell-Death Switches
- Under tau microtubule roadblocks (`τ=1.0`), critical `NMNAT2` supply length drops to **`5.8 mm`** (versus **`24.4 mm`** at `τ=0.0`).
- Long cholinergic and entorhinal projection axons trigger `SARM1`/`NAD+` Wallerian depletion before somatic necroptosis, whereas short interneurons (`1 mm`) avoid the `NMNAT2` supply cliff.

## 4. Cryo-EM Structural Cross-Seeding vs. Shared Proteostasis Collapse
- Five real human brain cryo-EM amyloid slabs (`7Q4B`, `5O3L`, `7PY2`, `8A9L`, `6XYO`) show uniform cross-β axial spacing (`4.7–4.8 Å`) with divergent exterior charge shells.
- Against seven human autopsy prevalence anchors, shared proteostasis collapse (`H4B`: RMSE **`3.58%`**, AIC **`-40.60`**) outperforms pure structural epitaxy (`H4A`: RMSE **`9.62%`**, AIC **`-28.77`**).

## 5. Brain–Body and Immune-Infiltration Axis
- Depleting infiltrating `CD8+` T cells at year 3 reduces cumulative tau-stage atrophy by **`62.6%`** in the coupled microglia–T-cell model (`H5A2`).
- Dropping brain insulin sensitivity from `1.0` to `0.2` amplifies active `GSK-3β` amyloid-primed tau phosphorylation by **`1.79×`**.
- Intensive systolic BP lowering (`−14 mmHg`) lowers modeled age-80 BBB leakage by **`46.5%`**.

## 6. Epigenetic Erosion and Somatic DNA-Damage Aging Clocks
- Real human AD incidence (ages 67–102) gives Gompertz doubling time **`5.35 yr`** and negative late-life curvature `c = -0.00046` (`p=0.0362`).
- Pure multi-hit Armitage–Doll kinetics (`H6A`) requires **`k ≈ 11.8`** hits (predicted `c = -0.00076`), while nonlinear chromatin/LINE-1 (`H6B`, AIC `-46.26`) and coupled proteostasis–chromatin (`H6C`, AIC `-45.03`) clocks remain statistically competitive.

## 7. Single-Cell Human Validation (`GSE138852`)
- Across **`13,214`** real human entorhinal cortex nuclei (`6` pooled libraries: 3 AD pools vs. 3 Control pools; **`62/77`** panel genes present), **`15/63`** strong single-cell shifts (`p<0.01`, `|d|≥0.15`) survive 3-vs-3 pool pseudobulk testing (`p<0.05`).

## 8. Multi-Target PK/PD, ChEMBL CNS MPO, and `TfR1` Brain Shuttle
- Live ChEMBL retrieval scored **`22`** compounds under exact Wager (2016) CNS MPO rules; **`15/22`** reached `CNS MPO ≥ 4.0`.
- Unselective `GSI` and pan-`LXR` monotherapies hit dose-limiting toxicity below 70% cascade suppression, whereas a low-dose `GSM + ABCA1` efflux combination clears the efficacy threshold below the 25% toxicity ceiling.
- Monovalent `TfR1` transcytosis exhibits a bell-shaped optimum near **`K_d ≈ 40 nM` (`15.8×` passive IgG)**, whereas ultra-high affinity (`K_d ≤ 2 nM`) drops to **`4.6×`** via endothelial lysosomal trapping.

*Scope note: Theoretical modeling only; no clinical dosing guidance or medical advice.*
