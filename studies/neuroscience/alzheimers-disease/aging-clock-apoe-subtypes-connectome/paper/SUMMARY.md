# Aging Clock, Atomic APOE Electrostatics, Molecular Subtypes & Connectome Cliff — Summary

> **Epistemic rule:** Every number below comes directly from local simulation outputs and real public datasets (`RCSB PDB`, `PubChem`, `DLBS`, `Edinburgh` slice data, and the 68-region human structural connectome). Computational drug repurposing results are **exploratory hypotheses only — not medical advice or clinical dosing recommendations.**

---

## Frontier 1: Why Does Age Itself Double Alzheimer's Risk Every ~5 Years?
- **Model finding:** From age 67 to 102, human AD/dementia incidence climbs **90×** along a clean Gompertz exponential (`R² = 0.9979`, doubling time **`5.35` yr**). Two physical clocks match it without bending:
  - Lysosomal/proteostasis barrier erosion (Kramers escape): `RMSE = 0.067`, `R² = 0.998`, `T_d = 5.35 yr`.
  - Saturating-removal cellular senescence (Karin & Alon 2019 published human-scaled constants): `RMSE = 0.107`, `R² = 0.995`, `T_d = 5.20 yr`.
  - APOE genotypes act like a horizontal clock shift without changing the doubling rate: `ε2/ε2 = +15.7 yr`, `ε2/ε3 = +8.3 yr`, `ε3/ε4 = -9.0 yr`, `ε4/ε4 = -20.8 yr`.
- **Inconsistent:** Pure linear aging (`ΔAIC = +66.8`), neutral mtDNA deletion drift (`RMSE = 0.855`), quadratic arterial stiffening (`RMSE = 1.007`, `T_d = 16.60 yr`), and quartic pulse-energy stiffening (`RMSE = 0.532`, `T_d = 8.30 yr`).
- **Real human data (DLBS, `N = 464`, ages 21–89):** White-matter lesion burden (`WMH/TIV`) accelerates strongly exponentially (`ΔAIC = +49.94`, doubling `10.6` yr nonlinear / `25.3` yr log-fit, `R² = 0.432`, `p = 8.75e-59`), and cortical thinning favors exponential (`ΔAIC = +5.55`). **Honest null:** population-mean amyloid SUVR does *not* beat linear (`ΔAIC = -1.09`).
- **Still open:** Which clock (lysosomal barrier erosion vs. saturating senescent-cell removal) dominates inside living human brain tissue.

---

## Frontier 2: The 3D Atomic Secret of APOE2 & APOE3 Christchurch (`R136S`) + FDA Generic Screen
- **Model finding:** On the real APOE3 crystal (`1NFN`), the Christchurch mutation (`R136S`) drops the local HSPG-binding patch electrostatic potential by **`Δψ = 0.190 k_B T/e`**, versus only **`0.004 k_B T/e`** for a distal `-1` mutation with the exact same global net charge — **`51.6×` stronger locally**. That collapses multivalent HSPG binding by **`2.14×` (`z=4`)** to **`3.13×` (`z=6`)**, and in full-length NMR APOE3 (`2L7B`) flips the patch potential from `+0.798` to `-0.062 k_B T/e`.
- **Inconsistent:** Global net protein charge alone cannot explain APOE3ch protection (distal `-1` shifts `K_d` by only `1.01×`). Direct polyanionic HSPG blockers fail oral BBB penetration.
- **Honest crystal surprise:** In the isolated N-terminal crystal (`1NFO`), APOE2's *static* HSPG-patch potential (`1.292`) is **not** lower than APOE3 (`1.210`) or APOE4 (`1.161`). Real crystal salt bridges (`1NFO` Arg150–Asp154 = `3.10 Å`; `1NFN` Arg158–Asp154 = `2.89 Å`; `1GS9` Arg112–Glu109 = `2.76 Å`) show APOE2's shield likely requires dynamic salt-bridge switching and/or lipidation, not static isolated N-terminal charge reduction.
- **Live PubChem screen (18 FDA generics, exploratory only):**
  - Top CNS-penetrant computational candidates: **lithium carbonate, levetiracetam, pioglitazone, gemfibrozil, valproic acid**.
  - BBB-excluded controls: cromolyn, suramin, atorvastatin, pentosan polysulfate.
- **Still open:** Wet-lab SPR/BLI confirmation of multivalent HSPG valence (`z`) and prospective human EHR/RCT validation of candidate mimics.

---

