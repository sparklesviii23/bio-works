# Alzheimer's Digital Brain Study — Phase 2: Mechanism Discovery Report

> **Provenance Standard:** Every claim below carries an explicit evidence label:
> - **`[OBSERVED HUMAN]`** — directly computed from public human datasets (Dallas Lifespan Brain Study `ds004856`, Mayo PET–Autopsy `Zenodo 12706107`, ENIGMA HCP `68×68` connectome, ClinicalTrials.gov `NCT05738486`) or verified published trial/cohort summaries.
> - **`[INFERRED UNDER ASSUMPTIONS]`** — mathematical bounds, competing-model holdouts, minimax decision regret, or Monte Carlo Value-of-Information under explicitly stated assumptions.
> - **`[SYNTHETIC DIGITAL BRAIN]`** — controlled virtual-brain experiments (paired ablations, model recovery, virtual exchanges) designed to test identifiability, never presented as human biological proof.

---

## Three Answers in Plain English

### Question A — Does amyloid hurt synapses directly, speed up tau spread across the brain, or both?

- **Plain-English answer:** **Both local routes remain live in humans, and we cannot yet split the exact percentage between them from published group averages alone.** `[INFERRED UNDER ASSUMPTIONS]`
- **What happens, where, and when:**
  - Clearing amyloid produces a measurable clinical gap by **month 6** (`0.17` CDR-SB points in CLARITY AD), which is much earlier than a pure, slow, upstream-only cascade predicts if amyloid had no ongoing local effect. `[OBSERVED HUMAN]`
  - In real human brains (`Mayo PET–Autopsy, N=248`), standard tau PET scans in the **frontal lobe** stay nearly flat through Braak stages 0–IV (`~1.11–1.18 SUVR`) and only spike late (Braak V–VI), while the **entorhinal/temporal cortex** rises earlier. So a near-zero frontal tau change in TRAILBLAZER-ALZ 2 (`-0.0041 SUVR`) does **not** prove amyloid acts without tau. `[OBSERVED HUMAN]`
  - In CLARITY AD, **meta-temporal tau PET** actually dropped (`-0.071 SUVR`, 95% CI `-0.127` to `-0.016`) — `17×` larger than TRAILBLAZER-ALZ 2's frontal tau number. Once we propagate real uncertainty in both the PET scan and the tau-to-memory slope (`β ∈ [2, 6]`), temporal tau changes alone can explain anywhere from **`~9%` to `99%`** of the 18-month clinical benefit under a linear path, and even less (`0%` lower bound) if tau separates late. `[INFERRED UNDER ASSUMPTIONS]`
  - On the soluble side (`trajectories/dual/`), a drug can make **total measured soluble amyloid rise by `+59%`** while **free toxic amyloid falls sharply** — two opposite biological stories that look identical to a standard total-protein assay (verified to `1.11 × 10⁻¹⁵`). `[INFERRED UNDER ASSUMPTIONS]`
- **What changed from our prior report:**
  1. **Prior network claim downgraded:** The old two-region model hardcoded connection weights (`0.85` vs `0.12`). Testing a **real human connectome** (ENIGMA HCP `68×68` structural and functional matrices) on real longitudinal human tau PET (`DLBS ds004856`, `30` paired subjects × `33` bilateral regions) yielded a **clean null** (`ENIGMA SC r = 0.315` vs rewired null `0.334`, **`p = 0.985`**) — healthy aging cohorts have too few `A+T+` spreaders (`n = 2` at Wave 2, `n = 6` at Wave 3) to validate network spread. `[OBSERVED HUMAN]`
  2. **Prior tau-integral lower bound corrected:** Our earlier report called the quadratic area `(1/3) τ ΔT` a minimum. That is mathematically false for general monotone paths (`ΔT(t) = ΔT (t/τ)^p` gives area `→ 0` as `p → ∞`), so the true monotone lower bound is **`0`**. `[INFERRED UNDER ASSUMPTIONS]`
  3. **Prior model-recovery accuracy corrected:** Allowing separate nuisance multipliers for memory, tau PET, and synaptic protein (instead of one shared multiplier) dropped 0/6/18-month recovery accuracy from **`43–62%` down to `21–30%`** (`65–78%` undecided), showing that group-average curves alone are much harder to separate than previously claimed. `[SYNTHETIC DIGITAL BRAIN]`
