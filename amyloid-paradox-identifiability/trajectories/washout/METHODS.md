# Binding equilibrium, changing plaque surface and washout

[Results](README.md) · [Human interpretation](HUMAN.md) · [Interactive calculation](lab.html) · [Model](model.py) · [Analysis](analyze.py)

The model asks what can be recovered from group summaries. It builds on the [earlier equal-clearance example](../dual/README.md) and [residual activity analysis](../residual/README.md). The [companion biophysics model](../biophysics/README.md) considers drug exposure and binding capacity in more detail. Here the added questions are whether the reported timing requires release, how long a pulse has to last and how a second assembly can escape observation.

## 1. Mass balance before fitting

Use one reference volume and express all amyloid pools as monomer equivalents. P is plaque, M is free monomer, and Fᵢ is free material in operational assembly class i, such as a small oligomer or a larger protofibril. C denotes the corresponding antibody-bound pool. The classes in this ideal balance must be disjoint even if laboratory assays cross-react. Time and concentrations must use consistent units. The transfer fluxes are nonnegative apart from signed net binding.

| Symbol | Transfer |
|---|---|
| q, D | External monomer input and deposition of free monomer into P |
| R, yᵢ | Gross plaque removal and its fraction appearing as class i, with Σyᵢ ≤ 1 and the rest destroyed or exported |
| Gᵢ, Vᵢ | Forward assembly from monomer and reverse disassembly, expressed as separate positive fluxes |
| kⱼ, cⱼ | Free and complex losses from the modeled volume per unit time |
| uⱼ | Signed net binding flux, including dissociation, for monomer or an assembly |

For a simple catalytic surface model take Gᵢ = aᵢ Mⁿ + hᵢ S_active Mᵐ. The surface enables formation while the monomer supplies the mass. For a common route to monomer release one can add a y_M R term to M′ and include y_M in the yield sum. It is zero below.

```text
P′    = D − R
M′    = q − D − ΣGᵢ + ΣVᵢ − k_M M − u_M
Fᵢ′   = Gᵢ − Vᵢ + yᵢ R − kᵢ Fᵢ − uᵢ
Cⱼ′   = uⱼ − cⱼ Cⱼ          j includes M and all assembly classes

(P + M + ΣFᵢ + ΣCⱼ)′
      = q − (1 − Σyᵢ)R − k_M M − ΣkᵢFᵢ − ΣcⱼCⱼ
```

Adding the rows cancels all internal transfers. A decline in P measures a net balance, which does not give R, yᵢ or the form released. PET is further removed from this balance because the tracer measures a signal. Empirical PF assay units and Centiloids cannot be added as masses.

