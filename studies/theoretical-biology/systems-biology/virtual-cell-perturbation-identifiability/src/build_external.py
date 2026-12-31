"""Generate the manuscript, README and supplement passages from stored external tests."""
import subprocess

import numpy as np
import matplotlib.pyplot as plt

from src.common import PAPER, RESULTS, PALETTE as C, setup_mpl, save_fig, read_json

SCREENS = (("wessels23", "Wessels", "THP-1"), ("replogle20", "Replogle", "K562"))
PANELS = (("dixit_dc_0h", "Dixit 0 h"), ("dixit_dc_3h", "Dixit 3 h"),
          ("adamson_epistasis", "Adamson"))


def load(tag):
    return read_json(RESULTS/f"module11_{tag}.json")


def evidence():
    static, pilot = load("external_static"), load("frozen_pilot")
    rows = []
    for ds,name,cell in SCREENS:
        s = static[ds]
        p,r = (pilot[ds][k] for k in ("pretrained","random"))
        if p["controls"]!=15 or r["controls"]!=15:
            raise ValueError("The published pilot uses 15 control cells")
        for a,b in zip(p["folds"],r["folds"],strict=True):
            if a["pairs"]!=b["pairs"]:
                raise ValueError("Unmatched test conditions")
        score = s["primary"]["scores"]
        rows.append(dict(name=name,cell=cell,pairs=s["n_pairs"],cells=s["n_cells"],singles=s["n_singles"],
                         baseline=score["sum_calibrated"]["measured"]["loss"],
                         extra=score["mixed"]["scgpt"]["loss"],
                         shuffled=score["mixed"]["permuted"]["n_as_good_or_better"],
                         stability=s["split_stability"],direct=s["mixed_full"],
                         alternative=s["mixed_full_stability"],pre=p["loss"],random=r["loss"],
                         passes=p["passes"]))
    net = load("external_factorial")
    panels = [(label,net["datasets"][key]["primary"]) for key,label in PANELS]
    alias = load("alias")
    stop = load("training_snapshot")
    inputs = load("inputs")
    if stop["completed_fits"]!=0 or stop["planned_updates"]!=inputs["total_steps"]:
        raise ValueError("Update the training status before publication")
    checks = [x["cross_fit"]["contrasts"] for _,x in panels]
    for tag in ("mask_l2","quartic_masked","quartic_retained"):
        if sum(c[tag]["positive_pairs"] for c in checks)!=net["pair_contexts"]:
            raise ValueError(f"Revisit the reported direction of {tag}")
    return dict(rows=rows,panels=panels,alias=alias["primary"]["group"],stop=stop,
                inputs=inputs,n=sum(x["pairs"] for x in rows),cells=sum(x["cells"] for x in rows),
                contexts=net["pair_contexts"],labels=net["distinct_pair_labels"],
                missing=len(alias["background_absent"]),mask=net["mask"])


