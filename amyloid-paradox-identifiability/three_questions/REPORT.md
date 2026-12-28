# Three Questions About Alzheimer's Disease

**Digital Brain Investigation — Derivations, Verified Human Evidence, and Reproducible Simulations**

> **Provenance rule:** Every number, table, and figure panel in this folder separates **observed published summaries** (`OBSERVED_PUBLISHED_SUMMARY`), **digitized FDA graph points** (`DIGITIZED_FDA_GRAPH`), **analytical bounds** (`INFERRED_BOUND`), and **computer simulations** (`SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA`). No restricted patient-level records were accessed, and Part B contains zero drug doses, infusion schedules, or personal safety thresholds.

---

## Three Direct Answers in Plain English

### A. Does amyloid injure synapses directly, accelerate cortical tau spread, or both?
**The evidence favors *at least one local cortical pathway* (and most likely both working together), NOT a pure "light the match once and walk away" cascade — but certainty is moderate, not final.**
- The famous **27–36% slowing at 18 months** by itself does *not* prove local brain action: our original upstream-only model (`AM1`) can hit 27–36% just by adjusting how long tau was building up beforehand (`1.3–2.4` years).
- What *does* challenge the pure upstream model is **how early the curves separate**. In CLARITY AD, the pure-cascade ceiling allows at most `0.053` CDR-SB points at week 27 (6 months) and `0.203` at week 53 (12 months), yet the observed gaps are **`0.172`** and **`0.366`** (and pure cognition, ADAS-Cog14, is even more front-loaded: **`0.641`** at week 27 vs ceiling **`0.168`**). Still, because we lack the exact covariance matrix of arm differences across visits, correlated noise (`AR(0.6)`/`CS(0.5)`/`independent`) leaves p-values around `0.06–0.14` (only stronger correlations like `AR(0.85)`, `CS(0.8)`, or Brownian reach `p = 0.001–0.013`).
- Meanwhile, the open 93-person ADNI dataset (`PMID 38172114`) shows higher CSF GAP-43 amplifies amyloid-linked tau growth strongly in **tightly connected regions** (`Q1: +0.0125` SUVR/yr per 50 CL) and almost not at all in **weakly connected regions** (`Q4: +0.0014`), matching local amyloid-accelerated tau spread — though it is observational and non-randomized.
- **What would change my mind:** An unrounded randomized trial showing (i) early separation actually fits inside the quadratic bound once covariance and ARIA/dropout are accounted for, *and* (ii) Q1 regional tau slowing explains ≥ 80% of cumulative memory benefit with no residual.

### B. Is there a best theoretical speed of amyloid clearance?
**Yes conceptually — and the answer flips completely depending on how you model blood-vessel risk.**
- Under a **naive static risk model** (cost proportional to $\int u(t)^2\,dt$), front-loading clearance early always wins mathematically because you protect the brain for more remaining months. We proved the exact closed-form Pareto curve and verified it numerically to `1.3 × 10⁻⁵`.
- Under a **biophysical two-compartment model** that separates brain plaque from **blood-vessel amyloid (CAA)** and gives blood vessels a finite **healing speed**, front-loading fails badly: hitting full vessel amyloid at day 1 causes an early vascular-stress spike (`peak V = 0.143` moderate CAA, `0.235` high CAA — matching the real observation that **58.3%** of first ARIA-E events in donanemab trials hit by the 3rd infusion, `PMID 40063015`). A **gradual ramp-up** cuts peak vascular stress nearly in half (`0.081` moderate, `0.133` high CAA) while removing the exact same total plaque by the end.
- **TRAILBLAZER-ALZ 6 (`N = 843`) backs up the safety half:** gradual modified titration cut ARIA-E from **`23.7% → 13.7%`** at 24 weeks (**`42%` RRR**) and **`24.2% → 15.6%`** at 76 weeks (**`34.6%` RRR**), and cut symptomatic ARIA-E from **`4.8% → 2.8%`**, while achieving nearly identical plaque removal (`-57.0` vs `-59.1` CL at 24w; `-70.9` vs `-72.1` CL at 76w). **Big caveat:** TRAILBLAZER-ALZ 6 did **not** report clinical cognitive scores (CDR-SB/iADRS), so equal plaque removal does *not* prove equal cognitive benefit — our models predict anywhere from **`0%` difference** (pure reversible direct effect) to **`−26%` to `−38%` loss of benefit** (if early cumulative cascade injury dominates).
- **What would change my mind:** A randomized head-to-head trial with cognitive outcomes showing gradual ramp-up either fails to cut symptomatic ARIA-E/siderosis or loses > 20% of 18-month cognitive benefit.

