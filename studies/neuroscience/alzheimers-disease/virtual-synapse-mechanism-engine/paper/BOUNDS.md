# How the search domain was chosen

**Tier 1** below describes a published measurement or a physical constraint. **Tier 2** describes the simulation, including every search interval. These are exploratory domains. None is a human reference interval or an estimate of disease prevalence. The literature fixes units, orders of magnitude and directions much better than it fixes the rates of this particular coupled system.

The [physical ledger](PHYSICAL_SOURCES.md) gives preparation, units and sources for P identifiers. The [biology ledger](BIOLOGICAL_SOURCES.md) does the same for B identifiers. Each parameter was held fixed across experiments for a given vector. The [search code](../src/neptune_discovery.py) maps a unit hypercube to the following domain.

| Variable | Domain | Coordinate | Constraint and remaining uncertainty |
|---|---:|---|---|
| ATP diffusivity | 52–220 µm²/s | Log | P54–55 span free solution and a labeled intracellular analog. The head-specific value is unknown. A passive effective mobility cannot exceed the free value in this interpretation. |
| Effective half-response concentration | 8–42 nM | Log | B48 gives low to tens of nM values for distinct preparations. The chosen upper part keeps a nominal monomer-equivalent scale. A single receptor binding constant is unidentified. |
| Excess leak density | 0.00020–0.0025 nS/µm² | Log | [Single-pore measurements](https://pmc.ncbi.nlm.nih.gov/articles/PMC5270483/) are orders of magnitude larger than this *mean* leak. The search imposes low effective occupancy. The occupancy is unmeasured. The discrete-pore check quantifies the problem. |
| Symmetric lipid exchange factor | 0.55–1.8 | Log | B24–28 and P64–66 motivate rapid scrambling and separate recovery. The multiplier is a stress range around an hours-scale coarse process. |
| Inward transport factor | 0.55–1.8 | Log | B27–30, B45 and P60–63 motivate recovery and alternative flippases. A purified ATP dependence gives no unique cellular maximum velocity. |
| CD47/complement inhibitor weighting | 0.16–0.42 | Linear | B31–35 establish opposing recognition signals. The dimensionless strength explores partial opposition on the same scale as the modeled drive. |
| Tau–Fyn gain | 0.8–3.8 | Log | B14–21 motivate coupling to NMDAR signaling. This is a relative gain of order unity. The intervention direction has stronger support than the gain. |
| PV vulnerability factor | 0.65–1.25 | Linear | B11–13 include different directions by model and stage. This interval explores the disinhibition branch. It excludes a separate compensatory increase and cannot adjudicate all disease stages. |
| Combined stress gain | 0.72–1.28 | Linear | A sensitivity factor around a normalized response. It has no molecule-specific empirical calibration. B09–10 and B16 motivate the response directions only. |
| Effective tau redistribution scale | 6–120 h | Log | [Dendritic mislocalization within hours](https://pmc.ncbi.nlm.nih.gov/articles/PMC6633549/) and [structural changes over days](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/) motivate an exploratory span. This two-transfer model does not estimate a single-protein half-life. |
| Complement accumulation scale | 2–40 h | Log | The [early lipid and subsequent fate observations](https://doi.org/10.7488/ds/8077) bracket an informative observation period. PtdSer timing does not measure complement kinetics. |
| Full-drive removal time | 6–96 h | Log | [Spine disappearance by the next day](https://doi.org/10.7488/ds/8077) and B06–08 motivate hours to days. A separate challenge tests shorter durations. This variable controls progression after recognition. |
| Fast ATP11A-like weight | 0–1 | Linear | Convex mixture of the ATP half-activation values in [a purified-enzyme study](https://doi.org/10.1038/s41598-018-29108-z). There is no inferred synaptic isoform proportion. |

## Fixed hypotheses and physical limits

**Tier 2.** The 0.1 µm³ reference head uses a 0.5 µm cylindrical neck of 0.05 µm radius. P01–03 describe the observed geometric span. The test ensemble varies geometry, energetic capacity, defense and crowding. A real synapse has correlations among these quantities. Here the latent draws are independent. The population has no demographic interpretation.

**Tier 2.** The extracellular pulse model uses a 2 h clearance half-time, within a [mouse interstitial-fluid measurement](https://pubmed.ncbi.nlm.nih.gov/14523085/), and an illustrative 7 d controller half-time, near the upper end of a [reported antibody terminal range](https://www.accessdata.fda.gov/drugsatfda_docs/label/2025/761269s005lbl.pdf). Transferring these time scales across preparations and assuming a twentyfold total elimination rate during active control are modeling choices. The changing input is dimensionless. No clinical schedule, brain concentration or exposure target is inferred.

**Tier 2.** Finite-molecule fluctuations matter. At 70 nM in 0.1 µm³ the expected free calcium count is about 4.2. The nanodomain can have a sub-unit expectation at rest. The continuous concentrations describe conditional averages across events. The [pore comparison](../results/obstructions.json) illustrates another limit. Combining a rare, high-conductance event with a steady metabolic closure can predict more instantaneous sodium-pump work than diffusion can fund. Brief ionic storage, escape through the neck, changes in driving force, different permeabilities and fuel buffers all compete with a missing transporter explanation.

**Tier 2.** The six optional terms are dimensionless tests between zero and one. Their [functional specifications](../results/theoretical_atlas.json) describe hypothetical perturbations of existing equations. Changing a conductance or a curvature gain cannot identify its molecular implementation. The search does not exhaust known pathways, time-varying input histories or observation errors.
