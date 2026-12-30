# Proposed same-contact experiment

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** This is a falsifiable design for a research culture system. Actual timing, sensor calibration, attainable perturbations, biological effect sizes and donor variance require pilot measurements. No biological experiment was run. A positive result could establish recovery over the measured follow-up. A failed response through 48 h cannot prove permanent death.

## Primary question

Among identifiable spines that were responsive before an insult, remain physically present, expose PS and have lost much of their original response, does the combination increase the fraction with a durable, quiet response compared with the same insult and a matched vehicle? Each original contact is the unit of observation. Each independent donor is the unit of comparison.

**Budget after the four-resolution check.** Use 22 independent donor-derived cultures, each split into two independently handled wells, with four eligible tagged spines per well. That gives 44 wells, 88 treated and 88 control contacts. Blind the observer. Randomize the two well assignments within each donor after eligibility. Draw four contacts per well without looking at future outcomes, preferably on different neurons. Do not replace losses. Screen more than 176 initially. The simulation conditions on enrollment and does not estimate the screening yield. Sister membranes and technical repeats are additional resources outside the 176.

| Hour relative to exposure | Action and records |
|---|---|
| −4 | Register dendrite, spine head and original apposed bouton in 3D. Save positional fiducials, morphology, local calcium, energy proxy, reference fluorescence, evoked amplitude and spontaneous events. Establish a responsive baseline. |
| 0 | Begin the matched challenge in both prospective arms. Preserve untreated sentinel wells and concurrent optical controls. |
| 5 | Verify the same contact remains intact, corrected surface PS ≥0.10 and evoked score <0.35 on a calibrated 0–1 scale with baseline near 1. Randomize only after that loss. Begin clearance, electrical calming and outward-path modulation in the active arm, with matched handling in the control arm. |
| 5–32 | Track identity and local activity, monitor the circuit for bursts, and measure microglial contact and internalized synaptic cargo separately. Check target engagement and the expected direction of lipid transport. Record the 24 h snapshot for a blinded comparison. |
| 16 | In matched sister membranes under common calcium and energy conditions, estimate net lipid movement at two different starting fractions, plus an energy challenge. Include vehicle and residual-leak controls. |
| 32 | End challenge and interventions in both arms. Verify removal and reversal of acute electrical suppression. Test free probe washout against a matched non-synaptic reference. |
| 40 and 48 | Require the identity and the decision rule below at **both** visits. Use the original bouton as well as a local postsynaptic challenge. Track continuing disappearance separately. |
| 56 and 72 | Optional persistence and delayed-failure checks. A later relapsing contact cannot be called a lasting repair over that longer horizon. These checks are outside the early power calculation. |

If the 5 h eligibility criteria are absent, do not move the time or change the thresholds silently. First establish the actual time distribution in a blinded pilot and rerun the design. The original simulated comparison used 8 h enrollment with later checks at 48 and 56 h. That version allowed an earlier network excursion.

## What to measure at each registered site

- **Transmission and partner.** Preserve an identity log with continuous structural tracking, a presynaptic marker, a postsynaptic marker and the original axon’s position. Verify a response to selectively stimulating the original presynaptic input using an independent local readout. Pair with two-photon glutamate uncaging at the registered spine and a time-locked postsynaptic recording. Uncaging tests postsynaptic competence. It bypasses release and cannot establish transmission by the original bouton on its own. If the partner changes, identity is uncertain, or the two tests disagree, record the reason and abstain. Phototoxicity and repeated-stimulation plasticity require sham and sparsely sampled controls.
- **Timing and bursts.** Record spontaneous activity before pulses, randomized pulse and no-pulse windows with identical analysis, and a nearby dendritic reference. In the model each visit summarizes 12 pulse windows, 12 shams and spontaneous counts over 40 normalized exposure units. Subtract the mean matched-window artifact from the raw response. Measure AMPA and NMDA components independently in validation recordings. The synthetic evoked score compresses these into one response. Whole-cell miniature events alone cannot identify the responding spine.
- **Lipid and energy.** Measure a calibrated low-occupancy, reversible PS channel, its decay after removal, and an adjacent non-synaptic membrane channel exposed to the same probe history. Validate gain and lag against a known target and confirm probe-free uptake in sister wells. Subtraction only cancels matched additive background. Slow occupancy can alter recognition itself. Record ATP or a local energy indicator, calcium, focus, bleaching and tissue viability.
- **Engulfment.** Distinguish approach from internalization and disappearance from loss of focus. Compare true uptake with and without the probe, complement state and receptor engagement. Retain the original enrollment count. A change in the number of structures alone does not establish rescue.
- **Pathway controls.** Validate time to onset and reversal independently for each perturbation. An ordinary persistent knockdown cannot simply be washed off at hour 32. The study assumes reversible effective modulation, with no specified drug, dose or validated reagent. If only persistent knockdown is available, treat it as a different arm and test residual effects. A combination versus vehicle identifies the package effect. To identify necessity of the ANO3 component, include clearance plus calming alone and branch-specific rescue controls in a separately powered factorial comparison. No cost or power for those extra arms is included here.

