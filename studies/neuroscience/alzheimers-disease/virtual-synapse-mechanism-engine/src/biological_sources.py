"""Biological sources and transparent public checks for the twelve questions.

Tier 1 denotes observations in the cited systems. The ANO3 coupling is
provisional (preprint). Transferring any finding to the simulator, and
the independent descriptive reanalysis, belong to Tier 2. Landmark
numbers are heterogeneous observations, never a shared training set.
No network call is made at import or by default. The opt-in public
check reads three small release tables in memory and verifies hashes.
"""

BIOLOGICAL_SOURCES = [
    {
        "id": "B01",
        "tier": 1,
        "title": "Picomolar amyloid-β positively modulates synaptic plasticity and memory in hippocampus",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC2673049/",
        "system": "Mouse CA1, Schaffer collateral pathway",
        "finding": "Aged Aβ42 for 20 min impaired LTP at a nominal 200 nM. Around 200 pM, LTP increased instead (Fig. 1).",
        "limits": "The total peptide concentration does not count active oligomers. A monotone injury model has a restricted concentration range.",
        "constraints": [
            1,
            11
        ],
        "anchors": [
            {
                "label": "exposure",
                "value": 20,
                "unit": "min"
            },
            {
                "label": "inhibitory preparation",
                "value": 200,
                "unit": "nM"
            },
            {
                "label": "enhancing preparation",
                "value": 200,
                "unit": "pM"
            }
        ]
    },
    {
        "id": "B02",
        "tier": 1,
        "title": "Amyloid-β protein dimers isolated directly from Alzheimer's brains impair synaptic plasticity and memory",
        "url": "https://www.nature.com/articles/nm1782",
        "system": "Human AD cortical extracts tested in rodent systems",
        "finding": "Soluble human brain Aβ fractions impaired synaptic plasticity. Dimers contributed to this activity in fractionation experiments.",
        "limits": "Extracts contain multiple species. This transfer experiment does not establish a human synapse dose–response curve.",
        "constraints": [
            1,
            2
        ],
        "anchors": []
    },
    {
        "id": "B03",
        "tier": 1,
        "title": "Multiple effects of β-amyloid on single excitatory synaptic connections in the PFC",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3759796/",
        "system": "Paired recordings in prefrontal cortex slices from rats and ferrets",
        "finding": "After a 2 min local challenge, the illustrated connection regained its excitatory postsynaptic potential by 10 min of washout. The brief challenge series used two connections with 1 nM Aβ42 and one with 1 µM Aβ40 (Fig. 4).",
        "limits": "A connected pair may share several contacts. The three recordings lacked PS and complement histories. They do not prove recovery of a previously tagged spine.",
        "constraints": [
            1,
            2,
            10,
            11
        ],
        "anchors": [
            {
                "label": "local challenge",
                "value": 2,
                "unit": "min"
            },
            {
                "label": "illustrated washout",
                "value": 10,
                "unit": "min"
            },
            {
                "label": "brief challenges",
                "value": 3,
                "unit": "connections"
            }
        ]
    },
    {
        "id": "B04",
        "tier": 1,
        "title": "Effects of secreted oligomers of amyloid β-protein on hippocampal synaptic plasticity — a potent role for trimers",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC1779683/",
        "system": "Wild-type mouse hippocampal slices exposed to conditioned medium",
        "finding": "After 2 h of washout, LTP remained impaired at 124 ± 9.4% of baseline in seven slices. Oligomeric material remained in the tissue.",
        "limits": "Slow clearance and delayed downstream action can mimic one another. Exchanging the bath does not fix receptor exposure at zero.",
        "constraints": [
            1,
            2,
            10
        ],
        "anchors": [
            {
                "label": "washout",
                "value": 2,
                "unit": "h"
            },
            {
                "label": "LTP",
                "value": 124,
                "unit": "% of baseline"
            },
            {
                "label": "LTP reported error",
                "value": 9.4,
                "unit": "percentage points"
            },
            {
                "label": "slices",
                "value": 7,
                "unit": "slices"
            }
        ]
    },
    {
        "id": "B05",
        "tier": 1,
        "title": "Neurotransmitter receptor and time dependence of the synaptic plasticity disrupting actions of Alzheimer's disease Aβ in vivo",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3843879/",
        "system": "Rat hippocampus in vivo, human AD brain extract",
        "finding": "Extract 15 min before stimulation yielded 105.4 ± 3.8% of baseline at 3 h versus 149.6 ± 10.6% in pooled controls. Another cohort showed impairment with a 7 d delay between extract and induction.",
        "limits": "Separate induction cohorts cannot establish a residence time or irreversibility. The normalized endpoint is a field response.",
        "constraints": [
            1,
            2,
            11
        ],
        "anchors": [
            {
                "label": "lead time",
                "value": 15,
                "unit": "min"
            },
            {
                "label": "endpoint",
                "value": 3,
                "unit": "h"
            },
            {
                "label": "exposed",
                "value": 105.4,
                "unit": "% of baseline"
            },
            {
                "label": "controls",
                "value": 149.6,
                "unit": "% of baseline"
            },
            {
                "label": "other lead time",
                "value": 7,
                "unit": "d"
            }
        ]
    },
    {
        "id": "B06",
        "tier": 1,
        "title": "Natural Oligomers of the Alzheimer Amyloid-β Protein Induce Reversible Synapse Loss by Modulating an NMDA-Type Glutamate Receptor-Dependent Signaling Pathway",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/",
        "system": "Rat organotypic hippocampal slices, cell-derived soluble oligomers",
        "finding": "Reported spine density after 5, 10 and 15 d was 0.28, 0.26 and 0.16 per µm. Ten days of exposure followed by 5 d in control medium yielded 0.60 ± 0.04 per µm.",
        "limits": "The density can recover through replacement. Contact identity, prior PS status and recovery of the original response remain unresolved.",
        "constraints": [
            1,
            2,
            5,
            11
        ],
        "anchors": [
            {
                "label": "day 5",
                "value": 0.28,
                "unit": "spines/µm"
            },
            {
                "label": "day 10",
                "value": 0.26,
                "unit": "spines/µm"
            },
            {
                "label": "day 15",
                "value": 0.16,
                "unit": "spines/µm"
            },
            {
                "label": "day 10 plus 5 d washout",
                "value": 0.6,
                "unit": "spines/µm"
            }
        ]
    },
    {
        "id": "B07",
        "tier": 1,
        "title": "Direct evidence for dendritic spine compensation and regeneration in Alzheimer's disease models",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC12549219/",
        "system": "Two-photon microscopy in spine-elimination and amyloid models",
        "finding": "Surviving spines enlarged before delayed spine formation. In the artificial in vivo elimination arm, affected dendrites showed enlargement at 24 h and increased formation at 1 week.",
        "limits": "Compensation can restore a population measure while a particular contact remains absent. These timings belong to the artificial elimination arm.",
        "constraints": [
            2,
            5,
            10,
            11,
            12
        ],
        "anchors": [
            {
                "label": "surviving spine enlargement",
                "value": 24,
                "unit": "h"
            },
            {
                "label": "new formation",
                "value": 1,
                "unit": "week"
            }
        ]
    },
    {
        "id": "B08",
        "tier": 1,
        "title": "Soluble oligomeric amyloid-β induces calcium dyshomeostasis that precedes synapse loss in the living mouse brain",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC5361864/",
        "system": "Mouse cortex in vivo, transgenic cell-conditioned medium",
        "finding": "The fraction of overloaded neurites reached 20.6% after 1 h and fell to 1.7% by 5 h. Spine density fell by 28.7 ± 4.3% at 24 h in three mice.",
        "limits": "The measurements support a temporal separation. A normal calcium readout cannot certify structural recovery. The unit of biological replication is the animal.",
        "constraints": [
            1,
            2,
            5,
            11
        ],
        "anchors": [
            {
                "label": "overloaded at 1 h",
                "value": 20.6,
                "unit": "% of neurites"
            },
            {
                "label": "overloaded at 5 h",
                "value": 1.7,
                "unit": "% of neurites"
            },
            {
                "label": "density change at 24 h",
                "value": -28.7,
                "unit": "%"
            },
            {
                "label": "animals in density result",
                "value": 3,
                "unit": "mice"
            }
        ]
    },
    {
        "id": "B09",
        "tier": 1,
        "title": "AMPAR removal underlies Abeta-induced synaptic depression and dendritic spine loss",
        "url": "https://pubmed.ncbi.nlm.nih.gov/17145504/",
        "system": "Hippocampal neurons and synaptic recordings",
        "finding": "Aβ engaged LTD-related pathways that internalized AMPA receptors and weakened synapses. Interference with this process affected spine loss.",
        "limits": "AMPAR abundance alone does not determine the firing rate of a circuit.",
        "constraints": [
            1,
            2,
            3
        ],
        "anchors": []
    },
    {
        "id": "B10",
        "tier": 1,
        "title": "Amyloid-β Induces AMPA Receptor Ubiquitination and Degradation in Primary Neurons and Human Brains of Alzheimer’s Disease",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC6353779/",
        "system": "Cultured rat cortical and hippocampal neurons and human AD tissue",
        "finding": "Exposure increased AMPAR ubiquitination and internalization. Total receptor degradation also contributed.",
        "limits": "Conserving a fixed receptor pool is a short-term trafficking approximation. Long exposures can involve synthesis and degradation.",
        "constraints": [
            1,
            2,
            3,
            11
        ],
        "anchors": []
    },
    {
        "id": "B11",
        "tier": 1,
        "title": "Clusters of hyperactive neurons near amyloid plaques in a mouse model of Alzheimer's disease",
        "url": "https://pubmed.ncbi.nlm.nih.gov/18802001/",
        "system": "Layer 2/3 cortex in amyloid-model mice, calcium imaging",
        "finding": "Spontaneous calcium transients decreased in 29% of neurons and increased in 21% in the same model.",
        "limits": "These are somatic activity classes. They do not identify AMPAR loss in individual spines or set a population firing-rate threshold.",
        "constraints": [
            3,
            5
        ],
        "anchors": [
            {
                "label": "lower activity",
                "value": 29,
                "unit": "% of neurons"
            },
            {
                "label": "higher activity",
                "value": 21,
                "unit": "% of neurons"
            }
        ]
    },
    {
        "id": "B12",
        "tier": 1,
        "title": "Inhibitory interneuron deficit links altered network activity and cognitive dysfunction in Alzheimer model",
        "url": "https://pubmed.ncbi.nlm.nih.gov/22541439/",
        "system": "hAPP mice, electrophysiology and EEG, with human tissue comparison",
        "finding": "Nav1.1 levels were reduced. Restoring Nav1.1 in mice improved inhibitory function and gamma oscillations and reduced hypersynchrony.",
        "limits": "The manipulation supports a PV-associated inhibitory route in this context. It does not imply uniform PV impairment throughout disease.",
        "constraints": [
            3,
            12
        ],
        "anchors": []
    },
    {
        "id": "B13",
        "tier": 1,
        "title": "Early restoration of parvalbumin interneuron activity prevents memory loss and network hyperexcitability in a mouse model of Alzheimer’s disease",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC7714697/",
        "system": "APP/PS1 mouse hippocampus",
        "finding": "At 15–17 weeks, PV interneurons showed increased excitability and hippocampal inhibition rose.",
        "limits": "The direction of PV dysfunction can differ across age, circuit and model. A fixed weakening term omits that regime.",
        "constraints": [
            3,
            11,
            12
        ],
        "anchors": [
            {
                "label": "youngest age",
                "value": 15,
                "unit": "weeks"
            },
            {
                "label": "oldest age",
                "value": 17,
                "unit": "weeks"
            }
        ]
    },
    {
        "id": "B14",
        "tier": 1,
        "title": "Reducing endogenous tau ameliorates amyloid beta-induced deficits in an Alzheimer's disease mouse model",
        "url": "https://pubmed.ncbi.nlm.nih.gov/17478722/",
        "system": "Human APP transgenic mice",
        "finding": "Reducing endogenous tau prevented behavioral deficits while elevated Aβ levels persisted.",
        "limits": "Behavior is downstream of many pathways. The finding alone cannot identify the responsible ion channel.",
        "constraints": [
            4,
            12
        ],
        "anchors": []
    },
    {
        "id": "B15",
        "tier": 1,
        "title": "Amyloid-β/Fyn-induced synaptic, network, and cognitive impairments depend on tau levels in multiple mouse models of Alzheimer's disease",
        "url": "https://pubmed.ncbi.nlm.nih.gov/21228179/",
        "system": "Multiple hAPP transgenic lines with EEG, including Fyn overexpression",
        "finding": "Lowering tau prevented spontaneous epileptiform activity in several hAPP lines and reduced seizure severity with combined Aβ and Fyn overexpression.",
        "limits": "Gene dosage across development differs from an acute reduction of kinase coupling in a mature synapse.",
        "constraints": [
            3,
            4,
            12
        ],
        "anchors": []
    },
    {
        "id": "B16",
        "tier": 1,
        "title": "Dendritic Function of Tau Mediates Amyloid-β Toxicity in Alzheimer's Disease Mouse Models",
        "url": "https://www.sciencedirect.com/science/article/pii/S0092867410007269",
        "system": "APP23 mice and cultured neurons",
        "finding": "Tau supported postsynaptic Fyn localization and the NMDAR–PSD-95 interaction implicated in Aβ toxicity.",
        "limits": "This supports a localized pathway. It leaves the gain, voltage dependence and time course of an effective current open.",
        "constraints": [
            3,
            4,
            6
        ],
        "anchors": []
    },
    {
        "id": "B17",
        "tier": 1,
        "title": "Tau impairs neural circuits, dominating amyloid-β effects, in Alzheimer models in vivo",
        "url": "https://www.nature.com/articles/s41593-018-0289-8",
        "system": "Mice expressing both human Aβ and tau, cortical calcium imaging",
        "finding": "Tau-associated suppression and neuronal silencing could dominate Aβ-associated hyperactivity. Suppressing tau had weaker effects in the combined model.",
        "limits": "A rule that more tau always increases firing fails in this regime. Tau expression and phosphorylation are distinct manipulations.",
        "constraints": [
            3,
            4
        ],
        "anchors": []
    },
    {
        "id": "B18",
        "tier": 1,
        "title": "Amyloid-β1–42 Slows Clearance of Synaptically Released Glutamate by Mislocalizing Astrocytic GLT-1",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3866500/",
        "system": "Acute mouse hippocampal slices and cultured astrocytes",
        "finding": "At 500 nM Aβ42, the clearance centroid rose from 4.1 ± 0.5 ms to 8.3 ± 0.5 ms with oligomerized material. Surface GLT-1 in cultured astrocytes was 0.67 ± 0.07 relative to control at 30 min.",
        "limits": "The centroid is a temporal moment of clearance. It cannot be equated to an isolated transporter time constant. Monomer preparations also slowed clearance.",
        "constraints": [
            6,
            11
        ],
        "anchors": [
            {
                "label": "nominal Aβ42",
                "value": 500,
                "unit": "nM"
            },
            {
                "label": "control centroid",
                "value": 4.1,
                "unit": "ms"
            },
            {
                "label": "oligomer centroid",
                "value": 8.3,
                "unit": "ms"
            },
            {
                "label": "surface GLT-1",
                "value": 0.67,
                "unit": "fraction of control"
            },
            {
                "label": "culture exposure",
                "value": 30,
                "unit": "min"
            }
        ]
    },
    {
        "id": "B19",
        "tier": 1,
        "title": "Soluble Aβ oligomers inhibit long-term potentiation through a mechanism involving excessive activation of extrasynaptic NR2B-containing NMDA receptors",
        "url": "https://pubmed.ncbi.nlm.nih.gov/21543591/",
        "system": "Wild-type mouse hippocampal slices",
        "finding": "Soluble oligomers enhanced extrasynaptic responses and GluN2B currents. GluN2B antagonism prevented LTP impairment, and inhibiting glutamate uptake reproduced portions of the response.",
        "limits": "Receptor subunit and subcellular position overlap. Equating every GluN2B receptor with an extrasynaptic site is a simplification.",
        "constraints": [
            1,
            6
        ],
        "anchors": []
    },
    {
        "id": "B20",
        "tier": 1,
        "title": "Aβ induces astrocytic glutamate release, extrasynaptic NMDA receptor activation, and synaptic loss",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3704025/",
        "system": "Astrocyte cultures and AD-transgenic mice",
        "finding": "Astrocytic glutamate release through an α7 nicotinic receptor pathway was linked to excessive extrasynaptic NMDA receptor activation and synaptic changes.",
        "limits": "Increased release and reduced uptake can raise extrasynaptic glutamate in similar ways. A concentration trace alone cannot separate them.",
        "constraints": [
            3,
            6
        ],
        "anchors": []
    },
    {
        "id": "B21",
        "tier": 1,
        "title": "Metabotropic NMDA receptor function is required for β-amyloid–induced synaptic depression",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3593880/",
        "system": "Hippocampal synaptic depression experiments",
        "finding": "GluN2B-dependent signaling could drive Aβ-related synaptic depression even when channel ion flow was blocked.",
        "limits": "A calcium-current-only account omits conformational signaling. Ion flux and receptor signaling have distinct tests.",
        "constraints": [
            1,
            6
        ],
        "anchors": []
    },
    {
        "id": "B22",
        "tier": 1,
        "title": "Activity-driven local ATP synthesis is required for synaptic function",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3955179/",
        "system": "Cultured hippocampal neurons, ATP sensor targeted to presynaptic boutons",
        "finding": "Mean resting presynaptic ATP was 1.4 mM in the standard condition. Blocking both major energy sources produced an approximately 2 min decay half-time during ongoing activity.",
        "limits": "These are presynaptic measurements under metabolic blockade. They do not specify a postsynaptic ATP threshold during amyloid exposure.",
        "constraints": [
            7,
            11
        ],
        "anchors": [
            {
                "label": "resting ATP",
                "value": 1.4,
                "unit": "mM"
            },
            {
                "label": "decay under blockade",
                "value": 2,
                "unit": "min"
            }
        ]
    },
    {
        "id": "B23",
        "tier": 1,
        "title": "Relation between activity-induced intracellular sodium transients and ATP dynamics in mouse hippocampal neurons",
        "url": "https://doi.org/10.1113/JP278658",
        "system": "Mouse CA1 pyramidal cells, sodium and ATP imaging",
        "finding": "Global sodium entry reduced dendritic and somatic ATP by approximately 0.1–0.6 mM. Locally restricted dendritic sodium transients produced no detectable local ATP decrease.",
        "limits": "Compensation and diffusion can suppress local deficits. A spine-specific depletion threshold requires evidence for local demand, restricted exchange or impaired supply.",
        "constraints": [
            5,
            7,
            11
        ],
        "anchors": [
            {
                "label": "small global-stimulus ATP decrease",
                "value": 0.1,
                "unit": "mM"
            },
            {
                "label": "large global-stimulus ATP decrease",
                "value": 0.6,
                "unit": "mM"
            }
        ]
    },
    {
        "id": "B24",
        "tier": 1,
        "title": "Phagocytosis executes delayed neuronal death after focal brain ischemia",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3808587/",
        "system": "Neuronal cultures in a study of ischemic injury",
        "finding": "At 100 µM glutamate, neuronal PS exposure at 0.5 h reversed by 24 h without neuronal loss. A 1 mM challenge gave a persistent response over the observation period (Table 1).",
        "limits": "This is a whole-neuron stress experiment. It does not show reversal of synaptic PS, removal of complement deposits or recovery of an amyloid-exposed spine.",
        "constraints": [
            2,
            8,
            11
        ],
        "anchors": [
            {
                "label": "weaker stimulus",
                "value": 100,
                "unit": "µM glutamate"
            },
            {
                "label": "early observation",
                "value": 0.5,
                "unit": "h"
            },
            {
                "label": "later observation",
                "value": 24,
                "unit": "h"
            },
            {
                "label": "stronger stimulus",
                "value": 1,
                "unit": "mM glutamate"
            }
        ]
    },
    {
        "id": "B25",
        "tier": 2,
        "title": "Synaptic activity controls local exposure of an 'eat-me' signal via ANO3-ITPR1 signaling",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/",
        "system": "Human induced pluripotent stem cell neuron–astrocyte cultures with complementary mouse experiments",
        "finding": "This preprint reports that silencing ANO3 reduced synaptic exposed PS by about half. ANO6 knockdown did not produce that reduction. Activating ITPR1 recruited an ANO3-dependent route. A separate oligomer challenge roughly doubled exposed synaptic PS (Fig. 2 and extended data).",
        "limits": "This is a bioRxiv preprint. The proposed coupling is provisional. The perturbations do not establish its catalytic rate or prove it mediates the entire Aβ response. Synaptosome signal and outer-leaflet lipid fraction are different quantities.",
        "constraints": [
            5,
            8,
            11,
            12
        ],
        "anchors": [
            {
                "label": "ANO3 knockdown effect",
                "value": -50,
                "unit": "% change, approximate"
            },
            {
                "label": "separate Aβ challenge",
                "value": 100,
                "unit": "% change, approximate"
            }
        ],
        "status": "bioRxiv preprint. Proposed coupling remains provisional."
    },
    {
        "id": "B26",
        "tier": 1,
        "title": "Calcium-dependent phospholipid scrambling by TMEM16F",
        "url": "https://www.nature.com/articles/nature09583",
        "system": "Cell-based scrambling assays with a Scott syndrome genetic observation",
        "finding": "TMEM16F, also called ANO6, mediates calcium-dependent bidirectional phospholipid scrambling.",
        "limits": "The demonstrated protein activity does not make ANO6 interchangeable with ANO3 in a postsynaptic compartment.",
        "constraints": [
            5,
            8
        ],
        "anchors": []
    },
    {
        "id": "B27",
        "tier": 1,
        "title": "Human Type IV P-type ATPases That Work as Plasma Membrane Phospholipid Flippases and Their Regulation by Caspase and Calcium",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC4705396/",
        "system": "Recombinant human P4-ATPases in cellular and biochemical assays",
        "finding": "ATP11A, ATP11C and ATP8A2 supported PS transport. High calcium inhibited ATP11A/C more than ATP8A2.",
        "limits": "The lipid activation constants in these assays describe a lipid substrate. Using those numbers as ATP affinities would confuse two biochemical quantities.",
        "constraints": [
            7,
            8
        ],
        "anchors": []
    },
    {
        "id": "B28",
        "tier": 1,
        "title": "Two types of type IV P-type ATPases independently re-establish the asymmetrical distribution of phosphatidylserine in plasma membranes",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC9597894/",
        "system": "Mouse W3 T-lymphoma cells with targeted P4-ATPase deficiencies",
        "finding": "ATP11A/C rapidly restored asymmetry. At 37 °C ATP8A1 or ATP11B could support a trafficking-dependent alternative. The quadruple-deficient cells failed to restore asymmetry within 1 h.",
        "limits": "A single flippase term is an aggregate. These cell kinetics do not determine the restoration time of a mature human synapse.",
        "constraints": [
            7,
            8,
            11
        ],
        "anchors": []
    },
    {
        "id": "B29",
        "tier": 1,
        "title": "Phospholipid-flippase chaperone CDC50A is required for synapse maintenance by regulating phosphatidylserine exposure",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC8561630/",
        "system": "Murine synapses, activity manipulations and microglial genetics",
        "finding": "Reducing the phospholipid flippase chaperone CDC50A increased exposed synaptic PS and synapse elimination. Removing microglial GPR56 partly attenuated loss.",
        "limits": "This supplies a known alternative PS-sensing route in addition to TREM2 and complement. The chaperone affects multiple transporters.",
        "constraints": [
            5,
            8,
            12
        ],
        "anchors": []
    },
    {
        "id": "B30",
        "tier": 1,
        "title": "Loss of Atp8a2 drives neurodegeneration through the dysregulation of spatiotemporal phosphatidylserine externalization in mature neurons",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC13392023/",
        "system": "Mature neuronal cultures and mouse injury models",
        "finding": "ATP8A2 expression influenced PS distribution and neuronal integrity. Catalytic flippase activity alone could not account for the structural effects.",
        "limits": "A single ATP-dependent inward flux cannot capture every ATP8A2 phenotype. A separate structural contribution from this known protein deserves consideration.",
        "constraints": [
            5,
            7,
            8
        ],
        "anchors": []
    },
    {
        "id": "B31",
        "tier": 1,
        "title": "Complement and Microglia Mediate Early Synapse Loss in Alzheimer Mouse Models",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/",
        "system": "Mouse amyloid models, acute oligomer challenge and hippocampal slices",
        "finding": "Interfering with C1q, C3 or CR3 reduced early loss in the reported models. C1q blockade prevented oligomer-associated LTP impairment in slices.",
        "limits": "The data support complement involvement. They do not provide a universal joint PS–C1q threshold or a human commitment time.",
        "constraints": [
            1,
            5,
            8,
            12
        ],
        "anchors": []
    },
    {
        "id": "B32",
        "tier": 1,
        "title": "Local externalization of phosphatidylserine mediates developmental synaptic pruning by microglia",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/",
        "system": "Developing mouse hippocampus, retinogeniculate inputs and neuron–microglia cultures",
        "finding": "PS exposure occurred mainly on presynaptic structures in vivo. Only a subset of C1q-positive presynaptic inputs also labeled for PS. PS masking or TREM2 loss partly reduced elimination in culture.",
        "limits": "The developmental observations challenge any model equating all PS-positive structures with C1q-positive postsynaptic sites.",
        "constraints": [
            5,
            8
        ],
        "anchors": []
    },
    {
        "id": "B33",
        "tier": 1,
        "title": "Microglia-synapse engulfment via PtdSer-TREM2 ameliorates neuronal hyperactivity in Alzheimer's disease models",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/",
        "system": "Cultured neuron–microglia preparations, human synaptosomes and hAPP knock-in mice",
        "finding": "Some oligomer-exposed spines became hyperactive and displayed PS. TREM2-dependent uptake reduced excess activity in the reported models.",
        "limits": "Hyperactive contacts can be selected. Retaining more synapses can worsen a circuit outcome. A rescue test needs both function and activity.",
        "constraints": [
            3,
            5,
            8,
            12
        ],
        "anchors": []
    },
    {
        "id": "B34",
        "tier": 1,
        "title": "Loss of microglial SIRPα promotes synaptic pruning in preclinical models of neurodegeneration",
        "url": "https://www.nature.com/articles/s41467-021-22301-1",
        "system": "Mouse neurodegeneration models and CD47-positive or deficient synaptosomes",
        "finding": "Microglial SIRPα loss impaired discrimination by CD47 status and increased synapse loss in AD-model mice with little change in amyloid deposition.",
        "limits": "A suppressive recognition signal is plausible. This does not measure a fixed ratio of CD47 to complement at commitment.",
        "constraints": [
            5,
            8,
            12
        ],
        "anchors": []
    },
    {
        "id": "B35",
        "tier": 1,
        "title": "Microglia remodel synapses by presynaptic trogocytosis and spine head filopodia induction",
        "url": "https://www.nature.com/articles/s41467-018-03566-5",
        "system": "Developing mouse hippocampus, electron microscopy and live imaging",
        "finding": "Microglia removed portions of presynaptic material and induced postsynaptic filopodia. Whole postsynaptic engulfment was not observed in these experiments.",
        "limits": "A contact, a fragment inside microglia and destruction of a complete spine are distinct events. Developmental remodeling does not settle the outcome in AD.",
        "constraints": [
            5,
            8,
            10
        ],
        "anchors": []
    },
    {
        "id": "B36",
        "tier": 1,
        "title": "Apolipoprotein E4 effects in Alzheimer’s disease are mediated by synaptotoxic oligomeric amyloid-β",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3381721/",
        "system": "Human postmortem cortex, synapse-level array tomography",
        "finding": "APOE ε4 cases showed more synaptic localization of oligomeric Aβ and greater peri-plaque synapse loss than ε3 cases.",
        "limits": "The comparison combines local burden, handling of Aβ and other genotype effects. It cannot isolate a lipid-packing parameter at fixed oligomer concentration.",
        "constraints": [
            5,
            9
        ],
        "anchors": []
    },
    {
        "id": "B37",
        "tier": 1,
        "title": "Ion Channel Formation by Amyloid-β42 Oligomers but Not Amyloid-β40 in Cellular Membranes",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC5270483/",
        "system": "Excised HEK293 cell membrane patches",
        "finding": "Oligomeric Aβ42 produced events with conductance groups near 337, 490 and 627 pS. Corresponding Aβ40 preparations behaved differently. The authors inferred pore diameters from conductance.",
        "limits": "Single-event conductance differs from ensemble conductance, which depends on abundance and time open. The recordings do not identify a unique assembly or a pore count at living synapses.",
        "constraints": [
            1,
            7,
            9,
            10
        ],
        "anchors": [
            {
                "label": "conductance group 1",
                "value": 337,
                "unit": "pS"
            },
            {
                "label": "conductance group 2",
                "value": 490,
                "unit": "pS"
            },
            {
                "label": "conductance group 3",
                "value": 627,
                "unit": "pS"
            }
        ]
    },
    {
        "id": "B38",
        "tier": 1,
        "title": "Phase Transition in Postsynaptic Densities Underlies Formation of Synaptic Complexes and Synaptic Plasticity",
        "url": "https://www.sciencedirect.com/science/article/pii/S009286741630914X",
        "system": "Reconstituted proteins and synaptic plasticity experiments",
        "finding": "Multivalent association between trimeric SynGAP and PSD-95 supported phase separation and activity-dependent organization.",
        "limits": "A measured transition in a reduced mixture does not specify a critical concentration, irreversible dissolution or a one-dimensional stability law for AD.",
        "constraints": [
            1,
            2,
            11
        ],
        "anchors": []
    },
    {
        "id": "B39",
        "tier": 1,
        "title": "Rapid Dispersion of SynGAP from Synaptic Spines Triggers AMPA Receptor Insertion and Spine Enlargement during LTP",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC4428669/",
        "system": "Cultured hippocampal neurons during long-term potentiation",
        "finding": "CaMKII-dependent SynGAP dispersion accompanied AMPAR incorporation and spine enlargement during potentiation.",
        "limits": "Dispersion of one component can accompany healthy strengthening. It cannot by itself diagnose collapse of the postsynaptic density.",
        "constraints": [
            1,
            2,
            11
        ],
        "anchors": []
    },
    {
        "id": "B40",
        "tier": 1,
        "title": "Abeta oligomers cause localized Ca(2+) elevation, missorting of endogenous Tau into dendrites, Tau phosphorylation, and destruction of microtubules and spines",
        "url": "https://pubmed.ncbi.nlm.nih.gov/20826658/",
        "system": "Cultured hippocampal neurons challenged with oligomers",
        "finding": "Local calcium elevation, tau missorting and phosphorylation accompanied spine and microtubule loss. Mitochondria were depleted from affected regions.",
        "limits": "Several kinases were implicated. The same study did not report a local increase for every candidate kinase, including GSK3β.",
        "constraints": [
            4,
            5,
            7,
            11
        ],
        "anchors": []
    },
    {
        "id": "B41",
        "tier": 1,
        "title": "Amyloid-β oligomers induce synaptic damage via Tau-dependent microtubule severing by TTLL6 and spastin",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3831312/",
        "system": "Cultured primary neurons",
        "finding": "The authors linked tau to TTLL6- and spastin-dependent microtubule severing. Somatic mitochondrial clustering was observed from 1 to 6 h.",
        "limits": "A transport impairment proxy cannot identify the responsible molecular step. The preparation changed its toxicity over time.",
        "constraints": [
            4,
            7,
            11
        ],
        "anchors": [
            {
                "label": "early clustering observation",
                "value": 1,
                "unit": "h"
            },
            {
                "label": "late clustering observation",
                "value": 6,
                "unit": "h"
            }
        ]
    },
    {
        "id": "B42",
        "tier": 1,
        "title": "Aβ mediates F-actin disassembly in dendritic spines leading to cognitive deficits in Alzheimer's disease",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC5792472/",
        "system": "APP/PS1 mice and human tissue comparisons",
        "finding": "Reduced synaptosomal filamentous actin accompanied a rise in globular actin in young mice and was associated with pathology in human samples.",
        "limits": "The association with disease does not establish an irreversible structural threshold.",
        "constraints": [
            1,
            2,
            5
        ],
        "anchors": []
    },
    {
        "id": "B43",
        "tier": 1,
        "title": "Synaptotoxicity in Alzheimer's Disease Involved a Dysregulation of Actin Cytoskeleton Dynamics through Cofilin 1 Phosphorylation",
        "url": "https://pubmed.ncbi.nlm.nih.gov/30341179/",
        "system": "Primary cortical neurons under acute oligomer challenge",
        "finding": "Aβ oligomers could also stabilize F-actin abnormally through cofilin regulation, with impaired plasticity.",
        "limits": "An intact amount of filamentous actin can coexist with poor turnover. A collapse-only structural proxy misses this phenotype.",
        "constraints": [
            1,
            2,
            5
        ],
        "anchors": []
    },
    {
        "id": "B44",
        "tier": 1,
        "title": "Reversal of synapse loss in Alzheimer mouse models by targeting mGluR5 to prevent synaptic tagging by C1Q",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC9554345/",
        "system": "Aged amyloid and amyloid–tau mouse models",
        "finding": "Selective mGluR5 modulation reduced synaptic C1q-associated changes and restored markers of synaptic density. Benefits persisted after washout.",
        "limits": "SV2A PET and histology cannot distinguish new synapses from recovery of previously tagged contacts. Persistence over follow-up leaves permanence unresolved.",
        "constraints": [
            2,
            8,
            10,
            12
        ],
        "anchors": []
    },
    {
        "id": "B45",
        "tier": 1,
        "title": "Proteomic Analysis and Functional Characterization of P4-ATPase Phospholipid Flippases from Murine Tissues",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC6050252/",
        "system": "Purified ATP11–CDC50A complexes in reconstituted membranes",
        "finding": "ATP Michaelis constants in Table 2 were 0.20 ± 0.05 mM for ATP11A, 0.73 ± 0.19 mM for ATP11B and 1.44 ± 0.11 mM for ATP11C.",
        "limits": "Assay-specific Michaelis constants constrain the scale of a saturating dependence. They are neither binding dissociation constants nor a joint failure threshold of ATP11 and the sodium pump.",
        "constraints": [
            7,
            8
        ],
        "anchors": [
            {
                "label": "ATP11A ATP Km",
                "value": 0.2,
                "unit": "mM"
            },
            {
                "label": "ATP11B ATP Km",
                "value": 0.73,
                "unit": "mM"
            },
            {
                "label": "ATP11C ATP Km",
                "value": 1.44,
                "unit": "mM"
            }
        ]
    },
    {
        "id": "B46",
        "tier": 1,
        "title": "Cyclophilin D deficiency attenuates mitochondrial and neuronal perturbation and ameliorates learning and memory in Alzheimer's disease",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC2789841/",
        "system": "APP transgenic mice with cyclophilin D deficiency",
        "finding": "Loss of cyclophilin D reduced mitochondrial stress in the model and increased mitochondrial calcium buffering capacity while lowering reactive oxygen species.",
        "limits": "The study supports permeability-transition involvement without fixing a unique pore structure or a single-spine opening threshold.",
        "constraints": [
            4,
            7,
            12
        ],
        "anchors": []
    },
    {
        "id": "B47",
        "tier": 1,
        "title": "Soluble Amyloid Oligomers Increase Bilayer Conductance by Altering Dielectric Structure",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC2151594/",
        "system": "Artificial lipid bilayers exposed to oligomers",
        "finding": "Lipid mechanical compressibility modified oligomer-induced conductance changes. The authors considered changes to dielectric properties as one explanation.",
        "limits": "An increase in conductance admits explanations including bilayer perturbation and discrete pores. The current alone does not determine topology.",
        "constraints": [
            7,
            9,
            10
        ],
        "anchors": []
    },
    {
        "id": "B48",
        "tier": 1,
        "title": "Systematic and standardized comparison of reported amyloid-β receptors for sufficiency, affinity, and Alzheimer's disease relevance",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC6463724/",
        "system": "Direct binding comparison using synthetic assemblies and human AD brain-derived Aβ",
        "finding": "For the synthetic oligomer preparation, apparent dissociation constants in monomer equivalents were 1.4 nM for PrP, 3.9 nM for NgR1 and 42.3 nM for LilrB2 (Table 1). The human AD brain preparation showed no detectable LilrB2 affinity.",
        "limits": "The source and physical state of Aβ affect receptor assignment. A bulk dose cannot give a unique receptor affinity or oligomer copy count.",
        "constraints": [
            1,
            4,
            9
        ],
        "anchors": [
            {
                "label": "PrP apparent Kd, synthetic Aβo",
                "value": 1.4,
                "unit": "nM monomer equivalent"
            },
            {
                "label": "NgR1 apparent Kd, synthetic Aβo",
                "value": 3.9,
                "unit": "nM monomer equivalent"
            },
            {
                "label": "LilrB2 apparent Kd, synthetic Aβo",
                "value": 42.3,
                "unit": "nM monomer equivalent"
            }
        ]
    },
    {
        "id": "B49",
        "tier": 1,
        "title": "Metabotropic Glutamate Receptor 5 is a Co-Receptor for Alzheimer Aβ Oligomer Bound to Cellular Prion Protein",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3768018/",
        "system": "Heterologous expression, neurons and mouse studies",
        "finding": "A PrP–mGluR5 pathway coupled oligomer binding to Fyn activation and intracellular calcium changes in the reported systems.",
        "limits": "This is a known way to couple an extracellular assembly to intracellular signaling. It need not explain all rapid changes.",
        "constraints": [
            1,
            4,
            6
        ],
        "anchors": []
    },
    {
        "id": "B50",
        "tier": 1,
        "title": "Crystal structure of a human plasma membrane phospholipid flippase",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC7383378/",
        "system": "Human ATP11C–CDC50A in the E2P state",
        "finding": "The 3.9 Å crystal structure resolved the ATP11C catalytic subunit with ten transmembrane helices and cytoplasmic actuator, phosphorylation and nucleotide-binding domains.",
        "limits": "A known structure can implement transport. A kinetic fit in the virtual system cannot identify its isoform, orientation, location or number in one spine.",
        "constraints": [
            7,
            8
        ],
        "anchors": []
    },
    {
        "id": "B51",
        "tier": 1,
        "title": "Human LilrB2 Is a β-Amyloid Receptor and Its Murine Homolog PirB Regulates Synaptic Plasticity in an Alzheimer’s Model",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3853120/",
        "system": "Recombinant human LilrB2 and mouse PirB with amyloid models",
        "finding": "Aβ assemblies interacted with extracellular immunoglobulin domains. PirB-mediated effects on synaptic plasticity involved cofilin signaling.",
        "limits": "The human and murine proteins and the aggregation preparations are distinct. See B48 for the binding comparison.",
        "constraints": [
            1,
            2,
            9
        ],
        "anchors": []
    },
    {
        "id": "B52",
        "tier": 1,
        "title": "Rapid, Concurrent Alterations in Pre- and Postsynaptic Structure Induced by Soluble Natural Amyloid-β Protein",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC2268524/",
        "system": "Live cultured neurons challenged with naturally secreted Aβ",
        "finding": "The reported spine loss rate rose from 0.008 to 0.09 spines per µm per hour. Growth fell from 0.012 to 0.001. After removing the challenge, spine number and length returned to control levels within a day in a separate washout comparison.",
        "limits": "Concurrent loss and formation make net density an ambiguous recovery measure. These experiments did not measure PS and function in the same persisting spine.",
        "constraints": [
            2,
            5,
            11
        ],
        "anchors": [
            {
                "label": "control loss",
                "value": 0.008,
                "unit": "spines/(µm h)"
            },
            {
                "label": "challenge loss",
                "value": 0.09,
                "unit": "spines/(µm h)"
            },
            {
                "label": "control growth",
                "value": 0.012,
                "unit": "spines/(µm h)"
            },
            {
                "label": "challenge growth",
                "value": 0.001,
                "unit": "spines/(µm h)"
            }
        ]
    },
    {
        "id": "B53",
        "tier": 1,
        "title": "Astrocyte proximity protects synapses from human amyloid-beta induced degeneration in a mouse ex vivo model of early Alzheimer’s disease",
        "url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/",
        "system": "Mouse organotypic slices exposed to human brain homogenate",
        "finding": "In the Aβ-containing arm, spines lost at 24 h had higher early calcium activity changes and, in a separate assay, greater exposed PS signal. Astrocyte proximity was associated with more retention and less PS signal.",
        "limits": "The 2 h activity and PS measurements in the files used here come from distinct slices. Structural disappearance cannot be assigned uniquely to engulfment. Astrocyte association alone cannot identify a causal pathway.",
        "constraints": [
            2,
            3,
            5,
            6,
            8,
            11
        ],
        "anchors": [
            {
                "label": "early change",
                "value": 2,
                "unit": "h"
            },
            {
                "label": "structural follow-up",
                "value": 24,
                "unit": "h"
            }
        ]
    },
    {
        "id": "B54",
        "tier": 2,
        "title": "Gobbo and Spires-Jones, public mouse slice data for the astrocyte proximity study",
        "url": "https://doi.org/10.7488/ds/8077",
        "system": "University of Edinburgh DataShare, figures 3 and 5, independent descriptive reanalysis",
        "finding": "With Aβ-containing homogenate, 224 of 413 spines with a doubling or more of the PS probe signal at 2 h remained visible at 24 h. A single high-signal cutoff cannot partition retained and lost spines perfectly.",
        "limits": "The cutoff is exploratory. Fluorescence does not identify a lipid mole fraction or a point of commitment. The data cannot establish long-term survival or recovery of an original synaptic current.",
        "constraints": [
            2,
            3,
            5,
            8,
            11
        ],
        "anchors": [
            {
                "label": "raised signal",
                "value": 413,
                "unit": "spines"
            },
            {
                "label": "raised signal retained",
                "value": 224,
                "unit": "spines"
            }
        ]
    }
]


