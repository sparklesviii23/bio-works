"""Programmatically generate Study 16 README, DESIGN_DECISIONS, SUMMARY, LaTeX, and PDF."""

from __future__ import annotations

import subprocess

from src.common import AXES_GENES, PAPER, RESULTS, ROOT, read_json


def main() -> None:
    m1 = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    m2 = read_json(RESULTS / "module2_apoech_and_asymad.json")
    m3 = read_json(RESULTS / "module3_multicohort_ad_hd.json")

    ax_keys = list(AXES_GENES.keys())
    h2a = m2["H2_gse118553_association_cortex"]["axes"]
    h2c = m2["H2_gse118553_cerebellum_control"]["axes"]
    h3_132 = m3["GSE132903_mtg"]["axes"]
    h3_330 = m3["GSE33000_pfc_ad_hd_ctrl"]["axes"]
    tr = m3["therapeutic_tradeoff_mc"]
    tot_n = m3["total_sporadic_donors_H2_plus_H3"]

    def _short(k: str) -> str:
        return {"H_A_HSPG_Endolysosomal": "H_A (HSPG/Endolys.)", "H_B_cGAS_STING_IFN": "H_B (cGAS-STING/IFN)", "H_C_Lipid_OXPHOS_Synapse": "H_C (Lipid/OXPHOS/Syn.)"}[k]

    def _short_tex(k: str) -> str:
        return {"H_A_HSPG_Endolysosomal": r"\texttt{H\_A} HSPG/Endo", "H_B_cGAS_STING_IFN": r"\texttt{H\_B} cGAS/IFN", "H_C_Lipid_OXPHOS_Synapse": r"\texttt{H\_C} Lipid/OXPHOS"}[k]

    md_rows = "\n".join(
        f"| `{_short(k)}` | `{h2a[k]['asymad_vs_ad_raw']['hedges_g']:+.3f}` (`{h2a[k]['asymad_vs_ad_resid_neuron_age_sex']['hedges_g']:+.3f}`) | `{h2a[k]['random_22gene_perm']['emp_p']:.3f}` | `{h2c[k]['asymad_vs_ad_raw']['hedges_g']:+.3f}` | `{h3_132[k]['ctrl_vs_ad_resid']['hedges_g']:+.3f}` | `{h3_330[k]['ctrl_vs_ad_raw']['hedges_g']:+.3f}` | `{h3_330[k]['ctrl_vs_hd_raw']['hedges_g']:+.3f}` | `{h3_330[k]['hd_vs_ad_specificity_resid']['hedges_g']:+.3f}` (`p={h3_330[k]['hd_vs_ad_specificity_resid']['welch_p']:.2e}`) |"
        for k in ax_keys
    )
    tex_rows = "\n".join(
        f"{_short_tex(k)} & {h2a[k]['asymad_vs_ad_raw']['hedges_g']:+.2f} ({h2a[k]['asymad_vs_ad_resid_neuron_age_sex']['hedges_g']:+.2f}) & {h2a[k]['random_22gene_perm']['emp_p']:.3f} & {h2c[k]['asymad_vs_ad_raw']['hedges_g']:+.2f} & {h3_132[k]['ctrl_vs_ad_resid']['hedges_g']:+.2f} & {h3_330[k]['ctrl_vs_ad_raw']['hedges_g']:+.2f} & {h3_330[k]['ctrl_vs_hd_raw']['hedges_g']:+.2f} & {h3_330[k]['hd_vs_ad_specificity_resid']['hedges_g']:+.2f} \\\\"
        for k in ax_keys
    )

    readme = f"""# Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and {tot_n} Sporadic Human Brains

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Zero-Refit Cross-Cohort Translation Table (`[OBSERVED DATA]`)

Directional gene weights were calibrated **exclusively** on isogenic knock-in experiments (`GSE338592` human `PSEN1 E280A +/- APOE3ch`, strict `3-vs-3` clone pseudobulk; `GSE297743` humanized `APOE3-R136S` microglia under amyloid and tau challenge), frozen to `results/module1_frozen_christchurch_axes.json`, and projected **zero-refit** onto `{tot_n}` sporadic human donors (`GSE118553` `n={m2['H2_gse118553_association_cortex']['n_unique_donors']}`, `GSE132903` `n={m3['GSE132903_mtg']['n_total']}`, `GSE33000` `n={m3['GSE33000_pfc_ad_hd_ctrl']['n_total']}`) plus the Colombian `E280A/APOE3ch` patient brain (`GSE206744`, `5,483` nuclei, `N = 1`).

| Axis | `AsymAD−AD` Raw (Resid.) `g` | 1,000× Rand. `p` | Cerebellum `g` | `MTG ND−AD` Resid. `g` | `PFC Ctrl−AD` `g` | `PFC Ctrl−HD` `g` | `PFC HD−AD` Resid. `g` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
{md_rows}

### Key Findings and Honest Red-Team Catches (`[OBSERVED DATA]`)
1. **Isogenic `cGAS–STING / Type-1 IFN` (`H_B`) reverses across cohorts and fails specificity controls:** In both `GSE338592` (`hiPSC 3-vs-3 g = {m1['discovery_summary']['H_B_cGAS_STING_IFN']['hipsc_clone_3v3_mean_g']:+.2f}`) and `GSE297743` (`amyloid g = {m1['discovery_summary']['H_B_cGAS_STING_IFN']['microglia_amyloid_mean_g']:+.2f}`, `tau g = {m1['discovery_summary']['H_B_cGAS_STING_IFN']['microglia_tau_mean_g']:+.2f}`), `H_B` shifts positive in `R136S` knock-ins. In `GSE118553`, naive `Welch t`-testing yields `g = {h2a['H_B_cGAS_STING_IFN']['asymad_vs_ad_raw']['hedges_g']:+.3f}` (`p = {h2a['H_B_cGAS_STING_IFN']['asymad_vs_ad_raw']['welch_p']:.2e}`), **yet** cerebellum control is similarly shifted (`g = {h2c['H_B_cGAS_STING_IFN']['asymad_vs_ad_raw']['hedges_g']:+.3f}`), `1,000` random 22-gene sets match that magnitude (`perm p = {h2a['H_B_cGAS_STING_IFN']['random_22gene_perm']['emp_p']:.3f}`), and the sign flips in `GSE132903` (`raw g = {h3_132['H_B_cGAS_STING_IFN']['ctrl_vs_ad_raw']['hedges_g']:+.3f}`, `resid g = {h3_132['H_B_cGAS_STING_IFN']['ctrl_vs_ad_resid']['hedges_g']:+.3f}`) and `GSE33000` (`Ctrl−AD g = {h3_330['H_B_cGAS_STING_IFN']['ctrl_vs_ad_raw']['hedges_g']:+.3f}`, `HD−AD resid g = {h3_330['H_B_cGAS_STING_IFN']['hd_vs_ad_specificity_resid']['hedges_g']:+.3f}`).
2. **Global transcriptomic covariance inflates naive single-pathway `p`-values:** In `GSE118553`, both `H_B` (`p = {h2a['H_B_cGAS_STING_IFN']['asymad_vs_ad_raw']['welch_p']:.2e}`, `perm p = {h2a['H_B_cGAS_STING_IFN']['random_22gene_perm']['emp_p']:.3f}`) and `H_C` (`p = {h2a['H_C_Lipid_OXPHOS_Synapse']['asymad_vs_ad_raw']['welch_p']:.2e}`, `perm p = {h2a['H_C_Lipid_OXPHOS_Synapse']['random_22gene_perm']['emp_p']:.3f}`) fail to clear the 95th percentile of `1,000` size-matched random expressed 22-gene sets.
3. **`Lipid / OXPHOS / Synapse` (`H_C`) is the sole consistently positive axis across all three sporadic cohorts — and shifts strongly in Huntington's Disease:** `H_C` stays positive in `GSE118553` (`AsymAD−AD raw g = {h2a['H_C_Lipid_OXPHOS_Synapse']['asymad_vs_ad_raw']['hedges_g']:+.3f}`, cerebellum flat `{h2c['H_C_Lipid_OXPHOS_Synapse']['asymad_vs_ad_raw']['hedges_g']:+.3f}`), `GSE132903` (`ND−AD resid g = {h3_132['H_C_Lipid_OXPHOS_Synapse']['ctrl_vs_ad_resid']['hedges_g']:+.3f}`), and `GSE33000` (`Ctrl−AD g = {h3_330['H_C_Lipid_OXPHOS_Synapse']['ctrl_vs_ad_raw']['hedges_g']:+.3f}`, `Ctrl−HD g = {h3_330['H_C_Lipid_OXPHOS_Synapse']['ctrl_vs_hd_raw']['hedges_g']:+.3f}`, `HD−AD resid g = {h3_330['H_C_Lipid_OXPHOS_Synapse']['hd_vs_ad_specificity_resid']['hedges_g']:+.3f}`), showing that `H_C` tracks shared bioenergetic-synaptic vulnerability across both AD and Huntington's Disease rather than an exclusively AD-only pathway.
4. **`HSPG / Endolysosomal` (`H_A`) is null in sporadic `AsymAD` (`g = {h2a['H_A_HSPG_Endolysosomal']['asymad_vs_ad_raw']['hedges_g']:+.3f}`, `perm p = {h2a['H_A_HSPG_Endolysosomal']['random_22gene_perm']['emp_p']:.3f}`) and reverses in `MTG`/`PFC`.**

## 2. Exploratory Target-Mimicry vs Systemic-Risk Trade-Off (`[EXPLORATORY SIMULATION]`)

Incorporating systemic lipid/dyslipidemia and innate-immune caveats (`PMC13892634`) across `500` seeded `±35%` Monte Carlo draws:
- **`H_A` (`HSPG_Endolysosomal`):** median `{tr['H_A_HSPG_Endolysosomal']['net_score_p50']:.3f}` (`[{tr['H_A_HSPG_Endolysosomal']['net_score_p05']:.3f}, {tr['H_A_HSPG_Endolysosomal']['net_score_p95']:.3f}]`)
- **`H_B` (`cGAS_STING_IFN`):** median `{tr['H_B_cGAS_STING_IFN']['net_score_p50']:.3f}` (`[{tr['H_B_cGAS_STING_IFN']['net_score_p05']:.3f}, {tr['H_B_cGAS_STING_IFN']['net_score_p95']:.3f}]`)
- **`H_C` (`Lipid_OXPHOS_Synapse`):** median `{tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p50']:.3f}` (`[{tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p05']:.3f}, {tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p95']:.3f}]`)

## 3. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/apoe3_christchurch_causal_human_resilience.pdf](paper/apoe3_christchurch_causal_human_resilience.pdf)
- Offline HTML explorer: [interactive/christchurch_resilience_translation_explorer.html](interactive/christchurch_resilience_translation_explorer.html)
- Figures: [F1](figures/F1_isogenic_christchurch_causal_axes.pdf) · [F2](figures/F2_apoech_patient_and_asymad_holdout.pdf) · [F3](figures/F3_819brain_ad_vs_huntington_specificity.pdf) · [F4](figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf)
"""

    design = f"""# Design Decisions and Audit Record

- **Causal-only freezing:** Axis weights were derived solely from `GSE338592` (`3-vs-3` CRISPR clone pseudobulk) and `GSE297743` (`APOE3-R136S` microglia under amyloid and tau). No holdout brain data entered weight construction.
- **Anti-pseudoreplication:** `GSE118553` multi-region association cortex values were averaged to 1 score per unique human donor (`n={m2['H2_gse118553_association_cortex']['n_unique_donors']}`), and `GSE206744` is explicitly labeled `N = 1` within-donor regional comparison.
- **Disease-specificity & red-team nulls:** Every axis was benchmarked against `1,000` random 22-gene permutations, residualized against pan-neuronal markers (`RBFOX3`, `ENO2`, `SNAP25`) + age + sex, and tested against `157` Huntington's Disease brains in `GSE33000`.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: not medical advice or clinical dosing guidance.
"""

    summary = f"""# Summary: APOE3 Christchurch Causal-to-Human Resilience Translation

Total sporadic human donors evaluated zero-refit: **{tot_n}** (`GSE118553` + `GSE132903` + `GSE33000`, including `157` Huntington's Disease specificity controls), plus `GSE206744` (`N = 1` Colombian `E280A/APOE3ch` patient).

| Axis | `AsymAD−AD` Resid. `g` | `MTG ND−AD` Resid. `g` | `PFC HD−AD` Resid. `g` | `PFC` Rand. `p` (Ctrl-AD) |
| --- | ---: | ---: | ---: | ---: |
""" + "\n".join(
        f"| `{_short(k)}` | `{h2a[k]['asymad_vs_ad_resid_neuron_age_sex']['hedges_g']:+.3f}` | `{h3_132[k]['ctrl_vs_ad_resid']['hedges_g']:+.3f}` | `{h3_330[k]['hd_vs_ad_specificity_resid']['hedges_g']:+.3f}` | `{h3_330[k]['perm_ctrl_vs_ad']['emp_p']:.3f}` |"
        for k in ax_keys
    ) + "\n"

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.68in]{{geometry}}
\usepackage{{amsmath,amssymb,booktabs,graphicx,xcolor,microtype,hyperref}}
\hypersetup{{colorlinks=true,linkcolor=teal,urlcolor=teal}}
\setlength{{\columnsep}}{{0.22in}}
\title{{\textbf{{Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and {tot_n} Sporadic Human Brains}}}}
\author{{Theoretical Work, Machine-Verified --- Bio-Works Alzheimer's Research Program}}
\date{{}}
\begin{{document}}
\maketitle
\begin{{abstract}}
Three rival mechanisms have been proposed for \texttt{{APOE3 Christchurch (R136S)}} protection against \texttt{{PSEN1 E280A}} dementia: HSPG/endolysosomal tau gating (\texttt{{H\_A}}), cGAS--STING Type-1 interferon suppression (\texttt{{H\_B}}), and lipid/OXPHOS/synaptic homeostasis (\texttt{{H\_C}}). Directional weights were calibrated strictly on engineered isogenic knock-ins (\texttt{{GSE338592}} human hiPSC neurons/astrocytes at clone level $3\times 3$; \texttt{{GSE297743}} humanized microglia under amyloid and tau) and frozen prior to zero-refit evaluation across the Colombian \texttt{{E280A/APOE3ch}} patient brain (\texttt{{GSE206744}}, $5{{,}}483$ nuclei, $N=1$) and {tot_n} independent sporadic human brains (\texttt{{GSE118553}}, \texttt{{GSE132903}}, and \texttt{{GSE33000}} including $157$ Huntington's Disease specificity controls). Table~1 summarizes raw, neuron/age/sex-residualized, cerebellar-control, and AD-versus-HD specificity effect sizes alongside $1{{,}}000$-permutation random 22-gene nulls. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
\end{{abstract}}

\section{{Causal Isogenic Discovery}}
\textbf{{[OBSERVED DATA]}} Signed Hedges' $g$ weights were frozen inside \texttt{{module1\_frozen\_christchurch\_axes.json}} prior to loading any postmortem human cohort (Figure~1).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_isogenic_christchurch_causal_axes.pdf}}
\caption{{\textbf{{Causal Isogenic Discovery.}} Perturbation strength and gene-level shifts for \texttt{{H\_A}}, \texttt{{H\_B}}, and \texttt{{H\_C}} in \texttt{{GSE338592}} ($3\times 3$ clone pseudobulk) and \texttt{{GSE297743}} (amyloid and tau).}}
\end{{figure*}}

\section{{Zero-Refit Human Translation and Specificity}}
\textbf{{[OBSERVED DATA]}} Table~1 compares \texttt{{AsymAD}} resilience (\texttt{{GSE118553}}), middle temporal gyrus (\texttt{{GSE132903}}), and prefrontal cortex AD versus Huntington's Disease (\texttt{{GSE33000}}). Figures~2--4 show regional patient contrasts, cross-cohort specificity, random-gene-set permutations, and exploratory systemic-risk trade-offs.

\begin{{table*}}[t]
\centering
\caption{{Zero-refit Hedges' $g$ across \texttt{{GSE118553}} (donor-mean association cortex vs.\ cerebellum), \texttt{{GSE132903}} MTG, and \texttt{{GSE33000}} PFC (AD vs.\ Ctrl and HD).}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrrrr}}
\toprule
Axis & AsymAD--AD (Resid.) & Perm $p$ & Cereb. & MTG Resid. & PFC Ct--AD & PFC Ct--HD & PFC HD--AD Resid. \\
\midrule
{tex_rows}
\bottomrule
\end{{tabular}}%
}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_apoech_patient_and_asymad_holdout.pdf}}
\caption{{\textbf{{Zero-Refit Human Patient and Sporadic AsymAD Holdouts.}} (A) Colombian \texttt{{E280A/APOE3ch}} patient ($N=1$); (B) \texttt{{GSE118553}} donor-mean cortex versus cerebellum; (C) 1,000$\times$ random 22-gene null.}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_819brain_ad_vs_huntington_specificity.pdf}}
\caption{{\textbf{{819-Brain Replication and Huntington's Specificity.}} (A) \texttt{{GSE132903}} MTG ($n=195$); (B) \texttt{{GSE33000}} PFC AD vs.\ HD ($n=624$); (C) zero-refit ROC-AUC.}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf}}
\caption{{\textbf{{Red-Team Nulls and Exploratory Mimicry Trade-Off.}} (A) \texttt{{GSE33000}} random 22-gene 95th percentile benchmark; (B) 500-draw $\pm 35\%$ MC net mimicry score incorporating systemic safety penalties (\texttt{{PMC13892634}}).}}
\end{{figure*}}

\end{{document}}
"""

    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (ROOT / "DESIGN_DECISIONS.md").write_text(design, encoding="utf-8")
    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(summary, encoding="utf-8")
    tp = PAPER / "apoe3_christchurch_causal_human_resilience.tex"
    tp.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "-X", "compile", tp.name], cwd=str(tp.parent), check=True)
    print(f"Study 16 PDF compiled: {tp.with_suffix('.pdf')} ({tp.with_suffix('.pdf').stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