def readme(e):
    w,r=e["rows"]
    t=e["stop"]
    rows = "\n".join(f"| {x['name']} {x['cell']} | {x['cells']:,} | {x['pairs']} | "
                     f"{x['baseline']:.4f} | {x['extra']:.4f} | {x['pre']['tuned']:.3f} | "
                     f"{x['random']['tuned']:.3f} |" for x in e["rows"])
    controls = "\n".join(f"| {label} | {x['matched_pairs']} | " + " | ".join(
        f"{x['cross_fit']['arms'][k]['loss']:.3f}" for k in
        ["retained_l2","masked_l2","retained_l4","masked_l4"]) + " |" for label,x in e["panels"])
    return f"""## Summary

Measured single-gene responses can predict much of the response to a pair, even when they leave the underlying dynamics uncertain. The theory gives a crossover under specific assumptions. The counterexample rules out a **universal cell-count threshold** for improving on known single effects without additional assumptions. Changing how Geneformer represents a pair cut error in all five archived Norman splits. Across two additional human screens, the advantage of pretrained features depended on the dataset and how the output regression was fit.

## Independent screens (`[OBSERVED DATA]`)

The new analysis uses **{e['n']} held-out pairs** from [Wessels](https://doi.org/10.1038/s41592-022-01705-x) and [Replogle](https://doi.org/10.1038/s41587-020-0470-y). Each screen has its own five folds. A pair appears in one test fold and both component singles are available for training. The regressions were fit separately within each screen.

| Screen | Cells | Pairs | Measured singles | With scGPT | Frozen Geneformer | Frozen random |
|---|---:|---:|---:|---:|---:|---:|
{rows}

Lower mean squared L2 error is better. Compare columns **within a screen and model family**. The first two fits predict the residual after calibrating a sum of measured single effects. The last two predict the full response from a frozen encoder using 15 control cells per screen. All four regressions use validation data for tuning. The static and frozen models use different penalty grids.

- **Static scGPT features.** Neither primary comparison improved. Across 20 alternative partitions of the same pairs, K562 improved in {r['stability']['n_improved']}/20, averaging {r['stability']['measured']:.4f} → {r['stability']['mixed']:.4f}. None of 99 shuffled gene assignments matched that average. THP-1 improved in {w['stability']['n_improved']}/20. The K562 result is exploratory and sensitive to the partition.
- **Measured pair features.** In a separate full-response regression on THP-1, products of measured single effects reduced loss from {w['direct']['baseline']['loss']:.4f} to {w['direct']['measured']['loss']:.4f}. The gain persisted in {w['alternative']['measured']['n_improved']}/20 additional partitions. Products of scGPT vectors gave {w['direct']['scgpt']['loss']:.4f} on the primary split.
- **Frozen Geneformer pilot.** Pretrained weights beat random weights on both screens with the fixed regression penalty. After tuning, the advantage remained only on THP-1. Recombining single representations slightly increased error on both screens at the fixed penalty. The archived Norman improvement did not carry over to this setting.
- **Gene mapping.** The reconstructed Norman input mapping omitted {e['missing']} of 100 targets from background profiles. All 100 could still be inserted at prediction time. Excess error was largest for the seven pairs with both targets present. This association cannot identify the effect of restoring a gene.

### Which training effects repeated?

A compact network was trained from scratch on each panel. The same cells, starting weights and optimization settings were used for all four variants within a run. Each entry is test error averaged over held-out pairs and three seeds. The column labels describe how the network was trained.

| Panel | Pairs | Squared, visible | Squared, masked | Fourth power, visible | Fourth power, masked |
|---|---:|---:|---:|---:|---:|
{controls}

With squared loss, hiding gene labels increased error in all {e['contexts']} pair-by-context comparisons after averaging seeds. Fourth-power training increased error at either visibility setting. Under fourth-power training, masking helped in both Dixit panels and hurt in Adamson. These {e['contexts']} observations cover {e['labels']} distinct pairs. They describe the compact model and reuse panels from the original study.

**Full training was stopped.** Six runs completed {t['completed_updates']} of {t['planned_updates']:,} scheduled optimizer updates. None of the {t['planned_fits']} planned fits completed. No full-budget performance estimate is available. The finished reduced experiments and frozen pilot remain separate.

[External results supplement](paper/external_validation.pdf) · [Methods and sources](SCALE_METHODS.md) · [Static features](results/module11_external_static.json) · [Frozen pilot](results/module11_frozen_pilot.json) · [Training effects](results/module11_external_factorial.json) · [Mapping audit](results/module11_alias.json) · [Input inventory](results/module11_inputs.json) · [Stopped runs](results/module11_training_snapshot.json)"""