# The observation is literature context. The scope describes a Tier 2 test.
BENCHMARK_EVIDENCE = [
    {
        "id": 1,
        "name": "Acute synaptic impairment",
        "observed": "Mouse LTP decreased under a specific aged nanomolar preparation. A picomolar preparation increased it.",
        "sources": [
            "B01",
            "B02",
            "B04",
            "B05"
        ],
        "scope": "Compare responses to induction under matched baseline and challenge. Report the preparation and units. Cell death needs an independent viability measure."
    },
    {
        "id": 2,
        "name": "Washout and loss",
        "observed": "A short challenge can permit fast recovery. Material can remain after an exchange. Lost density can return.",
        "sources": [
            "B03",
            "B04",
            "B06",
            "B07",
            "B08",
            "B52"
        ],
        "scope": "Track transmission, exposed PS and structural identity separately. Chronic injury granting a universal irreversible state would overstate this evidence."
    },
    {
        "id": 3,
        "name": "Weak synapse, active circuit",
        "observed": "Receptor removal, high activity and low activity all occur. PV responses vary with age and strain.",
        "sources": [
            "B09",
            "B11",
            "B12",
            "B13",
            "B33",
            "B53"
        ],
        "scope": "Test AMPAR efficacy and recurrent activity in the same simulated circuit. A rate increase alone cannot establish bursts or hypersynchrony."
    },
    {
        "id": 4,
        "name": "Tau dependence",
        "observed": "Genetic reduction can reduce seizures without requiring lower Aβ. Combined pathology can instead silence neurons.",
        "sources": [
            "B14",
            "B15",
            "B16",
            "B17"
        ],
        "scope": "Clamp Aβ and inputs during a tau perturbation. Treat any direction of network change as conditional on the specified state."
    },
    {
        "id": 5,
        "name": "Neighbor divergence",
        "observed": "Local injury and synaptic PS heterogeneity occur, including localized changes in calcium and tau.",
        "sources": [
            "B08",
            "B25",
            "B29",
            "B32",
            "B33",
            "B40",
            "B53",
            "B54"
        ],
        "scope": "Compare neighbors sharing the same shaft and input. Geometry alone determining fate, and the precise threshold, remain hypotheses."
    },
    {
        "id": 6,
        "name": "Glutamate spillover",
        "observed": "Impaired clearance and increased extrasynaptic currents are observed. Altered release and flux-independent signaling provide alternatives.",
        "sources": [
            "B18",
            "B19",
            "B20",
            "B21"
        ],
        "scope": "Report concentration, timing and separate receptor currents. Do not equate spatial location with a unique receptor type or survival signal."
    },
    {
        "id": 7,
        "name": "Energy dependence",
        "observed": "Local synthesis, transport costs and ATP-sensitive flippases are documented. Focal dendritic activity can leave ATP stable.",
        "sources": [
            "B22",
            "B23",
            "B27",
            "B30",
            "B45",
            "B46",
            "B50"
        ],
        "scope": "Test local depletion against a well-supplied shaft. A shared pump-failure concentration or a sharp transition is a prediction."
    },
    {
        "id": 8,
        "name": "PS, complement and uptake",
        "observed": "PS can normalize in stressed neurons. PS, complement and CD47 participate in recognition. Some contacts lose only a fragment.",
        "sources": [
            "B24",
            "B29",
            "B31",
            "B32",
            "B33",
            "B34",
            "B35",
            "B53",
            "B54"
        ],
        "scope": "Record tagging, clearing, engagement, completed removal and function separately. A common PS-duration rule for human AD has no direct calibration here."
    },
    {
        "id": 9,
        "name": "Lipid environment",
        "observed": "Human genotype associations and membrane sensitivity in simplified systems support a context effect.",
        "sources": [
            "B36",
            "B37",
            "B47",
            "B48"
        ],
        "scope": "Change one physical modifier at fixed nominal burden and separately vary clearance. Neither variable is the complete APOE genotype."
    },
    {
        "id": 10,
        "name": "Pause and restart",
        "observed": "Fast effects, retention of material and lasting population changes are separately documented.",
        "sources": [
            "B03",
            "B04",
            "B07",
            "B44"
        ],
        "scope": "The three stories, 90-day schedule, days 1.5–5.5 and a within-person ordering are synthetic probes. No cited human study establishes those signatures."
    },
    {
        "id": 11,
        "name": "Time scales",
        "observed": "The cited experiments range from millisecond glutamate clearance to days of remodeling.",
        "sources": [
            "B03",
            "B06",
            "B07",
            "B08",
            "B18",
            "B22",
            "B41"
        ],
        "scope": "Keep the time scales distinct. Measurements from different preparations cannot specify a unique multiscale trajectory."
    },
    {
        "id": 12,
        "name": "Order-sensitive intervention",
        "observed": "Individual manipulations change recognition, inhibition or synaptic measures in particular preparations.",
        "sources": [
            "B12",
            "B15",
            "B31",
            "B33",
            "B34",
            "B44",
            "B46"
        ],
        "scope": "Every ranking of intervention orders is a model prediction. Compare equal time and intensity, include untreated controls and separate order effects from first-step delay."
    }
]


