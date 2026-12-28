# Mathematical Foundations of the Amyloid–Tau Cascade, Clearance Kinetics, and Cognitive Resilience in Alzheimer's Disease

**Unified Formal-Verification, Empirical Reanalysis, and Digital Brain Study**

---

## Plain-Language Summary (What We Asked & What We Found)

### What We Asked
Alzheimer's research has wrestled with four big mysteries that often look contradictory on the surface:
1. **Why do 24–44% of sharp, healthy older adults have brains full of amyloid plaques**, and **why do powerful drugs that wipe out amyloid slow memory loss by only ~27–36% over 18 months?**
2. **Does amyloid injure brain connections (synapses) directly, speed up tau spread across the brain, or both?**
3. **Is there a "best speed" to clear amyloid out of the brain without causing brain swelling (ARIA-E)?**
4. **Why do some people stay completely sharp even when their brains are full of both amyloid and tau?**

We combined **exact computer-verified mathematics (Lean 4 + Mathlib)**, **reanalysis of real human clinical trials and cohorts**, and an **in-silico digital brain test-lab** to see what the numbers actually prove — and what cannot be proven from one-time brain scans alone.

> **Important note:** This is a mathematical, empirical-reanalysis, and *in silico* modeling study — not a wet-lab discovery and not medical or dosing advice. Every simulated number is explicitly labeled as synthetic and requires validation in individual-level human studies.

---

### What We Found (in Everyday Terms)

#### 1. The "Amyloid Paradox" Is a Mathematical Speed Limit (Not Proof Amyloid Is Fake)
Imagine Alzheimer's is a **forest fire**: **amyloid** is the box of matches lighting sparks, and **tau** is the fire spreading through the forest (**memory loss**).
- **Why ~27–36% slowing is the speed limit (`AM1`, `AM7`, `AM8`):** If a fire has been burning for **$D$ years** before firefighters arrive, and they instantly confiscate 100% of the matches on Day 1, the fire already burning keeps burning for the next 18 months ($\tau = 1.5\text{ yr}$). We proved a universal speed limit:
  $$\text{Max possible slowing} < \frac{\tau}{2D + \tau}$$
  With $D = 2\text{ yr}$ of prior tau buildup, that ceiling is **`27.3%`** — matching **lecanemab (`27.1%`)** and **donanemab (`28.9%` overall; `35.6%` in lower-tau patients)**, while slow clearance compresses slowing to ~4–8% (matching **gantenerumab `6–8%`**).
- **Why 24–44% of healthy older people have heavy amyloid (`AM2`, `AM3`):** Even if amyloid were 100% guaranteed to cause dementia eventually, it has a 10–15 year slow fuse. Under normal age-75 mortality ($1 - e^{-\mu L}$), **~38% of amyloid-positive people pass away cognitively sharp before the fuse finishes burning**.
- **Why one-time brain scans can't settle causality (`AM4`, `AM5`, `AM6`):** We proved that a causal trigger, an innocent bystander, and a protective sink produce the **exact same** one-time scan statistics — only removing amyloid separates them. And explaining away the entire trial benefit through ARIA-E unblinding would require an implausible **3.2–4.1 CDR-SB points of bias per affected patient**.

#### 2. Real Brains Are Nonlinear — and Early Trial Separation Points to Ongoing Cortical Amyloid Action (`AM9–AM12`, Question A)
- When we move from a straight-line model to a **4-region connected brain** (`AM9–AM12`), adding even a single anatomical relay hop tightens the speed limit to $\tau^2/(3D^2+3D\tau+\tau^2)$, crushing a "Braak-I-only match" to **`0.13%`** slowing at early symptomatic AD.
- In **CLARITY AD**, the drug and placebo curves separate **much earlier** (weeks 27 and 53) than a pure upstream-only cascade allows (`0.172` vs ceiling `0.053` at week 27; `0.366` vs `0.203` at week 53; and pure cognition `ADAS-Cog14` is even more front-loaded: `0.641` vs `0.168`).
- In the open **93-person ADNI dataset** (`PMID 38172114`), higher synaptic marker **CSF GAP-43** amplifies amyloid-linked tau growth strongly in **tightly connected regions** (`Q1: +0.0125` SUVR/yr per 50 CL) and almost not at all in **weakly connected regions** (`Q4: +0.0014`).
- **Takeaway:** Amyloid is very likely still doing **local damage in the cortex** (injuring synapses directly, accelerating tau spread, or both). Adding a **synaptic biomarker** to 0/6/18-month memory and regional tau PET lifts synthetic mechanism recovery from **`43.1%` → `61.5%`** (beating an extra 12-month visit at `55.7%`).