def article(e):
    w,r=e["rows"]
    t=e["stop"]
    lines = "\n".join(f"{x['cell']} & {x['pairs']} & {x['baseline']:.4f} & {x['extra']:.4f} & "
                      f"{x['pre']['tuned']:.3f} & {x['random']['tuned']:.3f} "+r"\\" for x in (w,r))
    return rf"""\section{{Independent Screens}}
Two additional human screens contribute {e['n']} held-out pairs. The \href{{https://doi.org/10.1038/s41592-022-01705-x}}{{Wessels THP-1}} and \href{{https://doi.org/10.1038/s41587-020-0470-y}}{{Replogle K562}} analyses retain {w['cells']:,} and {r['cells']:,} cells. Each screen supplies five test folds. Both constituent singles enter training. A different fold selects the regression penalty. Each pair enters the test set once.

\begin{{center}}
\captionof{{table}}{{Mean squared L2 on 1,000 genes. Lower is better. Measured single effects predict residuals after additive calibration, with optional static scGPT features. Frozen Geneformer predicts the full response from 15 controls with pretrained (P) or random (R) weights. Compare within each row and column group.}}
\label{{tab:external}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrrrr@{{}}}}
\toprule
& & \multicolumn{{2}}{{c}}{{Measured}} & \multicolumn{{2}}{{c}}{{Geneformer}} \\
\cmidrule(lr){{3-4}}\cmidrule(lr){{5-6}}
Screen & Pairs & Alone & +scGPT & P & R \\
\midrule
{lines}
\bottomrule
\end{{tabular}}}}
\end{{center}}

The static features gave no gain on either primary partition. Across 20 further partitions, K562 improved {r['stability']['n_improved']} times and THP-1 improved {w['stability']['n_improved']} times. The K562 loss fell by {100*r['stability']['mean_gain']/r['stability']['measured']:.2f}\% on average. These exploratory checks reuse the same pairs. In a separate full-response fit, products of measured single effects lowered THP-1 loss from {w['direct']['baseline']['loss']:.3f} to {w['direct']['measured']['loss']:.3f}, with gains in all 20 additional partitions.

\textbf{{Training interventions.}} A separate compact network tested label visibility and the training loss. With squared loss, masking increased error in all {e['contexts']} pair and context combinations across two Dixit time points and the Adamson interaction panel, averaged over three seeds. With fourth-power loss, masking helped in both Dixit panels and hurt in Adamson. The comparisons cover {e['labels']} distinct pairs.

\section{{Limitations and Conclusions}}
The crossover depends on the prediction task and its assumptions. The bilinear predictor gains access to training doubles. Overlapping partitions share genes and controls. The signal subgroups depend on observed outcomes.

The frozen pilot deletes target tokens present in control cells. With each fitted regression fixed, recombining single representations slightly increased loss on both external screens. The archived Norman improvement did not repeat. Training, query design and cell context differ across these analyses.

Pretrained Geneformer weights led on both external screens with fixed regularization. Tuning reversed the K562 ranking (Table~\ref{{tab:external}}). The full training comparison stopped after {t['completed_updates']} of {t['planned_updates']:,} updates, before any of {t['planned_fits']} fits completed. The evidence supports a role for pair representation and loss choice in the tested settings. Whether pretraining helps under the planned schedule remains an open question."""


