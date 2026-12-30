# Layers 1–2 • Tau structure and local phosphatidylserine exposure

**[INFERRED PHYSICAL BOUND] Takeaway — The extra tau segment changes charge but does not confer universal protection. Human neuron experiments point to a local calcium channel and ANO3 as a possible way to expose phosphatidylserine (PS). The link from amyloid and 1N4R to that pair remains untested.**

| Question | Decision | Measurement that would change it |
|---|---|---|
| [INFERRED PHYSICAL BOUND] Does exon 3 remove a Fyn binding site? | No. Both tau forms contain the resolved peptide. | Intact isoform affinities and synaptic residence times can test indirect effects. |
| [INFERRED PHYSICAL BOUND] Is 2N4R always less harmful? | No. Fly protein amounts differ, and a mouse spine assay reverses the order. | Matched expression and pretreatment activity with identical endpoints. |
| [INFERRED PHYSICAL BOUND] Is ANO6 the obligatory switch? | The strongest synapse-specific evidence here favors ANO3. | A joint amyloid × ANO3 test with ANO6, XKR8 and activity controls. |
| [INFERRED PHYSICAL BOUND] Does a tagged spine recover? | The equations allow recovery, persistence or later appearance. | Follow the same spine through local calcium, PS, an evoked response and eventual fate. |

## What changes physically?

