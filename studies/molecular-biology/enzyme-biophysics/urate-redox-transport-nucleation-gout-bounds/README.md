# Urate Redox-Transport Coupling, `ADH1B`/`ALDH2` Sign Reversal, `URAT1` Cryo-EM Audit, and the Monosodium Urate Crystal-Nucleation Paradox in Gout

**Authors:** Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu  
**Scope Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Core Scientific Question

Two coupled questions are tested here:
1. **Rival alcohol-enzyme mechanism:** Does alcohol cause gout because ethanol "breaks" alcohol dehydrogenase (`ADH`) so it stops degrading proteins (`Model H0`), **or** because faster ethanol oxidation via `ADH1B` and `ALDH2` drives an `NADH/NAD⁺` redox surge, blood lactate elevation, `URAT1` (`SLC22A12`) urate retention, and `ACSS2` `ATP→AMP` purine flux (`Model H1`)?
2. **The >80% crystal-nucleation paradox:** Why do most humans with serum urate above the `37 °C` saturation limit (`6.8 mg/dL`) remain completely gout-free?

---

## Main Findings by Epistemic Tier

### 1. Exact Symbolic Theorems (`[CONDITIONAL MATH]`)
Ten closed-form theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) verified symbolically in `SymPy` (`all_symbolic_residuals_zero = true`) across **5,000 random numerical draws**:

| Theorem | Residual | Draws | Max Error |
|---|---:|---:|---:|
| Theorem 1 — Rival ADH Sign-Reversal and Multiplicative Pinch Bound | `0` | 500 | `5.38e-10` |
| Theorem 2 — ADH1B Ordered Bi-Bi Rate-Limiting NADH Release Elasticity | `0` | 500 | `2.00e-10` |
| Theorem 3 — ADH1B-ALDH2 Acetaldehyde vs Acetate-AMP Flux Partition | `0` | 500 | `6.56e-11` |
| Theorem 4 — Renal URAT1 Lactate Trans-Stimulation and Uricosuric Rescue Dose | `0` | 500 | `4.38e-16` |
| Theorem 5 — XDH-to-XO Redox Bypass and Obligate ROS Flux | `0` | 500 | `7.85e-10` |
| Theorem 6 — Van 't Hoff Peripheral Cooling and pH Speciation Separation | `0` | 500 | `9.72e-10` |
| Theorem 7 — CNT Metastable Ostwald Zone and Wetting Barrier Factor | `0` | 500 | `3.61e-13` |
| Theorem 8 — Two-Stage Asymptomatic Hyperuricemia Penetrance Bound | `0` | 500 | `1.11e-16` |
| Theorem 9 — Unconditional Self-Limiting Acute Flare Stability | `0` | 500 | `4.66e-15` |
| Theorem 10 — Sharp Partial-ID Bounds Under ULT Reverse Causation | `0` | 500 | `0.00e+00` |

Key theoretical contrast (**Theorem 1**): `Model H0` predicts `d[P]*/dV_max,ADH < 0` (faster `ADH` protects against buildup), whereas `Model H1` predicts **`d[U]*/dV_max,ADH > 0`** with strictly positive convexity `2γβ/Cl₀ > 0` (faster `ADH` drives a multiplicative overproduction × underexcretion pinch).

![Symbolic bounds](figures/fig1_sign_reversal_and_symbolic_bounds.png)

### 2. Live `PMC5451470` `ADH1B` × `ALDH2` Genetics (`[OBSERVED DATA]`) & Acute Ethanol ODE (`[EXPLORATORY SIMULATION]`)
Programmatic JATS XML parsing of `PMC5451470` (*Sakiyama et al., 2017, Sci. Rep.*, **`n = 1,048` male gout cases, `1,334` controls**):

- **`ADH1B rs1229984` (`His48+` fast vs. `Arg48/Arg48` slow):** adjusted **`OR = 1.76`** (`95% CI 1.15–2.69` overall; **`OR = 1.77`** among drinkers). One-sided Fisher test against `Model H0 (OR < 1)`: `p = 0.9973`; supporting `Model H1 (OR > 1)`: **`p = 5.1278e-03`**.
- **`ALDH2 rs671` (`Glu/Glu` active vs. `Lys+` impaired):** adjusted **`OR = 2.27`** (`95% CI 1.92–2.69`).
- **2D `ADH1B × ALDH2` genotype matrix (Table 4):**

