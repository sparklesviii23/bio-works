# Reversibility, removal and the limits of mechanistic inference at an amyloid-exposed synapse

*A conservation-constrained virtual slice, a public-data reanalysis and a formal study of state-dependent rescue*

[Interactive slice](../interactive/virtual_brain_slice.html) · [Plain-English guide](PLAIN_ENGLISH_GUIDE.md) · [Equation supplement](MODEL_EQUATIONS.md) · [Public holdout analysis](PUBLIC_HOLDOUT.md) · [Reproduction](../README.md)

[Activity linkage](ACTIVITY_LINKAGE.md) · [Return tests](RETURN_TESTS.md) · [Exposure timing and optics](PULSE_ORDER.md) · [Energy and removal](ENERGY_AUDIT.md)

## Abstract

**Question.** Can a biophysical model reproduce delayed synaptic dysfunction, elevated excitatory activity and loss of selected contacts together? If it can, which conclusions survive an adversarial reanalysis?

**Methods.** We linked a compartmental electrical and chemical event solver to a slower circuit and remodeling model. A single parameter vector was required across twelve prespecified-in-code challenges. We compared conditional threshold predictions with direct simulation, examined every ordered schedule of up to three actions with replacement, and reanalyzed independent public slice measurements.

**Tier 2 findings.** After a short exposure, the same modeled contact went from 26.5% of baseline gain with elevated surface lipid and complement to a maximum deviation of 3.25% across six responses after two weeks. A model using no optional molecular operator passed 12 of twelve challenges. Only 26 of 512 simultaneous parameter perturbations retained all passes. At a late state, 168 of 584 schedules kept the contact alive and met a reduced gain and lipid criterion after two weeks. At that time 0 passed a stricter six-readout test. After four weeks 168 passed. We derive a conditional removal boundary for arbitrary signed inputs and an exact interval of starting damage for which the order of two actions changes the modeled outcome. Sampling at equal bound occupancy separates the direct and delayed contributions inside this model. Two mechanisms with identical tau kinetics match seven endpoint measurements to numerical precision and respond oppositely to selective state restoration. A different input exposes their scaffold divergence.

**Distinguishing an immediate effect.** We derive a test that can exclude a class of direct suppressive responses with arbitrary binding rates and irreversible loss. Compressing a spaced exposure into the same duration of uninterrupted contact with Aβ raised modeled transmission by 8.74 percentage points despite greater occupancy. Substituting the earlier receptor distribution abolished this gain. Independent optical summaries alone allow opposing predictions when very tight binding is admitted.

**External check.** Of 413 spines in amyloid-containing homogenate with at least doubled PSVue signal at two hours, 224 remained visible at 24 hours. Their later electrical responses are unobserved. The model's removal clock precludes all first-day loss from a healthy zero-progress start. The public data contain substantial first-day disappearance in both arms. Resolving spikes individually also overturns two of four energy checks at the original parameters. An exploratory second fit restores those threshold decisions but misses the two-week recovery criterion. The internal score is therefore insufficient for empirical validation.

**Conclusion.** The calculations establish possible behavior under declared constitutive assumptions. They separate membership in a survival basin from recovery of a previously measured response. They do not identify a unique cause of human Alzheimer’s disease, a patient-specific treatment window, or an unknown molecule.

## Scope of inference