# Recomputed from the public data linked by B54. Counts use [retained, total].
# All data-derived inferences are Tier 2. They are distinct from solver outputs.
PUBLIC_SPINE_CHECK = {
    "ps_records": 2959,
    "activity_records": 1513,
    "common_slices": 0,
    "+": {
        "retained_total": [
            1201,
            1831
        ],
        "animals": 12,
        "slices": 14,
        "signal_rise": {
            "1": [
                224,
                413
            ],
            "2": [
                47,
                81
            ],
            "0.25": [
                787,
                1273
            ],
            "0.5": [
                569,
                954
            ],
            "1.5": [
                88,
                169
            ]
        },
        "astrocyte_contact": {
            "Y": [
                612,
                846
            ],
            "N": [
                589,
                985
            ]
        },
        "metrics": {
            "DelPsVue_Pre": {
                "errors": 624,
                "auc": 0.58967395,
                "best_balanced": 0.57017895
            },
            "DelPsVue": {
                "errors": 588,
                "auc": 0.61053619,
                "best_balanced": 0.57993008
            },
            "PSVue_2h_mean": {
                "errors": 599,
                "auc": 0.60017908,
                "best_balanced": 0.58503033
            },
            "PSVue_PRE_mean": {
                "errors": 629,
                "auc": 0.53919023,
                "best_balanced": 0.53508386
            }
        },
        "min_errors_allowing_one_cut_per_slice": 505,
        "slices_auc_above_half": 14,
        "animals_with_doubled_survivor": 11,
        "animals_doubled_less_retention": 11,
        "animals_near_more_retention": 11,
        "mean_held_animal_balanced": 0.57852564
    },
    "-": {
        "retained_total": [
            889,
            1128
        ],
        "animals": 6,
        "slices": 10,
        "signal_rise": {
            "1": [
                15,
                24
            ],
            "2": [
                0,
                1
            ],
            "0.25": [
                243,
                326
            ],
            "0.5": [
                95,
                133
            ],
            "1.5": [
                2,
                6
            ]
        },
        "astrocyte_contact": {
            "Y": [
                503,
                629
            ],
            "N": [
                386,
                499
            ]
        }
    }
}


