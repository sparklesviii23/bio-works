"""Generate README.md and LaTeX manuscript programmatically from results/*.json, then compile PDF."""

from __future__ import annotations

import subprocess
from pathlib import Path

from src.common import PAPER, RESULTS, ROOT, read_json


def _p_fmt(p: float) -> str:
    if p < 1e-3:
        return f"{p:.2e}"
    return f"{p:.3f}"


def main() -> None:
    aud = read_json(RESULTS / "input_audit.json")
    m1 = read_json(RESULTS / "module1_frozen_tardbp_regulon.json")
    m2 = read_json(RESULTS / "module2_multicohort_ad_hd.json")
    m3 = read_json(RESULTS / "module3_csf_and_trial_ceiling.json")

    dedup = m2["deduplicated_pool_S_core_depleted"]
    c33 = m2["cohorts"]["GSE33000"]
    c125 = m2["cohorts"]["GSE125583"]
    c132 = m2["cohorts"]["GSE132903"]
    c95 = m2["cohorts"]["GSE95587"]
    b_core = m2["banner_technical_reproducibility"][0]
    b_ret = m2["banner_technical_reproducibility"][1]
    pc_core = m1["positive_control_gse126542_facs_nuclei"]["S_core"]
    pc_dep = m1["positive_control_gse126542_facs_nuclei"]["S_core_depleted"]
    pc_ret = m1["positive_control_gse126542_facs_nuclei"]["S_retromer_triad"]
    pmc_ret = m1["positive_control_pmc12768243_ftld_retromer"]
    fg = m1["positive_control_gse126542_gene_deltas"]
    pg = m1["per_gene_meta"]
    dd = m3["direct_tdp43_retromer_csf_detectability"]
    rep1 = m3["pmc13071172_replication_1"]
    adni = m3["pmc13846432_adni"]
    adni_g = adni["by_gene"]
    tc = m3["trial_ceiling_model"]
    sc = tc["scenarios"]
    rin_pmi = c95["scores"]["S_core_depleted"]["ad_vs_ctrl_resid_plus_rin_pmi"]
    br125 = c125["braak_trajectory_S_core_depleted"]
    br95 = c95["braak_trajectory_S_core_depleted"]

    s33 = c33["scores"]["S_core_depleted"]
    s125 = c125["scores"]["S_core_depleted"]
    s132 = c132["scores"]["S_core_depleted"]
    s95 = c95["scores"]["S_core_depleted"]
    p33 = c33["permutations_S_core_depleted"]
    p125 = c125["permutations_S_core_depleted"]
    p132 = c132["permutations_S_core_depleted"]
    p95 = c95["permutations_S_core_depleted"]

    # ---------------- README.md ----------------
    readme = f"""# Bulk-Transcriptomic Identifiability of Neuronal TDP-43 (LATE) and Retromer (VPS35/VPS29) Arrest Across {aud['total_brain_profiles']:,} Human Cortical Profiles ({aud['unique_human_donors']:,} Unique Donors) and Living CSF Mass-Spectrometry Proxies

**Verification Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** This study performs theoretical modeling and public-data reanalysis. No output constitutes medical advice, diagnostic guidance, or clinical dosing recommendations.

## Bottom-Line Findings

1. **`[OBSERVED DATA]` Causal human-neuron `TARDBP` depletion anchors concordantly reproduce postmortem nuclear loss at single-target and sorted-nuclei resolution:** Across three independent human neuron knockdown datasets (`GSE252892`, `GSE121569`, `GSE122069`), `TARDBP` depletion reduces `RANBP1` (`meta g = {pg['RANBP1']['meta_g_kd_minus_ctrl']:+.2f}`), `UNC13B` (`{pg['UNC13B']['meta_g_kd_minus_ctrl']:+.2f}`), `STMN2` (`{pg['STMN2']['meta_g_kd_minus_ctrl']:+.2f}`), `SORT1` (`{pg['SORT1']['meta_g_kd_minus_ctrl']:+.2f}`), `PFKP` (`{pg['PFKP']['meta_g_kd_minus_ctrl']:+.2f}`), `ELAVL3` (`{pg['ELAVL3']['meta_g_kd_minus_ctrl']:+.2f}`), and `UNC13A` (`{pg['UNC13A']['meta_g_kd_minus_ctrl']:+.2f}`). In paired FACS-sorted human postmortem `NeuN+/TDP-43-negative` vs `NeuN+/TDP-43-positive` cortical neuronal nuclei (`GSE126542`, `n = {pc_core['n_paired_donors']}` complete donor pairs in the NCBI GRCh38.p13 TPM table), the frozen `S_core` signature scores higher in `{pc_core['n_correct_direction']}/{pc_core['n_paired_donors']}` TDP-43-negative nuclear fractions (paired `p = {_p_fmt(pc_core['paired_p'])}`, `AUC = {pc_core['auc']:.2f}`), driven strongly by `STMN2` (`log2 delta = {fg['STMN2']['mean_log2_neg_minus_pos']:+.3f}`, `p = {_p_fmt(fg['STMN2']['paired_p'])}`). By contrast, total nuclear mRNA of `VPS35` (`{fg['VPS35']['mean_log2_neg_minus_pos']:+.3f}`, `p = {_p_fmt(fg['VPS35']['paired_p'])}`), `VPS29` (`{fg['VPS29']['mean_log2_neg_minus_pos']:+.3f}`, `p = {_p_fmt(fg['VPS29']['paired_p'])}`), and `VPS26B` (`{fg['VPS26B']['mean_log2_neg_minus_pos']:+.3f}`, `p = {_p_fmt(fg['VPS26B']['paired_p'])}`) shows no net drop, whereas direct postmortem FTLD-TDP source data (`PMC12768243`) confirm `VPS35` alternative polyadenylation (APA) tracks `STMN2-CE` (`r = {pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_r']:+.3f}`, `p = {_p_fmt(pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_p'])}`) and `VPS35` protein strongly co-depletes with `VPS29` protein (`r = {pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_r']:+.3f}`, `p = {_p_fmt(pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_p'])}`).

2. **`[OBSERVED DATA]` Bulk-brain gene-level RNA-seq fails to isolate the expected 25-40% AD TDP-43/retromer arrest stratum once neuronal loss is controlled (negative test):** Unadjusted `S_core_depleted` appears strongly elevated in AD across all four independent human cortical cohorts (`GSE33000 g = {s33['ad_vs_ctrl_raw']['hedges_g']:+.2f}`, `GSE125583 g = {s125['ad_vs_ctrl_raw']['hedges_g']:+.2f}`, `GSE132903 g = {s132['ad_vs_ctrl_raw']['hedges_g']:+.2f}`, `GSE95587 g = {s95['ad_vs_ctrl_raw']['hedges_g']:+.2f}`). After OLS residualization against pan-neuronal/pan-synaptic markers (`RBFOX3`, `ENO2`, `MAP2`, `SNAP25`, `SYP`), age, and sex, the effect collapses in `GSE33000` PFC (`g = {s33['ad_vs_ctrl_resid']['hedges_g']:+.2f}`, `p = {_p_fmt(s33['ad_vs_ctrl_resid']['welch_p'])}`, random-bg `p = {p33['random_bg_perm']['emp_p']:.3f}`, neuron-enriched-bg `p = {p33['neuron_enriched_bg_perm']['emp_p']:.3f}`) — where `157` Huntington's disease (HD) negative-control brains score substantially higher (`HD resid g = {s33['hd_vs_ctrl_resid']['hedges_g']:+.2f}`, `{s33['hd_frac_gt_ctrl_p95']*100:.1f}% > Ctrl p95`) — and **inverts sign** in `GSE125583` FG (`g = {s125['ad_vs_ctrl_resid']['hedges_g']:+.2f}`), `GSE132903` MTG (`g = {s132['ad_vs_ctrl_resid']['hedges_g']:+.2f}`), and `GSE95587` FG (`g = {s95['ad_vs_ctrl_resid']['hedges_g']:+.2f}`; `g = {rin_pmi['hedges_g']:+.2f}` after adding `RIN` and `PMI`). Across `{dedup['n_ad_unique']}` strictly deduplicated AD donors (excluding `{m2['banner_shared_caseids']}` Banner Brain Bank `caseid` duplicates shared by `GSE125583` and `GSE95587`), only **`{dedup['n_ad_gt_ctrl_p95']}/{dedup['n_ad_unique']}` (`{dedup['ad_frac_gt_ctrl_p95']*100:.1f}%`, Wilson 95% CI `[{dedup['ad_frac_gt_ctrl_p95_wilson95'][0]*100:.1f}%, {dedup['ad_frac_gt_ctrl_p95_wilson95'][1]*100:.1f}%]`, excess `{dedup['excess_above_ctrl_p95']*100:+.1f}%` above the 5% control baseline)** exceed `Ctrl p95`. Cross-study technical reproducibility on the `{b_core['n_shared']}` paired Banner donors drops from `r_raw = {b_core['pearson_r_raw']:+.3f}` to `r_resid = {b_core['pearson_r_resid']:+.3f}` with binary high-arrest agreement `kappa = {b_core['cohens_kappa_p95']:+.3f}` (`S_retromer_triad kappa = {b_ret['cohens_kappa_p95']:+.3f}`). Mixture modeling rejects discrete bimodality in all three temporal/fusiform AD cohorts (`Delta BIC = {s125['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}`, `{s132['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}`, `{s95['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}`), while `GSE33000` PFC shows modest skewness/tail separation (`Delta BIC = {s33['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}`).

3. **`[OBSERVED DATA]` Living human CSF mass spectrometry (`PMC13071172` and `PMC13846432`, `n = {adni['cohort_n_total']:,}` ADNI) cannot directly measure `VPS35`/`STMN2`/`UNC13A` arrest and reveals a two-stage synaptic/injury split:** Direct intracellular TDP-43/retromer effectors are absent or near-undetectable in untargeted CSF MS (`VPS35` `{dd['VPS35']['PMC13071172_disc_pct']:.1f}%/{dd['VPS35']['PMC13071172_rep1_pct']:.2f}%/{dd['VPS35']['PMC13071172_rep2_pct']:.1f}%`; `STMN2` `{dd['STMN2']['PMC13071172_disc_pct']:.1f}%/{dd['STMN2']['PMC13071172_rep1_pct']:.1f}%/{dd['STMN2']['PMC13071172_rep2_pct']:.2f}%`; `VPS26B`, `UNC13A`, `TARDBP` `0.0%` across all three `PMC13071172` cohorts; `VPS29` present in ADNI TMT-MS but flat in symptomatic AD, `std coef = {adni_g['VPS29']['sym_ad_vs_atneg_std_coef']:+.3f}`, `p = {_p_fmt(adni_g['VPS29']['sym_ad_vs_atneg_p'])}`). Secreted synaptic-vesicle markers (`NPTX2`, `VGF`, `SCG2`, `CHGB`) decline across *all* dementias in `PMC13071172` Replication 1 (deepest in DLB: `NPTX2 z = {rep1['NPTX2']['contrasts']['DLB_vs_SCD']['z']:+.2f}`, `VGF z = {rep1['VGF']['contrasts']['DLB_vs_SCD']['z']:+.2f}`), whereas endolysosomal/retromer-cargo and myeloid proteins separate FTD below AD (`SPP1 z = {rep1['SPP1']['contrasts']['FTD_vs_AD']['z']:+.2f}`, `LAMP2 z = {rep1['LAMP2']['contrasts']['FTD_vs_AD']['z']:+.2f}`, `SORT1 z = {rep1['SORT1']['contrasts']['FTD_vs_AD']['z']:+.2f}`, `CTSL z = {rep1['CTSL']['contrasts']['FTD_vs_AD']['z']:+.2f}`). In ADNI TMT-MS (`n = {adni['cohort_n_total']:,}`), neuronal injury/shedding proteins already surge in asymptomatic AD (`YWHAG {adni_g['YWHAG']['asym_ad_vs_atneg_std_coef']:+.3f}`, `GAP43 {adni_g['GAP43']['asym_ad_vs_atneg_std_coef']:+.3f}`, `MAPT {adni_g['MAPT']['asym_ad_vs_atneg_std_coef']:+.3f}`) while `NPTX2` (`{adni_g['NPTX2']['asym_ad_vs_atneg_std_coef']:+.3f}`) and `VGF` (`{adni_g['VGF']['asym_ad_vs_atneg_std_coef']:+.3f}`) remain flat until symptomatic decline (`NPTX2 {adni_g['NPTX2']['sym_ad_vs_atneg_std_coef']:+.3f}`, `VGF {adni_g['VGF']['sym_ad_vs_atneg_std_coef']:+.3f}`).

4. **`[CONDITIONAL MATH]` + `[EXPLORATORY SIMULATION]` Non-circular Phase 3 efficacy ceiling bounds:** Under the algebraic identity `E_obs = rho_pure * [1 - pi_TDP * (1 - alpha_res)]` (500-draw `+/-35%` MC around nominal priors `rho_pure = 0.45`, `alpha_res = 0.15`, zero calibration to trial outcomes), the bulk-RNA-detected bound (`pi = {sc['bulk_rna_excess_bound']['pi_tdp']*100:.1f}%–{sc['bulk_rna_raw_p95_bound']['pi_tdp']*100:.1f}%`) yields median observed slowing `{sc['bulk_rna_raw_p95_bound']['unscreened_eff_p05_p50_p95'][1]*100:.1f}%–{sc['bulk_rna_excess_bound']['unscreened_eff_p05_p50_p95'][1]*100:.1f}%`, whereas neuropathological LATE-NC prevalence (`25%–40%`) compresses median slowing to `{sc['late_neuropath_upper_40pct']['unscreened_eff_p05_p50_p95'][1]*100:.1f}%–{sc['late_neuropath_lower_25pct']['unscreened_eff_p05_p50_p95'][1]*100:.1f}%` (5th-95th MC `[{sc['late_neuropath_upper_40pct']['unscreened_eff_p05_p50_p95'][0]*100:.1f}%, {sc['late_neuropath_lower_25pct']['unscreened_eff_p05_p50_p95'][2]*100:.1f}%]`). Screening out the TDP-43-arrested stratum with a future cryptic-peptide assay (`Se = 0.75`, `Sp = 0.85`) yields modeled sample-size ratios of `{sc['late_neuropath_upper_40pct']['sample_size_ratio_p05_p50_p95'][1]:.2f}x–{sc['late_neuropath_lower_25pct']['sample_size_ratio_p05_p50_p95'][1]:.2f}x`.

## Quantitative Cohort Summary (`[OBSERVED DATA]`, Frozen `S_core_depleted`)

| Cohort (Region) | AD / HD / Ctrl | Raw `g` (AD-Ctrl) | Resid `g` (AD-Ctrl) | Welch `p` | Random-bg `p` | Neuron-bg `p` | AD `> Ctrl p95` | GMM `Delta BIC` | HD Resid `g` (`> p95`) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `GSE33000` (PFC) | {c33['counts']['AD']} / {c33['counts']['HD']} / {c33['counts']['Ctrl']} | {s33['ad_vs_ctrl_raw']['hedges_g']:+.2f} | {s33['ad_vs_ctrl_resid']['hedges_g']:+.2f} | {_p_fmt(s33['ad_vs_ctrl_resid']['welch_p'])} | {p33['random_bg_perm']['emp_p']:.3f} | {p33['neuron_enriched_bg_perm']['emp_p']:.3f} | {s33['ad_frac_gt_ctrl_p95']*100:.1f}% | {s33['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} | {s33['hd_vs_ctrl_resid']['hedges_g']:+.2f} ({s33['hd_frac_gt_ctrl_p95']*100:.1f}%) |
| `GSE125583` (FG) | {c125['counts']['AD']} / 0 / {c125['counts']['Ctrl']} | {s125['ad_vs_ctrl_raw']['hedges_g']:+.2f} | {s125['ad_vs_ctrl_resid']['hedges_g']:+.2f} | {_p_fmt(s125['ad_vs_ctrl_resid']['welch_p'])} | {p125['random_bg_perm']['emp_p']:.3f} | {p125['neuron_enriched_bg_perm']['emp_p']:.3f} | {s125['ad_frac_gt_ctrl_p95']*100:.1f}% | {s125['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} | — |
| `GSE132903` (MTG) | {c132['counts']['AD']} / 0 / {c132['counts']['Ctrl']} | {s132['ad_vs_ctrl_raw']['hedges_g']:+.2f} | {s132['ad_vs_ctrl_resid']['hedges_g']:+.2f} | {_p_fmt(s132['ad_vs_ctrl_resid']['welch_p'])} | {p132['random_bg_perm']['emp_p']:.3f} | {p132['neuron_enriched_bg_perm']['emp_p']:.3f} | {s132['ad_frac_gt_ctrl_p95']*100:.1f}% | {s132['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} | — |
| `GSE95587` (FG) | {c95['counts']['AD']} / 0 / {c95['counts']['Ctrl']} | {s95['ad_vs_ctrl_raw']['hedges_g']:+.2f} | {s95['ad_vs_ctrl_resid']['hedges_g']:+.2f} | {_p_fmt(s95['ad_vs_ctrl_resid']['welch_p'])} | {p95['random_bg_perm']['emp_p']:.3f} | {p95['neuron_enriched_bg_perm']['emp_p']:.3f} | {s95['ad_frac_gt_ctrl_p95']*100:.1f}% | {s95['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} | — |

## Key Artifacts

- Pre-registered protocol: [PROTOCOL.md](PROTOCOL.md)
- Design decisions: [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Compiled manuscript PDF: [tdp43_retromer_arrest_multicohort_csf.pdf](paper/tdp43_retromer_arrest_multicohort_csf.pdf)
- Offline interactive explorer: [explorer.html](interactive/explorer.html)
- Figures: [F1](figures/F1_causal_tardbp_regulon_and_human_positive_control.pdf), [F2](figures/F2_multicohort_ad_vs_hd_residualized.pdf), [F3](figures/F3_occult_stratum_gmm_and_retromer_coupling.pdf), [F4](figures/F4_csf_proteomics_and_trial_ceiling.pdf)
- Audit script: [audit/independent_verify.py](audit/independent_verify.py)
"""
    (ROOT / "README.md").write_text(readme, encoding="utf-8")

    # ---------------- LaTeX Manuscript ----------------
    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.62in]{{geometry}}