[OBSERVED BIOCHEMISTRY/STRUCTURE] Public UniProt sequences for [0N4R](https://rest.uniprot.org/uniprotkb/P10636-6.fasta), [1N4R](https://rest.uniprot.org/uniprotkb/P10636-7.fasta) and [2N4R](https://rest.uniprot.org/uniprotkb/P10636-8.fasta) contain 383, 412 and 441 residues. [Frozen sequences](data/tau.csv) use the human reference. Residues 45–73 in tau441 are exon 2 and 74–102 are exon 3. Removing the latter gives an exact 1N4R match. Tyr18 and Tyr29 are upstream of both inserts.

[INFERRED PHYSICAL BOUND] Side-chain charges at pH 7.4 are approximately −7.00 e for exon 2 and −3.96 e for exon 3. Projection segments through aligned position 150 are −8.89, −15.89 and −19.85 e for 0N, 1N and 2N. Charge per residue changes little between 1N and 2N. The [calculation](results/charges.csv) assumes free side-chain pKa values, excludes termini and modifications, and includes [11-residue windows](results/charge_windows.csv) to show local variation.

[IN-SILICO SIMULATION] In a planar potential of −25 mV at 0.15 M salt, placing the entire exon 3 charge 1 nm away costs 1.04 kBT and gives a relative Boltzmann weight of 0.355. At 4 nm the weight is 0.978. Reversing the potential reverses the preference. The [screened field](results/membrane.csv) uses λ = 0.304/√I nm and energy qφ exp(−d/λ)/26.72 with φ in mV. Equal distance for all charges is a stress test. It excludes folding, other partners, solvent structure and ion-specific effects.

[IN-SILICO SIMULATION] A separate [ideal-chain calculation](results/ideal_chain.csv) uses contour length 0.38 nm per residue, Kuhn lengths 0.7–2.0 nm and an isotropic Gaussian displacement with coordinate variance equal to contour length × Kuhn length / 3. With a 1.2 nm Kuhn length, the probability of Tyr29 being within 2 nm of Pro216 falls from 1.72% to 1.35% when exon 3 is included. This is a geometric proxy. It measures neither kinase access nor steric occlusion. [Tau–tubulin measurements](https://pubmed.ncbi.nlm.nih.gov/27911791/) support context-dependent conformations.

[OBSERVED BIOCHEMISTRY/STRUCTURE] [8KDX](https://www.rcsb.org/structure/8KDX) and [9GHK](https://www.rcsb.org/structure/9GHK) are Fyn SH3 structures with tau peptides. [NMR and calorimetry](https://pmc.ncbi.nlm.nih.gov/articles/PMC12232886/) identify multiple contact regions. Tau151–372 has apparent dissociation constants of 2.5 ± 1.1 and 37.6 ± 22.7 µM. Tau151–243 gives 11.0 ± 2.5 µM. Neither construct includes exon 3.

[INFERRED PHYSICAL BOUND] Both crystal coordinate sets place tau residues 214–220 within 4 Å of Fyn in at least one chain. All three isoforms retain that segment. [Distances](results/structure.csv) use heavy atoms with blank or A alternate locations, tau chain B in 8KDX and Q in 9GHK with residue offset 210. Both Fyn chains in 9GHK are reported, without assuming both contacts are physiological. [Binding scenarios](results/binding.csv) evaluate free ligand/(Kd + free ligand) separately for each apparent site. The hypothetical isoform Kd multipliers cannot be read from these fragments.

[OBSERVED BIOCHEMISTRY/STRUCTURE] [Fyn phosphorylates Tyr18](https://pubmed.ncbi.nlm.nih.gov/14999081/), [TYK2 can modify Tyr29](https://pubmed.ncbi.nlm.nih.gov/39528671/), and [Ser214 phosphorylation can alter SH3 binding](https://pubmed.ncbi.nlm.nih.gov/38218365/). [Annexin A2/A6 binding](https://pubmed.ncbi.nlm.nih.gov/29636414/) involves the shared extreme N terminus. [Mouse work](https://pubmed.ncbi.nlm.nih.gov/20655099/) implicates tau-dependent Fyn targeting and the NMDA receptor–PSD-95 complex. These experiments do not establish an isoform-specific acute phosphorylation ratio.

## Stress tests across species

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Buchholz et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) measured **fewer spontaneously calcium-active neurons** after exposure for 1N4R (63.71% to 49.56%) and a small rise for 2N4R (55.98% to 59.30%). The measurements followed an hour of exposure and staining. No calibrated one-hour spine calcium surge appears in that comparison.

[INFERRED PHYSICAL BOUND] The 17.47-point contrast in losses has an approximate 95% Welch interval of 3.70–31.24 under independent arms and caption n = 4. At equal baseline under a flat exposed response the contrast is 9.74 (−1.90 to 21.37). [Slope checks](results/culture_welch.csv) use exposed difference plus slope times control difference. Five visible 2N4R controls conflict with the caption count. The [symbol bootstrap](results/human_baseline.csv) uses 20,000 draws within groups, repeating all five omissions without pairing unrelated cultures. Input [bars](data/cultures.csv), [symbols](data/symbols.csv), [affinities](data/affinity.csv), [alleles](data/alleles.csv) and [risk](data/risk.csv) preserve measurements from the earlier exon3_shield extraction with updated labels.

[IN-SILICO SIMULATION] The inverse axonal enrichment ratio 3.30247/5.25323 = 0.629 is a hypothetical multiplier. Applying it to local tau, kinase efficiency, or downstream coupling gives [identical PS peaks](results/molecular_twins.csv) of 0.394 when calcium scales with their product. Inert and reverse effects are included. Spine tau plus phosphorylation per tau and a downstream response would separate these alternatives.

[OBSERVED MOUSE/FLY EXPERIMENT] [Vourkou et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9655709/) [supplement Tables S1–S3](https://pmc-oa-opendata.s3.amazonaws.com/PMC9655709.1/ijms-23-12985-s001.zip) provide [six fly isoform summaries](data/fly.csv). Three-pairing learning scores for 1N4R and 2N4R were 37.582 vs 48.241 (reported p = 0.0043). Six-pairing scores were 35.622 vs 41.500 (p = 0.0978). Both groups had impaired protein synthesis-dependent memory versus their respective driver controls. The 2N4R protein signal was only 0.5375 vs 1.2739 for 1N4R (p = 0.0024). This was a tau expression paradigm without the human acute amyloid challenge.

[IN-SILICO SIMULATION] Scaling each driver-minus-expressing performance difference by protein abundance raised to an unknown power reverses the three-pairing order at exponent 0.615 and the six-pairing order at 0.194. This [sensitivity analysis](results/fly_abundance_stress.csv) shows confounding, without assuming that dividing by abundance is correct. Unscaled intervals are normal approximations from group SEMs, canceling the common learning control and retaining separate memory controls. [All six comparisons](results/cross_species.csv).

[OBSERVED MOUSE/FLY EXPERIMENT] [PAR-1 studies](https://pubmed.ncbi.nlm.nih.gov/15006350/) implicate Ser262 and Ser356 in fly toxicity. [Ser262 substitutions](https://pubmed.ncbi.nlm.nih.gov/33192295/) affect learning, and [blocking these sites can also change abundance](https://pubmed.ncbi.nlm.nih.gov/27520376/). [Adult mouse tau](https://pubmed.ncbi.nlm.nih.gov/24386422/) predominantly comprises three 4R forms. [Humanized MAPT](https://pubmed.ncbi.nlm.nih.gov/31273083/) facilitates propagation of human tau pathology. Crucially, a [preliminary mouse knockout add-back](https://pmc.ncbi.nlm.nih.gov/articles/PMC10960270/) reported roughly 50% spine loss only with **2N4R** at three hours.

[INFERRED PHYSICAL BOUND] I found no verified direct fly Tyr18/Tyr29 rescue comparing both focal forms under matched exposure. The mouse result challenges universal 2N protection. Different species, times, abundances and readouts prevent a pooled effect.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Caffrey et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC2801070/) reported H2/H1 ratios for 2N of 1.96 and 1.99 in frontal cortex and globus pallidus from 14 heterozygotes. Corresponding 1N ratios were 1.03 and 1.17.

[INFERRED PHYSICAL BOUND] The [2N-to-1N ratio of enrichments](results/haplotypes.csv) is 1.90 and 1.70. Log delta-method intervals vary assumed correlation from −0.8 to 0.8. [H2 association estimates](https://pmc.ncbi.nlm.nih.gov/articles/PMC5546535/) differ sharply by disease (AD OR 0.94, PSP 0.20, CBD 0.30). Haplotype associations cannot isolate exon 3 or tell whether 1N4R disappeared.

## A stronger candidate for the local PS switch

[OBSERVED HUMAN SINGLE-CELL/TISSUE] A [2026 Shroff et al. preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/) reports that reducing ANO3 (TMEM16C) decreased synaptic PS exposure by about half in neuron–astrocyte cultures. Reducing ANO6 (TMEM16F) did not. Increasing ITPR1 activity raised synaptic PS in an ANO3-dependent, caspase-independent manner. A separate 72-hour amyloid arm roughly doubled synaptic PS. The paper does not establish that the amyloid effect requires ANO3.

[INFERRED PHYSICAL BOUND] New analysis of [source workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC13344984.1/media-1.xlsx) Table 13 averages fields within each well, then weights wells equally. The fitted Annexin co-clustering fraction was 30.67% for ANO3–ITPR1 clusters and 17.86% for solitary tagged ANO3. All nine fields favored the cluster, with only **three wells** (two-sided sign p = 0.25). Three entries for one well have filenames beginning with NoANX. The label alone cannot settle the staining conditions. Excluding that well gives 37.94% versus 21.27% across the remaining two wells in the [label check](results/annexin_label_check.csv). The reverse target orientation reuses the images. Mouse FLAG rows have one ID, with missing system labels in seven rows inferred from tag and paired images. [Annexin analysis](results/annexin_clusters.csv) · [Table 12 pre/post localization](results/localization.csv).

[INFERRED PHYSICAL BOUND] Table 9 showed synaptosome-to-body guide enrichment above one for Ano3 in 6/6 mice (median 1.118×, two-sided sign p = 0.031, BH q = 0.25 for eight tests) versus Ano6 in 3/6 (0.994×). The Ano3 median excluding unusually high mouse 43 was 1.116×. These [guide ratios](results/screen_comparison.csv) are indirect synapse abundance proxies. Table 8 used different pooled guide statistics. Zeros in its q column reproduce the source spreadsheet’s numerical resolution.

[IN-SILICO SIMULATION] Three approximate means (control 1, ANO3 reduction 0.5, amyloid 2) permit 0.5–1.5 in the missing joint arm when the ANO3-mediated share of the amyloid increment varies from all to none. [Interaction models](results/unmeasured_interaction.csv). Local endoplasmic reticulum calcium release could therefore coexist with fewer spontaneously active cells. Whether 1N4R recruits this pathway remains open.

## Turning a pulse into a PS exposure window

[OBSERVED BIOCHEMISTRY/STRUCTURE] [Measured anchors](data/kinetics.csv) come from different systems. [Murine TMEM16F proteoliposomes](https://pmc.ncbi.nlm.nih.gov/articles/PMC6414204/) show lipid scrambling EC50 1.1 µM, Hill slope 1. A separate [ANO6 experiment](https://pmc.ncbi.nlm.nih.gov/articles/PMC4477620/) reported a typical current onset around 8 minutes and an Annexin logistic rise timescale of 2.24 minutes at high calcium. The logistic slope and current onset cannot be substituted directly for a spine scrambling rate.

[OBSERVED BIOCHEMISTRY/STRUCTURE] [W3 cell experiments](https://pmc.ncbi.nlm.nih.gov/articles/PMC9597894/) found approximately 4 minutes for half the population to recover after calcium washout and 15 minutes without ATP11A/C. A separate series gave 22 minutes for that double deletion, 33 with additional ATP8A1 loss and 52 with additional ATP11B loss. ATP8A1 participates in slower trafficking. Very slow quadruple-deletion recovery coincided with cell division. [Retinal ATP8A2](https://pmc.ncbi.nlm.nih.gov/articles/PMC2781682/) has an ATPase Km near 704 µM. [ATP8A2 differs from ATP11A/C](https://pubmed.ncbi.nlm.nih.gov/26567335/) in calcium and caspase sensitivity.

[OBSERVED MOUSE/FLY EXPERIMENT] [Dendritic mitochondria](https://pubmed.ncbi.nlm.nih.gov/15607982/) support synapses. [Localized mitochondrial stress and limited caspase activity](https://pmc.ncbi.nlm.nih.gov/articles/PMC6827581/) can prune dendrites without immediate whole-cell death. [Xkr8 loss in mice](https://pubmed.ncbi.nlm.nih.gov/37211968/) disrupts developmental pruning and produces hyperconnectivity. [Fly Subdued](https://www.nature.com/articles/s41598-025-11528-3) promotes activity-dependent pruning. Developmental outcomes do not establish adult amyloid kinetics.

[OBSERVED BIOCHEMISTRY/STRUCTURE] [XKR8](https://pubmed.ncbi.nlm.nih.gov/23845944/) can be activated by caspase cleavage. [INFERRED PHYSICAL BOUND] It is modeled as a separate residual route. Calcium sensing is assigned to an anoctamin-like flux. The measured ANO6 curve serves as a transferable scenario only. No human ANO3 rate is inferred.

[INFERRED PHYSICAL BOUND] Let x be the fraction of a conserved local PS pool on the outer leaflet, initially zero. With equal effective leaflet capacities, bidirectional scrambling k and inward rate f give dx/dt = k(1−2x) − fx. For constant rates λ = 2k + f and x∞ = k/λ. The solution x(t) = x∞ + (x₀ − x∞) exp(−λt) preserves both leaflets. If λ = 0, x is constant. Starting from zero, the minimum duration to reach a chosen threshold θ is −log(1−θ/x∞)/λ when x∞ > θ, otherwise infinite. With zero residual scrambling the recovery time above θ after washout is max(0, log(xpeak/θ)/f) for positive peak and f. Sustained residual scrambling above fθ/(1−2θ) can maintain the flag. This is biochemical persistence only.

[IN-SILICO SIMULATION] During a square pulse k = kmax Cⁿ/(Kⁿ + Cⁿ) with effective excess calcium C in µM, n = 1, K = 1.1, assumed kmax = 1/min, f = ln(2)/4 per minute and assumed θ = 0.1. At 2 µM the [threshold](results/thresholds.csv) is 10.55 seconds with instant activation or 8.18 minutes with an illustrative 8-minute delay. A 2-minute pulse yields peak 0.417 and 10.07 minutes tagged in the fast case. The [same calcium integral](results/pulse_trains.csv) split into 120 one-second events one minute apart peaks at 0.060 with 4-minute recovery and 0.162 with 15-minute recovery. **There is no single calcium × duration cutoff.**

[IN-SILICO SIMULATION] The [stress branch](results/persistence.csv) scales f by ATP/(ATP + 704 µM) relative to 3,000 µM ATP. ATP and caspase-like residual rates are imposed alternatives, including no calcium. This omits diffusion through the spine neck, dynamic mitochondrial transport, apoptosis and repair. At full modeled ATP, 0.0217/min is the critical residual rate for θ = 0.1. [Pulse comparisons](results/pulses.csv) transfer population half-times to hypothetical within-spine kinetics solely for sensitivity analysis.

[INFERRED PHYSICAL BOUND] If only fraction a of stalls enter a tag window of length d, and removal has constant hazard h while tagged, q = a[1−exp(−hd)]. The prior 1/3,020 loss per stall was conditional on 1% stalled occupancy, one-hour recovery half-time, 65% of log decline assigned to stalls and a tracer-to-contact assumption. It gives **no measured PS threshold**. The [inverse clock](results/loss_clock.csv) varies eligibility and dwell independently.

[IN-SILICO SIMULATION] [Paired uncertainty sweep](results/ps_uncertainty.csv) uses seed 18030 and 32,768 independent draws reused across strategies. Log-uniform ranges are C 0.05–20 µM, duration 0.02–60 minutes, kmax 0.05–2/min, K 0.55–5.5 µM, recovery half-time 2–60 minutes, ATP 50–3,000 µM and optional persistent scrambling 0.0001–0.05/min. Uniform ranges are Hill slope 1–2.5 and θ 0.05–0.20. [Spearman sensitivities](results/ps_sensitivity.csv) use the signed margin x−θ. Fractions describe the sampled assumptions.

[IN-SILICO SIMULATION] With no latency or residual, 36.9% of scenarios ended tagged. Halving scrambling reduced this to 29.5%. Doubling inward transport lowered tagging at 60 minutes from 14.5% to 8.0%. Blocking recognition hid every flag while leaving the underlying PS unchanged. With residual activity, even completely disabling the calcium branch left 42.0% tagged by 24 hours. Selectively preserving a viable contact requires distinguishing it from one still driving pathological firing. These results cannot establish intervention safety.

## Reproduction

[INFERRED PHYSICAL BOUND] Run `python molecular/run.py` from the lab root and `python -m pytest -q -p no:cacheprovider molecular`. The two optional refresh scripts fetch structural records and the Shroff workbook, respectively, using curl and openpyxl for the latter. The offline calculation uses the included extracts. Fly SEMs and means were transcribed from the published supplement. Table 3A uses separate driver controls. No unreported individual fly data were generated.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
