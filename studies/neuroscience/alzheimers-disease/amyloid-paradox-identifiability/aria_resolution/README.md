[INFERRED PHYSICAL BOUND] **A brain scan shows where fluid collected. It cannot tell us whether the body’s defenses irritated a blood vessel first or whether waste backed up around it first. Both can leave the same signs.**

[INFERRED PHYSICAL BOUND] **Takeaway — Where the material goes matters. The repeat cases can be explained without assuming that vessels healed, and they also leave room for real healing.**

# What starts ARIA-E, and what changes when it happens again?

[Open the offline explorer](lab.html) · [Model equations](METHODS.md) · [Seven antibodies](ANTIBODIES.md) · [Human cell atlas](atlas/README.md) · [Spontaneous inflammation](spontaneous/README.md) · [Recurrence proof](replay/README.md) · [Four-drug recurrence audit](replay/EVIDENCE.md)

[INFERRED PHYSICAL BOUND] ARIA-E is swelling or fluid seen on brain imaging during anti-amyloid treatment. **M2** proposes that antibody-triggered immune activity starts leakage around blood vessels. **M3** proposes that material released from plaques temporarily overwhelms a local exit route. Either process could amplify the other. The central result is that the two orders give distinct mathematical predictions, yet the evidence does not reliably choose between them.

## 1. The recurrence result changes when we use more of the first episode data

