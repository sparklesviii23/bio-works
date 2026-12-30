[INFERRED PHYSICAL BOUND] **A person can keep a small advantage on a memory test after treatment stops for two reasons.** Some brain connections may have survived, or the connections still there may keep working better for a while. The same scores fit both stories.

[INFERRED PHYSICAL BOUND] **One-line takeaway — The human data challenge a quick, complete loss of benefit, but they still cannot tell us how many connections were saved.**

# Four tests of the Alzheimer’s mechanism

[Open the offline explorer](lab.html) · [Methods and proof](METHODS.md) · [Rebuild](run.sh) · [Frozen input checksums](INPUTS.sha256)

## 1 · Does less ANO3 protect people?

[OBSERVED HUMAN GENETICS] In [GTEx cortex](https://gtexportal.org/api/v2/association/dyneqtl?gencodeId=ENSG00000134343.14&variantId=chr11_26339669_G_A_b38&tissueSiteDetailId=Brain_Cortex&datasetId=gtex_v10), rs1015267-A tracked lower ANO3 expression. The allele tracked about 2.3% lower Alzheimer odds in [Bellenguez](https://www.ebi.ac.uk/gwas/studies/GCST90027158/) and about 0.9% lower odds in [FinnGen R12](https://finngen.gitbook.io/documentation/data-download).

[INFERRED PHYSICAL BOUND] Per normalized unit of lower expression, the estimates were **0.841** (95% interval 0.740–0.955) and **0.936** (0.765–1.146), respectively. Instrument F = 24.36. The first result missed correction across both disease datasets (q = .077). FinnGen had just 18% power at an odds ratio of 0.90. A direct variant effect of ±0.01 log odds allows the first interval to include 1. No consistent independent support emerged for higher ATP11A/C expression. ATP8A1 lacked a paired lead. An ANO6 subtype signal did not generalize to the other overall disease analysis. No coding variant passed correction.

[INFERRED PHYSICAL BOUND] **What changed** — ANO3 is worth following. These data cannot establish an amyloid interaction, an age delay, slower decline or the direction of lipid transport. Under matched ATP dependence, lower outward flow and faster inward return give exactly the same equilibrium, even at zero ATP. The informative measurement is the rate of change from two starting lipid levels with controlled calcium and a separate inward-flow readout.

[IN-SILICO SIMULATION] In the reference example the two paths differ most at 1.77 minutes, by 5.87 percentage points. Calcium changes can reverse the sign. The [ATP and cell anchors](METHODS.md) are laboratory proxies. [Genetic evidence and negative controls](genetics/README.md) · [Figure 1](figures/01_transport.pdf)

## 2 · What survived a treatment pause?

[OBSERVED HUMAN TRIAL] For [Study 201](https://pmc.ncbi.nlm.nih.gov/articles/PMC9768996/#Fig7) extension volunteers, the CDR-SB score advantage was about **0.86 points at 18 months, 0.83 after 90 days off and 0.66 on return** after an average two years off. The interruption ranged from 9 to 59 months. The earlier treatment groups still differed substantially in plaque levels. Only 180 of 856 randomized participants entered the extension across all groups.

[OBSERVED HUMAN TRIAL] In [CLARITY AD](https://mediacenteratypon.nejmgroup-production.org/NEJMoa2212948_protocol.pdf#page=257) week 13 included cognition and drug-related sampling. The [three plasma markers](https://mediacenteratypon.nejmgroup-production.org/NEJMoa2212948_appendix.pdf#page=32) first had planned follow-up at week 27. In [donanemab early stoppers](https://pmc.ncbi.nlm.nih.gov/articles/PMC9577883/) p-tau217 separation persisted to week 76. In [GENERATION](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567862/) the cognitive disadvantage narrowed from 2.8 to 0.5 RBANS points after washout. Comparable off-treatment curves could not be verified for EPOCH or APECS.

[IN-SILICO SIMULATION] We assembled 217 contrasts and jointly fitted 147 from all four evidence families. With biomarker and cognitive timing tied together, the estimated reversible share is **71–92% at six months and 41–77% at 18 months**. Repeating the fit with the earlier three-state model gives 76–91% and 47–75%. Forcing rapid reversal instead brings the first model’s 18-month range down to 0–14%. These are assumption-dependent sensitivity ranges.

[INFERRED PHYSICAL BOUND] **What changed** — Fast and complete erasure is under pressure, especially if we trust the selected follow-up groups. None of six unadjusted off-treatment contrasts survives the six-way correction. The long gap alone leaves **0–100% reversible** possible. Allow independent timing and omit the external control group, and both visits span 0–100% in the flexible fit. We constructed trajectories reproducing the same CDR-SB gaps at every combination of the two extremes without regrowing lost connections. A randomized interruption with verified washout, blinded restart and serial measures of connectivity would be more decisive.

[Trial transcriptions](pauses/README.md) · [Fits and counterexamples](METHODS.md) · [Figure 2](figures/02_pause.pdf)

## 3 · Did slower introduction preserve clinical benefit?

[OBSERVED HUMAN TRIAL] [TRAILBLAZER-ALZ 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) found changes of −72.1 and −70.9 Centiloids at week 76 for standard and modified groups. Week 12 had plasma data only for this comparison. The first follow-up plaque scan was week 24. The trial supplied no direct clinical efficacy comparison.

[IN-SILICO SIMULATION] Four projections give **97.5–102.1%** retention at their reference settings. Allowing nonnegative mixtures gives a simulated envelope of **88.3–118.8%**, equivalent to a signed loss of **−0.135 to +0.086 CDR-SB points** if the ALZ 2 anchor transfers. Negative loss means more benefit. The FDA-style reconstruction overpredicts trough exposure. The direct soluble signal is a proxy. These ranges cannot establish clinical equivalence.

[INFERRED PHYSICAL BOUND] **What changed** — Similar benefit is plausible under four specified mechanisms. Even fixing the scan averages, changing only when plaque fell between scans allows **42–224%** retention under the cascade law. No positive lower bound survives unrestricted clinical pathways. A direct randomized functional comparison is still needed.

[OBSERVED HUMAN TRIAL] In an [observational series](https://pmc.ncbi.nlm.nih.gov/articles/PMC13627248/), the nearest blood draw in 14 evaluable cases preceded MRI detection by a median 11.5 days. GFAP and NfL showed no significant pre-scan change.

[INFERRED PHYSICAL BOUND] Only **3–7 of 14** nearest samples could fall in the week ending at detection, under the published rounded timing constraints. If a seven-day signal ended three days earlier, zero overlap is possible. The 49 scheduled measurements across four antibodies do not identify when leakage started. Prospective sampling must bracket the last negative and first positive scans.

[Four-arm data and models](bridge/README.md) · [Vascular audit](vascular/README.md) · [Figure 3](figures/03_bridge.pdf)

## 4 · Can a brain challenge reveal what remains?

[INFERRED PHYSICAL BOUND] Pooling [three placebo-controlled drug comparisons](https://dementiapartnerships.com/wp-content/uploads/sites/2/nice-ta111.pdf#page=15) gave an ADAS-Cog advantage of **1.83 points in mild and 3.97 in moderate disease**. The moderate-minus-mild difference within drugs was +1.98 (1.23–2.72). Advanced disease still showed benefit on a different scale. This challenges an early collapse in average symptomatic response. It cannot locate a memory-recovery cliff or establish that no new synapses formed.

[OBSERVED HUMAN TRIAL] The [acute donepezil challenge](https://pubmed.ncbi.nlm.nih.gov/19262966/) showed a maze-task difference within hours. [Galantamine](https://pmc.ncbi.nlm.nih.gov/articles/PMC9306507/) changed electrical activity without a clear delayed-recall advantage. The two signals can diverge.

[IN-SILICO SIMULATION] In 192 earlier networks, inferred repair changed recall by +2.54 percentage points at 50% deletion and −2.29 at 75%. Those deletion levels have no measured conversion to human severity. If half of each published reference contrast applied to the hidden states, single-test AUROC would be **0.754 for P30, 0.637 for stimulation complexity and 0.581 for the acute task**, versus 0.500 for matched static scores.

[INFERRED PHYSICAL BOUND] **What changed** — We now know the signal needed to beat chance by a useful margin. An AUROC of 0.80 requires a 1.19-SD difference under the equal-noise model. Neither recoverable versus erased memories nor fluid-related shrinkage versus tissue loss has validated labels in these studies. Zero transfer still gives 0.50. Validation needs sham-controlled responses and independent follow-up of memory content and tissue integrity.

[Human data, ROC proof and falsification tests](circuits/README.md) · [Figure 4](figures/04_circuits.pdf)

## Verify and explore

[IN-SILICO SIMULATION] **Verification** — A clean copy regenerated every derived table, figure and the explorer with matching checksums. All 44 tests passed. Desktop and mobile checks covered five widths and recorded zero network requests. Both figure formats were visually reviewed.

Run `./run.sh` to rebuild from the frozen inputs and run the test suite. Open [lab.html](lab.html) directly for offline use. The [methods](METHODS.md) describe installation and optional browser verification. The figures are available as 300 dpi PNGs and vector PDFs in [figures](figures/).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)