### C. Why do some people remain sharp despite high amyloid and tau?
**Three completely different biological stories can look identical on a single brain scan and memory test today — and they only separate *before* decline if you track synapses and microglia over time.**
- Crossing time `T* = R / v` hides whether someone has a **bigger reserve buffer** (`R`), a **protective microglial response** (`M`) that dampens synapse loss, or **intrinsically tougher synapses** (low `v`).
- Matching all three at age 78, `95 CL`, tau `1.45 SUVR`, and `PACC = 0.0`, at year 1 (still cognitively sharp!) **Person R (reserve)** is already losing synapses (`SV2A = 0.874`, high injury marker `1.328`), **Person G (microglia)** spikes `sTREM2 = 0.879` *before* sparing synapses (`SV2A = 0.905`), and **Person S (slow loss)** has normal `sTREM2 = 0.0` yet preserves synapses (`SV2A = 0.940`).
- **Best-supported living predictor today:** CSF **YWHAG:NPTX2** (`PMID 40164724`, `N = 3,397` CSF), which captures substantial variance beyond tau PET, NfL, GAP-43, and neurogranin. **Most informative untested measurement:** longitudinal **SV2A PET** (`[11C]UCB-J`), paired with repeated sTREM2/YWHAG:NPTX2.
- **Extreme old age (90+) is a different ballgame:** Non-AD co-pathologies (vascular, TDP-43, Lewy bodies) and high competing mortality compress biomarker accuracy (in our NACC-anchored simulation, held-out dual-biomarker $R^2$ drops from **`0.737`** in ages 66–86 to **`0.465`** in 90+, naive Kaplan–Meier **overestimates 5-year impairment by `+26.2` percentage points**, and a last-visit-to-death gap > 1.5 yr creates **`22.9%` false "resilience near death"**).
- **What would change my mind:** If longitudinal CSF YWHAG:NPTX2 and ΔSV2A fail to add ≥ `0.05` out-of-sample $R^2$ beyond `Age + Cog + Amyloid + regional Tau` in an independent 90+ cohort.

---

## 1. Figures

### Figure 1 — Joint Memory–Tau Predictions, Equivalence Breaking & Model Recovery
![Question A Figure](figures/fig1_joint_memory_tau.png)

### Figure 2 — Clearance Timing, Benefit–Risk Trade-Off & TRAILBLAZER-ALZ 6 Check
![Question B Figure](figures/fig2_benefit_risk_tradeoff.png)

### Figure 3 — Matched A+T+ Brains Before Decline, Competing Mortality & Predictive Benchmarks
![Question C Figure](figures/fig3_matched_brains_before_decline.png)

---

## 2. Key Quantitative Results & Derivations

### Part A — Trial Traceability (`OBSERVED_PUBLISHED_SUMMARY`)
Pure cognition vs. cognition+function vs. daily function show that the 18-month percentages alone can all be fit by upstream `AM1` with $D \in [1.29, 2.44]$ years:

| Trial & Population | Weeks | Outcome | Domain | Placebo | Treatment | Abs. Diff | % Slowing | AM1 $D$ (yr) |
|---|---:|---|---|---:|---:|---:|---:|---:|
| CLARITY AD (FAS+) | 79 | CDR-SB | cog + func | 1.663 | 1.213 | 0.451 | 27.12% | 2.016 |
| CLARITY AD (FDA FAS) | 79 | CDR-SB | cog + func | 1.603 | 1.208 | 0.394 | 24.58% | 2.301 |
| CLARITY AD (FAS+) | 79 | ADAS-Cog14 | **cognition** | 5.581 | 4.139 | 1.442 | 25.84% | 2.153 |
| CLARITY AD (FAS+) | 79 | ADCS-MCI-ADL | **function** | −5.500 | −3.484 | 2.016 | 36.65% | 1.296 |
| CLARITY AD (FAS+) | 79 | ADCOMS | composite | 0.214 | 0.164 | 0.050 | 23.36% | 2.460 |
| TRAILBLAZER-ALZ 2 (L/M) | 76 | CDR-SB | cog + func | 1.88 | 1.20 | 0.67 | 35.64% | 1.320 |
| TRAILBLAZER-ALZ 2 (L/M) | 76 | iADRS | cog + func | −9.27 | −6.02 | 3.25 | 35.06% | 1.354 |
| TRAILBLAZER-ALZ 2 (All) | 76 | CDR-SB | cog + func | 2.42 | 1.72 | 0.70 | 28.93% | 1.796 |
| TRAILBLAZER-ALZ 2 (All) | 76 | iADRS | cog + func | −13.10 | −10.20 | 2.92 | 22.29% | 2.548 |
| TRAILBLAZER-ALZ 2 (High, post hoc) | 76 | CDR-SB | cog + func | n/r | n/r | 0.69 | n/r | n/a |

