# Multi-Scale Mathematical & Empirical Foundations of Alzheimer's Disease

**From 1-Minute Synaptic Tagging (`ANO3`) and Circuit Hyperactivity to Blood-Vessel Swelling (`ARIA-E`) and 15-Year Clinical Trial Ceilings**

> **Honest provenance note:** Every claim in this repository is explicitly separated into **Formal Lean 4 Proofs**, **Real Observed Human Data** (millions of human brain cells, longitudinal cohorts, GWAS genetics, and FDA trial records), **Inferred Analytical Bounds**, and **In-Silico Digital Brain Simulations**. Nothing here is medical or dosing advice.

---

## The Complete Story in Plain English (From 1 Minute to 15 Years)

Picture your brain as a **living city of electrical phone lines (synapses)** kept clean by **road crews (microglia)** and fed by **water pipes (blood vessels)**. Across **twelve formally verified Lean 4 theorems**, **over 6.6 million real adult human brain cells**, **3D protein structures**, **massive human DNA databases (`Bellenguez` + `FinnGen`)**, and **every major human clinical trial**, here is the unified story:

### 1. Why Current Amyloid Drugs Hit a ~27–36% Slowing Ceiling (`AM1–AM12`, `DLBS`, `Mayo`)
- **The Fire-vs.-Matches Speed Limit (`AM1`–`AM12`):** If tau (the fire) has already been burning for $D = 2$ years before a drug removes 100% of amyloid (the matches), the fire already burning caps 18-month slowing at **$\tau/(2D+\tau) = 27.3\%$** — right on top of **lecanemab (`27.1%`)** and **donanemab (`28.9%–35.6%`)**. Adding a single brain relay hop tightens the ceiling to $\tau^2/(3D^2+3D\tau+\tau^2)$ (`0.13%` for a pure Braak-I trigger).
- **Competing clocks & "fake resilience":** Normal late-life mortality ($1 - e^{-\mu L}$) explains why ~38% of amyloid-loaded seniors pass away sharp before a 12-year fuse ends. In **201 real 3-wave adults** from the Dallas Lifespan Brain Study (`OpenNeuro ds004856`, `N=464`), hiding Wave 3 (`~5 yr` later) masked **`47.7%`** of "stable" adults (**`51.7%`** in age `70+`) actually declining — showing half of apparent resilience is sparse follow-up. Meanwhile, testing the real **ENIGMA HCP `68×68` connectome** on real healthy-aging DLBS tau PET yielded a clean null (`p = 0.985`, only `2–6` `A+T+` subjects).
- **The CLARITY AD sex gap & soluble-fluid illusion:** Verbal-memory screening without tau PET let women enter CLARITY AD biologically later on a saturating curve (vanishing when tau PET was balanced in TRAILBLAZER-ALZ 2). On fluid biomarkers, antibody-bound complexes clearing slowly can make **total** CSF protofibrils jump **`+59%`** with **zero plaque release** while **free toxic** protofibrils plunge **`−68.2%`** ($\theta(1-\eta) > 25.16\%$ for net neutralization).

### 2. The Fast 1-Hour Synaptic Hit & the `1-in-3,020` Flicker-to-Pruning Bridge
- **Slow tangles are ~9× too slow for Month 6:** Plugging real human tau-tangle growth (`0.14/yr`) and human CSF lecanemab (`1.38 nM`) into a biophysical model yields at most **`0.020`** CDR-SB points at 6 months — nearly **9× below** CLARITY AD's **`0.172`**.
- **What happens in Hour 1:** In human stem-cell neurons (`Buchholz 2025`), amyloid drops activity inside **1 hour**, and removing tau blocks **`93.5%`** of that hit. Real human hippocampi carry **`51%` less MAPT Exon 3 (`2N`)** than cerebellums (`127/156` paired GTEx donors), and `MAPT H2` doubles `2N` tau (`−6%` AD odds) — yet cross-species auditing (fly protein abundance + a 3-hour mouse spine-loss reversal + `PDB 8KDX/9GHK`) refutes universal `2N4R` protection.
- **Bridging 1 hour to 15 years:** A synapse can get stunned and bounce back thousands of times — permanent loss after just **`1 in 3,020` silencing flickers** matches human multi-year synaptic loss. Human microglia engulf AD synapses within 1 hour in `10/11` donors, and demented brains show ~5× more engulfment than resilient brains (`11.6%` vs. `6.8%`).

