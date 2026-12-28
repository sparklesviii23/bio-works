# The Amyloid Paradox in Alzheimer's Disease

**A Parameter-Free Slowing Ceiling, Competing-Mortality Prevalence, and Causal Identifiability**

---

## Plain-Language Summary (What We Asked & What We Found)

### What We Asked
For decades, Alzheimer's research has wrestled with two major contradictions—often called **the Amyloid Paradox**:
1. **Why do 24–44% of cognitively healthy older adults have brains full of amyloid plaques?**
2. **Why do powerful drugs that clear most amyloid plaques over 18 months slow memory loss by only ~27–36%**, while slower or non-plaque-clearing drugs fail?

Many observers took these two facts as evidence that amyloid might be an innocent bystander—or even protective—rather than a cause of Alzheimer's disease. We asked whether mathematics could settle what these observations actually prove and what they cannot prove.

### Did We Discover a New Biological Mechanism?
**No.** This is a mathematical and formal-verification study, not a wet-lab discovery of a new molecule or brain pathway. Neurologists already had the qualitative intuition that amyloid may trigger tau and that trials may start too late. What this study contributes is **exact, computer-verified mathematical laws** that predict the real clinical trial numbers and prove what can and cannot be inferred from brain scans alone.

### What We Found (in Everyday Terms)

Imagine **Alzheimer's disease is a forest fire**:
- **Amyloid** is the **box of matches** lighting new sparks.
- **Tau** is the **fire itself**, spreading and burning down the forest (**memory loss**).

#### 1. Why ~27–36% Slowing Is a Mathematical Speed Limit (Not Proof Amyloid Is Fake)
If a forest fire has already been burning for **$D$ years** before firefighters arrive, and they **instantly confiscate 100% of the matches** on Day 1, the fire already burning does not magically disappear—it keeps burning over the next 18 months ($\tau = 1.5\text{ yr}$).

We proved a universal, parameter-free speed limit (**Theorem AM1**) that does not depend on unknown brain chemistry:

$$\text{Maximum possible slowing} < \frac{\tau}{2D + \tau}$$

Plugging in an 18-month trial ($\tau = 1.5\text{ yr}$) started after **$D = 2\text{ years}$** of tau already building up gives:

$$\frac{1.5}{2(2) + 1.5} = \mathbf{27.3\%}.$$

That closely matches real Phase 3 trials of rapid plaque-clearing antibodies: **lecanemab (`27.1%`)** and **donanemab (`28.9%` overall; `35.6%` in lower-tau patients)**. When a drug clears amyloid slowly (like gantenerumab), the gradual-clearance penalty (**Theorem AM7**) compresses expected slowing to ~4–7%—matching the real trial (`6–8%`). In older brains, roughly **half** of dementia-attributable neuropathological risk also comes from non-AD co-pathologies (strokes, TDP-43, Lewy bodies), lowering the ceiling further (**Theorem AM8**).

#### 2. Why 24–44% of Healthy Older Adults Carry Heavy Amyloid
Even if amyloid were **100% guaranteed** to eventually cause dementia, it acts on a **10–15 year slow fuse** before symptoms appear. In older adults, other causes of mortality are ticking at the same time (**Theorems AM2–AM3**). Under a 12-year lag and typical age-75 mortality ($\mu = 0.04\text{ yr}^{-1}$), the formula $1 - e^{-\mu L}$ shows that **~38% of amyloid-positive people die cognitively sharp before symptoms ever emerge**—matching the 24–44% prevalence seen in pooled biomarker studies.

#### 3. Why One-Time Brain Scans Cannot Settle Cause vs. Bystander vs. Protective Sink
We proved mathematically (**Theorem AM4**) that **no amount of cross-sectional (one-time) brain scans can ever distinguish** whether amyloid is a causal trigger, an innocent bystander, or even a *protective* sink—all three can produce the exact same snapshot statistics. Only **interventions** that remove amyloid separate them by sign (**Theorem AM5**):
- **Protective sink:** clearing amyloid makes patients **worse**.
- **Innocent bystander:** clearing amyloid does **nothing** (`0%`).
- **Causal trigger:** clearing amyloid slows decline, **more strongly in lower-tau patients**—matching the rapid-clearance trials.

We also checked whether brain-swelling side effects (ARIA-E) causing functional unblinding could explain away the entire trial benefit (**Theorem AM6**). Erasing 100% of the CDR-SB benefit through ARIA-E bias alone would require every ARIA-E patient to be mis-scored by **3.2 to 4.1 CDR-SB points**—**1.3 to 2.5 times** the entire 18-month decline of the placebo group.

### Bottom Line
The "Amyloid Paradox" is not a logical contradiction of amyloid causality. Achieving substantially more than ~35% clinical slowing will require either **intervening before tau spreads**, **running longer trials**, or **combining amyloid removal with therapies targeting tau and non-AD aging pathologies**.

