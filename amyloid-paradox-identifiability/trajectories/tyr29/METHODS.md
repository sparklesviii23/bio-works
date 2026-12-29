# Methods and reproducibility

[Findings and primary sources](README.md) · [Analysis](isoforms.py) · [Source checks](audit.py) · [Tests](test_isoforms.py)

## Reproduction

The directory layout matches the existing simulator. From the tyr29 folder use the following commands with Python 3.12, or set PYTHON to an interpreter containing the required packages and run `sh run.sh`.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
sh run.sh
```

The computation runs offline from included numbers. It generates ten result tables and one figure and runs 13 tests. An optional source check retrieves the original article and supplemental workbook, verifies their SHA-256 digests and checks both input tables.

```sh
../.venv/bin/python -m pip install PyMuPDF==2.3 openpyxl==3.1.5
../.venv/bin/python audit.py --fetch
```

The workbook is opened read-only. The reader may warn about unsupported spreadsheet extensions. I used text cells only. No workbook is saved or changed.

## Source selection and data

I searched for combinations of tau 1N4R, 2N4R, Tyr29, Y29, pTyr29, amyloid, Aβ, human neurons, kinase studies, phosphoproteomics and isoform-resolved human tau. The [report](README.md) distinguishes evidence from live human-derived neurons, postmortem tissue, other cells, recombinant proteins and rodents. The search was targeted and cannot exclude unpublished, differently indexed or unreviewed datasets.

* The primary fits use [prior activity means and error bars](../human_factorial/neurons.csv), [pSer262 estimates](../tau_state/buchholz.csv) and [axonal enrichment centers](../tau_pair/human.csv) from [Buchholz et al.](https://doi.org/10.1002/alz.14403). I use Figure 5 alone for activity because it contains the two isoforms and matched GFP controls. Figure 4 used a different indicator and experimental groups.
* [points.csv](points.csv) contains geometric centers of individual symbols from PDF page 17. The source path numbers are zero-based. Tick marks calibrate activity to 0–100% and the pSer262 signal to 0–15 times the WT reference. The latter is a relative stain. It does not specify site occupancy. I use the symbols for verification and deletion checks only. The graphic does not establish donor identity, independence or pairing. I neither paired symbols across bars nor treated individual cells as replicates.
* In [coverage.csv](coverage.csv), the [original supplementary workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC13750096.1/pr6c00539_si_002.xlsx) was checked for sequence/modification headers, protein summary headers and sequence entries spanning the Tyr29 region in the relevant tabs. Counts include repeated rows across analyses. They are measures of reporting coverage only. No important inference rests on an absent peptide, an ambiguous modification or an unmeasured site. The study involved recombinant proteins and supplies no direct acute human exposure data.
* Timing comes from the one-minute sample in [Williamson et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC6757621/), carried forward through the [local simulator](../local_tau/local.py). No matched isoform-specific magnitude or kinetic rate is available. The [two-site model](../tau_pair/pair.py) supplies the response function and calibration.

## Estimands

C and A denote the control and exposed active percentages. The primary activity contrast is (C₁ − A₁) − (C₂ − A₂). Subscripts 1 and 2 refer to 1N4R and 2N4R. The difference between the two exposed means alone is a different estimand. The same calculation for 3R is a secondary check. Approximate variances add the group-mean variances and allow an assumed within-group control/exposed correlation ρ. Different forms are treated as independent. Actual covariances are unknown.

For the forward calculation, g is the observed drop in the tau-free GFP control and Hᵢ = Cᵢ − g. The predicted loss is g + Hᵢ Xᵢ. The rate equation is

```text
dXᵢ/dt = kᵢ Mᵢ(t) (1 − Xᵢ) − ln(2) Xᵢ / h
kᵢ = k × Sᵢ × Pᵢ × Dᵢ
```

X starts at zero. M rises linearly to a normalized peak of one at the first minute and then decays exponentially. P is the amplitude of the induced Tyr29 signal and D is downstream sensitivity. S represents assumed basal vulnerability. In the reference model S₂/S₁ = 6.88055/9.70870 ≈ 0.709. The location check also multiplies that ratio by 3.30247/5.25323, using inverse axonal enrichment as an exploratory proxy for local availability. That proxy can double-count information in the pSer262 stain. It has no direct synaptic calibration.

The fitted effective ratio r = (P₂ D₂)/(P₁ D₁) assumes common pulse shapes. Only with equal downstream sensitivities would r identify a pTyr29 peak ratio. Replacing P with cP and D with D/c for any positive c leaves the entire differential equation invariant. This is a structural property of this model. Saturation specific to the molecular step could change it.

The reference decay and recovery half-lives are 5 and 120 minutes. A secondary grid combines decay half-lives 2, 5, 10 and 20 with recovery half-lives 30, 60, 120 and 240 minutes at separate endpoints of 60 and 80 minutes. The primary analysis uses 60 minutes as the requested benchmark and the later endpoint allows for staining. Rates are refitted for each timing assumption. Very large fitted rates can be implausible. Grid points are scenarios, without sampling weights.

## Comparing the two explanations

The forward illustration matches the 1N4R mean with fixed activity baselines and fixed g. It shows the consequence of each assumed effective ratio. A two-point extra effect in 2N4R is deliberately carried over from the [previous calculation](../tau_pair/README.md) to compare smaller amplitude, faster decay, weaker downstream sensitivity and a nonlinear dependence on pSer262. The intervention switches the 2N4R model to the 1N4R pulse while holding its sensitivity and basal state unchanged. It is an idealized counterfactual. The illustrative tolerance plays no role in the joint fit.

The joint fit profiles the observed means and their standard errors. At each r I minimize the weighted squared error over the forward rate and unknown true baselines and background. Let lower-case c and a be the observed means, v = 1 − X and g₀ the observed GFP loss. For each isoform the residual e = a − v(c − g₀) has variance V = SE(a)² + v² SE(c)² − 2ρ v SE(a) SE(c). For a background shift δ, the objective after profiling the true control levels is

```text
score = Σᵢ (eᵢ + vᵢ δ)² / Vᵢ + δ² / Var(g₀)
```

The common δ is minimized analytically. The tests verify agreement with direct numerical least squares on all six observed activity means. I also fit two unconstrained-by-ratio, nonnegative effects separately and check that the best ratio reproduces this score. The boundary at zero for 2N4R reflects the observed activity increase and the imposed assumption that the triggered effect is harmful. Across eight assumptions the best solution reaches that boundary. It is not a measured zero signal.

The [profile curves](results/profile.csv) and [sensitivity bands](results/bounds.csv) use an increase of 3.84146 in this score as an exploratory likelihood-distance threshold. That reference comes from the conventional one-parameter 95% chi-squared cutoff. Boundary estimates, few experiments, uncertain SEMs and unknown pairing prevent a calibrated confidence or significance claim. I vary ρ from −0.5 to +0.5, hold g fixed in one check, allow a twofold variance inflation in another, and optionally profile S₂/S₁ by adding (s₂ − S s₁)² / (SE₂² + S² SE₁²) for the plotted basal signals sᵢ. These are one-at-a-time sensitivities. Spatial centers are treated as fixed.

The tests cover plot consistency, independent nuisance optimization, boundary behavior, grid checks of the fitted rates, curve equivalence, equalized pulses and matched endpoints. No fitted rate is an estimate of brain concentration, amyloid dose or clinical benefit.