- **What would overturn this:** Individual-level linked 6-month regional tau PET + free-vs-bound soluble amyloid + synaptic fluid markers (e.g., CSF/plasma `YWHAG:NPTX2`, `SV2A PET`) from CLARITY AD or a new randomized substudy.

---

### Question B — What actually drives ARIA-E brain swelling during amyloid clearance, and does slower early clearance keep the full memory benefit?

- **Plain-English answer:** **Total cumulative plaque removed is NOT what drives ARIA-E — early clearance rate / early vascular vulnerability is.** However, we **cannot** tell from existing 4-arm aggregate trials whether early ARIA-E drops off because **blood vessels heal** or because **the most fragile vessels (CAA frailty) suffer ARIA-E first and drop out of the susceptible pool**. And critically, **we still do not have randomized human proof that gradual titration preserves full cognitive benefit.** `[OBSERVED HUMAN + INFERRED UNDER ASSUMPTIONS]`
- **What happens, where, and when:**
  - In pooled donanemab RCTs (`PMID 40063015`), **`58.3%`** (`144 / 247`) of first ARIA-E events occur by infusion 3 — note the exact denominator is **among ARIA-E cases**, not all treated patients (`24.4%` overall incidence). `[OBSERVED HUMAN]`
  - In TRAILBLAZER-ALZ 6 (`NCT05738486`), modified gradual titration cut ARIA-E by **`35–42%`** while achieving nearly identical plaque clearance — cleanly **refuting** a pure cumulative-exposure risk model (`held-out w52→76 RMSE = 0.0514`, worst of 5 models). `[OBSERVED HUMAN]`
  - **Audit discovery on ClinicalTrials.gov (`NCT05738486`):** All `8` registered outcome measures are ARIA-E, ARIA-H, amyloid PET, PK, and anti-drug antibodies. **Zero longitudinal cognitive outcomes are registered** (`any_longitudinal_cognitive_outcome_registered = false`). `[OBSERVED HUMAN]`
  - **Competing-model tie:** A **heterogeneous CAA frailty model with ZERO vessel healing** reproduces **`70.4%`** of events in the first 20% of follow-up and achieves the **best held-out arm prediction** (`dose_skipping RMSE = 0.0308` vs vascular healing `0.0328`), whereas on the **held-out `52→76w` time window**, an early inflammatory window (`0.0024`) and vascular healing (`0.0070`) beat pure frailty (`0.0404`). `[INFERRED UNDER ASSUMPTIONS]`
  - **Off-treatment durability (`PMID 43150900`):** After stopping therapy, plaques reaccumulate slowly at **`2.4 CL/yr`** (`95% CI 2.2–2.6`), with **`89%`** staying below `24.1 CL` through week 154. `[OBSERVED HUMAN]`
- **What changed from our prior report:**
  1. **Vascular healing is no longer the sole explanation:** We proved mathematically and on TRAILBLAZER-ALZ 6 holdout that **depletion of susceptible CAA-fragile vessels (zero healing)** explains the early ARIA-E cluster just as well on cross-arm prediction.
  2. **Decision regret under model uncertainty:** Across 4 plausible disease-plus-vascular worlds, an early front-loaded clearance curve has lower worst-case theoretical regret (`0.215`) than gradual ramp-up (`1.168`) *if* cognitive benefit depends on early cascade interruption — proving why a **randomized noninferiority trial with cognition** (not dosing assumptions) is essential. *(No clinical dosing advice or patient-level rules are made here.)* `[INFERRED UNDER ASSUMPTIONS]`
- **What would overturn this:** A 2-arm randomized head-to-head trial (standard vs gradual ramp-up, `N ≈ 1,200–1,500`) powered for 18-month CDR-SB and delayed-recall noninferiority (`margin ≤ 0.15 CDR-SB`) with identical MRI surveillance and baseline CAA/APOE4 stratification.

---

### Question C — Why do some people stay mentally sharp despite heavy Alzheimer's pathology?