For N identical compact spheres at constant density, P ∝ Nr³ and S ∝ Nr², so S/S₀ = (N/N₀)^(1/3)(P/P₀)^(2/3). Loss of entire plaques at fixed radius gives S ∝ P. Fragmentation, porosity or masking can change the active area at fixed mass. For example, an optional hypothesis is S_active = S[1 − ε A/(Kd_surface + A)] with 0 ≤ ε ≤ 1. One could use R ∝ S A/(Kd_surface + A) for surface-limited removal. The fits below instead condition on measured PET contrasts and assume no extra masking. Surface-dependent secondary nucleation has [experimental support in Aβ42 systems](https://pmc.ncbi.nlm.nih.gov/articles/PMC3683769/). Its strength in a treated human brain is unknown.

### Binding and clearance

For X = M or Fᵢ, use u = k_on A X − k_off C. A denotes **free** antibody site concentration at the target. For a single effective site and rapid exchange relative to source, loss and exposure changes,

```text
Kd = k_off/k_on                 b = A/Kd
C = bX                          θ = b/(1+b)
T = X+C                         H = X + ηC
T′ = J − kX − cC                λ = (k + cb)/(1+b)
X′ = [J − (k + cb + b′)X]/(1+b)
```

Here J is net input apart from binding and first-order loss. First-order disassembly can be absorbed into k. A sudden change in b leaves T continuous in the rapid-binding limit, so X jumps by the old (1+b) divided by the new one. Declining exposure can release stored material even at unchanged production. At constant input and exposure, free X tends to J/(k + cb). When c = 0 the eventual free level returns to J/k even with high occupancy. Complex washout controls the sustained sink.

For finite rates and constant A, setting C′ = 0 gives C/X = A/(Kd + c/k_on) at steady state. A fast pulse need not reach that ratio. If the antibody is limiting, solve a site balance instead of inserting total concentration into b. For instance, total sites equal A plus occupied plaque sites plus Σνⱼ Cⱼ/nⱼ when an nⱼ-mer consumes νⱼ sites. An ideal 1-to-1 particle calculation uses the smaller root of C² − (T + A_total + Kd) C + T A_total = 0, with T in particle units. Multivalent aggregates, competing sinks and compartment transport require additional measurements. The examples here condition on A rather than estimating antibody pharmacokinetics.

### Monomer-only limit

Hold plaque area and inflow fixed over the window. At the untreated steady state let fraction f of monomer input go to an order-n assembly process and 1−f to linear loss. With x = M/M₀, b = A/Kd_M and r = c_M/k_M, the treated equilibrium satisfies

```text
(1−f)(1+rb)x + f xⁿ = 1
Assembly source relative to baseline = w + (1−w)xⁿ
```

The left side is strictly increasing for n > 0 and 0 ≤ f < 1. Its unique positive solution is at most 1, equal to 1 when rb = 0. Here w is the fraction of target assembly input supplied independently of the current monomer concentration, for instance by an existing reservoir over a short window. It does not enter the monomer equation. Both secondary and primary nucleation can depend on monomer, so neither should automatically be counted in w. The main example uses f = 0.1, n = 2 and b = 4. At r = 1 the monomer-dependent source becomes 0.0489 of baseline, but the total source remains 0.810 if w = 0.8. [Grid](results/monomer.csv)

## 2. Fitting the PF summaries

**Reduction.** We model the assay-defined PF compartment and prescribe its monomer supply. We do not estimate the full mass balance above from two CSF points. Time is in nominal months. The plaque proxy is the remaining part of an asymptotic *between-arm contrast*. It is not a measurement of absolute remaining plaque, active surface or gross flux.

Use unweighted least squares for cap × [1 − exp(−κt)] against placebo minus treated PET change at months 6, 12 and 18 (36.214, 52.014 and 59.118 Centiloids). The [three tabulated inputs](../mechanisms/markers.csv) give cap = 64.5743 CL and κ = 0.136904/month. The fit gives 36.174, 52.084 and 59.081 CL. Unlike the prior four-point fit, this analysis omits the approximate month-3 chart reading. Set

```text
p(t) = exp(−κt)                 S(t) = p(t)^α
R*(t) = cap κ p(t)              X(t) = T(t) − U(t)
T′ = U′ + kU − g[1−S(t)] + Y R*(t) − λT
X′ = Y R*(t) − g[1−S(t)] + (k−λ)U(t) − λX,   X(0) = 0
```

U is piecewise linear through placebo 1, 1.19, 1.29 at 0, 12, 18 months. T is treated total, with T(0) = 1. Y converts one unit of the PET contrast increment to normalized PF input. It absorbs multiple scales and is **not a mass fraction**. The baseline surface contribution g is in normalized PF units/month. The remaining input is U′ + kU − g. We impose 0 ≤ g ≤ k, Y ≥ 0, k > 0 and c ≥ 0. These sufficient restrictions keep supply nonnegative and cap surface generation at the nominal pre-step replacement rate k. They are choices, not clinical bounds. Surface power α defaults to 2/3.

Let Kλ[f] = ∫₀ᵗ exp[−λ(t−s)]f(s)ds. The three columns in the implementation are Kλ[R*], Kλ[S−1], Kλ[U]. Multiplication by (Y, g, k−λ) gives X. For an exponential input with rate a the integral equals [exp(−at) − exp(−λt)]/(λ−a), with limit t exp(−λt). For a ramp it is [t − Kλ[1]]/λ. Split the placebo trend into a level, a ramp and a delayed change of slope.

- **With release** set k = c = λ, fit Y and g by a two-by-two linear solve at visits 12 and 18, then change b between 0.1 and 4. At λ = 0.5/month, Y = 0.09060 per CL and g = 0.01794/month. Binding changes free PF without changing T at any time.
- **Without release** set Y = 0 and b = 4. Solve for g and δ = k−λ, then k = λ + δ and c = λ − δ/b. At the same λ, k = 1.25659/month, c = 0.31085/month, g = 1.14062/month. Here g/k ≈ 91%, a strong assumption. This curve differs from the release curve by up to 0.0333 baseline units on the 0.01-month grid. The two visit totals coincide by construction.
- **Sensitivity** repeat at α ∈ {0.5, 2/3, 1} and λ ∈ {0.1, 0.25, 0.5, 1, 3, 10, 30}/month. Repeat with the [sponsor's additional decimal places](supplementary.csv). At α = 2/3 and λ = 10/month, for example, the zero-release solution needs g/k = 1.020 and is excluded. We retain all rows, including failures, in the [grid](results/calibration_grid.csv). These are effective dynamics, with no transfer of monomer half-lives to PF.

There is a continuum of intermediate fits at fixed b = 4 and λ = 0.5. Convex combinations of the two admissible coefficient vectors satisfy the same linear equations, washout relation and constraints. The totals alone cannot even determine a unique yield *within* this reduced model. Distinct washouts can reveal composition if source and rates are independently known. From T′ = J − kF − cC, F = (J − T′ − cT)/(k−c) when k ≠ c. This inverse becomes unstable as the rates converge and fails if J is unknown.

## 3. Can plaque release alone explain the timing?

Suppose the excess X comes entirely from R* through a fixed, nonnegative, causal response K. This includes constant release yield, transit, linear binding and washout, with zero initial excess. For any delay d > 0,

```text
X(t) = ∫₀ᵗ K(s) R*(t−s) ds
X(t+d) = exp(−κd) X(t) + ∫ₜᵗ⁺ᵈ K(s) R*(t+d−s) ds
       ≥ exp(−κd) X(t)
```

The first term follows by splitting the integral at t. More generally, if R*(u+d) ≥ q R*(u) for all 0 ≤ u ≤ t, then X(t+d) ≥ q X(t). With constant rates within six-month PET bins, q = min(15.800/36.214, 7.104/15.800) = 0.4363. Exponential removal gives q = 0.4398. Both calculations assume a specific within-visit rate history. Arbitrary removal between scans need not satisfy either bound.

The rounded point ratio is 0.16/0.40 = 0.400. Rounding each arm to a whole percent alone permits roughly 0.366 to 0.436. The [single-yield calculation](results/one_visit_calibration.csv) uses the month-12 PF excess to fit Y. It uses PET and placebo data through month 18, so it only holds out the **treated PF** endpoint. The signed reduction in supply in section 2 puts those examples outside this pure-release hypothesis.

**Uncertainty check.** Treat the reported p values solely as approximate two-sided normal tests of the displayed contrasts. Dividing each contrast by Φ⁻¹(1−p/2) gives scales 0.1603 and 0.1473. At fixed q, the standard error of X₁₈−qX₁₂ is at least |SE₁₈−q SE₁₂| ≈ 0.0768 for any valid two-visit correlation, since correlation cannot exceed 1. The observed discrepancy −0.0159 is small on this approximate scale. This is a sensitivity calculation, not a reconstruction of trial standard errors, joint covariance, denominator degrees of freedom or a formal test. A proper test needs paired data, PET uncertainty, missingness and the actual estimand. [Output](results/summary.json)

## 4. When does an oligomer pulse cross baseline?

Start from an unbound steady pool F₀ = J₀/L. Use dimensionless time τ = Lt, r = c/L, B = 1+b and D = 1+rb. Assume constant exposure after a binding step. With x = F/F₀, conservation gives B dx/dτ = s − Dx during a constant source multiple s. Rapid binding sets x(0+) = 1/B. Write h = 1 for free concentration or h = 1+ηb for activity, with 0 ≤ η ≤ 1.

```text
x(τ) = s/D + (1/B − s/D)exp(−Dτ/B)
u = h/B                         v = hs/D
τ* = (B/D) log[(v−u)/(v−1)]    only if v > 1
```

A strict rise above baseline during the pulse requires **v > 1 and duration > τ***. The exponential is monotone toward v from u ≤ 1, which proves necessity and sufficiency. At equality it only reaches baseline or approaches it asymptotically. After duration T, x = 1/D + [x(T)−1/D]exp[−D(τ−T)/B]. A finite return below baseline also requires h/D < 1. For bound material with appreciable residual activity, the signal can stay elevated even after the source normalizes. A temporary concentration rise and a temporary activity rise are distinct.

For arbitrary s(τ) and b(τ), define z = B(x−1). Then z′ + (D/B)z = s−D−b′, with z(0+) = −b(0+) for an initial step. Multiplication by exp(∫₀^τ D/B) and integration gives the exact sign condition. The integrated, weighted source surplus must exceed the initial binding deficit. Treat later jumps by continuity of Bx. At finite rates the implementation instead propagates the linear free/complex system with matrix exponentials, fixing k_on A = b k_off while varying k_off. At the instant of exposure its initial free slope in normalized time is s−1−b k_off/L. [Rate checks](results/finite_rates.csv)

### Separate small-assembly example

Use an additional class with negligible response in the PF assay and no feedback to PF or free antibody supply. Prescribe its relative input

```text
s(t) = 1 − 0.5[1−S(t)] + a p(t) exp(−t/0.2)
lag × dZ/dt = x − Z,   Z(0)=1
```

Here t is in illustrative months. The last term has a declining yield per unit of R*. The example uses b = 2, c/L = 0.2, η = 0.1, 1/L = 0.1 month, a = 0, 2 or 3, and lag = 0.03, 0.3 or 1 month. Z is a delayed, normalized free-species readout, not another mass compartment. The integration uses DOP853 with relative and absolute tolerances 2×10⁻¹¹ and 10⁻¹². Peaks and durations use a 0.001-month grid. These times were selected to demonstrate filtering. No human oligomer turnover or CSF transport rate was fitted.

With a = 2, local x peaks at 1.0824 at month 0.260 and spends about 0.288 month above 1. Z peaks at 1.0774 for lag 0.03 and does not exceed 1 on the grid for lag 0.3. With a = 3 even the longer lag 0.3 gives a peak of 1.1564. Thus a delayed measurement need not hide every pulse. There is no claim that the actual assay has zero cross-reactivity. With nonzero known cross-reactivity one would include this component in the measurement matrix below.

## 5. What a fluid assay can identify

For one class let the observed total signal be F + rC in free-equivalent units, with r > 0 now the **relative assay recovery**, distinct from a rate. Let R be the observed treated/comparator signal ratio, a the multiplicative adjustment for baseline or scale, and θ = C/(F+C). With comparator unbound, the true activity ratio under linear additivity is

```text
aR [1−(1−η)θ] / [1+(r−1)θ]
```

For aR > 1, protection in this model is possible only if aRη < r. Then θ must exceed (aR−1)/[aR(1−η)+r−1]. For the rounded month-12 comparison with η = 0.1 and a = 1, recoveries 0.8, 1 and 1.2 require more than 33.53%, 27.95% and 23.97% binding. These recoveries are sensitivity settings. The sponsor reported no detectable assay interference under tested conditions. Neither recovery bias nor a specific baseline imbalance is asserted.

More generally, two independent measurements Y₁ = a₁F + d₁C and Y₂ = a₂F + d₂C allow unique recovery of F,C if the calibrated determinant a₁d₂−a₂d₁ is nonzero. Near-zero determinants amplify error. A third, independent total can check closure. With multiple overlapping species and readout matrix W, an activity score hᵀx is identifiable without further constraints precisely when h lies in the row space of W for unrestricted interior states. Otherwise some vector v in the null space satisfies hᵀv ≠ 0. Small shifts x ± εv preserve nonnegativity and all readings while changing the score. Different scores need not straddle any given threshold. The explicit scenarios demonstrate a sign change here. Unknown potencies and transport further weaken inference.

## Reproduction

From this directory with Python 3.12 and [the pinned requirements](requirements.txt) installed, run `sh run.sh`. With uv the equivalent command is

```sh
uv run --no-project --python 3.12 --with-requirements requirements.txt sh run.sh
```

The analysis runs offline once the dependencies are installed. It reads the sibling [CSF](../dual/soluble.csv) and [PET](../mechanisms/markers.csv) tables plus the two local sponsor transcriptions. It writes [CSV tables, a figure and JSON](results/). The [tests](test_washout.py) check direct integration against the analytic PF paths, the equal-rate limit, model constraints, crossing times, numerical convergence, threshold inversion, conservation in the monomer limit, lag effects and the positive-kernel inequality. The [lab](lab.html) runs directly in a modern browser without a server.

For an optional external transcription audit, use `uv run --no-project --python 3.12 --with-requirements requirements.txt python verify_sources.py --fetch` with curl and Poppler. Omit `--fetch` to use the ignored local cache only. The checker verifies two PDF hashes, selected printed numbers and sponsor HTML table entries. Visit counts were read visually from slide 8. This does not independently validate the sponsor's analysis.
