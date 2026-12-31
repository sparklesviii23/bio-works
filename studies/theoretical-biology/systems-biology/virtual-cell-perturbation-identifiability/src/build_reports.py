"""Generate README.md and LaTeX manuscript programmatically from results/*.json, then compile PDF."""

from __future__ import annotations

import subprocess

from src.common import PAPER, RESULTS, ROOT, read_json
from src import build_external


def _p_fmt(p: float) -> str:
    return f"{p:.2e}" if p < 1e-3 else f"{p:.3f}"


def main() -> None:
    external = build_external.evidence()
    aud = read_json(RESULTS / "input_audit.json")
    m1 = read_json(RESULTS / "module1_theorems_verified.json")
    m2 = read_json(RESULTS / "module2_empirical_wall.json")
    m3 = read_json(RESULTS / "module3_optimal_design.json")
    m4 = read_json(RESULTS / "module4_cross_lineage_and_timeseries.json")
    m5 = read_json(RESULTS / "module5_multimodal_priors.json")
    m6 = read_json(RESULTS / "module6_foundation_models_audit.json")

    follow = read_json(RESULTS / "module8_prediction_errors.json")
    readouts = read_json(RESULTS / "module9_readout_interventions.json")
    weight_trial = read_json(RESULTS / "module10_pretraining.json")
    weights = weight_trial["tuned_128"]["cls_full"]["arms"]
    old_pair = read_json(RESULTS / "module10_composition.json")["results"]["archived"]
    static = read_json(RESULTS / "module10_static.json")["scores"]
    gf_scores = readouts["primary"]["scores"]
    seen = readouts["seen_vs_unseen"]["methods"]["geneformer"]
    fm = follow["primary"]["models"]
    loss = fm["scgpt"]["squared_l2"]
    dec = follow["decoder_sensitivity"]["geneformer"]
    summaries = []
    for model, detail in sorted(fm.items(), key=lambda item: item[1]["raw"]["loss"]):
        raw = detail["raw"]
        scores = detail["squared_l2"]
        summaries.append(f"| {model} | {raw['loss']:.3f} | {raw['residual']:.3f} | "
                         f"{scores['measured_main_plus_interaction']:.3f} | "
                         f"{detail['with_validation_intercept']['both']:.3f} |")
    t1 = m1["theorem_1_rank_and_gauge"]
    t2 = m1["theorem_2_bursty_crlb_fano"]
    t3 = m1["theorem_3_conditional_crossover"]
    t4 = m1["theorem_4_d_optimal_submodular"]
    t5 = m4["theorem_5_krylov_verified"]

    dn = aud["datasets"]["norman2019"]
    de = aud["datasets"]["adamson2016_epistasis"]
    total_all_cells = int(aud["total_qc_cells"] + m4["total_dixit_qc_cells"])

    ae = m2["norman2019"]["ahlmann_eltze_baseline_check"]
    ed = m2["norman2019"]["energy_decomposition"]
    pd_ = m2["norman2019"]["pair_detectability"]
    ms = m2["norman2019"]["legacy_m_star_heuristic"]
    tri = m2["adamson2016_epistasis"]["triple_3way"]

    b_rows = m3["budgets"]

    cl = m4["cross_lineage_summary"]
    dyn_dc = m4["longitudinal_krylov_real"]["mouse_dc_0h_to_3h"]
    dyn_k = m4["longitudinal_krylov_real"]["human_k562_7d_to_13d"]

    pi5 = m5["priors_inventory"]
    en5 = m5["enrichment_tests"]
    lc5 = m5["loocv_oracle_comparison"]
    st5 = m5["sealed_test_B25_comparison"]

    max_drop_err = max(c["dropout_abs_err"] for c in t2["mc_grid_checks"])

    md_budget_rows = "\n".join(
        f"| {r['budget_B']} | {r['d_opt_mse_red_mean']:+.2f}% | {r['d_opt_r_flat_mean']:+.3f} | "
        f"{r['top_mag_heur_mse_red_mean']:+.2f}% | {r['unit_norm_d_opt_mse_red_mean']:+.2f}% | "
        f"{r['random_mse_red_mean']:+.2f}% | {r['d_opt_minus_rand_mean_pp']:+.2f} pp | "
        f"{r['d_opt_beats_rand_frac']*100:.0f}% | {_p_fmt(r['paired_ttest_p_d_vs_rand'])} |"
        for r in b_rows
    )
    tex_budget_rows = "\n".join(
        f"{r['budget_B']} & {r['d_opt_mse_red_mean']:+.2f}\\% & {r['d_opt_r_flat_mean']:+.3f} & "
        f"{r['top_mag_heur_mse_red_mean']:+.2f}\\% & {r['unit_norm_d_opt_mse_red_mean']:+.2f}\\% & "
        f"{r['random_mse_red_mean']:+.2f}\\% & {r['d_opt_minus_rand_mean_pp']:+.2f} pp & "
        f"{r['d_opt_beats_rand_frac']*100:.0f}\\% & {_p_fmt(r['paired_ttest_p_d_vs_rand'])} \\\\"
        for r in b_rows
    )

    def _fmt_mae(v: float, dash: str) -> str:
        return dash if v == 0 else f"{v:.4f}"

    md_cl_rows = "\n".join(
        f"| {c['cohort']} | {c['species']} | {c['n_cells']:,} | {c['n_singles']} | {c['r_eff']:.2f} | "
        f"{c['top10_var_pct']:.1f}% | {c['nb_alpha']:.3f} | {_fmt_mae(c['nb_mae'], '—')} |"
        for c in cl
    )
    tex_cl_rows = "\n".join(
        f"{c['cohort']} & {c['species']} & {c['n_cells']:,} & {c['n_singles']} & {c['r_eff']:.2f} & "
        f"{c['top10_var_pct']:.1f}\\% & {c['nb_alpha']:.3f} & {_fmt_mae(c['nb_mae'], '---')} \\\\"
        for c in cl
    )

    sim = t3["numeric_check"]
    sub = m2["norman2019"]["subsampling_curves"]
    curves = sub["curves"]
    n_pairs = sub["n_doubles_evaluated"]
    old = ms["m_star_cells_per_arm"]
    lower = sum(r["paired_difference_mean"] < 0 for r in curves)
    md_losses, tex_losses = [], []
    for r in curves:
        cells = [str(r["m_cells_per_arm"]), f"{r['lin_mse_mean']:.6f}",
                 f"{r['bilinear_mse_mean']:.6f}", f"{r['paired_difference_mean']:+.6f}",
                 f"{r['paired_difference_sd']:.6f}", f"{r['bilinear_wins_draws']}/{r['n_draws']}"]
        md_losses.append("| " + " | ".join(cells) + " |")
        tex_losses.append(" & ".join(cells) + r" \\")
    metrics = m6["matched_metrics"]
    cor, l2 = metrics["pearson_delta"], metrics["l2"]
    high, low = m6["n_high"], m6["n_low"]
    labels = {"geneformer": "Geneformer", "scgpt": "scGPT", "scfoundation": "scFoundation",
              "scbert": "scBERT", "uce": "UCE", "gears": "GEARS", "cpa": "CPA"}
    tests = [v for metric in metrics.values() for v in metric["models"].values()]
    ps = [t["high_minus_low_holm_p"] for t in tests]
    significant = sum(p < 0.05 for p in ps)
    behind = sum(t["all_gain"] < 0 for t in tests)
    md_scores, tex_scores = [], []
    for key, name in labels.items():
        fields = [name]
        for metric in (cor, l2):
            row = metric["models"][key]
            fields += [f"{row['low_gain']:+.3f}", f"{row['high_gain']:+.3f}",
                       f"{row['high_wins']}/{high}", _p_fmt(row["high_minus_low_holm_p"])]
        md_scores.append("| " + " | ".join(fields) + " |")
        tex_scores.append(" & ".join([rf"\texttt{{{key}}}", *fields[1:]]) + r" \\")
    join = "\n".join
    fig = {i: next((ROOT / "figures").glob(f"F{i}_*.pdf")).name for i in range(1, 7)}
    links = " · ".join(f"[F{i}](figures/{file})" for i, file in fig.items())
    stem = "virtual_cell_perturbation_identifiability"
    source = "https://www.nature.com/articles/s41592-025-02772-6"
    readme = f"""# Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Author**  Pomirleanu Vlad-Andrei · December 2026

**Verification status**  Symbolic derivations and numerical checks apply under the assumptions stated in the paper. Empirical results come from public data and fitted models.

**Scope**  The original analysis includes {total_all_cells:,} quality-filtered cells. Two additional human screens contribute {external['cells']:,} cells under separate inclusion rules.

[Paper](paper/{stem}.pdf) · [External validation](paper/external_validation.pdf) · [Threshold and prediction error supplement](paper/threshold_and_prediction_errors.pdf) · [Model diagnostics](paper/model_diagnostics.pdf) · [Pretraining trials](paper/pretraining_trials.pdf) · [Offline explorer](interactive/explorer.html) · [Revision notes](DESIGN_DECISIONS.md) · [Original protocol](PROTOCOL.md) · [Results](results)

{build_external.readme(external)}

## What did the matched Norman comparisons show?

**The way Geneformer represents a pair matters.** Hold the archived output regression fixed. Replace only the joint representation at query time with a scaled sum of its two single representations plus an offset. Estimate this mapping from training embeddings alone. Mean squared L2 falls from {old_pair['fixed_penalty']['direct']:.3f} to {old_pair['fixed_penalty']['recombined']:.3f}, improving all five splits. A calibrated sum of measured effects alone scores {gf_scores['calibrated']['loss']:.3f}.

**The pretraining comparison depends on the readout.** Three matched starts on each split compare a historical 12-layer Geneformer checkpoint with fresh weights. These are new fits under a short condition-classification schedule. Lower test error is better.

| Full-response regression | Pretrained | Fresh initialization |
|---|---:|---:|
| Initial validation grid | {weights['pretrained']['loss']:.3f} | {weights['random']['loss']:.3f} |
| Wider grid, including weaker penalties | {weights['pretrained']['extended_loss']:.3f} | {weights['random']['extended_loss']:.3f} |

All 15 random-arm fits selected the weakest initial penalty. Extending both grids changed the ranking. The artificial zero control feature dominated the random model’s feature scale. Its share was under 1% in the archived Geneformer run, so this sensitivity does not explain the archived deficit. The short classifier training achieved low accuracy, and the five partitions share many observations. The analysis cannot predict how longer fine-tuning would change the comparison.

**Some learned features help, with little improvement beyond known single effects.** Adding a product of two pretrained scGPT gene vectors to a measured-feature regression changes loss from {static['sum_calibrated']['measured']['loss']:.4f} to {static['mixed']['scgpt']['loss']:.4f}. Five of 99 shuffled assignments performed at least as well. A separate small neural network isolates the costs of masking gene labels and using a fourth-power objective. A frozen scBERT replay and reduced UCE-style predictor test additional mechanisms. Full checkpoint-specific effects for these other systems remain unresolved.

[Training methods](PRETRAINING_METHODS.md) · [Local comparison plan](PRETRAINING_PLAN.md) · [Matched results](results/module10_pretraining.json) · [Pair representations](results/module10_composition.json) · [Additional features](results/module10_incremental.json) · [Static scGPT](results/module10_static.json) · [Neural training](results/module10_factorial.json) · [scBERT](results/module10_scbert.json) · [Input trials](results/module10_adapters.json)

## Which conclusions held up?

- **Different stable systems can agree on every measured single perturbation.** The original construction produced {t1['initial_unstable']} unstable second matrices. Shrinking those updates retained all {len(t1['trials'])} pairs. Both Jacobians now pass the stability check. The largest single-response discrepancy was {t1['max_single_response_diff']:.2e}.
- **The crossover depends on the assumptions.** The simulated switch occurred at {sim['empirical_m_star_inverse_m_interpolation']:.2f} replicates per coefficient against {sim['analytic_m_star']:.2f} predicted. In the Norman data, a bilinear correction lowered average prediction error at {lower} of {len(curves)} sample sizes, including both sides of the old {old:.1f}-cell estimate.
- **The additive baseline still led the published models on average.** It led in {behind} of {len(ps)} matched model and metric comparisons. Individual wins depended on the metric. After Holm correction, {significant} of {len(ps)} tests detected a difference in relative performance between higher- and lower-signal pairs at 5%.

## Follow-up · Can a cell count guarantee success?

**No universal count guarantees an advantage on a new pair.** Two systems can produce identical training observations, even with unlimited replicates. The hidden interaction can point in opposite directions in those systems. Any rule that changes the known additive prediction with positive probability incurs extra expected squared error in at least one of those systems. For the fixed transfer rule in the [derivation](paper/threshold_and_prediction_errors.pdf), identical training conditions permit a switch at any specified count of at least one, or no switch at all.

## Follow-up · Where do the published predictions lose accuracy?

The [archived expression vectors](https://zenodo.org/records/16092690) reproduce both published scores for all {follow['check']['n_model_scores']:,} validation and test entries for seven candidates and additive. The comparison below uses mean **squared** L2 error on 1,000 genes with {follow['primary']['n_rows']} test rows per method ({follow['primary']['n_pairs']} distinct pairs). The signal audit in section 3 requires extra matching and uses mean L2. Smaller values are better within each comparison.

| Model | Raw | Best offset and scale | Measured singles + model interaction | Calibrated additive + model |
|---|---:|---:|---:|---:|
{join(summaries)}

- **Offset and scale alone leave a gap.** Even fitting a separate offset per gene and one global slope directly to test outcomes leaves each model above the raw additive mean of {loss['additive']:.3f}. This is an optimistic lower bound restricted to that adjustment. The ordering persists after excluding directly perturbed genes and on 5,000 genes.
- **The model matters.** Replacing scGPT's single responses with measured effects cuts squared loss by {100*(1-loss['measured_main_plus_interaction']/loss['raw']):.1f}%. Adding its remaining interaction still increases error over addition. Geneformer has a different failure pattern. Changing the final ridge penalty under the documented linear readout reduces loss from {dec['original_test_loss']:.3f} to {dec['test_loss']:.3f} with validation-only selection. Archived scBERT and UCE outputs are almost constant and fail the numerical checks for this decoder calculation.
- **Use a calibrated control.** The final column adds one model slope to an additive slope and gene offsets, all fitted on validation pairs. Calibrated additive alone scores {fm['scgpt']['with_validation_intercept']['additive']:.3f}. Small differences depend on the gene panel. The analysis locates errors in the outputs. The causal roles of pretraining and architecture remain open.

[Follow-up methods](FOLLOWUP_METHODS.md) · [Simulation](results/module7_threshold.json) · [All comparisons](results/module8_prediction_errors.json) · [Per-pair losses](data/norman_output_interventions.csv) · [Figure](figures/F7_transfer_and_prediction_errors.pdf)

## Follow-up · What changes the result?

Geneformer predicted each of the {seen['train_lower']} matched pairs more accurately when that pair was in training. Mean squared L2 was {seen['matched_train']:.3f} for those training predictions and {seen['matched_test']:.3f} when the same pairs were held out. The following controlled comparisons use all 155 test rows. A calibrated baseline fits a common scale and a separate offset per gene on the 62 training doubles in each split. The earlier table uses validation pairs for calibration.

| Readout or reference | Test loss |
|---|---:|
| Original Geneformer | {gf_scores['geneformer_full_original']['loss']:.3f} |
| Add measured single effects | {gf_scores['additive']['loss']:.3f} |
| Calibrate the sum on training doubles | {gf_scores['calibrated']['loss']:.3f} |
| Geneformer predicting deviations from the calibrated sum, original penalty | {gf_scores['geneformer_calibrated_original']['loss']:.3f} |
| Same model, penalty chosen on validation pairs | {gf_scores['geneformer_calibrated']['loss']:.3f} |
| Same residual task, binary gene identities | {gf_scores['identity_calibrated']['loss']:.3f} |
| Same residual task, measured single effects | {gf_scores['measured_calibrated']['loss']:.3f} |

Keeping the Geneformer representation fixed and changing the last prediction step reverses the deficit to raw addition. The tuned residual model improves on calibrated addition in all five overlapping splits. Both simple feature sets score better on average. These comparisons change the information used directly at prediction time and do not isolate pretraining.

scBERT and UCE give almost constant predictions even on training pairs. The reported ridge fits imply severe shrinkage under explicit numerical tolerances. The input audit also finds that scBERT averages 100 rows after filling three and that UCE’s reference conversion discards many positive target values. Tests of scGPT’s training masks and scFoundation’s fourth-power objective appear in the [diagnostic supplement](paper/model_diagnostics.pdf). The earlier output and input diagnostics used frozen outputs. The later matched comparisons above include new neural fits.

[Analysis methods and original code links](MODEL_DIAGNOSTICS.md) · [All results](results/module9_readout_interventions.json) · [Pair losses](data/norman_readout_losses.csv) · [Inputs](data/norman_input_checks.json) · [Objective](data/norman_objective_checks.json) · [Figure](figures/F8_model_diagnostics.pdf)

## 1. Identifiability and the conditional crossover

For a stable linear system with input matrix U of deficient row rank, a nonzero row orthogonal to U allows a small rank-one change to the inverse Jacobian without changing its action on U. Stability persists for sufficiently small changes. With dimensions {t1['dims_range'][0]}–{t1['dims_range'][1]}, the largest real part of any final eigenvalue was {t1['worst_final_abscissa']:.3f} (required below −{t1['stability_margin']}). In a **separate** nonlinear example, a mixed term with coefficient {t1['min_off_diagonal_double_divergence']:.1f} vanishes along every coordinate axis but changes a joint response. Linear superposition alone cannot distinguish the two linear systems using combinations of the same inputs.

For the orthogonal regression example, the small model has risk E² + d₁σ²/m and the large model has risk B² + d₂σ²/m. With d₂ > d₁, a positive crossing requires E² > B² and occurs at **m∗ = (d₂ − d₁)σ² / (E² − B²)**. Here d₁ = {sim['d_lin']}, d₂ = {sim['d_nl']}, σ² = {sim['sigma2']}, E² = {sim['E_epi_sq']} and B² = {sim['B_ood_sq']}. Across {sim['draws_per_m']:,} draws per size, the held-out loss difference changed sign between {sim['crossover_bracket'][0]} and {sim['crossover_bracket'][1]}. These symbolic and numerical checks support a conditional example. No general spectral cutoff follows.

## 2. Can single-gene responses predict a new pair?

The original test used incompatible targets and overlapping samples. The revision compares two predictions for the **same held-out joint expression shift**. The additive prediction sums the two measured single responses. The second method learns a correction from other pairs using rank-{sub['rank']} single-response embeddings and a symmetric bilinear ridge regression (penalty {sub['ridge']:g}).

The {sub['n_folds']}-fold split withholds whole pairs. Each of {curves[0]['n_draws']} repeats uses the same folds and nested samples across sizes. The fixed panel includes {n_pairs} pairs and {sub['n_singles']} single perturbations with at least {curves[-1]['m_cells_per_arm']} cells per group. Disjoint controls select the {sub['n_readouts']:,} readouts, supply the training reference (4m controls) and supply the test reference. Both methods predict from known singles. The target uses all cells of each held-out double.

| Cells per training arm | Additive MSE | Bilinear MSE | Bilinear − additive | SD of difference | Repeats favoring bilinear |
|---:|---:|---:|---:|---:|---:|
{join(md_losses)}

Repeats describe variability within one dataset. The {old:.1f} estimate came from a different pooled panel of {ae['n_valid_doubles']} pairs and {dn['n_genes_retained']:,} readouts. There is no observed reversal here. These data cannot locate a threshold outside the measured grid or isolate the source of the gain.

## 3. Published model results by interaction signal

The [Ahlmann-Eltze et al. workbooks]({source}) supply held-out scores. Matching both metrics for all methods gives {m6['n_matched_pair_seeds']} pair–seed combinations across {low+high} pairs. Each pair gets equal weight after averaging its matched seeds. The split uses the median observed squared interaction divided by estimated sampling noise ({m6['norman_snr_median_split']:.3f}, {low} below and {high} at or above). The models were evaluated from published scores without retraining.

Positive gains favor the candidate. Pearson Δ is a correlation (model minus additive), while L2 measures error (additive minus model). Matched additive means were {cor['baseline_mean']:.4f} and {l2['baseline_mean']:.4f}, respectively. Wins count higher-signal pairs. Each adjusted p tests **high minus low gain** using a two-sided Welch test and Holm correction across all {len(ps)} comparisons.

| Model | Pearson low | Pearson high | Wins | Adj. p | L2 low | L2 high | Wins | Adj. p |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
{join(md_scores)}

The smallest adjusted p was {min(ps):.3f}. The signal split uses outcomes and pairs can share genes and controls. These exploratory comparisons cannot rule out subgroup differences or identify why any model trails additive. [Pair scores](data/norman_matched_benchmark.csv) · [Statistics and pointwise 95% intervals](results/module6_foundation_models_audit.json)

## 4. Cohorts, dispersion and time

| Cohort | Species | QC cells | Singles | Effective rank | Top 10 variance | Median dispersion | Dropout MAE |
|---|---|---:|---:|---:|---:|---:|---:|
{md_cl_rows}

The separate Adamson interaction panel adds {de['n_cells_retained']:,} cells. A dash means no reported error. Under a thinned negative binomial model the relative variance is 1/(qμ) + α. Independent arms of equal variance with effectively known controls give 3× and 7× the single-arm variance for second- and third-order contrasts. The Adamson three-way squared contrast was {tri['snr_3way_over_noise']:.2f}× the estimated noise contribution.

For the pooled {ae['n_valid_doubles']}-pair Norman analysis, additive predictions accounted for {ed['additive_explained_frac']:.1%} of joint-shift energy. An estimated {ed['excess_true_epistasis_frac_of_double']:.1%} remained above sampling noise ({ed['noise_floor_frac_of_double']:.1%} of total energy). Median interaction-to-noise ratio was {pd_['median_snr']:.2f}.

Transient responses separated {len(t5['trials'])} simulated pairs with matching steady-state responses. In Dixit, median response rotation was {dyn_dc['median_tf_rotation_deg']:.1f}° for mouse dendritic cells and {dyn_k['median_tf_rotation_deg']:.1f}° for human K562. Differences across time alone cannot identify a unique dynamical system.

## 5. Selecting training pairs and testing biological priors

The log-determinant design check found {t4['violations']} violations of diminishing returns in {t4['n_submodularity_triples_tested']} numerical trials. The design criterion concerns information gain. Its prediction performance is a separate empirical question. The table shows reduction in interaction MSE relative to zero correction over {m3['n_splits']} splits with {m3['n_sealed_test_per_split']} common test pairs each. Splits overlap, so paired p values are descriptive.

| Budget | D-optimal | Correlation | Top magnitude | Unit norm | Random | Difference | Win rate | Paired p |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
{md_budget_rows}

The fixed STRING v12 and Reactome snapshots contained {pi5['n_string_edges_score150']} edges and {pi5['n_reactome_pathways_ge2']} pathways. Interaction signal enrichment tests gave p = {en5['string_ge400_snr']['mwu_p']:.3f} and {en5['reactome_shared_snr']['mwu_p']:.3f}. In leave-one-pair-out comparisons, RNA alone reduced MSE by {lc5['rna_only_sym2_r6']['mse_reduction_pct']:.2f}%, priors alone by {lc5['priors_only_string_reactome']['mse_reduction_pct']:.2f}% and the best combined setting by {lc5['rna_plus_priors_best']['mse_reduction_pct']:.2f}%. At a training budget of 25, D-optimal RNA reduced test MSE by {st5['d_opt_rna_only_mean']:.2f}% versus {st5['d_opt_rna_plus_priors_mean']:.2f}% with added priors.

## Key Artifacts

- [Manuscript](paper/{stem}.pdf) and [LaTeX source](paper/{stem}.tex)
- [External validation](paper/external_validation.pdf), [LaTeX source](paper/external_validation.tex) and [cross-screen figure](figures/F10_external_validation.pdf)
- [Threshold and prediction errors](paper/threshold_and_prediction_errors.pdf), [model diagnostics](paper/model_diagnostics.pdf) and [pretraining trials](paper/pretraining_trials.pdf)
- [Offline explorer](interactive/explorer.html), [analysis code](src), [results](results) and [tests](tests)

## Reproduction

Run from the study directory with Python 3.12, curl, Tectonic and network access. The default build uses versioned summaries, prediction moments and saved comparisons. It checks the published workbooks, rebuilds the analyses, paper, supplements and explorer, then runs the tests and [audit](audit/independent_verify.py). It leaves full training off. The [external methods](SCALE_METHODS.md) describe how to reproduce the additional screens separately.

```sh
python3.12 -m venv .cache/env
.cache/env/bin/python -m pip install -r requirements.txt
PYTHON=.cache/env/bin/python ./run.sh
```

To repeat the reduced Norman neural experiments, install `requirements-neural.txt` in the same environment and add `--refresh-neural`. This also regenerates the frozen scBERT and input trials and the static scGPT table. The default uses stored neural training results and validation paths.

For a rebuild from archived model predictions, add `--refresh-predictions`. This requires Rscript with base R, downloads the checksum-verified 1.64 GB prediction archive and a 614 MB cell archive on first use and regenerates the compact comparison files. Allow about 6 GB free for files and extraction. It can be combined with `--refresh-geo`. The prediction refresh alone requires no model checkpoints.

For the full cell-level analysis, use `PYTHON=.cache/env/bin/python ./run.sh --refresh-geo`. This also downloads several GB of GEO inputs and repeats the pair holdout. Sources include [Norman](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE133344), [Adamson interaction](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406677), [Adamson UPR](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406681) and [Dixit](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE90063).

{links}
"""
    (ROOT / "README.md").write_text(readme, encoding="utf-8")

    bd = m2["norman2019"]["bursting_dropout_audit"]
    best = max(b_rows, key=lambda row: row["d_opt_minus_rand_mean_pp"])
    better = sum(r["d_opt_minus_rand_mean_pp"] > 0 for r in b_rows)

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.58in]{{geometry}}
\usepackage{{graphicx}}
\usepackage{{booktabs}}
\usepackage{{amsmath}}
\usepackage{{amssymb}}
\usepackage{{xcolor}}
\usepackage{{hyperref}}
\usepackage{{caption}}
\captionsetup{{font=footnotesize,labelfont=bf}}
\hypersetup{{colorlinks=true,linkcolor=blue!55!black,urlcolor=blue!55!black}}