*Note:* FDA Study 301 Table 4 prints a decimal typo `-0.50 (-24%)` for ADCOMS; the FDA text and Table 7 (×100 scale) confirm **`-0.050 (23.5%)`**. Individual W13 amyloid-CL change vs W79 CDR-SB change in the lecanemab arm (`N=246`, FDA Table 10) was null: `r = -0.068 (p = 0.285)`, partial `r = 0.069 (p = 0.280)`.

### Part A — Breaking the `fast` / `pulse` / `turnover` Equivalence (`SYNTHETIC`)
For core-trial time $s \in [0, 1]$ (18 months), with $k = 18\ln(2)/h_{1/2}$, all three ODEs yield the **exact identical** normalized clinical curve $B(s) \propto s - (1 - e^{-ks})/k$ (`max analytic error = 0.00e+00`):
- **`fast`**: $q(s)=1-e^{-ks}$, $B'=q$, $\Delta T \equiv 0$ (broken immediately by tau PET).
- **`pulse`**: $q(s)=k e^{-ks}$, $U'=q$, $B'=U \implies U(s)=1-e^{-ks}$ (persists at `0.956` at month 36 post-withdrawal).
- **`turnover`**: $U'=k(1-U)$ on drug, $U'=-kU$ off drug (decays to `0.042` at month 36 post-withdrawal — breaks `pulse` vs `turnover`!).

### Part A — Pure-Cascade Timing Bound & Model Recovery
- Nominal $B(6) - B(18)/9 \le 0$: violated by point estimates **`+0.122`** (`FAS+` CDR-SB), **`+0.125`** (`FDA_FAS`), and **`+0.481`** (`ADAS-Cog14`).
- Actual-week $(w/79)^2$ bound: `FAS+` week 27 excess **`+0.119`** (0.172 vs cap 0.053); week 53 excess **`+0.163`** (0.366 vs cap 0.203). `ADAS-Cog14` week 27 excess **`+0.473`** (0.641 vs cap 0.168); week 39 excess **`+0.775`**.
- **Tau-explained benefit bound (`INFERRED_BOUND`):** Given TRAILBLAZER-ALZ 2's non-significant frontal tau difference (`0.0041` SUVR, `P=0.45`) and central slope `β = 4.0` CDR-SB/yr/SUVR, frontal tau change explains only **`0.008–0.025` points (`1.2%–3.5%`)** of the `0.70`-point benefit (leaving `≥ 0.675` points unexplained by frontal tau alone; note neocortical/temporal regions matter more than frontal).
- **Frozen-rule model recovery (`argmin BIC`, undecided if `ΔBIC < 4.0`, 400 reps/generator, `SYNTHETIC`):**
  - `D1` (0/18m endpoint only): **`0.0%`** correct, **`100%`** undecided.
  - `D2` (0/6/18m memory + Q1/Q4 tau PET): **`43.1%`** correct, **`2.8%`** wrong, **`54.1%`** undecided (`2.4%` out-of-class false local).
  - `D3` (`D2 + extra 12m visit`): **`55.7%`** correct (**`+12.6 pp`** over `D2`).
  - `D4` (`D2 + synaptic biomarker at 0/6/18m`): **`61.5%`** correct (**`+18.3 pp`** over `D2`; out-of-class false local drops to **`0.9%`**).