- **Plain-English answer:** **Resilience is real, but a huge share of "apparent resilience" in real human longitudinal cohorts is simply an unobserved time window before decline shows up.** When we separate *predicting who will stay sharp* from *understanding why they stay sharp*, **synaptic integrity** (`YWHAG:NPTX2`, `SV2A`) is the #1 living predictor, while **reduced glial synaptic engulfment + lower co-pathology (vascular/TDP-43)** lead as underlying mechanisms. `[OBSERVED HUMAN + INFERRED UNDER ASSUMPTIONS]`
- **What happens, where, and when:**
  - **Real human visit-hiding validation (`DLBS ds004856`, `N = 201` 3-wave adults):** Among real adults who looked cognitively stable from Wave 1 to Wave 2 (`n = 153`), hiding Wave 3 (`~5 years` later) masked **`47.7%`** flipping to `≥ 0.5 SD` decline (`14.4%` flipping to `≥ 1.0 SD`), rising to **`51.7%`** in adults aged `70+` (`n = 58`). This directly confirms in real humans — without relying on synthetic post-death simulations — that sparse visit intervals create massive false-resilience classifications. `[OBSERVED HUMAN]`
  - **Real human held-out Wave 3 prediction (`DLBS ds004856`):** In predominantly healthy aging, simple last-value carry-forward (`M0 R² = 0.679`) **beat** amyloid/cascade models (`M3 R² = 0.655`) for predicting future memory (`LetNumSeqTot5`, `n_test = 34`), whereas longitudinal structural MRI + amyloid + white-matter hyperintensities (`WMH`) dramatically improved **cortical thickness** prediction (`M0 R² = 0.049` → **`M2 R² = 0.675`**). Smooth vs sharp-cliff models tied (`RMSE 0.697` vs `0.700`). `[OBSERVED HUMAN]`
  - **Landmark-survival bug fixed:** Our prior synthetic age-`90+` benchmark accidentally scored people who had **already died before the `1.5`-year prediction landmark (`38.0%` of the cohort)**. Restricting strictly to individuals alive and observable at `t = 1.5 yr` confirms that synaptic change (`ΔSV2A`, `ΔYWHAG:NPTX2`) still lifts held-out `R²` sharply (`-0.23` → `+0.33` to `+0.51` in age `90+`) — *only* if assay noise stays low; reversing the noise assumption collapses `YWHAG` back to `-0.14`. `[SYNTHETIC DIGITAL BRAIN]`
- **What changed from our prior report:**
  1. Replaced the simulation-only `22.9%` near-death claim with **real human DLBS visit-hiding (`47.7%` all ages / `51.7%` age `70+`)**.
  2. Fixed the **alive-at-landmark bug** (`38.0%` excluded in age `90+`) and proved predictor rankings reverse if biomarker noise assumptions are flipped.
  3. Split **Prospective Predictor Ranking** (led by CSF `YWHAG:NPTX2`, `PMID 40164724`, `N=3,397`) from **Mechanistic Explanation Ranking** (led by reduced glial synaptic engulfment in postmortem Braak III–IV, `PMID 37812432`) and highlighted their concrete disagreement: `YWHAG:NPTX2` may be a *downstream readout* of active synaptic loss rather than an upstream shield, while `sTREM2` is mechanistically compelling postmortem yet weak as a single-timepoint predictor (and null in AD Mendelian randomization, `PMID 35382840`).
- **What would overturn this:** Paired longitudinal `SV2A PET` + `CSF/plasma YWHAG:NPTX2` + `sTREM2` + `6-month` cognitive follow-up to autopsy in age `85–90+` cohorts (ROSMAP / 90+ Study / NACC).

---

## 1. Compact 5-Point Audit of Prior Work

All 29 prior automated tests across `trajectories/`, `trajectories/dual/`, `three_questions/`, and `sex_difference_study/` were verified intact (`29/29 passed`) before opening Phase 2. Auditing the 5 methodological weaknesses identified in `results/prior_audit.json`:

| # | Prior Issue | Audit Verdict | Phase 2 Correction & Result |
|---|---|---|---|
| **1** | Arbitrary two-region weights (`0.85` vs `0.12`) in `part_a_mechanisms.py` | `CIRCULAR_PRIOR_ASSUMPTION` | Tested real **ENIGMA HCP `68×68` SC & FC** matrices against local, uniform, and 200 rewired nulls on real **DLBS W2→W3 tau PET** (`30` subjects × `33` regions) → **Null (`p = 0.985`)** in healthy aging. |
| **2** | Single shared scalar multiplier in model recovery + `n_obs = 2` for `D1` | `OVERCONSTRAINED_SHARED_MULTIPLIER` | Replaced with **modality-specific nuisance multipliers** + independent `D`/scale jitter → recovery dropped from `43–62%` to **`21–30%`** (`65–78%` undecided). |
| **3** | Claimed `(1/3) τ ΔT` (quadratic path) is the tau-integral minimum | `MATHEMATICALLY_FALSE_AS_UNIVERSAL_MINIMUM` | Proved counterexample `ΔT(t) = ΔT (t/τ)^p` gives area `τ ΔT / (p+1) → 0`. True monotone bound is **`[0, τ ΔT]`**; propagated PET & `β` uncertainty across CLARITY AD meta-temporal (`-0.071`), whole-cortex (`-0.035`), and TRAILBLAZER-ALZ 2 frontal (`-0.0041`). |
| **4** | Single vascular healing model; `90+` landmark bug (`t_death ≤ 1.5y` not filtered) | `ENCODED_ASSUMPTIONS_AND_LANDMARK_FILTER_BUG` | Pitted **5 competing vascular models** (including zero-healing CAA frailty); filtered `38.0%` dead-before-landmark in age `90+` and tested reversed biomarker noise. |
| **5** | Hardcoded `9.2 / 6.4` data-release scores; `22.9%` near-death error simulation-only | `HARDCODED_SCORES_AND_SIMULATION_ONLY_ERROR` | Replaced with **Monte Carlo Value-of-Information** across 6 designs with 95% CIs under 4 weight schemes, plus **real human DLBS visit-hiding (`47.7%` / `51.7%`)**. |