\title{{\textbf{{Exact Identifiability, Sample-Complexity Phase Transition, and Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{December 2026}}

\begin{{document}}
\maketitle

\begin{{abstract}}
Can responses to single perturbations identify a cell's dynamics or predict its response to a new pair? This study combines mathematical examples, public single-cell screens and a reanalysis of archived predictions.
\textbf{{[CONDITIONAL MATH]}} Distinct stable systems can agree on all measured steady states. A nonlinear interaction invisible to single inputs can change a pair's response. Under an orthogonal risk model the crossover occurs at {sim['analytic_m_star']:.2f} replicates per coefficient. Simulation gives {sim['empirical_m_star_inverse_m_interpolation']:.2f}. No universal count guarantees better prediction on an unseen pair.
\textbf{{[OBSERVED DATA]}} Additive prediction accounts for {ed['additive_explained_frac']*100:.1f}\% of pooled joint-shift energy in \texttt{{Norman 2019}}. A bilinear correction lowers error at all {len(curves)} sample sizes across {n_pairs} held-out pairs, including both sides of the earlier {old:.1f}-cell estimate. Greedy D-optimal selection improves on random selection at {better} of {len(b_rows)} budgets. Additive prediction leads seven published candidates on average across {low+high} matched pairs. Replacing the pair representation in the archived Geneformer regression lowers mean squared L2 from {old_pair['fixed_penalty']['direct']:.2f} to {old_pair['fixed_penalty']['recombined']:.2f}.
Across {external['n']} additional pairs in two human screens, static scGPT features give no improvement in the primary comparison. A small gain appears in K562 under alternative partitions. In a separate compact network, hiding target identities under squared loss increases error in all {external['contexts']} pair and context comparisons. The full-budget comparison of pretrained and random weights remains incomplete.
\end{{abstract}}

\noindent\textbf{{Verification Statement \& Scope.}} Symbolic and numerical checks test stated assumptions. The prediction analyses are post hoc. Public data cover {total_all_cells:,} cells in the original cohorts and {external['cells']:,} additional retained cells under separate selection rules.

\noindent\textbf{{Data sources.}} GEO accessions GSE133344, GSM2406677, GSM2406681, GSE90063, GSE213957 and GSM4367984. Published scores and vectors come from Ahlmann-Eltze et al., \textit{{Nature Methods}} (2025).

\newpage
\section{{Five Conditional Results}}
\textbf{{Theorem 1 (Rank and gauge invariance).}} For stable $J$, let $G=J^{{-1}}$. If the input matrix $U$ has deficient row rank, choose nonzero $v,w$ with $w^\top U=0$. Then $G'=G+\eta vw^\top$ satisfies $-G'U=-GU$. For small nonzero $\eta$, continuity keeps $G'$ invertible and its inverse stable. Measured input combinations also agree. Halving the step where needed kept both spectral abscissae below $-{t1['stability_margin']}$ in all {len(t1['trials'])} trials. The worst was $ {t1['worst_final_abscissa']:.3f}$, with maximum single-response error $ {t1['max_single_response_diff']*1e15:.2f}\times10^{{-15}}$.

Separately, with $J=-I$, adding $1.5x_1x_2$ to the third component changes no coordinate-axis response. At joint unit input along the first two axes the response changes by {t1['min_off_diagonal_double_divergence']:.1f}. The Taylor factor $1/2$ cancels the two symmetric Hessian entries.

\textbf{{Theorem 2 (Count dispersion).}} Thinned Gamma--Poisson counts have relative variance $(q\mu)^{{-1}}+\alpha$ and dropout $(1+\alpha q\mu)^{{-1/\alpha}}$. With independent equal-variance arms and known controls, two- and three-way contrasts have $3\times$ and $7\times$ the single-arm variance (Fig.~\ref{{fig:f1}}A--B).

\textbf{{Theorem 3 (Conditional crossover).}} For nested orthogonal fits with $d_2>d_1$, variance $\sigma^2/m$ and omitted squared signals $E^2,B^2$, the risks are $E^2+d_1\sigma^2/m$ and $B^2+d_2\sigma^2/m$. Their crossing $m^*=(d_2-d_1)\sigma^2/(E^2-B^2)$ requires $E^2>B^2$. Otherwise the larger model never wins at finite $m$. No general spectral gate follows.

\textbf{{Theorem 4 (D-optimal bilinear design).}} For $M=\lambda I+\sum_{{i\in S}}\phi_i\phi_i^\top$ with $\lambda>0$, adding a feature increases $\log\det M$ by $\log(1+\phi^\top M^{{-1}}\phi)$. This gain cannot grow with $S$ ({t4['violations']}/{t4['n_submodularity_triples_tested']} numerical violations). The greedy bound concerns information gain above the empty set.

\textbf{{Theorem 5 (Transients).}} For constant input starting at equilibrium, $x(t)=tu+t^2Ju/2+t^3J^2u/6+O(t^4)$. Responses differed at $t=0.25$ in all {len(t5['trials'])} simulated pairs (minimum distance {t5['min_transient_div_t025']:.4f}). The Krylov matrix reached full rank at $\lceil p/n\rceil$ blocks in {t5['krylov_full_rank_at_ceil_p_over_n']} trials. Other systems can have lower rank.

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_identifiability_and_phase_transition_theory.pdf}}
\caption{{\textbf{{[CONDITIONAL MATH]}} (A) Contrast variance. (B) Relative count variance (maximum simulated dropout error {max_drop_err:.4f}). (C) Conditional crossover. For $(d_1,d_2,\sigma^2,E^2,B^2)=({sim['d_lin']},{sim['d_nl']},{sim['sigma2']:g},{sim['E_epi_sq']},{sim['B_ood_sq']})$, theory gives {sim['analytic_m_star']:.2f}. The experiment sampled Gaussian coefficient means, predicted the same signal on a separate orthonormal grid and averaged {sim['draws_per_m']:,} losses per size. The sign changed between {sim['crossover_bracket'][0]} and {sim['crossover_bracket'][1]}, giving {sim['empirical_m_star_inverse_m_interpolation']:.2f} by interpolation in $1/m$.}}
\label{{fig:f1}}
\end{{figure*}}

\section{{Pair Prediction, Cohort Effects \& Time Series}}
\textbf{{[OBSERVED DATA]}} Across {aud["total_qc_cells"]:,} cells from \texttt{{Norman 2019}} and \texttt{{Adamson 2016}} and {m4['total_dixit_qc_cells']:,} from \texttt{{Dixit 2016}}, dispersion estimates use raw counts (Table~\ref{{tab:lineage}}).

\begin{{table*}}[t]
\centering
\caption{{Single-response cohorts, effective rank, variance share of ten directions, median count dispersion and mean absolute dropout error. The separate Adamson interaction panel adds {de['n_cells_retained']:,} cells to the six cohorts below. A dash indicates missing error data.}}
\label{{tab:lineage}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{llrrrrrr}}
\toprule
Cohort & Species & QC Cells & Singles & $r_{{\mathrm{{eff}}}}$ & Top-10 Var. & Median NB $\hat{{\alpha}}$ & NB Dropout MAE \\
\midrule
{tex_cl_rows}
\bottomrule
\end{{tabular}}}}
\end{{table*}}