### Part B — Analytical Pareto Frontier & Dynamic Reversal
Exact solution of $\max \int_0^1 (1-t)u(t)\,dt$ subject to $\int_0^1 u = Q$, $u \ge 0$, $\int_0^1 u^2 \le R$:
- Infeasible for $R < Q^2$.
- For $Q^2 \le R \le \frac{4}{3}Q^2$: unique front-loaded ramp $u^*(t)=Q+\sqrt{12(R-Q^2)}(\tfrac{1}{2}-t)$, $J^*(R)=\tfrac{Q}{2}+\sqrt{(R-Q^2)/12}$.
- For $R > \frac{4}{3}Q^2$: truncated ramp $u^*(t)=\tfrac{2Q}{t_0}(1-t/t_0)_+$ with $t_0=\tfrac{4Q^2}{3R}$, $J^*(R)=Q-\tfrac{4Q^3}{9R}$.
- Verified against SLSQP discretization: **max absolute error = `1.30 × 10⁻⁵`**.
- **Biophysical reversal (`dA_p/dt=-u`, `dA_v/dt=-η A_v u`, `dV/dt=χ A_v u - ρ V`):**
  - Early front-loaded (`∫u²=1.736`, `M1=1.759`): `peak V = 0.143` (mod CAA, ARIA-E `17.5%`), **`0.235`** (high CAA, ARIA-E **`47.9%`**).
  - Constant (`∫u²=1.000`, `M1=1.000`): `peak V = 0.084` (mod, `7.0%`), `0.138` (high, `16.3%`).
  - Gradual ramp-up (`∫u²=1.212`, `M1=0.590`): `peak V = 0.081` (mod, `6.8%`), **`0.133`** (high, **`15.2%`**).
- **TRAILBLAZER-ALZ 6 (`OBSERVED_PUBLISHED_SUMMARY`, `N=843`):** Modified titration vs Standard achieved `ARIA-E 13.7% vs 23.7%` (24w) and `15.6% vs 24.2%` (76w, RRR `34.6%`, 95% CrI `6.1%–56.5%`), symptomatic `2.8% vs 4.8%`, superficial siderosis `9.0% vs 15.0%`, concurrent E+H `11.3% vs 16.4%`, macrohemorrhage `0.9% vs 0.5%`, and amyloid `-57.0 vs -59.1 CL` (24w) / `-70.9 vs -72.1 CL` (76w). **Zero cognitive endpoints reported.**

### Part C — Causal Held-Out Benchmark (`SYNTHETIC`, landmark $t \le 1.5\text{ yr}$)
- **Pre-decline separation ($t=1$ yr, before cognition diverges):** `Person R` (`PACC -0.002`, `SV2A 0.874`, `sTREM2 0.0`), `Person G` (`PACC -0.049`, `SV2A 0.905`, `sTREM2 0.879`), `Person S` (`PACC -0.025`, `SV2A 0.940`, `sTREM2 0.0`), `Person D` (`tau 1.465` vs `1.500`).
- **Overlapping mechanisms:** Conditioning on `M_obs` lifts recovery of intrinsic synaptic slowness from **`R² = 0.501 → 0.762`**.
- **Held-out predictive $R^2$ (`66–86` vs `90+`):**
  - Baseline (`Age+Cog+A+regT`): `0.144` (ext `0.207`, 90+ `−0.289`)
  - `+ Single SV2A`: `0.611` (ext `0.628`, 90+ `0.309`)
  - `+ Single CSF YWHAG:NPTX2`: `0.696` (ext `0.712`, 90+ `0.456`)
  - `+ Single CSF Neurogranin`: `0.163` (weak; non-specific in humans, `PMID 34551375`)
  - `+ Single CSF sTREM2`: `0.303` (stage-dependent, MR null for AD risk, `PMID 35382840`)
  - `+ Δ CSF YWHAG:NPTX2 (0→1.5y)`: **`0.774`** (ext `0.786`, 90+ **`0.518`**)
  - `+ Dual (ΔsTREM2 + Synapse)`: **`0.737`** (ext `0.740`, 90+ **`0.465`**)
- **Competing mortality & assessment-to-death gap (anchored to NACC 2025 `PMID 41123078`, median gap `1.1–1.2 yr`):** In age 90+, 5-yr AJ impairment is `42.0%` vs death `52.0%`; naive KM reports `68.2%` (**`+26.2 pp` bias**). When last-visit-to-death gap exceeds `1.5 yr`, **`22.9%`** appear resilient despite dying impaired.
- **Note on postmortem vs in vivo:** Synapse phagocytosis by IBA1+/GFAP+ glia (`PMID 37812432`, `N=40`, Braak III–IV) is **postmortem only** and cannot be read directly in living people.