#### 3. Clearance Speed Flips Once You Include Blood-Vessel Healing (Question B)
- Under a **naive static risk model** ($\int u^2\,dt$), clearing amyloid as fast as possible on Day 1 wins mathematically (exact Euler–Lagrange Pareto frontier verified numerically to `1.3 × 10⁻⁵`).
- Under a **biophysical model** separating brain plaque from **blood-vessel amyloid (CAA)** with finite vessel healing, front-loading hits packed vessel walls on Day 1 and spikes vascular stress (matching the real trial finding that **58.3%** of first ARIA-E events hit by infusion 3, `PMID 40063015`). A **gradual ramp-up** cuts peak vascular stress by **43%** while clearing the exact same total plaque.
- **TRAILBLAZER-ALZ 6 (`N = 843`)** backs up the safety side: modified titration cut ARIA-E from **`23.7% → 13.7%`** (24w) and **`24.2% → 15.6%`** (76w, RRR `34.6%`), and symptomatic ARIA-E from **`4.8% → 2.8%`**, with nearly identical plaque reduction (`-70.9 vs -72.1 CL` at 76w). **Crucial gap:** TRAILBLAZER-ALZ 6 reported **no cognitive scores**, so equal plaque removal does not yet prove equal memory benefit.

#### 4. Three Completely Different Resilient Brains Look Identical Today (Question C)
- Knowing only a baseline scan and crossing time ($T^* = R/v$) cannot separate:
  1. **Greater Cognitive Reserve (`Person R`):** a bigger "backup battery" that is already silently draining (synapses already falling at year 1).
  2. **Adaptive Microglial Response (`Person G`):** immune cells (`sTREM2`) shifting *before* sparing synapses.
  3. **Intrinsically Slower Synaptic Loss (`Person S`):** tougher synapses even without special microglial activation.
- **Best-supported living predictor today:** CSF **YWHAG:NPTX2** (`PMID 40164724`, `N = 3,397` CSF). **Most informative untested measurement:** longitudinal **SV2A PET** (`[11C]UCB-J`). Postmortem glial synapse engulfment (`PMID 37812432`, `N = 40`) cannot be read directly in living people.
- **Age 90+ is a different regime:** Non-AD co-pathologies and competing mortality drop held-out dual-biomarker $R^2$ from **`0.737`** (ages 66–86) to **`0.465`** (90+), naive Kaplan–Meier overestimates 5-year impairment by **`+26.2` percentage points**, and a last-visit-to-death gap > 1.5 yr creates **`22.9%`** false "resilience near death" (anchored to NACC 2025, `PMID 41123078`, `N = 13,999`).

#### 5. The #1 Most Valuable Next Step for the Field
Opening and linking **individual-level longitudinal data from existing randomized trials (CLARITY AD + TRAILBLAZER-ALZ 2)** — pairing 0/6/12/18-month memory subtests, regional tau PET, amyloid kinetics, ARIA MRI timing, and stored synaptic proteomics (`YWHAG:NPTX2`, `GAP-43`, `sTREM2`) — scores **`9.2/10`** across all three questions (vs **`6.4/10`** for a new observational SV2A cohort) because it solves Question A's missing covariance/mediation, Question B's missing clearance-speed-to-cognition link, and Question C's randomized resilience calibration all at once.

---

## Core Formally Verified Results (Lean 4 + Mathlib)

All twelve headline theorems (`AM1–AM12`) in `formal_verification/AmyloidResearch/` and the exact rational timing certificates in `trajectories/Certificate.lean` compile with zero `sorry`, zero warnings, and standard axioms only:

| ID | Lean Module | Result |
|---|---|---|
| `AM1` | `CascadeCeiling.lean` | Parameter-free slowing ceiling $\mathrm{RCS} < \tau/(2D+\tau)$, strictly decreasing in baseline tau $T_0$. |
| `AM2–AM3` | `AsymptomaticAndTipping.lean` | Competing-mortality asymptomatic prevalence $1-e^{-\mu L} \in (0,1)$, strictly increasing with reserve $R$. |
| `AM4–AM5` | `CausalIdentifiability.lean` | Exact cross-sectional covariance equivalence of cascade/bystander/sink; strict interventional sign separation. |
| `AM6` | `AsymptomaticAndTipping.lean` | Exact ARIA-E unblinding tipping point ($B^* = 4.13$ CLARITY AD; $3.20$ TRAILBLAZER-ALZ 2). |
| `AM7–AM8` | `CascadeCeiling.lean` | Gradual exponential clearance penalty and additive non-AD co-pathology attenuation $(1-\omega)$. |
| `AM9` | `NonlinearBrain.lean` | Any direct soluble A$\beta$ synaptotoxicity ($\gamma > 0$) strictly breaks the $\delta\tau/(2D+\tau)$ ceiling. |
| `AM10` | `NonlinearBrain.lean` | Logistic carrying-capacity tau saturation drives late-stage clearance benefit linearly to zero. |
| `AM11` | `NonlinearBrain.lean` | Single anatomical relay hop tightens ceiling strictly to $\delta\tau^2/(3D^2+3D\tau+\tau^2)$. |
| `AM12` | `NonlinearBrain.lean` | Hill cognitive-reserve function yields silent plateau ($C'(0)=0$) and peak sensitivity near tipping scale $R$. |
| `Cert` | `trajectories/Certificate.lean` | Exact rational lower bounds (`153/1300` quadratic; `21/500` linear) for CLARITY AD early-visit gaps. |

---

## Unified Repository Structure

```text
amyloid-paradox-identifiability/
├── README.md                                  # Unified plain-language summary, theorems, and reproduction guide
├── reproduce_all.sh                           # Single-command end-to-end reproduction script
├── manuscripts/
│   ├── alzheimer_unified_study.{tex,pdf}      # Unified publication-quality manuscript (all parts + Q A/B/C)
│   ├── amyloid_paradox.{tex,pdf}              # Companion Part I manuscript (AM1-AM8)
│   └── nonlinear_brain_theory.{tex,pdf}       # Companion Part II manuscript (AM9-AM12)
├── formal_verification/                       # Lean 4 + Mathlib v4.34.0-rc1 proofs (AM1-AM12)
├── data/published_trials.json                 # Verified PubMed trial and cohort summary statistics
├── literature/verified_bibliography.bib       # Verified BibTeX bibliography (30 PubMed/PMC references)
├── scripts/
│   ├── run_amyloid_analysis.py                # Part I empirical reanalysis + figures 1-3
│   └── digital_brain_simulator.py             # Part II 4-region Braak connectome simulator + figures 4-6
├── trajectories/                              # 93-person ADNI GAP-43 reanalysis, timing bounds, lab.html, Certificate.lean
├── three_questions/
│   ├── REPORT.md                              # Focused Three-Questions report (plain English + derivations)
│   ├── literature_verified.json               # Verified PubMed/PMC/FDA metadata, schedules & null findings
│   ├── part_a_mechanisms.py                   # Q-A: traceability, fast/pulse/turnover, M1-M4 & model recovery
│   ├── part_b_clearance.py                    # Q-B: Euler-Lagrange frontier, vascular healing & TRAILBLAZER-ALZ 6
│   ├── part_c_resilience.py                   # Q-C: matched A+T+ brains, 90+ competing risk & causal benchmark
│   ├── make_figures.py                        # Generates three_questions/figures/fig1-fig3.{png,pdf}
│   ├── test_three_questions.py                # Automated verification suite for Parts A, B, and C
│   └── run.sh                                 # Standalone Three-Questions runner
├── figures/                                   # Part I & II figures (fig1-fig6.{pdf,png})
├── results/                                   # Machine-readable JSON outputs
└── tests/test_amyloid_paradox.py              # Base automated pytest verification suite
```

## One-Command Reproduction

```bash
chmod +x reproduce_all.sh
./reproduce_all.sh
```

Requires Lean 4 (`v4.34.0-rc1`), `uv`, and `tectonic`. All clinical trial and cohort statistics are derived from publicly indexed NCBI PubMed/PMC records and FDA clinical review documents; every simulated dataset is explicitly labeled as synthetic.