\usepackage{{graphicx}}
\usepackage{{booktabs}}
\usepackage{{amsmath}}
\usepackage{{amssymb}}
\usepackage{{xcolor}}
\usepackage{{hyperref}}
\usepackage{{caption}}
\captionsetup{{font=footnotesize,labelfont=bf}}
\hypersetup{{colorlinks=true,linkcolor=blue!55!black,urlcolor=blue!55!black}}

\title{{\textbf{{Bulk-Transcriptomic Identifiability of Neuronal TDP-43 (LATE) and Retromer (VPS35/VPS29) Arrest Across {aud['total_brain_profiles']:,} Human Cortical Profiles and Living CSF Proteomics}}}}
\author{{Theoretical Computational Biology Study (Public-Data Reanalysis)}}
\date{{December 2026}}

\begin{{document}}
\maketitle

\begin{{abstract}}
Nuclear TDP-43 loss (LATE-NC) triggers cryptic splicing of \textit{{STMN2}}/\textit{{UNC13A}} and alternative polyadenylation (APA) of the retromer complex (\textit{{VPS35}}/\textit{{VPS29}}), offering a plausible axonal mechanism behind partial responses in late-onset Alzheimer's disease (AD) anti-amyloid trials. This study evaluates whether a directional gene-expression signature frozen strictly on three independent human neuron \textit{{TARDBP}}-depletion datasets (\texttt{{GSE252892}}, \texttt{{GSE121569}}, \texttt{{GSE122069}}) isolates an occult AD arrest stratum across four bulk cortical cohorts ({aud['total_brain_profiles']:,} profiles; {aud['unique_human_donors']:,} unique donors after deduplicating {m2['banner_shared_caseids']} shared Banner Brain Bank donors), and audits detectability of TDP-43/retromer proxies in two 2026 human cerebrospinal fluid (CSF) mass-spectrometry cohorts (\texttt{{PMC13071172}}; \texttt{{PMC13846432}}, $n={adni['cohort_n_total']:,}$). \textbf{{[OBSERVED DATA]}} In paired human postmortem FACS-sorted \textit{{NeuN+}} neuronal nuclei (\texttt{{GSE126542}}, $n={pc_core['n_paired_donors']}$ donor pairs), the frozen \texttt{{S\_core}} signature separates TDP-43-negative nuclei in {pc_core['n_correct_direction']}/{pc_core['n_paired_donors']} donors ($p={_p_fmt(pc_core['paired_p'])}$), while \texttt{{PMC12768243}} FTLD-TDP tissue confirms \textit{{VPS35}} APA correlates with \textit{{STMN2}}-CE ($r={pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_r']:+.3f}$, $p={_p_fmt(pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_p'])}$) and \textit{{VPS35}}/\textit{{VPS29}} proteins co-deplete ($r={pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_r']:+.3f}$, $p={_p_fmt(pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_p'])}$). In bulk AD cortex, however, strong unadjusted signals ($g={s125['ad_vs_ctrl_raw']['hedges_g']:+.2f}$ to ${s33['ad_vs_ctrl_raw']['hedges_g']:+.2f}$) collapse after pan-neuronal/pan-synaptic residualization: \texttt{{GSE33000}} prefrontal cortex shrinks to $g={s33['ad_vs_ctrl_resid']['hedges_g']:+.2f}$ (below 157 Huntington's disease controls, $g={s33['hd_vs_ctrl_resid']['hedges_g']:+.2f}$), and fusiform/temporal cohorts invert sign ($g={s125['ad_vs_ctrl_resid']['hedges_g']:+.2f}$ to ${s132['ad_vs_ctrl_resid']['hedges_g']:+.2f}$), detecting only {dedup['n_ad_gt_ctrl_p95']}/{dedup['n_ad_unique']} ({dedup['ad_frac_gt_ctrl_p95']*100:.1f}\%, excess {dedup['excess_above_ctrl_p95']*100:+.1f}\% above 5\% control baseline) with poor duplicate-donor classification agreement ($\kappa={b_core['cohens_kappa_p95']:+.3f}$). Untargeted CSF mass spectrometry detects \textit{{VPS35}}/\textit{{STMN2}}/\textit{{UNC13A}} at 0.0--1.3\%, while secreted synaptic-vesicle markers (\textit{{NPTX2}}, \textit{{VGF}}) decline across AD, FTD, and DLB alike. \textbf{{[CONDITIONAL MATH]}} Non-circular partial-identification bounds map the bulk-RNA-detected fraction ({dedup['excess_above_ctrl_p95']*100:.1f}--{dedup['ad_frac_gt_ctrl_p95']*100:.1f}\%) versus neuropathological LATE-NC prevalence (25--40\%) to distinct Phase 3 efficacy ceilings, indicating that cryptic-peptide and APA-resolved assays remain essential for living patient stratification.
\end{{abstract}}

\noindent\textbf{{Verification Statement \& Scope.}} Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

\section{{Causal Human Neuron Anchor and Positive Controls}}
Three independent human neuronal \textit{{TARDBP}}-depletion datasets served strictly as causal discovery anchors with zero exposure to AD or HD brains: \texttt{{GSE252892}} (Day-7 NGN2 iNeurons, $n=3$ vs $3$), \texttt{{GSE121569}} (hESC-derived motor neurons, $n=6$ vs $6$), and \texttt{{GSE122069}} (SH-SY5Y neural cells, $n=7$ knockdown vs $3$ control). \textbf{{[OBSERVED DATA]}} All three verified strong \textit{{TARDBP}} depletion ($g={m1['tardbp_kd_qc_hedges_g']['GSE252892_g']:.2f}$, ${m1['tardbp_kd_qc_hedges_g']['GSE121569_g']:.2f}$, ${m1['tardbp_kd_qc_hedges_g']['GSE122069_g']:.2f}$). Meta-analytic depletion was led by \textit{{RANBP1}} ($g={pg['RANBP1']['meta_g_kd_minus_ctrl']:+.2f}$), \textit{{UNC13B}} (${pg['UNC13B']['meta_g_kd_minus_ctrl']:+.2f}$), \textit{{STMN2}} (${pg['STMN2']['meta_g_kd_minus_ctrl']:+.2f}$), \textit{{SORT1}} (${pg['SORT1']['meta_g_kd_minus_ctrl']:+.2f}$), \textit{{PFKP}} (${pg['PFKP']['meta_g_kd_minus_ctrl']:+.2f}$), \textit{{ELAVL3}} (${pg['ELAVL3']['meta_g_kd_minus_ctrl']:+.2f}$), and \textit{{UNC13A}} (${pg['UNC13A']['meta_g_kd_minus_ctrl']:+.2f}$). Frozen directional weights were evaluated zero-refit on paired human postmortem FACS-sorted \textit{{NeuN+}} neuronal nuclei (\texttt{{GSE126542}}, $n={pc_core['n_paired_donors']}$ complete pairs). \texttt{{S\_core}} ranked TDP-43-negative nuclei above matched TDP-43-positive nuclei in {pc_core['n_correct_direction']}/{pc_core['n_paired_donors']} donors (paired $p={_p_fmt(pc_core['paired_p'])}$, AUC $= {pc_core['auc']:.2f}$), while \texttt{{S\_core\_depleted}} showed {pc_dep['n_correct_direction']}/{pc_dep['n_paired_donors']} ($p={_p_fmt(pc_dep['paired_p'])}$) and total retromer-triad mRNA (\textit{{VPS35}}/\textit{{VPS29}}/\textit{{VPS26B}}) showed no depletion ({pc_ret['n_correct_direction']}/{pc_ret['n_paired_donors']}, $p={_p_fmt(pc_ret['paired_p'])}$). In \texttt{{PMC12768243}} postmortem FTLD-TDP tissue, \textit{{VPS35}} APA correlated positively with \textit{{STMN2}}-CE ($r={pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_r']:+.3f}$, $p={_p_fmt(pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['pearson_p'])}$, $n={pmc_ret['fig2A_vps35_apa_vs_stmn2_ce']['n']}$), and \textit{{VPS35}} protein co-depleted tightly with \textit{{VPS29}} protein ($r={pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_r']:+.3f}$, $p={_p_fmt(pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['pearson_p'])}$, $n={pmc_ret['fig3D_vps35_prot_vs_vps29_prot']['n']}$), confirming post-transcriptional APA/protein loss rather than bulk gene-level mRNA collapse (Fig.~\ref{{fig:f1}}).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_causal_tardbp_regulon_and_human_positive_control.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Causal human neuron \textit{{TARDBP}}-depletion regulon and postmortem positive controls with zero exposure to AD or HD brains. (A) Gene-level Hedges' $g$ across three independent knockdown labs (\texttt{{GSE252892}}, \texttt{{GSE121569}}, \texttt{{GSE122069}}). (B) Paired FACS-sorted human cortical neuronal nuclei (\texttt{{GSE126542}}, $n={pc_dep['n_paired_donors']}$ complete donor pairs). (C) Direct postmortem FTLD-TDP retromer protein co-loss (\texttt{{PMC12768243}}).}}
\label{{fig:f1}}
\end{{figure*}}