def figure(e):
    setup_mpl()
    fig,axes = plt.subplots(1,3,figsize=(12.7,3.8))
    plt.rcParams.update({"font.size":9.2})
    for j,ax in enumerate(axes[:2]):
        for i,s in enumerate(e["rows"]):
            if j==0:
                vals = s["stability"]["gain_by_partition"]
                main = s["baseline"]-s["extra"]
            else:
                vals = s["alternative"]["measured"]["gain_by_partition"]
                main = s["direct"]["baseline"]["loss"]-s["direct"]["measured"]["loss"]
            color = C["teal" if i==0 else "indigo"]
            spread = np.random.default_rng(42).permutation(np.linspace(-.19,.19,len(vals)))
            ax.scatter(i+spread,vals,s=23,facecolor=color,alpha=.64,edgecolors="white",lw=.4,
                       label="Other partitions" if not i else None)
            ax.scatter([i+.30],[main],marker="D",s=34,c=C["navy"],zorder=5,
                       label="Primary" if not i else None)
            ax.text(i+.04,.95,f"{sum(v>1e-9 for v in vals)}/20 improved",
                    transform=ax.get_xaxis_transform(),ha="center",va="top",color=color,fontsize=8.5)
        ax.axhline(0,color=C["slate"],lw=.85)
        ax.set_ylim([(-.037,.066),(-.13,.40)][j])
        ax.set_xlim(-.44,1.52)
        ax.set_xticks([.04,1.04],["THP-1","K562"])
        ax.set_ylabel("Reduction in test loss")
        ax.set_title(["A. Adding static scGPT features","B. Adding measured pair features"][j],
                     loc="left",fontsize=10.4,pad=10)
        ax.legend(ncol=2,loc="upper center",bbox_to_anchor=(.5,-.09),borderaxespad=0,fontsize=8.2,
                  handletextpad=.2,columnspacing=.8)
    ax=axes[2]
    xp=np.arange(3)
    for sign,loss,label,color in [(-1,"mask_l2","Squared","teal"),(1,"mask_l4","Fourth power","crimson")]:
        values=[p["cross_fit"]["contrasts"][loss]["mean"] for _,p in e["panels"]]
        bars=ax.bar(xp+sign*.181,values,.335,color=C[color],label=label)
        ax.bar_label(bars,fmt="%+.2f",padding=3,fontsize=8,color=C[color])
    ax.axhline(0,color=C["slate"],lw=.85)
    ax.set_xticks(xp,[lab for lab,_ in e["panels"]])
    ax.set_ylim(-8.1,5.6)
    ax.set_ylabel("Masked minus visible test loss")
    ax.set_title("C. Cost of hiding gene labels",loc="left",fontsize=10.4,pad=10)
    ax.legend(ncol=2,loc="upper center",bbox_to_anchor=(.5,-.09),borderaxespad=0,fontsize=8.2)
    for ax in axes:
        ax.grid(axis="y",alpha=.17)
        ax.set_axisbelow(True)
    fig.tight_layout(w_pad=1.5)
    save_fig(fig,"F10_external_validation")