[OBSERVED HUMAN TRIAL] [Zimmer et al., eFigure 4](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf#page=34) shows **259** first detections after infusions 1–3, **136** after 4–6 and **49** later. We read all 76 genotype-by-infusion entries from the vector figure. [Among 315 people given further treatment after resolution, 99 had another episode](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/). The group includes people who did not interrupt treatment. The duration of comparable renewed exposure for all returners was unavailable.

[INFERRED PHYSICAL BOUND] **The old equal-exposure model fails a check before the second episode is considered.** With 19 identical opportunities and fixed differences in susceptibility, the first 259 and final 444 allow at most **108.53 expected cases** in the middle block. The published count is 136. Equivalently, matching the first two blocks as expectations requires at least 536.15 total. The exploratory one-sided tail under the restricted sampling model is about 1.0%. Different MRI opportunities, exposure and biological changes can all violate this model.

[INFERRED PHYSICAL BOUND] Retain only the assumption that the first three infusions account for 3/19 of the original effective challenge. Permit unequal timing thereafter. The mathematical floors below allow selection into further treatment by unmeasured susceptibility. They are conditional expectations at the published margins.

| [INFERRED PHYSICAL BOUND] Minimum recurrence with no repair | Repeat at 3/19 of original challenge | Full repeat |
|---|---:|---:|
| Original pooled analysis | 30.96% | 38.17% |
| Using APOE-specific timing and return counts | **31.16%** | **40.24%** |
| [OBSERVED HUMAN TRIAL] Actual returners, unknown effective challenge | 31.43% | Same observation |

[INFERRED PHYSICAL BOUND] Matching each genotype separately is stricter. Even at 3/19 the noncarrier group misses its floor by just **0.54 expected case**. The largest common minimum repeat challenge compatible with all three genotype margins under the stated assumptions is about **13.49%** of the original course. This is a mathematical boundary. It is not a measured exposure or a percentage of healed vessels. The exact binomial interval for 99/315 alone is 26.34–36.87%. The estimated floors also have uncertainty.

[IN-SILICO SIMULATION] A [finite counterexample](replay/results/finite_types.csv) uses unchanged susceptibility, highly unequal risks within groups, genotype-specific observation timing, selective return and an assumed 7% repeat challenge. It reproduces all 57 known-genotype timing cells as well as the reported recurrence, MRI and severity margins used in the analysis. It is deliberately flexible. It shows why the minimum structural healing required by these records is **zero**. It does not show that nobody healed.

![Exposure check and recurrence floors](replay/figures/recurrence.png)

[OBSERVED HUMAN TRIAL] The [four-antibody audit](replay/EVIDENCE.md) separates 28/96 lecanemab continuers, 109/362 aducanumab first cases, and 95/194 gantenerumab recipients with resolution, more exposure and an MRI. The [EMA lecanemab review, p. 216](https://www.ema.europa.eu/en/documents/assessment-report/leqembi-epar-public-assessment-report_en.pdf#page=216) documents three recurrences among four selected extension entrants after a mean 40-month gap. [INFERRED PHYSICAL BOUND] That is direct evidence that a second episode years later is possible. Four selected people cannot estimate a general probability after a long break. The denominators above cannot be pooled.

## 2. Anatomy helps explain why whole-brain plaque loss is misleading

[OBSERVED HUMAN TRIAL] In [ALZ 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/) the week-24 PET reductions were 62.10 and 16.41 Centiloids with donanemab and aducanumab. [INFERRED PHYSICAL BOUND] That is 3.78 times as much plaque loss. Reading the MRI curves at day 168 gives roughly 21.0% and 22.4% edema. These are graph estimates, sensitive to the timing of the week-24 scans.

[OBSERVED HUMAN TRIAL] In [Brainshuttle AD, CTAD 2025 slides 9, 14 and 15](https://medically.roche.com/content/dam/pdmahub/restricted/neurology/ctad-2025/CTAD-2025-presentation-kulic-brainshuttle-tm-ad-new-interim-results.pdf#page=9), 54/59 evaluable high-cohort trontinemab recipients reached ≤24 Centiloids at day 196. Only one person among 75 in that **blinded cohort including placebo** had recorded ARIA-E. Baseline figures show 61 active recipients. [INFERRED PHYSICAL BOUND] If these sets align, at most **1/61 (1.64%)** on active treatment had a recorded event. The corresponding 95% exact upper sampling limit is 8.8%. Follow-up, eligibility and imaging differ across drugs. A definitive long-term rate below 5% or faster clearance than donanemab cannot be established from this comparison.

[OBSERVED BIOCHEMISTRY] [Human leptomeningeal fibril measurements](https://pmc.ncbi.nlm.nih.gov/articles/PMC11091209/#Tab3) provide a separate vessel-wall binding signal for six conventional antibodies. The [shuttle construct](https://pmc.ncbi.nlm.nih.gov/articles/PMC10572082/) retains context-dependent Fc function. Its human arterial exposure is unknown. A [second binding study](https://pmc.ncbi.nlm.nih.gov/articles/PMC13079063/) challenges simple rankings based on vascular preference.

[IN-SILICO SIMULATION] In the [joint seven-product test](results/joint.csv), reducing the assumed fraction of the tissue signal reaching the wall let **both** orders accommodate the shuttle. At an illustrative 20% wall exposure relative to gantenerumab, the corresponding M2 and M3 predictions for cohort 4 were 24.55% and 24.61% with full tissue transmission, versus 0.85% and 1.02% with 10% transmission. Allowing exposure time to matter also shifted predictions. These are model scenarios. Two drugs lacked comparable plaque measurements and the shuttle case allocation is blinded. [All assumptions and sensitivity analyses](METHODS.md#3-cross-antibody-model-and-transfer-tests)

![Cross-antibody holdouts and the shuttle stress test](figures/routes.png)

## 3. What the human cells and biopsies actually show

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] We processed **25 human RNA count matrices from 17 donors**, covering 319,449 starting barcodes in [Yang et al., GSE163577](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE163577). All 14 requested genes are in the [donor-balanced analysis](atlas/README.md). In hippocampus, TFRC RNA was detected in 30.47% of capillary lining nuclei and 12.71% of arterial lining nuclei, higher in capillaries in 16 of 17 donors. In 11 matched donors, at least one of the three Fc receptor genes was detected in 24.42% of perivascular macrophage-like nuclei and 25.05% of microglia-like nuclei. The corresponding C1q figures were 28.68% and 28.35%.

[INFERRED PHYSICAL BOUND] This supports cell-type differences while weakening claims of exclusivity. An [independent atlas](https://pmc.ncbi.nlm.nih.gov/articles/PMC11324530/) also found TFRC in both vessel zones. RNA cannot measure accessible receptor protein or transport. Dissociated nuclei cannot identify the particular vessel bordered by a macrophage. All 14 target genes were excluded from the cell identity rules used to test them.

![Fourteen genes in marker-defined human vascular and immune populations](atlas/figures/atlas.png)

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] In [25 biopsies with spontaneous CAA-related inflammation](https://pmc.ncbi.nlm.nih.gov/articles/PMC13823922/), 22 had signs of plaque removal and 22 had vessel injury. [INFERRED PHYSICAL BOUND] At least **19/25** must have had both, versus at most **16/59** comparison biopsies. Spontaneous swelling establishes that an infused antibody is unnecessary for this related syndrome. It does not establish that no material was being mobilized.

[OBSERVED BIOCHEMISTRY] A [replication study](https://pmc.ncbi.nlm.nih.gov/articles/PMC11514902/) found substantial nonspecific autoantibody assay signal. [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] In a [113-person registry](https://pmc.ncbi.nlm.nih.gov/articles/PMC8610623/), clinical recovery by three months reached 70.3%, while complete MRI recovery reached 45.1%. [INFERRED PHYSICAL BOUND] Improvement during immunosuppression can reflect treatment of a downstream inflammatory response. The [paired fluid measurements, treatment-selection caveats and pathology comparison](spontaneous/README.md) explain why this evidence cannot identify the first trigger.

## 4. We broke the mathematical symmetry. The clinical tie survives.

[INFERRED PHYSICAL BOUND] Linear stages in sequence can be interchanged. With a saturating immune response and a finite-capacity exit process, reversing them gives **128/65 versus 128/73** in a simple example. The [general proof](METHODS.md#1-break-the-symmetry-explicitly) shows why equality fails even with memory. Unknown input strengths or an insensitive final scan can still hide the difference.

[IN-SILICO SIMULATION] In [ALZ 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) the fitted models scored 37.69 for M2 and 44.17 for M3 when each arm was withheld in turn. Lower is better. A transient first-exposure term reversed this to 34.76 and 20.89. When the main comparison was withheld as a pair, the original models predicted −0.19 and +0.37 percentage points. Even the extended models predicted only +2.49 and +1.04. [INFERRED PHYSICAL BOUND] The recorded standard-minus-modified difference was **+9.99 points**. Neither family reliably predicted that difference.

![Nonlinear trajectories and sensitivity to MRI observation](figures/order.png)

[INFERRED PHYSICAL BOUND] **What could resolve it without new treatment assignments?** Locate existing pre-event samples with documented negative MRI after collection. In the same people and regions, compare calibrated immune activation with solute retention or outflow and an independent permeability measure. Test whether one signal appears while the other can still be excluded at relevant sensitivity and delay. For recurrence, link severity and genotype to actual exposure and MRI time remaining after resolution, including those who never returned. These data have not been verified as available. With only post-event tissue, bulk PET and aggregate counts, the initiating order and the physical healing fraction remain unidentified.

## Reproduce the study

[IN-SILICO SIMULATION] Open [lab.html](lab.html) directly for the four interactive experiments. It contains all data it displays, loads no remote assets, and blocks network connections. Change linearity, response memory, trial arm and tissue transmission, inspect either brain region, or vary the repeat challenge. The laboratory illustrates mechanisms and supplies no individual treatment or restart guidance.

[IN-SILICO SIMULATION] From this directory, the default command runs offline. It regenerates model tables, the targeted atlas analysis, the spontaneous and repeat analyses, five figure pairs and the explorer, then runs the tests. The project includes the compact expression snapshot. Use Python 3.12 with [these dependencies](requirements.txt). The runner uses a local environment or the existing trajectories interpreter if present. Set PYTHON to select another executable.

```sh
./run.sh
BROWSER_CHECK=1 ./run.sh
VERIFY=1 ./run.sh
```

[IN-SILICO SIMULATION] The second command adds Playwright with Chrome or Chromium and checks all panels at 390 and 1280 pixels with networking disabled. The third uses the network for [binding and registry checks](results/source_log.csv), the [vector-figure extraction](replay/verify_figure.py) and [spontaneous-study verification](spontaneous/verify.py). Full optional online re-extraction of the 25 matrices and independent spreadsheet is documented [separately](atlas/README.md#5-reproduction-and-provenance). The compact snapshot was re-extracted and compared. The default analysis does not fetch files.

[INFERRED PHYSICAL BOUND] This is a targeted evidence audit of accessible publications, regulatory reviews, conference materials and public datasets. Some trial counts, curve readings and source annotations were manually transcribed or carried forward from the prior verified work. Live checks cover the specified inputs. The remaining citations were reviewed manually. No restricted patient data or unpublished specimen histories were obtained. The [proof and numerical details](METHODS.md) distinguish observed inputs from assumptions, estimated quantities and simulations.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)
