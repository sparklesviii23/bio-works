# Can a stronger response be explained by slow binding alone?

[Paper](MANUSCRIPT.md) · [Earlier return tests](RETURN_TESTS.md) · [Spaced and continuous exposure code](../src/pulse_order.py) · [Optical analysis](../src/optical_bridge.py) · [Independent checks](../audit/pulses.py)

**Tier 2 · Main result.** A positive comparison can exclude an entire class of immediate effects, even with arbitrarily slow release from hidden binding sites. It requires one retained contact, the same test and a particular ordering of its inputs. It cannot identify a protein or force a unique explanation when the ordering assumptions fail. All response comparisons here are simulations. The measurements in the public study concern fluorescence.

## Remove pauses between otherwise identical exposures

Imagine a row of identical light switches. Each burst turns some on. During an interval without input, switches can turn off. We can make the second pattern carry at least as much residual signal as the first by removing all the intervals. We can do this without knowing how quickly individual switches turn off. Now suppose every switch can only weaken transmission. If the second response is substantially stronger, that account is incomplete.

![How a change in timing tests hidden binding](../figures/Fig15_pulses.svg)

In the virtual slice, each **on** segment presents the same input. A **gap** is a clean bath. The second train starts 24 h after the last segment of the first train. Both trials are read after a 3 min wash. The first reading is calculated on a copy of the contact at that time. The trajectory continues without a reset. We use a single reference response measured before either train.

| Quantity | First reading | Later reading |
|---|---:|---:|
| Aβ when on | 200 nM | 200 nM |
| Duration of one on segment | 30 s | 30 s |
| Number of on segments | 64 | 64 |
| Interval between segments | 120 s | none |
| Total on time | 32 min | 32 min |
| Integrated external input | 106.67 nM h | 106.67 nM h |
| Occupied sites | 20.28% | 25.10% |
| Immediate factor | 94.32% | 92.97% |
| Synaptic AMPA receptors relative to healthy | 59.11% | 69.77% |
| Transmission gain relative to healthy | 57.35% | 66.09% |
| Early AMPA charge | 19.122 fC | 21.997 fC |
| Dendritic voltage response | 0.1052 mV | 0.1184 mV |

**What changed?** The late direct factor is smaller, but more of the receptor pool is at the synapse. The gain increases by **8.74 percentage points**. Early AMPA charge and peak dendritic depolarization in separately integrated electrical probes increase by 8.70 and 7.77 points of their own healthy baselines. These share the saved chemical state. They are distinct outputs of one model.

## A test independent of the binding rates

Let $x$ contain every residual burden invoked to explain an immediate effect. The coordinates can represent different molecular species or spatial pools. Let $q$ denote the capacity that would remain with these burdens fixed. The null combines **C**, an immediate response to the current burdens, with **B**, an irreversible contribution to loss. Its assumptions are explicit.

- At the start of the later train, $x'_0 \succeq x_0$. An initially empty set of sites is sufficient. Initial depletion of an unknown previous exposure can violate this condition.
- Each identical on segment acts through the same order-preserving map $H$. Thus $x\preceq y$ implies $H(x)\preceq H(y)$.
- Every intervening clean gap satisfies $G_d(x)\preceq x$. The common final wash $W$ preserves order. Intermediate gaps need not preserve order.
- The response $F(x,q)$ is stable, nonincreasing in burdens and nondecreasing in capacity. The capacity at the second reading is at most that at the first. The same contact, probe, local input waveform and denominator must be followed.

**Proof.** After one step of the spaced train and one step of the contiguous train,

