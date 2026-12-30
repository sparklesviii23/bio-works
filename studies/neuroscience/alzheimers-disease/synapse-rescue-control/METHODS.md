# Model, observation process and statistical checks

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** All generated results here follow from chosen equations. The two levels of modeling answer different questions. [Evidence](EVIDENCE.md) documents the limited external constraints. [Experiment](EXPERIMENT.md) specifies how an actual comparison could refute the assumptions.

## 1. Analytically tractable control problem

Let a, c and s in [0,1] be the strengths of clearance, calming and sparing. They are normalized controls. Define

    K = 0.032 (1 − 0.65 a)
    k = K (1 − 0.8 s) + 0.002
    f = 0.10 + 0.06 a + 0.025 c
    D = 0.18 + 0.54 (1 − a) + 0.42 s
    L = 0.8 + 0.35 c − 0.25 s
    G = 0.65 a + 0.45 c + 0.30 s − 0.35 c² − 0.55

k includes the residual route. The conserved outer fraction x satisfies x′ = k(1−2x) − fx. For constant rates and λ=2k+f>0, x∞=k/λ and x(t)=x∞+(x₀−x∞)exp(−λt). For λ=0 the lipid is stationary. Starting at or above θ=0.10, finite strict recovery occurs exactly when k(1−2θ)<fθ. Equality approaches or stays at the threshold. A trap describes persistence under those fixed conditions. If x₀>θ>x∞, the boundary time is log((x₀−x∞)/(θ−x∞))/λ. The example crosses from 0.20 after 6.494 h with frozen rates. This duration is distinct from the optimal measurement time. [Crossing calculations](results/clocks.csv)

In the reduced circuit H′ = D + b(z−q) − LH, b is suppression of uptake. Positive L gives stable fixed point H*=(D+b(z−q))/L. Strict increase with b requires z>q, where z and q are the opposing weighted contributions of retained contacts. Counts alone need not decide the sign. H itself stays bounded. The linear tau growth coefficient g(H−0.60) changes sign at 0.60 for g>0. This threshold is an assumed instability of the tau term. There is no proof of divergent electrical firing or a biological population rate.

For b=0 let susceptibility be uniform on [0,1]. Assume repair for susceptibility below G, with a penalty for excessive calming. The healthy fraction is G clipped to [0,1] if both recovery and the activity criterion hold, and zero otherwise. The untreated fraction is zero. Solving these strict inequalities gives the entire exact window for this definition, intersected with 0 ≤ s ≤ 1.

    max( (0.55 − 0.65a − 0.45c + 0.35c²) / 0.30,
         (0.8(K + 0.002) − 0.1f) / (0.64K) )  <  s
    s  <  (0.54a + 0.21c − 0.24) / 0.57

At a=0.80 and c=0.65 both lower bounds are negative. The upper endpoint is 219/380. At s=0.55, G=0.279625 and H*=0.583146. At s=1, x∞ falls but H* rises to 0.911, so the healthy fraction falls to zero by definition. Positive repair at s=0 means this example does not require the third control. Starting subcritical is essential for the transient guarantee. [Lean source](proof/Rescue.lean) · [Proof guide](proof/README.md)

## 2. Coupled time course

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** [model.py](model.py) implements a separate nonlinear, phenomenological microdomain and mean-field E/I model. It has no fitted human rates, explicit ion-channel voltage equations or structural connectome. The steady surrogate is deliberately transparent and is not an algebraic reduction of the full simulation. Its clipped repair fraction is never used as a trial label or a statistical prior.

Time is in hours. All state values are indices except fractions, survival probabilities and rates per hour. Variables relax toward a target U by y ← y + (1−exp(−Δt/τ))(U−y) in the order below. Use Δt=1 for the animated path and archives. The design check also uses 0.5, 0.25 and 0.125. A visit precedes the update at that time. Baseline is −4 h. A challenge runs from hour 0 to washout. Effective controls are zero before enrollment and after washout.

