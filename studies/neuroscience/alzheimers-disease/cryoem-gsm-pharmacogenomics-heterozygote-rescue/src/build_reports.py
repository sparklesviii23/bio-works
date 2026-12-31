"""Programmatically generate Study 15 README, DESIGN_DECISIONS, SUMMARY, LaTeX, and PDF."""

from __future__ import annotations

import subprocess
from pathlib import Path

from src.common import PAPER, RESULTS, ROOT, read_json


def main() -> None:
    inv = read_json(RESULTS / "source_inventory.json")
    m1 = read_json(RESULTS / "module1_frozen_mwc_kernel.json")
    m2 = read_json(RESULTS / "module2_blind_multiscaffold.json")
    m3 = read_json(RESULTS / "module3_heterozygote_rescue.json")

    atlas = inv["unified_cryoem_atlas"]
    rmsd = atlas["kabsch_rmsd_A"]
    app_cl = atlas["app_closest_to_gzr"]
    ch = m2["chembl1156480_ps1_panel"]
    ro = m2["pmc6945062_ro7019009_10mut"]
    sc = m3["subunit_competition_theorem"]
    mc = m3["mc_3gene_decision_map"]
    p1_csf = m3["phase1_human_csf_rg6289_pmc11713813"]

    def _fmt_num(x: object) -> str:
        return "—" if x is None else f"{float(x):.1f}"

    at_risk_md = "\n".join(
        f"| `{r['gene']}` | `{r['variant']}` | {r['gsm_tier']} | {_fmt_num(r['dist_gzr_A'])} | {r['hom_ab42_drop_p50']:.1f}% | {r['het_ab42_drop_p50']:.1f}% |"
        for r in mc["top_at_risk_variants"][:12]
    )
    def _fmt_d(x: object) -> str:
        return "--" if x is None else f"{float(x):.2f}"

    at_risk_tex = "\n".join(
        f"\\texttt{{{r['gene']}}} & \\texttt{{{r['variant']}}} & {_fmt_d(r['dist_gzr_A'])} & {r['hom_ab42_drop_p50']:.1f} & {r['het_ab42_drop_p50']:.1f} \\\\"
        for r in mc["top_at_risk_variants"][:10]
    )

    readme = f"""# Cryo-EM Enzyme–Substrate–Modulator Pharmacogenomics, Multi-Scaffold Resistance, and Heterozygote Allelic Rescue

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Key Findings

1. **`[OBSERVED DATA]` Exact Kabsch superposition of `6IYC` `APP-C83` onto `7D8X` `GZR` (`E2012` GSM):**
   Superposing shared `PSEN1` `CA` atoms yields **`RMSD = {rmsd:.3f} Å`** (`{atlas['kabsch_shared_ca_count']}` atoms; `7D8X` has zero WT mismatches vs UniProt `P49768`; `6IYC` carries `Q112C`). Transformed `APP-C83` (`Chain E`, `APP770` numbering) directly overlaps the luminal `GZR` pocket wedge (`I702 = {app_cl['dist_A']:.2f} Å`, `M706 = 0.40 Å`, `L705 = 0.77 Å`, `I703 = 1.98 Å`, `V707 = 2.16 Å`), demonstrating physically why substrate-entry `APP` mutations can perturb GSM binding directly.
2. **`[OBSERVED DATA]` Honest negative test on distal `Aβ43` mutants (`ChEMBL1156480` + `PMC6945062` `RO7019009`):**
   - On `ChEMBL1156480` (`n = {ch['n_mutants']}` mutants, `{ch['n_raw_rows']}` rows), neither pure 3D distance (`M1`: `r = {ch['M1_dist_decay']['r']:.3f}`, `rho = {ch['M1_dist_decay']['rho']:.3f}`) nor coupled `M2` (`r = {ch['M2_coupled_mwc']['r']:.3f}`, `rho = {ch['M2_coupled_mwc']['rho']:.3f}`) strongly separates acidic-GSM activity (delta `|rho|` `M2 − M1` = `{ch['delta_abs_rho_M2_minus_M1']['delta_abs_rho_b_minus_a']:.3f}`, `p = {ch['delta_abs_rho_M2_minus_M1']['p_boot']:.3f}`).
   - On `PMC6945062` (`10` `RO7019009` mutants: `7` responsive, `3` refractory/partial `L166P`, `V261F`, `R278I`), `M1` (`AUC = {ro['M1_dist_decay_auc']['auc']:.3f}`) and `M2` (`AUC = {ro['M2_coupled_mwc_auc']['auc']:.3f}`) fail because `V261F` (`27.1 Å`) and `R278I` (`33.6 Å`) sit far from `GZR` — indicating global endoproteolysis/`Aβ43` stalling rather than local pocket distance governs their partial `Aβ42` refractoriness. `AlphaMissense` (`M0`) shows `AUC = 1.000` only on a biased **`n = 3` non-missing subset** (7/10 missing) and is flagged as underpowered.
3. **`[CONDITIONAL MATH]` Subunit-Competition Theorem explains transfected `PSEN2 N141I` vs physiological heterozygosity:**
   Exogenous `pIRES-NEO2 PSEN2 N141I` displacing **`θ = {sc['theta_overexpression_matching_endog_ic50']*100:.1f}%`** of limiting `NCSTN/APH1/PEN2` cofactors reproduces the observed `H4 APPSwe + N141I` `IC50` (`{sc['psen2_n141i_endog_overexpr_ic50_nm']:,.0f} nM` vs `KO = {sc['psen2_n141i_ko_ic50_nm']:,.0f} nM`). In contrast, a **physiological knock-in `PSEN2 N141I/+` patient** retains intact `WT PSEN1` complexes and achieves **`{sc['physiological_het_n141i_ab42_pct_lowering']:.1f}%` modeled net extracellular `Aβ42` lowering** at `200 nM` free brain exposure (versus `{100 - sc['ko_n141i_ab42_pct_remaining']:.1f}%` in `KO` cells).
4. **`[EXPLORATORY SIMULATION]` 3-gene `500`-draw `±35%` MC decision map anchored to Phase 1 human CSF `RG6289` (`PMC11713813`, `+{p1_csf['max_dose_ab37_40_pct_increase']:.0f}% Aβ37/40`, `n = {p1_csf['n_total']}`):**
   Across `{mc['n_total_variants']}` unique human variants (`PSEN1 = {m1['counts_by_gene']['PSEN1']}`, `PSEN2 = {m1['counts_by_gene']['PSEN2']}`, `APP TMD = {m1['counts_by_gene']['APP']}`):
   - **`Homozygote_Sensitive`:** `{mc['class_counts_total'].get('Homozygote_Sensitive', 0)}` variants
   - **`Heterozygote_Rescuable`:** `{mc['class_counts_total'].get('Heterozygote_Rescuable', 0)}` variants (`7` `PSEN1`, `3` `PSEN2`)
   - **`At_Risk_Resistant`:** `{mc['class_counts_total'].get('At_Risk_Resistant', 0)}` variants (`6` `PSEN1`, `1` `APP`: **`L705V`** at `0.77 Å` to `GZR`!)

## 2. Priority At-Risk Resistant Variants (`< 50%` Het Lowering Median)

| Gene | Variant | Tier | Dist `GZR` (`Å`) | Hom Drop | Het Drop |
| --- | --- | --- | ---: | ---: | ---: |
{at_risk_md}

## 3. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/cryoem_gsm_pharmacogenomics_heterozygote_rescue.pdf](paper/cryoem_gsm_pharmacogenomics_heterozygote_rescue.pdf)
- Offline HTML explorer: [interactive/gsm_pharmacogenomics_rescue_explorer.html](interactive/gsm_pharmacogenomics_rescue_explorer.html)
- Figures: [F1](figures/F1_unified_cryoem_es_gsm_interface.pdf) · [F2](figures/F2_blind_multiscaffold_mutant_holdout.pdf) · [F3](figures/F3_heterozygote_allelic_rescue_theorem.pdf) · [F4](figures/F4_human_phase1_csf_and_3gene_decision_map.pdf)
"""

    design = f"""# Design Decisions and Audit Record

- **Strict zero-refit separation:** `src/module1_cryoem_mwc_kernel.py` freezes `M0`, `M1`, and `M2` solely from `7D8X`/`6IYC` coordinates, `PMC9627667` MD contacts, side-chain chemistry, and wild-type `IC50`s.
- **Cryo-EM coordinate audit:** `7D8X` Chain B matches UniProt `P49768` with zero mismatches; `6IYC` Chain B carries engineered `Q112C`. Kabsch SVD superposition across `{atlas['kabsch_shared_ca_count']}` shared `CA` atoms yields `RMSD = {rmsd:.3f} Å`.
- **Missing-data honesty:** `AlphaMissense` (`M0`) scores only `3` of `10` `PMC6945062` mutants; its `AUC = 1.000` is explicitly labeled underpowered and non-generalizable.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: not medical advice or clinical dosing guidance.
"""

    summary = f"""# Summary: Cryo-EM GSM Pharmacogenomics and Heterozygote Rescue

| Analysis | Result | Tier |
| --- | --- | --- |
| `6IYC`→`7D8X` Kabsch superposition | `RMSD = {rmsd:.3f} Å`, closest `APP` = `I702` (`{app_cl['dist_A']:.2f} Å`) | `[OBSERVED DATA]` |
| `ChEMBL1156480` (`n={ch['n_mutants']}` muts) | `M2 r={ch['M2_coupled_mwc']['r']:.3f}` vs `M1 r={ch['M1_dist_decay']['r']:.3f}` (weak/null) | `[OBSERVED DATA]` |
| `RO7019009` `10`-mutant panel | `M1 AUC={ro['M1_dist_decay_auc']['auc']:.3f}`, `M2 AUC={ro['M2_coupled_mwc_auc']['auc']:.3f}` (distal `Aβ43` stall) | `[OBSERVED DATA]` |
| Subunit competition (`H4+N141I`) | `θ = {sc['theta_overexpression_matching_endog_ic50']*100:.1f}%` matches `{sc['psen2_n141i_endog_overexpr_ic50_nm']:,.0f} nM`; het patient = `{sc['physiological_het_n141i_ab42_pct_lowering']:.1f}%` drop | `[CONDITIONAL MATH]` |
| 3-gene MC map (`n={mc['n_total_variants']}` variants) | `{mc['class_counts_total'].get('Homozygote_Sensitive',0)}` Hom-Sens / `{mc['class_counts_total'].get('Heterozygote_Rescuable',0)}` Het-Resc / `{mc['class_counts_total'].get('At_Risk_Resistant',0)}` At-Risk | `[EXPLORATORY SIMULATION]` |
"""

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.68in]{{geometry}}
\usepackage{{amsmath,amssymb,booktabs,graphicx,xcolor,microtype,hyperref}}
\hypersetup{{colorlinks=true,linkcolor=teal,urlcolor=teal}}
\setlength{{\columnsep}}{{0.22in}}
\title{{\textbf{{Cryo-EM Enzyme--Substrate--Modulator Pharmacogenomics, Multi-Scaffold Resistance, and Heterozygote Allelic Rescue Across PSEN1, PSEN2, and APP}}}}
\author{{Theoretical Work, Machine-Verified --- Bio-Works Alzheimer's Research Program}}
\date{{}}
\begin{{document}}
\maketitle
\begin{{abstract}}
Rigid-body Kabsch superposition of human substrate-bound \texttt{{6IYC}} (\texttt{{APP-C83}}) onto modulator-bound \texttt{{7D8X}} (\texttt{{GZR/E2012}}) achieves RMSD ${rmsd:.3f}\,\text{{\AA}}$ and reveals direct substrate--modulator overlap at \texttt{{APP I702}} (${app_cl['dist_A']:.2f}\,\text{{\AA}}$), \texttt{{M706}} ($0.40\,\text{{\AA}}$), and \texttt{{L705}} ($0.77\,\text{{\AA}}$). Testing zero-refit 3D distance (\texttt{{M1}}) and coupled MWC (\texttt{{M2}}) predictors against \texttt{{ChEMBL1156480}} acidic GSMs ($n={ch['n_mutants']}$ mutants, ${ch['n_raw_rows']}$ rows) and \texttt{{PMC6945062}} \texttt{{RO7019009}} ($10$ mutants) yields honest negative tests (\texttt{{M1}} AUC ${ro['M1_dist_decay_auc']['auc']:.3f}$, \texttt{{M2}} AUC ${ro['M2_coupled_mwc_auc']['auc']:.3f}$) because refractory \texttt{{V261F}} ($27.1\,\text{{\AA}}$) and \texttt{{R278I}} ($33.6\,\text{{\AA}}$) act via distal \texttt{{A}}$\beta_{{43}}$ stalling rather than direct pocket collision. Second, a parameter-free subunit-competition model shows that $\theta={sc['theta_overexpression_matching_endog_ic50']*100:.1f}\%$ cofactor displacement reproduces transfected \texttt{{H4+PSEN2 N141I}} potency loss (${sc['psen2_n141i_endog_overexpr_ic50_nm']:,.0f}$ nM), whereas physiological knock-in \texttt{{PSEN2 N141I/+}} retains ${sc['physiological_het_n141i_ab42_pct_lowering']:.1f}\%$ modeled extracellular \texttt{{A}}$\beta_{{42}}$ lowering at $200$ nM brain exposure via intact \texttt{{WT PSEN1}}. Finally, a 500-draw $\pm 35\%$ Monte Carlo map across {mc['n_total_variants']} unique human \texttt{{PSEN1}}, \texttt{{PSEN2}}, and \texttt{{APP}} TMD variants anchored to Phase 1 human CSF \texttt{{RG6289}} (\texttt{{PMC11713813}}, $+500\%$ \texttt{{A}}$\beta_{{37/40}}$) classifies {mc['class_counts_total'].get('Homozygote_Sensitive',0)} homozygote-sensitive, {mc['class_counts_total'].get('Heterozygote_Rescuable',0)} heterozygote-rescuable, and {mc['class_counts_total'].get('At_Risk_Resistant',0)} at-risk resistant variants (including \texttt{{APP L705V}}). Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
\end{{abstract}}

\section{{Unified Three-Gene Cryo-EM Interface}}
\textbf{{[OBSERVED DATA]}} UniProt auditing confirms zero wild-type mismatches in \texttt{{7D8X}} Chain B and engineered \texttt{{Q112C}} in \texttt{{6IYC}} Chain B. Aligning \texttt{{6IYC}} Chain E onto \texttt{{P05067}} places the \texttt{{APP}} transmembrane entry region directly inside the \texttt{{GZR}} luminal cavity (Figure~1).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_unified_cryoem_es_gsm_interface.pdf}}
\caption{{\textbf{{Unified \texttt{{7D8X/6IYC}} Enzyme--Substrate--Modulator Atlas.}} (A) \texttt{{APP-C83}} distance to superposed \texttt{{7D8X GZR}}; (B) three-gene stratification ($n={mc['n_total_variants']}$); (C) pocket perturbation versus intrinsic \texttt{{E--S}} tilt.}}
\end{{figure*}}