### Open Gaps Left to Fill
1. **Individual patient trajectories:** Part I analyzes published trial and cohort summaries; testing individual-level heterogeneity in humans requires longitudinal patient-level PET and cognitive datasets.
2. **Modest partial unblinding:** While 100% unblinding artifact is implausible under `AM6`, a smaller partial bias (e.g., 10–25% of the effect) cannot be ruled out without raw blinded-vs-unblinded rater records.
3. **Pre-tau prevention readout:** Ongoing prevention trials (such as AHEAD 3-45 and TRAILBLAZER-ALZ 3) will directly test—or falsify—the pre-tau prevention prediction.
4. **Co-pathology interactions:** `AM8` treats non-AD pathologies additively; modeling synergistic vascular/CAA interactions remains open.

---

## Part II: Plain-Language Summary — Nonlinear Brain Theory & In-Silico Digital Patient Lab

In Part I, we used a simple "straight-line" brain model (one bucket of tau growing at a constant rate). Real brains are messier, so in Part II ([nonlinear_brain_theory.pdf](manuscripts/nonlinear_brain_theory.pdf), Lean theorems `AM9–AM12`, and [digital_brain_simulator.py](scripts/digital_brain_simulator.py)) we built an **explicitly theoretical *in silico* digital patient brain** with four realistic upgrades—and discovered a major surprise:

1. **Multi-Region Brain Wiring (`AM11`) + Saturation (`AM10`) Refutes a "Braak-I-Only Trigger":**
   - In a real brain, tau doesn't sit in one bucket—it spreads like dominoes across four Braak stages (Entorhinal $\to$ Limbic $\to$ Association Cortex $\to$ Global Neocortex), and each region eventually **saturates** when neurons are already lost.
   - We proved (`AM11`) that every extra domino hop tightens the slowing speed limit from $\tau/(2D+\tau)$ down to $\tau^2/(3D^2 + 3D\tau + \tau^2)$.
   - **Digital Lab Surprise:** When we simulated a 4-region brain where amyloid *only* pushes the first domino (Braak I–II) and does nothing directly to the cortex, clearing 100% of amyloid at early Alzheimer's (`CDR-SB = 3.2`) produced only **`0.13%` slowing**—completely contradicting real trials (`27–36%`).
   - **What this theory predicts:** For lecanemab and donanemab to achieve 27–36% slowing in 18 months, amyloid **must still be actively hurting the cortex** during early symptomatic disease—either through **direct synaptic toxicity (`AM9`)** or by **accelerating tau spread directly inside the cortex**.
2. **A Testable Signature of Direct Amyloid Toxicity (`AM9`):**
   - Any direct synaptic toxicity ($\gamma > 0$) breaks the `AM1` ceiling and causes **fast 6-month separation** between drug and placebo—giving clinicians a direct way to measure how much damage comes from amyloid itself vs. tau.
3. **The Cognitive-Reserve Cliff & Inverted-U Benefit Across 1,000 Digital Patients (`AM12`):**
   - Brains compensate silently until cumulative damage crosses a person's cognitive-reserve tipping point $R$, after which memory drops sharply.
   - Simulating **1,000 diverse *in silico* digital twins** revealed why a ~28% trial average hides huge individual differences:
     - **Preclinical (Braak I–II):** highest relative slowing (**47.9%**, top 10% reach **63.9%**), but small raw CDR-SB points saved (`0.31`) because patients are still on the silent compensation plateau.
     - **Early Symptomatic (Braak III–IV):** **28.5%** relative slowing and **peak raw CDR-SB saved (`0.77` points, up to `1.4`)** because patients are right on the tipping cliff.
     - **Moderate-Late (Braak V–VI):** slows down to **10.6%** (`0.24` points) because brain regions are already saturated.

> **Important disclaimer:** All digital patient simulations in Part II are *in silico* theoretical models built to generate falsifiable predictions and require validation in real individual-level longitudinal human cohorts.

---

## Core Mathematical Results (Lean 4 + Mathlib)

All twelve headline theorems (`AM1–AM12`) are formally verified in `formal_verification/AmyloidResearch/` with zero `sorry`, zero warnings, and only standard axioms (`propext`, `Classical.choice`, `Quot.sound`):