\section{{Blind Multi-Region Human Holdout and Negative Tests}}
Frozen weights from Module 1 were projected zero-refit onto four public cortical cohorts totaling {aud['total_brain_profiles']:,} profiles: \texttt{{GSE33000}} (PFC, $n=624$: 310 AD, 157 HD, 157 Ctrl), \texttt{{GSE125583}} (FG, $n=289$: 219 AD, 70 Ctrl), \texttt{{GSE132903}} (MTG, $n=195$: 97 AD, 98 Ctrl), and \texttt{{GSE95587}} (FG, $n=117$: 84 AD, 33 Ctrl). Programmatic audit identified exactly {m2['banner_shared_caseids']} Banner Brain Bank donor \texttt{{caseid}}s shared between \texttt{{GSE125583}} and \texttt{{GSE95587}}, yielding {aud['unique_human_donors']:,} unique donors. Every cohort was residualized by OLS against pan-neuronal/pan-synaptic markers (\textit{{RBFOX3}}, \textit{{ENO2}}, \textit{{MAP2}}, \textit{{SNAP25}}, \textit{{SYP}}), age, and sex, then benchmarked against 1,000 unrestricted background gene sets and 1,000 neuron-enriched random gene sets drawn from 400 shared genes.

\textbf{{[OBSERVED DATA]}} Table~\ref{{tab:cohorts}} summarizes the central negative test. Before residualization, every AD cohort exhibited a large apparent arrest score ($g={s125['ad_vs_ctrl_raw']['hedges_g']:+.2f}$ to ${s33['ad_vs_ctrl_raw']['hedges_g']:+.2f}$), reflecting massive pan-neuronal loss ($N_{{\text{{idx}}}}$ $g={c33['pan_neuronal_index_ad_vs_ctrl']['hedges_g']:.2f}$ in PFC, ${c132['pan_neuronal_index_ad_vs_ctrl']['hedges_g']:.2f}$ in MTG, ${c125['pan_neuronal_index_ad_vs_ctrl']['hedges_g']:.2f}$ in FG). After residualization, \texttt{{GSE33000}} AD shrank to $g={s33['ad_vs_ctrl_resid']['hedges_g']:+.2f}$ ($p={_p_fmt(s33['ad_vs_ctrl_resid']['welch_p'])}$; random-bg $p={p33['random_bg_perm']['emp_p']:.3f}$; neuron-bg $p={p33['neuron_enriched_bg_perm']['emp_p']:.3f}$), whereas the 157 HD non-AD negative-control brains scored higher ($g={s33['hd_vs_ctrl_resid']['hedges_g']:+.2f}$, {s33['hd_frac_gt_ctrl_p95']*100:.1f}\% above Ctrl p95). All three temporal/fusiform AD cohorts inverted sign ($g={s125['ad_vs_ctrl_resid']['hedges_g']:+.2f}$, ${s132['ad_vs_ctrl_resid']['hedges_g']:+.2f}$, ${s95['ad_vs_ctrl_resid']['hedges_g']:+.2f}$; \texttt{{GSE95587}} remained $g={rin_pmi['hedges_g']:+.2f}$ after adding RIN and PMI). Similarly, Braak stage correlated negatively with residualized \texttt{{S\_core\_depleted}} in both \texttt{{GSE125583}} ($\rho={br125['spearman_rho']:+.2f}$, $p={_p_fmt(br125['spearman_p'])}$) and \texttt{{GSE95587}} ($\rho={br95['spearman_rho']:+.2f}$, $p={_p_fmt(br95['spearman_p'])}$), because while \textit{{STMN2}}, \textit{{UNC13A}}, and \textit{{ACTL6B}} dipped modestly below \textit{{SNAP25}}/\textit{{SYP}} in FG, ubiquitous/stress-responsive members (\textit{{ELAVL3}}, \textit{{HDGFL2}}, \textit{{VPS35}}, \textit{{VPS29}}, \textit{{SORT1}}, \textit{{CTSD}}, \textit{{TARDBP}}) rose relatively (Fig.~\ref{{fig:f2}}).