## Locked classification in the simulated experiment

At both visits measure net evoked score E, spontaneous score H and corrected PS = probe − matched reference. All cutoffs are assumed normalized values. A condition at equality fails a strict inequality.

| Call | Both visits must show |
|---|---|
| Quiet recovery | E > 0.53, H < 0.32 and PS < 0.10 |
| Hyperactive survival | E < 0.40 and H > 0.54 |
| Silent structure | E < 0.24 and H < 0.32 |
| Inconclusive | Lost or ambiguous identity, mixed visit labels, missing evidence or a value in a gap |

The simulation assumes an intact tracked identity until loss and a common calibrated response channel. It does not simulate an additional presynaptic mismatch error or repeated patch success. A real assay requires those validity checks before carrying the power calculation across. Replaced and vanished contacts contribute zero to the fraction recovered. Report all four categories and causes of losses by donor. A silent type reflects sustained dysfunction within the observation period. The type labels are assigned in advance only in synthetic data.

For each donor compare the numbers of quiet recoveries among four originally enrolled contacts in each arm. Use a predeclared one-sided paired exact sign test on non-ties. If x of n non-tied donors favor intervention, p is the fair-coin upper tail from x through n. Require p ≤ 0.05. Also require each fate in at least two distinct treated donors and a definite mechanism call. In simulation an issued decision fails if **any** treated-site label is wrong or if the mechanism is wrong. Unissued decisions count as failed trials. A real observer cannot see latent truth, so the zero-error scoring criterion is evaluable only in simulation. The [14-donor pilot null diagnostic](results/null.csv) pairs exchangeable active-arm draws under equal response distributions. It checks the sign test alone.

## How to distinguish the two transport routes

Use two calibrated starting fractions x₁=0.05 and x₂=0.30 with the same effective surface abundance, free calcium, energy, temperature and residual leak. Obtain initial net slopes v₁ and v₂ in equivalent sister preparations, before either starting fraction changes appreciably. A single spine cannot start at both fractions simultaneously. Include an independent check with half the effective inward capacity at x₂. The idealized test uses four technical reads averaged per channel in each donor. Realizing a controlled two-fraction preparation and calibrating half capacity are experimental dependencies.

Compute λ=(v₁−v₂)/(x₂−x₁), k=v₁+λx₁, f=λ−2k and z=(v₃−v₂)/0.15. Average each estimate across donors. The assumed outward model has (k,f)=(0.020,0.120) per hour and the inward model has (0.040,0.240). They share equilibrium PS=0.125. Call reduced scrambling if k<0.027 and both f,z<0.165. Call increased inward return if k>0.033 and both f,z>0.195. Otherwise abstain. The two-template test assumes the effective intervention in sister membranes tracks the route acting in the imaged sites.

The slopes identify **total** scrambling and inward return in this model. An unknown XKR8-like leak is inseparable from another outward contribution. Include leak markers and independent perturbation controls, an ANO6 comparator and tests of ATP11 dependence. A rate classification cannot identify a protein by itself.

## Decisions after a pilot

Re-estimate culture clustering, eligibility yield, same-partner verification, probe mismatch, technical noise, actual intervention kinetics and the three response frequencies. Rerun the simulation with those measurements before fixing the number of donors. The proposed 176 does not cover calibration wells, pilot attrition, failed enrollment, an ANO3-specific causal contrast or human translation. If the prevalence of a required fate approaches zero, no fixed sample size can guarantee its detection.
