"""Generate the technical supplement, sharing the manuscript's original two-column style."""
from __future__ import annotations

import subprocess

import matplotlib.pyplot as plt
import numpy as np

from src.common import DATA, PALETTE, PAPER, RESULTS, read_json, setup_mpl, save_fig
from src.module8_prediction_errors import METHODS


def plot_results(theory, report, paths):
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4))
    ax = axes[0]
    for name, color in zip(("aligned", "partial", "weak_alignment", "orthogonal"),
                           ("teal", "indigo", "amber", "crimson")):
        d = theory["direction_examples"][name]
        grid = np.geomspace(1, 1000, 300)
        ax.plot(grid, 1/grid+1-2*d["cosine"], color=PALETTE[color], label=f"c = {d['cosine']:g}")
        ax.scatter([r["m"] for r in d["curve"]], [r["simulated"] for r in d["curve"]],
                   s=9, color=PALETTE[color], zorder=4)
    ax.axhline(0, color=PALETTE["slate"], lw=.75, ls="--")
    ax.set(xscale="log", xlabel="Replicates per training arm", ylabel="Transfer loss minus additive loss")
    ax.set_title("A. Same training data, different outcomes", loc="left")
    ax.legend(fontsize=7, loc="upper right", ncol=2)
    ax = axes[1]
    models = report["primary"]["models"]
    names = sorted(models, key=lambda k: models[k]["raw"]["residual"])
    for j, k in enumerate(names):
        start, end = models[k]["raw"]["residual"], models[k]["raw"]["loss"]
        ax.plot([start, end], [j, j], lw=1.5, color=PALETTE["muted"])
        ax.scatter(end, j, color=PALETTE["navy"], s=26, label="Raw" if not j else None, zorder=3)
        ax.scatter(start, j, color=PALETTE["teal"], marker="D", s=20, zorder=4,
                   label="Best shift and scale" if not j else None)
    ax.axvline(models["scgpt"]["additive"]["loss"], color=PALETTE["crimson"],
               ls="--", label="Additive", lw=1.2)
    ax.set_yticks(range(len(names)), labels=[METHODS[k] for k in names])
    ax.set(xscale="log", xlabel="Mean squared L2 loss (log scale)", ylim=(len(names)-.2, -2.0))
    ax.set_xticks([8, 12, 20, 40, 80, 160], labels=["8","12","20","40","80","160"])
    ax.legend(fontsize=6.9, ncol=2, loc="upper right")
    ax.set_title("B. Error after optimal affine adjustment", loc="left")
    ax = axes[2]
    grid = paths["penalty_ratios"]
    for i, record in enumerate(paths["folds"]):
        scores = np.asarray(record["methods"]["geneformer"]["path"])
        ax.plot(grid, scores[:, 1], color=PALETTE["slate"], lw=.9, alpha=.68,
                label="Test loss per split" if not i else None)
        chosen = np.argmin(scores[:, 0])
        ax.scatter(grid[chosen], scores[chosen, 1], color=PALETTE["teal"], s=22, zorder=3,
                   label="Validation choice" if not i else None)
    ax.axvline(1, color=PALETTE["navy"], ls=":", lw=1.2, label="Original setting")
    ax.axhline(models["scgpt"]["additive"]["loss"], color=PALETTE["crimson"],
               ls="--", label="Additive mean", lw=1.2)
    ax.set(xscale="log", xlabel="Ridge penalty relative to original", ylabel="Mean squared L2 loss")
    ax.set_title("C. Geneformer decoder sensitivity", loc="left")
    ax.legend(fontsize=6.8, ncol=2, loc="upper center")
    ax.set_ylim(6, ax.get_ylim()[1]*1.18)
    for a in axes:
        a.grid(axis="y", alpha=.16)
    fig.tight_layout()
    save_fig(fig, "F7_transfer_and_prediction_errors")


