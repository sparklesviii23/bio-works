# How the first-hour comparison was run

[Findings and sources](README.md) · [Code](candidates.py) · [Tests](test_candidates.py)

## Reproduction

The bundled files preserve the original directory layout. With Python 3.12 and the listed dependencies installed, run `sh run.sh` from this folder. For a new environment, use the commands below.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
sh run.sh
```

The analysis runs offline and writes 11 CSV files and one PNG. The script runs 14 tests. Set PYTHON to override the interpreter. [extract.py](extract.py) can independently verify the 14 selected occupancy entries against an open, hash-pinned Word supplement with `../.venv/bin/python extract.py --fetch`. Original papers are excluded from the archive.

## Evidence selection and source checks

This was a targeted search of primary publications using amyloid exposure, synapses, phosphorylation, acetylation, cleavage, kinetics, human neurons, synaptosomes and individual residues as search terms. The question concerns the identity of a chemical change to endogenous tau. Uptake of supplied aggregates, bulk relocation and isoform identity describe different mechanisms. Human disease association, human exposure timing, and protection under site-specific perturbation are separate evidence types. A causal identification would require resolving all three of the following in a comparable human preparation.

1. Does an induced change occur at the site of interest before the activity deficit?
2. Is the change present in the relevant synaptic compartment?
3. Is the change necessary for the deficit when baseline tau functions and amyloid engagement are preserved?

No site met all three criteria in the publications reviewed. The prioritization is qualitative. A site with missing measurements is unresolved. The comparison excludes [the retracted Larson et al. paper](https://pubmed.ncbi.nlm.nih.gov/40050120/). It gives no numerical probability of causation. The report links the primary sources for the candidates, including the nonhuman results.

* [Buchholz et al.](https://doi.org/10.1002/alz.14403) supplied the activity target and the six-isoform test. The [activity summaries](../human_factorial/neurons.csv) and [basal pSer262 values](../tau_state/buchholz.csv) come from plotted means and error bars from Figures 4E and 5B, C and G. The activity and phosphorylation measurements are group-level summaries, without matched cell records. See the [activity extraction](../human_factorial/extract.py) and [isoform audit](../tau_state/audit.py). The pSer262 variable is a relative staining signal. It cannot be interpreted as the percentage of tau carrying a phosphate. The two activity experiments used different indicators and distinct controls. Their contrasts stay separate.
* [Horie et al., Additional file 1, Table S1](https://pmc-oa-opendata.s3.amazonaws.com/PMC7450927.1/40478_2020_1019_MOESM1_ESM.docx) provides region-averaged estimates from two AD and two control participants. The extraction takes all unambiguous single-site rows marked as common to all isoforms, soluble fraction only. Values below quantification stay NQ. The published fold category is retained. The final column of [the input file](horie.csv) records use of an AQUA peptide. Neither Ser262 nor Ser356 had such a reference standard in this table. Cross-site differences could also reflect measurement chemistry. A larger relative contrast can coexist with a small absolute change. No postmortem value enters the acute model.
* [Williamson et al., Figure 5](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5) supplied the peak sample time in [the previous simulator inputs](../local_tau/evidence.csv). I used the authors’ assignment of the signal to pTyr29. The actual maximum could be earlier. The antibody result provides no site-resolved synaptic occupancy or residence time. Neither the concentration nor the preparation was matched to the functional study.
* [Sato et al., summary and Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/) supplied intracellular human neuronal turnover times and the CNS comparison. The Tyr29-containing and Ser262-containing peptides represent their sequence intervals. Their turnover is distinct from phosphate kinetics. The fast 4R-specific peptide is a sensitivity case.
* [Kanaan et al., Figure 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC3272324/) measured half-times of 11.88 and 22.91 minutes in recombinant human tau monomers and filaments. These test chemical plausibility outside living neurons. I used each as a hypothetical sustained rise half-time for pTyr18 only. For a 15-minute response half-time the required scales are 0.299 and 0.377 respectively. There is no estimate of the actual scale under amyloid. [Numeric inputs](inputs.csv)

## Activity and isoform comparisons

The existing [local tau simulator](../local_tau/local.py) computes the difference of the two losses in Figure 4E, D = 15.958479 − 1.041957 = 14.916522 percentage points. For a model where the background loss first removes some available activity, H = 62.208650 − 1.041957 = 61.166693 points remain. The required response fraction Q = D/H = 0.243867. This is a functional fraction. It cannot determine molecular occupancy, synapse counts, or the percentage of a clinical deficit attributable to tau. Adaptation in knockout cultures, astrocyte support and a tau-independent pathway that behaves differently in each genotype could change the interpretation.

For each restored form in Figure 5 let C be control activity, L the loss under exposure, x basal pSer262 relative to wild type and g the loss in the GFP-only control. Negative losses denote increases. I used L = g + (C − g) f(x). If f starts at zero and is increasing and concave then f(b) ≥ f(a) b/a for 0 ≤ b ≤ a. Substituting 1N4R for a and 2N4R for b yields the lower bound in [priming.csv](results/priming.csv). Equality is the proportional model. Repeating the calculation on signal above a floor of one yields 7.86 points. A steep sigmoidal or isoform-dependent response can evade this constraint.

For sensitivity to noise, the standard error of the predicted-minus-measured gap is the square root of the gradient–covariance quadratic form. The numerical gradient uses the six activity means and two basal signals. It accounts for reuse of the GFP and control means. Within each control–exposure pair the assumed correlation is −0.5, 0 or 0.5. Other correlations are set to zero. Figure A uses zero correlation. Group sizes are small, the relative signals can have a common denominator and the pair was selected after inspection. These calculations are descriptive.

Leave-one-form-out models fit unweighted squared errors in activity loss on the other five group means. The slope is constrained to nonnegative predictions of the induced fraction up to one over the observed predictor range. Candidate predictors are zero, a constant, x, max(x−1,0) and x/(3+x). The last scale is illustrative. The GFP contrast is fixed in each. WT is excluded from fitting these restored forms.

## Kinetic calculations

The existing [step and pulse functions](../local_tau/local.py) implement the first-order response dR/dt = ln(2)(M−R)/h. The signal M is normalized to one. A steady input rises exponentially after an assumed delay. A pulse rises linearly to one by the peak sample and decays exponentially. Predicted loss is H × scale × R, with scale ≤ 1 in the reversible capacity calculation. I optimized the response half-time separately for each pulse decay, allowing an instantaneous response, and analyzed for the shortest feasible decay. For sustained signals I also analyzed for the latest compatible onset at equal rise and response half-times. Negative onset means the signal would need to begin before exposure for that combination. The 80-minute scenario permits continued input during staining. The [prior timing analysis](../local_tau/METHODS.md) also considers stimulus removal.

The separate clearance calculation assumes a first-order pool at steady state with constant synthesis. Halting all clearance for t minutes yields fractional growth ln(2)t/(1440 × half-life in days). Multiplying by H assumes one-to-one fractional conversion into activity loss. The gain needed to hit D is Q divided by fractional growth. This conditional calculation does not constrain fast modifications of pre-existing molecules.

## Matching four mechanisms

For the persistent response I generalized the previous simulator’s recovering state to four inputs. In minutes, a disturbed fraction X follows

```text
dX/dt = k M(t) (1 − X) − ln(2) X / recovery_half
X(0) = 0
predicted extra loss = H X
```

I used a piecewise-constant midpoint drive with exact integration on each 0.025-minute step. Tests compare it with the original solver for pulses, a closed-form constant-input solution and a finer grid. The four reference inputs are a one-minute peak followed by five-minute decay half-life, an immediate rise with a 15-minute half-time, the same rise after 30 minutes and a constant susceptibility to amyloid with no modification required. The reference recovery half-life is 120 minutes. Each trajectory has one independently fitted effective rate k chosen to reproduce Q at the readout. The rates combine unknown signal magnitude and downstream coupling. The curves demonstrate non-uniqueness by construction.

Across both endpoints the 80 fits vary pulse half-life (2, 5, 10 minutes), rise half-time (5, 15, 30) and recovery half-life (30, 60, 120, 240). No upper biological bound on k was assumed. The most extreme combination, a two-minute decay with 30-minute recovery and 80-minute endpoint, requires about 92 per minute, illustrating how an unrestricted fit can require extreme gains. A match offers no independent evidence for a mechanism.

For a virtual interruption at minute m, I set the newly induced signal and its subsequent production to zero. Residual loss at endpoint T is H X(m) 2^(-(T−m)/recovery_half). The pre-existing susceptibility input is unchanged because no induced tau state exists in that scenario. This is an ideal mathematical intervention. Real interventions could change basal function, incompletely suppress the signal or act on several sites. The predicted rescue is reported in percentage points.

For [timing.csv](results/timing.csv), I compared the minimum and maximum predictions within each mechanism at one-minute intervals through 60 minutes. The distance between two ranges is zero when they overlap. The smallest of the six pairwise gaps measures how well the worst-separated pair can be distinguished under those assumptions. Near minute 10, brief and sustained responses are separated even though some other pairs are close. Grid ranges exclude measurement noise and structural uncertainty outside these models. They do not establish clinical precision or the optimum time for a real experiment.