## Frontier 3: The Five Hidden Molecular Subtypes of Alzheimer's
- **Model finding:** Anchored to Tijms et al. (*Nature Aging* 2024, `n = 419` AD patients: S1 Hyperplasticity `32.7%`, S2 Innate Immune `29.6%`, S3 RNA Dysreg. `5.7%`, S4 Choroid Plexus `18.6%`, S5 BBB Impairment `13.4%`), pooling heterogeneous subtypes attenuates single-drug slowing by **26–69%**. Best one-size-fits-all therapy hits **`33.1%`**, whereas subtype-matched therapy reaches **`48.6%` (`+15.5 pp`)** and avoids backfire (IgG1 `-12%` in S5; broad microglial/C1q block `-6%` in S1). A minimal 4-marker CSF/imaging panel hits **`91.6%`** accuracy at `0.65 SD` assay noise.
- **Inconsistent:** The one-size-fits-all AD treatment model.
- **Real human data (DLBS, `n = 200`, age 60+):** Age-adjusted amyloid, WMH (BBB), CSF/ventricle volume (choroid plexus), and cortical thickness span **`3.70 / 4.00`** effective independent dimensions — proving real older brains vary along multiple nearly orthogonal biological axes, not a single 1D amyloid line.
- **Still open:** Prospective CSF/plasma proteomic subtyping of Phase 3 anti-amyloid RCT participants to measure empirical S1–S5 treatment interactions.

---

## Frontier 4: Ground Zero Neurons & the Real Day-1 Spine-Collapse Gap
- **Model finding:** Axonal ATP demand per soma volume × pacemaker burden ranks the earliest-hit human nuclei at the very top of fragility relative to L2/3 association neurons:
  - **NBM Cholinergic:** **`24.7×`**
  - **LC Noradrenergic:** **`24.2×`**
  - **EC-LII Stellate:** **`11.6×`**
  - **CA1 Pyramidal:** **`3.5×`**
  - Rank correlation vs. canonical Braak vulnerability: **`ρ = +0.874` (`p = 0.0045`)**. Heavy myelination saves 1-m M1 Betz motor axons **`95.1%`** of ATP.
- **Inconsistent:** Pure "axon length alone" (`ρ = +0.395`, `p = 0.333`). And in real Edinburgh Day-1 slice data (`2959` spines, `13` mice), the clean-start slow-pruning null (`H1`) fails badly (LOAO log-loss **`1.244`**, AUROC `0.500`).
- **Real mouse data (Edinburgh):** Baseline depleted churn is **`21.2%`** vs. Aβ+ total loss **`34.4%`** (**`+13.2 pp`** Aβ excess). Astrocyte contact in Aβ+ reduces loss by **`12.5 pp`** (`p = 1.77e-08`). The full competing-risk model (`H4`: Aβ + pre-existing PS + 2 h PS surge + astrocyte contact) wins LOAO CV (`log-loss = 0.6029`, modest **AUROC = `0.594`** — honestly far from deterministic!).
- **Still open:** Dual-color live imaging separating physical spine elimination from temporary optical invisibility inside the first 24 h.

---

## Frontier 5: Brain Power-Grid Percolation & Early-Warning Flickers
- **Model finding:** On the real **`68`-region human structural connectome** (`140` backbone edges), removing nodes in peripheral AD-tau order stays buffered until **`f₅₀ = 0.324`** (`32.4%` removed) — explaining the long silent preclinical phase. By contrast, attacking hubs cuts global efficiency in half at **`f₅₀ = 0.118`** (`11.8%`), and a **hub-seeded Motter–Lai cascade collapses 50% efficiency at just `f₅₀ = 0.0294`** (just **2 hub nodes = 2.9%** seed loss triggers cascade to `23.5%` removed, efficiency `0.404`!). Random loss sits in between at **`f₅₀ = 0.235`** (`23.5%`).
- **Inconsistent:** Linear cognition-vs-loss scaling fails sharply under hub and cascading failure.
- **Real human data (DLBS, `N = 464`):** Cortical thickness predicts memory (`r = 0.398`, `p = 4.80e-19`), and a **plateau-plus-cliff hinge at `2.53 mm`** decisively beats linear regression (**`ΔAIC = +16.82`**). **Honest null:** among intact W1 adults (`n = 121`), age-adjusted baseline thickness heterogeneity (CV) did *not* predict W1→W3 decline (`r = 0.041`, `p = 0.658`).
- **Still open:** Prospective resting-state fMRI/EEG autocorrelation (critical slowing-down) monitoring in asymptomatic Aβ+ adults to test whether network flicker predicts MCI conversion years in advance.
