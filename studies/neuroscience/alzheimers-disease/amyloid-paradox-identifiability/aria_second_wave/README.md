# ARIA-E and the second wave

[Open the offline lab](lab.html) · [Read the five-page mathematical study](second_wave.pdf) · [Check the human evidence](EVIDENCE.md) · [Inspect the vessel equations](micro/METHODS.md)

**What can be solved?** Under explicit conditions, recurrence separates persistent susceptibility from uniform acquired protection. The published counts lack the exposure histories, matched comparison group and observation windows needed to decide which biology dominates. A lower second peak by itself cannot establish healing.

## Explore the experiments

Open `lab.html` in a browser. All rendering, calculations and exports run locally. No installation or server is needed.

1. In **Vessel explorer**, orbit the cutaway, zoom, switch to **Lumen** to travel inside the blood column or **Tissue** to inspect astrocytes and wall deposits. **Slice** shows a computed cross-section. Click a layer to measure modeled excess fluid. The motion button controls blood flow. **Run** advances the weeks of the experiment.
2. Select **Match both peaks without protection**. This loads a paired counterexample. Both runs reach 1.661% then 0.178% mean excess fluid. They have different wall responses, drainage and amyloid return. The first peaks are one week apart. Inspect the radial profiles or export the weekly fields. Changing vessel conditions exits this comparison.
3. In **Rechallenge**, choose **Same early challenge**, set years off to zero and compare early, late and event-free MRI histories. A models uniform protection and B models persistent frailty. Adjust the mixed model, selection bias, injury and early drive share. Change to **Fraction of initial wall amyloid** to see how independent wall return changes the second wave. Try changing PET growth alone.
4. In **Trial evidence**, look up the initial and repeat episode counts. Microbleeds and superficial siderosis inform the first-course reference. Joint MRI and genotype recurrence rates are unavailable. Small subgroup counts carry substantial uncertainty.

The model arteriole has a 36 µm lumen, a layered wall, moving biconcave red cells and 40 radial tissue shells. The renderer is illustrative. The numerical solver approximates flow and radial excess-fluid transport. It omits three-dimensional cellular interactions, adaptive immunity, whole-brain anatomy, hemorrhage and the MRI observation process. The two simulators share selected scenario assumptions. Neither converts a local fluid value to patient risk. See the [rendering notes](vessel/README.md).

## Findings and caveats

- **Human data.** [Zimmer et al.](https://doi.org/10.1001/jamaneurol.2025.0065) report 259/444 early MRI cases, and 99/315 people had another episode after receiving further treatment following resolution. The second group was selected. Follow-up and number of remaining infusions varied. The earlier analysis used an incorrect 144/247 denominator, now corrected in its source and report.
- **A deliberately simple benchmark.** Using [the joint baseline MRI and APOE counts](results/mri_cells.csv), measured groups alone produce about 81 early cases given 19 equal challenges, complete observation and homogeneous risk within each group. Matching 259 requires 54.1% of total effective challenge by the third interval under those assumptions. Infusions were unequal, and scans and exposure opportunities varied. The difference cannot be assigned uniquely to repair.
- **The exact comparison.** A continuum of models has identical [first-event curves](results/first_course.csv). If a common early challenge accounts for 3/19 of the total and is repeated unchanged, fixed frailty implies 51.0–58.1% among prior cases and 0.07–2.05% among those initially event-free. These are sharp model bounds at the pooled point estimates. They are inapplicable to the unmatched 99/315 as a direct clinical test. [Vary the clock](results/matched_replay_bounds.csv) or see [the proof](second_wave.pdf).
- **A weaker challenge can mimic protection.** In [synthetic recovery](results/synthetic_recovery.csv), a pure fixed-frailty population with a quarter of the presumed repeat challenge gives a median estimate of 0.62 for the frailty share on a 0–1 scale. With the correct challenge it gives 1.00. The parameter partitions the log-hazard decline in this particular family.
- **The pause matters through several routes.** [The PET study](https://doi.org/10.1002/alz.72066) estimates a median 2.4 CL/year after completion. Linear extrapolation implies a 7.2 CL increase in three years. It supplies neither wall amyloid recovery nor a restart risk. In the [local simulator](micro/results.json), keeping restart PET at 15.32 CL while varying wall return from 0 to 0.5/year changes the protected peak from 0.065% to 0.468% excess fluid. Both are hypothetical.
- **The informative observation.** Compare early, late and event-free histories among people at comparable exposure and surveillance, without inducing research rechallenges. Link MRI dates, symptoms, resolution, drug exposure, protocol changes, PET and wall markers to the reasons people stop or return. Examine the repeat-risk gradient and how it changes with time off. Persistent injury can generate a gradient, while selective return can hide one. Severe and fatal events have been reported. No safe interval, personal risk or treatment rule follows.

## Reproduce

Run `./reproduce.sh` with Node.js 20 or newer for the core analysis below. The existing viewer bundle contains Three.js and its MIT notice. No npm installation is required for the following commands.

```sh
node analyze.js
node micro/contrasts.js > micro/results.json
node build.js
node --test test_theory.js micro/test_micro.js
```

[The inputs](evidence.json) are manually checked published counts. [The analysis](analyze.js) writes [counts and Wilson intervals](results/counts.json), [model results](results/theory.json), the sensitivity tables and the [synthetic restart grid](results/synthetic_restart.csv). The resampling seed is 468201. The grid crosses three assumed early drive shares, four genotype references, five MRI references, four prior histories, three substrate assumptions and seven gaps. Risks are fractions. A, B and mixed are the chosen history and the columns ending in `_free` give the matched event-free reference. Overlapping reference groups must not be added together. The 52-week substrate course and normalized 19-interval exposure clock are separate hypothetical constructs.

Run `./reproduce.sh --full` for all steps. Set `PYTHON` to choose an interpreter. Optional independent checks require Python with SciPy, NumPy, Matplotlib and Playwright, a local Chrome installation for browser checks and Tectonic for typesetting. [The viewer source](vessel/README.md) has its own rebuild and WebGL fallback tests.

```sh
python3 verify_bounds.py
python3 paper_figures.py
tectonic second_wave.tex
python3 smoke.py
```

The [independent optimization](verify_bounds.py) checks the continuous proof numerically on a fixed grid and a grid supplemented with extremal hazards. [LP results](results/lp.csv) report discrepancies. The seeded bootstrap treats early, late and no event as three multinomial categories. The reported intervals capture sampling variation only. The proof and equations are in [the LaTeX source](second_wave.tex).

The offline lab contains no patient records. The project follows the parent repository licence. The bundled Three.js notice is in [vessel/THREE-LICENSE.txt](vessel/THREE-LICENSE.txt).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)