\textbf{{Held-out pairs.}} The earlier estimate reused cells and scored different targets. Both predictors now target the same shift for a new pair of known singles. For single-response vectors $s_a,s_b$, the additive prediction is $s_a+s_b$. A second predictor adds a learned correction $\phi(a,b)^\top W$. The features are symmetric products of the rank-{sub['rank']} single-response embeddings. Ridge regression (penalty {sub['ridge']:g}) fits the difference between training doubles and their additive predictions. The additive rule uses only singles.

All {n_pairs} pairs and {sub['n_singles']} singles passed a minimum of {curves[-1]['m_cells_per_arm']} cells per required group. Within each of {curves[0]['n_draws']} repeats, {sub['n_folds']} folds hold out whole pairs and the samples are nested across sizes. Measurements use log-transformed counts per 10,000. Three disjoint control partitions select {sub['n_readouts']:,} readouts, provide a training reference of $4m$ cells, and provide an independent scoring reference. Each target uses the full held-out double group.

The earlier {old:.1f}-cell estimate used a pooled panel of {ae['n_valid_doubles']} pairs and {dn['n_genes_retained']:,} readouts. It used different model assumptions. The revised test shows no reversal around that value and leaves sample sizes outside this grid unresolved. On the pooled panel, additive predictions accounted for {ed['additive_explained_frac']*100:.1f}\% of joint-shift energy, with {ed['excess_true_epistasis_frac_of_double']*100:.1f}\% estimated excess interaction and {ed['noise_floor_frac_of_double']*100:.1f}\% estimated sampling noise. Prediction errors appear in Table~\ref{{tab:losses}}. The Adamson three-way squared contrast was {tri['snr_3way_over_noise']:.2f} times estimated noise (Figs.~\ref{{fig:f2}}--\ref{{fig:f3}}).