def main():
    report = read_json(RESULTS / "module8_prediction_errors.json")
    theory = read_json(RESULTS / "module7_threshold.json")
    paths = read_json(DATA / "norman_decoder_paths.json")
    plot_results(theory, report, paths)
    p = report["primary"]
    methods = p["models"]
    dec = report["decoder_sensitivity"]
    gf, sc = dec["geneformer"], methods["scgpt"]
    base, fit_base = sc["additive"]["loss"], sc["with_validation_intercept"]["additive"]
    gain = lambda a, b: (1 - b/a)*100
    n_direction = sum(m["excess"]["residual"] > .5*m["excess"]["loss"] for m in methods.values())
    n_best = sum(m["raw"]["residual"] > base for m in methods.values())
    primary, sensitivity = [], []
    for key in sorted(methods, key=lambda k: methods[k]["raw"]["loss"]):
        name = METHODS[key]
        m = methods[key]
        a, t, f = m["raw"], m["squared_l2"], m["with_validation_intercept"]
        var = a["centered_variance_ratio"] * 100
        label = f"{var:.1f}" if var >= .05 else r"$<0.05$"
        primary.append(rf"{name} & {t['raw']:.3f} & {a['mean_offset']:.3f} & {a['scale_cost']:.3f} & "
                       rf"{a['residual']:.3f} & {label} & {a['centered_correlation']:.3f} & "
                       rf"{t['model_main_only']:.3f} & {t['measured_main_plus_interaction']:.3f} & "
                       rf"{f['both']:.3f} & {f['additive_interaction']:.3f} \\")
        alt = [report[k]["models"][key] for k in ("exclude_targets", "top5000")]
        sensitivity.append(name + " & " + " & ".join(
            f"{r['raw']['loss']:.3f} & {r['raw']['residual']:.3f} & "
            f"{r['squared_l2']['measured_main_plus_interaction']:.3f} & "
            f"{r['with_validation_intercept']['both']:.3f}" for r in alt) + r" \\")
    primary = "\n".join(primary)
    sensitivity = "\n".join(sensitivity)
    example = report["exclude_targets"]["models"]["scgpt"]
    wide = report["top5000"]["models"]["scgpt"]
    calibr = sc["squared_l2"]["scaled_additive"]
    template = (PAPER / "virtual_cell_perturbation_identifiability.tex").read_text().split(r"\title{")[0]
    tex = template + rf"""\title{{\textbf{{When More Cells Help and Why Published Perturbation Predictions Miss the Additive Baseline}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{Technical supplement to Virtual-Cell Perturbation Prediction \quad December 2026}}
\begin{{document}}
\maketitle
\begin{{abstract}}
A cell count alone cannot guarantee an advantage for nonlinear prediction on a new gene pair. Two systems can agree on the entire training distribution, including observed interactions, and give opposite answers. For a fixed linear transfer of a measured interaction, the decisive quantity is alignment with the unseen response. Separately, a reanalysis of archived predictions locates much of the benchmark deficit in how the outputs distinguish pairs. The result concerns the tested models, readouts and losses.
\end{{abstract}}

\section{{A count cannot guarantee transfer}}
\textbf{{Claim under consideration.}} Is there a finite number of cells per training arm above which nonlinear prediction must beat additive prediction in expected squared error on a new gene pair?

\textbf{{Construction.}} Consider three binary inputs and a two-dimensional response with mean
\[
 f_u(x)=Lx+b\,x_1x_2+u\,x_1x_3 .
\]
The additive term $Lx$ is supplied exactly. Let $b=(1,0)^\top$ and $u=(c,\sqrt{{1-c^2}})^\top$ for $-1\le c\le1$. Observe controls, singles and pair $(1,2)$, with independent Gaussian noise of covariance $I/2$ per observation. Hold out $(1,3)$. Every $c$ gives exactly the same training law, the same readout dimensions, and the same interaction strength on both pairs.

The additive rule predicts $Lx$. A fixed nonlinear rule adds the measured interaction from pair $(1,2)$ to the prediction for $(1,3)$. With $m$ replicates the estimated correction $\hat b$ has mean $b$ and total variance $1/m$. Thus
\begin{{align*}}
 R_{{\rm add}}&=\|u\|^2=1,\\
 R_{{\rm transfer}}&=\|b-u\|^2+1/m,\\
 R_{{\rm transfer}}-R_{{\rm add}}&=1/m+1-2c .
\end{{align*}}
Independent zero-mean scoring noise adds the same expected loss to each rule. For $c>1/2$ the equality point is $m^*=1/(2c-1)$. For any $M\ge1$ choose $c=(1+1/M)/2$ to put the crossing at $M$. For $c\le1/2$ the transfer rule never wins at any finite count. Simulations used {theory['draws_per_size']:,} shared draws at each size (Fig.~\ref{{fig:checks}}A).

\textbf{{Any learning rule.}} Let $D$ be its random correction to the known additive prediction. Worlds $u$ and $-u$ induce the same distribution of $D$. Their average excess risk is
\[
 \tfrac12\mathbb{{E}}\big[\|D-u\|^2+\|D+u\|^2\big]
  -\|u\|^2=\mathbb{{E}}\|D\|^2\ge0.
\]
At least one world prevents a strict gain at each sample size. More replicates of observed conditions cannot determine the missing direction. Additional structure linking pairs could exclude one of the worlds.

\textbf{{A conditional rule.}} For a fixed transfer with mean correction $h$ and covariance trace $V/m$, $V>0$, write $G=2\langle h,u\rangle-\|h\|^2$. The loss difference is $V/m-G$. A win requires $G>0$ and $m>V/G$. This criterion assumes a known additive term. If the estimated correction or baseline changes with $m$, the risk need not have this form. Estimating $G$ for a new population requires representative held-out pairs or additional assumptions.

\section{{An output-level diagnostic}}
For a given split, let $Y$ and $P$ collect observed and predicted changes relative to controls, with one row per test pair. Let bars denote gene means across pairs and subscript $c$ denote centering. Use $\|X\|_n^2=\|X\|_F^2/n$ with $n$ pairs. One global slope $s$ and a separate intercept per gene give the optimum
\[
 s=\frac{{\langle P_c,Y_c\rangle_F}}{{\|P_c\|_F^2}},\qquad
 R=\|Y_c-sP_c\|_n^2 .
\]
Set $s=0$ for constant predictions. Orthogonality gives the exact loss decomposition
\begin{{align*}}
 \|Y-P\|_n^2 &= \|\bar Y-\bar P\|^2 \\
 &\quad +(1-s)^2\|P_c\|_n^2+R .
\end{{align*}}
The three terms measure shared offset, global scaling error and the residual variation across pairs. The last includes experimental noise. The minimum uses test outcomes deliberately as an optimistic lower bound for this adjustment class. Deployable adjustments below fit coefficients using validation pairs only.

\clearpage
\twocolumn[{{
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F7_transfer_and_prediction_errors.pdf}}
\captionof{{figure}}{{\textbf{{[CONDITIONAL MATH]}} (A) Expected risk differences and simulated losses. Positive values favor additive prediction. \textbf{{[OBSERVED DATA]}} (B) Mean test losses before and after the best per-split affine adjustment. (C) Geneformer ridge sensitivity across five splits. Dots use the validation choice.}}
\label{{fig:checks}}
\vspace{{10pt}}
\captionof{{table}}{{Published prediction errors. Columns $B$, $S$ and $R$ decompose raw squared L2 loss into offset, scale and residual. Variance is centered predicted energy as a percentage of centered observed energy. Correlation is pooled across pairs and genes after centering each gene. The final four columns refer to interventions defined below. Lower loss is better.}}
\label{{tab:primary}}
\resizebox{{\textwidth}}{{!}}{{\begin{{tabular}}{{lrrrrrrrrrr}}
\toprule
Model & Raw & $B$ & $S$ & $R$ & Var.\ (\%) & Corr. & $P-D$ & $A+D$ & Fit $(A,P)$ & Fit $(A,D)$ \\
\midrule
{primary}
\bottomrule
\end{{tabular}}}}
\par\vspace{{12pt}}
}}]
\section{{What accounts for the gap?}}
\textbf{{Benchmark.}} The \href{{https://zenodo.org/records/16092690}}{{archived vectors}} and \href{{https://www.nature.com/articles/s41592-025-02772-6}}{{Ahlmann-Eltze et al. (2025) scores}} agree on all {report['check']['n_model_scores']:,} candidate and additive rows for both L2 and Pearson change (maximum absolute error below $10^{{-10}}$). Each split has 31 validation and 31 test pairs. The primary panel uses the 1,000 most expressed control genes and averages {p['n_rows']} test rows per method across {p['n_pairs']} distinct pairs. Repeated pairs and training sets overlap. The earlier 93-pair signal comparison required additional matching.

\textbf{{Pair-specific variation.}} Additive loss was {base:.3f}. Even each candidate's best affine adjustment left higher average loss for {n_best} of {len(methods)} methods. In {n_direction} methods, the excess residual $R_P-R_A$ accounts for over half the total loss gap. Component differences can be negative. CPA has a large mean offset. Geneformer reproduces much of the variation in size, yet the centered predictions align imperfectly with observations. scGPT retains only {100*sc['raw']['centered_variance_ratio']:.2f}\% of the observed variation. A single scale cannot restore missing pair distinctions.

\textbf{{Replacing single responses.}} Let $A$ be measured additive change and let $D=p_{{ab}}-p_a-p_b+p_0$ use the model's own absolute predictions. Then $P-D$ removes the second difference and $A+D$ substitutes measured singles while preserving it. The latter cuts scGPT loss by {gain(sc['raw']['loss'],sc['squared_l2']['measured_main_plus_interaction']):.1f}\%. Its contrast costs {sc['contrast']['cost']:.3f} in squared norm and recovers only {sc['contrast']['alignment']:.3f} through twice its alignment with $Y-A$. The resulting loss still exceeds additive. For Geneformer, dropping the contrast lowers error even below raw additive on average. These are output interventions. Singles may have been used in training.

\textbf{{Validation controls.}} One additive slope fitted per split reduces loss to {calibr:.3f}. Including a gene intercept reduces it to {fit_base:.3f}. Fitting both a global additive slope and a global model slope with the same per-gene intercepts does not improve the average for any method on this panel. The interaction alone adds a small benefit for some models. These coefficients minimize squared loss, so the ranking need not hold for other metrics.

\textbf{{Reading the comparison.}} A large gain from replacing single responses need not indicate an informative interaction. For any proposed correction $D$, the change in loss is $\|D\|_n^2-2\langle D,Y-A\rangle_F/n$. A nearly zero correction simply returns to the additive prediction. A large correction can point partly in the right direction yet exceed the useful magnitude. The complete comparison includes blends, the two squared-loss components and per-split results.

\textbf{{Uncertainty.}} Loss means summarize the five archived splits. Their repeated measurements do not supply five independent biological replications. The descriptive differences in the last columns are small and should be checked on independent screens before selecting a predictor.

\clearpage
\twocolumn[{{
\centering
\captionof{{table}}{{Sensitivity to the choice of genes. The first panel removes every directly perturbed gene from the primary panel. The second uses the 5,000 most expressed control genes. $R$ denotes the optimistic affine loss bound. Fit uses validation slopes and a per-gene intercept. Loss sums across genes, so comparisons are within each panel.}}
\resizebox{{\textwidth}}{{!}}{{\begin{{tabular}}{{lrrrrrrrr}}
\toprule
& \multicolumn{{4}}{{c}}{{Exclude targets ({report['exclude_targets']['n_genes']} genes)}} & \multicolumn{{4}}{{c}}{{Expanded panel (5,000 genes)}}\\
\cmidrule(lr){{2-5}}\cmidrule(lr){{6-9}}
Model & Raw & $R$ & $A+D$ & Fit $(A,P)$ & Raw & $R$ & $A+D$ & Fit $(A,P)$\\
\midrule
Additive & {example['additive']['loss']:.3f} & {example['additive']['residual']:.3f} & --- & {example['with_validation_intercept']['additive']:.3f} & {wide['additive']['loss']:.3f} & {wide['additive']['residual']:.3f} & --- & {wide['with_validation_intercept']['additive']:.3f}\\
\midrule
{sensitivity}
\bottomrule
\end{{tabular}}}}
\par\vspace{{12pt}}
}}]
\section{{Does decoder regularization explain the deficit?}}
\textbf{{Scope.}} The study used ridge regression on embeddings for Geneformer, scBERT and UCE. This exploratory check changes the final ridge penalty while holding the archived representation fixed. It relies on the documented linear readout and a numerical reconstruction check.

\textbf{{Derivation.}} Center the training features $X$ and expression labels $T$ over the 163 training conditions. Let $K=XX^\top$. With original penalty $\lambda>0$, write the fitted values $F=HT$ and held-out predictions $Q=WT$, after subtracting the training label mean. Here
\begin{{align*}}
 H&=K(K+\lambda\,\mathrm{{Id}})^{{-1}},\\
 W&=X_*X^\top(K+\lambda\,\mathrm{{Id}})^{{-1}} .
\end{{align*}}
Both operators annihilate the constant vector. When $T$ has rank $n-1$, its columns span the centered subspace. Thus $H=FT^+$ and $W=QT^+$, where $+$ denotes the Moore--Penrose inverse. The identity
\[
 r\,\mathrm{{Id}}+(1-r)H=(K+r\lambda\,\mathrm{{Id}})(K+\lambda\,\mathrm{{Id}})^{{-1}}
\]
gives the centered predictions at penalty $r\lambda$ as
\[
 Q_r=W[r\,\mathrm{{Id}}+(1-r)H]^{{-1}}T .
\]
Add back the training mean. Computing these predictions uses the archived outputs and training expression, with no validation or test labels needed for the calculation.

\textbf{{Numerical checks.}} Alternating gene columns supply the reconstruction. The other half test whether these operators reproduce the archived outputs. Require rank $n-1$, relative error and relative asymmetry below $10^{{-8}}$, and eigenvalues of the symmetric part of $H$ within $10^{{-8}}$ of $[0,1]$. A separate synthetic test compares transported predictions with direct ridge refits.

\textbf{{Geneformer.}} All {gf['eligible_splits']} splits passed. A grid of 33 penalty ratios from $10^{{-3}}$ through $10^5$ includes the original setting. Each validation set chose its own ratio. All choices increased regularization. Mean test loss decreased from {gf['original_test_loss']:.3f} to {gf['test_loss']:.3f} ({gain(gf['original_test_loss'],gf['test_loss']):.1f}\%, {gf['n_improved']}/5 splits improved). Even picking the best point in this grid using test labels would give {gf['best_per_split_test_bound']:.3f}, above the raw additive loss of {base:.3f}. This is a grid-specific diagnostic under the ridge assumptions.

\textbf{{Other adapters.}} scBERT and UCE failed the numerical checks on all splits. Both delivered nearly constant predictions with mean squared distance below $10^{{-4}}$ from the training mean. The constant predictor scored {dec['constant_mean_test_loss']:.3f}. These outputs cannot reliably separate the contributions of the embedding and readout. No penalty results are reported for these two adapters.

\section{{Robustness and interpretation}}
The raw additive advantage over the best affine adjustments survives both alternative gene panels. Some small effects change. For example, on 5,000 genes, adding Geneformer to a calibrated additive predictor decreases loss slightly. In the 93-pair signal-matched subset, the measured-single substitution changes scGPT loss from {sc['signal_matched']['squared_l2']['raw']:.3f} to {sc['signal_matched']['squared_l2']['measured_main_plus_interaction']:.3f}, versus {sc['signal_matched']['squared_l2']['additive']:.3f} for additive. Weighting all pairs equally also leaves the raw methods behind additive.

The findings identify failures in the predicted responses in this benchmark. Architecture, optimization, preprocessing, training data and pretraining remain confounded. Controlled retraining with matched data and evaluation on independent screens would be needed to distinguish those causes. The benchmark includes seven deep methods, five of them foundation-model pipelines.

\noindent\textbf{{Sources and scope.}} Ahlmann-Eltze, Huber and Anders, \textit{{Nature Methods}} (2025), \href{{https://doi.org/10.1038/s41592-025-02772-6}}{{doi:10.1038/s41592-025-02772-6}}, supplementary file 3, \href{{https://zenodo.org/records/16092690}}{{Zenodo 16092690}} and \href{{https://github.com/const-ae/linear_perturbation_prediction-Paper}}{{benchmark code}}. The analysis is post hoc. The accompanying methods file specifies the auxiliary analyses and limitations.
\end{{document}}
"""
    path = PAPER / "threshold_and_prediction_errors.tex"
    path.write_text(tex, encoding="utf-8")
    subprocess.run(["tectonic", "--outdir", str(PAPER), str(path)], check=True)


if __name__ == "__main__":
    main()