| State | Update or role |
|---|---|
| A, M | Amyloid burden relaxes toward the input times (1−a) with τ=2.4. During intervention repair memory M moves toward 0.65a+0.45c+0.30s−0.35c² with τ=8. It persists over follow-up. |
| X, I | Excitatory and inhibitory activity. X drive is 0.10+0.47A+0.28HS+0.18s+0.40b under injury, with recurrent +0.29X and inhibition −0.42I. I moves toward 0.055+0.52X+0.32c. Time constants are 2.2 and 3.1. X has a floor of 0.02. S is the probability of retaining similar contacts. |
| H | Local spontaneous drive relaxes over 3.4 h. Its target is gain times (0.045+0.32A+0.34X+0.86 Z d+0.44 B+0.15s+0.22b)/(1+1.35c) during challenge or residual injury. Z marks the noisy phenotype. The two b terms vanish without an insult. |
| T, C | Tau stress obeys T′=0.009A+0.014H+0.045(X−0.60)T using a forward step. Activity supplies tau even below threshold. Local calcium moves toward 0.023+0.92A+0.38H+0.20X+0.21T+0.36 F d with τ=1.7. F marks the silent phenotype. The shared X drive represents neighbor effects. |
| ATP | Energy moves toward min(1,1.06R/(1+1.33C+0.38T+1.3 F d)) with τ=3.6. R is heterogeneous reserve. This is a reduced stress proxy for supply and consumption. |
| PS | Calcium-dependent scrambling K₀=0.078C²/(0.28+C²). Residual kᵣ=0.002+0.019 F d+0.009 B. The outward route gives k=(1−0.8s)K₀+kᵣ and f=0.211 ATP/(0.32+ATP). Solve the lipid equation exactly at these local frozen rates for each time step. |
| Twin | Set k′=K₀+kᵣ and f′=f k′/k. These have the same instantaneous equilibrium for the same upstream state. Their different clocks and downstream feedback can separate trajectories. |
| Labeled probe | Bound background rises over 3 h toward 0.009 or 0.145 during exposure and decays with time constant 1 or 48 h. The apparent reading is PS plus background and error. The non-synaptic channel estimates the additive background. These are hypothetical fast/lactadherin-like and slow/Annexin-like scenarios. Actual reagents need empirical characterization. |
| S | The modeled TREM2-dependent uptake clock starts at enrollment, conditional on survival that far. Dwell J increases while x≥0.10 and decays over 2 h otherwise. Instantaneous loss rate is 0.0008+0.033·TREM2·complement·(1−b)·(1−mask)·(1−exp(−J/3))·min(1,x/0.17), with mask=min(0.5,1.8·background). S multiplies by exp(−rate·Δt). Partial masking can raise survival and thus apparent power, even though subtracting a reference cannot undo biological interference. |
| E | Evoked response is a combined receptor-competence proxy. Target amplitude is min(1,1.12 ATP)·(1−0.98 F d)·(1−0.72 Z d)·(1−0.78 B)/(1+2.7A+0.58T+1.15 max(0,H−0.22)). Multiply by 0.32 during the initial refractory period through the first 24 h. Relax over 2.8+3d h. |

With injury the delayed factor d=1−exp(−max(t−24,0)/4) and B=d max(0,1−MR/0.68). Initial values and the exact off-insult behavior appear in `micro`. Delayed divergence is an imposed adversarial construction. Matching prehistories, random innovations and parameters gives the same visible record through 24 h for all three types. Conditional on such matches the observation likelihoods are equal and a balanced three-way task has maximum accuracy 1/3. Donor associations and baseline imbalances may be predictive in other populations. This example demonstrates non-identification from a snapshot alone.

Fate means potential response type under the reference intervention. Loss of identity, death or changed controls can prevent its expression. Under the early combination, the reference recoverable path at 48 h has E=0.842, H=0.079, PS=0.040 and S=0.624. For the noisy and silent paths E is 0.112 and 0.022, respectively. In the recoverable type, blocking uptake alone gives higher S than vehicle (0.570 vs 0.248) with worse E (0.048 vs 0.073). The pair without sparing already gives E=0.832 and S=0.430. This comparison illustrates how survival and function can separate. [Strategy trajectories](results/contrasts.csv)

## 3. Trial generator and decision problem

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** [design.py](design.py) enumerates a table of model trajectories over 3 phenotypes, 5 reserves (0.78 to 1.18), 3 gains (0.8 to 1.2) and 3 complement levels (0.72 to 1.28) at each schedule, arm, probe and transport route. [early.py](early.py) checks enrollment across the resulting 540 active states at four time steps. The safety screen evaluates X at hourly visits. It does not certify continuous-time safety between visits.

