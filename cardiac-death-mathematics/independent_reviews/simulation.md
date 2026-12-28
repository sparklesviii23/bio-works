# Independent review of the synthetic cable and recovery study

**27 December 2026 UTC · Reviewer scope: numerical and statistical replication of Paper B simulations.**

**Verdict.** The saved calculations reproduce. They support a conditional example of how spatial sampling can distinguish two prescribed patterns of slowing, and an unusually clear warning about confident classification under a change in effect size. They do not identify a human mechanism. The strongest limitation is the fixed list of templates. A weaker pure recovery perturbation was usually classified as coupled, even though its generator contained no change to coupling. The numerical discrepancies observed here are too small to explain that reversal.

## Replication and numerical evidence

From the project root run `uv run --no-project --with numpy==2.5.5 --with scipy==1.18.1 python independent_reviews/check_simulation.py`. I used the cached versions with `uv run --offline --no-project --with numpy --with scipy python -u independent_reviews/check_simulation.py` (exit 0, CPython 3.13.5, Apple clang 21.0.0, C++17 -O3, arm64). The script reads only synthetic files, prints result hashes and uses a temporary executable inside the review directory. It imports neither production Python module. It replays the logged C++ calls, checks the fitted point and reported errors, uses an independent adaptive time integrator for D and S, and adds a finer mesh. It does not independently optimize the fitted strength or establish a unique optimum.