\begin{{table*}}[t]
\centering
\caption{{Zero-refit multi-cohort holdout performance of frozen \texttt{{S\_core\_depleted}} across four human brain banks ({aud['unique_human_donors']:,} unique donors).}}
\label{{tab:cohorts}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrrrrrr}}
\toprule
Cohort (Region) & AD / HD / Ctrl & Raw $g$ & Resid $g$ & Welch $p$ & Rand-bg $p$ & Neu-bg $p$ & AD $>$ Ctrl p95 & GMM $\Delta$BIC & HD Resid $g$ ($>$p95) \\
\midrule
\texttt{{GSE33000}} (PFC) & {c33['counts']['AD']} / {c33['counts']['HD']} / {c33['counts']['Ctrl']} & {s33['ad_vs_ctrl_raw']['hedges_g']:+.2f} & {s33['ad_vs_ctrl_resid']['hedges_g']:+.2f} & {_p_fmt(s33['ad_vs_ctrl_resid']['welch_p'])} & {p33['random_bg_perm']['emp_p']:.3f} & {p33['neuron_enriched_bg_perm']['emp_p']:.3f} & {s33['ad_frac_gt_ctrl_p95']*100:.1f}\% & {s33['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} & {s33['hd_vs_ctrl_resid']['hedges_g']:+.2f} ({s33['hd_frac_gt_ctrl_p95']*100:.1f}\%) \\
\texttt{{GSE125583}} (FG) & {c125['counts']['AD']} / 0 / {c125['counts']['Ctrl']} & {s125['ad_vs_ctrl_raw']['hedges_g']:+.2f} & {s125['ad_vs_ctrl_resid']['hedges_g']:+.2f} & {_p_fmt(s125['ad_vs_ctrl_resid']['welch_p'])} & {p125['random_bg_perm']['emp_p']:.3f} & {p125['neuron_enriched_bg_perm']['emp_p']:.3f} & {s125['ad_frac_gt_ctrl_p95']*100:.1f}\% & {s125['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} & --- \\
\texttt{{GSE132903}} (MTG) & {c132['counts']['AD']} / 0 / {c132['counts']['Ctrl']} & {s132['ad_vs_ctrl_raw']['hedges_g']:+.2f} & {s132['ad_vs_ctrl_resid']['hedges_g']:+.2f} & {_p_fmt(s132['ad_vs_ctrl_resid']['welch_p'])} & {p132['random_bg_perm']['emp_p']:.3f} & {p132['neuron_enriched_bg_perm']['emp_p']:.3f} & {s132['ad_frac_gt_ctrl_p95']*100:.1f}\% & {s132['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} & --- \\
\texttt{{GSE95587}} (FG) & {c95['counts']['AD']} / 0 / {c95['counts']['Ctrl']} & {s95['ad_vs_ctrl_raw']['hedges_g']:+.2f} & {s95['ad_vs_ctrl_resid']['hedges_g']:+.2f} & {_p_fmt(s95['ad_vs_ctrl_resid']['welch_p'])} & {p95['random_bg_perm']['emp_p']:.3f} & {p95['neuron_enriched_bg_perm']['emp_p']:.3f} & {s95['ad_frac_gt_ctrl_p95']*100:.1f}\% & {s95['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f} & --- \\
\midrule
Deduplicated Pool & {dedup['n_ad_unique']} / 0 / {dedup['n_ctrl_unique']} & --- & {dedup['sample_weighted_mean_resid_g']:+.2f} & --- & --- & --- & {dedup['ad_frac_gt_ctrl_p95']*100:.1f}\% & --- & Wilson 95\% [{dedup['ad_frac_gt_ctrl_p95_wilson95'][0]*100:.1f}, {dedup['ad_frac_gt_ctrl_p95_wilson95'][1]*100:.1f}]\% \\
\bottomrule
\end{{tabular}}}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_multicohort_ad_vs_hd_residualized.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Multi-region holdout and red-team controls. (A) Raw vs pan-neuronal/age/sex-residualized \texttt{{S\_core\_depleted}} across four AD cohorts and 157 HD controls. (B) Two-tier 1,000$\times$ permutation null benchmarks. (C) Technical reproducibility on the {b_core['n_shared']} Banner donors independently profiled in \texttt{{GSE125583}} and \texttt{{GSE95587}} ($r_{{\text{{raw}}}}={b_core['pearson_r_raw']:+.2f}$ vs $r_{{\text{{resid}}}}={b_core['pearson_r_resid']:+.2f}$, $\kappa={b_core['cohens_kappa_p95']:+.2f}$).}}
\label{{fig:f2}}
\end{{figure*}}

Across the {dedup['n_ad_unique']} unique deduplicated AD donors, {dedup['n_ad_gt_ctrl_p95']}/{dedup['n_ad_unique']} ({dedup['ad_frac_gt_ctrl_p95']*100:.1f}\%, excess {dedup['excess_above_ctrl_p95']*100:+.1f}\% above the 5\% control cutoff) exceeded Ctrl p95. Comparing 1-component vs 2-component Gaussian mixture models showed no discrete bimodality in \texttt{{GSE125583}} ($\Delta\text{{BIC}}={s125['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}$), \texttt{{GSE132903}} (${s132['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}$), or \texttt{{GSE95587}} (${s95['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}$), while \texttt{{GSE33000}} exhibited modest non-normality (${s33['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}$; Fig.~\ref{{fig:f3}}). Paired technical reproducibility across the {b_core['n_shared']} shared Banner donors dropped sharply after residualization (\texttt{{S\_core\_depleted}}: $r_{{\text{{raw}}}}={b_core['pearson_r_raw']:+.3f} \to r_{{\text{{resid}}}}={b_core['pearson_r_resid']:+.3f}$, $\kappa={b_core['cohens_kappa_p95']:+.3f}$; \texttt{{S\_retromer\_triad}}: $\kappa={b_ret['cohens_kappa_p95']:+.3f}$).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_occult_stratum_gmm_and_retromer_coupling.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Residualized distribution, deduplicated prevalence, and core-retromer coupling. (A) \texttt{{GSE33000}} PFC histograms with Ctrl p95 cutoff and AD 2-vs-1 GMM $\Delta$BIC. (B) Control-anchored exceedance rates across AD cohorts, deduplicated pool, and HD negative control relative to the 25--40\% neuropathological LATE range. (C) Residualized \texttt{{S\_core\_depleted}} vs \texttt{{S\_retromer\_triad}} inside \texttt{{GSE125583}} AD donors.}}
\label{{fig:f3}}
\end{{figure*}}

\section{{Living CSF Mass Spectrometry and Trial Ceiling Bounds}}
\textbf{{[OBSERVED DATA]}} Auditing \texttt{{PMC13071172}} (Discovery, Replication 1, Replication 2) and \texttt{{PMC13846432}} ($n={adni['cohort_n_total']:,}$ ADNI TMT-MS) exposed near-total blind spots for direct TDP-43/retromer effectors: \textit{{VPS35}} (0.0--0.9\%), \textit{{STMN2}} (0.0--1.3\%), \textit{{VPS26B}} (0.0\%), \textit{{UNC13A}} (0.0\%), and \textit{{TARDBP}} (0.0\%) are absent or unquantifiable in untargeted CSF MS; \textit{{VPS29}} appears in ADNI TMT-MS but is flat in symptomatic AD (std coef $= {adni_g['VPS29']['sym_ad_vs_atneg_std_coef']:+.3f}$, $p={_p_fmt(adni_g['VPS29']['sym_ad_vs_atneg_p'])}$). Secreted synaptic-vesicle proteins decline non-specifically across AD, FTD, and DLB (\texttt{{PMC13071172}} Rep1: \textit{{NPTX2}} FTD $z={rep1['NPTX2']['contrasts']['FTD_vs_SCD']['z']:+.2f}$, AD ${rep1['NPTX2']['contrasts']['AD_vs_SCD']['z']:+.2f}$, DLB ${rep1['NPTX2']['contrasts']['DLB_vs_SCD']['z']:+.2f}$; \textit{{VGF}} DLB ${rep1['VGF']['contrasts']['DLB_vs_SCD']['z']:+.2f}$). Endolysosomal and myeloid markers shift lower in FTD relative to AD (\textit{{SPP1}} $z={rep1['SPP1']['contrasts']['FTD_vs_AD']['z']:+.2f}$, \textit{{LAMP2}} ${rep1['LAMP2']['contrasts']['FTD_vs_AD']['z']:+.2f}$, \textit{{SORT1}} ${rep1['SORT1']['contrasts']['FTD_vs_AD']['z']:+.2f}$, \textit{{CTSL}} ${rep1['CTSL']['contrasts']['FTD_vs_AD']['z']:+.2f}$). In ADNI ($n={adni['cohort_n_total']:,}$), injury/shedding proteins surge early in asymptomatic AD (\textit{{YWHAG}} ${adni_g['YWHAG']['asym_ad_vs_atneg_std_coef']:+.3f}$, \textit{{GAP43}} ${adni_g['GAP43']['asym_ad_vs_atneg_std_coef']:+.3f}$, \textit{{MAPT}} ${adni_g['MAPT']['asym_ad_vs_atneg_std_coef']:+.3f}$), whereas dense-core/synaptic secretion declines predominantly at symptomatic stages (\textit{{NPTX2}} ${adni_g['NPTX2']['asym_ad_vs_atneg_std_coef']:+.3f} \to {adni_g['NPTX2']['sym_ad_vs_atneg_std_coef']:+.3f}$; \textit{{VGF}} ${adni_g['VGF']['asym_ad_vs_atneg_std_coef']:+.3f} \to {adni_g['VGF']['sym_ad_vs_atneg_std_coef']:+.3f}$; Fig.~\ref{{fig:f4}}).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F4_csf_proteomics_and_trial_ceiling.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} + \textbf{{[CONDITIONAL MATH]}} Living human CSF MS proxies and non-circular Phase 3 efficacy ceiling. (A) \texttt{{PMC13071172}} Replication 1 standardized differences vs SCD. (B) \texttt{{PMC13846432}} ADNI ($n={adni['cohort_n_total']:,}$) TMT-MS divergence between asymptomatic and symptomatic AD. (C) 500-draw $\pm35\%$ Monte Carlo ceiling curve under $E_{{\text{{obs}}}} = \rho_{{\text{{pure}}}}[1 - \pi_{{\text{{TDP}}}}(1-\alpha_{{\text{{res}}}})]$ without calibrating parameters to trial outcomes.}}
\label{{fig:f4}}
\end{{figure*}}

\textbf{{[CONDITIONAL MATH]}} + \textbf{{[EXPLORATORY SIMULATION]}} For counterfactual efficacy $\rho_{{\text{{pure}}}}$ in pure A$\beta$/tau AD and residual responsiveness $\alpha_{{\text{{res}}}}$ within TDP-43-arrested strata, observed trial slowing satisfies $E_{{\text{{obs}}}} = \rho_{{\text{{pure}}}}[1 - \pi_{{\text{{TDP}}}}(1-\alpha_{{\text{{res}}}})]$. Using a seeded 500-draw $\pm35\%$ Monte Carlo ensemble around non-circular priors ($\rho_{{\text{{pure}}}}=0.45$, $\alpha_{{\text{{res}}}}=0.15$), the bulk-RNA-detected fraction ({dedup['excess_above_ctrl_p95']*100:.1f}--{dedup['ad_frac_gt_ctrl_p95']*100:.1f}\%) predicts median slowing of {sc['bulk_rna_raw_p95_bound']['unscreened_eff_p05_p50_p95'][1]*100:.1f}--{sc['bulk_rna_excess_bound']['unscreened_eff_p05_p50_p95'][1]*100:.1f}\% (sample-size ratio {sc['bulk_rna_raw_p95_bound']['sample_size_ratio_p05_p50_p95'][1]:.2f}--{sc['bulk_rna_excess_bound']['sample_size_ratio_p05_p50_p95'][1]:.2f}$\times$). Under neuropathological LATE-NC prevalence (25--40\%), median slowing compresses to {sc['late_neuropath_upper_40pct']['unscreened_eff_p05_p50_p95'][1]*100:.1f}--{sc['late_neuropath_lower_25pct']['unscreened_eff_p05_p50_p95'][1]*100:.1f}\% (5th--95th MC [{sc['late_neuropath_upper_40pct']['unscreened_eff_p05_p50_p95'][0]*100:.1f}, {sc['late_neuropath_lower_25pct']['unscreened_eff_p05_p50_p95'][2]*100:.1f}]\%), and pre-enrollment exclusion with a hypothetical cryptic-peptide assay ($\text{{Se}}=0.75$, $\text{{Sp}}=0.85$) lowers required trial sample size to {sc['late_neuropath_upper_40pct']['sample_size_ratio_p05_p50_p95'][1]:.2f}--{sc['late_neuropath_lower_25pct']['sample_size_ratio_p05_p50_p95'][1]:.2f}$\times$.

\section{{Limitations and Translational Implications}}
Bulk gene-level RNA-seq cannot detect cryptic exon inclusions (\textit{{STMN2}}-CE, \textit{{UNC13A}}-CE, \textit{{HDGFL2}}-CE) or 3'UTR APA shifts (\textit{{VPS35}}), and pan-neuronal residualization cannot distinguish cell-type-specific loss in rare vulnerable neurons from glial upregulation of shared transcripts. Untargeted CSF mass spectrometry remains blind to direct intracellular TDP-43/retromer arrest. Consequently, future clinical trial stratification requires targeted cryptic-peptide immunoassays, splice-junction RNA diagnostics, or seed-amplification assays validated prospectively against autopsy LATE-NC staging.

\end{{document}}
"""
    tex_path = PAPER / "tdp43_retromer_arrest_multicohort_csf.tex"
    tex_path.write_text(tex, encoding="utf-8")

    # Compile via tectonic
    subprocess.run(
        ["/opt/homebrew/bin/tectonic", "--outdir", str(PAPER), str(tex_path)],
        check=True,
    )
    print(f"Study 17 reports & PDF built: {PAPER / 'tdp43_retromer_arrest_multicohort_csf.pdf'}")


if __name__ == "__main__":
    main()
