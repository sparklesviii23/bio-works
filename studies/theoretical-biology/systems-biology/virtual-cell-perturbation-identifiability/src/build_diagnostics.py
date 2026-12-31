"""Generate the second technical supplement in the original article design."""
import subprocess

import matplotlib.pyplot as plt
import numpy as np

from src.common import DATA, PALETTE, PAPER, RESULTS, read_json, setup_mpl, save_fig
from src.module8_prediction_errors import METHODS


def figure(study, objective):
    setup_mpl()
    plt.rcParams.update({"font.size": 9.5, "axes.titlesize": 10.1})
    fig, axes = plt.subplots(1,3,figsize=(12.2,3.8))
    groups = study["seen_vs_unseen"]["methods"]
    scores = study["primary"]["scores"]
    panel = ["geneformer","scbert","uce","scfoundation","scgpt"]
    ax = axes[0]
    for j,key in enumerate(panel):
        train, test = [groups[key][k] for k in ("matched_train","matched_test")]
        ax.plot([train,test],[j,j],color=PALETTE["muted"],zorder=1)
        ax.scatter(train,j,marker="o",color=PALETTE["navy"],s=45,label="Seen" if not j else None)
        ax.scatter(test,j,marker="D",edgecolor=PALETTE["teal"],facecolor="white",linewidth=1.6,
                   s=22,label="Held out" if not j else None)
    ax.set_yticks(range(5), [METHODS[k] for k in panel])
    ax.set(xlim=(0,27),ylim=(4.5,-1.7),xlabel="Loss on the same 95 pairs")
    ax.set_title("A. Training and transfer",loc="left")
    ax.legend(ncol=2,loc="upper left",columnspacing=1.0,handletextpad=.2)
    ax = axes[1]
    cols = ["geneformer_full_original","geneformer_calibrated_original","geneformer_calibrated"]
    vals = np.array([scores[k]["by_seed"] for k in cols])
    ax.plot(range(3),vals,linewidth=1,color=PALETTE["muted"],marker="o",ms=3)
    avg = vals.mean(1)
    ax.plot(range(3),avg,lw=2.2,marker="o",color=PALETTE["navy"],ms=5,label="Mean")
    ax.axhline(scores["additive"]["loss"],color=PALETTE["crimson"],lw=1,ls="--",label="Additive")
    ax.set_xticks(range(3),["Full","Residual","Residual\n+ tuning"])
    ax.set(xlim=(-.28,2.24),ylim=(3.5,21),ylabel="Test loss")
    ax.set_title("B. Fixed Geneformer features",loc="left")
    ax.legend(loc="upper right",fontsize=8.5)
    ax = axes[2]
    models = ["scfoundation","gears","scgpt"]
    for j,(k,label) in enumerate([("mean","Shared error"),("centered","Pair differences")]):
        nums = [objective["summary"][m]["test"][k]["cosine"] for m in models]
        ax.barh(np.arange(3)+.29*j-.145,nums,color=PALETTE[["navy","teal"][j]],height=.25,label=label)
    ax.set_yticks(range(3),[METHODS[k] for k in models])
    ax.set(xlim=(-.75,.85),ylim=(2.5,-1.22),xlabel="Cosine with fourth-power shift")
    ax.axvline(0,color=PALETTE["slate"],lw=.85)
    ax.set_title("C. Objective and bias",loc="left")
    ax.legend(loc="upper center",ncol=2,fontsize=8,handlelength=1,handletextpad=.4,columnspacing=1)
    for j, ax in enumerate(axes):
        ax.grid(axis="y" if j==1 else "x",alpha=.17)
        ax.set_axisbelow(True)
    fig.tight_layout(w_pad=1.4)
    save_fig(fig,"F8_model_diagnostics")


