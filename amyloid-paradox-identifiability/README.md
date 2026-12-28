# The Amyloid Paradox in Alzheimer's Disease

**A Parameter-Free Slowing Ceiling, Competing-Mortality Prevalence, and Causal Identifiability**

This repository contains the formal Lean 4 + Mathlib proofs, reproducible empirical reanalysis, explicitly labeled synthetic causal-identifiability benchmark, automated test suite, and standalone LaTeX manuscript resolving two central puzzles of the amyloid cascade debate in Alzheimer's disease:

1. Why 24–44% of cognitively unimpaired older adults harbor substantial cerebral amyloid-$\beta$ pathology.
2. Why rapid plaque-clearing monoclonal antibodies (lecanemab, donanemab) slow 18-month clinical decline by only 22–36%, whereas slower or monomer-directed agents yield null or borderline results.

## Core Mathematical Results (Lean 4 + Mathlib)

All eight headline theorems (`AM1–AM8`) are formally verified in `formal_verification/AmyloidResearch/` with zero `sorry`, zero warnings, and only standard axioms (`propext`, `Classical.choice`, `Quot.sound`):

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
