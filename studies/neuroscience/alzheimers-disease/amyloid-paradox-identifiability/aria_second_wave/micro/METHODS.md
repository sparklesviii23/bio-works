# What a leaking cortical arteriole could look like

This is a **synthetic, axisymmetric model of one vessel**. Its purpose is to test how assumed wall biology, pressure and tissue drainage affect a local fluid signal. An output of 1% means 1 volume of excess fluid per 100 volumes of reference tissue. It has no established mapping to an MRI lesion, a whole-brain volume change, a probability of ARIA-E, or a treatment decision.

## What the simulation reveals

**Two peaks can agree even when the walls respond differently.** The following experiments have the same baseline vascular load, plaque trajectory, pressure, exposure schedule and three-year break. The second row changes only the presence of acquired resistance. In the third row a numerical search also varies two unmeasured properties to reproduce the first row's two peak means.

| Local hypothesis | Drainage multiplier | Wall return rate / year | First peak | Restart peak | Mean in inner 20 µm at first peak |
|---|---:|---:|---:|---:|---:|
| Acquired resistance | 1 | 0.10000 | 1.661% at week 11 | 0.178% at restart week 12 | 4.251% |
| No resistance acquired | 1 | 0.10000 | 2.051% at week 13 | 0.392% at restart week 13 | 5.256% |
| No resistance acquired, two fitted parameters | 1.25835 | 0.03255 | 1.661% at week 12 | 0.178% at restart week 12 | 4.851% |

The full-precision fit matches each peak mean within $10^{-10}$ percentage points on this grid. This numerical agreement applies only to these two summaries. Time to peak and radial profiles differ. A standard clinical MRI cannot resolve 20 µm annuli. The result motivates independent constraints on permeability and drainage when interpreting global imaging signals. The counterexample does not establish that the required rates occur in people.

**Plaque alone leaves the second wave uncertain.** Holding the restart plaque surrogate at 15.32 CL, changing only the wall return rate from 0 to 0.5/year changes the default peak mean from 0.065% to 0.468%. The assumed rate of wall return is independent of the PET estimate.

**A residual signal can mimic a restart maximum.** We compared resumption with an otherwise identical run that remained off through the next 24 weeks. The entries below are maxima of the time-matched differences in mean excess fluid, in percentage points of reference tissue volume. At zero gap, flat exposure continues, and the absolute maximum in the next 24 weeks occurs at the boundary. The fluid then declines even though it remains above the off-exposure control.

| Gap, years | Plaque surrogate at resumption, CL | Additional fluid with acquired resistance | Additional fluid without acquired resistance |
|---:|---:|---:|---:|
| 0 | 8.12 | 0.023 | 0.134 |
| 1 | 10.52 | 0.048 | 0.181 |
| 3 | 15.32 | 0.178 | 0.392 |
| 5 | 20.12 | 0.358 | 0.610 |
| 10 | 32.12 | 0.796 | 1.077 |

**Early improvement can hide a later surge.** A synthetic ramp with a compensating high drive reduces the maximum through week 12 from 1.661% to 1.011%, but its overall peak reaches 1.825% at week 19. This example tests an assumed clearance profile. The randomized titration arms measured human ARIA-E frequency under different schedules, as described in [the evidence review](../EVIDENCE.md).

## Biological constraints and assumptions