---

## 3. Contradictory & Null Evidence Checked

- **CLARITY AD Table 10 (`fda301.txt`):** Individual W13 amyloid CL change vs W79 CDR-SB change in lecanemab arm (`N=246`) showed zero correlation (`r = -0.068, p = 0.285`).
- **ADNI + A4/LEARN (`PMID 41126448`):** Longitudinal amyloid-PET change rates did *not* track cognitive change rates; tau-PET, plasma p-tau217, and cortical thickness did (though cortical thickness is confounded by pseudo-atrophy).
- **TRAILBLAZER-ALZ 2 post hoc deciles (`PMID 41082199`):** Posttreatment amyloid correlated with CDR-SB (`R²=0.87`) ecologically, but showed **null correlation with NfL (`R²=0.03`)**.
- **CSF Neurogranin (`PMID 34551375`):** Non-specific (highest in CJD), collinear with CSF tau (`r=0.4–0.9`), and uncorrelated with autopsy AD hallmarks.
- **CSF sTREM2 MR (`PMID 35382840`):** Null genetic causal association with AD risk (positive only for MS).
- **TRAILBLAZER-ALZ 2 post hoc baseline tau (`PMID 42273802`):** Larger *percentage* slowing at lower tau is amplified by smaller placebo denominators; absolute CDR-SB differences in low/med (`-0.67`) vs high (`-0.69`) were nearly identical.

---

## 4. One Additional Measurement / Data Release (Cross-Question Comparison)

| Option | Composite Score | Question A Gain | Question B Gain | Question C Gain |
|---|---:|---|---|---|
| **#1 Top Choice:** Linked participant-level randomized trial release (**CLARITY AD + TRAILBLAZER-ALZ 2**) with 0/6/12/18m memory subtests, regional tau PET, amyloid kinetics, ARIA MRI timing, and stored-sample synaptic proteomics (`YWHAG:NPTX2`, `GAP-43`, `sTREM2`) | **9.2 / 10** | Moves recovery from **43.1% → ~61.5%** (`D2 → D4`) and directly supplies the missing contrast covariance | Links actual achieved clearance speed directly to *both* cognitive benefit and ARIA-E/H/ICH timing | Randomized calibration of baseline synaptic/microglial resilience (`+0.59 R²` in synthetic benchmark) |
| **#2 Next-Best:** New prospective 0/6/18m observational cohort with longitudinal **SV2A PET** + regional tau PET + CSF `sTREM2`/`YWHAG:NPTX2` in `A+T+` adults (oversampling age 85–95+) | **6.4 / 10** | Refines natural-history tau→synapse coupling, but **cannot** identify interventional mediation | **Zero** direct information on clearance speed vs ARIA risk | Highest living-synapse resolution (`+0.47 R²` for `ΔSV2A`) and directly covers age 90+ |

---

## 5. Reproduction & Verification Status

Run everything end-to-end with **one command**:

```sh
sh three_questions/run.sh
```

**Passed:**
- Pre-existing baseline tests (`trajectories/test_lab.py`): **8/8 passed**
- Part A (`part_a_mechanisms.py`), Part B (`part_b_clearance.py`), Part C (`part_c_resilience.py`) executed cleanly with deterministic seeds (`20260401`, `20260402`, `20260403`)
- Three publication-grade PNG + PDF figures generated and visually inspected
- `three_questions/test_three_questions.py`: **5/5 passed** (zero NaNs, provenance labels present, exact analytical/numerical checks verified)

**Remains Unverified (Explicit Data Gaps):**
- Exact 6×6 covariance matrix of CLARITY AD arm contrasts and OCR/raw values of FDA Study 301 embedded-image Tables 6, 8, and 9 (discontinuation- and ARIA-E-censored visits)
- Regional (non-frontal) tau PET SUVR tables from TRAILBLAZER-ALZ Phase 2 Supplement 2 and CLARITY AD MK-6240 substudy
- Randomized cognitive outcomes under gradual vs standard amyloid clearance (absent from TRAILBLAZER-ALZ 6)
- Independent participant-level external validation in living age 90+ adults with longitudinal SV2A PET + YWHAG:NPTX2 + sTREM2