| `ADH1B` | `ALDH2` | Cases | Controls | Case Share | OR (vs. `His+ / Lys−`) |
|---|---|---:|---:|---:|---:|
| `His-` | `Lys+` | 12 | 30 | 28.6% | 0.36 |
| `His-` | `Lys-` | 20 | 41 | 32.8% | 0.44 |
| `His+` | `Lys+` | 297 | 628 | 32.1% | 0.42 |
| `His+` | `Lys-` | 693 | 621 | 52.7% | 1.00 |

In a zero-fit `2,000`-draw acute ethanol ODE (`0.5 g/kg`, `±30%` parameter jitter), the active-flux `His+ / Lys−` genotype reaches median peak `ΔLactate = 2.77 mM` and `ΔUrate = +2.30 mg/dL` versus `0.88 mM` and `+0.72 mg/dL` in `His− / Lys+`.

![PMC5451470 genetics and ODE](figures/fig2_pmc5451470_adh1b_aldh2_genetics_kinetics.png)

### 3. CDC NHANES `2015–2018` Two-Cycle Human Cohort (`[OBSERVED DATA]`)
Direct analysis of **`n = 10,045` adults** (`550` diagnosed gout cases; `1,620` with `SUA > 6.8 mg/dL`) integrating `RXQ_RX` prescription records (`allopurinol`, `febuxostat`, `probenecid`):

- **Observed asymptomatic fraction (`SUA > 6.8 mg/dL`):** **`88.3%`** survey-weighted (`86.4%` unweighted).
- **Direct `RXQ_RX` ULT adjustment:** **`28.2%`** of gout cases carry an active ULT prescription, and **`59.8%`** currently sit at `SUA ≤ 6.8 mg/dL` (`111` on ULT). Even after shifting ULT-treated normouricemic gout back into the hyperuricemic pool, **`83.2%` remain asymptomatic** (Theorem 10 partial-ID interval at `θ ∈ [0, 0.70]`: **`78.3%–88.3%`**).
- **24-hour dietary ethanol → SUA:** **`+0.140 mg/dL`** per `+30 g/day` adjusted for age, sex, and eGFR (`ΔR² = 0.0067`; observational association, not equated to a causal share).
- **Zero-refit temporal holdout (`2015–2016` → `2017–2018`):** AUROC jumps from `M0 (SUA > 6.8)` **`0.625`** → `M1 (cont. SUA)` **`0.658`** → `M2 (+eGFR + acid-base + TG + albumin + age + sex + ethanol)` **`0.791`** (and `0.652 → 0.695 → 0.782` excluding ULT users).

| `SUA` Bin (mg/dL) | `n` | Gout Cases | Weighted Gout (%) | Asymptomatic (%) |
|---|---:|---:|---:|---:|
| `<5.0` | 4,022 | 129 | 2.6% | 97.4% |
| `5.0-6.0` | 2,661 | 106 | 3.6% | 96.4% |
| `6.0-6.8` | 1,573 | 83 | 4.2% | 95.8% |
| `6.8-8.0` | 1,261 | 121 | 8.5% | 91.5% |
| `8.0-9.0` | 352 | 61 | 18.0% | 82.0% |
| `9.0-10.0` | 121 | 32 | 18.8% | 81.2% |
| `>=10.0` | 55 | 18 | 25.9% | 74.1% |

![NHANES 2015-2018 paradox and alcohol](figures/fig3_nhanes_10k_asymptomatic_paradox_and_alcohol.png)

### 4. 12-PDB Structural & UniProt Hygiene Audit (`[OBSERVED DATA]`)
- **`ADH1B*1` (`1HSZ`, `ARG47`) vs. `ADH1B*2` (`1HDY`, `HIS47`):** automated residue auditing verified exact mature numbering (`rs1229984`, `UniProt P00325`; replacing `1U3U` which carried `ARG47` and `1HDZ` which carried `GLY47`). `ARG47` forms **`5` contacts `≤ 3.5 Å`** to `NAD⁺` pyrophosphate (`2.79 Å`), whereas `HIS47` drops to **`4` contacts** (`2.66 Å`), structurally aligning with **Theorem 2**.
- **2024–2025 `URAT1` cryo-EM species audit:** automated UniProt verification caught **rat ortholog `Q3ZAV1`** on `9J72`, `9J5W`, and `9J75`, distinct from **true human `Q96S37`** on `9B1F`, `9B1G`, and `9B1H`. All ligand-bound complexes pack into a dense aromatic `Phe` cage (`3–5` `Phe` contacts `≤ 5.5 Å`).
- **`ALDH2` (`1O01`, `3N80`):** intact `Glu487–Arg475` inter-subunit bridge = `2.91 Å` and `2.86 Å`. **Human `XDH` (`2E1Q`, `P47989`, mutation flag):** reduced `Cys536–Cys993` switch = `18.44 Å`; `FES–FAD` = `6.50 Å`. **Human `ABCG2` (`6VXH`, `Q9UNQ0`):** gout-risk `Gln141` lies `35.87 Å` from the `Phe439` pore gate.

