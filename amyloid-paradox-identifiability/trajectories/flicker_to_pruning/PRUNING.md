# How quickly could glia remove a synapse?

[Main study](README.md) · [Study summaries](data/pruning.csv) · [Human cell uptake](data/uptake.csv) · [Mouse complement data](data/complement.csv) · [Source checks](audit_pruning.py)

[INFERRED BOUND] **A glial cell can take up material quickly. The missing quantity is the chance that a particular quiet contact will be selected for permanent removal.** None of the sources below tracks a silenced human contact through complement deposition, internalization and enduring loss. A transition rate would require the number of such events divided by time at risk across all eligible contacts, including those that wake up or remain quiet.

## Human cortex at autopsy

[OBSERVED HUMAN TISSUE] [Taddei et al., 2023, PMID 37812432](https://pmc.ncbi.nlm.nih.gov/articles/PMC10562992/) studied 19 donors with dementia and 13 cognitively resilient donors at Braak III–IV, plus eight controls at Braak 0–II. The sampled visual cortex lacked neurofibrillary tangles in both III–IV groups. Local plaque area averaged 1.5% versus 2.9% (P = .60). The larger cohort included primary age-related tauopathy and had greater vascular burden in dementia. Density measurements used layer II, six to eight fields per donor.

[OBSERVED HUMAN TISSUE] Group means and reported standard deviations follow. Figure 1 used 14, eight and six brains respectively. Figure 4 used a separate analysis of four, four and two brains with 20 microglia and 30 astrocytes in all. The latter case comparison matched plaque, thread and vascular burdens.

| Readout | Dementia | Resilient | Control | Source |
|---|---:|---:|---:|---|
| Mature paired puncta, ×10⁷ per expanded mm³ | 3.40 ± 1.05 | 5.60 ± 1.50 | See below | Fig 1, Results |
| Mature puncta inside microglia, % | 13.3 ± 3.9 | 2.6 ± 1.9 | 0.9 ± 0.5 | Fig 2 |
| Mature puncta inside astrocytes, % | 17.2 ± 10.9 | 3.7 ± 4.0 | 2.7 ± 1.8 | Fig 2 |
| TOC1+ presynaptic puncta inside microglia, % | 7.4 ± 1.8 | 5.1 ± 1.9 | 3.7 ± 0.8 | Fig 4 |
| TOC1+ postsynaptic puncta inside microglia, % | 11.6 ± 3.6 | 6.8 ± 1.3 | 7.4 ± 2.5 | Fig 4 |
| TOC1+ presynaptic puncta inside astrocytes, % | 7.0 ± 2.1 | 4.3 ± 2.6 | 4.0 ± 0.7 | Fig 4 |
| TOC1+ postsynaptic puncta inside astrocytes, % | 7.9 ± 2.2 | 5.3 ± 1.8 | 3.0 ± 1.5 | Fig 4 |

[OBSERVED HUMAN TISSUE] Figure 1 defines mature puncta by paired synapsin 1 and PSD95. The authors report deficits of 43% presynaptic, 33% postsynaptic and 38% mature versus controls. They quote the control density as 5.5 × 10⁹/mm³ on the original tissue scale. The caption gives a correction factor of approximately 100 for expanded tissue. Figure 2 reports group differences at P < .001 for microglia and P = .001 for astrocytes. The Methods use fully internalized puncta normalized to individual glial cell volume and the total puncta count in that section, selecting ameboid Iba1+ cells and GFAP+ cells. The Figure 2 legend does not specify group sizes, so those cells in the CSV are blank.

[OBSERVED HUMAN TISSUE] Figure 4 uses TOC1 to detect oligomeric tau and bassoon or PSD95 to identify the two sides. The Results give a resilient astrocytic presynaptic SD of 2.6, while the abstract gives 2.2. The table follows the Results. **Among already engulfed puncta** in dementia, the authors report TOC1 positivity of 91% for presynaptic and 93% for postsynaptic puncta in microglia, and 63% and 60% respectively in astrocytes.

[INFERRED BOUND] The measured dementia-to-resilient ratios are 0.607 for paired density, 5.12 for the microglial index and 4.65 for the astrocytic index. The glial indices overlap biologically and have separate normalizations. They cannot be added to count losses. The proportion of engulfed material containing tau also cannot be inverted to give the risk of engulfment among all tau-positive contacts. TOC1 does not specify 1N4R or complement.

[INFERRED BOUND] With steady inflow and comparable detection, visible intracellular cargo is proportional to uptake per unit time multiplied by the average time until the signal disappears. Fivefold higher uptake and fivefold longer persistence are alternative explanations of the same fivefold snapshot difference. Pre-existing damage followed by debris clearance could also produce it. [The study's limitations](https://pmc.ncbi.nlm.nih.gov/articles/PMC10562992/) explicitly allow direct tau injury and subsequent glial clearance. The data support relative sparing in resilient brains, with measurable engulfment in both groups.

## Human cells given isolated synaptic material

[OBSERVED NEURON/PRECLINICAL] [Tzioras et al., 2023, Figures 4–6, PMID 37652017](https://pmc.ncbi.nlm.nih.gov/articles/PMC10518633/) gave human glial cultures isolated postmortem synaptic particles. Uptake into acidic compartments activates a fluorescent dye. The following reanalysis of the [Edinburgh source spreadsheets](https://doi.org/10.7488/ds/7492) pairs Alzheimer and control material within each neurosurgical microglial donor. The raw index measures cells with a detectable uptake signal per 100 cells. Each time point uses available pairs.

| Time after adding material | Donors | Alzheimer material | Control material | Paired gap ± SD | Pairs higher with Alzheimer material |
|---|---:|---:|---:|---:|---:|
| 10 min | 11 | 10.32 | 5.68 | 4.64 ± 6.84 | 8 |
| 30 min | 11 | 37.94 | 30.68 | 7.26 ± 10.75 | 9 |
| 60 min | 11 | 51.36 | 43.43 | 7.92 ± 8.11 | 10 |
| 120 min | 10 | 48.15 | 40.89 | 7.26 ± 8.32 | 9 |

[INFERRED BOUND] From zero to 30 minutes the mean index rose by 1.26 versus 1.02 points/min. This is a finite difference in glial uptake signal. The quantity can decrease. It cannot provide a synaptic death rate. Dropping one donor at a time gives a 60-minute difference of 6.41–8.79 points. This range checks sensitivity to one donor and carries no confidence level.

[OBSERVED NEURON/PRECLINICAL] Figure 5D normalizes each experiment to its final control. The corresponding 60-minute means are 125.99 and 96.76 on that scale. One donor ended at 60 minutes and one had a 10-minute grid. The source file repeats three identical zero-time rows, which count only once. In primary fetal astrocytes a different fluorescent index reached 76.64 versus 64.74 at 24 hours and 120.23 versus 100 at 48 hours after normalization. The released file contains nine plate IDs, while Figure 4C reports eight independent replicates. The CSV describes all available plates without treating them as nine independent donors. In Figure 6, blocking MFG-E8 reduced uptake of Alzheimer material. The control antibody also reduced microglial uptake in that comparison.

[INFERRED BOUND] These experiments start with disconnected material already available to glia. Selection of intact contacts, activity recovery and the lifetime of a human cortical synapse remain outside this assay.

## Timing, rescue and conflicting directions

[OBSERVED NEURON/PRECLINICAL] **Assay-specific recovery.** [Buchholz et al., 2025, §2.13 and Figures 4–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) used an hour of amyloid exposure before indicator staining and measured spontaneous calcium activity in human-derived neurons. The assay did not follow the same cells through withdrawal. In [Nimmrich et al., Figures 2A and 4D](https://pmc.ncbi.nlm.nih.gov/articles/PMC6671006/), rat hippocampal cultures exposed to an amyloid globulomer showed evoked inhibitory current amplitude at 78 ± 3% of baseline within seven minutes (six cells) and 109 ± 14% after ten minutes of washout (four cells). Miniature excitatory current frequency remained depressed, 68 ± 7% during exposure and 55 ± 9% after washing (six cells).

[OBSERVED NEURON/PRECLINICAL] **A transient signal can precede structural change.** In [Arbel-Ornath et al., 2017, Figure 3 and Figure S2](https://pmc.ncbi.nlm.nih.gov/articles/PMC5361864/), mouse cortical resting calcium rose after oligomer-rich medium at one hour and returned to baseline by the five-hour measurement. Spine density changed by −0.2 ± 4.1% at one hour (four mice) and −28.7 ± 4.3% at 24 hours (three mice). The calcium measure was resting concentration. The study did not assign the loss to complement.

[OBSERVED NEURON/PRECLINICAL] **Complement rescue after amyloid.** [Hong et al., 2016, Figures 1–4, PMID 27033548](https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/) give three distinct comparisons.

| Preparation | Observed time | Result |
|---|---|---|
| J20 hippocampus | Age one month, then three to four months | More C1q at PSD95 puncta at one month with preserved density. Fewer paired puncta later. |
| Acute oligomers in wild-type mice | By 72 hours | Hippocampal paired puncta declined. C1qa deletion or concurrent C1q blockade protected density. C3 deposition fell with C1q inhibition. Separate Homer-GFP experiments showed uptake and protection with CR3 deletion. |
| APP/PS1 hippocampus | Age four months | Removing C3 prevented the observed density deficit. |

[INFERRED BOUND] These observations establish a window in which a group difference appeared under an acute challenge. They do not measure a 72-hour waiting time after silencing, a separate C1q-to-C3 delay or the permanence of each missing punctum.

[OBSERVED NEURON/PRECLINICAL] **Quieter inputs can be preferred.** [Schafer et al., 2012, Figures 3–4](https://pmc.ncbi.nlm.nih.gov/articles/PMC3528177/) suppressed activity from one eye on postnatal day four. The next day, developing mouse thalamic microglia contained more input from the quieter eye. In separate C3- or CR3-deficient mice engulfment was roughly half the wild-type value.

[OBSERVED NEURON/PRECLINICAL] **The direction can reverse.** [Rueda-Carrasco et al., 2023, Figures 1F–I and 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) saw greater exposure of phosphatidylserine on spines over 45 minutes with amyloid. Of the Homer1 puncta mobilized by microglia during a ten-minute recording, 73% carried the signal. Labeled spines had *higher* calcium activity. Hyperactivity resolved by 48 hours with microglia present and persisted when phosphatidylserine recognition was blocked.

## A timed complement test in a different disease model

[OBSERVED NEURON/PRECLINICAL] [Andoh et al., 2025, Figures 5–6 and S9–S10](https://pmc.ncbi.nlm.nih.gov/articles/PMC11754728/) provide a useful separation of time scales. These means come from the [source workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC11754728.1/41467_2025_56342_MOESM9_ESM.zip). Mice had experimental febrile seizures. Each wild-type group used five mice, the CR3 knockout comparison three per group. PS indicates exposed phosphatidylserine.

| Measurement | Interval | Control | After seizures |
|---|---:|---:|---:|
| C1q+ PS+ inhibitory presynaptic puncta/mm² | 6 h | 111 | 1,302 |
| C3+ PS+ inhibitory presynaptic puncta/mm² | 6 h | 129 | 1,037 |
| Inhibitory presynaptic material in microglia, % control | 6 h | 100 | 363 |
| Inhibitory paired density, thousands/mm² | 24 h | 47.56 | 37.37 |
| Inhibitory paired density, thousands/mm² | 72 h | 48.08 | 36.00 |
| Excitatory paired density, thousands/mm² | 24 h | 607.22 | 608.34 |
| CR3 knockout inhibitory paired density, thousands/mm² | 24 h | 60.45 | 59.90 |

[OBSERVED NEURON/PRECLINICAL] In the same paper's mouse coculture, inhibiting neurons reduced the median microglial synaptophysin volume from 68.47% to 32.45% of the pre-inhibition mean at 24 hours. The mean moved from 100% to 120.69% with a maximum of 2,610% (94 and 96 cells across five experiments, Figure S9f). In Figure S10c, after local optogenetic caspase activation, the median recorded time to phagocytosis was **46.5 minutes with added C1qA versus 93 minutes without** (six and 13 events respectively, four experiments). The workbook contains event times only, all status codes one.

[INFERRED BOUND] The reported direction for reduced activity therefore depends on the summary statistic. The latency comparison describes only observed events in a forced injury assay. It does not estimate the fraction of all stimulated synapses removed. The six-hour measurements also cannot order C1q, C3 and uptake within that window.

[OBSERVED NEURON/PRECLINICAL] **Complement amount can miss activity.** [Zhou et al., 2023, Figures 1–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC10467038/) observed C1q binding to neuronal pentraxins. Nptx2-deficient mice showed unchanged C1q concentration but greater cleaved C4b. Six days after local C1q blockade, synaptic uptake was lower and paired excitatory density higher than in the opposite control hemisphere.

[INFERRED BOUND] A flat C1q concentration is therefore a weak exclusion test. Measuring activation fragments and both components of YWHAG:NPTX2 would help distinguish changes in complement activation from changes in protein abundance. An association with this ratio does not establish a causal human NPTX2 effect.

## Rechecking the sources

[OBSERVED HUMAN TISSUE] [pruning.csv](data/pruning.csv) preserves the human tissue transcription with donor counts where specified. The label distinguishes it from the experimental rows.

[OBSERVED NEURON/PRECLINICAL] [audit_pruning.py](audit_pruning.py) checks both source archive digests, selects untreated pairs, keeps raw and final-control-normalized values, and checks panel and sample counts in the source workbook. [uptake.csv](data/uptake.csv) has 100 summaries of both cell types and [complement.csv](data/complement.csv) has 26 summaries, including SDs and medians. These source checks are independent of model fitting.

Run `python3 -B audit_pruning.py` from this folder to compare the saved tables with the two public archives in memory. Add `--write` to rebuild those tables or `--archives DIRECTORY` to read local copies named `tz.zip` and `casp.zip`.