\textbf{{Time series.}} In Dixit, median response rotation was $ {dyn_dc['median_tf_rotation_deg']:.1f}^\circ$ across {dyn_dc['n_shared_perts']} mouse perturbations and $ {dyn_k['median_tf_rotation_deg']:.1f}^\circ$ across {dyn_k['n_shared_perts']} human perturbations (Fig.~\ref{{fig:f5}}). Time-point differences alone cannot identify a unique Jacobian.

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_spectral_rank_and_bursting_floor.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Response spectra, Poisson versus negative binomial dropout error ({bd['poisson_dropout_mae']:.4f} versus {bd['nb_dropout_mae']:.4f}), and \texttt{{Norman 2019}} interaction signal. The spectral reference is descriptive.}}
\label{{fig:f2}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_subsampling_phase_transition_and_3way_epistasis.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} (A) Held-out joint predictions. The dashed line marks the historical heuristic. (B) Pooled energy estimates. (C) Second- and third-order interactions in the Adamson panel.}}
\label{{fig:f3}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F5_cross_lineage_and_timeseries_theorem5.pdf}}
\caption{{\textbf{{[CONDITIONAL MATH]}} + \textbf{{[OBSERVED DATA]}} (A) Simulated trajectories with matched steady states. (B) Effective rank across human K562 and mouse dendritic cells. (C) Principal angles between observed response spaces over time.}}
\label{{fig:f5}}
\end{{figure*}}