| PDB | Group | Complex | Method | Res. | UniProt | Hygiene |
|---|---|---|---|---:|---|---|
| `9J72` | `URAT1_cryoEM` | URAT1 + uric acid | `ELECTRON MICROSCOPY` | `3.47` Å | `Q3ZAV1` | FLAG |
| `9B1F` | `URAT1_cryoEM` | Human URAT1 complex (9B1F) | `ELECTRON MICROSCOPY` | `2.9` Å | `Q96S37` | clean |
| `9B1G` | `URAT1_cryoEM` | Human URAT1 complex (9B1G) | `ELECTRON MICROSCOPY` | `2.7` Å | `Q96S37` | clean |
| `9B1H` | `URAT1_cryoEM` | Human URAT1 + lesinurad | `ELECTRON MICROSCOPY` | `2.9` Å | `Q96S37` | clean |
| `9J5W` | `URAT1_cryoEM` | Human URAT1 + benzbromarone | `ELECTRON MICROSCOPY` | `3.2` Å | `Q3ZAV1` | FLAG |
| `9J75` | `URAT1_cryoEM` | URAT1 + verinurad | `ELECTRON MICROSCOPY` | `3.5` Å | `Q3ZAV1` | FLAG |
| `1HSZ` | `Redox_Purine` | ADH1B*1 (Arg47) + NAD+ | `X-RAY DIFFRACTION` | `2.2` Å | `P00325` | clean |
| `1HDY` | `Redox_Purine` | ADH1B*2 (His47) + NAD+ | `X-RAY DIFFRACTION` | `2.5` Å | `P00325` | clean |
| `1O01` | `Redox_Purine` | ALDH2 (wt Glu504/487) + NAD+ | `X-RAY DIFFRACTION` | `2.15` Å | `P05091` | clean |
| `3N80` | `Redox_Purine` | ALDH2 complex (3N80) | `X-RAY DIFFRACTION` | `1.5` Å | `P05091` | clean |
| `2E1Q` | `Redox_Purine` | Human/mammalian XDH/XO | `X-RAY DIFFRACTION` | `2.6` Å | `P47989` | FLAG |
| `6VXH` | `Redox_Purine` | Human ABCG2 urate efflux | `ELECTRON MICROSCOPY` | `4.0` Å | `Q9UNQ0` | clean |

![12-PDB structural audit](figures/fig4_pdb12_urat1_cryoem_and_adh1b_active_sites.png)

### 5. MSU Thermal-Cartilage Nucleation Phase Diagram & Flare Dynamics (`[OBSERVED DATA] + [EXPLORATORY SIMULATION]`)
- **Non-circular Van 't Hoff solubility fit** (*Loeb 1972 / Wilcox & Khalaf 1975*, zero NHANES refit): `ΔH_sol = 30.42 kJ/mol` (`R² = 0.9995`), giving **`C_sat(37 °C) = 6.80 mg/dL`** versus **`C_sat(30 °C, nocturnal big toe) = 5.18 mg/dL`**.
- **Ostwald metastable nucleation barriers (50% 8-h threshold):** intact cartilage (`150°`): `C_crit(30 °C) = 8.61 mg/dL`; mild wear (`75°`): `6.88 mg/dL`; micro-damaged OA collagen (`32°`): `5.53 mg/dL`.
- **Self-limiting acute flare (Theorem 9):** peaks at **day `0.66`** and declines spontaneously to `48.0%` of peak by day 10 despite persistent crystal burden `C > 0`.

![MSU nucleation phase diagram](figures/fig5_msu_nucleation_flare_phase_diagram.png)

---

## Reproducibility

```bash
bash run.sh
```

- Manuscript: [paper/urate_redox_transport_nucleation_gout_bounds.pdf](paper/urate_redox_transport_nucleation_gout_bounds.pdf) ([LaTeX](paper/urate_redox_transport_nucleation_gout_bounds.tex))
- Offline interactive explorer: [interactive/explorer.html](interactive/explorer.html) (zero external requests)
- Protocol & design decisions: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Tests & audit gate: [tests/test_study.py](tests/test_study.py) · [audit/independent_verify.py](audit/independent_verify.py)