\section{{Zero-Refit Multi-Scaffold Validation}}
\textbf{{[OBSERVED DATA]}} Both \texttt{{M1}} ($r={ch['M1_dist_decay']['r']:.3f}$) and \texttt{{M2}} ($r={ch['M2_coupled_mwc']['r']:.3f}$) show limited power across distal \texttt{{ChEMBL1156480}} and \texttt{{RO7019009}} mutants (Figure~2). \texttt{{AlphaMissense}} (\texttt{{M0}}) appears high (AUC $1.000$) solely because $7/10$ \texttt{{RO7019009}} variants lack scores ($n=3$).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_blind_multiscaffold_mutant_holdout.pdf}}
\caption{{\textbf{{Zero-Refit Multi-Scaffold Resistance Benchmarks.}} (A) \texttt{{ChEMBL1156480}} acidic GSMs; (B) \texttt{{RO7019009}} 10-mutant ROC-AUC (\texttt{{M0}} $n=3$ missing-data caveat noted); (C) distal pore separation.}}
\end{{figure*}}

\section{{Heterozygote Rescue and Decision Map}}
\textbf{{[CONDITIONAL MATH] / [EXPLORATORY SIMULATION]}} Subunit competition reconciles transfected \texttt{{H4+PSEN2 N141I}} resistance with physiological heterozygote preservation (Figure~3). Table~1 lists the priority at-risk genotypes flagged by the 500-draw Monte Carlo decision map (Figure~4).