\section{{D-Optimal Design, Biological Priors \& Foundation Models}}
\textbf{{[OBSERVED DATA]}} On {m3['n_splits']} splits with {m3['n_sealed_test_per_split']} common test pairs each, D-optimal selection reduced interaction error more than random selection at {better} of {len(b_rows)} budgets. The largest mean gain was {best['d_opt_minus_rand_mean_pp']:.2f} percentage points at $B={best['budget_B']}$ (Table~\ref{{tab:design}}, Fig.~\ref{{fig:f4}}). Splits overlap, so paired tests are descriptive.

\begin{{table*}}[t]
\centering
\caption{{Interaction MSE reduction relative to zero correction on \texttt{{Norman 2019}}. Gain compares D-optimal and random selection on common test pairs. The leave-one-out comparison uses more training labels.}}
\label{{tab:design}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{rrrrrrrrr}}
\toprule
Budget $B$ & D-Opt MSE Red. & D-Opt $r$ & Top-Mag. Heur. & Unit-Norm $\phi$ & Random Mean & $\Delta$ (D$-$R) & Win Rate & Paired $p$ \\
\midrule
{tex_budget_rows}
\bottomrule
\end{{tabular}}}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F4_d_optimal_combinatorial_design_benchmark.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} + \textbf{{[EXPLORATORY SIMULATION]}} D-optimal bilinear design in \texttt{{Norman 2019}}. Estimated cell savings use a design proxy and lack direct experimental validation.}}
\label{{fig:f4}}
\end{{figure*}}

