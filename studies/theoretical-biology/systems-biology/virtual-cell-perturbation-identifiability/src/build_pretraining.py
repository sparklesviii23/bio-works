"""Generate the matched-training supplement with the original article typography."""
import subprocess

import numpy as np
import matplotlib.pyplot as plt

from src.common import PALETTE as C, PAPER, RESULTS, read_json, setup_mpl, save_fig


def load(tag):
    return read_json(RESULTS/f"module10_{tag}.json")


def figure(primary, comp, fact, static):
    setup_mpl()
    plt.rcParams.update({"font.size":9.2,"axes.titlesize":10.2})
    fig, axes = plt.subplots(1,3,figsize=(12.2,3.8))
    ax = axes[0]
    for j,key in enumerate(["pretrained","random"]):
        arm = primary["arms"][key]
        color = C["navy" if j==0 else "teal"]
        vals = [arm["loss"],arm["extended_loss"]]
        ax.plot([0,1],vals,color=color,marker="o",ms=5,lw=2,label=["Pretrained","Random"][j])
        for i,v in enumerate(vals):
            ax.text(i,v+(.46 if j==1 else -.85),f"{v:.2f}",ha="center",color=color)
    ax.set_xticks([0,1],["Primary grid","Wider grid"])
    ax.set(ylim=(5.4,16),xlim=(-.28,1.28),ylabel="Mean test loss")
    ax.set_title("A. Geneformer initialization",loc="left")
    ax.legend(loc="upper center",ncol=2,fontsize=8)
    ax = axes[1]
    labels = ["Direct","Recombined"]
    fixed = comp["fixed_penalty"]
    gain = comp["fixed_penalty_split_gains"]
    vals = np.array([fixed["direct"],fixed["recombined"]])
    splits = np.array(read_json(RESULTS/"module9_readout_interventions.json")
                      ["primary"]["scores"]["geneformer_full_original"]["by_seed"])
    ax.plot([0,1],[splits,splits-gain],color=C["muted"],lw=1,marker="o",ms=3)
    ax.plot([0,1],vals,color=C["navy"],lw=2,marker="o",ms=5,label="Mean")
    ax.set_xticks([0,1],labels)
    ax.set(xlim=(-.19,1.19),ylim=(4,21),ylabel="Test loss by split")
    ax.set_title("B. Fixed archived readout",loc="left")
    ax.legend(loc="upper right",fontsize=8)
    ax = axes[2]
    arms = fact["arms"]
    for j,key in enumerate(["masked","retained"]):
        p = [arms[key+s]["test"] for s in ["_l2","_l4"]]
        x = np.arange(2)+.32*j-.16
        ax.bar(x,[v["loss"] for v in p],width=.295,color=C["navy" if not j else "teal"],
               label="Masked" if not j else "Visible")
        for a,v in zip(x,p):
            ax.text(a,v["loss"]+.45,f"{v['loss']:.2f}",fontsize=8,ha="center")
    ax.set(ylim=(0,22.5),ylabel="Mean test loss")
    ax.set_xticks(range(2),["Squared error","Fourth power"])
    ax.set_title("C. Matched neural training",loc="left")
    ax.legend(loc="upper left",fontsize=8,ncol=2)
    for ax in axes:
        ax.grid(axis="y",alpha=.17)
        ax.set_axisbelow(True)
    fig.tight_layout(w_pad=1.6)
    save_fig(fig,"F9_pretraining_trials")


