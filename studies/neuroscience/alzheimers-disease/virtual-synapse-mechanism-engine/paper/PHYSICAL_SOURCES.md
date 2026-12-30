# Physical scales and how to use them

The [machine-readable ledger](../src/physical_sources.py) records the source system, quantity, units and limitations for each entry below. These papers studied different preparations. A successful fit to their orders of magnitude would still leave the human response to amyloid unresolved.

**Tier 1** identifies a measured value, conventional transport cycle or known biological observation in its stated setting. **Tier 2** identifies a model result, simulation precedent or provisional interpretation, including proposals motivated by preprints. Any transfer of numbers between preparations is a Tier 2 assumption. This ledger supplies no evidence that a Tier 3 molecule is required.

A single number is a reference point with uncertainty. A displayed interval can describe a sample range, two preparation means or a fit interval. The last column specifies which. Qualitative entries intentionally supply no numerical bound. The source labels link directly to the studies.

## Four checks before assigning a local mechanism

### 1. Put the energy source in the right place

**Tier 1.** A typical hippocampal spine lacks a mitochondrion in its head [P05](https://pmc.ncbi.nlm.nih.gov/articles/PMC2561948/). Even smooth ER occurs in only a subset of small spines [P04](https://pubmed.ncbi.nlm.nih.gov/8987748/). Dendritic mitochondria support nearby plasticity [P56](https://pubmed.ncbi.nlm.nih.gov/30612742/), and the tether PDZD8 can influence transfer of calcium from ER to mitochondria [P07](https://pubmed.ncbi.nlm.nih.gov/29097544/).

**Tier 2.** Interpret a mitochondrial variable attached to a spine as its share of a nearby dendritic supply unless the modeled geometry explicitly contains the organelle. An ER-positive spine and an otherwise similar spine without local ER offer a useful comparison. A contact distance does not fix a calcium flux.

### 2. A durable ATP gap needs a large net sink or weak exchange

**Tier 1.** For a cylindrical path, the well-mixed head approximation to Fick's law is

$$
G = D\pi r^2/L,\qquad V\,dC_h/dt = G(C_s-C_h)-J.
$$

Here $D$ is the effective ATP diffusivity in µm²/s, $r$ and $L$ are neck radius and length in µm, $G$ is transport conductance in µm³/s and $V$ is accessible head volume in µm³. The shaft and head concentrations $C_s,C_h$ are in mM. $J$ is consumption minus production in mM·µm³/s. A unit of mM·µm³ contains 602,214.076 molecules on average, from the [exact SI mole definition](https://physics.nist.gov/cuu/pdf/wallet_2022.pdf).

**Tier 2.** As a separate unit check, assume $V=0.1$, $r=0.05$, $L=0.5$ and $D=100$ in those units. This gives $G=1.571$ µm³/s and a passive exchange time $V/G=63.7$ ms. A sustained 1 mM deficit relative to a fixed shaft requires a net sink of about **946,000 ATP molecules per second**. This follows by setting the derivative to zero. A brief dip during a pulse needs a separate time-dependent calculation.

For a proposed upper bound $J_{max}$ and target steady deficit $\Delta C>0$, any constant source–sink explanation of this kind requires $D\le J_{max}L/(\pi r^2\Delta C)$. A failure of this inequality directs attention to assumed transport, demand, geometry or boundary conditions. It cannot identify a protein. The solution and tagged-nucleotide measurements [P54](https://pubmed.ncbi.nlm.nih.gov/8898871/) and [P55](https://pmc.ncbi.nlm.nih.gov/articles/PMC2584976/) illustrate how much the system matters. Neither measured native ATP mobility through a human spine neck.

### 3. Check how many ions a calcium signal represents

**Tier 1.** A concentration of 1 µM in 1 µm³ corresponds to 602.214076 molecules on average. For a divalent ion the magnitude of the transported charge is twice the [elementary charge](https://physics.nist.gov/cuu/Constants/Value/e.html) per ion. With a linear, rapidly equilibrating buffer of incremental capacity $\kappa$, the change in total calcium is $(1+\kappa)$ times the free change. An empirical buffered diffusivity [P38](https://pubmed.ncbi.nlm.nih.gov/1465619/) can already incorporate the slowing effect of binding.

**Tier 2.** In an illustrative 0.1 µm³ head, 70 nM free calcium corresponds to about four free ions on average. A 1.1 µM free increment with $\kappa=20$ adds about 1,391 total ions, equivalent to 0.446 pA·ms of inward calcium charge if there is no contemporaneous removal or release from stores [P34–P37](https://doi.org/10.1016/S0896-6273(02)00573-1). A continuous concentration here represents an average. Inferring exact timing at a single molecular binding site requires additional assumptions about discreteness and distance from a channel.

### 4. Distinguish loss of electrical response from irreversible disappearance

**Tier 1.** Release sites and receptor clusters align across the cleft [P15](https://pubmed.ncbi.nlm.nih.gov/27462810/). Receptors can [move laterally](https://pmc.ncbi.nlm.nih.gov/articles/PMC2999463/), [enter the membrane](https://pmc.ncbi.nlm.nih.gov/articles/PMC2936631/) or [be internalized](https://pubmed.ncbi.nlm.nih.gov/11100150/). Calcium can influence both [inward phosphatidylserine transport](https://pubmed.ncbi.nlm.nih.gov/26567335/) and [bidirectional scrambling](https://elifesciences.org/articles/44365).

**Tier 2.** A published simulation yielded similar electrical losses after changes in alignment, transmitter content or receptor packing [P16](https://pmc.ncbi.nlm.nih.gov/articles/PMC6070337/). A smaller response by itself therefore cannot identify physical elimination. Likewise, purified ATP11A and ATP11C have different ATP sensitivities [P60–P62](https://doi.org/10.1038/s41598-018-29108-z). Under the simple saturation law $v/V_{max}=c/(K_m+c)$, at $c=0.5$ mM a calculation gives about 71% for ATP11A and 26% for ATP11C. Those are illustrative normalized hydrolysis rates. The endogenous mix of enzymes, local membrane composition and lipid transport per ATP remain open.

**Tier 2.** ANO3 is TMEM16C. The mouse TMEM16F result [P64](https://elifesciences.org/articles/44365) concerns ANO6, a different protein. A provisional ANO3–ITPR1 connection [P65](https://doi.org/10.64898/2026.06.26.734915) is a reason to compare signaling models. Importing the ANO6 calcium affinity as an established ANO3 parameter would conflate the two.

## Source ledger

### Geometry and electrical coupling

| Source | Tier | Quantity | Scale | System and interpretation |
|---|---:|---|---|---|
| [P01 · CA1 ultrastructure and synapse subtypes](https://pmc.ncbi.nlm.nih.gov/articles/PMC2592507/) | 1 | Whole spine volume | 0.006 to 0.322 µm³ | Rat hippocampus, serial electron microscopy. Outer values of selected subgroup ranges. The head alone occupies less volume than the entire protrusion. |
| [P02 · CA1 ultrastructure and synapse subtypes](https://pmc.ncbi.nlm.nih.gov/articles/PMC2592507/) | 1 | Neck length | 78 to 880 nm | Rat hippocampus, serial electron microscopy. Span within one subgroup of 119 spines. Other sampled regions include shorter necks. |
| [P03 · CA1 ultrastructure and synapse subtypes](https://pmc.ncbi.nlm.nih.gov/articles/PMC2592507/) | 1 | Neck diameter | 37 to 558 nm | Rat hippocampus, serial electron microscopy. Range in one group of 198 spines with a central value of 134 nm. Halve the diameter before computing an area. |
| [P04 · Smooth endoplasmic reticulum in CA1](https://pubmed.ncbi.nlm.nih.gov/8987748/) | 1 | ER volume fraction | 2 to 3.5 % | Rat hippocampal spines reconstructed with smooth ER. Smooth ER occupied 0.001–0.022 µm³ in reconstructed examples. Fewer than half of small spines contained it. |
| [P05 · Mitochondria in spine ultrastructure](https://pmc.ncbi.nlm.nih.gov/articles/PMC2561948/) | 1 | Location of mitochondria | — | Hippocampal morphology review. Most ordinary spine heads lack a mitochondrion. Large, complex spines can be exceptions. |
| [P06 · Tethers in ER–mitochondria contacts](https://pmc.ncbi.nlm.nih.gov/articles/PMC2064383/) | 1 | Approximate tether lengths | 10 to 25 nm | Electron tomography of mammalian preparations. Reported smooth and rough ER tether lengths respectively. These give anatomical scales across distinct contacts. |
| [P07 · Dendritic ER–mitochondria transfer](https://pubmed.ncbi.nlm.nih.gov/29097544/) | 1 | PDZD8 coupling | — | Mammalian neurons. PDZD8 supports mitochondrial uptake following synaptically elicited release from ER. These data do not identify an ATP conduit to a spine. |
| [P08 · Cleft ultrastructure](https://pmc.ncbi.nlm.nih.gov/articles/PMC12213663/) | 1 | Synaptic cleft width | 20 nm | Cultured hippocampal neurons, cryo-correlative microscopy. Approximate characteristic width used in synapse identification. |
| [P09 · Specific capacitance in neurons](https://pubmed.ncbi.nlm.nih.gov/10866957/) | 1 | Specific capacitance | 0.9 µF/cm² | Nucleated somatic patches, cortical, hippocampal and spinal neurons. Study estimate across three neuron classes. Spine membrane capacitance would require an area estimate and a transfer assumption. |
| [P10 · Dendritic voltage attenuation](https://pmc.ncbi.nlm.nih.gov/articles/PMC6793161/) | 1 | Intracellular resistivity | 70 to 100 Ω·cm | Neocortical pyramidal neuron recordings and fits. Inferred from morphology and recordings. Regional geometry and intracellular obstructions affect the apparent resistance. |
| [P11 · Spine voltage and electrodiffusion](https://pubmed.ncbi.nlm.nih.gov/29429935/) | 1 | Inferred neck resistance | 100 MΩ | Voltage sensor deconvolution and a spine transport model. Reported central estimate with ±35 MΩ. The study also gives a high-current case in which simple inverse-area scaling changes. |
| [P12 · Passive properties in a CA1 model](https://pmc.ncbi.nlm.nih.gov/articles/PMC4191432/) | 2 | Axial resistivity precedent | 150 Ω·cm | Compartmental model of hippocampal pyramidal cells. Model input used in a CA1 simulation, separate from a direct measurement. |

### Synaptic receptors and excitability

| Source | Tier | Quantity | Scale | System and interpretation |
|---|---:|---|---|---|
| [P13 · Super-resolution maps of AMPA receptors](https://pubmed.ncbi.nlm.nih.gov/23926273/) | 1 | AMPAR cluster diameter | 70 nm | Rat hippocampal neurons. Approximate typical diameter of a nanodomain. |
| [P14 · Super-resolution maps of AMPA receptors](https://pubmed.ncbi.nlm.nih.gov/23926273/) | 1 | AMPARs per nanodomain | 20 receptors | Rat hippocampal neurons. Approximate occupation of one cluster. A synapse can contain several clusters plus receptors outside them. |
| [P15 · Trans-synaptic nanocolumns](https://pubmed.ncbi.nlm.nih.gov/27462810/) | 1 | Pre- and postsynaptic alignment | — | Cultured rat hippocampal neurons. Evoked release is enriched near RIM clusters aligned with postsynaptic receptor and scaffold concentrations. |
| [P16 · Transmission after loss of alignment](https://pmc.ncbi.nlm.nih.gov/articles/PMC6070337/) | 2 | Lateral displacement in a published model | 100 nm | Hippocampal cultures plus receptor simulations. A simulated shift of this size could account for approximately 25% amplitude loss. Changing vesicle content or receptor packing could reproduce the loss. |
| [P17 · AMPAR recruitment under potentiation](https://pmc.ncbi.nlm.nih.gov/articles/PMC2936631/) | 1 | Exocytosis timescale | 1 min | Hippocampal single-spine potentiation. Induced exocytosis rate returned toward baseline within about one minute. Surface receptor persistence is a different observable. |
| [P18 · AMPAR lateral movement and exocytosis](https://pmc.ncbi.nlm.nih.gov/articles/PMC2999463/) | 1 | AMPAR recruitment routes | — | Rat hippocampal slice cultures. Surface receptor capture and exocytic replenishment both contribute to plasticity. |
| [P19 · Spine-restricted CaMKII activation](https://pubmed.ncbi.nlm.nih.gov/19295602/) | 1 | CaMKII activation duration | 1 min | Single-spine potentiation with optical kinase readout. An approximate local activation timescale in that induction paradigm. Long-lived downstream changes can outlast kinase activation. |
| [P20 · Calcineurin-mediated internalization](https://pubmed.ncbi.nlm.nih.gov/11100150/) | 1 | AMPAR endocytosis | — | Hippocampal neurons. NMDAR-driven calcium influx can recruit calcineurin and trigger AMPAR internalization through an LTD-associated pathway. |
| [P21 · Calcineurin and amyloid oligomers](https://pubmed.ncbi.nlm.nih.gov/20032460/) | 1 | AMPAR trafficking vulnerability | — | Neuronal amyloid oligomer exposure model. Supports a calcineurin-linked route to synaptic disruption in the studied preparation. |
| [P22 · Hodgkin–Huxley currents](https://pubmed.ncbi.nlm.nih.gov/12991237/) | 2 | Maximal sodium conductance density | 120 mS/cm² | Classical squid giant axon model. Classical channel-gate precedent. Per-area conversion and cell-specific kinetics matter for any transfer to cortical neurons. |
| [P23 · Hodgkin–Huxley currents](https://pubmed.ncbi.nlm.nih.gov/12991237/) | 2 | Maximal potassium conductance density | 36 mS/cm² | Classical squid giant axon model. Classical conductance model, fitted at squid-axon temperature. |
| [P24 · Hodgkin–Huxley currents](https://pubmed.ncbi.nlm.nih.gov/12991237/) | 2 | Leak conductance density | 0.3 mS/cm² | Classical squid giant axon model. Classical conductance model. The conductance density has to be multiplied by the area of its own compartment. |
| [P25 · Voltage-dependent NMDAR block](https://pubmed.ncbi.nlm.nih.gov/1697902/) | 1 | Magnesium sensitivity | — | Cultured hippocampal neurons. Extracellular Mg²⁺ produces voltage-dependent inhibition. The recorded range of external Mg²⁺ was 1 µM to 10 mM. |
| [P26 · NMDAR voltage gate precedent](https://doi.org/10.1038/s41467-017-00740-z) | 2 | Voltage exponent magnitude | 0.062 mV⁻¹ | Published neuronal simulation at the conventional 1 mM Mg²⁺ reference. Used with the conventional 3.57 mM scale. A voltage in volts would require a rescaled coefficient. |
| [P27 · NMDAR voltage gate precedent](https://doi.org/10.1038/s41467-017-00740-z) | 2 | Mg²⁺ scale | 3.57 mM | Published neuronal simulation at the conventional 1 mM Mg²⁺ reference. Scale in an empirical voltage gate. The voltage reference affects the apparent scale. |
| [P28 · Fractional calcium currents in CA1](https://pubmed.ncbi.nlm.nih.gov/8815209/) | 1 | Dendritic NMDAR calcium current fraction | 10.7 % | Rat hippocampal CA1 pyramidal neurons. Mean with SD 1.96 percentage points in the recording conditions. Calcium current fraction changes with driving forces. |
| [P29 · CaV2.3 in CA1 spines](https://pubmed.ncbi.nlm.nih.gov/17224406/) | 1 | Local VGCC signaling | — | Acute mouse hippocampal slices. Spine channels can recruit inhibitory feedback. A generic inward calcium conductance captures only part of the observed effect. |
| [P30 · GABA current kinetics](https://pubmed.ncbi.nlm.nih.gov/1357584/) | 1 | GABA-A decay constant | 4.2 to 7.2 ms | Hippocampal neuron spontaneous inhibitory currents. Reported range for single-exponential decay. It depends on temperature and membrane voltage. |
| [P31 · Spine model of ER metaplasticity](https://doi.org/10.1113/JP277726) | 2 | AMPA conductance parameter | 0.5 nS | Published model of hippocampal spine and parent dendrite. Model parameter with 0.2 ms rise and 2 ms decay. Peak current depends on the kernel normalization. |
| [P32 · Spine model of ER metaplasticity](https://doi.org/10.1113/JP277726) | 2 | NMDA conductance parameter | 65 pS | Published model of hippocampal spine and parent dendrite. Reported at 0 mV with 5 ms rise and 50 ms decay in the model. The unblocked conductance and voltage-dependent current differ. |
| [P33 · Spine model of ER metaplasticity](https://doi.org/10.1113/JP277726) | 2 | VGCC activation midpoint | -20 mV | Published model of hippocampal spine and parent dendrite. The model used an activation slope of 5 mV, an activation time of 0.08 ms and an inactivation time of 300 ms. |

### Calcium, uptake and pump accounting

| Source | Tier | Quantity | Scale | System and interpretation |
|---|---:|---|---|---|
| [P34 · Life cycle of calcium in spines](https://doi.org/10.1016/S0896-6273(02)00573-1) | 1 | Resting free calcium | 70 nM | Rat CA1 spines after a single action potential. Reported mean ±29 nM in spine heads. The neighboring dendrite measured 65 ±33 nM. |
| [P35 · Life cycle of calcium in spines](https://doi.org/10.1016/S0896-6273(02)00573-1) | 1 | Calcium increment | 0.6 to 8.2 µM | Rat CA1 spines after a single action potential. 95% fit interval around a 1.1 µM estimate extrapolated to zero indicator. This refers to the bulk-head transient. |
| [P36 · Life cycle of calcium in spines](https://doi.org/10.1016/S0896-6273(02)00573-1) | 1 | Calcium decay constant | 12 to 20 ms | Rat CA1 spines after a single action potential. 95% fit interval around a 14 ms estimate in the zero-indicator limit. |
| [P37 · Life cycle of calcium in spines](https://doi.org/10.1016/S0896-6273(02)00573-1) | 1 | Endogenous buffer capacity | 14 to 22 ratio | Rat CA1 spines after a single action potential. Two estimates from inverse-amplitude and decay fits. Corresponding fit intervals were 2–31 and 18–33. |
| [P38 · Effective calcium diffusion](https://pubmed.ncbi.nlm.nih.gov/1465619/) | 1 | Effective calcium diffusivity | 13 to 65 µm²/s | Xenopus oocyte cytosolic extract. Observed when free calcium rose from roughly 90 nM to 1 µM. Buffer binding contributes to this apparent diffusivity. |
| [P39 · Free ionic calcium diffusion](https://pubmed.ncbi.nlm.nih.gov/3435913/) | 1 | Ionic calcium diffusivity | 530 µm²/s | Myxicola giant-axon cytoplasm with binding and sequestration minimized. A cross-system free-ion scale converted from 5.3 × 10⁻⁶ cm²/s. The preparation and calcium levels differ from a resting spine. |
| [P40 · Glutamate time course in the cleft](https://pubmed.ncbi.nlm.nih.gov/1359647/) | 1 | Peak free glutamate | 1.1 mM | Cultured hippocampal synapses. Inferred from competitive antagonist kinetics. The peak and clearance time do not determine vesicle content without an accessible volume. |
| [P41 · Glutamate time course in the cleft](https://pubmed.ncbi.nlm.nih.gov/1359647/) | 1 | Free glutamate decay constant | 1.2 ms | Cultured hippocampal synapses. Estimate for the cleft time course in the same experiment. |
| [P42 · Extracellular glutamate clearance](https://pmc.ncbi.nlm.nih.gov/articles/PMC6725141/) | 1 | Adult extrasynaptic clearance scale | 1 ms | Hippocampal CA1 astrocyte transporter currents. Clearance within about 1 ms was inferred in adult neuropil. Does not specify the lifetime of an individual transporter cycle. |
| [P43 · GLT-1 transport stoichiometry](https://pubmed.ncbi.nlm.nih.gov/9822723/) | 1 | Sodium ions entering per glutamate | 3 Na⁺/glutamate | Glial transporter expressed in a heterologous cell line. One glutamate anion, three Na⁺ and one H⁺ enter as one K⁺ exits. The coupled flux carries two net positive charges inward. |
| [P44 · Human sodium–potassium pump cycle](https://doi.org/10.1038/s41467-022-32990-x) | 1 | Sodium exported per ATP | 3 Na⁺/ATP | Human Na⁺/K⁺-ATPase. Forward cycle under conventional coupling. |
| [P45 · Human sodium–potassium pump cycle](https://doi.org/10.1038/s41467-022-32990-x) | 1 | Potassium imported per ATP | 2 K⁺/ATP | Human Na⁺/K⁺-ATPase. The forward cycle moves one net positive elementary charge outward per ATP. |
| [P46 · ATP dependence of the sodium pump](https://doi.org/10.1152/physrev.2001.81.4.1791) | 1 | Half-activation by ATP | 0.21 mM | Cardiac sarcolemmal vesicle measurements summarized in a review. Approximately 210 µM in one cardiac preparation. Isoform, ions and local metabolites matter. |
| [P47 · Plasma membrane calcium pumps](https://doi.org/10.1152/physrev.00032.2008) | 1 | Calcium extruded per ATP | 1 Ca²⁺/ATP | Review of PMCA transport and proton countertransport. PMCA exchanges protons. The electrical balance depends on the specified H⁺ stoichiometry. |
| [P48 · SERCA coupling and slippage](https://doi.org/10.1152/ajpcell.00479.2009) | 1 | Ideal calcium uptake per ATP | 2 Ca²⁺/ATP | Mouse muscle preparations and ideal SERCA coupling. Tightly coupled forward transport into the ER or SR. Measured effective transport can be lower because of slippage. |
| [P49 · Sodium–calcium exchange](https://pubmed.ncbi.nlm.nih.gov/12456825/) | 1 | Sodium entering per calcium exported | 3 Na⁺/Ca²⁺ | Guinea-pig ventricular myocytes. Forward exchange carries one net positive charge inward. The exchanger can reverse when gradients change. |

### Energy transport and lipid asymmetry

| Source | Tier | Quantity | Scale | System and interpretation |
|---|---:|---|---|---|
| [P50 · Local ATP at nerve terminals](https://pmc.ncbi.nlm.nih.gov/articles/PMC3955179/) | 1 | Resting ATP | 1.4 mM | Cultured hippocampal presynaptic boutons. Calibrated Syn-ATP measurement across 150 neurons under the study conditions. The sensor was presynaptic. |
| [P51 · Healthy-brain phosphorus spectroscopy](https://doi.org/10.1002/nbm.3384) | 1 | Phosphocreatine | 4.37 mM | Human brain 7 T phosphorus MRS. Reported with ±0.39 mM using 3 mM γ-ATP as an assumed internal reference. Tissue MRS pools compartments. |
| [P52 · Healthy-brain phosphorus spectroscopy](https://doi.org/10.1002/nbm.3384) | 1 | Apparent phosphate-to-ATP flux | 9.9 mmol/(min·kg) | Human brain 7 T phosphorus MRS. Apparent unidirectional synthesis rate with ±2.1 mmol/(min·kg). It does not isolate oxidative production in one spine. |
| [P53 · Cytosolic ATP and ADP reporting](https://doi.org/10.1038/ncomms3550) | 1 | ATP:ADP sensor response range | 0.4 to 40 ratio | PercevalHR characterization and intact cell imaging. Approximate 10%–92% occupancy range of the reporter. This range describes instrument sensitivity. Free and protein-bound ADP differ. |
| [P54 · ATP diffusion in aqueous solutions](https://pubmed.ncbi.nlm.nih.gov/8898871/) | 1 | ATP diffusivity in solution | 368 to 464 µm²/s | Physiological ionic strength, solution measurements at 25 and 40 °C. Means at those two temperatures. The reported standard errors are 14 and 13 µm²/s respectively. |
| [P55 · Alexa-ATP mobility](https://pmc.ncbi.nlm.nih.gov/articles/PMC2584976/) | 1 | Apparent labeled ATP diffusivity | 52 to 83 µm²/s | Rat cardiomyocytes with a fluorescent ATP conjugate. Transverse and longitudinal means respectively. Label size, cell type and orientation limit transfer to free ATP in a spine neck. |
| [P56 · Dendritic energy compartments](https://pubmed.ncbi.nlm.nih.gov/30612742/) | 1 | Local mitochondrial support | — | Neuronal plasticity and localized translation. Localized mitochondrial depletion impaired the energy supply for plasticity-related translation near the depleted region. |
| [P57 · Neuronal mitochondrial potential](https://pubmed.ncbi.nlm.nih.gov/22495585/) | 1 | Mitochondrial membrane potential | -158 to -108 mV | Cultured rat cortical neurons. The calibrated resting value was −139 mV. State clearly if using the magnitude of the matrix-negative potential. |
| [P58 · Permeability transition in adult neurons](https://pmc.ncbi.nlm.nih.gov/articles/PMC3183752/) | 1 | Mitochondrial permeability transition | — | Adult neuronal calcium handling. Pore activation can participate in neuronal calcium responses. Trigger, duration and reversibility are context dependent. |
| [P59 · Signaling energy budget](https://doi.org/10.1097/00004647-200110000-00001) | 2 | Postsynaptic ion restoration cost | 137000 ATP/vesicle | Published grey-matter bioenergetic calculation. Order-of-magnitude estimate for reversing postsynaptic ion fluxes per glutamatergic vesicle. Partition across head and shaft is unresolved. |
| [P60 · ATP11 kinetics with CDC50A](https://doi.org/10.1038/s41598-018-29108-z) | 1 | ATP11A apparent ATP Km | 0.2 mM | Purified complexes with dioleoyl phosphatidylserine, Table 2. ATP hydrolysis assay. Reported SEM 0.050 mM. |
| [P61 · ATP11 kinetics with CDC50A](https://doi.org/10.1038/s41598-018-29108-z) | 1 | ATP11B apparent ATP Km | 0.73 mM | Purified complexes with dioleoyl phosphatidylserine, Table 2. ATP hydrolysis assay. Reported SEM 0.190 mM. |
| [P62 · ATP11 kinetics with CDC50A](https://doi.org/10.1038/s41598-018-29108-z) | 1 | ATP11C apparent ATP Km | 1.44 mM | Purified complexes with dioleoyl phosphatidylserine, Table 2. ATP hydrolysis assay. Reported SEM 0.110 mM. The measured ATPase kinetics do not specify native lipid transport per ATP. |
| [P63 · Calcium-sensitive flippase activity](https://pubmed.ncbi.nlm.nih.gov/26567335/) | 1 | Regulated inward transport | — | Human P4 ATPases in a cellular expression system. High Ca²⁺ inhibited ATP11A and ATP11C flippase activity. Calcium and ATP can therefore affect the same leaflet balance through distinct routes. |
| [P64 · Reconstituted mouse TMEM16F](https://elifesciences.org/articles/44365) | 1 | Calcium EC50 for scrambling | 1.1 µM | Lipid scrambling in proteoliposomes. Reconstitution fit with Hill exponent 1.0. Calcium sensitivity of measured ionic currents was different. This assay addresses TMEM16F, also called ANO6. |
| [P65 · ANO3–ITPR1 synaptic signaling report](https://doi.org/10.64898/2026.06.26.734915) | 2 | Candidate ANO3 coupling | — | Research preprint on localized neuronal phosphatidylserine exposure. A reported local interaction suggests activity-dependent spatial gating. Applying the hypothesis to an Alzheimer’s model is an extrapolation. ANO3 is TMEM16C. |
| [P66 · Spine-selective delivery proposal](https://doi.org/10.64898/2026.03.09.708229) | 2 | Candidate spine-apparatus dependence | — | Research preprint on ATP imaging and transport modeling. A model and imaging report links synaptic stimulation and spine apparatus to mitochondrial ATP production. It cannot establish an obligatory new molecular conduit. |

### Coupling checks in independent preparations

| Source | Tier | Quantity | Scale | System and interpretation |
|---|---:|---|---|---|
| [P67 · Brain creatine kinase activity](https://pubmed.ncbi.nlm.nih.gov/2629743/) | 1 | Forward PCr-to-ATP rate constant | 0.16 to 0.3 s⁻¹ | Six human volunteers, in vivo phosphorus NMR. White- and grey-matter-dominated volume means respectively. Unidirectional phosphate transfer can exceed net synthesis. |
| [P68 · Brain creatine kinase activity](https://pubmed.ncbi.nlm.nih.gov/2629743/) | 1 | Tissue ATP concentration | 3.3 mM | Six human volunteers, in vivo phosphorus NMR. About 3.30 ±0.4 mmol/L in this study. Tissue and single-spine cytosolic concentrations need separate calibration. |
| [P69 · ER-dependent synaptic plasticity](https://pubmed.ncbi.nlm.nih.gov/19706463/) | 1 | Local ER release | — | CA1 pyramidal neurons. ER-containing spines can show large release events and a metabotropic route to depression. |
| [P70 · RyR and IP₃-dependent dendritic calcium](https://pubmed.ncbi.nlm.nih.gov/33812310/) | 1 | RyR contribution to IP₃ response | — | Primary hippocampal neurons. Ryanodine-sensitive release contributes to IP₃-evoked dendritic calcium signaling. |
| [P71 · Overload, ROS and transition sensitivity](https://pubmed.ncbi.nlm.nih.gov/19285945/) | 1 | Calcium and oxidation sensitivity | — | PINK1-deficient mammalian neurons, a different disease model. Calcium overload and reactive oxygen species can lower the permeability transition threshold in this preparation. Its thresholds cannot be transferred directly to Alzheimer’s disease. |