| ID | Lean Module & Theorem | Result |
|---|---|---|
| `AM1` | `CascadeCeiling.lean` (`am1_parameter_free_ceiling`, `am1_strictAnti_in_T0`) | In any two-stage cascade $\dot{T}=\alpha A + \lambda T$, $\dot{Y}=\beta T$ ($\lambda > 0$) with $D$ years of prior tau accumulation, 100% instantaneous amyloid clearance over duration $\tau$ satisfies $\mathrm{RCS} < \tau/(2D+\tau)$ strictly, independent of $\alpha,\beta,\lambda,A_0$, and decreases strictly in baseline tau $T_0$. |
| `AM2` | `AsymptomaticAndTipping.lean` (`am2_asymp_death_prob_bounds`, `am2_strictMono_in_lag`) | Under competing non-AD mortality $\mu > 0$ and preclinical lag $L > 0$, a fraction $1 - e^{-\mu L} \in (0, 1)$ of amyloid-positive individuals die cognitively unimpaired despite 100% causal penetrance. |
| `AM3` | `AsymptomaticAndTipping.lean` (`am3_cognitive_reserve_extends_lag`) | Higher cognitive reserve $R_2 > R_1$ strictly lengthens the asymptomatic amyloid-positive window and increases asymptomatic death probability. |
| `AM4` | `CausalIdentifiability.lean` (`am4_cascade_bystander_equiv`, `am4_cascade_sink_equiv`) | Constructive proof that causal cascade ($H_{\mathrm{cascade}}$), confounded bystander ($H_{\mathrm{bystander}}$), and protective amyloid sink ($H_{\mathrm{sink}}$, $\eta > 0$) generate the exact same $3\times 3$ covariance matrix $\Sigma(A,T,Y)$. |
| `AM5` | `CausalIdentifiability.lean` (`am5_interventional_sign_separation`) | Under amyloid-lowering intervention $\mathrm{do}(A \mapsto A-\Delta)$, the three mechanisms separate strictly by sign ($\Delta Y_{\mathrm{cascade}} < 0 = \Delta Y_{\mathrm{bystander}} < \Delta Y_{\mathrm{sink}}$). |
| `AM6` | `AsymptomaticAndTipping.lean` (`am6_aria_tipping_iff`, exact rational certificates) | ARIA-E functional-unblinding/dropout bias erases observed CDR-SB benefit iff $B \ge \Delta_{\mathrm{obs}}/(p_T - p_C)$ ($B^* = 4.13$ in CLARITY AD; $3.20$ in TRAILBLAZER-ALZ 2 combined). |
| `AM7` | `CascadeCeiling.lean` (`am7_gradual_clearance_bounds`) | Gradual exponential clearance $A(t) = A_0 e^{-\kappa t}$ yields effective clearance fraction strictly in $(0, 1)$, strictly below the instantaneous ceiling. |
| `AM8` | `CascadeCeiling.lean` (`am8_mixed_pathology_attenuation`) | Non-AD co-pathology share $\omega \in [0, 1)$ ($\omega \approx 50.8\%$ in ROSMAP) multiplies achievable slowing by $(1 - \omega)$. |
| `AM9` | `NonlinearBrain.lean` (`am9_direct_toxicity_beats_am1`, `am9_ceiling_violation_forces_direct_toxicity`) | Direct soluble A$\beta$ synaptotoxicity ($\gamma > 0$) strictly breaks the `AM1` ceiling, and exceeding `AM1` mathematically forces $\gamma > 0$. |
| `AM10` | `NonlinearBrain.lean` (`am10_equilibrium_at_capacity`, `am10_late_stage_collapse`) | Logistic regional tau saturation bounds tau at $K$ and forces absolute amyloid-clearance benefit $\alpha A(1 - T/K)$ to collapse linearly to $0$ as $T \to K^-$. |
| `AM11` | `NonlinearBrain.lean` (`am11_network_exact_ratio`, `am11_network_strictly_tighter_than_am1`) | Adding one anatomical network relay hop tightens the slowing ceiling strictly to $\delta\tau^2/(3D^2 + 3D\tau + \tau^2) < \delta\tau/(2D+\tau)$. |
| `AM12` | `NonlinearBrain.lean` (`am12_hasDerivAt_hill`, `am12_cliff_beats_floor_and_tail`) | Hill cognitive-reserve response has zero slope at $L=0$ (silent plateau) and strictly higher clinical sensitivity at the reserve cliff ($L=R$) than in the floor ($R/5$) or late tail ($5R$). |

## Repository Structure

```text
amyloid-paradox-identifiability/
├── data/published_trials.json         # Verified PubMed summary statistics (8 RCT arms + 4 cohorts)
├── literature/
│   ├── pubmed_verified.json           # Direct NCBI E-utilities metadata for all 12 references
│   └── verified_bibliography.bib      # Verified BibTeX bibliography
├── formal_verification/
│   ├── lakefile.lean                  # Lean 4 + Mathlib v4.34.0-rc1 configuration
│   ├── AmyloidResearch.lean           # Root audit module with #print axioms
│   └── AmyloidResearch/               # CascadeCeiling, AsymptomaticAndTipping, CausalIdentifiability
├── scripts/run_amyloid_analysis.py    # Empirical reanalysis, synthetic AM4/AM5 benchmark, figures
├── tests/test_amyloid_paradox.py      # Automated pytest verification suite
├── figures/                           # Publication-quality vector PDF and PNG figures
├── results/amyloid_analysis.json      # Machine-readable analysis outputs
├── manuscripts/
│   ├── amyloid_paradox.tex            # Standalone LaTeX manuscript
│   └── amyloid_paradox.pdf            # Compiled PDF
└── reproduce_all.sh                   # Full end-to-end reproduction script
```

## Reproduction

```bash
chmod +x reproduce_all.sh
./reproduce_all.sh
```

Requires Lean 4 (`v4.34.0-rc1`), `uv`, and `tectonic`. All clinical trial and cohort statistics are derived from publicly indexed NCBI PubMed records; simulated causal-identifiability data are explicitly labeled `SYNTHETIC_CASCADE_BENCHMARK_NOT_HUMAN_DATA`.