def main():
    trial = load("pretraining")
    primary = trial["tuned_128"]["cls_full"]
    pre, random = [primary["arms"][k] for k in ("pretrained","random")]
    c = primary["comparisons"]["random"]
    geom = load("composition")["results"]
    arch = geom["archived"]
    fixed = arch["fixed_penalty"]
    inc = load("incremental")["primary"]["scores"]
    static = load("static")["scores"]
    fact = load("factorial")["summary"]
    scbert = load("scbert")["loss"]
    adapter = load("adapters")["arms"]["single_only"]["loss"]
    figure(primary,arch,fact,static)
    rows = []
    for regime,target,label in [
        ("tuned_128","cls_full","Tuned, CLS"),
        ("tuned_128","cls_calibrated","Tuned, CLS residual"),
        ("tuned_128","target_full","Tuned, target states"),
        ("tuned_128","target_calibrated","Target residual"),
        ("frozen_128","cls_full","Frozen, 128"),
        ("frozen_512","cls_full","Frozen, 512")]:
        d = trial[regime][target]
        vals = [d["arms"][k][m] for m in ("loss","extended_loss") for k in ("pretrained","random")]
        rows.append(label+" & "+" & ".join(f"{z:.3f}" for z in vals)+r" \\")
    rows = "\n".join(rows)
    template = (PAPER/"virtual_cell_perturbation_identifiability.tex").read_text().split(r"\title{")[0]
    tex = template + rf"""\title{{\textbf{{What Does Pretraining Add to Prediction of Gene Pairs?}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{Technical supplement to Virtual-Cell Perturbation Prediction \quad December 2026}}
\begin{{document}}
\maketitle
\begin{{abstract}}
A controlled comparison of Geneformer weights finds a small advantage for the pretrained checkpoint on the initial penalty grid. That result reverses with weaker penalties available. Separately, changing only the representation supplied to the archived linear decoder reduces error in all five splits. A small neural network isolates effects of label masking and fourth-power loss. Static scGPT gene features carry some useful information, with little gain beyond measured effects. These results concern one benchmark and specific training budgets.
\end{{abstract}}

\section{{What changed between runs?}}
The \href{{https://doi.org/10.1038/s41592-025-02772-6}}{{Norman benchmark}} supplies 100 measured singles, one control and 62 training pairs in each of five overlapping splits. Each has 31 validation and 31 test pairs. The 155 test rows cover 97 distinct pairs. Loss is the average squared Euclidean error across the 1,000 most expressed control genes. Lower is better.

\textbf{{Initialization.}} Compare the \href{{https://huggingface.co/ctheodoris/Geneformer/tree/01d3ea8993c2a49704375d7ee6175210cfa33f11/gf-12L-95M-i4096}}{{historical 12-layer Geneformer}} checkpoint with a fresh initialization of the same network. Three seeds per split give 15 matched comparisons and 30 classifier fits. Each pair of fits uses the same rank vocabulary, cells, head initialization, batch order and optimizer settings. Four cells per training condition supply two epochs of condition classification at 128 tokens per cell. Keep the first two encoder blocks frozen. This is a reduced training budget. The final epoch's online classification accuracies were {100*trial['online_training']['pretrained']['accuracy'][-1]:.2f}\% and {100*trial['online_training']['random']['accuracy'][-1]:.2f}\% respectively, against {100/163:.2f}\% for uniform guessing.

\textbf{{Queries.}} Move the named genes to the front of four separate control profiles. Average both orders of a pair and all four backgrounds. The primary ridge regression maps the last classification token (CLS) to the full response. A secondary fit predicts deviations from calibrated single-gene addition. Calibration uses training doubles only. An alternative representation averages states at the two target positions. Each ridge uses a training-centered kernel scaled to mean diagonal one.

\section{{An unstable ranking}}
The primary search over 33 penalties from $10^{{-3}}$ to $10^5$ gives {pre['loss']:.3f} for the pretrained network and {random['loss']:.3f} for the initialized control (Fig.~1A). Pretraining wins {c['pretrained_lower_runs']} of 15 runs but only {c['pretrained_lower_splits']} of five split averages. A shared penalty chosen on their average validation error gives {pre['common_loss']:.3f} and {random['common_loss']:.3f}.

\begin{{center}}
\captionof{{table}}{{Test loss for pretrained (P) and randomly initialized (R) encoders. Wider adds weaker penalties. Frozen encoders receive no classifier training. The residual rows use measured single effects.}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrrr@{{}}}}
\toprule
& \multicolumn{{2}}{{c}}{{Primary}} & \multicolumn{{2}}{{c}}{{Wider}} \\
Representation & P & R & P & R\\
\midrule
{rows}
\bottomrule
\end{{tabular}}}}
\end{{center}}

\textbf{{Why check the grid?}} All {random['n_at_grid_floor']} random-arm fits chose its smallest penalty. Extending both searches to $10^{{-9}}$ gives {pre['extended_loss']:.3f} and {random['extended_loss']:.3f}. This sensitivity check followed inspection of the feature scale. The benchmark assigns zero to the control vector. Its separation from the other vectors accounts for {100*geom['tuned_128_random']['mean_control_trace_share']:.2f}\% of the random arm's centered training feature energy. Replacing just that vector by the other training vectors' centroid gives {geom['tuned_128_random']['centroid_control_loss'][0]:.3f} on the original grid. The control share is only {100*arch['mean_control_trace_share']:.2f}\% in the published fit.

\section{{Changing pair features}}
A separate calculation uses the actual \href{{https://zenodo.org/records/16092690}}{{archived Geneformer fits}}. For training doubles fit one scalar $s$ and vector offset $b$ by least squares to approximate their joint feature vectors.
\[
 z_{{ab}}\simeq b+s(z_a+z_b).
\]
The archived training kernel determines $s$. Matching the training means gives the offset. Because the readout is affine, the changed prediction is the mean fitted double response plus $s$ times the centered sum of the model's two fitted single responses. This substitutes only the query representation. The neural weights and regression remain fixed. Mean loss falls from {fixed['direct']:.3f} to {fixed['recombined']:.3f} with gains in all splits ranging from {min(arch['fixed_penalty_split_gains']):.3f} to {max(arch['fixed_penalty_split_gains']):.3f}. A calibrated measured sum alone scores 6.807. Recombining training and query pair features and retuning the ridge gives {arch['primary']['loss']['both']:.3f}.

\clearpage
\twocolumn[{{
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F9_pretraining_trials.pdf}}
\captionof{{figure}}{{\textbf{{[OBSERVED DATA]}} (A) Availability of weaker penalties changes the comparison between two initializations under the same short schedule. (B) Thin lines connect corresponding test splits when only the representation supplied to the archived decoder changes. (C) The same small network is retrained in four conditions. Gene labels are either visible throughout or subject to a random mask. All models see the same outputs during training.}}
\par\vspace{{10pt}}
}}]
\section{{Beyond measured singles}}
\textbf{{Geneformer.}} For a matched validation search, combine measured single effects and gene identities. Permit the archived Geneformer kernel as an additional feature source with zero weight allowed. Test loss changes from {inc['baseline']['loss']:.3f} to {inc['plus_gf']['loss']:.3f}. Restricting the extra features to components unexplained by training gene indicators gives {inc['plus_residual_gf']['loss']:.3f}. Selection noise and overlapping splits limit interpretation of small differences.

\textbf{{scGPT.}} Extract the 100 target vectors from the \href{{https://github.com/bowang-lab/scGPT}}{{official whole-human checkpoint}}. Regress calibrated residuals on symmetric products of the two target vectors. Correct assignments give {static['tensor_calibrated']['scgpt']['loss']:.3f} versus {static['tensor_calibrated']['permuted']['loss']:.3f} averaged over 99 shuffled assignments. Subtracting the across-gene mean before forming products changes these figures to {static['centered_tensor']['scgpt']['loss']:.3f} and {static['centered_tensor']['permuted']['loss']:.3f}. A common vector can let a product encode single effects, so the first difference cannot uniquely identify biological interaction learning.

Allowing the scGPT product alongside measured single features changes loss from {static['sum_calibrated']['measured']['loss']:.4f} to {static['mixed']['scgpt']['loss']:.4f}. Three splits improve. In {static['mixed']['permuted']['n_as_good_or_better']} of 99 shuffles, the same search performs at least as well. This small, exploratory gain is weak evidence of extra information.

\section{{Which training changes matter?}}
A separate experiment fits four matched networks with 100 binary inputs, 32 hidden units and 1,000 outputs. Every arm sees identical cells, initial weights and supervised genes. Random masks retain 1,536 of 19,264 genes per batch. Only the input flags and the loss exponent change. Three seeds and five partitions yield 15 sets of four fits.

Keeping the flags visible under squared loss lowers mean error from {fact['arms']['masked_l2']['test']['loss']:.3f} to {fact['arms']['retained_l2']['test']['loss']:.3f}. Masking preserves {100*fact['arms']['masked_l2']['test']['variance_ratio']:.1f}\% of observed variation across pairs. Archived scGPT retains only 3.3\%. Additional factors are needed to explain the extent of compression in that model.

\textbf{{Changing the loss.}} With visible flags, raising errors to the fourth power gives {fact['arms']['retained_l4']['test']['loss']:.3f}. The mean prediction change aligns with the theoretical fourth-power shift estimated on training pairs (cosine {fact['mean_change']['retained']['cosine']:.3f}). Subtracting that shift gives {fact['mean_change']['retained']['l4_subtract_train_shift']:.3f}. Both mask and loss changes hurt in every primary comparison, and at two alternative learning rates in one seed. These are causal effects in this compact network. The original scFoundation and scGPT architectures have other inputs, objectives and optimization choices.

\section{{Two further input checks}}
\textbf{{scBERT.}} A frozen public conversion of the pretrained encoder runs without positions, as in the published extraction code. Correcting three filled rows divided by 100 to a three-row mean changes fixed-penalty loss from {scbert['frozen_3_diluted_fixed']:.5f} to {scbert['frozen_3_fixed']:.5f}. Processing 100 controls and selecting the penalty gives {scbert['frozen_100']:.3f}. Correcting the denominator alone is insufficient. In 60 matched draws a simpler predictor with 100 controls scores {adapter['hist_100']:.3f} using bin histograms and {adapter['tagged_100']:.3f} retaining gene identities. The frozen weights are an unofficial conversion, and the tagged comparison is a separate model.

\textbf{{UCE.}} Replace targets using only measured singles. In a reduced predictor based on 1,024 sampled gene tokens, correcting mixed count units lowers loss from {adapter['sampled_mixed']:.3f} to {adapter['sampled_count']:.3f} in the aggregate, with all 60 draws improving. A separate unsampled control is unstable under very weak penalties. This tests the input conversion and sampling mechanism. The full UCE encoder was unavailable for this comparison.

\textbf{{Interpretation.}} Some pretrained vectors help relative to shuffled controls. No consistent independent advantage emerges over strong measured-effect controls in this benchmark. The external validation supplement examines two more human screens. Full-budget comparisons remain incomplete.
\end{{document}}
"""
    path = PAPER/"pretraining_trials.tex"
    path.write_text(tex,encoding="utf-8")
    subprocess.run(["tectonic","--outdir",str(PAPER),str(path)],check=True)


if __name__=="__main__":
    main()