# The two structural tables and the activity table have stable release hashes.
# Raw tables remain with the investigators. No files are created on replay.
PUBLIC_SPINE_FILES = [
    [
        "Fig3Data_GCFD_del_Hz_Hz_sex.csv",
        "ce19e4b7-8e7b-4ff3-960c-be142caf8176",
        "b261b35a06b6c9c6cae1160658893a4bbe5dd6afb5498b55aed9d502a7f00e51"
    ],
    [
        "Fig5Data_PsVue_changes.csv",
        "f775cb6a-99ed-4777-829a-3ecf52ef96cf",
        "6bc22861a85efa547884795266b82aa61179ebee2f3675388e3dbfe8f748d42c"
    ],
    [
        "Fig5Data_PsVue_survival.csv",
        "9bb143ee-4e37-4d85-a2eb-68ddc8c17be6",
        "6a56b1698ca3c4f9c4b3213dec6348ce234822541a54b2e54cc92b76b8862524"
    ]
]


def _single_cut(rows):
    """High score predicts loss. Count pairs and exhaust all cutoff partitions."""
    from itertools import groupby

    ordered = sorted(rows)
    pos = sum(lost for _, lost in ordered)
    neg = len(ordered) - pos
    if not pos or not neg:
        raise ValueError("Both outcomes are required")
    low_pos = low_neg = concordant_twice = 0
    best, cutoff = pos * neg, float("-inf")
    errors = neg
    for value, group in groupby(ordered, key=lambda pair: pair[0]):
        labels = [lost for _, lost in group]
        n_pos = sum(labels)
        n_neg = len(labels) - n_pos
        concordant_twice += n_pos * (2 * low_neg + n_neg)
        low_pos += n_pos
        low_neg += n_neg
        errors = min(errors, low_pos + neg - low_neg)
        cost = low_pos * neg + (neg - low_neg) * pos
        if cost < best:  # lowest cut in case of a tie
            best, cutoff = cost, value
    return dict(errors=errors, cutoff=cutoff,
                balanced=1 - best / (2 * pos * neg),
                auc=concordant_twice / (2 * pos * neg))


