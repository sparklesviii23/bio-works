# Mathematical Foundations of the Amyloid–Tau Cascade, Vascular Clearance Kinetics, and Cognitive Resilience in Alzheimer's Disease

**Formal Verification (Lean 4 + Mathlib), Real Human Longitudinal Validation, and Digital Brain Identifiability Study**

---

## Plain-Language Summary (What We Asked & What We Found)

Imagine **Alzheimer's disease is a house fire**, where **amyloid** is the **box of matches / gasoline** and **tau** is the **fire** spreading through the brain (**memory loss**).

We combined **exact computer-verified mathematics (Lean 4 + Mathlib)**, **real human brain data** (**464 people** in the Dallas Lifespan Brain Study `OpenNeuro ds004856`, **248 real autopsies** from the Mayo Clinic `Zenodo 12706107`, the **ENIGMA HCP `68×68` human brain wiring map**, and official **FDA / ClinicalTrials.gov** records), and an **offline interactive digital brain lab** to answer four mysteries that have confused Alzheimer's research for years.

> **Honest provenance note:** This is a mathematical, human-data reanalysis, and *in silico* identifiability study — **not** a wet-lab discovery and **not** medical or dosing advice. Every simulated number is explicitly labeled synthetic and separated from real human observations.

---

### 1. Why ~27–36% Slowing Is a Mathematical Speed Limit (Not Proof Amyloid Is Fake)
- **The Fire-vs-Matches Speed Limit (`AM1`, `AM7`, `AM8`):** If a fire has been burning for **$D$ years** before firefighters arrive, and they instantly confiscate 100% of the matches on Day 1, the fire already burning keeps burning for the next 18 months ($\tau = 1.5\text{ yr}$). We proved a universal speed limit:
  $$\text{Max possible slowing} < \frac{\tau}{2D + \tau}$$
  With $D = 2\text{ yr}$ of prior tau buildup, that ceiling is **`27.3%`** — matching **lecanemab (`27.1%`)** and **donanemab (`28.9%` overall; `35.6%` in lower-tau patients)**, while slow clearance compresses slowing to ~6–8% (matching **gantenerumab**).
- **Why 24–44% of healthy older adults carry heavy amyloid (`AM2`, `AM3`):** Amyloid has a 10–15 year slow fuse. Under normal age-75 competing mortality ($1 - e^{-\mu L}$), **~38% of amyloid-positive people pass away cognitively sharp before the fuse finishes burning**.
- **Why one-time brain scans can't settle causality (`AM4`, `AM5`, `AM6`):** A causal trigger, an innocent bystander, and a protective sponge produce the **exact same** one-time scan statistics — only removing amyloid separates them. And erasing the trial benefit purely through ARIA-E unblinding would require an implausible **3.2–4.1 CDR-SB points of bias per affected patient**.
- **Adding real brain wiring (`AM9–AM12`):** Adding even one anatomical relay hop tightens the speed limit to $\tau^2/(3D^2+3D\tau+\tau^2)$, crushing a "Braak-I-only match" to **`0.13%`** slowing at early symptomatic AD.

---

