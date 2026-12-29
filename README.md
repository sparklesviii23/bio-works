<img src=".github/assets/hairpin.svg" width="100%" alt="Bio Works by Pomirleanu Vlad-Andrei. Four arcs connect eight of thirteen stars to form an RNA hairpin.">

**Bio Works** is a collection of my research studies in biology. It brings together papers, mathematical proofs, data and software for checking the results.

<p align="center">
  <a href="#cardiovascular-science">Cardiovascular science</a>　✦　<a href="#hematology-and-oncology">Hematology and oncology</a>　✦　<a href="#molecular-biology">Molecular biology</a>　✦　<a href="#neuroscience">Neuroscience</a>　✦　<a href="#theoretical-biology">Theoretical biology</a>
</p>

## Study index

The [studies directory](studies/) is organised by **field → topic → study**. Each title opens the study folder. Its README explains the question, summarises the findings and links to the relevant files.

<!-- Add one row per study under its field. Link to the folder and keep the scope to one sentence. -->

### Cardiovascular science

| Study | Scope |
| :--- | :--- |
| [Aortic stenosis hemodynamics](studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics/) | First-principles fluid mechanics, 27 Lean 4 theorems, referral collapse (77.6% to 19.3%), blinded Viterbi Doppler, mixed AS+AR ODEs, and validation across 7 real-patient cohorts (N=1,105) and 309 3D CFD flows. |
| [Atrial fibrillation ablation topology](studies/cardiovascular-science/cardiac-electrophysiology/afib-ablation-rotor-topology/) | Topological wave-stability Lean 4 proofs, 2D/3D cardiac reaction--diffusion PDEs, epicardial Marshall bypass and stiff-LA bounds explaining 40% AF ablation failure. |
| [Cardiac VUS, penetrance and twin bifurcation](studies/cardiovascular-science/cardiac-genetics-biophysics/cardiac-vus-biophysics/) | Multi-state 3D structural biophysics, splicing bounds, incomplete penetrance and identical-twin bifurcation in inherited cardiac disease. |
| [Coronary plaque rupture and wire-free FFR](studies/cardiovascular-science/coronary-hemodynamics/coronary-plaque-rupture-ffr-physics/) | Nonlinear Young--Tsai hemodynamics, Glagov fibrous-cap rupture stress, microvascular FFR masking, Lean 4 proofs and dual-axis risk triage. |
| [HFpEF diastolic filling-pressure physics](studies/cardiovascular-science/diastolic-hemodynamics/hfpef-diastolic-filling-physics/) | Four-chamber diastolic wave mechanics, 14 Lean 4 theorems, pre-capillary PAH gating, MR continuity de-loading, 1-minute PLR, and 16-cohort international cath validation resolving the $E/e'$ gray zone in HFpEF. |
| [Physics of blood](studies/cardiovascular-science/hemorheology/blood-physics-open-questions/) | Blood flow in small vessels, clot formation and delays in blood cell production. |
| [Pulmonary hypertension](studies/cardiovascular-science/pulmonary-vascular-disease/pulmonary-hypertension/) | Mathematical models, checks of published calculations and comparisons across tissues. |

### Hematology and oncology

| Study | Scope |
| :--- | :--- |
| [AML latency identifiability and clonal dynamics](studies/hematology-oncology/myeloid-malignancies/aml-latency-identifiability/) | Nine Lean 4 theorems, five-model lifespan competition (M0--M4), falsification of non-expanding two-hit AML models (3.25× cap vs. 7.18× SEER), 629-fold within-person single-cell branch takeover, and stochastic observational-equivalence limits on the 50-year AML latency question. |
| [KRAS G12C, G12D and pan-RAS 3D resistance-escape map](studies/hematology-oncology/ras-signaling/kras-resistance-escape-map/) | Four-state zero-fit 3D biophysics across 6 clinical drugs (AUROC 0.969 across 65 pairs), 5.0× RAF1 fitness barrier on tri-complex glues (3,453 Weng DMS mutants), 10 Lean 4 theorems, nucleotide-cycling & CYPA stoichiometric ceiling ODEs, OFF+ON minimax combos (-83% to -98.4%), gnomAD v4.1 pharmacogenetics, and Two-Axis clinical triage. |
| [Leukemia and MDS early detection](studies/hematology-oncology/myeloid-malignancies/leukemia-early-detection/) | Clonal dynamics, 12 Lean 4 proofs, ~40% MDS sequencing-triage savings, schedule-invariant Ornstein--Uhlenbeck CBC baselines across 523,844 counts, and cross-sequencer plasma 5hmC epigenomics across 15 cohorts (>155,000 individuals). |
| [Menin inhibitor 3D resistance-escape map](studies/hematology-oncology/myeloid-malignancies/menin-resistance-escape-map/) | Zero-fit 3D rotatable-tail biophysics across 2,413 MEN1 pocket mutants (Ki r=0.766, unseen cellular AUC=0.867), 10 Lean 4 theorems, 64--74% base-editor transversion blind spot, minimax 2-drug combinations (-92% covalent / -60% clinical), G331D PROTAC kinetics, gnomAD v4.1 pharmacogenetics, and Two-Axis clinical triage. |