\textbf{{Biological priors.}} The fixed STRING v12 and Reactome snapshots contained {pi5['n_string_edges_score150']} edges and {pi5['n_reactome_pathways_ge2']} pathways. Interaction signal comparisons gave $p={en5['string_ge400_snr']['mwu_p']:.3f}$ and $p={en5['reactome_shared_snr']['mwu_p']:.3f}$. Leave-one-pair-out MSE reductions were {lc5['rna_only_sym2_r6']['mse_reduction_pct']:.2f}\% with RNA, {lc5['priors_only_string_reactome']['mse_reduction_pct']:.2f}\% with priors and {lc5['rna_plus_priors_best']['mse_reduction_pct']:.2f}\% for the best combined setting. At budget 25 the combined design reached {st5['d_opt_rna_plus_priors_mean']:.2f}\% versus {st5['d_opt_rna_only_mean']:.2f}\% for RNA alone.

\textbf{{Published model audit.}} The \href{{{source}}}{{Ahlmann-Eltze et al. (2025) workbooks}} provide test scores without retraining. Matching both metrics for all methods gave {m6['n_matched_pair_seeds']} pair--seed combinations. Averaging matched seeds within each pair gave {low+high} equally weighted pairs. The signal measure divides squared observed interaction by estimated sampling noise, including control uncertainty. Its median ({m6['norman_snr_median_split']:.3f}) separated {low} lower- and {high} higher-signal pairs.