- **Tier 1 · Established physics and known biology.** This includes charge conservation, stoichiometric accounting, reported proteins and findings in the specific preparations cited. See the [physical source ledger](PHYSICAL_SOURCES.md) and [biological source ledger](BIOLOGICAL_SOURCES.md). Findings from an animal or a purified pump retain that scope.
- **Tier 2 · Coupled model, mathematical consequences and empirical reanalysis.** All equations used to approximate unresolved rates, all simulated trajectories, numerical cutoffs, new summaries of public data, functional sketches and proof applications in this manuscript have this status unless explicitly marked Tier 1. This includes the proposed ANO3 coupling based on a [preprint](https://pubmed.ncbi.nlm.nih.gov/42427633/).
- **Tier 3 · Required new operator.** Admission would require a demonstrated obstruction in a specified admissible class, elimination of plausible known implementations and observation errors, and a necessary quantitative correction. The admitted set here is empty.

The virtual slice is an open, reduced model. It includes a parent dendrite, postsynaptic head, an inhibitory cell, a transmitter bath, glial variables and a small shared circuit. It does not resolve a full tissue volume, a patient, amyloid preparation chemistry, spatial electrodiffusion fields, protein folding or a microscopic phagocytic cup. Its use is to find counterexamples, derive conditional limits and design measurements.

## Principal results

### An early warning is compatible with later structural retention

**Tier 1 observations.** [Gobbo et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/) followed mouse organotypic hippocampal slices exposed to human brain homogenate. [The deposited tables](https://doi.org/10.7488/ds/8077) contain activity, PSVue and structural observations. For the initial structural analysis we verified the three table hashes, checked the relative-change calculation and reconciled group counts against the structural summary. The Aβ-immunodepleted condition is a comparison preparation with its own loss rate.

**Tier 2 analysis.** We examined 2,959 fluorescence records. Among 1,831 records in the amyloid-containing arm, 630 disappeared. Of those with a twofold or larger rise, 224 of 413 remained visible. A probe rise alone cannot establish the fraction of PS on the outer leaflet or a commitment to removal. A monotone rule of the form “disappears if measured relative change exceeds a cutoff” makes at least 624 errors, even choosing the best cutoff on the same records. Giving each slice its own cutoff leaves at least 505 errors. Sorting distinct values and scanning every possible cut proves these empirical minima for that rule class.

A penalized classifier using baseline log intensity, log change and pretreatment astrocyte proximity reached a mouse-averaged AUC of 0.651 and balanced accuracy of 58.6% on 12 held-out mice. The rise-plus-proximity model reached AUC 0.656. These are exploratory comparisons on the same study. [The holdout supplement](PUBLIC_HOLDOUT.md) reports paired comparisons, within-slice rankings, dependence, measurement limitations and deletion tests. The models predict disappearance. Electrical recovery was unmeasured.

The 1,513 activity records share 0 animal–slice pairs with the lipid table. Let $K$ denote the number of retained, doubled-signal spines that recovered a baseline response at 24 hours. If functional recovery requires continued structural visibility, then

$$
0\le K\le 224.
$$

For any integer in this interval, assign that many retained spines to recovery and the remainder to silent or altered function. The observed structural data are unchanged. This sharp bound concerns recorded visibility. Imaging error or transient loss of visibility would weaken the premise. Without same-spine follow-up there is no positive lower bound. Analogously, [paired recordings](https://pmc.ncbi.nlm.nih.gov/articles/PMC3759796/) and [population recovery after washout](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/) cannot supply the missing lipid and contact histories.

![Public slice reanalysis](../figures/Fig7_observations.svg)

*Figure 7. A fluorescence cutoff cannot determine individual fate. Structural retention only supplies an upper bound under the stated premise.*

### Can the extra calcium files close the gap?

A separate analysis of the [late activity tables](ACTIVITY_LINKAGE.md) found 675 rows carrying observations from baseline through the next day. Of 667 shared early and late keys, 143 point to early records labeled lost. Another ambiguity concerns dates, which differ on 77 keys and can overlap the first discrepancy. Matching by label alone is insufficient to certify identity.

In the Aβ-containing arm, among rows with matching dates, a retained label and at least a doubling or halving from positive baseline, 6 of 43 had late frequencies within ±20% of baseline. Permuting late frequencies within slice gave at least this many matches in 32.31% of assignments. Event frequency reflects both inputs and responsiveness. Neither a return in frequency nor a solution to the linkage problem would supply the missing functional measurements for the lipid-labeled spines.

![Return of recorded event frequency, linkage ambiguities and matching bounds](../figures/Fig11_activity.svg)

*Figure 11. The linkage rule matters. The permutation reference quantifies accidental near matches under an explicit exchangeability assumption.*

### One vector fits the internal objectives, with a large external miss

The reference vector passed 11 of twelve tests. Its failure was the restart signature. The selected vector changes only effective ATP mobility from 100 to 95 µm²/s and the tau transfer time from 26 to 76 h. It was chosen using these challenges, including the direction and order tests. Success on them is a calibration result. The public records were excluded from fitting. They motivated the question and were available during development, so this is not a prospectively blinded validation.

| Test | Question | Reference | Selected | Selected measurements in rule order |
| :--- | :--- | :---: | :---: | :--- |
| C1 | Acute synaptic impairment | Pass | Pass | 0.2384 · -0.05594 · 0 |
| C2 | Washout and loss | Pass | Pass | 0.5967 · 0.9878 · 1 |
| C3 | Weak synapse, active circuit | Pass | Pass | 0.1531 · 1.685 · 1 |
| C4 | Tau dependence | Pass | Pass | 0.7255 · 0.6535 · 1 |
| C5 | Neighbor divergence | Pass | Pass | 4 · 0.1667 · 0.1667 |
| C6 | Glutamate spillover | Pass | Pass | 1.656 · 2.619 |
| C7 | Energy dependence | Pass | Pass | 0.7381 · 0.6144 · 0.9646 · 6.929 |
| C8 | PS, complement and uptake | Pass | Pass | 0.2108 · 0.6016 · 0.03471 · 1 · 1 |
| C9 | Lipid environment | Pass | Pass | 175.9 |
| C10 | Pause and restart | **Miss** | Pass | 0 · 0.01343 · 0.005914 · 1 |
| C11 | Time scales | Pass | Pass | 4.775 · 0.25 · 5.875 · 5.875 · 177.9 · 177.9 |
| C12 | Order-sensitive intervention | Pass | Pass | 1 · 0 · 0 |

The measurements are in the order of the [decision rules](#benchmark-decision-rules). Each row is a separately specified input experiment using the same parameters. A negative induction fraction represents a sign change relative to control. For the structural part of the restart test, the selected criterion is differential persistence under a matched high exposure. It does not demand a flat pause trajectory.

**A quantitative incompatibility.** With normalized pro-removal activity at most one, a nonnegative brake and a removal time scale $T_z$, a healthy contact satisfies $z(t)\le z(0)+t/T_z$ before absorption. At 24 h, $T_z=48$ h permits an increase of at most 0.50. Loss from zero is impossible irrespective of calcium or lipid rate tuning at that fixed clock. Starting progress would have to be at least 0.50, and possibly higher. In the actual public tables, loss was 34.4% with Aβ-containing material and 21.2% in the comparison. The present healthy-start removal readout cannot account for either. Disappearance could include turnover, injury, loss of a visible protrusion, registration limits or pathways outside this model.

| Clock (h) | Aβ (nM) | Removed of 12 | Maximum progress |
| :--- | ---: | ---: | ---: |
| 48 | 50 | 0 | 0.0891559 |
| 24 | 50 | 0 | 0.178312 |
| 16 | 50 | 0 | 0.267468 |
| 12 | 50 | 0 | 0.356624 |
| 8 | 50 | 0 | 0.534935 |
| 6 | 50 | 0 | 0.713247 |
| 4 | 50 | 1 | 1 |
| 2 | 50 | 3 | 1 |
| 1 | 50 | 9 | 1 |
| 0.5 | 50 | 10 | 1 |

The table varies only the removal clock under one illustrative exposure. It shows that shortening an already modeled process changes the timing. A separate constant background hazard that reproduces comparison-arm disappearance would have rate 0.00992 per hour. If background and excess hazards were independent, the implied additional disappearance probability would be 16.77%. These alternative descriptions do not identify separate hazards. No new protein follows from the mismatch.

Other external checks also failed. The model’s induction increment at 0.2 nM was 0.2310 versus 0.2384 in control. This misses the enhancement reported under [a specific picomolar preparation](https://pmc.ncbi.nlm.nih.gov/articles/PMC2673049/). The glutamate residence proxy was 2.47 ms at reference uptake and 4.46 ms at half uptake. [Reported clearance measurements](https://pmc.ncbi.nlm.nih.gov/articles/PMC3866500/) were 4.1 and 8.3 ms under their own protocol. The readouts and experimental interventions differ. This is a direction and scale check only.

### Rechallenging the same modeled contact

We stored the reference state, exposed that contact to 50 nM for 24 h, then followed the same state through 336 h of washout. There is no birth or replacement event. At the end of exposure, outer PS was 21.08%, the complement-like tag was 0.6016 and gain was 26.46% of baseline. Each probe copies the current state so that measuring it cannot change the later simulated trajectory.

| Rechallenge | Reference | Tagged | After washout | Change vs reference |
| :--- | ---: | ---: | ---: | ---: |
| AMPA charge through 3 ms (fC) | 33.062 | 8.87574 | 32.6641 | -1.203% |
| Peak dendritic depolarization (mV) | 0.170273 | 0.0544055 | 0.168327 | -1.143% |
| Integrated extrasynaptic Ca²⁺ (µM µm³) | 1.05006 | 1.86485 | 1.08417 | +3.249% |
| Peak paired Ca²⁺ increment (µM) | 2.13571 | 2.15121 | 2.14209 | +0.299% |
| Peak paired head voltage (mV) | 40.0432 | 40.364 | 40.0477 | +0.011% |
| Induction increment relative to pre-train gain | 0.238368 | 0.958222 | 0.24332 | +2.078% |

The maximum relative deviation was 3.249%. A second protocol carrying the slow bulk and local calcium estimates into the fast solver gave 3.249%. The standard probe otherwise resets fast calcium to its resting initial value. Both protocols reinitialize unresolved fast gates, voltage, ER and matrix conditions. A paired imposed spike is less sensitive to receptor loss than a spontaneous event. The induction increment uses a paired-minus-sham comparison divided by the gain immediately before the train. Its large value while tagged partly reflects that small denominator and the transfer into a clean test bath. It should not be read as enhanced normal plasticity.

This is recovery within a tolerance over six observables. It leaves vesicle identity, presynaptic reliability, ultrastructure, information content and complete biological function untested. After prolonged 240 h exposure the model crossed its removal boundary. No electrical probe is issued for a lost contact.

### Which boundary is irreversible?

![Energy, lipids and the conditional boundary](../figures/Fig2_boundaries.svg)

*Figure 2. Radius changes the energy gradient continuously. The discontinuous outcome comes from the explicit removal rule.*

With a 95.49 MΩ standard electrical neck and an external shaft ATP clamp of 2 mM, the steady ATP balance contains a diffusive supply $K(A_s-A)$, $K=D\pi r^2/(LV)$. Under the high-load test with a long neck, the narrow case fell to 0.408 mM at 72 h. The wider reference-radius case retained 1.679 mM. Relative to their own starting activities, the narrow pump and inward lipid factor fell to 73.8% and 61.4%. The finite-difference slope ratio across equal radius changes was 6.93. This tests a nonlinear gradient, without evidence for a common sharp ATP threshold.

The full steady residual is strictly decreasing in ATP when the other states are fixed. The diffusive derivative is $-K<0$, ADP-supported production decreases and each saturating demand is nondecreasing. Opposite endpoint signs imply one interior root. The net sink determines only $D\pi r^2(A_s-A)/L$. Multiple source–sink decompositions can support the same measured gradient. [The local sodium-loading results summarized in B23](BIOLOGICAL_SOURCES.md) caution that a measurable ATP drop is not assured.

Changing only radius from 75 to 19 nm within a shared two-spine circuit gave loss at 792.54 h in the narrower contact. The other remained at 1080 h. This is a fixed-horizon difference. Wider-neck survival beyond that horizon is unspecified.

**Exact conditional boundary.** Let $z$ be normalized progress toward removal. With all other initial variables and future controls fixed, the one-contact system has no feedback from $z$ before absorption. Use the same signed increments $d_i$ from a walk initialized at zero. Write $S_0=0$, $S_k=\sum_{i=1}^{k}d_i$, $m_k=\min_{0\le i\le k}S_i$, $G=\max_k S_k$ and $R=\max_k(S_k-m_k)$. The free walk reflected at zero has

$$
z_k=\max(z_0+S_k,\ S_k-m_k).
$$

This follows by induction from $z_{k+1}=\max(0,z_k+d_{k+1})$. A path that reaches one is subsequently absorbed. Taking the maximum over prefixes gives the following necessary and sufficient test for survival through step $N$.

$$
R<1 \quad\text{and}\quad z_0<1-G.
$$

If the zero-start run absorbs, every higher initial state also absorbs. Otherwise the zero-start trace is available throughout. If $G>0$ and $R<1$, two intact starting values can have opposite fates. If a surviving endpoint must also satisfy $z_N<q$, require $S_N-m_N<q$ and $z_0<q-S_N$ as well. A failed independent terminal gain or lipid condition empties the functional interval. The bound concerns a finite horizon and the fixed non-progress history. Changing neck geometry, input, neighboring contacts or the removal rule changes the problem.

We exhaustively scanned 3,559 candidate stopping times on a 0.05 h grid. For the standard contact at 50 nM, the last passing and first failing stops for passive clearance were 168.60 and 168.65 h. Refinement bracketed the change between 168.625 and 168.650 h. Continued exposure reached absorption at 177.972 h. Adding the immune brake at the first missed stop saved the contact. Consequently the passive boundary is not a universal point of no return. In this model, only absorption guarantees failure of every allowed action regardless of horizon.

### The removal rule is too slow and the energy test depends on resolution

The [energy and removal supplement](ENERGY_AUDIT.md) tightens the duration bound by letting outer lipid, complement and actin evolve at their respective most adverse permitted rates. For the original selected coefficients, healthy initial fields other than progress, and integration steps no larger than 0.05 h, first-day removal requires **at least 85.40% initial progress** at the reference contact. Starting from zero requires at least 92.69 h. These lower bounds describe an assumed removal rule. They are not estimates of hidden injury in the public sample.

The internal score also depends on the way spikes enter energy balance. Freezing the slow state at 72 h and resolving individual electrical events for 20 s preserves only 2 of four C7 checks. At the narrowest neck, resolving events decreases control ATP and increases stressed ATP. Differences in demand account for most of this shift. Halving the time step leaves both failed thresholds unchanged.

![A bound on removal and a resolution test of energy supply](../figures/Fig14_energy.svg)

*Figure 14. The internal energy result depends on the effective transport coefficient. The early removal bound uses the original rates.*

**Joint sensitivity check.** After incorporating the single-site optical estimate described below, 59 µm²/s yields 11 passes. A subsequent search finds one vector at 61 µm²/s meeting all 12 internal checks and all four late resolved checks for both impulse tables and step sizes. The worst short-exposure functional deviation is then 5.26% after two weeks and 0.94% after four. The earlier reading fails our original recovery tolerance. We keep the original parameter set for the primary results and treat this [joint challenge](../results/joint_check.json) as exploratory.

### Weak transmission and excess activity

![E/I responses at matched loads and inhibition](../figures/Fig3_circuit.svg)

*Figure 3. E and I denote excitatory and inhibitory population rates. The map is a set of paired outputs on an input grid.*

After 72 h at 50 nM, transmission was 15.31% of reference and the mean E rate was 1.685 times reference in the same model state. This combination appeared at 140 of 450 input grid points. Grid occupancy depends on the selected ranges and spacing. It is not a prevalence estimate.

Removing the tau pool from initialization with the same extracellular exposure gave E and extrasynaptic activity ratios of 0.725 and 0.654 relative to the exposed tau-containing run. Under the original exposure, extrasynaptic block, a PV clamp, and both together gave 3.095, 2.529 and 2.142 Hz against 3.586 Hz without either. These effects depend on the modeled coupling. Establishing an in-vivo pathway requires additional data. [PV impairment](https://pubmed.ncbi.nlm.nih.gov/22541439/), [tau-dependent responses](https://pubmed.ncbi.nlm.nih.gov/21228179/) and [selection of hyperactive synapses](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) motivate separate circuit and contact outcomes.

**A falsification of the stronger burst interpretation.** We projected the matched unexposed and exposed states into the full electrical model. Across 17 common current inputs, the exposed cell produced a higher spike count at 0 inputs. A local search for a transition to at least three spikes found a bracket of 6.2422–6.2432 pA/pF in control and 6.2178–6.2188 pA/pF after exposure. Radau confirmed both sides. A higher fixed-point rate in a driven population and a small change in an evoked threshold are both compatible with unchanged spike counts on the coarse grid. Spontaneous synchronized bursts were not demonstrated.

### A controlled electrical challenge unmasks a conditional increase in spikes

The identical counts in the first sweep prompted a second, exploratory test. We used the same slow states after 72 h of control or 50 nM exposure, the same single glutamate packet, and the same ion-channel equations in both arms. We drove the parent dendrite from 3 to 90 ms and drove the PV cell independently throughout 100 ms. The two axes span 0 to 16 and 0 to 24 pA/pF in unit increments. Each spike is an upward crossing of zero mV. No firing-rate target was used to generate these spike counts.

![Matched input spike map, event raster, channel controls and sensitivity](../figures/Fig10_spiking.svg)

Across 425 current pairs, the exposed parent fired more spikes in 48 and fewer in 0. We called an excess substantial when it included at least two extra spikes and a rise of at least one half. This happened at 22 pairs. Neither axis alone produced a substantial excess. The shortest interspike interval in either primary arm over this grid was 12.495 ms. The zero-current tests had no spikes.

At the illustrative pair of 7 and 16 pA/pF, inhibitory spikes fell from 16 to 6 and excitatory spikes rose from 1 to 5. At this point transmission in the exposed slow state was 15.3% of baseline. Restoring PV sodium conductance during the fast test returned excitatory spikes to 1. Restoring only GABA conductance left 5. Eliminating tau from initialization also left 5. The protective tau result for the mean-rate endpoint does not carry over to every fast stimulus.

Across substantial-excess pairs the effect disappeared in 21 after restoring both PV factors, 14 after restoring PV sodium alone, 0 after restoring GABA alone and 8 after removing tau from initialization. The first three tests change the fast observation while preserving the previous injury. The last changes the history. A [published hAPP study](https://pubmed.ncbi.nlm.nih.gov/22541439/) supports an inhibitory Nav1.1 route in that model. [A different mouse study](https://pmc.ncbi.nlm.nih.gov/articles/PMC7714697/) reported increased PV excitability in an early interval. These results rule out using a single inhibitory trajectory as a general account.

The illustrative inputs were identified after examining responses. With currents fixed, 422 of 512 parameter draws gave both substantial evoked excess and transmission at or below one quarter. Of those, 399 also met the mean-rate condition. Independently varying both current amplitudes by up to 25% reduced the joint count for excess and weak transmission to 218. This change quantifies the cost of selecting a favorable operating point.

**Numerical challenge.** A compensated midpoint integrator with implicit treatment of the neck predictor used 0.0025 ms steps. Relative to 0.005 ms, counts changed in 4 grid cells. Halving again to 0.00125 ms changed 0 cells for the primary comparison. Independent short-block BDF and Radau checks on 12 traces agreed on counts. Maximum interpolated crossing disagreement was 7.26e-05 ms. The largest balance residuals were 3.64e-12 for the midpoint trials and 5.46e-11 for the short-block checks. The browser independently reproduced 26 count comparisons. [Numerical details and all synthetic trials](../results/spiking.json) support an input-dependent increase in **evoked** spikes, without a claim of spontaneous bursts, seizures or a measured disease stage.

### Pause and restart separate mechanisms only under a specified observation model

![Direct and delayed phase paths and structural retention](../figures/Fig4_restart.svg)

*Figure 4. In the first two panels the input axis is the fraction of unoccupied sites. The paired markers are taken during the pause and after restart. Structural retention is an ensemble outcome.*

A normalized clearance activity is held at one for 28 days, allowed to decay during a 90-day pause and reset at restart. The run ends on pause-relative day 146. Its clearance activity half-time is 7 days. The unmodified soluble pool half-time is 2 h. Active clearance adds 19 times the baseline rate. The plasma scale is motivated by [drug-label pharmacokinetics](https://www.accessdata.fda.gov/drugsatfda_docs/label/2025/761269s005lbl.pdf) and the bath scale by [mouse interstitial-fluid kinetics](https://pubmed.ncbi.nlm.nih.gov/14523085/). A plasma half-life cannot establish residual brain activity. The multiplier, reset and effect compartment are hypothetical. These are perturbation experiments, with no doses or treatment recommendations.

**Story C.** For bound fraction $o$, the direct response is $D=1-0.28o$. This is single-valued by construction. The trapezoidal area of a retraced direct path is zero. Even with different knots, the affine rule gives zero area on any closed path in $u=1-o$. The bound fraction has its own kinetics, so this statement does not extend to an arbitrary proxy for exposure.

**Story A.** The synaptic receptor fraction and total gain retain history. Define the early-pause comparison as the average of days 17.5 and 25.5. Subtract this average from each post-restart reading. The table shows changes in percentage points at a nominal 5 nM. Areas are signed, dimensionless $-\oint y\,du$ with a closing chord. The selected display schedule uses steps no larger than 0.08 h. The criterion matrix uses a finer grid, which explains small differences in the final digits.

| Readout | Day 1.5 | Day 2.5 | Day 3.5 | Day 4.5 | Day 5.5 | Area |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Direct factor | +0.8750 | +0.8750 | +0.8750 | +0.8750 | +0.8750 | -0 |
| Synaptic receptors | -4.0477 | -3.0766 | -2.1726 | -1.3409 | -0.5910 | 0.0134152 |
| Total gain | -3.4383 | -2.4685 | -1.5657 | -0.7350 | +0.0140 | 0.0130095 |
| Bound tau | -16.4290 | -13.3042 | -10.7206 | -8.5513 | -6.7100 | 0.0177194 |
| Inner PS | -0.3145 | -0.0980 | +0.1027 | +0.2841 | +0.4442 | 0.00402228 |
| Condensate | -0.1313 | -0.0852 | -0.0566 | -0.0379 | -0.0249 | 0.000219218 |

The direct and receptor rows have opposite signs at all five samples. The gain row crosses at 5.482 days under the separate refinement. A sign measured for one readout does not transfer to another.

**Matched-input test.** On each side of restart we interpolated the two branches to 19 identical levels spanning their common interior. At equal occupancy the largest direct discrepancy was 1.11e-16. The largest total-gain discrepancy was 19.687 percentage points. For a memoryless model $f(x)$ and two responses $a,b$ at exactly the same input,

$$
\max\{|a-f(x)|,|b-f(x)|\} \ge |a-b|/2.
$$

The triangle inequality gives the lower bound. Choosing their midpoint attains it for the pair. Thus any single-valued function of this occupancy alone misses at least one member of the simulated pair by 9.844 points. Step refinement changed the interpolated gain differences by at most 2.35e-06 in fractional units. This is a numerical observation with no rigorous continuous-time error enclosure. If inputs only agree within $\delta$ and the hypothesized direct response has Lipschitz bound $L$, replace the numerator by $\max(0,|a-b|-L\delta)$. With no input-error or slope bound, the test can lose all power.

At equal **free** bath concentration even the direct factor differed by 0.455 points. This counterexample is why observed lag alone cannot localize a hidden state or identify its molecular carrier. A direct mechanism with residual binding can mimic downstream memory. The matched-occupancy test is a model-based diagnostic. It cannot reconstruct an unobserved concentration from clinical scores.

**Story B.** The heterogeneous arm had 12, 3 and 1 retained contacts at restart with continuous, paused and absent activity, respectively. At the final time the corresponding counts were 12, 3 and 1. The pause arm lost contacts during the pause. The difference persisted through this observation period. Permanence is enforced only for an individual removal event. A perfectly flat pause, absence of later turnover and permanent clinical benefit are not deductions.

**Single-contact decomposition.** Let $F$ be normalized gain, $L$ an intact indicator and $J=F/D$. We used
$$
1-F=J(1-D)+(L-J)+(1-L).
$$
These are respectively the chosen direct, residual slow and structural contributions. Under a fixed high load the first dominant samples above the reporting floor were 0.025, 0.375 and 178.000 h. This decomposition allocates multiplicative interactions in a particular order. A different allocation could shift the first crossover. It establishes a possible change in dominant contribution in one simulated contact. It does not show three patient stages or prove three bifurcations.

The next table compares mean response on days 1.5 and 4.5 after restart with the early-pause baseline, in **fractional units**. Loss day is relative to the beginning of the pause. After removal, molecular readouts are archived and unavailable for a restart contrast.

| Load (nM) | Fate | Loss day | Direct Δ | Receptors Δ | Gain Δ |
| ---: | :--- | ---: | ---: | ---: | ---: |
| 2.0 | Retained | — | +0.00360 | -0.00993 | -0.00735 |
| 4.0 | Retained | — | +0.00707 | -0.02146 | -0.01650 |
| 5.0 | Retained | — | +0.00875 | -0.02694 | -0.02087 |
| 6.0 | Retained | — | +0.01040 | -0.03191 | -0.02477 |
| 8.0 | Lost | 74.615 | — | — | — |
| 10.0 | Lost | 59.893 | — | — | — |
| 20.0 | Lost | 39.944 | — | — | — |
| 50.0 | Lost | 25.826 | — | — | — |

Across 60 perturbations of load, activity half-time and clearance strength, 49 contacts survived. The five-day sign separation held for the receptor readout in 24 runs and for total gain in 17. This grid includes the selected protocol. It is not an independent trial cohort.

### An explicit control changes the meaning of the restart signal

We copied the full state just before restart and continued the pause in one branch. At day 1.5, with 5 nM nominal Aβ, gain in the restarted branch was **-3.44 percentage points relative to early pause but +15.54 points relative to continued pause**. The first contrast describes incomplete recovery relative to an earlier state. Only the second compares alternative actions at the same time under these equations. The negative reading against early pause cannot by itself establish that resuming clearance caused harm.

We then made the external drive revisit an earlier binding level in the same contact. At 1.338 min into the return pulse, both readings had 5.366% occupied sites. Gain rose by 19.88 points and electrical charge by 19.60 points of control. Of 512 broad parameter draws, 219 retained measurable pairs. A conservative bound covering the entire intervening pulse established separation in 207. See [interval proofs, missing endpoints and sensitivity](RETURN_TESTS.md).

![Paired comparisons after restart and the equal-binding return](../figures/Fig12_return.svg)

*Figure 12. A restart contrast requires a comparator. Matching occupied sites addresses a different question about current versus prior exposure.*

**Unmeasured pools remain a counterexample.** Holding both free Aβ and modeled occupancy constant gave a further gain increase of 13.61 points. Yet a single extra binding pool with off rate 0.005 per hour and a flexible decreasing response can fit all 60 gain readings across three protocols exactly. Attributing the excess to an intracellular state depends on what else is allowed to retain the exposure history.

![Order, constant occupancy and the hidden-binding counterexample](../figures/Fig13_history.svg)

*Figure 13. The bound on how long earlier input must matter is conditional on the chosen history and response class.*

### Removing the gaps tests a larger class of direct explanations

We next sought a comparison valid without specifying binding rates. Deliver 64 identical 30 s segments separated by 120 s clean intervals, wait 24 h and repeat on the same contact with the intervals removed. Both responses use an identical 3 min final wash and a common baseline.

Assume that later starting burdens dominate earlier ones, that identical exposure segments preserve this order, that clean intervals can only reduce each burden and that the final wash preserves order. Then the uninterrupted train ends under at least as much burden in every coordinate, by induction. If all burdens suppress the response and remaining capacity cannot increase, **a larger later response beyond measurement error is impossible**. This includes any number of slow binding pools satisfying these conditions. It excludes pools that accumulate during the gaps, facilitation, changing probes and replacement. The [proof and controls](PULSE_ORDER.md) make these scope restrictions explicit.

![Compressing the same total exposure tests direct suppression](../figures/Fig15_pulses.svg)

*Figure 15. More occupied sites coincide with a larger response in the coupled model. Substitution of the earlier receptor distribution removes the advantage.*

In the original simulation, occupancy rose from 20.28% to 25.10% and gain rose by **8.74 points**. Transferring only the earlier distribution of AMPA receptors across the three conserved pools to the later readout changed the gain contrast to -1.36 points. In 512 of 512 perturbed settings, the gain test passed at both tested rates. This supplies a way to challenge an ordered direct-plus-permanent explanation without observing every pool. A positive result in the simulation does not establish a biological response.

### Optical evidence narrows the kinetics but leaves a sign ambiguity

[Tier 1 fluorescence measurements](https://pmc.ncbi.nlm.nih.gov/articles/PMC8687484/#F1) motivate a quantitative check. Under a common population of independently binding sites, consistent plateau weights and no rebinding, the reported central association and washout summaries imply at least one pool with $K_d\le17.686$ nM. This bound depends on the optical interpretation and is sensitive to measurement error.

The same normalized association curve and early optical retention can give a gain difference of +15.24 points for a single pool and -11.80 points for a two-pool alternative allowing much tighter binding **outside the original range**. Among the three fixed alternatives in the [optical comparison](PULSE_ORDER.md), a further washout reading at 219 min maximizes the smallest predicted separation on the specified grid. This timing is conditional on those fits. Other mixtures may agree there.

![Three kinetic explanations of two optical summaries](../figures/Fig16_optical.svg)

*Figure 16. The threshold for rejecting the ordered null and the chance that an actual system will cross it are distinct questions.*

### Order effects and a stricter definition of rescue

![Ordered interventions](../figures/Fig5_rescue.svg)

*Figure 5. The two late trajectories start from a common state. The paired table compares strict recovery after identical washout intervals. A preserved contact can remain functionally abnormal.*

Each active slot lasted 24 h in continued 50 nM exposure except where the action itself cleared the bath. We counted all eight single inputs, ordered pairs and ordered triples with replacement, and tracked the subset containing distinct actions. The three starting states were exposure at 12.00 h, the first quarter-hour sample at or above $z=0.85$ (156.50 h), and a sample after absorption (178.00 h). Each length has a time-matched sham. Pass counts alone cannot be called incremental benefit when the sham also passes.

| Code | Perturbation | Exact change during its slot |
|---|---|---|
| 0 | Aβ clearance | Set free input to zero. Bound occupancy relaxes. |
| 1 | Energy support | Add 2.5 to the oxidative support multiplier and 0.4 to the clipped transport target. |
| 2 | Reduce scrambling | Suppress the candidate ANO3-like contribution. Retain the basal and other calcium response. |
| 3 | Boost inward transport | Multiply the inward rate and corresponding maximal fuel cost by four. |
| 4 | PV support | Set the shared inhibitory brake to one. The underlying slow PV state still evolves. |
| 5 | Extrasynaptic block | Set the extrasynaptic component of the event table to zero in the slow calculation. |
| 6 | Uncouple tau and Fyn | Set the effective Fyn signal to zero. The tau pools remain. |
| 7 | Immune brake | Suppress the positive term in the removal drive. The protective term remains. |

The proxy requires a surviving contact, normalized gain within 90% to 110%, outer PS below 6% and progress below 10%. Strict success adds six relative deviations all below 5% against the original baseline. The strict test carries cycle-mean calcium into the probe. It was repeated from unperturbed copies at 14 and 28 days after the final slot. A removed contact fails without stimulation. The proxy uses a coarser recovery step initially. Replaying all schedules at a uniform 0.05 h confirmed the same proxy classifications.

| Stage | Actions | Tested | Retained | Proxy | Strict at 14 d | Strict at 28 d | Distinct pass | Distinct tried | Order flips | Sham at 14 d | Sham at 28 d |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Early | 1 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 0 | yes | yes |
| Early | 2 | 64 | 64 | 64 | 15 | 64 | 56 | 56 | 0 | no | yes |
| Early | 3 | 512 | 512 | 512 | 22 | 512 | 336 | 336 | 0 | no | yes |
| Late | 1 | 8 | 4 | 4 | 0 | 4 | 4 | 8 | 0 | no | no |
| Late | 2 | 64 | 24 | 24 | 0 | 24 | 20 | 56 | 8 | no | no |
| Late | 3 | 512 | 140 | 140 | 0 | 140 | 84 | 336 | 52 | no | no |
| Removed | 1 | 8 | 0 | 0 | 0 | 0 | 0 | 8 | 0 | no | no |
| Removed | 2 | 64 | 0 | 0 | 0 | 0 | 0 | 56 | 0 | no | no |
| Removed | 3 | 512 | 0 | 0 | 0 | 0 | 0 | 336 | 0 | no | no |

“Distinct” requires no action repeated within an order. “Order flips” counts a passing proxy code if reading that code backwards fails. It compares an order to its reverse, not all permutations of a triple. [All schedules](../results/selected_orders.json) and [the electrical deviations for each survivor](../results/strict_orders.json) are included. The late proxy passes split into 4 singles, 24 pairs and 140 triples. The early sham met the proxy for all lengths.

**A mechanistic witness.** At initial $z=0.851547$, the immune brake first decreases progress by about 104.08 thousandths. The following PV intervention adds 158.65 thousandths. The washout then adds at most 84.08 thousandths before retreat. PV support alone in the first slot would add 157.27 thousandths in the unconstrained replay. The actual trajectory is absorbed before that slot ends. Early suppression of the positive drive prevents the absorbing event while lipid recovery is incomplete. Under this model the actions need not act on one molecular switch to exhibit order dependence.

Let $B_j$ be the exact terminal proxy cutoff derived from the reflected walk for a schedule $j$, including its gain and PS tests. Holding the non-progress state fixed, success of $j$, failure of its reverse $r$, and failure of the sham $s$ occur together exactly for

$$
\max(B_r,B_s)\le z_0 < B_j .
$$

This interval can be empty. The next table lists the nonempty intervals containing the late witness. The final column tests the same order against its reverse and sham when the trigger is reached under joint parameter variation. It does not impose the exact same clock time.

| Code | First | Second | Lower inclusive | Upper exclusive | Proxy reversals in 512 draws |
| :--- | :--- | :--- | ---: | ---: | ---: |
| 21 | Reduce scrambling | Energy support | 0.817805 | 0.885381 | 158 |
| 24 | Reduce scrambling | Restore PV brake | 0.828149 | 0.891739 | 132 |
| 25 | Reduce scrambling | Block extrasynaptic input | 0.822992 | 0.888329 | 143 |
| 26 | Reduce scrambling | Uncouple tau and Fyn | 0.836875 | 0.894868 | 103 |
| 71 | Immune brake | Energy support | 0.834083 | 0.855206 | 98 |
| 74 | Immune brake | Restore PV brake | 0.842731 | 0.861349 | 71 |
| 75 | Immune brake | Block extrasynaptic input | 0.838436 | 0.858027 | 77 |
| 76 | Immune brake | Uncouple tau and Fyn | 0.850237 | 0.864173 | 55 |

For code `74` the interval width is only 0.018617. Refining the step to 0.025 h gave [0.842726, 0.861200). The independent replay tested 312 points across all 64 pairs. The largest terminal progress discrepancy was 8.4e-15. The analytic interval is a proxy boundary. It does not automatically imply a six-response or therapeutic boundary.

**Time to function.** In the late group, extrasynaptic calcium remained outside tolerance in every retained arm at day 14. For immune brake then PV support, its deviation was 14.432% at day 14 and the largest of the six deviations at day 28 was 2.014%. In the 71 joint perturbations that met the specific reversal criterion, 0 passed the strict test at day 14 and 71 passed at day 28. In all of these the reversed contact had already been removed. These two time points do not determine the first instant of recovery. The focused scan below refines a crossing for a single order.

Any qualifying reversal at the stage trigger was found in 280 of 512 variations. The specified `74` advantage occurred at a fixed 156.5 h in only 12. In many settings both orders succeed or both fail. The exact window depends on the state, the chosen release kinetics of the interventions and the absorbing rule.

### Where does the delayed effect reside?

The restart signature is a behavioral constraint. It may be created by different physical states. To test that possibility we changed which internal state retains history, holding the soluble bath and occupancy fixed at restart. A swap replaces an entire conserved group with its healthy pre-exposure allocation. We refresh algebraic readouts without advancing time, resume the same input and compare total normalized gain at day 1.5 after restart with the same early-pause reference. The swap is a simulated intervention on state variables. It need not be physically executable in isolation.

We first enumerated all 64 combinations of six blocks, with actin and condensed scaffold together. For a response $v(S)$ after resetting blocks $S$, the average marginal contribution of block $i$ is

$$
\phi_i=\sum_{S\subseteq N\setminus\{i\}}\frac{v(S\cup\{i\})-v(S)}
{|N|\binom{|N|-1}{|S|}}.
$$

These Shapley values sum to the change between replacing everything and replacing nothing. They allocate interactions by convention. The selected no-reset cohort had gain contrast -0.03438. Resetting the receptor, kinase and plasticity block changed it to -0.03426. Resetting tau alone changed it to +0.05548. The maximum change in any allocation after halving the time step was 2.98e-06. Across 447 complete cases within 512 joint perturbations, tau had the largest absolute allocation in 447. This holds inside a model family with fixed scaffold kinetics.

**An adversarial change in constitutive assumptions.** We screened 825 combinations of the scaffold response threshold, common time multiplier, stress sensitivity and tau time. These values represent stress tests of unmeasured rates, without an empirical prior. We required each vector to pass all original decision rules after numerical refinement and have absolute unchallenged gain drift below 0.002 over 90 days. Of 154 accepted cases, the combined actin–scaffold contribution exceeded the tau contribution in 37. In 9 cases, a reset of the structural block alone turned a negative contrast positive while a tau reset did not. After splitting actin from the scaffold and replaying 128 subsets, 7 still reversed with a scaffold-only reset and failed to reverse with a tau-only reset.

We chose the counterexample closest to the primary day-1.5 contrast among the combined-block reversals. In this alternative the threshold is 0.94, exchange times are multiplied by 5, the coefficient on stress is 2.00 and the tau scale is 18 h. It passes 12 of twelve challenges using the same vector throughout. Without a reset the alternative gives -0.08640. The table uses the separated blocks. Δ means the resulting fractional contrast. Contribution means the average marginal change in that contrast. A positive contribution can leave an initial deficit negative.

| Replaced at restart | Selected Δ | Contribution | Variant Δ | Contribution |
| :--- | ---: | ---: | ---: | ---: |
| Tau distribution | +0.05548 | +0.08984 | -0.03117 | +0.05487 |
| Scaffold only | -0.03391 | +0.00047 | +0.01402 | +0.10018 |
| Actin only | -0.03416 | +0.00022 | -0.08608 | +0.00027 |
| Receptors and plasticity | -0.03426 | +0.00017 | -0.08629 | +0.00016 |
| Metabolism | -0.03433 | +0.00006 | -0.08630 | +0.00008 |
| Uptake and PV | -0.03404 | +0.00027 | -0.08598 | +0.00037 |
| Recognition | -0.03438 | +0.00000 | -0.08640 | +0.00000 |

**Interpretation.** The two regimes match the benchmark decisions. They make distinguishable quantitative predictions. The evidence does not establish exact observational equivalence, let alone one mechanism common to humans. In particular, the alternate E-rate ratio is 2.741 against 1.685 in the primary regime. Direct measurements of either state, or quantitative traces under a matched preparation, can test these alternatives. A binary checklist alone cannot choose the memory carrier.

### What keeps a retained contact from passing the electrical test?

For immune brake followed by PV support, we sampled daily after washout through day 42. At each tolerance we located a daily fail-to-pass pair, then used bisection on the common time grid. These are local brackets for the first observed daily transition. The sampled pass pattern was monotone. No assertion is made about unobserved between-step behavior. The two regimes start each order at their own matched progress trigger.

| Tolerance | Selected bracket (d) | Last limiting measure | Variant bracket (d) | Last limiting measure |
| ---: | :--- | :--- | :--- | :--- |
| 10.0% | 16.60000 to 16.60208 | Integrated extrasynaptic Ca²⁺ (µM µm³) | 13.60417 to 13.60625 | Induction increment relative to pre-train gain |
| 5.0% | 21.51875 to 21.52083 | Integrated extrasynaptic Ca²⁺ (µM µm³) | 19.43958 to 19.44167 | Induction increment relative to pre-train gain |
| 2.5% | 26.45417 to 26.45625 | Integrated extrasynaptic Ca²⁺ (µM µm³) | 25.29167 to 25.29375 | Induction increment relative to pre-train gain |
| 1.0% | 33.03542 to 33.03750 | Integrated extrasynaptic Ca²⁺ (µM µm³) | 33.83958 to 33.84167 | Induction increment relative to pre-train gain |

The final limiting measurement in the primary regime was integrated extrasynaptic calcium entry. At day 14 its excess was +14.432%. Setting only the fast extrasynaptic sensitivity back to its reference value changed that residual to -0.030%. Restoring glial uptake alone left +14.432%. In the alternative regime the unmodified residual was already -0.057% and the last limiting response was the induction increment. This isolated readout test assigns an error to one mathematical gain term. It neither models a corrective intervention nor identifies a molecular target.

![Competing memory carriers and functional timing](../figures/Fig8_memory.svg)

*Figure 8. At equal restart exposure, different constitutive assumptions move the delay between tau and the scaffold. A supportable claim must specify the state replaced, the readout and the time.*
### A one-reading discrimination test and why a perfect score can mislead

We labeled a model “tau” if the day-1.5 deficit reversed after resetting tau alone and persisted after resetting the joint actin–scaffold block. We labeled it “structural” if the converse held. The remaining cases were mixed. This classification depends on the readout, test time and definition of a reset. It is not a diagnosis. The target label comes from a second simulation, never from a measured molecule.

On the alternate screen we evaluated seven candidate readings at eleven sampling times in a separate 24 h, 50 nM exposure followed by a wash. The candidates were bound tau, scaffold, synaptic receptors and gain divided by their own starting values, outer PS, the complement-like tag, and normalized bound tau minus normalized scaffold. A cut was chosen among adjacent training values by balanced accuracy, then by worst-case balanced accuracy under ±0.01 readout error, minimum signed margin and AUC. The selected rule calls the model structural at or below 0.476656 of baseline bound tau immediately after the exposure, otherwise tau. It has no option for mixed states.

- The screen contained 105 tau, 9 structural and 40 mixed cases. Several different readings could separate the exclusive training classes.
- We locked the prediction rule, drew 3,072 perturbations around the screened families and varied 16 parameters by up to 25% simultaneously. The unchallenged-drift check excluded 911 and the benchmark rules excluded 2,009. Of the 152 retained vectors, 52 were mixed. Among the remaining 100 the rule was correct in 100. Forced three-way accuracy over all retained cases was only 65.8% because the rule cannot identify mixed cases.
- A negative control thresholding the *input* tau clock at 30 h gave 100.0% balanced accuracy in the exclusive subset. The time constants ranged from 38.42 to 94.42 h in one family and 13.60 to 26.29 h in the other. The candidate measurement can therefore be reporting a parameter shared by the simulator and its own labels.
- A second Latin hypercube independently varied the axes across 6,144 vectors. It retained 116 tau, 26 structural and 85 mixed cases. The exclusive-class balanced accuracy was 100.0%. The input-clock comparator still achieved 100.0%. The unchanged rule dropped to 50.0% on the first perturbation set if exposure was reduced to 25 nM for 12 h.

**Untying the rates broke the perfect separation.** Each accepted model from the second design received 16 Latin-hypercube draws varying the phosphorylation, dephosphorylation, recruitment and return rates independently by up to 25%. Of 3,632 resulting vectors, 725 were tau, 293 structural, and 777 mixed after the same quality and benchmark filters. The fixed rule classified 724 of 725 tau cases and 221 of 293 structural cases correctly. It made **73 errors** with 87.6% balanced accuracy. The input-clock comparator reached 90.1%. Bound tau ranged from 0.4588 to 0.8087 in one class and 0.1495 to 0.7813 in the other. The directions of both kinds of error survived time-step refinement in the [counterexamples](../results/rate_challenge.json). These are clustered synthetic draws from an already screened set.

### Does a second observation help?

We trained new one- and two-reading rules on 1,795 accepted cases from the independent-rate stress test. The next design varied 20 axes simultaneously from the start in a new Latin hypercube with 12,288 points. Of these, 1,713 failed the drift check, 10,154 failed the benchmarks and 421 entered the evaluation. The latter included 195 tau, 43 structural and 183 mixed cases. These are simulations selected by baseline and benchmark performance.

The first input is normalized bound tau as the pulse ends. For a second reading we allowed bound tau, scaffold, synaptic receptors, gain, outer PS or tag at pulse end or after 6, 24, 72 or 168 h of washout. The score is a weighted sum. Absolute weights sum to one, with the second coefficient on a grid in units of $1/24$. A single-read design uses one nonzero weight. We chose the cut or ordered cuts maximizing mean class recall in training, using a cumulative count over sorted scores. Lower scores call structural, higher scores call tau. The inclusive classifier allocates the middle interval to mixed. The error column is the worst balanced accuracy under ±0.01 absolute error per observed input for fixed class labels. It does not account for uncertainty in the simulated labels themselves.

| Classes | Design | Other reading | Weights | Cuts | Train | New design | Under error |
| :---: | :--- | :--- | :--- | :--- | :--- | ---: | ---: |
| 2 | Immediate tau | — | 1.0000, 0.0000 | 0.598113 | 95.96% | 82.36% | 80.17% |
| 2 | Immediate pair | PSD at +0 h | 0.9583, 0.0417 | 0.599869 | 95.96% | 82.10% | 80.17% |
| 2 | Flexible single | bound_tau at +168 h | 0.0000, -1.0000 | -0.950235 | 98.08% | 98.46% | 81.96% |
| 2 | Flexible pair | bound_tau at +168 h | 0.0417, -0.9583 | -0.880984 | 98.18% | 98.21% | 82.24% |
| 3 | Immediate tau | — | 1.0000, 0.0000 | 0.466943, 0.635114 | 70.60% | 61.18% | 58.19% |
| 3 | Immediate pair | PSD at +0 h | 0.7917, 0.2083 | 0.521343, 0.645788 | 71.59% | 57.56% | 52.77% |
| 3 | Flexible single | bound_tau at +168 h | 0.0000, -1.0000 | -0.965768, -0.933685 | 71.59% | 62.75% | 42.46% |
| 3 | Flexible pair | bound_tau at +72 h | 0.3750, -0.6250 | -0.335200, -0.277869 | 75.85% | 63.90% | 46.69% |

The delayed single measurement reached 98.46% balanced accuracy for the 238 exclusive cases. Adding immediate bound tau achieved 98.21%. The flexible pair classified all three groups with only 63.90% balanced accuracy. The unchanged original pulse rule scored 81.79% in the exclusive comparison. Its 30 h clock control scored 83.21%. Later sampling can help on average, while knowing in advance whether a response is exclusive remains a strong, unobserved assumption. See [confusion matrices and held-out predictions](../results/two_readings.json).

### A counterexample with the same tau kinetics

We went beyond overlap of empirical ranges. [A root search](../src/matched_readings.py) constructed pairs with deliberately contrasting responses to the diagnostic state replacements. Within each vector all tests used the same parameters. We matched five coordinates of a separate 24 h pulse. The difference between bound tau and scaffold follows from those two readings, and gain divided by synaptic receptor fraction is common at the matched occupancy, uptake and alignment. The seven readings therefore do not provide seven independent equations. Selection of these examples gives no estimate of their frequency.

In the strongest endpoint comparison, tau transfer time was 50 h in both models. All four tau rate multipliers were identical. Both passed all twelve benchmarks. The largest absolute difference across seven endpoints was 6.66e-16. Halving time steps **without refitting** increased that discrepancy to 2.43e-05. Re-solving the matching equations on the finer grid reduced it to 3.33e-16. The latter is a different fit. These are numerical results on discrete grids, without a claim of continuous-time identity.

The table reports the day-1.5 gain contrast after the independent pause experiment, calculated with the original parameters and refined time grid. These are fractions of reference function. Small positive values indicate reversals of sign, which can be fragile under error.

| Comparison | Exclusive reset | Unchanged | Tau restored | Scaffold restored |
| :--- | :--- | ---: | ---: | ---: |
| One clock | Tau | -0.054990 | +0.018907 | -0.020092 |
| One clock | Scaffold | -0.112512 | -0.067393 | +0.009567 |
| Same tau kinetics | Tau | -0.048374 | +0.005873 | -0.001299 |
| Same tau kinetics | Scaffold | -0.174762 | -0.119072 | +0.001059 |
| Only scaffold slope changed | Tau | -0.048428 | +0.005788 | -0.001273 |
| Only scaffold slope changed | Scaffold | -0.174762 | -0.119072 | +0.001059 |

The maximum difference across all seven readings at all eleven times was 0.009375. For two fixed vectors of ideal readings $x$ and $y$ with independent bounded absolute errors $r_i$, an observation can fit both if and only if $|x_i-y_i|\le2r_i$ on **every** coordinate. The coordinatewise midpoint is a witness over the reals. A coordinate exceeding this bound provides a separating threshold. For the common-rate pair the minimum uniform error radius is 0.0046876. If only the scaffold stress coefficient changes, from 1.82 to 3.15, the maximum difference across the panel is still just 0.009783, with opposite responses. Thus ±0.005 in each reported unit suffices to admit an ambiguous panel for either pair. This is an assumed coordinate error bound, not an instrument specification or a statistical error rate.

The midpoint also respects the linear difference relationship. Correlated errors, an added observation, independent knowledge of one parameter or additional experimental inputs can change identifiability. The restart deficits themselves differ in size. The examples concern a limited observation design, not all possible observations.

### Changing the input can reveal what the original pulse conceals

The modeled scaffold response is nearly saturated during the original strong pulse in both common-rate examples. The phase drives at its end are 0.002412 and 0.000002. A smaller stimulus places the two contacts on different parts of the gate. Over more time their scaffold and receptor pools diverge. This suggested a direct [change of experiment](../src/redesign.py).

We simulated 228 combinations of concentration and duration from matched healthy baselines, retaining 204 for which all contacts in the three pairs were still present. Because the pairs share some parameters and endpoints, they are not independent replications. For a chosen reading we maximize the smallest value among the tau examples minus the largest value among structural examples. The optimization is over the stated grid and the direction is fixed in advance. Here T and S identify the two **common-rate** examples. These values use a concurrent untreated control, whereas the original endpoint fit used the pre-exposure reference.

| Exposure | nM | Hours | Occupancy integral (h) | PSD · T | PSD · S | Gain · T | Gain · S |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Original exposure | 50.0 | 24.00 | 13.474 | 0.6980 | 0.6980 | 0.2370 | 0.2370 |
| Lower, same time | 10.0 | 24.00 | 4.892 | 0.9649 | 0.8453 | 0.7218 | 0.6728 |
| Equal nM × h | 10.0 | 120.00 | 24.486 | 0.7641 | 0.3356 | 0.5610 | 0.3150 |
| Equal occupied hours | 10.0 | 66.05 | 13.474 | 0.8887 | 0.5885 | 0.6527 | 0.5081 |
| Scaffold design | 10.0 | 168.00 | 34.283 | 0.6506 | 0.1984 | 0.4870 | 0.1950 |
| Gain design | 10.0 | 240.00 | 48.979 | 0.5151 | 0.0948 | 0.4001 | 0.0962 |

Nominal input multiplied by duration ignores binding saturation. To control this, we also matched $\int o(t)\,dt$ using the exact constant-input value $H_1(B;K_d)[t-(1-e^{-\lambda t})/\lambda]$, $\lambda=24(1+B/K_d)$ h⁻¹ from an unoccupied start. At equal occupancy integrals the normalized scaffold was 0.889 versus 0.588. The duration and path still differ. The discrepancy does not require more integrated occupancy.

Across the three pairs, the largest worst-case scaffold separation was found at 10 nM for 168 h. It remained 0.39624 with a finer time step. A separate single-release electrical rechallenge under this condition gave a peak depolarization at least 52.3% of the time-matched control for the tau examples and at most 28.3% for structural examples. Normalized gain was best separated at 10 nM for 240 h with refined gap 0.25780.

We locked the midpoint of each training gap and applied it to the same independent simulation set used for the two-reading study. The scaffold cutoff of 0.45248 yielded 87.93% balanced accuracy. The gain cutoff of 0.27120 yielded 82.41%. Removed contacts would count as failures in these rates. Mixed cases were outside both binary calculations. For example, the scaffold classifier called 174 of 183 mixed cases structural. Thus the changed input separates specific matched models without universally diagnosing the reset response. The late tau measurement performed better on the broader exclusive subset.

![Ambiguity of the first pulse and separation under a second input](../figures/Fig9_discrimination.svg)

In [the explorer](../interactive/virtual_brain_slice.html), open **Paired experiment** and compare **Original pulse**, **Equal nM × h** and **One week**. The browser recalculates both models. It displays the initial reference for the original pulse and a concurrent control for the longer presets. The checkbox allows either convention.

## Model and methods

![Architecture, voltage and calcium](../figures/Fig1_architecture.svg)

*Figure 1. The schematic indicates dependencies. The plots come from an adaptive electrical solve. Details of the projections and all numerical coefficients are given in the [equation supplement](MODEL_EQUATIONS.md).*

### Geometry, current and ion inventories

A spherical head of volume $V$ has membrane area $A=(36\pi V^2)^{1/3}$ and capacitance $0.01A$ pF for area in µm². A cylindrical neck of radius $r$ and length $L$ has resistance $R=\rho L/(\pi r^2)$ MΩ for $\rho$ in Ω m and lengths in µm. Its conductance is $1000/R$ nS. A release-site offset $\ell$ multiplies the aligned receptor conductances by $\exp[-(\ell/0.115)^2/2]$. This is an effective coupling kernel. No nanoscale image was inferred.

The resolved solver uses outward positive current. With $I_n=g_n(V_h-V_d)$, the coupled balances are

$$
C_h\dot V_h=-I_h-I_n,\qquad
C_d\dot V_d=-I_d+I_n,\qquad
C_i\dot V_i=-I_i.
$$

Head currents comprise leak, AMPA, synaptic NMDA and extrasynaptic GluN2B-like components, voltage-gated calcium entry, excess cation leak, sodium pump, exchanger and basal calcium entry. The NMDA unblock factor is $[1+\exp(-0.062V_h)/3.57]^{-1}$. The parent and PV cell include Hodgkin–Huxley sodium and potassium activation, sodium inactivation and leak. The PV cell has faster gating and receives an excitatory conductance from the parent. Its output gates a GABA conductance on the parent. Fast gates use $\dot x=\alpha(V)(1-x)-\beta(V)x$. The parent is the excitable compartment. The head is a small electrically coupled compartment without its own regenerative sodium or potassium spike.

The Na⁺/K⁺ pump exports three Na⁺ and imports two K⁺ per ATP. The exchanger imports three Na⁺ for each Ca²⁺ exported. The plasma membrane calcium pump exchanges one Ca²⁺ for two protons as an electroneutral approximation. Sodium content and the calcium reservoirs have explicit exchange ledgers. Other ionic inventories are recorded as net transfers to fixed-potential reservoirs. Electrical neck current and electroneutral chemical diffusion with counterions are distinct. These equations do not solve the full Poisson–Nernst–Planck problem.

Cleft, annular and cleared glutamate amounts satisfy
$$
\dot G_c=-J_{ca},\quad\dot G_a=J_{ca}-J_u,\quad\dot G_u=J_u.
$$
Here $J_{ca}$ denotes *cleft-to-annulus* exchange proportional to the concentration difference. $J_u$ combines a saturable EAAT-like term with linear escape. The astrocyte ledger charges three sodium ions and one restoration ATP per transported glutamate. This energy is outside the spine budget. Each receptor gate sees the corresponding local glutamate concentration. The table for synaptic, extrasynaptic and voltage-gated calcium entry is recomputed from one unforced release at each uptake setting and one isolated spike. The slow model interpolates and rescales those integrals. It does not integrate every millisecond of a months-long run.

### Calcium, mitochondria and energy

For each calcium domain let $B_j$ be its effective buffered volume and $c_j$ its free concentration. The five inventories are $B_j\dot c_j=\sum J_{\rm in}-\sum J_{\rm out}$. Nanodomain entry exchanges with bulk cytosol. Bulk exchanges with the shaft, membrane, ER and the ER–mitochondria junction. SERCA loads the ER. RyR returns calcium to bulk. IP3R releases it toward a contact site. The uniporter loads the matrix, with potential dependence. A smooth calcium and oxidant gate increases mitochondrial exit and depresses polarization. Matrix calcium, potential and oxidant variables are phenomenological. This is not a resolved pore transition. Fast and cycle-mean stress use distinct closures.

For a channel carrying signed current $I$ in pA, influx of a positive species with valence $z$ is $-I\,Q/z$ µM µm³ per ms. The factor $Q$ is derived from the Faraday constant in the unit module. Exchange through the neck uses $D\pi r^2(c_s-c_h)/L$ with time and concentration conversion. A verification failure during development revealed why flux direction needs its own test. Equal and opposite entries can conserve total mass even when a passive flux points up its gradient. Direction perturbations on both sides of equilibrium now test calcium, sodium and ATP.

ATP synthesis and neck exchange enter with equal and opposite ADP changes. The fast model includes active use by ion restoration, actin and lipid traffic together with a reversible creatine kinase flux. It preserves adenylate and creatine totals and accumulates the separate production, hydrolysis and transport ledgers. In the slow model ATP $A$ solves a quasi-steady balance. Write $h_K(x)=x/(K+x)$, $p=h_{0.21}(A)$ and $f=w h_{0.20}(A)+(1-w)h_{1.44}(A)$. Concentrations are mM. The equation is

$$
0=K_n(A_s-A)+M h_{0.32}(3-A)
-(N+Q_c)p-C h_{0.32}(A)-U h_{0.15}(A)-F f.
$$

$M$ comprises glycolytic and oxidative capacity. $N,C,U,F,Q_c$ are maximal demand terms for sodium restoration, calcium restoration, actin, inward lipid transport and the optional checkpoint. These rates are mM/s. $K_n=D\pi r^2/(LV)$ is in s⁻¹. ADP is $3-A$ and phosphocreatine is $10A/(3+A)$ at rapid exchange equilibrium. The flippase terms use assay-scale Michaelis values from [purified ATP11 complexes](https://pmc.ncbi.nlm.nih.gov/articles/PMC6050252/). Copy numbers and substrate access in a particular spine remain unknown.

Fuel scarcity feeds a stress variable. A buffered cycle-mean calcium estimate divides the averaged influx by an effective volume, scales by an assumed residence time and adjusts for pump availability. A faster local term adds nanodomain exposure. In the isolated dendritic-pulse check the bulk peak increment was 1.149 µM and the e-fold decay estimate was 16.21 ms. The assumed residence time does not imply a fitted calcium transient for every geometry.

### How fast events drive the slower variables

See the [equation supplement](MODEL_EQUATIONS.md) for all scalar assignments, constants, code, units and order of evaluation. Time in this subsection is in hours unless specified. Define $H_n(x;k)=x^n/(x^n+k^n)$ for nonnegative $x$, $G(a)=1/(1+e^{-a})$ and $[a]_0^1=\max(0,\min(a,1))$. All fractions below are dimensionless. Multipliers of a concentration inside a gate carry the reciprocal unit.

The extracellular concentration $B$ in nM is the effective soluble stimulus after clearance. The bound fraction $o$ approaches $H_1(B;K_d)$ at $24(1+B/K_d)$ h⁻¹. This is a reduced binding law with a finite lag. The gain factor $d=1-0.28o$ responds instantaneously to **occupancy**. Effective insult $x=[o p_{\rm pack}]_0^1$ includes a packing control. Astrocyte uptake $g$ relaxes in 1.5 h towards an input-scaled $1-0.82x$, clipped to the interval from 0.1 to 1. This represents loss of clearance capacity. The model also includes a small nonselective membrane conductance proportional to insult and head area. It cannot infer a pore stoichiometry from this average.

We integrate single events across a range of uptake values and interpolate the charge and calcium integrals. Calcium through synaptic receptors is scaled by alignment, condensed scaffold and $1-0.26x$. The extrasynaptic component increases with a dendritic tau–Fyn proxy. Releases per second are $0.11E$ times the spontaneous activity control, plus the induction rate weighted by its duty fraction. We convert ionic amounts per event to demand per second before solving the local fuel balance. This is a separation of time scales. It does not propagate every millisecond of a months-long exposure.

### Circuit feedback

Let $w$ be mean AMPA efficacy across the original contacts, capped at 1.42, $b$ the surviving PV support times the GABA control with optional restoration, and $q$ mean tonic excitation in Hz from the insult, extrasynaptic input and tau–Fyn proxy. Lost contacts contribute zero to $w$ and $q$. The uncapped equations are $E=8+q+0.52wE-1.4I$ and $I=b(2+1.4E)$, with both rates in Hz. Consequently

$$
E=\operatorname{clip}_{[0,60]}\frac{8+q-2.8b}{1-0.52w+1.96b}.
$$

The denominator is positive throughout this domain. PV support approaches one minus a bounded vulnerability score over 9 h. Its inputs are $x$, dendritic tau and pump scarcity. The score is a proxy for an inhibitory cell losing reserve. Nav1.1, the extracellular net and PV fuel demand are plausible biological contributors. Their individual kinetics are unresolved. Separating this rate calculation from a fast electrical rechallenge prevents an increase in the rate variable from being mistaken for a measured burst train.

### Conservative exchanges, cytoskeleton and membrane

For a pair of fractions $a,b$ with forward and reverse rates $k_f,k_b$ in h⁻¹ we use

$$
J(a,b)=\frac{a k_f-b k_b}{k_f+k_b}
          \left[1-\exp\{-\Delta t(k_f+k_b)\}\right],
\quad (a',b')=(a-J,b+J).
$$

At zero combined rate $J=0$. Every exchange preserves the sum and nonnegativity in exact arithmetic. Individual exchanges use the exact frozen-rate solution. The sequence of exchanges has splitting error because their rates interact.

1. **Tau.** Bound, phosphorylated and dendritic pools exchange in two steps. The first is biased by GSK3β-like and CDK5-like terms, overload and a Fyn feedback, opposed by PP2A-like activity. The second biases relocation towards dendrites under insult. Both use a common scale $T_\tau$ in the primary model. The rate challenge gives all four directions independent multipliers. Dendritic tau lowers the target for local mitochondrial support and increases extrasynaptic sensitivity. This represents transport impairment without resolving individual moving organelles.
2. **Induction and structure.** High calcium peaks favor a CaMKII-like variable. Lower peaks and stress recruit a calcineurin-like variable. A signed plasticity coordinate affects receptor capture. Actin assembly depends on ATP and competes with a stress-squared cofilin-like loss. For crowding $c$, actin $a$, kinase $k$ and stress $s$, the phase drive is $G((c+0.29a+0.18k-\kappa s-\theta)/0.068)$. Condensation exchanges free and condensed material at rates $G/(38l)$ and $(1-G)/(16l)$ h⁻¹, where $G$ denotes that evaluated drive. A smooth gate approximates a PSD-95/SynGAP network. It does not establish coexistence of thermodynamic phases or hysteresis of a purified condensate.
3. **Receptors.** Synaptic and extrasynaptic surface pools exchange for a half step. Surface reserve and endosomes then exchange for a full step before a second half step. Capture increases with condensed scaffold, polymerized actin and potentiation. Release and internalization increase with phosphatase activity. ATP and kinase favor exocytosis. The sum of the three AMPA pools remains fixed. NMDA conductance is modeled separately.
4. **Lipids.** For outer PS fraction $p$, $\dot p=k_s(1-2p)-k_f p$. Scrambling $k_s$ includes basal exchange, a calcium-dependent term and a provisional ANO3–IP₃R-associated gate. The inward ATP11-like term $k_f$ uses ATP availability. The assumed accessible population is $250{,}000$ lipids/µm² with one ATP per inward event. This copy density sets a demand scale. It is not a measured PS count in the imaged spines.
5. **Recognition.** An opsonization variable $c_q$ approaches $H_2(p;0.115)$ at inverse time $1/T_{\rm tag}$. The usual pro-removal score is $(0.74c_q+0.26 H_1(p;0.18))H_1(p;0.085)$. The opposing score is a local defense weight times $(0.52+0.48a)$. Multiplying the positive score by the remaining immune activity and subtracting the opposing score gives the signed drive used in the reflection and absorption rule. C1q/C3, CR3, TREM2 and CD47/SIRPα motivate the competing terms. The weights do not quantify their molecular contributions.

### Coefficients and initial conditions

All parameters below apply across experiments within each model. The [bounds and calibrations](BOUNDS.md) distinguish assay-scale constraints from exploratory intervals. The complete [state and input dictionary](#state-and-input-dictionary) gives the initial vector and units. We integrate without insult for 240 h before the challenges. Fractions and gains are referenced to the corresponding untreated contact wherever normalization is indicated.

| Key | Meaning | Units | Reference | Selected | Search |
| :--- | :--- | :--- | ---: | ---: | ---: |
| `bioGain` | Stress multiplier | dimensionless | 1 | 1 | 0.72–1.28 |
| `diff` | Effective cytosolic ATP diffusion | µm²/s | 100 | 95 | 52–220 |
| `eatHours` | Time per unit drive | h | 48 | 48 | 6–96 |
| `flip` | Inward pump capacity multiplier | dimensionless | 1 | 1 | 0.55–1.8 |
| `isoformA` | ATP11A weight in the two-component surrogate | dimensionless | 0.5 | 0.5 | 0–1 |
| `kd` | Half occupancy of nominal preparation | nM | 40 | 40 | 8–42 |
| `poreG` | Excess cation leak per unit area | nS/µm² | 0.0012 | 0.0012 | 0.0002–0.0025 |
| `pvLoss` | PV vulnerability | dimensionless | 1 | 1 | 0.65–1.25 |
| `scramble` | Bidirectional lipid flux multiplier | dimensionless | 1 | 1 | 0.55–1.8 |
| `shield` | Inhibitory recognition weight | dimensionless | 0.27 | 0.27 | 0.16–0.42 |
| `tagHours` | Tag filtering scale | h | 16 | 16 | 2–40 |
| `tauGain` | Tau enhancement of extrasynaptic current | dimensionless | 2.2 | 2.2 | 0.8–3.8 |
| `tauHours` | Tau transfer scale | h | 26 | 76 | 6–120 |

## Benchmark decision rules

The [evaluation code](../src/empirical_constraints.py) returns measurements, thresholds and signed margins. A check with lower target $t$, value $v$ and penalty scale $s>0$ incurs $\max(0,(t-v)/s)$. An upper target reverses the numerator. The largest violation within a row is its residual. Rows are jointly satisfied only at zero residual. The threshold values are operational choices informed by experimental directions. They are neither universal physiological cutoffs nor confidence limits from a fitted cohort. The letter B in a source key points to the [biology ledger](BIOLOGICAL_SOURCES.md).

| Test | Limits (penalty scales) | Evidence context and ledger keys |
| :--- | :--- | :--- |
| C1 | `control_LTP` ≥ 0.1 (0.1)<br>`LTP_fraction` ≤ 0.25 (0.25)<br>`early_loss` ≤ 0 (1) | Mouse LTP decreased under a specific aged nanomolar preparation. A picomolar preparation increased it. B01, B02, B04, B05 |
| C2 | `gain_2h` ≤ 0.9 (0.3)<br>`gain_14d` ≥ 0.95 (0.25)<br>`long_loss` ≥ 1 (1) | A short challenge can permit fast recovery. Material can remain after an exchange. Lost density can return. B03, B04, B06, B07, B08, B52 |
| C3 | `function` ≤ 0.25 (0.25)<br>`E_ratio` ≥ 1.5 (0.5)<br>`intact` ≥ 1 (1) | Receptor removal, high activity and low activity all occur. PV responses vary with age and strain. B09, B11, B12, B13, B33, B53 |
| C4 | `KO_E_ratio` ≤ 0.8 (0.2)<br>`KO_extra_ratio` ≤ 0.8 (0.2)<br>`same_input` ≥ 1 (1) | Genetic reduction can reduce seizures without requiring lower Aβ. Combined pathology can instead silence neurons. B14, B15, B16, B17 |
| C5 | `different_neighbors` ≥ 1 (1)<br>`loss_fraction` ≥ 0.05 (0.2)<br>`loss_fraction` ≤ 0.95 (0.2) | Local injury and synaptic PS heterogeneity occur, including localized changes in calcium and tau. B08, B25, B29, B32, B33, B40, B53, B54 |
| C6 | `spill_ratio` ≥ 1.25 (0.25)<br>`extra_ratio` ≥ 1.25 (0.25) | Impaired clearance and increased extrasynaptic currents are observed. Altered release and flux-independent signaling provide alternatives. B18, B19, B20, B21 |
| C7 | `narrow_pump` ≤ 0.75 (0.25)<br>`narrow_flip` ≤ 0.75 (0.25)<br>`wide_min` ≥ 0.9 (0.2)<br>`slope_ratio` ≥ 2 (2) | Local synthesis, transport costs and ATP-sensitive flippases are documented. Focal dendritic activity can leave ATP stable. B22, B23, B27, B30, B45, B46, B50 |
| C8 | `early_PS` ≥ 0.1 (0.1)<br>`early_tag` ≥ 0.25 (0.25)<br>`wash_PS` ≤ 0.06 (0.06)<br>`protected` ≥ 1 (1)<br>`long_loss` ≥ 1 (1) | PS can normalize in stressed neurons. PS, complement and CD47 participate in recognition. Some contacts lose only a fragment. B24, B29, B31, B32, B33, B34, B35, B53, B54 |
| C9 | `latency_change_h` ≥ 24 (48) | Human genotype associations and membrane sensitivity in simplified systems support a context effect. B36, B37, B47, B48 |
| C10 | `direct_abs_area` ≤ 1e-10 (0.001)<br>`delayed_area` ≥ 0.001 (0.005)<br>`opposite_min` ≥ 0.0001 (0.02)<br>`structural_retention` ≥ 1 (1) | Fast effects, retention of material and lasting population changes are separately documented. B03, B04, B07, B44 |
| C11 | `spike_ms` ≤ 10 (10)<br>`receptor_h` ≤ 2 (2)<br>`tag_h` ≥ 1 (5)<br>`tag_h` ≤ 48 (48)<br>`loss_h` ≥ 48 (48)<br>`loss_h` ≤ 504 (168) | The cited experiments range from millisecond glutamate clearance to days of remodeling. B03, B06, B07, B08, B18, B22, B41 |
| C12 | `brake_first` ≥ 1 (1)<br>`brake_second` ≤ 0 (1)<br>`sham` ≤ 0 (1) | Individual manipulations change recognition, inhibition or synaptic measures in particular preparations. B12, B15, B31, B33, B34, B44, B46 |

### What was simulated

- **C1 and C2.** Contrast a 20 Hz induction with a no-train arm after 20 min of exposure. Stimulate for 5 min, read 30 min later, and divide the difference by pre-train efficacy. Compare zero with 200 nM. Separately expose at 50 nM for one day or 240 h, then withdraw and remeasure. The early readout is contact retention, with no explicit cell-death pathway.
- **C3 and C4.** Use 72 h at 50 nM. Compare normalized gain and the mean E rate on the same contact. Then remove the available tau pool from initialization while holding the external stimulus fixed. Reduced mean activity and extrasynaptic calcium here cannot establish rescue of neurons in an animal.
- **C5 and C6.** Compare adjacent outcomes in a shared heterogeneous dendrite after a two-week challenge at 10 nM. Independently compare the integral of extrasynaptic calcium and its ratio to synaptic entry at full versus quarter uptake in the resolved event solver. This tests a spillover mechanism. It does not measure a survival transcription program.
- **C7 and C8.** Compare ATP changes over equal neck-radius increments from 19 to 24 and from 50 to 55 nm at fixed length after exposure at 200 nM. The narrow-to-wide ratio of absolute changes is 6.929. Use brief and prolonged exposures in C2 to score warning, tag, washout and loss. Repeat prolonged exposure with the immune brake. Its ability to stop removal follows from how it changes the drive.
- **C9.** At 20 nM, change the packing factor from 0.7 through 1 to 1.3, leaving nominal Aβ unchanged. Time to removal falls from 380.42 through 250.17 to 204.54 h. Times are capped at 504 h. A packing multiplier is an environmental sensitivity test. It cannot represent the full APOE genotype.
- **C10.** Compare the receptor component with the direct component under the specified pause. Use a separate prolonged challenge with and without clearance for structural protection. A zero score does not require continuous preservation through every interruption or a negative total response throughout the restart window.
- **C11 and C12.** Use a resolved electrical spike and sample slower receptor and tag changes every 0.125 h through 48 h. Compare with time to absorption on the longer challenge. The final row uses the immune and PV ordering at the late trigger and includes a matched sham. This particular ordering is an objective of the search. Other orders, strict tests and variations are additional diagnostics.

### Inverse search and robustness

We evaluated a 357 point grid in ATP diffusivity and tau transfer time, a 768 point Latin hypercube on 13 axes, and 1,248 differential-evolution trials in 16 generations with population 78. The three screens contained 33, 1 and 269 simultaneous passes. They share seeds and selected ancestors. Their pass rates cannot be pooled as an estimate of the prevalence of a mechanism.

For exploration only, clip each row deficit $d_j$ at 10. Let $D$ be the mean squared displacement from the reference in unit-interval coordinates and $m$ the minimum signed C10 margin. Selection minimizes

$$
3\#\{j:d_j>0\}+\max_j d_j+\operatorname{mean}_j d_j
+0.15D-0.08\operatorname{clip}_{[-1,1]}(m/0.005).
$$

A contact that fails the starting-viability check receives a fixed penalty. The [search code](../src/neptune_discovery.py) reflects out-of-range mutations and keeps an accepted trial only if it improves the scalar score. The initial evaluation uses a coarser clock. Of 48 leading settings rerun on the finer benchmark grid, 48 passed. A separate Pareto comparison minimizes the C10 violation and the largest of the other eleven. Both can reach zero simultaneously. This existence witness rules out a positive Pareto barrier **for these objectives in this model**. It does not show that biology obeys every constitutive equation.

For sensitivity we varied all thirteen calibration parameters together by up to 25% around the selected vector. Individual changes are also stored in [the results](../results/sensitivity.json). Additional challenges varied radius, length, alignment, volume and the turnover settings. The first 64 draws received the full electrical tests. Intervals quantify Monte Carlo counting uncertainty under the chosen draw law. They do not measure clinical uncertainty.

| ID | Outcome | Count | Runs | Fraction | Exact 95% MC interval |
| :--- | :--- | ---: | ---: | ---: | ---: |
| C1 | Acute synaptic impairment | 512 | 512 | 100.0% | 99.3% to 100.0% |
| C2 | Washout and loss | 479 | 512 | 93.6% | 91.1% to 95.5% |
| C3 | Weak synapse, active circuit | 399 | 512 | 77.9% | 74.1% to 81.4% |
| C4 | Tau dependence | 488 | 512 | 95.3% | 93.1% to 97.0% |
| C5 | Neighbor divergence | 424 | 512 | 82.8% | 79.3% to 86.0% |
| C6 | Glutamate spillover | 512 | 512 | 100.0% | 99.3% to 100.0% |
| C7 | Energy dependence | 287 | 512 | 56.1% | 51.6% to 60.4% |
| C8 | PS, complement and uptake | 472 | 512 | 92.2% | 89.5% to 94.4% |
| C9 | Lipid environment | 510 | 512 | 99.6% | 98.6% to 100.0% |
| C10 | Pause and restart | 312 | 512 | 60.9% | 56.6% to 65.2% |
| C11 | Time scales | 512 | 512 | 100.0% | 99.3% to 100.0% |
| C12 | Order-sensitive intervention | 71 | 512 | 13.9% | 11.0% to 17.2% |
|  | All twelve jointly | 26 | 512 | 5.1% | 3.3% to 7.4% |
|  | Late trigger reached | 512 | 512 | 100.0% | 99.3% to 100.0% |
|  | Both tag and washout criteria | 472 | 512 | 92.2% | 89.5% to 94.4% |
|  | Radius-only divergence at 7 nM | 105 | 512 | 20.5% | 17.1% to 24.3% |
|  | Weak contact and high E with geometry variation | 400 | 512 | 78.1% | 74.3% to 81.6% |
|  | Survival through the pause readout | 447 | 512 | 87.3% | 84.1% to 90.1% |
|  | Opposite paired-day receptor contrast | 447 | 512 | 87.3% | 84.1% to 90.1% |
|  | Opposite gain on all sampled restart days | 221 | 512 | 43.2% | 38.8% to 47.6% |
|  | Receptor sign with input and geometry variation | 262 | 512 | 51.2% | 46.7% to 55.6% |
|  | Earlier passive commitment in the bisection scan | 512 | 512 | 100.0% | 99.3% to 100.0% |
|  | Immune-first order at exactly 156.5 h | 12 | 512 | 2.3% | 1.2% to 4.1% |
|  | Both orders fail at that time | 300 | 512 | 58.6% | 54.2% to 62.9% |
|  | Both pass at that time | 200 | 512 | 39.1% | 34.8% to 43.4% |
|  | Reverse direction at that time | 0 | 512 | 0.0% | 0.0% to 0.7% |
|  | Immune first and strict recovery at 14 d | 0 | 512 | 0.0% | 0.0% to 0.7% |
|  | Immune first and strict recovery at 28 d | 71 | 512 | 13.9% | 11.0% to 17.2% |
|  | All six post-washout tests | 63 | 64 | 98.4% | 91.6% to 100.0% |
|  | Tagged and all six post-washout tests | 63 | 64 | 98.4% | 91.6% to 100.0% |

The broadest robust finding is coexistence of multiple possible fates. The precise intervention time and the joint benchmark fit are especially sensitive. Numerical refinement, kinetic uncertainty and a different choice of response measure test distinct assumptions.

## The Neptune audit and structural atlas

![Pareto comparison and six conditional implementations](../figures/Fig6_neptune.svg)

### Which assumptions actually fail?

**Passive relaxation alone.** With only symmetric scrambling, $\dot p=k_s(1-2p)\ge0$ below half occupancy. No nonnegative value of this rate can lower an already sub-half outer fraction. From 0.21084, outer PS rose to 0.44953 over a 48 h withdrawal with inward transport disabled. It fell to 0.04143 with transport active. The observed direction in the latter trace requires an asymmetry-generating process, a changing total pool or a different measurement model. Known flippases provide one such process. The in silico ablation also removes their ATP cost.

**Time and history.** A one-valued function of current occupancy has zero enclosed area along an exactly retraced path. Altering its affinity cannot change this identity. A monotone instantaneous input response also cannot reverse the specified ordering at a pair of matched comparisons under the inequalities in [Limits](../formal/Limits.lean). A hidden ligand state, filtering of the observation or internal relaxation can break these restrictions. A positive area by itself cannot localize memory. Likewise, a single reflected progression clock bounded by unit drive cannot reach its unit barrier earlier than the speed bound above. The first-day public result falsifies using that clock from zero as a complete description of disappearance.

**Circuit coupling.** If firing depends monotonically only on a weakening excitatory weight, excitation cannot increase. Tonic excitation and a falling inhibitory brake relax that restriction. With extrasynaptic drive blocked alone, the endpoint rate was 3.095 Hz. With only PV support restored it was 2.529 Hz. With both, it was 2.142 Hz. This tests coupling in one circuit. It does not isolate a unique ion channel.

**Transport and discreteness.** A particular average current cannot determine how many channels open together. For illustration, reinterpret the model's 0.0006946 nS leak at 50 nM as openings of 0.25 nS each, with 0.5 s mean dwell. The expected open count is 0.00278. A stationary Poisson onset calculation gives a probability of 71.6% of **no new opening** in a minute. A uniformly continuous leak loses that variability. Single-channel measurements in [this preparation](https://pmc.ncbi.nlm.nih.gov/articles/PMC5270483/) motivate considering the issue. The dwell and the molecular identity are illustrative.

At fixed driving voltage and the assumed sodium share, immediately pumping the sodium entering during one such opening would require 32,455,847 ATP/s. Diffusion from the clamped parent at zero head ATP could supply at most 1,797,316 ATP/s in this geometry, a ratio of 18.06. This disproves the simultaneous assumptions of fixed current, immediate full restitution and supply by diffusion alone. A finite ionic inventory, voltage change, delayed restoration, local production or different conductance statistics can resolve the apparent deficit. There is no demonstrated violation of conservation by living tissue.

### What qualifies as a missing operator?

We screened four amplitudes of each extension on the reference and ten leading models. We also enumerated all on/off combinations on two anchors, giving 128 evaluations. For binary extensions the complexity score is the sum of squared row residuals capped individually at five before squaring, plus 0.05 per enabled operator. This is a declared simplicity penalty, without a probabilistic coding interpretation. Since the all-off vector attains 0.00 and all terms are nonnegative, every nonempty extension costs strictly more. This is a global certificate for the *minimum operator count under these objectives*. It cannot certify completeness of the mechanism library.

**Tier 3 admissions · 0.** The following are conditional Tier 2 alternatives, grouped as possible roles of known machinery or hypothetical physical organizations. A Hill exponent is insufficient to identify oligomer stoichiometry. A response midpoint is insufficient to identify a binding constant. Without kinetic or structural measurements there is no unique on-rate, off-rate, free energy, copy count, sequence, domain arrangement or atomic model. Each panel specifies the effect that can actually be calculated.

For the three contrasts per panel we freeze the selected vector, begin with a matched reference contact of volume 0.1 µm³, radius 0.05 µm and neck length 0.5 µm, and expose to 50 nM. Only the displayed operator changes between off and full strength. Each difference is an on-minus-off prediction in the indicated units. A matched assay with independently calibrated mapping to that unit and an uncertainty interval excluding the prediction rejects the locked implementation. This would leave other implementations of a related idea open. Search scores use each extension's own best screened setting. The tables use the common anchor to isolate its effect.

### Calcium cooperativity · Tier 2

**Known-family coupling hypothesis.** x = max(hot × (1 + 0.45 b + 0.65 Fyn) − 0.10, 0) µM. Replace x²/(0.41² + x²) by x⁴/(0.41⁴ + x⁴).

**Physical interpretation.** The assumed midpoint is 0.41 µM above the offset. The power changes from 2 to 4. Neither value measures calcium affinity, subunit count or the number of EF hands. Passive scrambling conserves total PS. Gradient restoration is paid by the separate inward pump.

**Location and possible organization.** Head membrane next to a spine-apparatus release domain. A cytosolic calcium-sensitive interface beside an ER release site and a plasma-membrane lipid conduit. A cooperative cluster and a multistate single conduit could give the same response.

**Known machinery to investigate first.** ANO3 with ITPR1 is provisional. ANO6/TMEM16F supports bidirectional transport in other systems. XKR8 is a separate apoptotic route. None establishes a fourth-power neuronal response.

**Necessity test.** 40 of 44 coarse settings passed. At the selected extension setting, 12 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Calcium and leaflet imaging | 2 | `scramble` (per hour) | 0.139297 | 0.166125 | +0.0268279 |
| Calibrated PS accessibility | 24 | `outer` (fraction) | 0.210839 | 0.232443 | +0.0216043 |
| Serial contact imaging | 72 | `progress` (fraction) | 0.294162 | 0.336073 | +0.0419102 |

### Curvature-sensitive scrambling · Tier 2

**Hypothetical membrane organization.** Multiply the symmetric exchange rate by exp(1000 b/r²) with r in nm and b the dimensionless membrane load.

**Physical interpretation.** The dimensionless coefficient comes from the cylindrical bending energy κA/(2 kBT r²). Its positive coupling to scrambling is hypothetical. No ligand binding site is implied. Both directions are multiplied together. There is no inward work supplied by changing the symmetric rate.

**Location and possible organization.** Membrane on the neck and its transition into the head. Curvature here is represented by 1/r. A curved lipid patch can bias a membrane-associated gate. The sketch assumes a 100 nm² responsive patch and a 20 kBT bending modulus. A force-sensitive channel is an alternative realization.

**Known machinery to investigate first.** PIEZO1 and TMEM16F provide a comparator in other preparations. Their specific role at this spine is undetermined. Lipid packing alone could also change the effective rate.

**Necessity test.** 19 of 44 coarse settings passed. At the selected extension setting, 12 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Geometry-resolved scrambling | 2 | `scramble` (per hour) | 0.139297 | 0.173961 | +0.0346639 |
| Lipid accessibility at matched calcium | 24 | `outer` (fraction) | 0.210839 | 0.238332 | +0.0274934 |
| Tag and shield imaging | 72 | `drive` (signed score) | 0.294644 | 0.337329 | +0.0426845 |

### Restricted neck mobility · Tier 2

**Hypothetical mesoscale diffusion barrier.** D_eff = D/(1 + 8 b). ATP and ADP counterexchange remains passive.

**Physical interpretation.** The assumed transport ratio is 1/9 at saturated load. Reduced free diffusivity or a narrower unobstructed neck produce the same equilibrium deficit. The restriction creates no energy. Predicted exchange time grows with the same factor that reduces passive flux.

**Location and possible organization.** Cytosolic cross section of the neck, not a proposed membrane pore. A partially obstructed aqueous aperture or a reversible mesh at the neck could reduce mobile cross section. A membrane-only ring is insufficient to imply reduced soluble ATP permeability.

**Known machinery to investigate first.** Septin 7 assemblies alter membrane diffusion. The missing measurement is soluble nucleotide conductance with geometry and consumption held fixed.

**Necessity test.** 0 of 44 coarse settings passed. At the selected extension setting, 11 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Photoactivation with a calibrated small-solute tracer | 2 | `exchangeRate` (per second) | 14.9226 | 2.74088 | -12.1817 |
| Ratiometric local ATP measurement | 24 | `atp` (mM) | 1.87635 | 1.37858 | -0.497767 |
| Leaflet accessibility after matched challenge | 72 | `outer` (fraction) | 0.221744 | 0.232678 | +0.0109342 |

### Delayed recognition checkpoint · Tier 2

**Hypothetical assembly of known recognition activities.** dQ/dt = [c A/(A+0.21) × (1−Q) − (1−c)Q]/24 per hour. Use Q instead of c for the complement contribution.

**Physical interpretation.** A is ATP in mM. c is tag occupancy. The forward and reverse time constants vary with c. One hundred available sites is an illustrative cost calculation. One ATP per forward event is charged to the head as a deliberately explicit test. This is a one-step delay, without a claim of error-correcting kinetic proofreading.

**Location and possible organization.** Juxtaposed tagged membrane and a surveying process. Reversible occupied sites at the neuron–phagocyte interface and an ATP-coupled state transition. The motor or kinase fold, binding surface, clustering and stoichiometry remain unresolved.

**Known machinery to investigate first.** C1q/C3–CR3, TREM2/DAP12 and CD47–SIRPα are candidate recognition pathways. A distinct proofreading molecule is unnecessary. The location of its ATP supply would need independent measurement.

**Necessity test.** 0 of 44 coarse settings passed. At the selected extension setting, 11 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Tag occupancy and recognition timing | 12 | `drive` (signed score) | 0.0748124 | -0.0721858 | -0.146998 |
| Time-resolved membrane coverage | 48 | `progress` (fraction) | 0.153381 | 0.0409516 | -0.112429 |
| Ultrastructural staging of contact progression | 96 | `progress` (fraction) | 0.445759 | 0.263663 | -0.182096 |

### Local oxidative support · Tier 2

**Known organelle-contact coupling hypothesis.** Multiply available oxidative supply capacity by 1 + b. Glycolytic supply and the shaft boundary remain unchanged.

**Physical interpretation.** The additional oxidative capacity is limited by ADP, polarization and the external substrate supply. A tether length or coupling affinity cannot be inferred from that multiplier. Additional ATP is synthesized from ADP with explicit supply in the ledger. Fuel and oxygen are external reservoirs.

**Location and possible organization.** Adjacent parent-shaft ER and mitochondrial membranes. A contact between dendritic ER and a nearby mitochondrion could organize calcium transfer or ATP delivery. This term does not place a mitochondrion inside every head.

**Known machinery to investigate first.** VDAC1, GRP75, IP3R, PDZD8 and sigma-1 receptor motivate contact-dependent coupling. Direct ATP tunneling across the spine neck is unestablished.

**Necessity test.** 39 of 44 coarse settings passed. At the selected extension setting, 12 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Local energy turnover under matched load | 2 | `ATPmade` (mM/s) | 0.595916 | 0.846633 | +0.250717 |
| Independent ATP and ADP sensing | 24 | `atp` (mM) | 1.87635 | 1.89145 | +0.0151099 |
| ATP-dependent inward transport | 72 | `flipDrive` (fraction) | 0.734159 | 0.735148 | +0.000989158 |

### Nanocolumn displacement · Tier 2

**Known alignment mechanism with hypothetical load dependence.** Shift the lateral offset d by 100 b nm. Multiply aligned conductance by exp(−(d+100 b)²/(2×115²)) relative to the reference offset.

**Physical interpretation.** The spread is an effective length scale. Neither a bending stiffness nor a specific molecular architecture is identified. The prescribed displacement redistributes effective drive. No new glutamate or receptors are created. Mechanical work is external to this geometry approximation.

**Location and possible organization.** Lateral offset across the cleft. The width of the cleft stays fixed. Displacement between presynaptic release sites and postsynaptic receptor-rich regions. Alternative realizations include altered anchoring or a change in receptor cluster size.

**Known machinery to investigate first.** PSD-95, SynGAP, Homer and Shank are plausible organizers. Alignment alone does not establish a new trans-synaptic linker.

**Necessity test.** 40 of 44 coarse settings passed. At the selected extension setting, 12 of twelve tests passed. Removing only this term left 12 passing.

| Independent contrast | Hour | Readout (unit) | Off | On | On − off |
| :--- | ---: | :--- | ---: | ---: | ---: |
| Two-color nanocolumn localization | 2 | `alignment` (relative coupling) | 1 | 0.768191 | -0.231809 |
| Standardized evoked AMPAR charge | 24 | `viability` (normalized response) | 0.262183 | 0.204491 | -0.0576918 |
| Synaptic calcium mapping | 72 | `synSignal` (relative calcium contribution) | 0.774589 | 0.604633 | -0.169956 |

### Evidence triage

The [biology ledger](BIOLOGICAL_SOURCES.md) and [physical ledger](PHYSICAL_SOURCES.md) distinguish the source preparation and level of support. The comparisons below identify what would have to be measured before a more specific assignment.

- **Recognition and lipid transport.** [Purified ATP11A/C–CDC50A complexes](https://pmc.ncbi.nlm.nih.gov/articles/PMC6050252/) support inward transport. The [ANO3–ITPR1 report](https://pubmed.ncbi.nlm.nih.gov/42427633/) is provisional. A [PIEZO1 and TMEM16F example](https://pmc.ncbi.nlm.nih.gov/articles/PMC10862370/) motivates mechanosensitivity outside this preparation. [TREM2 and synapse uptake](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) and the [CD47/SIRPα brake](https://pmc.ncbi.nlm.nih.gov/articles/PMC7453839/) motivate competing recognition. None supplies the particular weights in our progression equation. Other PS receptors, including GPR56, would need receptor-specific evidence in this preparation.
- **Transport and organization.** [Septin-associated restrictions](https://pmc.ncbi.nlm.nih.gov/articles/PMC4262254/) concern membrane mobility. The crucial unmeasured property is permeability to soluble ATP under controlled geometry and demand. [ER–mitochondrial coupling](https://pmc.ncbi.nlm.nih.gov/articles/PMC2064700/) provides a candidate route for calcium-sensitive oxidative support. It does not establish a conduit across the spine neck.
- **Amyloid reception and circuit effects.** Candidate receptor-level routes include PrPᶜ, mGluR5, LilrB2 and STEP/PTPN5 signaling. The effective occupancy variable combines pathways the present benchmarks cannot individually identify. Selective changes in Fyn coupling, Nav1.1 support and EAAT2 uptake enter at different points. The resulting electrical and clearance observables would have to be calibrated separately.

The catalog and test values are machine-readable in the [structural atlas](../results/theoretical_atlas.json). There is no proteome-wide sequence search or claim of a newly discovered gene.

## Numerical audit and formal scope

The main physics checks returned a largest absolute accounting residual of 6.4574e-11. A second implementation of the ledgers reported 5.9117e-11. Each balance is tested against 1e-10 in its own declared units. A maximum over different ledgers is a software acceptance statistic. It has no single physical unit. The independent dimensional calculation verified 19 identities and 3 geometries. Additional off-trajectory point tests covered 96 states. The bath discrepancy was 3.14e-13 nM. These checks cover stated inventories, with explicit sources, sinks and reservoirs. They are insufficient to establish conservation of every unmodeled molecular species.

We compared BDF and Radau at multiple tolerances and step caps. The largest voltage difference from the finer Radau reference was 2.866e-06 mV and the largest calcium concentration difference was 3.816e-07 µM. Independent recomputation of 84 transfer values gave a maximum relative difference of 6.38e-10. Numerical trajectory errors and conservation residuals measure different things.

In the no-insult tests, strong and weak induction gave response ratios 1.23480 and 0.94129 at half an hour. At 96 h they were 0.999986 and 0.999995. The maximum unchallenged drift in the heterogeneous ensemble was 0.000204729, with 0 removals. Recovery in this model includes decay of induced plasticity. The model cannot infer the long-term storage of a memory.

The standalone document executes translated scalar kernels in the browser. The browser audit exercised 9 presets, 8 widths, 20 native endpoint comparisons, 18 additional paired comparisons and 10 resolved electrical probes. The largest absolute endpoint discrepancies were 1.74e-10 and 1.11e-16 across the two comparisons. The maximum difference in the magnified head voltage from a native probe was 0.01346 mV. Molecular positions, colors and tissue outlines are explanatory drawings driven by modeled states. They do not reconstruct an image of a living preparation.

### Formal theorem ledger

Lean 4.36.0 checked **126 theorems**. Every source imports only Std. The [audit](../audit/lean.py) compiles with warnings treated as errors and inspects the dependencies of every declaration. It detected 0 placeholders and 0 additional axioms. Standard logical dependencies are listed [per theorem](../results/lean.json).

**[Balances.lean](../formal/Balances.lean)** · 15 theorems. Transfers, reservoirs, pump and cable signs at an accounting step.

`receptor_conservation`, `receptor_split_step`, `receptor_nonnegative`, `ps_conservation`, `phosphatidylserine_trace`, `actin_and_condensate`, `tau_conservation`, `glutamate_balance`, `calcium_inventory`, `adenylate_and_creatine`, `ion_cycle_accounting`, `complete_charge_balance`, `cable_balance`, `capacitor_step`, `external_bath_balance`.

**[Barrier.lean](../formal/Barrier.lean)** · 31 theorems. Signed walks with reflection and absorption, both threshold directions and the endpoint formula.

`step_bounds`, `run_bounds`, `run_append`, `absorbed`, `irreversible`, `ordered_initial_states`, `extrema_order`, `prefix_witness`, `interval_witness`, `passage_iff`, `scan_peak_from`, `scan_draw_from`, `scan_extrema`, `boundary_bounds`, `absorption_iff`, `survival_iff`, `forward_threshold`, `boundary_unique`, `all_lost_iff_interval`, `cancellation_counterexample`, `retreat`, `repeated_retreat`, `recovery_basin_iff`, `bounded_extrema`, `no_loss_below_budget`, `day_one_limit`, `reflected_endpoint_from`, `terminal_progress`, `permanent_loss_iff`, `mixed_fates_iff`, `longer_horizon`.

**[Discrimination.lean](../formal/Discrimination.lean)** · 4 theorems. Observation intervals, necessary and sufficient separation, postprocessing limits and sign margins.

`common_panel_iff`, `robust_test_iff`, `postprocessing_limit`, `reset_stability`.

**[Limits.lean](../formal/Limits.lean)** · 13 theorems. Retraced loops, monotone responses, passive lipid exchange, E/I and energy restrictions.

`edge_reverses`, `path_split`, `direct_zero_area`, `shared_input_single_value`, `lag_witness`, `no_reverse_on_ordered_exposure`, `passive_cannot_clear`, `inward_recovery_iff`, `instantaneous_threshold_forgets_duration`, `ei_monotone_no_paradox`, `energetic_root_unique`, `equal_gradient_not_unique`, `open_pore_energy_bound`.

**[PulseOrder.lean](../formal/PulseOrder.lean)** · 10 theorems. Removing gaps orders residual burdens for any number of pools. Exact observation bounds, a common wash and the role of initial order.

`no_gaps`, `pack_order`, `common_wash`, `matched_duration`, `pool_order`, `gain_order`, `error_bound`, `error_bound_sharp`, `no_improvement`, `initial_order_matters`.

**[Readout.lean](../formal/Readout.lean)** · 9 theorems. Equal-input error bound, ordered interval, functional cutoff and partial identification of recovery.

`single_input_bound`, `single_input_iff`, `near_match_bound`, `hidden_occupancy_witness`, `functional_cutoff`, `ordered_interval`, `interval_exists`, `sharp_structural_bound`, `public_ambiguity`.

**[Rescue.lean](../formal/Rescue.lean)** · 13 theorems. Fixed basins, sustained retreat and a robust noncommuting witness on scaled progress.

`absorbing`, `fixed_iff`, `absorbed_every_time`, `recoverable_path`, `recovery_iff`, `two_basins`, `down_cannot_restore_removed`, `up_cannot_restore_removed`, `late_basin`, `robust_reversal`, `concrete_witness`, `noncommuting_actions`, `no_barrier_commutation`.

**[Residual.lean](../formal/Residual.lean)** · 10 theorems. Exact feasibility of constant and declining capacity through interval observations, algebraic error margins and comparator sign.

`prefix_bound`, `tight_at`, `decreases`, `persistent_iff`, `constant_iff`, `recovery_required`, `paired_identity`, `paired_certificate`, `unmeasured_certificate`, `reference_sign`.

**[Return.lean](../formal/Return.lean)** · 11 theorems. Ordered, bracketed and equal-input returns with measurement error, plus failures when the acute input is underspecified.

`same_input`, `ordered_input`, `bracket`, `error_order`, `robust_rejection`, `whole_return`, `endpoints_alone_insufficient`, `hidden_input_witness`, `same_window`, `history_obstruction`, `fading_obstruction`.

**[Transport.lean](../formal/Transport.lean)** · 10 theorems. Passive flow signs, equivalent channel splits, source–sink ambiguity and logical necessity.

`conserved_for_any_sign`, `swap_is_negative`, `inflow`, `outflow`, `zero_only_when_equal`, `balanced_uphill_counterexample`, `indistinguishable_channel_splits`, `same_mean_different_stoichiometry`, `local_demand_ambiguous`, `missing_operator_not_required`.

These are exact statements about abstract transfers, order, scaled integers and the declared hypotheses. They do not formally certify floating-point C, the adaptive integrators, the browser translation, a continuous phase transition, a biological rate constant or a particular causal mechanism. In particular, two basins under an absorbing rule do not imply two stable ATP concentrations. The explicit proof of order dependence is a reduced example. The numerical schedule experiment provides the link to the larger system.

### Adversarial reproducibility

The [independent verifier](../audit/independent_verify.py) checks raw event balances, dimensions, solver refinements, signed thresholds, Monte Carlo masks, order reversals and the strict challenge outputs. It reconstructs the alternate-state attribution and rescoring, repeats the time brackets and examines the matched pairs and held-out predictions. It runs separate calculations against the same physical kernels. A shared error in the scientific assumptions can survive all these tests. The manuscript, guide, equation supplement and four additional quantitative supplements are generated from templates. Their result spans are recorded in [the claim ledger](../results/claims.json). The offline verification uses saved public aggregates. The optional public check recomputes them from the original tables in memory.

## Discussion and experimental priorities

The central distinction is between **what is still present, what can currently transmit and what can recover its old behavior**. A lipid or complement finding supplies evidence about one layer of this sequence. A retained spine may remain weak. A recovered average can conceal replacement. A larger mean population rate can coexist with poor transmission but says little about what a specific synapse encodes.

1. **Track identity and function together.** Establish the presynaptic partner and baseline response of each contact. Follow the PS probe, complement, local calcium and structural fate through stress and washout. Rechallenge the identified survivor with a comparable input. Retain the failures and disappearances in the original denominator. A repeated functional equivalence analysis needs a biologically justified tolerance and measurement-repeatability estimates. Our six modeled quantities give an illustrative panel. A biological equivalence margin remains to be calibrated.
2. **Distinguish binding lag from intracellular memory.** Measure local bound species and free stimulus separately on the way out and back. A reproducible difference at matched occupancy exceeding combined observation and matching error falsifies the specified occupancy-only response. Repeating the test with a slower input probes the scaffold hypothesis. The same control and measurement schedule should be used across both protocols. A negative lag contrast alone cannot identify its molecular location.
3. **Challenge the clock before naming a checkpoint.** Quantify background disappearance, initial injury, observation failure, reappearance and partial engulfment. [Regrowth after amyloid clearance in a mouse preparation](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/) cautions against an absorbing interpretation of all structural changes. A validated return of the original connection after complete removal would require a model with a richer identity rule.
4. **Test order at matched initial state.** Compare both action orders, equal-duration sham and the individual actions. Measure contact retention and later function at more than one horizon. Crossing the stage threshold was more predictive of an ordering advantage than using a shared clock in the synthetic sweep. A reversed ordering in an appropriately matched experiment would reject the particular modeled competition.
5. **Measure energy supply as well as concentration.** Combine local ATP and shaft measurements with neck geometry, effective exchange and estimates of consumption. Pair bulk calcium with local influx timing. A reproducible super-diffusive flux claim would require exclusion of changes in geometry, local generation and buffering before a new transport complex could be inferred.

The model is deliberately small. The selected vector is a witness to joint feasibility under operational criteria. It omits synthesis and degradation of many pools, detailed inflammatory feedback, age and cell-type diversity, spontaneous turnover, stochastic channel openings, continuous reconnection and the biological conversion from soluble preparation to individual oligomer species. Hidden compartments and assay nonlinearities could introduce other memories. The public observations and computer interventions alone do not decide whether a specific tagged human synapse will recover.

## State and input dictionary

The tables show code names and units. A value before warm-up may differ from the equilibrated baseline. All externally supplied boundary values and initial normalized pools are modeling choices. Electrical inputs are refreshed when a slow state is rechallenged. See [the complete equations](MODEL_EQUATIONS.md), the [calibration bounds](BOUNDS.md) and [the source implementation](../src/schema.py).

### Spine geometry

| Unit | Field and initial value |
| :--- | :--- |
| µm | `radius` = 0.05, `length` = 0.5, `align` = 0.035 |
| µm³ | `volume` = 0.1 |
| dimensionless | `capacity` = 1, `defense` = 1, `crowding` = 1 |

### External controls

| Unit | Field and initial value |
| :--- | :--- |
| nM | `abeta` = 0 |
| dimensionless | `clearance` = 0, `energy` = 0, `blockScr` = 0, `boostFlip` = 0, `brakePV` = 0 |
| dimensionless | `blockX` = 0, `uncouple` = 0, `immune` = 0, `tauSupply` = 1, `packing` = 1 |
| dimensionless | `reserve` = 1, `gaba` = 1, `uptake` = 1, `baselineStimulation` = 1, `duty` = 0.03 |
| Hz | `induce` = 0 |
| mM | `shaft` = 2 |

### Slow states before warm-up

| Unit | Field and initial value |
| :--- | :--- |
| dimensionless | `occ` = 0, `glia` = 1, `tauBound` = 1, `tauP` = 0, `tauD` = 0 |
| dimensionless | `kinase` = 0, `phosphatase` = 0, `syn` = 0.6, `extra` = 0.25, `endo` = 0.15 |
| dimensionless | `inner` = 0.99, `outer` = 0.01, `actin` = 1, `monomer` = 0, `psd` = 1 |
| dimensionless | `scaffold` = 0, `mito` = 1, `pore` = 0, `ros` = 0.01, `comp` = 0 |
| dimensionless | `shield` = 0, `progress` = 0, `lost` = 0, `pvSupport` = 1, `checkpoint` = 0 |
| dimensionless | `eGain` = 1, `inhibitory` = 1, `plasticity` = 0, `synSignal` = 0, `extSignal` = 0 |
| dimensionless | `toxin` = 0, `fyn` = 0, `pump` = 0, `flipDrive` = 0, `stress` = 0 |
| dimensionless | `drive` = 0, `viability` = 1, `locked` = 1, `direct` = 1, `alignment` = 1 |
| mV | `psi` = 145 |
| mM | `atp` = 2, `adp` = 1, `pcr` = 4, `cr` = 1 |
| µM | `ca` = 0.07, `hot` = 0.07 |
| Hz | `eRate` = 0, `iRate` = 0, `release` = 0 |
| mM/s | `ATPneck` = 0, `ATPmade` = 0, `ATPna` = 0, `ATPca` = 0, `ATPact` = 0 |
| mM/s | `ATPlipid` = 0, `ATPproof` = 0, `ATPdemand` = 0, `balance` = 0 |
| 1/h | `scramble` = 0, `flipRate` = 0 |
| 1/s | `exchangeRate` = 0 |
| h | `time` = 0, `death` = -1 |

### Fast drive before projection

| Unit | Field and initial value |
| :--- | :--- |
| µm | `radius` = 0.05, `length` = 0.5, `align` = 0.035 |
| µm³ | `volume` = 0.1, `cleft` = 0.004, `annulus` = 0.03 |
| µm²/s | `diff` = 100 |
| Ω m | `rho` = 1.5 |
| mM | `shaft` = 2 |
| dimensionless | `load` = 0, `receptor` = 1, `psd` = 1, `sensitization` = 1, `glia` = 1 |
| dimensionless | `pv` = 1, `mitochondria` = 1, `ip3` = 0.25 |
| pA/pF | `pulse` = 0, `stimPV` = 0 |
| mM/s | `actinCost` = 0.1, `flipCost` = 0.001 |
| nS/µm² | `pore` = 0.0012 |

### Fast initial state

| Unit | Field and initial value |
| :--- | :--- |
| mV | `vh` = -65, `vd` = -65, `vp` = -65, `psi` = 145 |
| dimensionless | `md` = 0.05293249, `hd` = 0.59612075, `nd` = 0.31767691, `mp` = 0.05293249, `hp` = 0.59612075 |
| dimensionless | `np` = 0.31767691, `opA` = 0, `opN` = 0, `opX` = 0, `inhib` = 0 |
| dimensionless | `excite` = 0, `ros` = 0.02 |
| µM µm³ | `glu` = 4.9816172, `ann` = 0, `cleared` = 0, `astroHydro` = 0, `astroNa` = 0 |
| µM µm³ | `caBath` = 0, `caShaft` = 0, `naNet` = 0, `kNet` = 0, `clNet` = 0 |
| µM µm³ | `hNet` = 0, `naNeck` = 0, `caNMDA` = 0, `caExtra` = 0, `caVGCC` = 0 |
| µM µm³ | `caPore` = 0 |
| µM | `nano` = 0.07, `bulk` = 0.07, `er` = 220, `mam` = 0.07, `matrix` = 0.15 |
| mM | `atp` = 2, `adp` = 1, `pcr` = 4, `cr` = 1, `na` = 12 |
| mM | `hydro` = 0, `synth` = 0, `exchange` = 0, `ck` = 0 |
| fC | `qhead` = 0, `qdend` = 0, `qpv` = 0, `qneck` = 0, `qAMPA` = 0 |
| fC | `qNMDA` = 0, `qExtra` = 0, `qVGCC` = 0, `qPore` = 0, `qGABA` = 0 |
| fC | `qNaA` = 0, `qNaN` = 0, `qNaX` = 0 |

### Integrated electrical transfer to the slow model

| Unit | Field |
| :--- | :--- |
| fC | `ampa`, `nmda`, `extra`, `naA`, `naN` |
| fC | `naX`, `probe` |
| µM µm³ | `caN`, `caX`, `caV` |
| µM ms | `peakArea` |
| dimensionless | `coupling` |

## References and supporting records

Primary links appear beside the relevant claims. The [physical source ledger](PHYSICAL_SOURCES.md) records preparations, quantities, units and transfer limitations. The [biological source ledger](BIOLOGICAL_SOURCES.md) records experimental anchors and contradictory evidence for each objective. The [mouse-level analysis](PUBLIC_HOLDOUT.md) gives endpoint definitions, source tables and validation splits. [Reproduction and file integrity](../README.md) describes the independent checks and distribution.