### 2. Question A — Does Amyloid Poison Synapses Directly, Speed Up Tau Spread, or Both?
- **Plain-English answer:** **Both local routes are still alive, and published group averages alone cannot split the exact percentage between them.**
- **What real human data showed:**
  - In **CLARITY AD**, drug and placebo memory curves separate much earlier (weeks 27 and 53) than a pure slow cascade allows (`0.172` vs ceiling `0.053` at week 27; pure cognition `ADAS-Cog14`: `0.641` vs `0.168`).
  - In **Mayo PET–Autopsy (`N = 248`)**, the **frontal lobe** stays flat on tau PET through Braak stages 0–IV and only jumps at Braak V–VI, while the **temporal/memory area** rises earlier. So a near-zero frontal tau change in TRAILBLAZER-ALZ 2 (`-0.0041`) **cannot** rule out earlier temporal or soluble tau effects.
  - In **CLARITY AD**, meta-temporal tau PET dropped by **`-0.071 SUVR`** (`17×` larger than TRAILBLAZER-ALZ 2's frontal number). Propagating scan and slope uncertainty spans **`9%–99%`** of the benefit under a linear path (and down to **`0%`** if tau separates late).
  - **The invisible fluid trick:** Total soluble-amyloid assays are mathematically blind (verified to `1.11 × 10⁻¹⁵`) to whether a drug lets free toxic amyloid drop while antibody-bound amyloid swells by **`+59%`**.
  - **Real human wiring check (honest null):** Testing the real **ENIGMA HCP `68×68` connectome** on real 5-year longitudinal tau PET (**Dallas Lifespan Brain Study `ds004856`, `N = 464`**, `30` paired tau subjects) gave `r = 0.315` vs `0.334` for randomly rewired brains (**`p = 0.985`**) — because healthy aging cohorts have only **2 to 6** active `A+T+` spreaders.
  - **Realistic model recovery:** Once memory, tau PET, and synaptic markers have separate scaling/noise, 0/6/18-month group curves recover the right mechanism only **`21%–30%`** of the time (`65%–78%` undecided).
- **What settles it:** Individual-level **Month 3–6 temporal-lobe tau PET** + a **synapse marker** (`SV2A` PET or `YWHAG:NPTX2`) + a **free-vs-antibody-bound soluble amyloid assay** in a randomized trial.

---

### 3. Question B — What Causes Brain Swelling (ARIA-E), and Does Going Slower Keep the Full Memory Benefit?
- **Plain-English answer:** **Total plaque removed is NOT what causes ARIA-E — early clearance speed / early fragile blood vessels is.** But **we cannot yet tell** whether swelling drops after month 3 because **blood vessels heal** or because **the most fragile vessels (CAA) get hit first and drop out**, and **we still have zero randomized human proof that going slower keeps the full memory benefit**.
- **What real human data showed:**
  - In pooled donanemab trials (`PMID 40063015`), **`58.3%`** (`144 / 247` among ARIA-E cases) of first ARIA-E events hit by infusion 3.
  - In **TRAILBLAZER-ALZ 6 (`N = 843`)**, gradual modified titration cut ARIA-E from **`23.7% → 13.7%`** (24w) and **`24.2% → 15.6%`** (76w, RRR `34.6%`) at nearly identical plaque removal (`-70.9` vs `-72.1 CL`) — cleanly **refuting** pure cumulative-exposure risk (`held-out w52→76 RMSE = 0.0514`).
  - **Competing-model tie:** A **zero-healing CAA frailty model** reproduces **`70.4%`** early clustering and wins the **held-out arm** test (`RMSE 0.0308` vs healing `0.0328`), while **early inflammatory window (`0.0024`)** and **vascular healing (`0.0070`)** win the **held-out `52→76w` window**.
  - **ClinicalTrials.gov audit (`NCT05738486`):** All `8` registered outcomes are ARIA-E, ARIA-H, amyloid PET, PK, and anti-drug antibodies — **zero longitudinal cognitive outcomes are registered**.
  - **Minimax regret:** Under model uncertainty, gradual ramp-up carries higher worst-case theoretical regret (`1.17` vs `0.21`) if early cascade interruption drives cognition — proving why a **2-arm randomized cognitive noninferiority trial (`N ≈ 1,200–1,500`)** is essential.

---

### 4. Question C — Why Do Some People Stay Sharp Despite Heavy Pathology?
- **Plain-English answer:** **True biological resilience exists, but almost half of "apparent stability" in real longitudinal studies is just a multi-year gap between visits hiding decline.**
- **What real human data showed (`DLBS ds004856`, `N = 201` 3-wave adults):**
  - **Real human visit-hiding check:** Among `153` real adults who looked stable from Wave 1 to Wave 2, hiding Wave 3 (`~5 yr` later) masked **`47.7%`** flipping to `≥ 0.5 SD` decline — and **`51.7%`** in adults aged `70+`.
  - **Real human held-out Wave 3 prediction:** In healthy aging, carrying forward a person's last memory score (`R² = 0.679`) beat the amyloid/cascade model (`0.655`), while longitudinal MRI + amyloid + white-matter lesions lifted **cortical thickness** prediction from `0.049` to **`0.675`**.
  - **Alive-at-landmark age-90+ benchmark:** Filtering strictly to living participants (`38.0%` of simulated 90+ adults die before the `1.5`-yr landmark), low-noise synaptic markers (`ΔSV2A`, `ΔYWHAG:NPTX2`) still lift held-out $R^2$ sharply (`-0.23 → +0.33` to `+0.51`), unless assay noise is high.
  - **Smoke alarm ≠ firefighter:** CSF **`YWHAG:NPTX2`** (`PMID 40164724`, `N = 3,397`) ranks **`#1` as a living predictor** (likely a downstream readout of active synaptic loss), whereas **reduced glial synaptic engulfment** (`PMID 37812432`) ranks **`#1` mechanistically postmortem** while `sTREM2` is weak as a single-timepoint predictor (and null in AD Mendelian randomization).

---

### 5. What Should Scientists Do Next? (Quantitative Monte Carlo VOI)
Evaluating six concrete study designs with Monte Carlo Value-of-Information across four priority weightings:
1. **Highest overall VOI (equal A/B/C weights):** A **randomized timing + cognition trial** (`0.343`, 95% CI `[0.300, 0.383]`), decisive for Question B (`0.517`).
2. **Highest zero-new-trial VOI (#1 under Question-A priority):** **Unlocking and linking existing individual-level CLARITY AD + TRAILBLAZER-ALZ 2 data** (`0.309`, `[0.258, 0.359]`; `0.330` under A-priority) — though an existing release cannot create uncollected visits (like 6-month tau PET in TRAILBLAZER-ALZ 2 or cognition in TRAILBLAZER-ALZ 6).

---

## Key Deliverables & Interactive Lab

- **Unified Publication Manuscript:** [manuscripts/alzheimer_unified_study.pdf](manuscripts/alzheimer_unified_study.pdf) ([LaTeX source](manuscripts/alzheimer_unified_study.tex))
- **Offline Interactive Digital Brain Lab:** [mechanism_discovery/lab.html](mechanism_discovery/lab.html) *(open directly in any browser — zero internet calls; includes real human DLBS/Mayo/TRAILBLAZER-ALZ 6 anchors + interactive virtual twin sliders)*
- **Full Mechanism Discovery Report & Decision Table:** [mechanism_discovery/REPORT.md](mechanism_discovery/REPORT.md)
- **Formally Verified Lean 4 + Mathlib Proofs (`AM1–AM12` + `Certificate.lean`):** `formal_verification/AmyloidResearch/` and `trajectories/Certificate.lean` (zero `sorry`, zero warnings, standard axioms only)

---

## Repository Structure

```text
amyloid-paradox-identifiability/
├── README.md                                    # Unified plain-language guide & reproduction instructions
├── reproduce_all.sh                             # End-to-end Lean + Part I/II + Three Questions runner
├── manuscripts/
│   └── alzheimer_unified_study.{tex,pdf}        # Unified single-version manuscript combining all results
├── formal_verification/                         # Lean 4 + Mathlib proofs (AM1-AM12)
├── mechanism_discovery/
│   ├── REPORT.md                                # Plain-English answers, 5-point audit & Decision Table
│   ├── lab.html                                 # Self-contained offline interactive digital brain lab
│   ├── run.sh                                   # One-command runner for all human data + models + 37 tests
│   ├── data/                                    # Public human datasets (DLBS ds004856, Mayo 12706107, ENIGMA HCP, CT.gov NCT05738486)
│   ├── audit_and_ingest.py                      # 5-point audit + SHA-256 source provenance ledger
│   ├── dlbs_experiment.py                       # Frozen pre-test Wave 3 DLBS holdout + ENIGMA connectome test
│   ├── part_a_discovery.py                      # Mayo PET-autopsy, dual soluble invariance, tau bounds, ablations, recovery
│   ├── part_b_discovery.py                      # CT.gov audit, 5 competing vascular models, minimax regret
│   ├── part_c_discovery.py                      # Real DLBS visit-hiding, virtual exchanges, alive-at-landmark 90+ benchmark
│   ├── part_d_synthesis.py                      # Shared-mechanism transfer test + Monte Carlo VOI
│   ├── make_figures.py & figures/fig1-fig4.*    # Publication figures (PNG + PDF)
│   ├── build_lab.py                             # Offline lab.html generator
│   └── test_mechanism_discovery.py              # Automated regression test suite
├── trajectories/                                # 93-person ADNI GAP-43 reanalysis, dual soluble ODEs, Certificate.lean
├── three_questions/                             # Core Question A/B/C derivations, figures & tests
├── scripts/ & figures/ & results/               # Part I & II empirical reanalyses and Braak connectome simulator
└── literature/verified_bibliography.bib         # Verified PubMed/PMC/OpenNeuro/Zenodo/CT.gov bibliography
```

## One-Command Reproduction

```sh
sh mechanism_discovery/run.sh
```

To also rebuild the Lean 4 proofs and compile the unified LaTeX manuscript:
```sh
./reproduce_all.sh
```