* The voltage and gate reactions match [Mitchell & Schaeffer, equations 1–4 and Figure 1](https://webhome.phy.duke.edu/~qelectron/pubs/BullMathBio65_767.pdf#page=3), with closing chosen at equality. Diffusion, initial front, family coefficients, observation locations and the 0.5 duration threshold are study choices. The source defines duration using the gate threshold 0.13 on p. 772. Report the study endpoint as local time above 0.5. Its units are ms. It is neither a clinical activation–recovery interval nor a surface potential.
* The face fluxes cancel pairwise, with zero exterior flux. Across logged runs the maximum diffusion number based on 0.1 mm²/ms is 0.4. The cosine heat error ratios were 3.9998 and 3.9999 under mesh halving, with final absolute integrated mass at most 4.28 × 10⁻¹⁶ for this zero-mean mode. This checks linear diffusion. It gives no general stability guarantee across the gate discontinuity or nonphysical inputs.
* For strength 0.5, maximum changes across the three reported components were 0.000225 ms on halving the time step at 0.1 mm, 0.000888 ms on changing integrator, and 0.005960 ms on extending the right boundary from 30 to 40 mm. The largest template-to-validation component change was 0.179592 ms (S). **Total** transit is a sum, with a larger maximum change of 0.218981 ms (D), about 5.5% of the stipulated 4 ms noise SD. Use the correct maximum for each feature. These are differences between computations, not certified error bounds.
* Further halving the validation mesh and step to 0.025 mm and 0.0025 ms changed the components by at most 0.044394 ms at strength 0.5 and 0.022159 ms at 0.35. Independent DOP853 with conservative flux differences at 0.2 mm gave two crossings per sensor and maximum deviations from midpoint of 0.001766 ms (D) and 0.001384 ms (S). The saved adaptive RK45 check gives 0.013376 ms for D. Both adaptive comparisons share the same spatial discretization. None tests an alternative biological model.

## Recovered results

I regenerated the innovations with seed 20261227, formed rescaled products of per-person densities, averaged D and R densities **before** multiplying over members for M, and sorted probabilities to construct the smallest ≥95% sets with tied labels included. All nine matrices and all reported metrics agreed to absolute tolerance 2 × 10⁻¹². The Gaussian testing formula and illustrative quadratic profiles also check out. All nine analytic Monte Carlo proportions were within four binomial standard errors of their formulas. The comment at `recovery.py:85` mentions a common error floor, but the analytic draws are independent. The profiles are illustrative curves, with no cable parameter fit.

Each row below represents 5,000 groups of eight synthetic members, with 1,000 groups per generating family. Rows share innovations. “Confident” means maximum posterior at least 0.95. Numerical coverage concerns inclusion of the generating **label** in a posterior set.

| Scenario | Correct | Confident | Wrong and confident | Covered |
|---|---:|---:|---:|---:|
| Transit | 4935 | 4841 | 20 | 4980 |
| Transit and duration | 4945 | 4866 | 17 | 4983 |
| Segments and duration | 4987 | 5000 | 13 | 4987 |
| 2 ms noise | 4987 | 5000 | 13 | 4987 |
| 10 ms noise | 4883 | 4561 | 26 | 4972 |
| Eightfold C prior weight | 4987 | 5000 | 13 | 4987 |
| 50% independent feature loss | 4950 | 4814 | 21 | 4979 |
| +6 ms on every feature | 4987 | 4998 | 13 | 4987 |
| Strength 0.35 | 4189 | 4798 | 719 | 4279 |

## Findings and repairs

**SIM-1 · High · Closed candidate list and false certainty** (`recovery.py:47–75,92–95`, `research_logs/lock.md`). At strength 0.35, 716/1,000 R groups went to C and 656/1,000 R-generated groups were confidently misclassified. Weak R lies 10.232 ms from the C template and 11.840 ms from R in Euclidean feature space. The labels describe the perturbed parameters, not orthogonal observables. The experiment shifts every strength to 0.35, with no within-family variation in strength. Overall, 719/5,000 = 14.38% were wrong and confident, or 719/4,798 = 14.99% among confident calls. R set coverage fell to 34.4%. Mean log loss 2.418 nats exceeded the uniform predictor's 1.609 despite 83.78% accuracy. This is a material failure of probability calibration. A confidence flag alone cannot reject an inadequate model. Preserve this negative result. Before interpreting a winning family, test an absolute goodness-of-fit rejection rule calibrated on separate synthetic groups, allow unknown strength and location in competing families, and evaluate false acceptance on new, omitted generators. Keep N as an unresolved evidence assessment unless such a test is implemented.

**SIM-2 · High · Interpretation of mixture and equivalence** (`cable.cpp:24–28`, `recovery.py:41,51–61`). All 13 local errors were homogeneous M realizations (five all D, eight all R). Under M the probability of such a group is 2/256. With uniform family priors, even noiseless subtype observations leave minimum overall classification error of at least (2/256)/5 = 0.15625%, since either homogeneous draw is indistinguishable from a pure group and the pure label has greater prior-weighted likelihood. This explains the noise plateau. It does not establish that a within-person combination can generally be distinguished from a population mixture. Labels here are fixed by their templates, with no free mixture fitting or label-switching test. Vary group size, mixing probability, overlap and measurement dependence. The `equalS` branch is literally the D equation under another name. Treat it as an implementation identity only. S represents reduced edge coupling, with no tissue assay, histology, geometry, ECG lead field, clinical phenotype or VF process. No necessary, sufficient or unique human cause follows.

**SIM-3 · High if generalized · Apparently conflicting transit results** (`challenge.py:38–51`, `protocol.md:3–5`). With strengths both 0.5 the fine D and S totals differ by 6.3502 ms, and the five-family experiment pools eight members per decision. The exploratory binary challenge instead fits D at 0.41438347 against S at 0.5 on the coarse grid and classifies one observation at a time. Coarse totals tie exactly at output precision. The strict comparison assigns all 20,000 totals to D, producing 50% error by balance. Fine-grid totals differ by 0.04537 ms, yielding 49.774% oracle error at 4 ms SD. On the additional finer grid that difference is 0.05627 ms. Avoid claims of exact continuous-model equivalence or a unique fitted parameter. The segment distance remains large (12.6861 then 12.6614 ms). For two independent segment errors the fine oracle error is 5.640%, and the coarse rule misses 546 D and 609 S out of 10,000 each, or 5.775% overall (Monte Carlo SE 0.165 percentage points). These results are compatible. Label the challenge exploratory and retain its separate denominator. Its “local” excludes duration, unlike the main study.

**SIM-4 · Moderate · Timing covariance and offset** (`recovery.py:43–59`, `challenge.py:43–50`). Each observation scheme adds fresh feature-scale noise. Two independent 4 ms segment errors imply a summed SD of 5.657 ms, while the separately modeled total has 4 ms SD. A common timestamp shift cancels from every difference. The offset run adds bias directly to each derived feature. Rename it accordingly. As an independent sensitivity check, suppose the three activation timestamps have independent Gaussian errors of variance 8 ms² each. Both segment times and total still have 4 ms SD, but adjacent segments share covariance −8 ms². Substituting their covariance matrix Σ and segment mean difference Δ into Φ(−√(ΔᵀΣ⁻¹Δ)/2) raises the segment oracle error to **9.770%**. This assumption is illustrative. Simulate all features from common timestamps, include shared error with duration and validate error scales before quantitative transfer.

**SIM-5 · Moderate for reproducibility · Incomplete failure history** (`recovery.py:15–41`, `challenge.py:25–37,52`). The saved records contain 36/36 successful main executable calls and 14/14 successful challenge calls, including repeated evaluations. All replayed successfully. The adaptive comparison is separate. Neither file enumerates every historical attempt. Main logging replaces the prior file, stops at first failure and omits stderr. Challenge logging reaches disk only after successful completion. A failed rerun can leave stale successful summaries. Persist run-specific, append-only records including arguments, return code, output, stderr, solver and assertion failures, start/completion state and input hashes. Test by injecting a failed call and checking that the attempt survives and no prior result is marked current.

**SIM-6 · Moderate for extension · Input and event checks** (`cable.cpp:14–28,38,53,62`). Independent probes produced exit 3 for excessive diffusion number and 5 for zero bulk coupling. Unknown method and family each returned success. S at 0.8 passes the initial domain check despite negative diffusivity and later exits 4. None occurs in the saved design. Reject invalid names, nonfinite arguments and negative face coefficients up front. Validate sampling indices before access (e.g. 10 cells over 120 mm rounds the first sensor to index zero and accesses index −1). Require mesh alignment or interpolate at physical coordinates. Count and check event order instead of retaining only the last up/down crossings. Add regression tests for these cases, separate from the successful study calls.

## Snapshot

SHA-256 prefixes at review time identify the audited versions. Reopen dependent claims after changes.

| Input | SHA-256 prefix |
|---|---|
| simulations/protocol.md | efdf276b4447ac8a |
| simulations/cable.cpp | 11efb8f36e96de9a |
| simulations/recovery.py | 322a1bb2d2ef940e |
| simulations/challenge.py | fa9551a0953978f0 |
| results/simulation.json | da9ba3ff45abff5b |
| results/challenge.json | b3a4cfc586743069 |
| results/cable_runs.json | 4ee7cef3830fdae9 |