def main():
    study = read_json(RESULTS / "module9_readout_interventions.json")
    inputs = read_json(DATA / "norman_input_checks.json")
    obj = read_json(DATA / "norman_objective_checks.json")
    figure(study, obj)
    scores = study["primary"]["scores"]
    a = study["primary"]["components"]
    original = scores["geneformer_full_original"]["loss"]
    fixed = scores["geneformer_calibrated_original"]["loss"]
    tuned = scores["geneformer_calibrated"]
    masked = study["mask"]
    checks = masked["linear_control"]["cell_counts"]
    sc = inputs["scbert"]["by_control_count"]["3"]
    uce = inputs["uce"]["doubles"]
    f = obj["summary"]["scfoundation"]
    f_loss = f["test_loss"]
    seen = study["seen_vs_unseen"]
    gf = seen["methods"]["geneformer"]
    bert, uce_bound = [study["shrinkage"][m]["bounds"][1] for m in ["scbert","uce"]]
    tab = []
    for name, label in [("geneformer","Geneformer"),("identity","Gene indicators"),("measured","Measured effects")]:
        values = [scores[name+"_"+tag]["loss"] for tag in ("full","additive","calibrated")]
        tab.append(label+" & "+" & ".join(f"{z:.3f}" for z in values)+r" \\")
    tab = "\n".join(tab)
    template = (PAPER / "virtual_cell_perturbation_identifiability.tex").read_text().split(r"\title{")[0]
    tex = template + rf"""\title{{\textbf{{Why Perturbation Predictions Fail on New Gene Pairs}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{Technical supplement to Virtual-Cell Perturbation Prediction \quad December 2026}}
\begin{{document}}
\maketitle
\begin{{abstract}}
Can a model predict how a cell responds to two genes together when both individual effects are known? In the Norman benchmark, changing how the final Geneformer regression uses those effects cuts squared error by {100*(1-fixed/original):.1f}\% at the original penalty. Validation tuning improves it further. Two simple feature sets still score better. Two other pipelines give almost constant responses even on training pairs. Input and loss diagnostics point to different problems across the five foundation-model pipelines. This post hoc analysis changes no neural weights.
\end{{abstract}}

\section{{Seen and unseen pairs}}
The \href{{https://doi.org/10.1038/s41592-025-02772-6}}{{published benchmark}} provides five overlapping splits. Each includes the control, 100 single perturbations and 62 training pairs, plus 31 validation and 31 test pairs. The primary loss averages squared Euclidean distances across 155 held-out rows (97 distinct pairs) on the 1,000 genes most expressed in controls.

A separate comparison follows the {seen['n_pairs']} pairs that appear in both training and test roles across splits. Average each pair within role and then weight pairs equally. Geneformer has lower training error on all {gf['train_lower']}, averaging {gf['matched_train']:.3f} versus {gf['matched_test']:.3f} when held out (Fig.~1A). The other four pipelines have smaller gaps but high error even on training pairs. The training set and random draws both vary across splits.

\section{{Changing the final regression}}
\textbf{{Recovering the readout.}} Let $T$ contain the $n=163$ training means and $Y=T-\bar T$ their centered values. Subtract $\bar T$ from archived training and query fits to obtain $F,Q$. Under the documented ridge fit with intercept, $H=FY^+$ and $W=QY^+$ recover the centered prediction operators when $Y$ has rank $n-1$. Fit the operators on 500 alternating genes. Reconstruction error on the other 4,500 genes is below $10^{{-12}}$ per entry on all splits. No held-out pair observations enter this step.

At penalty ratio $r$, the query operator including the intercept is
\[
 M_r=\mathbf{{1}}\mathbf{{1}}^\top/n+W[r\,\mathrm{{Id}}+(1-r)H]^{{-1}} .
\]
This follows from $H=K(K+\lambda\,\mathrm{{Id}})^{{-1}}$ for centered training kernel $K$. The calculation holds the fitted representation fixed. Direct numerical refits on synthetic features check all 33 penalty ratios.

\textbf{{Preserving the measured response.}} Write $A=T_a+T_b-T_0$ for the sum of two single effects above control. Fit one slope $s$ and per-gene offsets on the training doubles $D$ to get $B=\bar T_D+s(A-\bar A_D)$. Keep measured singles and controls unchanged. For anchor $C$ equal to $A$ or $B$, the prediction includes the fitted deviation.
\[
 \widehat T_*=C_*+M_r(T-C).
\]
The original $M_1T$ gives loss {original:.3f}. Using $A$ gives {scores['geneformer_additive_original']['loss']:.3f}, and $B$ gives {fixed:.3f} with the penalty unchanged. Both improve on the original in every split. Raw addition alone scores {scores['additive']['loss']:.3f}. Calibrated addition alone scores {scores['calibrated']['loss']:.3f}, better than either original-penalty residual fit.

\textbf{{What goes wrong in the direct fit?}} The error in reconstructing the additive part is $M_1 A-A_*$. Its mean squared norm is {a['main']:.3f}. The remaining residual error has squared norm {a['remaining']:.3f}. The cross term is {a['cross']:.3f}, so these costs partly cancel. Expanding the first term in single effects gives an average coefficient of {a['own_gene_mean_weight']:.3f} on the two active genes. Setting only those two weights to one leaves loss {scores['geneformer_replace_own']['loss']:.3f}. Removing only contributions from other single effects leaves {scores['geneformer_remove_other_genes']['loss']:.3f}. Both changes together recover the $A$ residual fit.

\section{{Simple feature controls}}
Each feature set and task uses its own validation choice on the same penalty grid. Centered feature kernels are scaled to the same training trace. The controls encode which genes were perturbed or use the sum of their measured responses. Each fit can use the same training data.

\begin{{center}}
\captionof{{table}}{{Mean test loss after validation selection. The two right columns start from measured or calibrated addition.}}
\small
\begin{{tabular}}{{@{{}}lrrr@{{}}}}
\toprule
Features & Full & From $A$ & From $B$ \\
\midrule
{tab}
\bottomrule
\end{{tabular}}
\end{{center}}

Geneformer with $B$ improves on $B$ alone in all five splits and on {tuned['pairs_better_than_calibrated']} of 97 equally weighted pairs. Permuting the 62 double residual labels at the chosen penalties gives expected loss {tuned['expected_shuffled_loss']:.3f}, versus {tuned['loss']:.3f} with intact labels. The corrections carry information. Both simple controls do better on average, including after omitting seven targeted genes and on 5,000 genes. Pretraining's independent contribution remains unresolved.

\clearpage
\twocolumn[{{
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F8_model_diagnostics.pdf}}
\captionof{{figure}}{{\textbf{{[OBSERVED DATA]}} (A) Training and test loss for the same pairs across splits. Overlapping markers indicate small gaps. (B) Thin lines follow each split. The calibrated baseline uses training doubles alone. The dashed line marks mean raw additive loss. (C) The shift from the mean to the fourth-power optimum aligns with scFoundation's shared error. After centering across pairs the alignment is similar for scGPT.}}
\par\vspace{{10pt}}
}}]
\section{{Nearly constant predictions}}
For scBERT and UCE the numerical checks for changing the penalty fail. Absolute bounds on training shrinkage remain possible. Let $F_c$ be the training fit centered on its own mean. Assume $\|F_c-HY\|_F/\sqrt n\le\delta$ for an ideal ridge operator $H$. Set $J=F_cY^+$ on the primary panel. Since $HYY^+=H$, the spectral norm inequality gives
\begin{{align*}}
 \lambda_{{\max}}(H) \le {{}}& \lambda_{{\max}}((J+J^\top)/2)\\
                          &+\sqrt n\,\delta\|Y^+\|_2 .
\end{{align*}}
At $\delta=10^{{-4}}$ the most responsive centered training direction retains at most {np.ceil(10000*bert['largest_eigenvalue_upper'])/100:.2f}\% of its amplitude for scBERT and {100*uce_bound['largest_eigenvalue_upper']:.2f}\% for UCE. Even at $10^{{-3}}$ both upper bounds stay below 9\%. A compatible smoother exists within $2\times10^{{-6}}$ in each case. The true numerical discrepancy is unknown. The result points to very small feature variation relative to the ridge penalty. Predictive gains from relaxing it remain unknown.

\textbf{{scBERT.}} The adapter averages 100 rows after filling three, shrinking the three-cell mean by a factor of $0.03$. This multiplies the effective penalty on those features by $1/0.03^2$. The extractor also turns off gene positions. Under global position-free attention, mean pooling cannot distinguish permutations of the binned tokens.

With a proxy gene panel and fresh draws, {100*sc['histogram']['fraction_in_repeated_group']:.1f}\% of {inputs['scbert']['condition_draws']:,} held-out condition draws shared identical per-cell histograms with another condition. Retaining gene identities reduced that figure to {100*sc['gene_aware']['fraction_in_repeated_group']:.1f}\%. Using all 100 controls yielded no such matches. The replay measures input ambiguity.

\textbf{{UCE.}} The adapter puts log-normalized target values into estimated counts. The reference integer conversion would erase {uce['positive_truncated_to_zero']:,} of {uce['positive']:,} positive candidate values ({100*uce['fraction_of_positive_lost']:.1f}\%) on doubles, ignoring vocabulary filtering and token sampling. Both UCE and scBERT use target values from held-out conditions. This limits conclusions about blind prediction.

\section{{Does masking explain scGPT?}}
The training code samples {masked['k']:,} of {masked['n_genes']:,} genes per batch. For a double perturbation, neither flag survives in {100*masked['neither']:.2f}\% of masks and both survive in {100*masked['both']:.2f}\%. Reference inference supplies all genes. scGPT predictions retain only {100*seen['methods']['scgpt']['variance_ratio_train']:.2f}\% of observed variation across training pairs and {100*seen['methods']['scgpt']['variance_ratio_test']:.2f}\% on test pairs.

A linear control tests whether this compression follows from the mask alone. Fit binary gene indicators by least squares, weighting each condition by its cell count. For each of 993 non-target readouts, average the training moments over masks conditional on that readout being visible. Evaluate with all flags. Masking raises loss from {checks['always_visible']['loss']:.3f} to {checks['masked']['loss']:.3f}, but predicted variation reaches {100*checks['masked']['variance_ratio']:.1f}\% of observed variation. The mask can hurt without forcing nearly constant predictions. A \href{{https://newenglandcompbio.org/files/necb-2026-abstracts/A174.pdf}}{{separate conference abstract}} reports little gain on most metrics from retaining flags on a smaller panel.

\section{{A loss mismatch in scFoundation}}
The referenced GEARS implementation uses fourth powers of single-cell errors. For each gene and pair, the best constant for this objective differs from the mean by $d$ satisfying $d^3+3\sigma^2d=\mu_3$, with third central moment $\mu_3$. Across {obj['cells']:,} cells from {obj['pairs']} pairs, the mean test shift aligns with scFoundation's mean error (cosine {f['test']['mean']['cosine']:.3f}, or {f['test_disjoint_cells']['mean']['cosine']:.3f} on disjoint cell halves).

Subtracting the mean training shift lowers test loss from {f_loss['raw']:.3f} to {f_loss['subtract_train_shift']:.3f}, improving three splits. Subtracting the generic training error instead gives {f_loss['subtract_train_error']:.3f}. GEARS shares the loss but shows weaker mean alignment. Pair-specific alignment is similar for scGPT, which uses squared loss (Fig.~1C). The loss mismatch is a candidate contributor to shared bias. Its causal effect requires matched retraining.

\textbf{{Scope.}} The \href{{https://zenodo.org/records/16092690}}{{prediction archive}} and \href{{https://github.com/const-ae/linear_perturbation_prediction-Paper/tree/bfa6eeea2bd145a1af2ec0127a2e808cc38456a9/benchmark/src}}{{benchmark scripts}} support a controlled readout comparison. The accompanying methods file lists package versions, assumptions and checks. Independent screens are needed to assess generalization.
\end{{document}}
"""
    path = PAPER/"model_diagnostics.tex"
    path.write_text(tex,encoding="utf-8")
    subprocess.run(["tectonic","--outdir",str(PAPER),str(path)],check=True)


if __name__ == "__main__":
    main()