### Molecular biology

| Study | Scope |
| :--- | :--- |
| [Combinatorial RNA design](studies/molecular-biology/rna-design/rna-designability/) | Which structures can be the unique best fold of an RNA sequence. |
| [Complexity of RNA design](studies/molecular-biology/rna-design/rna-complexity/) | How the rules for pairing bases affect the difficulty of finding a design. |
| [Eterna100 and ArchiveII](studies/molecular-biology/rna-design/eterna-open/) | Which benchmark targets have a solution under a specified energy model. |
| [Five frontiers of RNA design](studies/molecular-biology/rna-design/rna-grand-frontiers/) | How mutations, temperature and interactions between molecules affect folding. |
| [Folding and occupancy](studies/molecular-biology/rna-design/rna-canonical-occupancy-folding/) | Verified folding algorithms and limits on the probability of a given fold. |
| [Freezing of random RNA](studies/molecular-biology/rna-statistical-mechanics/random-rna-freezing/) | How the depth of a fold grows with chain length at low temperature. |
| [Modified nucleotides](studies/molecular-biology/rna-design/rna-mod-and-knots/) | Effects of chemical modifications, complex pseudoknots and additional pairing rules. |
| [RNA switches and pseudoknots](studies/molecular-biology/rna-design/rna-switches-and-knots/) | Sequences with two prescribed states and structures with crossing base pairs. |
| [Turner thermodynamics](studies/molecular-biology/rna-design/turner-designability/) | RNA design when neighbouring pairs and loops contribute to the folding energy. |

### Neuroscience

| Study | Scope |
| :--- | :--- |
| [Alzheimer's multi-scale cascade, synaptic pruning and ARIA-E identifiability](studies/neuroscience/alzheimers-disease/amyloid-paradox-identifiability/) | Twelve Lean 4 cascade ceilings (AM1--AM12), real human brain atlases (DLBS, Mayo, GTEx, 5.28M SEA-AD, 1.03M ROSMAP, 319k Yang vascular cells), ANO3 and synaptic-flicker scaling bounds, neural-network memory recovery, and nonlinear ARIA-E timing and capillary-route analysis. |
| [CLARITY AD sex-difference screening-gate mechanism](studies/neuroscience/alzheimers-disease/sex-difference-clarity-ad/) | Mathematical and simulation analysis of how verbal-memory enrollment without tau PET shifts baseline biological stage on a saturating tau curve, contrasting CLARITY AD with tau-stratified TRAILBLAZER-ALZ 2. |
| [Synaptic memory](studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/) | How much information a synapse retains about one input as later inputs arrive. |

### Theoretical biology

| Study | Scope |
| :--- | :--- |
| [The Shannon capacity of living matter](studies/theoretical-biology/information-theory/shannon-model/) | Limits on information storage in DNA and RNA under folding and coding constraints. |

## File guide

| Material | Usual location within a study |
| :--- | :--- |
| Paper and source text | `paper.pdf` or `paper/`, with the corresponding LaTeX source |
| Proofs and certificates | `proofs/` or `formal/` |
| Analysis and verification programs | `code/`, `src/` or `tools/` |
| Data, result tables and run records | `data/`, `results/` or `logs/` |

Some studies share files. For the [RNA design collection](studies/molecular-biology/rna-design/), keep the study folders together when running the checks.

## Credit and reuse

© 2026 **Pomirleanu Vlad-Andrei**. The original work in Bio Works is protected by copyright and shared under two licences.

- **[MIT](LICENSE)** covers software and formal proof code. Keep the copyright and permission notices with copies or substantial portions of the software.
- **[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)** covers papers, written proofs, figures and other original research materials. When sharing them, credit the author, link to the source and licence, and indicate any changes.

If a study helps with your work, please cite the paper or release you used. For a particular proof, figure or calculation, a link to the exact file or revision helps others find it too.

The [licence terms](LICENSE) explain the scope of each licence. Study-specific notices take precedence, and third-party material keeps its own terms. For questions about credit or permission for another use, [please get in touch](https://github.com/sparklesviii23/bio-works/issues/new).

<p align="center">
  <a href="#study-index">Study index ↑</a>　✦　<a href="https://sparklesviii23.github.io/bio-works/">Project site</a>　✦　<a href="https://sparklesviii23.github.io/bio-works/rna-designability/">RNA companion</a>
</p>
