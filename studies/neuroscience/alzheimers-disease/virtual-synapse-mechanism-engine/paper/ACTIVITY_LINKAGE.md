# Can late activity be linked to the same spine?

[Main paper](MANUSCRIPT.md) · [Lipid study](PUBLIC_HOLDOUT.md) · [Source and matching code](../src/public_activity.py) · [Counts and certificates](../results/public_activity.json) · [Independent audit](../audit/activity.py)

**Tier 2 conclusion.** Some recorded event rates are close to baseline again after a large early change. The public tables leave uncertainty about the identity of the corresponding spine. Even perfect matching would establish only a similarity of event frequencies. The measured PSVue brightness changes come from different slices.

![Activity linkage, chance matches and conditional bounds](../figures/Fig11_activity.svg)

## What was measured?

**Tier 1 · Published measurements.** [Gobbo and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/) followed calcium activity and structural persistence in mouse organotypic hippocampal slices exposed to human brain homogenate. See the [data archive](https://datashare.ed.ac.uk/items/639c6d2f-fc9b-4b8a-9398-37c1b753433c) and [data dictionary](https://datashare.ed.ac.uk/server/api/core/bitstreams/44ae89f4-6e3c-47a4-b6e5-902fa9709b35/content). Recordings were made at baseline, 2 h and 24 h in the subset described in supplementary figure S7. The authors report selecting synapses visible at baseline and the last session and excluding recordings with image drift. An event count depends on input activity, cellular responsiveness, calcium handling and detection.

**Tier 2 · All calculations below.** We compared the deposited tables as distributed. We did not re-register raw images. Every input has a fixed `SHA-256` digest in the [source manifest](../results/public_activity.json). The optional `./run.sh public` command retrieves them into memory. The offline checks use the aggregate data and interval certificates. We call the experimental conditions **Aβ+** and **depleted**. Both contain human brain material. The depleted preparation is a biological comparison with its own structural turnover.

## A reproducible linkage problem

We indexed the two early activity formats by animal, slice and region of interest. For the late tables we also checked the combined slice–region identifier. Each wide file had one row per key. Within each experiment the long and wide rates agreed across 3,026 early and 2,025 late-format readings. Counts from the early spine-level table reproduced all 86 grouped survival counts in `Fig4Data_Survival_probability_sex.csv` after excluding 138 records with incomplete proximity or structural status.

| Matching check | Aβ+ | Depleted | Both |
|---|---:|---:|---:|
| Early activity records | 806 | 707 | 1,513 |
| Supplementary late rows | 349 | 326 | 675 |
| Same animal, slice and region label | 341 | 326 | 667 |
| No corresponding early key | 8 | 0 | 8 |
| Labeled as having survived | 242 | 277 | 519 |
| Labeled as lost | 99 | 44 | 143 |
| No survival label | 0 | 5 | 5 |
| Different date fields among shared keys | 6 | 71 | 77 |
| Survived and dates agree | 236 | 216 | 452 |

Compare `Fig3Data_GCFD_del_Hz_Hz_sex.csv` with `FigS7Data_Activity_Change_24h.csv`. On shared keys the maximum absolute difference in either early event rate was 0 Hz. Treatment, sex and proximity agreed. The survival field and date fields raise a different problem. Dates may describe different sessions. They overlap the survival categories in the table. The precise linking convention or reason for each discrepancy cannot be reconstructed from the CSVs. This is a warning against treating a joined row as verified identity. It makes no claim about the cause of the discrepancies or the correctness of any individual image.

Across 5 Aβ+ slice identifiers, there were 19 more late readings in total than listed survivors in those slices. Identity uncertainty can therefore affect even labels that appear to agree. We use “strict” only for the rule requiring survival and agreement of all checked fields. In a more conservative sensitivity check, discard every slice with any unmatched, discrepant or unresolved late row. That leaves 2 Aβ+ slices with only 3 eligible records and 0 near-baseline readings.

## How many frequencies return?

For baseline $b>0$, early rate $a$ and late rate $c$, the exploratory departure criterion is $a\ge 2b$ or $a\le b/2$. Our primary rate-agreement band is $|c-b|\le 0.20b$. Relative bands omit zero baselines. We allow 1e-08 Hz for file rounding. These are descriptive cutoffs. The early change can reflect measurement noise. A nearer late value is especially vulnerable to regression to the mean after selection by an extreme initial change.

| Aβ+ selection | Large early change | Later rate closer | Within ±20% | Mice with a near match |
|---|---:|---:|---:|---:|
| All late rows as distributed | 63 | 36 | 9 | 7 |
| Retained label without checking date | 45 | 25 | 7 | 5 |
| Strict | 43 | 24 | 6 | 5 |
| Strict, early rise | 31 | 13 | 4 | 3 |
| Strict, early fall | 12 | 11 | 2 | 2 |

Among the strict Aβ+ records with a large change, 1 were within ±5%, 2 within ±10%, 8 within ±25% and 16 within ±50%. An absolute tolerance of one event per minute gave 4 matches. In the strict depleted group 5 of 29 fell within the primary band.

As a repeatability check, 14 of 116 Aβ+ records with a second baseline recording and a positive first rate already met our doubling or halving rule **between baseline repeats**. Only 61 were within the primary band of their first rate. Repeat availability varies by slice. This is a warning about variability, without assuming these records estimate the error in the follow-up subset.

## Can unrelated late readings look this similar?

Condition on the strict records, their early data and the multiset of late frequencies within each slice. Keep the early labels fixed and enumerate every permutation of the late labels, counting repeated values as separate readings. For each of the $m$ eligible rows, mark each of the $n$ later slots that falls inside its band. Let $r_j$ be the number of placements of $j$ marked pairs using distinct rows and slots. A subset recurrence over columns computes these integers. The number of permutations with exactly $i$ hits is

$$
N_i=\sum_{j=i}^{m}(-1)^{j-i}{j\choose i}r_j(n-j)!.
$$

Each marked placement fixes its $j$ specified matches. The alternating sum removes permutations with more than $i$ hits. We convolve the slice counts, cancelling common integer factors. We test the recurrence against direct enumeration on small examples.

The mean under this shuffle was 4.76 matches and the proportion with at least the observed 6 was **32.31%**. Retaining astrocyte proximity in the shuffle gave 35.55%. The corresponding slice-only fraction in the depleted arm was 76.85%. This is a label-coincidence calculation. A formal test of biological recovery would require justified exchangeability and an observation model. The same slice, imaging session, animal and local network can affect many rows.

## What follows if individual labels cannot be trusted?

There were 143 Aβ+ early departures. Of those, 54 were listed as lost and 89 as retained. Consider the number of those **listed survivors** whose late frequency would satisfy the primary band. The following are sharp extrema conditional on different recording assumptions. They are counts with a fixed denominator. None is a confidence interval.

| Assumptions about pairing | Minimum | Maximum |
|---|---:|---:|
| Trust the strict labels. All other outcomes free. | 6 | 52 |
| Maximal pairing inside each animal and slice | 0 | 71 |
| Maximal pairing inside each animal, slice and proximity class | 0 | 74 |
| No usable follow-up information | none | 89 |

**Strict labels.** Fill the 46 missing readings first with values outside and then with values inside the band. With strict identity assumed, the implied bounds are 6.7% to 58.4%.

**Unknown labels.** Within each block, let $n$ denote the listed survivors, $m$ the late readings, $K=\min(n,m)$ and $E$ the number of eligible survivors. Pair exactly $K$ distinct row–reading pairs. Extra readings remain unused. Missing survivor outcomes are unrestricted. Let $H$ contain edges from eligible rows to readings inside their band and $B$ edges from eligible rows to readings outside their band. If $\nu$ denotes maximum matching cardinality on a bipartite graph, the bounds are

$$
K-\nu(H^c)\ \le\ \text{hits}\ \le\ E-K+\nu(B^c).
$$

Any matching in the complement extends to $K$ pairs in the full rectangle. A maximal count of non-hits therefore leaves exactly the stated minimum. Avoiding bad assignments instead and making every missing eligible outcome favorable gives the upper limit. Summing over blocks preserves attainability because blocks share no rows or readings. The maximum using only assigned successful readings in the slice-only analysis is 38. The larger upper limit includes missing outcomes. Restricting pairing by proximity can widen the interval because the number of assignments drops from 330 to 318. This changes which missing outcomes are free.

We solved the original problem by linear assignment. The independent graph audit recomputes all 132 saved primary-band blocks across both arms and both directions, including their union. It uses only interval ranks and block sizes. The slice-only lower limit stays at zero even with the widest tested band.

## A separate test of the astrocyte hypothesis

The original investigators also studied glutamate transporter blockade. We used `Fig7Data_Survival_TBOA.csv` for structural counts and compared it with `Fig6Data_Activity_Change_EAAT12.csv`. The latter had 2,958 rows, of which 2,940 had complete survival and proximity. The count summary contained 2,939 observations. In 1 of 119 strata, the observed counts differ. The discrepancy was among depleted, blocker-exposed, near records. The two Aβ+ summaries agree.

Calculate near minus far survival probability within each slice containing both groups. Average within mouse and condition, then average the mice equally. This keeps slices with many spines from dominating the estimate. There were 59 usable slices among 60. Units below are percentage points.

| Condition | No blocker | Mice | With blocker | Mice | Within-mouse change | Paired mice |
|---|---:|---:|---:|---:|---:|---:|
| Aβ+ | +21.38 | 13 | -2.08 | 15 | -24.54 | 3 |
| Depleted | -0.60 | 9 | +0.84 | 7 | -9.71 | 4 |

All 3 paired Aβ+ mouse differences were negative. The paired group is small. This is a reanalysis of an effect the authors already studied. Proximity is an optical classification, the treatment contrasts include different slices and the blockade is not specific to one modeled transporter. These observations motivate the direction of the glial comparison. They cannot provide an uptake coefficient, identify a molecular pathway or resolve the conflicting calcium labels.

## What would resolve the ambiguity?

An image-registered map of region identities and loss decisions could clarify the late activity comparison. Even a perfect map would leave **0 shared mouse–slice identifiers** between the lipid records and the activity experiments checked here. To demonstrate recovery of a previously marked contact, a record would also have to link its marker history to the same presynaptic partner, a standardized evoked response and its own earlier baseline. See the [limits on the identifiable count](MANUSCRIPT.md#an-early-warning-is-compatible-with-later-structural-retention).