---

## 2. Real Human Longitudinal Validation: DLBS (`ds004856`) & ENIGMA HCP

![Figure 1: Real Human DLBS Held-Out Wave 3 Predictions & ENIGMA HCP Network Test](figures/fig1_dlbs_human_validation.png)

### Cohort & Upstream Schema Audit (`[OBSERVED HUMAN]`)
- **Dataset:** OpenNeuro `ds004856` (Dallas Lifespan Brain Study), `N = 464` participants (`19` downloaded public source files SHA-256 hashed in `results/source_inventory.json`).
- **Upstream Schema Discovery:** In `ds004856`, `Construct4_EpisodicMemory.xlsx` contains sheets `WorkingMemory_W1/W2/W3` (identical columns to `Construct2_WorkingMemory.xlsx`). `DMS12SecTot8` and `SRMTot9` were collected only at Wave 1 (`n = 463`, `W2 = 0`, `W3 = 0`); true 3-wave longitudinal cognition is **`LetNumSeqTot5`** (`paired W2→W3 = 201`) and **`MMSE`** (`204`, `48.0%` at ceiling `30/30` in W2).
- **Modality Overlap & `A+T+` Scarcity:** Paired W2→W3 structural MRI `n = 176`, paired W2→W3 tau PET `n = 30`, W2 `A+` (`GlobalSUVR ≥ 1.11`) `n = 39`, W2 `T+` (`TemporalMetaSUVR ≥ 1.22`) `n = 10`, **W2 `A+T+` `n = 2`**, **W3 `A+T+` `n = 6`**.

### Strictly Frozen Pre-Test Wave 3 Holdout (`results/frozen_predictions_before_test.json`)

| Target (Held-Out Wave 3) | `n_train / n_test` | `M0` Last Value `R²` | `M1` Demo+Base `R²` | `M2` Longit.+A/WMH `R²` | `M3` Cascade `R²` | Key Finding |
|---|---:|---:|---:|---:|---:|---|
| **Memory (`LetNumSeqTot5`)** | `79 / 34` | **`0.679`** | `0.670` | `0.634` | `0.655` | Healthy aging failure mode: cascade does not beat last-value |
| **Temporal Tau (`SUVR`)** | `21 / 9` | `0.797` | `0.748` | `0.733` | **`0.807`** | Small `n_test=9` yields wide CI (`-1.57` to `0.92`) |
| **Cortical Thickness (`mm`)** | `71 / 31` | `0.049` | `0.613` | **`0.675`** | `0.640` | Longitudinal MRI + amyloid + WMH adds massive signal |

### Real Human Connectome Propagation Test (`ENIGMA HCP 68×68` × `DLBS W2→W3 Tau`, `30` subjects × `33` bilateral regions)
- Leave-one-region-out correlation: `local_only r = 0.3253`, `ENIGMA SC r = 0.3150`, `ENIGMA FC r = 0.3192`, `uniform_global r = 0.3350`, `rewired SC null mean = 0.3337` (`95th pct = 0.3529`, **`p = 0.9851` — NULL**).

---

## 3. Deep Mechanism Experiments (Questions A, B, and C)

![Figure 2: Question A — Mayo PET Floor, Pathway Ablations, and Corrected Model Recovery](figures/fig2_mechanism_ablations_recovery.png)

![Figure 3: Question B — Five Competing Vascular Models and Minimax Decision Regret](figures/fig3_vascular_competing_regret.png)