Each new trial independently draws donors and sites. Different wells share donor effects. Independent normally distributed donor terms shift reserve, drive, complement, optical gain, electrical offsets and reference gain. Donor-shifted, rounded, bounded site effects index the table. The chance of type 1 is 1/3+0.065 times a standard normal donor effect, clipped to [0.15,0.55]. Type 3 starts at 1/3 with a separate 0.06 shift clipped to [0.02,0.41]. Type 2 receives the balance. A single uniform survival draw and exponential observation-loss clock keep disappearance monotone. Tracking loss is 0.0018/h ordinarily and 0.0038/h under burst stress. Labels are hidden from `call`. Its counterpart `score` sees them only to evaluate the experiment.

Pulse and sham contamination each follow a 12-window binomial process with probability min(0.92,0.22H) or min(0.92,0.65H) and amplitude 0.92 times the contaminated fraction. Net E subtracts the matching sham estimate. Spontaneous scores use Poisson(40H)/40 plus error. Normal probe and reference errors have standard deviations 0.012 and 0.009. Healthy, noisy and silent thresholds, the paired sign test and mechanism rule are in [Experiment](EXPERIMENT.md). The design assumes eligibility and accurate calibration. The electrical readout is optimistic about preserving stable identity and distinguishing real presynaptic drive. The single-spine ATP challenge is approximated by a separate paired membrane assay, not a simultaneous perturbation of both starting concentrations in the imaged spine.

| Protocol | Observations and decision |
|---|---|
| Static | At 24 h use visibility and saturating uncalibrated calcium. Below 0.48 call silent, above 0.68 call noisy, otherwise recovered. This deliberately simple baseline cannot certify the transport route. |
| Electrical | Both post-washout raw evoked and spontaneous scores. No PS-clearance test or flux classification. |
| Fast PS | Adds sham subtraction and a nominal reversible probe. Under slow stress this probe retains substantial lag. |
| Flux | Adds two-concentration slopes and an ATP challenge without reference correction. |
| Reference | Matched membrane background subtraction and sham windows without flux. |
| No sham | Full design using contaminated raw evoked amplitudes. |
| Full | Sham-corrected electrical channels, reversible probe with matched reference, repeated checks and lipid challenge. |

A non-flux protocol always abstains on mechanism under this rule. Its zero joint power follows from the required evidence. The `fate_power` column instead scores all three treated fate labels and their donor replication without requiring the paired advantage or the transport assay. The four stresses cross fast versus slow background with ordinary versus high burst contamination. Each is evaluated with both outward and inward models. The more severe conditions can alter both visibility and readout quality.

### Search and uncertainty

1. Original schedule grid. Baseline −4 and challenge 0 are fixed clock conventions. Start 8 or 12, wash at 32 or 40, then two checks at (+8,+16), (+16,+24) or (+24,+32) hours. Search all 5–24 donors and 1–16 sites per arm per donor. The sign test cannot succeed with fewer than five donors. Evaluate three flux-capable protocols over 11,520 combinations with 800 trials per cell and shared prefixes across budgets. The other four protocols cannot qualify by construction. Prefer fewest total enrolled sites, then fewest donors, stronger worst lower bound and earlier final check. [Locked candidate](locked.json)
2. Hour-5 follow-up. The transient audit disqualified the delayed starts for the numerical circuit criterion. Keep washout at 32 h and use the full protocol. Test 960 timing and budget combinations. The initial result was 168 spines at one-hour resolution. [Follow-up source](early.py)
3. Numerical refinement. Rechecking the same 168-site design with shorter integration steps exposed a loss of power. Hold 5/32/40/48 fixed, compare all 320 budgets at four numerical resolutions with 1,200 development trials per condition and enforce a simultaneous 32-condition lower bound. The selected 22×8 design had development lower bound 0.950053. Under the same budget of 176, 11×16 gave 0.91331. This is the smallest passing **grid choice**, not a lower bound on all possible protocols. The final choice was evaluated on separate seeds 310205 and 357090, each with 6,000 trials per combination of step size, route and stress. [Source](robust.py)
4. Exact two-sided Clopper–Pearson lower endpoints use BetaQuantile(0.025/m, k, n−k+1), or zero for no successes, with Bonferroni family size m. The original and initial hour-5 searches use m=8 per validation run. [Joint check](results/joint_bounds.csv) uses m=32 for those four runs. For the final recommendation use `lower64` over 2 fresh runs × 4 resolutions × 2 mechanisms × 4 stresses. Within-run `lower32` and eight-cell `lower` are also retained. Reusing seeds across resolutions pairs draws. The adjustment requires no independence across cells. Trials within a fixed cell are independent. Development bounds screen the grid, with no simultaneous claim over candidate selection. Validation bounds describe Monte Carlo uncertainty alone.
5. The [challenge checks](results/robust_challenges.csv) change the average silent fraction to about 6%, reference gain to 0.4 or the outward-rate estimate by +0.010/h. They are outside the eight scenarios. The [omissions](results/robust_omissions.csv) compare instruments on common data. At the finest step under high bursts, raw pulses yielded only 0.17% worst joint success without shams versus 96.92% with them. Under slow lag, uncanceled background blocked classification even with flux. These are scenario-dependent properties of a fixed rule, not optimality across all estimators.