### 3. The `ANO3` Four-Way Human Hit & the Telephone-Noise Trap (`PS → TREM2`)
- **Flagged ≠ Dead:** Raw microscopy and `910` individual spine survival tracks show **`61.8%`** of phosphatidylserine (`PS+`) tagged spines remain calcium-active and **`59.7%`** are still alive 24 hours later. Masking `PS` boosts mature mushroom spines **`+57%`** and electrical firing **`+82%`** via **`TREM2`** (`+0.3%` without `TREM2`) — **yet across `2,524` amyloid recordings leaves circuits abnormally hyperactive at 48 hours!**
- **`ANO3` four-way human convergence (and honest disproofs):**
  1. Knocking down **`ANO3`** halves synaptic `PS` in human neurons (`Shroff`, whereas `ANO6` failed).
  2. `ANO3` ranked `#1` of `18` signals in vulnerable excitatory neurons in **`SEA-AD`** (`5.28M` nuclei).
  3. `ANO3` replicated in vulnerable excitatory neurons in independent **`ROSMAP`** data.
  4. Lower genetically predicted brain `ANO3` showed protective direction in **both** **`Bellenguez` (`−15.9%` odds)** and **`FinnGen` (`−6.4%` odds)** *(not surviving strict multiple testing)*.
  - *Honest falsifications:* **`ITPR1`** ran in the *opposite* direction across all `9` `SEA-AD` regions, and **`KCNT1`-only** electrical braking predicted the **wrong sign** (`+42%` across all `348` tests vs. `−50%` observed) and failed `33/33` tests across **`1,027,282` human excitatory nuclei** (`405` donors).
- **Why blindly shutting off microglia fails `93.75%` of the time:** Across `1,024` circuit tests, indiscriminate pruning blockade succeeded in only **`6.25%`** without worsening hyperactivity, vs. **`55.7%–100%`** for selective sparing + calming electrical hyperactivity. Consistent with this, `5.28M` real human `SEA-AD` nuclei show resilient Braak V brains do **not** turn microglia off (`microglial C3 +29%`, `astrocyte C3 −31%`).

### 4. Electrical Calming Tips Tau Below `R₀ = 1` & Hidden Silent Wiring Survives Into Moderate AD
- **Autonomous tau tipping point:** Unchecked abnormal firing yields modeled $R_0^{\mathrm{tau}} = 1.095$ (runaway); amyloid clearance alone stays at **`1.038`**; calming abnormal firing tips below unity (**`0.978`**); combining both reaches **`0.953 → 0.886`** — aligning with real human trials where unselected `HOPE4MCI` missed while epileptiform-positive AD patients (`LEV-AD`) responded.
- **Memory recovery cliff (`50% → 75%`) & breaking the `0.50` scan coin flip:** Across `192` neural networks (`2,112` memories), random synapse regrowth **worsens** memory (`93.2% → 83.1%`), while inferring weights from surviving clues recovers **`83.3%`** at `50%` loss (and `2.3%–97.3%` at `75%` loss depending on silent-trace survival). Real living-human cholinesterase trials (zero new synapses grown!) lift memory **`1.83`** ADAS-Cog points in mild AD and **`3.97`** in **moderate AD**, challenging an early erasure cliff — and active **`TMS-EEG P30`** perturbation theoretically lifts silent-vs.-erased discrimination from the `0.500` static-scan floor to **`0.754`**.

### 5. Blood-Vessel Swelling (`ARIA-E`): Anatomy Beats Plaque Overload
- **The Missing 178 Early Cases:** Measured risk factors (`APOE4`, microbleeds, plaques, blood pressure) predict only **`81–85`** of **`259`** real early ARIA-E cases.
- **Simple plaque-drainage overload knocked down:** In `TRAILBLAZER-ALZ 4`, donanemab cleared **`3.78×`** more plaque than aducanumab (`62.1` vs `16.4 CL`) yet caused identical swelling (`21.0%` vs `22.4%`, not `61.7%`). Through 3 doses (`FDA Tables 36 & 137`), **`≥69%`** of early swelling occurred without any systemic infusion reaction.
- **The Brainshuttle clincher (`319,449` real human vessel cells):** Roche's **trontinemab** achieved **`54/59`** amyloid negativity with **`≤1.64%`** ARIA-E — and real human brain vessel single-cell data (`Yang GSE163577`) confirm its shuttle door (`TFRC`) sits **`2.4×` higher on capillaries (`30.47%` vs `12.71%` arterial)** while perivascular macrophages carry `FcγR` (`24.4%`) and `C1q` (`28.7%`).
- **Math proofs on timing, order & slower dosing:** Linear immune and drainage filters commute ($L_D L_I = L_I L_D$) while nonlinear capacity-limited filters separate ($128/65 \neq 128/73$). Donanemab's `136` cases in doses 4–6 exceed the `108.53` equal-exposure fragility limit, and a **zero-healing** model fits all timing + `31.43%` recurrence data. Finally, `TRAILBLAZER-ALZ 6` (`NCT05738486`) registers **zero cognitive outcomes**, though bridging its 4-arm plaque/`p-tau217` curves predicts **`97.5%–102.1%`** 18-month clinical retention.

---

## Interactive Offline Digital Brain Laboratories