The additive mean led in {behind} of {len(ps)} comparisons (Pearson $\Delta$ {cor['baseline_mean']:.4f}, L2 {l2['baseline_mean']:.4f}). Among higher-signal pairs, \texttt{{scGPT}} beat additive on {cor['models']['scgpt']['high_wins']} of {high} by correlation and {l2['models']['scgpt']['high_wins']} of {high} by L2 (Table~\ref{{tab:fm}}, Fig.~\ref{{fig:f6}}). The smallest adjusted $p$ for a high-minus-low difference was {min(ps):.3f}.

\begin{{table*}}[t]
\centering
\caption{{Published \textit{{Nature Methods}} scores (\texttt{{PMC12328236}}). Positive gains favor the candidate. Pearson $\Delta$ uses candidate minus additive correlation. L2 uses additive minus candidate error. Wins count higher-signal pairs. Two-sided Welch tests compare high and low gains directly with Holm adjustment over {len(ps)} contrasts.}}
\label{{tab:fm}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrrrrr}}
\toprule
& \multicolumn{{4}}{{c}}{{Pearson $\Delta$}} & \multicolumn{{4}}{{c}}{{L2 error}} \\
\cmidrule(lr){{2-5}}\cmidrule(lr){{6-9}}
Model & Low gain & High gain & High wins & Holm\ $p$ & Low gain & High gain & High wins & Holm\ $p$ \\
\midrule
{join(tex_scores)}
\bottomrule
\end{{tabular}}}}
\end{{table*}}