def public_spine_check(activity, ps, counts):
    """Analyze lists of csv.DictReader records for the three source files."""
    from collections import Counter
    from statistics import mean

    def animal(r):
        return r["Animal_ID"]

    def key(r):
        return animal(r), r["Slice_ID"]

    def by(rows, func):
        out = {}
        for r in rows:
            out.setdefault(func(r), []).append(r)
        return out

    def retained(row):
        return int(row["Survived_at_24h"] == "Y")

    def change(row):
        a, b = float(row["PSVue_PRE_mean"]), float(row["PSVue_2h_mean"])
        value = (b - a) / a
        if abs(value - float(row["DelPsVue_Pre"])) > 1e-10:
            raise ValueError("Relative signal is inconsistent")
        return value

    def codes(rows):
        return [(change(r), 1 - retained(r)) for r in rows]

    def count(rows):
        return [sum(map(retained, rows)), len(rows)]

    unique = {(key(r), r["ROI"]) for r in ps}
    if len(unique) != len(ps) or set(r["Survived_at_24h"] for r in ps) != {"Y", "N"}:
        raise ValueError("Verify contact identifiers and survival labels")
    tab = Counter()
    for r in ps:
        change(r)
        tab[key(r), r["Abeta"], r["Astrocyte_contact"], retained(r)] += 1
    summary = Counter()
    for r in counts:
        for i, f in enumerate(("Lost", "Survived")):
            summary[key(r), r["Abeta"], r["Astrocyte_contact"], i] += int(r[f])
    if tab != summary:
        raise ValueError("Individual rows disagree with the separate survival table")

    result = dict(ps_records=len(ps), activity_records=len(activity),
                  common_slices=len(set(map(key, ps)) & set(map(key, activity))))
    for group in ("+", "-"):
        subset = [r for r in ps if r["Abeta"] == group]
        animals = by(subset, animal)
        slices = by(subset, key)
        thresholds = {str(c): count([r for r in subset if change(r) >= c])
                      for c in (.25, .5, 1, 1.5, 2)}
        contact = {c: count([r for r in subset if r["Astrocyte_contact"] == c])
                   for c in ("Y", "N")}
        result[group] = dict(retained_total=count(subset), animals=len(animals),
                             slices=len(slices), signal_rise=thresholds,
                             astrocyte_contact=contact)
        if group == "-":
            continue
        tests = {}
        for metric in ("DelPsVue_Pre", "DelPsVue", "PSVue_2h_mean", "PSVue_PRE_mean"):
            fit = _single_cut([(float(r[metric]), 1 - retained(r)) for r in subset])
            tests[metric] = dict(errors=fit["errors"], auc=round(fit["auc"], 8),
                                 best_balanced=round(fit["balanced"], 8))
        grouped = [_single_cut(codes(rows)) for rows in slices.values()]
        separate = sum(q["errors"] for q in grouped)
        above = sum(q["auc"] > .5 for q in grouped)
        # One animal per holdout. The held animal never sets its own cutoff.
        held = []
        high_survives = 0
        high_worse = 0
        contact_better = 0
        for ident, rows in animals.items():
            train = [r for r in subset if animal(r) != ident]
            cut = _single_cut(codes(train))["cutoff"]
            tn = sum(x <= cut and not y for x, y in codes(rows))
            tp = sum(x > cut and y for x, y in codes(rows))
            n = sum(map(retained, rows))
            held.append(.5 * (tn / n + tp / (len(rows) - n)))
            high = [retained(r) for r in rows if change(r) >= 1]
            low = [retained(r) for r in rows if change(r) < 1]
            high_survives += int(any(high))
            high_worse += int(mean(high) < mean(low))
            close = [retained(r) for r in rows if r["Astrocyte_contact"] == "Y"]
            far = [retained(r) for r in rows if r["Astrocyte_contact"] == "N"]
            contact_better += int(mean(close) > mean(far))
        result[group].update(metrics=tests,
              min_errors_allowing_one_cut_per_slice=separate,
              slices_auc_above_half=above, animals_with_doubled_survivor=high_survives,
              animals_doubled_less_retention=high_worse, animals_near_more_retention=contact_better,
              mean_held_animal_balanced=round(mean(held), 8))
    return result


def verify_public_tables():
    """Opt-in retrieval from the university archive. No raw records are saved."""
    import csv
    import hashlib
    import io
    from urllib.request import urlopen

    def read(record):
        name, code, expected = record
        url = f"https://datashare.ed.ac.uk/bitstreams/{code}/download"
        with urlopen(url, timeout=30) as reply:
            raw = reply.read(475_000)
        if hashlib.sha256(raw).hexdigest() != expected:
            raise ValueError(f"{name} has changed or could not be retrieved")
        return list(csv.DictReader(io.StringIO(raw.decode("utf-8-sig"))))
    return public_spine_check(*(read(item) for item in PUBLIC_SPINE_FILES))


if __name__ == "__main__":
    import argparse
    import json
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-public", action="store_true",
                        help="read the three Edinburgh tables in memory and compare the summary")
    args = parser.parse_args()
    if args.check_public:
        if verify_public_tables() != PUBLIC_SPINE_CHECK:
            raise SystemExit("Public aggregate check failed")
        print("Verified the three public tables and all saved aggregate values.")
    print(json.dumps(PUBLIC_SPINE_CHECK, indent=2))