In a [small aducanumab autopsy study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12550255/) two of five treated participants had ARIA. Tissue near affected vessels contained evidence of inflammation, complement activation and injury. The participants, antibody and observation times limit transfer to donanemab. The [Alzheimer’s Association ARIA workgroup](https://pmc.ncbi.nlm.nih.gov/articles/PMC13099593/) describes uncertainty about the interplay of vascular amyloid, plaque mobilization, vessel damage and recovery. PET alone cannot reliably separate the two amyloid pools in an individual.

The [donanemab exposure–response analysis](https://doi.org/10.1002/alz.72066) supplies the **modeled median 2.4 CL/year** off-treatment plaque drift used here. Projection over many years is an extrapolation. Every other biological rate, weight, half-life and flux scale below is an illustrative assumption. The simulation forces declining vascular amyloid during exposure. It omits possible transient deposition from mobilized plaques, antibody pharmacokinetics, autoregulation, microscopic rupture, immune-cell dynamics, sulcal effusions, intracranial pressure feedback and tissue deformation. The model describes a local vasogenic fluid component. The accompanying 3D rendering slows and thins the red-cell population for visibility.

## Equations and clocks

Time $t$ is in weeks. The first course lasts 52 weeks, the gap lasts $N=\mathrm{round}(52g)$ weeks for a requested $g$ years, then the second course lasts 24 weeks. The weekly sample at a boundary carries the continuous state into the new phase. The dimensionless drive $u$ equals 1 during flat exposure and 0 during the gap. With `slow:true`, each course uses 0.25, 0.50 and 0.75 for successive four-week periods, then 1.50 for weeks 12–24, then 1. Each course has the same integrated drive as its flat counterpart at week 24. With no gap the ramp still repeats if enabled.

### Substrate and protection

$P$ is a plaque surrogate in CL and $C$ is an independent dimensionless CAA load. $H$ is acquired protection and $S$ denotes acute barrier stress. Initial values are $(80,0.65,0,0)$. During exposure,

$$
q_P=0.044uP,\qquad q_C=0.035uC,\qquad
\dot P=-q_P,\quad \dot C=-q_C,\quad
\dot H=1.7\,I_{\rm repair} q_C(1-H).
$$

During a gap, $q_P=q_C=0$ and

$$
\dot P=b/52,\qquad \dot C=k_C(C_0-C)/52,\qquad
\dot H=-\log(2)H/(52T).
$$

The defaults are $b=2.4$ CL/year, $k_C=0.1$/year and half-life $T=3$ years. This yields $C(g)=C_0-(C_0-C_{52})e^{-k_C g}$ and $H(g)=H_{52}2^{-g/T}$ with $g=N/52$. The cohort scenario uses the fractional return $C(g)/C_0$ and memory fraction $2^{-g/T}$ as possible inputs to a separate event model. The local stress and fluid fields do not calibrate its hazard.

Across every phase,

$$
\dot S=7(0.75q_C+0.25q_P/80)(1-H)-S/4,
\qquad d=1-e^{-S},\qquad L=1-e^{-5md^2},\qquad J=14L\ \mathrm{µm/week}.
$$

Here $m$ is a dimensionless pressure multiplier. The reported `damage` is the acute reversible index $d$, and `leak` is the normalized flux $L$. Both hypotheses allow acute stress and fluid to dissipate. Switching off repair sets $H=0$ throughout. A single vessel cannot implement selection of patients from a risk set. That population mechanism belongs to the paired cohort model. A lower peak here can arise simply because less amyloid remains available.

### Flow and tissue fluid

The lumen radius is 18 µm. In a straight rigid tube, using assumed viscosity $\mu=0.0035$ Pa·s and axial pressure gradient $G=400000m$ Pa/m, the mean speed is $v=GR^2/(8\mu)$, flow $Q=\pi R^2v$ and wall shear $GR/2$. At $m=1$ these are 4.63 mm/s, 4.71 nL/s and 3.60 Pa. [Two-photon measurements in mouse cortex](https://doi.org/10.1152/ajpheart.00417.2011) illustrate real heterogeneity and pulsatility. This steady approximation ignores cell interactions. Sharing $m$ between axial gradient and filtration is a scenario choice. The lumen is treated as an externally supplied reservoir. At maximum filtration a 1 mm segment loses about $3.2\times10^{-6}$ nL/s, negligible for the reference flow.

With 4 µm wall thickness, tissue starts at $a=22$ µm and ends at $b_r=222$ µm. The excess volume fraction $e(r,t)$ starts at zero. Inspired by [hydraulic models of vasogenic edema](https://doi.org/10.1016/0022-5193(78)90224-2), use a linear effective spreading and drainage law,

$$
\partial_t e=\frac{D}{r}\partial_r(r\partial_r e)-\lambda e,
\quad -D\partial_r e(a)=J,\qquad \partial_r e(b_r)=0.
$$

$D=6000$ µm²/week describes spreading of excess volume on this coarse time scale. It is unrelated to free-water molecular diffusivity. The effective distributed sink $\lambda=0.35\times$ the drainage multiplier per week accounts for removal even though the outer radial face is sealed. No individual anatomical drainage route is inferred.

Integrating over the cross-section with area $A=\pi(b_r^2-a^2)$ gives a useful identifiability check,

$$
\frac{d\bar e}{dt}=\frac{2\pi a}{A}J-\lambda\bar e.
$$

**Even a perfect mean time series cannot determine the spatial spreading coefficient** under these boundary conditions. It cancels exactly. If flux is freely varying, changing $\lambda$ to $\lambda'$ and adding $A(\lambda'-\lambda)\bar e/(2\pi a)$ to $J$ also preserves that entire series whenever the resulting flux is admissible. The prescribed stress law restricts this freedom. The matched-peak example above works within that restricted model.

## Reproduction and numerical checks

Run in this directory using Node.js, without additional packages.

```sh
node --test test_micro.js
node contrasts.js > results.json
```

[The solver](micro.js) exports `simulateMicro(options)` in a browser and a single CommonJS function in Node. An empty object gives the defaults above, with repair on and constant drive. Options include `plaque`, `caa`, `regrowth`, `caaReturn`, `gapYears`, `memoryYears`, `repair`, `slow`, `pressure` and `drainage`. Setting `restart:false` extends the gap over the final 24 weeks. Each weekly row includes `cl` in CL, display-only `plaque` scaled by 120 and capped at 1, `profile` in percent, `radii` in µm from the outer wall, `edema` as an area-weighted percent, `flux` in µm/week, `flow` relative to the reference velocity and `speed` in mm/s.

The solver uses exact exponential substrate increments, midpoint residual protection and a constant averaged stress source per substep. Shells share diffusive face fluxes. The implicit backward Euler update uses trapezoidal wall input and an implicit linear sink. With shell volumes per unit length $V_i$, stored fluid $M=\sum_i V_i e_i$ satisfies

$$
M^{n+1}-M^n=2\pi a\,\Delta t(J^n+J^{n+1})/2-\lambda\Delta t M^{n+1}.
$$

The default 40 shells and 14 substeps/week yield maximum weekly mean deviation of 0.0064 percentage points or less against 160 shells and 112 substeps/week. The corresponding inner 20 µm mean differs by at most 0.027 percentage points. Default relative volume imbalance stays below $10^{-12}$. [Tests](test_micro.js) also check no-source behavior, phase alignment, analytical compartment solutions, pressure scaling, paired control and peak matching. [Full results](results.json) and [the contrast script](contrasts.js) report numerical precision, which does not imply biological accuracy.