## Individual records

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** [cohorts.py](cohorts.py) creates three independent, balanced-in-expectation banks with continuous reserve and donor variation. They illustrate more detailed observations under the original 8–32 h schedule. The design trials above use their own donor generator and simulated paired arms. The bank records do not supply a denominator for trial power.

[Discovery](charts/discovery.npz) contains 12,000 tracked sites. [Replication 1](charts/replica1.npz) and [replication 2](charts/replica2.npz) contain 100,800 each. Each group of 24 consecutive rows shares a donor, numbered independently by bank. Time axes contain 14 visits at −4, 0, 4, 8, 12, 16, 24, 32, 36, 40, 48, 56, 64 and 72 h. Array `observations[site,visit,channel]` contains visibility, physical presence, calcium, raw evoked, sham, spontaneous, probe and reference. `metadata` stores the hidden type, slow- and inward-route indicators, noise, reserve, complement and drive. NaN records loss. Physical presence is a simulated truth flag. It may be unknown to the observer after tracking loss. Metadata and channel names are embedded.

A visit simulates 24 calcium frames 100 ms apart with 450 ms decay, a stimulus, random bursts, saturating response, exponential bleaching and autocorrelated focus drift. The compact record stores the visit mean. These assigned kinetics illustrate a calcium indicator. The animation uses a lighter normalized illustrative sensor with a seeded integer generator. The power search uses a saturating static snapshot and the separate pulse-count model. These observation models differ deliberately and share the same underlying state equations.

NPZ measurements use half precision for compact storage. Score calculations use the original arrays. Frozen digests in [discovery](charts/discovery.json), [replica 1](charts/replica1.json) and [replica 2](charts/replica2.json) cover every full-precision generated block stored as float32, including latent trajectories. Independent hardcoded hashes in the generator detect changes on replay. To read any one-based site ID, run the following with the replay Python environment.

    python cohorts.py --read replica1 1254

The command checks the regenerated block before returning the chart including underlying states. The CLI rounds displayed readings to six decimals. Hidden potential states continue after disappearance and are excluded from observed evidence. Optional `python cohorts.py --materialize` expands all blocks into separate NPZ files. The [individual audit](results/individual.csv) counts no-calls against recall. In the first replication the full rule identified 50.2%, 25.6% and 24.5% of the enrolled healthy, noisy and silent types. Rare classification errors among the small subset receiving labels must not be interpreted as high population recall.

## Replay

Run `./run.sh` in this directory. The script selects a local environment or the existing read-only trajectories Python environment. Override with `RESCUE_PYTHON`. Versions used are in [requirements.txt](requirements.txt). The replay needs Python 3.12, a compatible arm64 numerical stack for byte-exact archive hashes, Poppler's pdftoppm, Chromium or Chrome, Lean 4.34.0-rc1 and its matching prebuilt Mathlib. Set `RESCUE_BROWSER`, `RESCUE_LEAN`, `RESCUE_PACKAGES` or `ATLAS_PDF_PACKAGES` for alternative installed locations. The Lean checker invokes the binary with the package paths directly. No external build products are created. All caches and temporary profile data are directed here.

The [verification logs](results/lean.txt) cover every theorem’s dependencies. The [browser checks](results/browser.json) compare all 77 time points and the steady result in 13 configurations, use seven screen widths, exercise all example records and reject external requests. The six [atlas](figures/atlas.pdf) plates are vector PDFs with corresponding 216 dpi PNGs. The checksum list covers retained files except itself and hidden scratch paths. Use `shasum -a 256 -c SHA256SUMS` to check a completed replay. Elapsed test times may vary.
