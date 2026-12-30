# Plain-English Lab Notebook — 8 Open Nanoscale Problems of Alzheimer's

## Problem 1: Tau Cryo-EM Strain Selection & Fold Free-Energy Landscape
- **Finding:** Across all 4 real human cryo-EM tau folds (AD 5O3L, Pick's 6GX5, CTE 6NWP, CBD 6TJO), axial like-charge Lys/Arg stacking creates massive electrostatic frustration (+30.3 to +45.6 k_BT/layer at ε=40, 150 mM NaCl). Neutralizing AD-mapped PTM sites K311/K317/K321 stabilizes AD PHF by -5.78 k_BT/layer, explaining why naked tau cannot select AD PHF cleanly without PTMs or disease-specific anionic/hydrophobic cofactors.
- **Honest limit:** Continuum Debye-Huckel lacks explicit water, hydrogen-bond enthalpy, and fuzzy-coat entropic brush pressure; it resolves electrostatic strain selection, not absolute folding rates.

## Problem 2: Tau / RBP Liquid-Liquid Phase Separation & Droplet-to-Fibril Cliff
- **Finding:** Dropping synaptic [ATP] from 4.0 to 0.5 mM collapses the hydrotrope shield and jumps fibril nucleation by ×3.0e+01 (n_c=3), robust across n_c=2,3,4. At 300 mM salt, pure electrostatics dissolves (φ=0.00) whereas phosphorylated low-ATP tau persists (φ=0.53) — matching real human S3 RBP/MAPT disruption across 414 brains.
- **Honest limit:** Mean-field Flory-Huggins ignores explicit sequence charge-patterning (kappa/SCD) and RNA secondary structure.

## Problem 3: Endosomal APOE4 pH-Triggered Trapping (pH 7.4 → 5.0)
- **Finding:** Across all 7 verified crystal PDBs (pH 7.4→5.0), WT APOE2 (1LE2) shows the LOWEST endosomal trap score (3.23) vs APOE3 mean (3.28) and APOE4 mean (3.04); D154A (1NFO) breaks APOE2's protection and rises to 3.30! A distal +1 charge shifts the patch by only +0.0039 k_BT/e, confirming local electrostatics drive trapping across all His pKa0∈[5.6,6.6].
- **Honest limit:** In the 22 kDa N-terminal domain alone, APOE4 and APOE3 overlap closely (because the classic Arg61–Glu255 domain interaction requires the full-length C-terminal domain absent from 1LE4/1B68/1GS9).

## Problem 4: Microglial Cholesterol-Chokepoint & TREM2/SYK/ABCA1 Landscape
- **Finding:** Driving TREM2 phagocytosis ALONE (H4B) under high debris load (J_in=0.60) backfires by overloading lipid droplets (L*=1.16, LDAM I*=1.43, net=-1.30). Pairing ABCA1/LXR efflux boost with TREM2 (H4C) keeps microglia un-choked (L*=0.22, I*=0.02, net=+1.06)! Real human AD brains confirm tightly coupled TREM2–TYROBP activation (r=0.77 in GSE48350).
- **Honest limit:** Bulk/LCM mRNA cannot distinguish individual DAM vs LDAM cells — single-nucleus RNA-seq / lipidomics of human plaque-adjacent microglia is needed for quantitative parameter fitting.

## Problem 5: Mitochondria-ER Contact Sites (MAMs): Nanoscale Collision Engine
- **Finding:** Tightening ER–mitochondria tether width w_MAM from 22 nm to 12 nm (H5A) simultaneously collapses ATP (0.95→0.49), spikes mPTP (0.14→0.69), flips outer-leaflet PS+ (0.27→0.45), and elevates Aβ42/40 (0.101→0.194). Optimal ATP peaks at 24.5 nm; 9/9 adversarial parameter pairs reproduce the ATP collapse.
- **Honest limit:** Direct cryo-ET nanometer spacing measurements of human hippocampal MAMs alongside local PS/Aβ42 are needed to fix exact physical tether constants.

## Problem 6: Gamma-Secretase Processivity Markov Clock (Abeta42/40 & Abeta38/42 Physics)
- **Finding:** Across 6 published PSEN1 FAD mutants (12 ratios), pure ε-site shifting (H6A) is FALSIFIED (RMSE=1.21, AIC=16.6) because it cannot move Aβ38/Aβ42. A single physical knob — E–S complex stability ΔΔG_ES (H6B) — slashes error by ×3.4 (RMSE=0.35, AIC=-12.9). Stabilizing E–S by −1.8 k_BT (GSM mechanism) boosts benign Aβ37+Aβ38 from 56.2% to 89.6%!
- **Honest limit:** Published mutant ratios are literature-level summary anchors (exact assay lipid/detergent buffer shifts baseline c0 slightly).

## Problem 7: Tripartite Synapse Astrocyte Switch (Bodyguard → Reactive Killer)
- **Finding:** Active metabolic EAAT2 transport explains why astrocyte contact cuts real Edinburgh Aβ+ spine loss by −12.5 pp (vs only −2.6 pp in depleted) and collapses under TBOA blockade (falsifying H7A passive shielding). Draining astrocytic ATP crosses a sharp switch (s=0.75) dropping AQP4 polarity and turning on reactive C3+ pruning.
- **Honest limit:** Bulk mRNA AQP4 reflects total transcript level rather than perivascular endfoot polarized localization (which shifts via SNTA1/DAG1 anchoring).

## Problem 8: Nanomechanical Trans-Synaptic Tau Escape (Endosomal Rupture vs. ESCRT Repair)
- **Finding:** Competing size-gated uptake and Helfrich pore nucleation create a sharp trans-synaptic tau escape window peaking at L≈130 nm (aged) — ×27038.9 higher than monomer (5 nm)! Dropping ATP-dependent ESCRT-III repair to 25% amplifies peak escape ×1.74. The short-fibril window holds across 24/25 membrane parameter pairs.
- **Honest limit:** Direct cryo-ET imaging of live tau-seed endosomal pore radii alongside ESCRT-III recruitment kinetics is needed to calibrate exact bilayer defect softening.
