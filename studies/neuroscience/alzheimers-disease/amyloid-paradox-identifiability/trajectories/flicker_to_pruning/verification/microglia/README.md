# Does reducing engulfment preserve function?

[Source records](observations.csv) · [Experimental units](units.csv) · [Contrasts](contrasts.csv) · [Bounds on recovery](silence_bounds.csv) · [Extraction and analysis](reanalyze.py)

[INFERRED BOUND] **A smaller deficit in paired synaptic markers can coexist with more signs of damage.** In one mouse amyloid model, mice with impaired microglial recognition showed a smaller gap in paired markers. The gap was larger for a marker of the machinery for transmitter release. Separate cultures showed persistent calcium hyperactivity. Preserving a structure and restoring its function need separate tests.

[OBSERVED NEURON/PRECLINICAL] This reanalysis uses [Rueda-Carrasco et al., EMBO Journal 2023, PMID 37575021](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) and the [publisher's source data](https://doi.org/10.15252/embj.2022113246). The experimental perturbations were impaired TREM2 signaling, addition of microglia, and masking of exposed phosphatidylserine (PS) with Annexin V. The cultures showed **hyperactivity** after oligomer exposure. This differs from the fall in active neurons in [Buchholz et al., Figure 4E](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/).

[OBSERVED NEURON/PRECLINICAL] **Correction applied.** The [2024 author correction, PMID 39085649](https://doi.org/10.1038/s44318-024-00159-5) revises the design and analysis of Figures 3H and 4E, the Figure 2A channel label (magenta is PSVue), and the uptake data and replicate count for Figure 3B. This analysis uses the [corrected Figure 3B worksheet](https://pmc-oa-opendata.s3.amazonaws.com/PMC11377753.1/44318_2024_159_MOESM3_ESM.xlsx) and [full-precision Figure 4E fields](https://pmc-oa-opendata.s3.amazonaws.com/PMC11377753.1/44318_2024_159_MOESM4_ESM.xlsx).

## Animal measurements

[OBSERVED NEURON/PRECLINICAL] The six-month-old mice had either wild-type APP (WT) or the APP NL-F amyloid model. CV and R47H denote the common and impaired variants of Trem2. Each cell below is an average over animals. Sample sizes are in column order. Figures 3F and 3H use hippocampal CA1. Figure 4B samples the dentate hilus.

| Source panel and measurement | WT, CV | NL-F, CV | WT, R47H | NL-F, R47H | Mice |
|---|---:|---:|---:|---:|---|
| 3C · C1qa transcript area relative to WT | 1.000 | 2.521 | 1.110 | 1.078 | 4 / 4 / 3 / 3 |
| 3F · Lysosomal Homer1 volume per 100 units of microglial volume | 0.079 | 0.225 | 0.125 | 0.120 | 6 / 6 / 6 / 6 |
| 3H · Syt1/2–Homer1 paired density relative to respective control | 1.000 | 0.818 | 1.000 | 0.953 | 6 per group |
| 4E · Bassoon density on the source's relative scale | 1.000 | 0.897 | 0.974 | 0.776 | 4 per group |
| 4B · Homer1 puncta with PSVue, % | — | 1.512 | — | 4.824 | — / 3 / — / 4 |

[OBSERVED NEURON/PRECLINICAL] The authors ran Figures 3H and 4E in separate sets of technically paired experiments for the two Trem2 backgrounds. In the corrected 4E workbook, the formulas in columns G–J divide all raw field densities by the same WT average in B30.

[INFERRED BOUND] The calculation here retains that scale and compares NL-F with the respective control within each background. Treating every field as an independent animal would overweight mice with more usable images.

[INFERRED BOUND] Subtract WT from NL-F within each background. In CV the paired-marker gap was **−0.182** and the Bassoon gap **−0.103**. In R47H they were **−0.047** and **−0.199** respectively. Pair identities are unavailable. Deleting any possible combination of one exposed and one control mouse, while holding the published scales fixed, gave paired-marker gaps from −0.207 to −0.151 in CV and −0.064 to −0.025 in R47H. These are sensitivity ranges. They cannot establish a genotype interaction or quantify uncertainty in normalization.

[INFERRED BOUND] This is a challenge to equating paired puncta with working contacts. Reduced uptake could leave more damaged structures visible. TREM2 can affect other microglial functions, and Bassoon staining alone cannot measure transmission. The files give no IDs to match animals across panels. No within-animal association or mediation estimate follows from this comparison.

## Functional and recognition perturbations

[OBSERVED NEURON/PRECLINICAL] Figure 2G contains **2,524 spine measurements** in three experimental blocks. Spontaneous calcium transients were counted over one minute. Counts per block, arm and time ranged from 13 to 251 spines. Each entry below gives equal weight to the three within-block medians. Figure 2J gives the mean of three within-block medians of PSVue puncta per 100 µm² at 48 hours.

| Oligomer challenge | Baseline events/min | 24 h | 48 h | 48 h PSVue |
|---|---:|---:|---:|---:|
| Neurons alone | 1.00 | 7.67 | 17.00 | 4.62 |
| Neurons and microglia | 1.83 | 7.17 | 1.00 | 1.01 |
| Neurons and microglia, PS masked | 5.83 | 9.00 | 19.33 | 4.62 |

[INFERRED BOUND] Baselines differ. Subtracting each arm's baseline before comparing PS masking with unmasked coculture gives **+14.33 transients/min** at 48 hours. The three block contrasts are +3.5, +13 and +26.5. Removing one block gives +8.25 to +19.75. Substituting within-block means for medians gives +15.09. Setting the reference to 24 hours gives +16.50 with medians. A two-sided sign test with only three independent blocks cannot attain P below 0.25. The PS probe and mask concern the same lipid, so probe availability deserves a separate control.

[OBSERVED NEURON/PRECLINICAL] In Figure 4D the reported 48-hour experiment medians were 2, 1, 0, 2 with CV microglia and 6, 9, 9 with R47H microglia. Their averages were **1.25 versus 8.00 transients/min**. Neurons alone averaged 12.33. Figure 4D and Figure 2G are treated as separate panels, with no assumption that they are independent replications.

[OBSERVED NEURON/PRECLINICAL] In Figure 3B, three-hour uptake of oligomer-bound versus control synaptosomes averaged 56.47 versus 20.56 fluorescence-area units with CV microglia (four experiments) and 13.37 versus 9.73 with R47H (three experiments). Figure 1E gave normalized uptake of 25.01 with oligomers versus 8.20 after PS masking and 1.00 for control material. Each Figure 1E arm has three experimental summaries. In Figure 1A, primary mouse microglia received human synaptosomes. Normalized three-hour uptake averaged 1.00 for control material, 2.77 for Alzheimer material and 0.42 for PS-masked Alzheimer material, with six donor summaries per condition.

[INFERRED BOUND] Isolated particles can test uptake selectivity but cannot distinguish engulfment of a recoverable connection from clearance of debris. The culture manipulation changes a functional outcome, but neither perturbation isolates engulfment alone. Increased calcium activity could reflect dysregulation. Interpreting it automatically as recovery would invert this experiment's biological question.

## What can be timed at an individual spine?

[OBSERVED NEURON/PRECLINICAL] Figure 1G gives PSVue–Homer1 signal relative to baseline. At 0, 15, 30 and 45 minutes the equal-weight means of the three experimental blocks were **1.00, 2.47, 3.27, 4.44** with oligomers and **1.00, 1.44, 1.65, 2.14** in controls. Figure 2A shows an example of contact and internalization. The authors selected mobile Homer1 puncta close to microglia for the ten-minute Figure 2B analysis. Across the three blocks, 73.14% of mobilized puncta were PS-positive. The workbook contains 27, 17 and 8 region pairs, although the caption states 15–30 per experiment. In Figure 2F at 48 hours, the three PS-positive spine medians were 1, 7 and 14 transients/min against 0, 0.5 and 1 for PS-negative spines.

[INFERRED BOUND] The 73.14% is the proportion carrying a signal *among mobilized puncta*. It cannot be reversed to predict removal among tagged contacts. The representative movie and frequency sheets supply no shared spine identifier linking an earlier functional recording to subsequent uptake and permanent absence. Rows appearing at the same position in two columns cannot be taken as paired spines.

[INFERRED BOUND] **Even under a fixed-population assumption, the quiet-to-active transition remains unidentified.** Define quiet as zero transients during that minute. Suppose the observed proportions in each block were exact margins on the same closed set of spines. If fractions x and y are quiet at the first and second time, the fraction quiet then active lies between max(0, x − y) and min(x, 1 − y). These limits follow by putting as many or as few of the first quiet spines as possible into the second quiet set. The [calculation](silence_bounds.csv) applies these limits separately in each block before averaging.

[OBSERVED NEURON/PRECLINICAL] In unmasked coculture the mean quiet fraction was **18.09% at 24 hours and 39.56% at 48 hours**. Every block had a higher quiet fraction at the later measurement.

[INFERRED BOUND] Both **zero and all** of the earlier quiet spines could have become active in each block, with other spines becoming quiet. That spans 0–18.09% of all spines after averaging. The actual record counts change across times, so even this fixed-population exercise is hypothetical. A one-minute gap in activity also need not imply biological silencing. Contact-level tracking with independent measures of transmission, structural continuity, tag deposition and internalization would directly address this ambiguity.

## Human comparison

[OBSERVED HUMAN TISSUE] Figure 4H reports cleaved caspase-3 relative to procaspase-3 in postmortem human synaptosomes. Mean ratios were 0.292 for nondemented controls (n = 9), 1.307 for Alzheimer cases (11), 1.005 for variant controls (5) and 1.550 for variant Alzheimer cases (10). The authors grouped TREM2 risk variants.

[INFERRED BOUND] Within Alzheimer cases, the variant-minus-comparison gap was +0.243. Removing one donor at a time gave −0.054 to +0.407. The human contrast is sensitive to individual observations. Neither a mouse R47H-specific effect nor the presence of exposed PS can be inferred from this ratio alone.

## Reproduce the extraction

Run from this directory. The offline calculation uses the Python standard library. The test command requires pytest.

```sh
python3 -B reanalyze.py
python3 -B -m pytest -q -p no:cacheprovider test_microglia.py
python3 -B reanalyze.py --fetch
```

[INFERRED BOUND] The first command recomputes 297 unit summaries (including alternative summaries of the same observations), 63 contrasts and 24 rows of marginal bounds. The last command is optional. It requests selected XLSX entries from the four public ZIPs by byte range and two standalone correction files, verifies each SHA-256 digest and checks the 3,358 saved numerical cells against fresh extraction. Add `--rebuild` with `--fetch` to replace the saved cells. If byte ranges are unavailable, `--books PATH` reads local copies named with the workbook IDs, such as `2G-H.xlsx`.

[INFERRED BOUND] [manifest.csv](manifest.csv) identifies each archive and original member. In [observations.csv](observations.csv), the tuple of workbook, sheet and cell identifies a record. Multiply raw by scale to obtain the analysis value. Figure 4B converts fractions to percentages. Figure 4E applies the B30 denominator to raw densities and averages within the four consecutive six-row blocks per group (84 fields in all). These reproduce the published animal means to within 0.001. Missing cells are omitted and measured zeros retained. The analysis checks reconstructed means or medians against source summaries in 2B, 2F, 2G and 2J. For 1G it uses the three region blocks. For the remaining panels it uses supplied donor, mouse or experiment summaries. Figure 4D calls its summary columns “Animal median” while its caption refers to independent experiments. No spine-level significance tests are used.

[INFERRED BOUND] In [contrasts.csv](contrasts.csv), each difference is left minus right. Deletion removes one block for the explicitly grouped culture measurements and one record at a time for unlinked summary columns. For 3H and 4E it removes each possible exposed/control pair. For the four-group 3C and 3F contrasts it removes one animal at a time. Removing one record is a sensitivity check even when matching information is incomplete. These comparisons are exploratory.

Source credit © 2023 Rueda-Carrasco et al., [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Numerical cells were selected, reshaped and summarized. The original source archives are [Figure 1](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s012.zip), [Figure 2](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s001.zip), [Figure 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s015.zip) and [Figure 4](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s005.zip).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../README.md#study-index)