\textbf{{Pair representation.}} The \href{{https://zenodo.org/records/16092690}}{{archived predictions}} permit a second test on {follow['primary']['n_rows']} pair--split observations ({follow['primary']['n_pairs']} distinct pairs). Keep the Geneformer regression fixed. Replace its joint feature by the sum of the two single features, scaled and shifted using training pairs. Mean squared L2 falls from {old_pair['fixed_penalty']['direct']:.3f} to {old_pair['fixed_penalty']['recombined']:.3f} with gains on every split. A calibrated sum of measured effects scores {gf_scores['calibrated']['loss']:.3f}. The reconstructed gene mapping omits {external['missing']} of 100 targets from background profiles. Excess error was largest for the {external['alias']['0']['pairs']} pairs retaining both targets. This association cannot identify the effect of restoring a gene.

\textbf{{Reduced training.}} With 128 tokens per cell and two epochs, pretrained and randomly initialized Geneformer fits score {weights['pretrained']['loss']:.2f} and {weights['random']['loss']:.2f}. Extending the validation grid to weaker penalties changes these scores to {weights['pretrained']['extended_loss']:.2f} and {weights['random']['extended_loss']:.2f}. The ranking depends on the regression settings.

\clearpage
\twocolumn[{{
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F6_multimodal_priors_and_foundation_models.pdf}}
\captionof{{figure}}{{\textbf{{[OBSERVED DATA]}} (A) Leave-one-pair-out comparison for RNA and biological priors. (B--C) Gains over additive prediction for two metrics by signal group. Pair-level scores and pointwise 95\% intervals accompany the study.}}
\label{{fig:f6}}
\par\vspace{{8pt}}


\centering
\captionof{{table}}{{\texttt{{Norman 2019}} prediction on {n_pairs} held-out pairs. Mean squared error per readout across {curves[0]['n_draws']} repeats. Differences subtract additive error from bilinear error. SD describes repeat differences. Wins count repeats favoring the correction.}}
\label{{tab:losses}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{rrrrrr}}
\toprule
Cells per arm $m$ & Additive MSE & Bilinear MSE & Mean difference & SD of difference & Bilinear wins \\
\midrule
{join(tex_losses)}
\bottomrule
\end{{tabular}}}}
\par\vspace{{6pt}}}}]

{build_external.article(external)}

\end{{document}}
"""
    tex_path = PAPER / f"{stem}.tex"
    tex_path.write_text(tex, encoding="utf-8")
    subprocess.run(["tectonic", "--outdir", str(PAPER), str(tex_path)], check=True)


if __name__ == "__main__":
    main()