Open any of these self-contained HTML labs directly in your browser (zero internet or external CDN requests):

| Interactive Lab | What You Can Explore |
|---|---|
| [unified_ad_mechanism/lab.html](unified_ad_mechanism/lab.html) | Rotatable 3D protein coordinates (`ANO3/ANO6`, `Tau`, `TREM2`, `APOE`), electrical stabilization, $R_0^{\mathrm{tau}}$, MRI accounting & 18m cognition |
| [full_mechanism_lab/lab.html](full_mechanism_lab/lab.html) | Coupled 6-layer cross-species brain lab (isoforms → calcium → `PS` → pruning → hyperactivity → memory cliff → trials) |
| [ano3_kcnt1_hub/lab.html](ano3_kcnt1_hub/lab.html) | `ANO3` 3D structural variant mapper & `KCNT1`-vs-direct-lipid single-spine electrophysiology simulator |
| [aria_resolution/lab.html](aria_resolution/lab.html) | Capillary (`Trontinemab`) vs. arterial (`IgG1`) ARIA-E route, nonlinear non-commutation & rechallenge bounds |
| [aria_second_wave/lab.html](aria_second_wave/lab.html) | Interactive 3D blood-vessel simulator (RBCs, vascular amyloid, astrocytes, 40 tissue layers & 10-year restart) |
| [gap_workarounds/lab.html](gap_workarounds/lab.html) | `ANO3` GWAS MR, 4 off-drug trial gap curves, `TRAILBLAZER-ALZ 6` efficacy bridge & `TMS-EEG` perturbation ROC |
| [mechanism_discovery/lab.html](mechanism_discovery/lab.html) | Real human `DLBS` / `Mayo` / `TRAILBLAZER-ALZ 6` twin controls & Monte Carlo VOI explorer |
| [trajectories/biophysics/lab.html](trajectories/biophysics/lab.html) · [factorial/lab.html](trajectories/factorial/lab.html) · [washout/lab.html](trajectories/washout/lab.html) · [restoration/lab.html](trajectories/restoration/lab.html) | Focused biophysical kinetics, 4-arm factorial, protofibril washout & 192-network memory restoration labs |

---

## Key Manuscripts & Complete Repository Map

- **Unified Publication Manuscript (PDF):** [manuscripts/alzheimer_unified_study.pdf](manuscripts/alzheimer_unified_study.pdf) ([LaTeX](manuscripts/alzheimer_unified_study.tex))
- **Formal Lean 4 + Mathlib Proofs (`AM1–AM12` + `Certificate.lean`):** `formal_verification/` & `trajectories/Certificate.lean`

```text
amyloid-paradox-identifiability/
├── README.md                                  # Unified plain-English story, labs & reproduction guide
├── manuscripts/alzheimer_unified_study.*      # Unified publication manuscript combining all tracks
├── formal_verification/                       # Lean 4 + Mathlib proofs (AM1-AM12, zero sorry)
├── mechanism_discovery/                       # DLBS ds004856, ENIGMA HCP, Mayo N=248, CT.gov NCT05738486, MC VOI
├── trajectories/                              # Biophysics, discrimination, 4-arm factorial, human neurons, local tau,
│                                              #   tau sites/pair/tyr29, exon3_shield (+adult_brain, baseline_match),
│                                              #   flicker_to_pruning (+ps_recovery), washout, restoration
├── full_mechanism_lab/                        # 6-layer cross-species brain lab (45 tests)
├── unified_ad_mechanism/                      # 5-module 3D structure + SEA-AD/ROSMAP + LEV-AD/HOPE4MCI + R0^tau (48 tests)
├── ano3_kcnt1_hub/                            # 330 ANO3 variants + 1.03M human nuclei disproving KCNT1-only (37 tests)
├── aria_second_wave/                          # 3D blood-vessel simulator, continuum theory & PDF manuscript (21 tests)
├── aria_missing_178/                          # 81 vs 259 gap, recurrence bound, TRAILBLAZER-ALZ 4 & L_D L_I proof (60 tests)
├── aria_resolution/                           # Trontinemab, 319k Yang vessel cells, CAA-ri, nonlinear separation (46 tests)
├── gap_workarounds/                           # Bellenguez/FinnGen MR, 4 drug-pause curves, ALZ 6 bridge & TMS-EEG (44 tests)
├── sex_difference_study/                      # CLARITY AD verbal-memory screening gate vs TRAILBLAZER-ALZ 2
├── three_questions/ & scripts/ & tests/       # Core Part I-III derivations, Braak simulator & base tests
└── literature/verified_bibliography.bib       # Verified PubMed/PMC/OpenNeuro/Zenodo/GWAS/FDA bibliography
```

## Reproduction

Each module includes its own self-contained runner (`run.sh` or `pytest`), and the core suite runs via:
```sh
sh mechanism_discovery/run.sh
./reproduce_all.sh
```

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)