![Figure 4: Question C & Synthesis — Real Human Visit-Hiding, Alive-at-Landmark R², and Quantitative VOI](figures/fig4_resilience_rankings_voi.png)

---

## 4. Synthesis: Shared-Mechanism Transfer & Quantitative Value of Information

### Shared-Mechanism Transfer Test (`[SYNTHETIC DIGITAL BRAIN]`)
- **Vascular / CAA bridge (supported):** Shared vascular/CAA burden transfers strongly between Question B (`ARIA-E` risk, `r = 0.963`) and Question C (additive cognitive decline, `r = 0.359`), consistent with human `DLBS` WMH and `ROSMAP` vascular co-pathology.
- **Synaptic A↔C bridge (unproven in humans):** A frozen Question-C synaptic-vulnerability predictor transfers strongly to Question-A treatment response *only* if synaptic vulnerability is genuinely shared (`r = 0.468`), and drops to **`r = 0.001`** if apparent differences are enrollment-stage/reserve confounding.

### Quantitative Monte Carlo Value of Information (`results/part_d_synthesis.json`, replacing hardcoded `9.2 / 6.4`)

| Candidate Study / Data Design | Cost / Availability | Equal A/B/C VOI `[95% CI]` | Q-A Priority | Q-B Priority | Q-C Priority |
|---|---|---:|---:|---:|---:|
| **3. Randomized timing trial + cognition** | New Phase 3b/4 RCT (high) | **`0.343`** `[0.300, 0.383]` | `0.274` | **`0.517`** | `0.238` |
| **1. Linked RCT release (CLARITY + TB2)** | Existing data (DUA, low) | **`0.309`** `[0.258, 0.359]` | **`0.330`** | `0.323` | `0.273` |
| **4. Early 6m regional tau PET in RCT** | New substudy (med-high) | `0.220` `[0.175, 0.260]` | `0.295` | `0.192` | `0.174` |
| **5. Paired SV2A + sTREM2 + YWHAG cohort** | New cohort (med) | `0.191` `[0.151, 0.230]` | `0.164` | `0.127` | **`0.283`** |
| **6. Denser 6m follow-up age 90+ autopsy** | Cohort extension (med) | `0.155` `[0.118, 0.188]` | `0.105` | `0.113` | `0.246` |
| **2. CLARITY covariance + FDA Tables 8–9** | Existing data (very low) | `0.097` `[0.073, 0.122]` | `0.150` | `0.075` | `0.067` |

> **Critical Caveat:** Releasing existing trial data (`Design 1`) is the highest-value **zero-new-trial** action (and `#1` under Question-A priority), **but an existing release cannot create an uncollected visit** (e.g., 6-month tau PET in TRAILBLAZER-ALZ 2) or a missing randomized cognitive comparison (absent in TRAILBLAZER-ALZ 6).

### Gated Human Cohorts (Custodian Access Instructions)
To move beyond healthy-aging DLBS (`n=2–6` `A+T+`) to clinical `A+T+` individual trajectories, apply for data-use agreements at:
- **ADNI** (`adni.loni.usc.edu`): longitudinal amyloid PET, regional Flortaucipir tau PET, CSF/plasma p-tau & synaptic markers, CDR-SB/ADAS-Cog.
- **OASIS-3** (`sites.wustl.edu/oasisbrains`): longitudinal MRI, amyloid/tau PET, CDR trajectories.
- **A4 / LEARN** (`a4studydata.org`): preclinical `A+` randomized solanezumab + natural history trajectories.
- **ROSMAP / RADC** (`radc.rush.edu`) & **NACC** (`naccdata.org`): longitudinal cognition linked directly to quantitative neuropathology (tau Braak, TDP-43, CAA, Lewy, synapses).

---

## 5. Decision Table for Every Live Disagreement