$$
x_{j+1}=G_{d_j}(H(x_j))\preceq H(x_j)\preceq H(x'_j)=x'_{j+1}.
$$

Induction gives the order after all segments, with a zero final gap. The common wash preserves it. Therefore

$$
F(W(x'_n),q')\le F(W(x_n),q')\le F(W(x_n),q).
$$

This is an ordinal result for arbitrary numbers of binding pools. A first-order site with any nonnegative rates satisfies it since exposure acts by an affine map with nonnegative slope and washout multiplies by a factor at most one. Identical area alone does not give this ordering. The timing construction is essential. [PulseOrder.lean](../formal/PulseOrder.lean) verifies the induction, product construction, common wash, readout inequalities, sharp error threshold and a counterexample with incorrect starting order.

With measured gains $Y_i$ and maximum absolute errors $e_i$, rejection requires $Y_2-Y_1>e_1+e_2$. This margin is sharp for the observation inequality alone. If the measured difference is smaller or equal, choose true values $Y_1+e_1$ and $Y_2-e_2$ to restore order. This does not imply a particular physical model fits. The primary simulated pair tolerates equal error **strictly below 4.371% of baseline** per read. Errors from normalization, drift and sampling must be covered together.

With the additional separable assumption $F(x,q)=D(x)q$ and positive factors, the ratio $q_2/q_1$ is at least $(Y_2-e_2)/(Y_1+e_1)$. At ±1 percentage point per read the inferred minimum ratio for the original simulated pair is **1.1155**. This bound requires both gain and occupancy order. The more general rejection above needs no product form.

### A result can be positive, negative or inconclusive

An enhanced second reading demands a violation of the null. Internal recovery, homeostatic potentiation, a beneficial action of another ligand, a changing presynaptic partner or probe artifacts can all produce it. A negative comparison is compatible with a true delayed process that is too weak or too slow at that time. The test does not establish that all binding sites are suppressive. A gap can also increase a harmful species by conversion, clustering, delayed arrival or release from a reservoir. Any such state lies outside the unloading condition. [Earlier reports of low-concentration facilitation](https://pmc.ncbi.nlm.nih.gov/articles/PMC2673049/) give a concrete reason to check response direction.

## Controls and sensitivity

We transferred the distribution over all three AMPA receptor pools from the first reading to the later state. This preserves receptor mass. All other coordinates at the later time remain as simulated. We then recomputed the projection and electrical probe without evolving the hybrid state further. The apparent gain change becomes **-1.36 points**, with a charge change of -1.37 points and a voltage change of -1.99 points. Receptor distribution mediates the positive result in this calculation. A state exchange cannot establish that a specific transporter or tau reaction is necessary.

We explored 5,544 combinations of segment width, count, gap and wash duration at the same high concentration in two versions of the simulator. The second version changes only the off-rate, matching a single published optical ratio. It keeps $K_d$ fixed, so the implied on-rate also changes. 165 settings exceeded twice the assumed error in both. The displayed design maximized the smaller of the two gains on the coarse search. The smaller example used the same criterion within its pulse count. Choices were exploratory. New perturbation draws were separate from this ranking.

| Kinetic assumption | Continuous second | Repeat spaced | Reverse order | Shorter version with 8 pulses |
|---|---:|---:|---:|---:|
| Original, 24 per hour | +8.74 | -0.50 | -9.54 | +4.96 |
| Slower, 0.566 per hour | +7.91 | -0.61 | -9.14 | +4.14 |
| Corrected, 0.477 per hour | +8.18 | -0.64 | -9.50 | +3.83 |
| Very slow, 0.005 per hour | -1.17 | -1.50 | -1.83 | -0.67 |

Values are percentage points of baseline gain, second minus first. Repeat and reverse are order controls. The smaller experiment uses 120 s segments with 300 s gaps. In a separate long sequence, 2,880 segments, 56 days before the second train and 24 h before each reading yielded +10.89 points. In the slowest version the contact was lost and a full paired comparison was unavailable.

The primary calculation uses steps up to 0.000125 h during delivery and 0.00025 h during recovery. Halving both changed the gain comparison from 8.74103 to 8.74135 points. [The data](../results/pulse_order.json) include sampled delay curves, analytic nuisance-pool occupancies, losses, intervention controls and separate BDF and Radau probes.

For 512 new independent settings, we sampled each search coefficient uniformly over the intersection of its original range with the ±25% range around its selected value. Each of seven geometry and local-reserve factors varied by the same percentage. Both readings were available in 512 original-rate and 512 slower-rate runs. **512 of 512** passed the gain comparison at both rates. The smallest increases were 4.74% and 2.98% of baseline. After the receptor exchange, the respective numbers passing were 0 and 0. Both electrical endpoints passed in all 96 designated probe cases at each rate. These counts describe the chosen distributions. The very slow case in the table shows why they cannot establish universal sensitivity.

## What public binding measurements constrain

**Tier 1 · Published measurements.** [Actor-Engel and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC8687484/#F1) measured fluorescent Aβ oligomer binding on dissociated hippocampal neurons. At nominal 500 nM, the fitted rise time for synaptic puncta on spines was 3.62 ± 0.47 min. Panel C involved 10 neurons from 4 cultures. Panel G followed 5 neurons. The reported synaptic fluorescence loss after 15 min in a nominally ligand-free solution was 13.2% ± 2.8%. Fixed samples lost 2.2% ± 1.1%. These are transcribed means and reported standard errors. We did not fit individual traces. The separate [data ledger](../results/binding_evidence.json) identifies the source passages.

The same article reports a mobile fraction after bleaching of 0.059 ± 0.015 with washout and 0.25 ± 0.02 with ligand present. Fluorescence recovery after bleaching can reflect transport and exchange. It cannot be used as a second measurement of the survival curve. [Renner and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC3111138/) independently tracked lateral movement of oligomers.

**Tier 2 · All calculations below.** The nominal concentration need not equal the concentration of active particles. The rise and washout samples are not verified as the same neurons. Pooling them requires a shared optical population with consistent weights. Binding at a fluorescent punctum can include inactive material. The following comparisons test explicit mappings from those summaries to the simulator.

### Washout alone is insufficient

The mean retained fraction is $m=0.868$ at $W=0.25$ h. Complete washout in a single pool with no rebinding gives $m=\exp(-kW)$. The original effective off-rate predicts **0.248% retained**, while a lower rate of 12 per hour predicts 4.979%. The single-rate optical equivalent is 0.5663 per hour. If bleaching acts multiplicatively and transfers from fixed to living samples, dividing by the fixed-sample remaining fraction gives 88.75% and 0.4773 per hour. This correction is illustrative.

For a static mixture of independent exponential losses, weight by initial optical signal and write $X=\exp(-kW)$. Then $E[X]=m$. At $t\ge W$, convexity and $0\le X\le1$ give sharp bounds

$$
m^{t/W}\le E[X^{t/W}]\le m .
$$

The lower end is achieved by a single rate. The upper end is approached by persistent and arbitrarily fast fractions. If $b=\exp(-k_*W)$, the initial weight with $k<k_*$ lies between $\max(0,(m-b)/(1-b))$ and $\min(1,m/b)$, with a possible open upper endpoint. These follow from bounding $X$ on either side of $b$. Thus at least 86.11% of the initial signal must have rates below 12 per hour under these assumptions.

| Later time | Sharp minimum | Supremum | Example with two rates |
|---|---:|---:|---:|
| 2 hours | 0.322 | 0.868 | 0.8536 |
| 24 hours | 1.25e-06 | 0.868 | 0.7647 |
| 14 days | 2.35e-83 | 0.868 | 0.1607 |

The example assigns 86.22% of initial signal to 0.005 per hour and the rest to 12 per hour. This fits one optical endpoint only. These fractions do not bound occupancy of every signaling site or residual activity of a clearance therapy.

### A joint restriction on the rise and decay

For each pool $i$ let $K_i$ be the dissociation constant in nM and $k_i$ the off-rate per hour. A square input $H$ nM at initially empty sites gives an association relaxation rate $\lambda_i=k_i(1+H/K_i)$. Let expectation weight the plateau contributions. In our first interpretation the fitted rise time $\tau$ represents a normalized rise of $1-1/e$, so $E[Z]=1/e$ with $Z_i=\exp(-\lambda_i\tau)$. This uses the fit as a moment constraint. A best-fitting exponential time constant from an arbitrary curve need not have this property.

Suppose **every** $K_i\ge L$. The instantaneous washout survival of each component after $W$ hours is bounded above by

$$
e^{-k_i W}\le e^{-\lambda_i W/(1+H/L)}=Z_i^r,
\qquad r=\frac{W}{(1+H/L)\tau}.
$$

Finite loading duration $T$ weights the washout measurement by $h_i=1-\exp(-\lambda_iT)$ relative to its plateau. This increases with $\lambda_i$, while the upper envelope $Z_i^r$ decreases. Their covariance is nonpositive by averaging the products of differences over independent pairs. If $0<r\le1$, concavity then gives

$$
m=\frac{E[h_i e^{-k_iW}]}{E[h_i]}
\le \frac{E[h_i Z_i^r]}{E[h_i]}\le E[Z_i^r]\le (E[Z_i])^r=e^{-r}.
$$

No ordering of the true off-rates across different affinities is assumed. The result requires common loading conditions, a common plateau distribution and a common linear weighting of signal. At $L=40$ nM the maximum is **73.57%**. Even the favorable one-standard-error corner leaves a gap of 7.79% of the initial signal. This is a sensitivity exercise without a confidence interpretation.

Solving for the largest feasible lower bound on $K_i$ gives

$$
L_*= H\,\frac{k_*}{\tau^{-1}-k_*},\qquad k_*=-\frac{\log m}{W}.
$$

With the reported central values this is **17.686 nM**. A single pool at that value attains the bound. Any compatible mixture must extend at least that far toward low dissociation constants. The lowest and highest corner values using one reported standard error per summary are 11.80 and 24.96 nM. The bleaching-adjusted point value is 14.82 nM. These estimates cannot establish a specific protein’s affinity.

**What breaks the inference?** With different populations, keep every $K_i$ at 40 nM. Assign one group the reported rise time and give the wash group the single-rate decay above. The latter would rise with a time constant of 7.849 min. This explains both summaries without a high-affinity population. Alternatively, replacing a fraction of a common washout population by a perfectly persistent signal requires at least 50.06% replacement under that restricted contamination model. This fraction has no general biological interpretation.

### The same optical summaries can support opposite response predictions

![Optical association and the competing wash predictions](../figures/Fig16_optical.svg)

Take a second, stronger idealization. Suppose the normalized rise is the fitted exponential exactly. Agreement at $\tau$ and $2\tau$ would already force $E[Z^2]=(E[Z])^2$, hence all positively weighted components share the same association relaxation rate $1/\tau$. The published summaries do not establish this equality. We use it to construct alternatives that even a perfectly measured normalized rise at one concentration could fail to separate.

For any permitted $K$, let $k=\tau^{-1}K/(H+K)$. Choose two values straddling $L_*$. For washout survivals $x_1\ge m\ge x_2$ at $W$, assign optical weight $w=(m-x_2)/(x_1-x_2)$ to the first. With equal light output per bound site, site fractions are proportional to $w_i/(H/(H+K_i))$. The code evolves two distinct occupancy variables to the ends of the on and off segments, feeding the site-weighted sum into the original physiological equations at each step. Other coefficients stay fixed. Different absolute fluorescence plateaus are allowed because only the normalized rise is constrained.

| Model | Dissociation constants (nM) | First pool’s optical fraction | Change in gain, main schedule | Shorter version |
|---|---|---:|---:|---:|
| One pool | 17.686 | all | +15.24 | +7.91 |
| Two in original range | 8 and 42 | 67.45% | +15.66 | +7.43 |
| Very tight sites allowed | 0.151 and 42 | 52.18% | -11.80 | -24.70 |

The final row **deliberately leaves the initial search range**. It is an adversarial alternative. It does not show two opposite signs within the original range. The forecast changes sign while both normalized optical summaries agree. With very tight sites, sustained binding carries into the later train. The absolute numerical differences on halving step sizes are 0.0016, 0.0015 and 0.0002 percentage points respectively. All three are model predictions. The order theorem constrains the response of the restricted null. It does not require the complete biophysical model to reject that null in every experiment.

### A particularly informative follow-up

For the three fixed optical predictions, we evaluated every integer minute from 16 through 1,440. We maximized the smallest pairwise difference in normalized remaining signal. At **219 minutes**, the three predictions in table order are **12.66%, 26.32% and 51.67%**. The error radii around these predictions are disjoint for absolute errors below 6.83% of the starting intensity. This design assumes a common preparation and comparable signal normalization. It does not cover uncertainty in the optical parameters, drift or refitting of a continuum of other mixtures.

In the exact common-rise model with a bounded $K$ range, the endpoint mixture also supplies the sharp maximum later signal for that range. The function $x^{t/W}$ is convex. Its chord over the allowed interval of $x$ dominates it. The weighted average of that chord depends only on $m$ and is attained by these two endpoints. The one-rate example attains the lower bound. Restricting $K$ to 8–42 nM gives a maximum after 24 hours of 0.1284% under this stronger idealization. The upper bound from washout alone was 86.8%. The additional information comes from the assumptions and rise constraint.

## Can one set of parameters accommodate the optical constraint?

Substituting the single-rate optical estimate and its inferred affinity, with every other coefficient held at its original value, left 10 of the twelve internal challenges passing. The original implementation lost the target before the restart comparison, on pause day 54.81. It also missed the order reversal. In the numerical optimizer an unavailable restart is given a finite penalty. That sentinel is never interpreted as a measured loop.

**Exploratory recalibration.** We fixed both optical values throughout a [structured grid](../src/optical_search.py) that varied recognition, tau exchange and the progression time. Every candidate was evaluated against the unchanged twelve rules. Of 384 distinct candidates, 67 passed. Among the candidates changing one additional coefficient, 0 of 23 passed. Among those changing two, 0 of 135 passed. All passes in this grid used three changes beyond the two fixed optical coefficients. This is a grid minimum only.

The chosen example sets the scrambling multiplier to 0.6, the tau time to 86 h and the engulfment time to 35 h. It maximizes passing axial neighbors among solutions with the fewest edits and uses distance from the original parameters to resolve ties. It had 5 passing immediate neighbors. With a 0.0125 h step, the immune brake followed by PV support retained 92.21% gain. Reverse order and sham lost the contact. The restart trajectory reached peak progress 0.6298. A finer integration of the main pulse comparison gave +15.311 points. [Saved fits](../results/optical_search.json) include failure masks, the unadjusted comparison, the selection rule and the full coefficient vector.

We next required the same optical anchor and a detailed ATP test in one vector. [The energy supplement](ENERGY_AUDIT.md) describes the failed first prediction and the subsequent search. The explorer’s optical choices isolate binding changes against the original physiology. The recalibrated parameter vectors remain separate named analyses.

## What is actually learned?

The model suggests a direct decision rule. If the **same contact** works better after packing identical exposures beyond the combined errors, and the ordering assumptions hold, simple suppressive binding plus permanent loss cannot account for the response. A positive result could reflect recovery, another form of facilitation or a failure of one of those assumptions. If the signal falls or stays flat, the comparison is inconclusive.

No cited experiment combines both histories, the same recorded contact, controlled evoked response and validated local binding. This is a proposed way to obtain a discriminating observation. The [independent verifier](../audit/pulses.py) checks the fitted response envelopes, the optical constraints, the timing search, the calibration masks and the exact scalar kinetics for the two-pool challenges. It cannot verify that fluorescence is the correct measure of biological activity.