def main():
    e=evidence()
    w,r=e["rows"]
    t=e["stop"]
    figure(e)
    direct, trial, nets, aliases = [], [], [], []
    for x in e["rows"]:
        d,a=x["direct"],x["alternative"]
        for title,source in [(x["cell"],d),(x["cell"]+" mean",a)]:
            base=source["baseline"] if source is a else source["baseline"]["loss"]
            direct.append(f"{title} & {base:.4f} & {source['scgpt']['loss']:.4f} & {source['measured']['loss']:.4f} "+r"\\")
    for key,title in [("fixed","Fixed"),("recomposed","Recombined"),("tuned","Tuned"),
                      ("gf_calibrated","Residual"),("mixed","Blend")]:
        trial.append(f"{title} & "+" & ".join(f"{x[arm][key]:.4f}" for x in (w,r)
                                             for arm in ("pre","random"))+r" \\")
    for label,d in e["panels"]:
        c=d["cross_fit"]
        vals=[c["arms"][k]["loss"] for k in ("retained_l2","masked_l2","retained_l4","masked_l4")]
        nets.append(f"{label} & {d['matched_pairs']} & "+" & ".join(f"{z:.3f}" for z in vals+[c["baselines"]["additive"]["loss"]])+r" \\")
    for key,d in e["alias"].items():
        m=d["means"]
        aliases.append(f"{key} & {d['pairs']} & {m['excess']:.2f} & {m['recomposition_gain']:.2f} "+r"\\")
    direct,trial,nets,aliases=map("\n".join,(direct,trial,nets,aliases))
    header=(PAPER/"virtual_cell_perturbation_identifiability.tex").read_text().split(r"\title{")[0]
    tex=header+rf"""\title{{\textbf{{Do Pretrained Features Improve Predictions Beyond Measured Single-Gene Effects?}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{Technical supplement to Virtual-Cell Perturbation Prediction \quad December 2026}}
\begin{{document}}
\maketitle
\begin{{abstract}}
Static scGPT features gave no gain on either primary screen. Alternative partitions revealed a small K562 gain. Products of measured single effects consistently improved THP-1 prediction. For frozen Geneformer, regression tuning reversed the K562 ranking. In a separate compact network, the effect of hiding target identities depended on the training objective.
\end{{abstract}}

\section{{What was held out?}}
The \href{{https://doi.org/10.1038/s41592-022-01705-x}}{{Wessels THP-1 screen}} (GSE213957) contributes {w['cells']:,} cells, {w['singles']} singles and {w['pairs']} pairs. The \href{{https://doi.org/10.1038/s41587-020-0470-y}}{{Replogle K562 screen}} (GSM4367984) contributes {r['cells']:,} cells, {r['singles']} singles and {r['pairs']} pairs. Pairs and component singles require at least 20 cells each. Average log-transformed counts per 10,000 within condition. Rank the 1,000 readouts using controls and singles.

Within each screen, hold out whole pairs in five folds, using the next fold for validation. Each of {e['n']} pairs contributes once to mean squared L2. All singles and controls enter training. Lower losses are better within each screen. Exposure during pretraining is unknown.

\section{{Static scGPT features}}
A calibrated additive predictor fits a common slope and a gene-specific offset on training doubles. A ridge regression predicts the remaining errors from summed single effects. A second fit allows symmetric products of \href{{https://doi.org/10.1038/s41592-024-02201-0}}{{scGPT}} gene vectors, choosing the penalty and product weight by validation. Zero weight is allowed. Only the static gene encoder is used.

\textbf{{Primary partitions.}} Adding the product moves THP-1 loss from {w['baseline']:.4f} to {w['extra']:.4f} and K562 from {r['baseline']:.4f} to {r['extra']:.4f}. Of 99 gene reassignments, {w['shuffled']} and {r['shuffled']} respectively gave results at least as good. The small gain on the earlier Norman task did not repeat here.

\textbf{{Partition sensitivity.}} Across 20 additional five-fold assignments, K562 improves in {r['stability']['n_improved']} and THP-1 in {w['stability']['n_improved']} (Fig.~\ref{{fig:transfer}}A). Mean K562 loss changes from {r['stability']['measured']:.4f} to {r['stability']['mixed']:.4f}, a {100*r['stability']['mean_gain']/r['stability']['measured']:.2f}\% reduction. Mean THP-1 loss changes from {w['stability']['measured']:.4f} to {w['stability']['mixed']:.4f}. Each shuffle stayed fixed across all partitions. Of 99 shuffles, {r['stability']['permuted']['n_as_good_or_better']} in K562 and {w['stability']['permuted']['n_as_good_or_better']} in THP-1 matched the actual assignment or did better. These exploratory checks reuse pairs.

\begin{{center}}
\captionof{{table}}{{Full-response regression on measured singles alone, with an added scGPT product, or with a product of measured effects. Mean rows average 20 additional partitions.}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrr@{{}}}}
\toprule
Screen & Alone & +scGPT & +Measured \\
\midrule
{direct}
\bottomrule
\end{{tabular}}}}
\end{{center}}

\textbf{{Predicting the full response.}} The direct regression gains from measured products in every additional THP-1 partition (Fig.~\ref{{fig:transfer}}B). K562 improves in {r['alternative']['measured']['n_improved']} of 20.

\section{{Frozen Geneformer pilot}}
For each screen, order 150 sampled controls by sequence length. Select the sixth of each group of ten. Delete any target tokens present and average final classification-token states over the 15 controls. Both frozen 12-layer encoders use up to 4,096 tokens per cell, one pretrained (P) and one randomly initialized (R).

\begin{{center}}
\captionof{{table}}{{Fixed sets ridge penalty one. Recombined changes only the pair query. Tuned selects the penalty by validation. Residual adds the calibrated baseline. Blend combines residual fits with predictions from measured effects.}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrrr@{{}}}}
\toprule
& \multicolumn{{2}}{{c}}{{THP-1}} & \multicolumn{{2}}{{c}}{{K562}} \\
\cmidrule(lr){{2-3}}\cmidrule(lr){{4-5}}
Regression & P & R & P & R \\
\midrule
{trial}
\bottomrule
\end{{tabular}}}}
\end{{center}}

\clearpage
\twocolumn[{{
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F10_external_validation.pdf}}
\captionof{{figure}}{{\textbf{{[OBSERVED DATA]}} Each dot in A and B represents a partition of the same pairs. Horizontal jitter separates points. Diamonds denote the original test partitions. Positive values indicate a gain over the corresponding measured baseline. (A) Static gene products added to residual regression. (B) Measured products added to direct regression. (C) The compact network uses two objectives during training. Positive bars indicate higher squared test error when target identities are hidden.}}
\label{{fig:transfer}}
\par\vspace{{10pt}}
}}]
\textbf{{Interpretation of the pilot.}} Fixed regularization favored pretraining on both screens. Validation tuning reversed the ranking in K562. Recombination slightly increased both pretrained losses, unlike its large gain in archived Norman predictions. The archived pipeline promotes target tokens after classifier training. Cell type, query design and training all differ.

\section{{Training loss and target visibility}}
A separate experiment transfers the Norman training settings to \href{{https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE90063}}{{Dixit mouse dendritic cells}} at 0 and 3 hours and the \href{{https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406677}}{{Adamson interaction panel}}. Both studies appeared in earlier analyses. Keep at least 40 cells per condition. Controls select the 1,000 output genes. Hold out pairs in five folds for Dixit and one at a time for Adamson. Triples are excluded.

Train a network with 32 hidden units from scratch for 15 epochs. Within each fold and seed the four fits share starting weights, cell order and output supervision. Either reveal all target indicators or sample 1,536 of 19,264 virtual gene positions per batch. Only {100*e['mask']['observed_double_proportions'][2]:.2f}\% of masked training examples for doubles retained both targets. All indicators are visible at test time.

\begin{{center}}
\captionof{{table}}{{Squared test error averaged over pairs and three seeds. V and M denote visible and masked training indicators. Add denotes addition of measured single effects.}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrrrrr@{{}}}}
\toprule
& & \multicolumn{{2}}{{c}}{{Squared}} & \multicolumn{{2}}{{c}}{{Fourth power}} & \\
\cmidrule(lr){{3-4}}\cmidrule(lr){{5-6}}
Panel & Pairs & V & M & V & M & Add \\
\midrule
{nets}
\bottomrule
\end{{tabular}}}}
\end{{center}}

Under squared loss, hiding labels increased error for all {e['contexts']} pair and context combinations after averaging three seeds. Fourth-power training increased error at either visibility setting. With that objective, hiding labels helped on both Dixit panels (Fig.~\ref{{fig:transfer}}C). The {e['contexts']} observations share genes and cover {e['labels']} pairs. Addition leads on the three Adamson pairs.

\section{{Background gene mapping}}
The \href{{https://zenodo.org/records/16092690}}{{archived Norman adapter}} keeps the first alias per Ensembl identifier before matching the expression table. Reconstructing that mapping leaves {e['inputs']['datasets']['norman']['mapping']['background_tokens']:,} distinct background tokens from {e['inputs']['datasets']['norman']['mapping']['unique_tokens_before_alias_filter']:,} potentially matched tokens. Of 100 targets, {e['missing']} disappear from the background. All remain available for simulated queries.

\begin{{center}}
\captionof{{table}}{{Mean archived Geneformer loss above calibrated addition and loss reduction after recombining predicted singles. Average repeated appearances within pair before grouping.}}
\resizebox{{\columnwidth}}{{!}}{{\begin{{tabular}}{{@{{}}lrrr@{{}}}}
\toprule
Missing targets & Pairs & Excess & Reduction \\
\midrule
{aliases}
\bottomrule
\end{{tabular}}}}
\end{{center}}

The largest excess occurred with both targets present. Only seven pairs fall in that group. The mapping is a property of the genes themselves. A controlled comparison restoring those genes would be necessary to measure its effect.

\section{{Training status and scope}}
The schedule matched two initializations on five splits per screen, ten epochs per fit and batches of 12. It covers {e['inputs']['datasets']['norman']['processed']['n']:,} eligible Norman cells and {e['cells']:,} external cells.

Six starts completed {t['completed_updates']} of {t['planned_updates']:,} planned updates before training stopped. None completed an epoch or produced a test score. The independent effect of pretraining under the full schedule remains unknown.
\end{{document}}
"""
    path=PAPER/"external_validation.tex"
    path.write_text(tex,encoding="utf-8")
    subprocess.run(["tectonic","--outdir",str(PAPER),str(path)],check=True)


if __name__=="__main__":
    main()
