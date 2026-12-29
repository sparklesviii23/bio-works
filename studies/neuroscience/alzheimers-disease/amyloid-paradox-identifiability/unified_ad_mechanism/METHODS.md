# Methods and reproduction

[INFERRED PHYSICAL BOUND] **Scope.** This is a falsification study with a coupled numerical experiment. The structural measurements, human contrasts and clinical summaries constrain separate links. No dataset followed a human from molecular events through the eventual fate of an identified memory. Observed associations, fitted mappings and hypothetical mechanisms are kept separate. The physical-bound label covers calculated associations and analytical limits, including uncertainty, without granting them causal status.

## Reproduce the analysis

[INFERRED PHYSICAL BOUND] Open [lab.html](lab.html) directly in a modern browser. It contains the data and solver and needs no server. To reproduce the analysis from the frozen inputs run the following command inside the project.

```sh
./run.sh
```

[INFERRED PHYSICAL BOUND] The script uses PYTHON if specified, a local .venv, the existing sibling trajectories environment if available, then python3. It works offline with Python 3.12, [pinned packages](requirements.txt) and either the system Chrome application on macOS or installed Playwright Chromium. On another machine the one-time setup can use the commands below. The install step requires network access. The analysis does not.

```sh
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
PLAYWRIGHT_BROWSERS_PATH="$PWD/.cache/pw" .venv/bin/python -m playwright install chromium
./run.sh
```

[INFERRED PHYSICAL BOUND] [verify_inputs.py](verify_inputs.py) checks [94 frozen inputs and plan records](INPUTS.sha256). [run.sh](run.sh) regenerates module results before the top-level experiments, the figures, the standalone document and pytest. [Browser checks](browser_check.py) launch an offline context, record all requests, exercise controls, compare 30 parameter settings to Python, check mobile width and save desktop/mobile screenshots in .tmp. The numerical comparison covers all scalar states, six tau observations and six clinical values. [bundle.py](bundle.py) rebuilds the ZIP and SHA256SUMS. Run `shasum -a 256 -c SHA256SUMS` on an unmodified extraction. Statistical rounding and font backends can differ across platforms.

[INFERRED PHYSICAL BOUND] The read-only starting evidence comprised the four reports in full_mechanism_lab, the adult exon 3 analysis, PS recovery verification, restoration study and mechanism discovery report. Their main constraints were uncertain culture baseline matching, distinct activity and spine endpoints, unresolved combined amyloid/ANO3 effects, weak transfer of normative connectivity to longitudinal tau, and non-unique MRI and memory explanations. The earlier mechanism discovery test found no advantage of structural connectivity over rewired controls in 30 longitudinal aging participants. Here the network supplies a test geometry only.