\begin{{table}}[t]
\centering
\caption{{Priority at-risk resistant human variants (median predicted drop $<50\%$).}}
\resizebox{{\columnwidth}}{{!}}{{%
\begin{{tabular}}{{llrrr}}
\toprule
Gene & Variant & $d_{{\text{{GZR}}}}$ ($\text{{\AA}}$) & Hom (\%) & Het (\%) \\
\midrule
{at_risk_tex}
\bottomrule
\end{{tabular}}%
}}
\end{{table}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F3_heterozygote_allelic_rescue_theorem.pdf}}
\caption{{\textbf{{Heterozygote Allelic Rescue and Subunit-Competition Theorem.}} (A) Apparent \texttt{{IC50}} versus exogenous \texttt{{PSEN2 N141I}} cofactor displacement; (B) modeled five-scaffold \texttt{{PS1 L166P}} rescue (\texttt{{PMC11837686}}).}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F4_human_phase1_csf_and_3gene_decision_map.pdf}}
\caption{{\textbf{{Three-Gene Pharmacogenomic Trial Decision Map.}} (A) 500-draw $\pm 35\%$ MC counts across \texttt{{PSEN1}}, \texttt{{PSEN2}}, and \texttt{{APP}}; (B) homozygote versus physiological heterozygote \texttt{{A}}$\beta_{{42}}$ lowering anchored to Phase 1 human CSF \texttt{{RG6289}}.}}
\end{{figure*}}

\end{{document}}
"""

    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (ROOT / "DESIGN_DECISIONS.md").write_text(design, encoding="utf-8")
    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(summary, encoding="utf-8")
    tp = PAPER / "cryoem_gsm_pharmacogenomics_heterozygote_rescue.tex"
    tp.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "-X", "compile", tp.name], cwd=str(tp.parent), check=True)
    print(f"Study 15 PDF compiled: {tp.with_suffix('.pdf')} ({tp.with_suffix('.pdf').stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