| Live Disagreement | Competing Explanation 1 | Competing Explanation 2 | Different Quantitative Prediction | Independent Human Observation (If Available) | Verdict | Smallest Remaining Data Requirement |
|---|---|---|---|---|---|---|
| **Q-A1: Early 6m clinical gap** | Direct local amyloid synaptic toxicity (`M2`) | Rapid early temporal tau modulation (`M3`) | `M2` needs no 6m regional tau PET separation; `M3` requires early temporal tau separation before month 6 | CLARITY AD has `-0.071 SUVR` meta-temporal tau by 18m & PMDA Tables 54–56 show `97–114%` by 13m; **no 6m tau PET exists** | **Unresolved** (both fit 0/6/18m averages) | 6-month regional tau PET + synaptic fluid marker (`YWHAG:NPTX2`) in an amyloid-clearing RCT |
| **Q-A2: Rising total soluble amyloid** | Free toxic amyloid falls while antibody-bound pool swells (`b(1-ρ) > 0.252`) | Plaque dissolution releases active soluble oligomers (`b(1-ρ) < 0.252`) | Free-vs-bound assay drops sharply under (1) vs rises under (2); total assay is identical (`+59%`, diff `< 1e-15`) | Only total assays widely reported in trial summaries | **Unresolved** (exact algebraic equivalence) | Antibody-depleted free-oligomer vs bound-fraction CSF/plasma assay |
| **Q-A3: Network tau spread** | Structural connectome (`ENIGMA SC`) guides tau spread | Local vulnerability / uniform global drift | `ENIGMA SC` should beat degree-preserving rewired null (`p < 0.05`) | **DLBS `ds004856`** (`30` paired subjects): `SC r=0.315` vs rewired `0.334` (`p = 0.985`) | **Null in healthy aging** (underpowered for `A+T+`) | `A+T+` longitudinal regional tau PET (`ADNI` / `BioFINDER`) |
| **Q-B1: Why ARIA-E clusters early** | Blood vessels heal/adapt after plaque removal (`M1`) | Heterogeneous CAA frailty depletes fragile vessels with **zero healing** (`M2`) | `M2` wins held-out arm (`0.0308` vs `0.0328`); `M1/M5` win held-out `52→76w` window (`0.0070/0.0024` vs `0.0404`) | **TRAILBLAZER-ALZ 6 (`NCT05738486`)** refutes cumulative exposure (`M3`, `0.0514`), leaves `M1/M2/M5` tied | **Tied between healing, early window, & frailty** | Individual-level ARIA-E event times + baseline microbleed/CAA MRI + APOE4 |
| **Q-B2: Does gradual ramp-up keep full cognition?** | Gradual ramp-up preserves 18m memory benefit | Early cascade interruption requires front-loaded clearance | Under `M1` cascade, gradual ramp-up incurs `0.95` regret vs `0.00` for front-loaded | **CT.gov `NCT05738486`** has **zero** registered cognitive outcomes | **Unproven in humans** | 2-arm randomized noninferiority trial (`N ≈ 1,200–1,500`, 18m CDR-SB margin `≤ 0.15`) |
| **Q-C1: Apparent resilience vs hidden decline** | Genuine biological protection (synapses/glia) | Sparse visit intervals hide decline before follow-up or death | Real visit-hiding should flip a large fraction of W1→W2 "stable" adults | **DLBS `ds004856`** (`N=201`): **`47.7%`** all ages (**`51.7%`** age `70+`) flip to `≥ 0.5 SD` decline at W3 | **Both operate** (measurement gap confirmed in humans) | `6-month` cognitive cadence in age `85–90+` autopsy cohorts |
| **Q-C2: Predictor vs Cause in resilience** | `CSF YWHAG:NPTX2` is an active protective pathway | `YWHAG:NPTX2` is a downstream readout of synaptic loss while glial sparing is upstream | Upstream mediator shows genetic/MR causality & precedes `SV2A` loss; downstream readout tracks active loss | `YWHAG:NPTX2` `#1` prospective predictor (`PMID 40164724`); glial sparing `#1` postmortem (`PMID 37812432`); `sTREM2` MR null (`PMID 35382840`) | **Separated** (predictor ≠ established cause) | Paired longitudinal `SV2A PET` + `YWHAG:NPTX2` + `sTREM2` + genetics |

---

## 6. Interactive Offline Digital Brain Lab & One-Command Reproduction

- **Interactive Offline Lab:** Open [lab.html](lab.html) directly in any browser (zero internet / CDN calls; all verified Phase 2 JSON data embedded inline). Explore the **Real Human DLBS Explorer**, **Question A Pathway Ablator**, **Question B Vascular & Regret Lab**, **Question C Virtual Exchange & Visit-Hiding Lab**, and **VOI Weighting Explorer**.
- **One-Command Full Reproduction:**
  ```sh
  sh mechanism_discovery/run.sh
  ```
  Re-runs all 8 analysis/figure/lab scripts from scratch, executes all Phase 2 regression tests (`test_mechanism_discovery.py`), and verifies all 29 prior repository tests remain green.