| Source family | Files and interpretation |
|---|---|
| [OBSERVED 3D STRUCTURE] | [Channel source manifest](channel/sources.csv) and [interface manifest](interfaces/data/manifest.csv). Nine plus fourteen experimental deposits. Each manifest includes chain identifiers and coordinate checksums. [Channel methods](channel/README.md) and [interfaces methods](interfaces/README.md) detail missing atoms, constructs, alignment, ion and alternate-state controls. |
| [IN-SILICO SIMULATION] | The [channel manifest](channel/sources.csv) also records ten AlphaFold v6 coordinate files from the human proteome archive. Eight ITPR1 windows overlap and do not constitute an experimental tetramer. The browser displays the local fragment and the TM4–8 Cα alignment positions. Segments are joined only across consecutive residue numbers and short distances. No rigid full-length tau structure is assigned. |
| [OBSERVED HUMAN SINGLE-CELL/TISSUE] | [Adult methods](tissue/README.md), [plan](tissue/PLAN.md), [extension](tissue/EXTENSION.md), [source ledger](tissue/data/source_ledger.csv). Offline analysis starts from reduced expression and count tables, plus published statistics. Public acquisition scripts are separate and may depend on prior extracts and additional libraries. The plan was timestamped locally with known exploratory evidence disclosed. |
| [OBSERVED BIOCHEMISTRY/PRECLINICAL] | [Gold annotation manifest](interfaces/data/gold_manifest.csv) and [mouse workbook](data/2E-F.xlsx). The latter and [mask contrasts](data/mask_contrasts.csv) are frozen from full_mechanism_lab/inputs and results. The workbook is re-read. The earlier full masking analysis is carried forward as a summary. |
| [OBSERVED HUMAN TRIAL] | [Trial endpoints](data/trials.csv) were transcribed from the [human ledger](HUMAN.md). The [CLARITY visits](data/clarity.csv), [MRI](data/volume.csv), [registry](data/registry_volumes.csv) and [withdrawal](data/washout.csv) data are frozen copies of full_mechanism_lab/clinical/data, with [source key](data/VOLUME_SOURCES.md). Missing visits remain missing. |
| [OBSERVED HUMAN GENETICS/CASE] | [Source and assay parameters](data/anchors.csv) include reported ages as context. They supply no fitted APOE protection rate. The [human ledger](HUMAN.md) links the studies. |
| [IN-SILICO SIMULATION] | [Memory counts](data/memory.csv) and [marker validation](data/marker_validation.csv) are frozen model summaries from full_mechanism_lab/results. The [68-region structural matrix](data/strucMatrix_ctx.csv) and [labels](data/strucLabels_ctx.csv) are the earlier copies of the [ENIGMA HCP files](https://github.com/MICA-MNI/ENIGMA). The earlier simulated counts enter as frozen inputs. The original memory networks are not rerun. |

## 1. Spine dynamics

[IN-SILICO SIMULATION] [mechanism.py](mechanism.py) and [solver.js](solver.js) implement the same equations separately. Unless linked to a source, rates, units of effective activity, weights, response shapes and bridge coefficients are scenario choices. The illustrative reference has no direct conversion from a measured number of transcripts or a molecular distance to a physiological rate.

[IN-SILICO SIMULATION] In a repeated challenge, the relative drive D is stress × (1 − clearance) × tau coupling. A square input oscillates between 1 for 12 seconds and 0.04 for 108 seconds. The glutamate proxy G relaxes toward D × (0.25 + 0.75A) × (1 − 0.55b) × input / U, with time constant 4/U seconds. A denotes excitability, U EAAT2 capacity and b braking. This is a low-substrate approximation to uptake, without receptor saturation in the clearance term. IP₃ drive I relaxes to G²/(0.36 + G²) over ten seconds. The local calcium target combines a fast extrasynaptic component 0.32G/(0.65+G) with a metabotropic component determined by ER release.

[IN-SILICO SIMULATION] Let R be normalized ER content and J = 0.012 × open probability × ITPR1 gain × I × R × calcium coupling. ER refill has time constant 40 seconds with outward flux J. Excess C in µM relaxes to 0.32G/(0.65+G) + 520J over three seconds. Initial R = 1 and other states zero. Opening proxies are the [lymphoblast means](https://pmc.ncbi.nlm.nih.gov/articles/PMC2898196/), averaged equally for controls. They are conditional recordings at 10 µM IP₃ and 1 µM Ca²⁺. They do not measure mutation-specific ER calcium in human spines. This is a driven ODE, with no atomistic conduction estimate.

[IN-SILICO SIMULATION] During each two-second step use exponential relaxation for G, I, ER refill and C in that order, subtracting J × step from R. For exposed lipid fraction x use dx/dt = k(1−2x) − fx in minutes, integrated exactly for frozen rates. Here k = 0.18 × g × C/(K+C), f = ln(2)/recovery time. The 1.1 µM K comes from [murine ANO6 lipid measurements](https://pmc.ncbi.nlm.nih.gov/articles/PMC6414204/). The four-minute reference is a population proxy from [W3 cell experiments](https://pmc.ncbi.nlm.nih.gov/articles/PMC9597894/). Human ANO3 kinetics remain unmeasured in these systems. For a sustained C starting at zero exposure, a chosen threshold θ is reached only below x∞ = k/(2k+f), after −log(1−θ/x∞)/(2k+f). For repeated pulses solve by bracketing drive on [0,8]. Threshold 0.10 is a sensitivity convention.

[IN-SILICO SIMULATION] Direct ANO3 coupling sets g = 0.46 + 0.54 × ANO3 remaining. Its size deliberately approximates the reported knockdown under the reference conditions. Indirect coupling sets g = 1 and multiplies J by ANO3 remaining. The null disables both dependencies. A matched-output experiment adjusts the remaining indirect gain to reproduce the direct mean. The one-second integration changes mean exposure by under 0.3% relative at reference. [Time-step checks](results/truncation.csv) · [Time series](results/pulses.csv). [bridges.py](bridges.py) transfers the 2N/1N polymer encounter ratio both directly and inversely alongside a null. This does not assume proximity is a biochemical cause. A direct KCNT1 mechanism has no calibrated synaptic conductance here.

## 2. Binding and the circuit

[OBSERVED BIOCHEMISTRY/PRECLINICAL] [Greven et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC11721465/) provide apparent APOE4 binding Kd of 281 nM versus 643 for R47H, APOE3 of 440 nM for common TREM2 and an oligomer estimate of 42 nM. [R47H signaling](https://pmc.ncbi.nlm.nih.gov/articles/PMC8233372/) and [APOE-mediated uptake](https://pmc.ncbi.nlm.nih.gov/articles/PMC4646257/) caution against identifying purified binding with productive clearance.

[IN-SILICO SIMULATION] Use activities e = [APOE]/Kd, a = [oligomer] × (1 − clearance)/42, s = 24 × mean PS / assumed R47H penalty. Ambient values 300 and 24 nM are illustrative values, without claims about free concentration at a synapse. The APOE4 mutant/reference ratio is transferred to other APOE backgrounds solely for sensitivity. The PS penalty takes 1, 2 or 4 in the binding sweep. For co-binding weight w = 1 − overlap, the partition function is

```text
Z = 1 + e + a + s + ws(e+a)
P(PS) = s[1+w(e+a)] / Z
P(E) = e(1+ws) / Z
P(A) = a(1+ws) / Z
P(dual) = ws(e+a) / Z
```

[IN-SILICO SIMULATION] The dimensionless free energy is −log Z. The three occupancies count dual complexes twice. The mass test therefore adds empty probability and subtracts dual probability. For the [order challenge](results/sequence_check.csv), weights B and C for prebound and second ligand predict fractional reduction B/(1+B+C) at simultaneous equilibrium. Matching the two sequential results requires effective retention multipliers 0.736 and 0.020, respectively. Washout, multivalency and kinetic trapping are alternatives. Two inhibition percentages cannot identify PS competition. These are apparent biochemical constants, with no fit to membrane avidity.

[IN-SILICO SIMULATION] Recognition drive M = gate × [0.76 P(PS) + 0.24 C3 × x̄/(x̄+0.06)]. C3 is an effective complement multiplier, independent of the TREM2 binding partition. The observed astrocyte RNA ratios enter two sensitivity arms as hypothetical multipliers. Micro-PVM expression is a falsification check, never a calibration of engulfment.

[IN-SILICO SIMULATION] The [circuit](results/circuit.csv) starts with healthy H = 1. Let Q denote quiet, X noisy and E the inhibition deficit. Excess activity y is A(1−b) times the positive part of (4X−0.86Q)/(H+Q+X) + 0.40E. E relaxes toward y/(1+y) over 14 hours. Healthy contacts enter disturbance at hourly rate 0.24 × mean C × (1+0.35y), noisy probability min(0.85, 0.18+0.22A(1−b)+0.09y). Removal intensity Gm = 0.27M × [1−exp(−max(0,t−15)/7)]. Quiet/noisy recovery rates are 0.042 and 0.013 + 0.048 × efficacy × b. Corresponding removal rates are 0.0018 + 0.2Gm and 0.0018 + Gm. The preference for removing noisy contacts is an assumption. Each half-hour update divides exponential exits between competing rates and conserves H+Q+X+both lost fractions. Circuit activity feeds disturbance and tau release. A separate excitability setting changes glutamate drive. No recursive molecular feedback was inferred.

[IN-SILICO SIMULATION] Usefulness = H(1−tax × b). In the [paired sweep](results/sweep.csv), a strategy succeeds if usefulness increases and final excess does not increase against its own reference. The brake directly reduces input and excess, so this test favors it. Results differ from earlier experiments because the lipid step, receptor competition, recovery, loss hazards, parameter distributions and cost definition changed. Seed 77201 yields 512 independent shared profiles with uniform ranges specified in [experiments.py](experiments.py). [Rank sensitivities](results/sensitivity.csv) are descriptive. No frequencies represent treatment probabilities.

## 3. Electrical enrichment, recall and clinical change

[IN-SILICO SIMULATION] The [human and mouse ledger](HUMAN.md) specifies observed endpoints, the single-contact event analysis and its simulated control. Screening examples assign a sensitive fraction π, sensitivity s and specificity c. Selection frequency is m = πs+(1−π)(1−c). The responder fraction among positives is πs/m. The conditional improvement Δ is the corresponding mixture of subgroup changes on a hypothetical CDR-SB axis. The worked example assumes +0.55 among responders and −0.15 among others. No Stroop-to-CDR-SB conversion is made.

[IN-SILICO SIMULATION] With antibody slowing S = 0.451/1.663, add (1−S)(1−overlap)Δ/1.22 for the selected group and multiply only that increment by m for a population policy. This transfer assumes a common fractional effect on residual decline across separate trials. The four-arm circuit test instead defines interaction as combination − clearance − braking + clearance × braking. The two calculations answer different questions.

[IN-SILICO SIMULATION] For a specified functional loss interpolate earlier HCP-structured random-lesion restoration fractions across 50%, 60%, 70%, 75%, 85% and 95% loss. A linear mixture of the silent-template and damaged-core scenarios gives mᵣ. These share eligible item counts. Copies and excitability tags appear as controls. This mixture is a modeling assumption. It does not derive engram identity from MRI. At 75% loss, 300 initially accessible items became inaccessible in the earlier simulation. A shuffled copy recovered zero. The [previous cue-stability readout](data/marker_validation.csv) scored 0.757 versus 0.746 within-network shuffle at pooled random loss.

[IN-SILICO SIMULATION] At each three-month observation let B = 0.28 × mean calcium + 0.23 × (1−usefulness) + 0.17 × mean excess + 0.32 × tau burden + tax × b × [1−min(1,A/2)]. These weights are unmeasured. Use the actual placebo course P(t) and compute CDR-SB change

```text
P(t) × {1 − L [(1 + mᵣ)/(1 + mᵣ,reference)] [1 − B(t)/B₀(t)]}
```

[IN-SILICO SIMULATION] Fix L so that 40% drive reduction alone reproduces the final 0.451-point gap. L is a gain and can exceed one. The observer is linear and allows out-of-range extrapolations. The no-input stress test is one such example. The reference challenge starts with 75% functional loss and equal substrate weights. The browser compares with one fixed reference. Sweeps and treatment interactions compare against untreated versions of their own profiles. The coupled model gives a 0.165 gap at week 27 versus 0.172 observed. A delayed alternative multiplies the proportional course by [week/(208+week)] normalized to its last value, giving 0.071. Both are inside all six pointwise intervals. Reusing the placebo trajectory and the last contrast is partial calibration, with no independent validation. [Time test](results/time_test.csv)

## 4. Threshold proof

[IN-SILICO SIMULATION] Let T denote intracellular seeding-capable burden, X extracellular seed, W a nonnegative column-stochastic connection matrix, b local reproduction, δ intracellular clearance, r active release including seed yield, u productive entry, c extracellular removal, h the amyloid-dependent drive. Multiplication by (1−T) is componentwise.

```text
dT/dt = (bT + uX + h)(1−T) − δT
dX/dt = rWT − (c+u)X
```

[INFERRED PHYSICAL BOUND] At h = 0 and rare seeds each template lasts 1/δ in expectation. It generates b/δ local descendants and r/δ extracellular units. With competing hazards the fraction reaching the productive state is u/(c+u). The next-generation operator is K = [bI + ruW/(c+u)]/δ. Nonnegative column-stochastic W has spectral radius one. Thus

**[INFERRED PHYSICAL BOUND] R₀ = ρ(K) = [b + ru/(c+u)]/δ.** The leading linear root satisfies (λ+δ−b)(λ+c+u) = ru. Its sign changes at one. If b ≥ δ, the local process alone reaches threshold. If u = 0, release cannot contribute. At equality the linear growth rate is zero and saturation matters. Ongoing drive can sustain burden below threshold. The proof assumes homogeneous coefficients and frozen activity. Heterogeneity, distal losses or contact-dependent entry generally require the full spectral radius.

[IN-SILICO SIMULATION] The defaults in years are b = 0.17, δ = 0.55, c = ln(2) × 365/11, r = 22 × 0.36 × (1+0.8 × mean excess), u = 0.96 × uptake × (0.4+0.6g). The default g = 1. For Christchurch g is the reciprocal of the Kd ratio in the facilitated branch or the ratio itself in the competing branch. The null holds g = 1. This deliberately aggressive transfer tests sign sensitivity. The bound-species, atom positions and case observations do not calibrate r, u or δ.

[IN-SILICO SIMULATION] The acute-to-clinical bridge uses one homogeneous compartment with T = 0.1, X = 0, h = 0.18 × mean C, and 540 successive steps of 1/360 year. It updates T first. The regional test removes self-edges, normalizes the HCP columns, seeds left entorhinal T = 0.01 and uses simultaneous Euler updates, 120 per year over 30 model years. It compares HCP against node relabeling, no spread and uniform mixing. The [eigenvalue tests](results/eigen.csv) check the threshold independently of the [regional time courses](results/withdrawal.csv). Topology changes spatial patterns but cancels out of this homogeneous threshold. No human Braak transition time was fitted.

## 5. What can be identified?

[INFERRED PHYSICAL BOUND] For linear measurements y = Ax the scalar vᵀx is uniquely determined over unrestricted latent states exactly when v is in the row space of A. Otherwise a null vector n exists with An = 0 but vᵀn ≠ 0, so x and x + εn can have identical observations but different targets. At interior feasible points ε can be chosen small enough to preserve positivity. [Rank test](results/rank.csv) checks the projection residual using a tolerance of 10⁻⁸.

[IN-SILICO SIMULATION] The MRI analysis conditions on total shrinkage. Columns are water, glia/plaque, synaptic and other neural contributions. Total = [1,1,1,1] and target = [0,0,1,1]. Diffusion contributes two rows per acquisition, [6,0,−1,−1] and [0.15,0,0.9,0.45]. PET, NfL, ratio and GFAP rows are [0,0,9,0], [0,0,0,17], [0,0.2,0.9,0.3] and [0,9,0,1]. These are signed percentage-point or standardized response scenarios. No single additional acquisition identifies the target. Diffusion with PET or NfL works algebraically, as does PET plus NfL if each is perfectly specific. Unknown offsets or loadings invalidate uniqueness. For example, latent fractions (0.6,0.4,0,0) and (0.3,0.2,0.3,0.2) have the same total. Unmeasured visit-specific biases equal to the negative difference of their predicted signals make every panel identical. This counterexample does not claim that such biases are typical.

[IN-SILICO SIMULATION] The memory state has five coordinates for density loss, excitability, synaptic stress, regional redundancy and the item-specific trace. Each of the four measurements sees one of the first four coordinates. All have zero loading on the last. Changing only that coordinate leaves every measured quantity unchanged. This establishes a limitation of that observation family. A direct item-specific experimental cue might change the measurement model.

[IN-SILICO SIMULATION] [diagnostic.py](diagnostic.py) enumerates 31 nonempty panels for MRI and 15 for recall. Balanced training, threshold and test sets have 12,000, 8,000 and 12,000 rows, seeds 5900, 9023 and 3410–3416. Within each task all panels share draws. Fisher linear discrimination uses pooled within-class covariance. Select panel within size on development AUROC. Freeze its weights and the 90th percentile of negative development scores, then evaluate rank AUROC with half credit for ties, sensitivity and false positive rate. Monte Carlo SE uses 12 disjoint blocks conditional on training. It measures sampling error under the simulator, excluding biological uncertainty. [Development selection](results/chosen.csv)

[IN-SILICO SIMULATION] MRI negatives have zero neural fraction. Positives draw 0.22–0.85 with 20–90% of this share synaptic. Water takes 20–94% of the remainder. For erased versus silent memory, differences in means of the first four coordinates are 0.76, 0.36, 0.78 and −0.92, latent SD 0.46 and PET gain nine. These separations were imposed without paired human labels. The 97.3% and 2.3% restoration fractions were **never** used as clinical sensitivities, prevalence or class labels.

[IN-SILICO SIMULATION] Noise uses the paired 8.5% PET SD, √2 times reported single-visit diffusion CoVs and √[2(CVₐ²+CVᵢ²)] for plasma, approximating independent visits. CSF ratio, EEG and connectivity SDs of 0.85, 0.95 and 0.8 are assumptions in standardized units. A shared normal deviate has loading 0.35 and residual SD √(1−0.35²). [Noise table](results/noise.csv) · [Published measurement sources](HUMAN.md). Stress tests multiply signal by 0.35, double noise, impose 22 points of apparent PET loss in 40% of cases irrespective of class, change diffusion response or reverse the connectivity contrast, remove measurement linkage to labels, or shuffle labels. In the identical-distribution control a nuisance state replaces the true class for observable generation. It is an adversarial test of missing information.

[INFERRED PHYSICAL BOUND] If class-conditional measurement distributions coincide, every deterministic score has exchangeable positive and negative draws. With half credit for ties, expected AUROC is exactly one half. High performance elsewhere depends on the assumed correlations. No classifier, marker threshold, therapy effect or individual memory state has been validated for human use.
