"""Programmatically generate README.md, DESIGN_DECISIONS.md, LaTeX manuscript, and compiled PDF.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import subprocess
import sys

from src.common import PAPER, RESULTS, ROOT, read_json


def main() -> None:
    m0 = read_json(RESULTS / "module0_millennium12_scout.json")
    m1 = read_json(RESULTS / "module1_symbolic_theorems.json")
    inv = read_json(RESULTS / "source_inventory.json")
    m3 = read_json(RESULTS / "module3_pdb_geometry_and_zeroshot.json")
    m4 = read_json(RESULTS / "module4_specificity_epistasis_holdouts.json")
    m5 = read_json(RESULTS / "module5_human_proteome_and_blueprint.json")

    t1 = m1["theorems"]["T1"]
    t3 = m1["theorems"]["T3"]
    t4 = m1["theorems"]["T4"]
    t6 = m1["theorems"]["T6"]
    s8 = m3["table_s8_prospective_19_audit"]
    ll = m3["tev_1LVB_vs_1LVM_product_retention"]
    h4a = m4["Holdout_4A_HCV_NS3_4A"]
    ms = h4a["models_on_unseen_triple_mutant"]
    h4b = m4["Holdout_4B_TEV_LOGO"]
    bc = h4b["broadening_wt_to_l2f_shannon_core"]
    ps = m5["human_proteome_scan"]
    tn = ps["tev_wt_vs_l2f_near_consensus_scan"]
    cov = ps["endogenous_target_accessibility_coverage_1000"]
    kin = m5["kinetics_specificity_frontier"]
    sim = m5["futurehouse_20target_simulation"]["strategies"]

    def _tex_esc(s: str) -> str:
        return s.replace("′", r"$'$").replace("_", r"\_").replace("&", r"\&").replace("%", r"\%").replace("#", r"\#")

    scout_md = "\n".join(
        f"| `{r['id']}` | {r['title']} | {r['closed_form_math']} | {r['atomic_3d_structures']} | {r['high_throughput_sequence_function_gt_10k']} | {r['zero_shot_engineered_benchmark']} | **{r['total_score_out_of_12']}/12** | `{r['status_in_repo']}` |"
        for r in m0["problems"]
    )
    scout_tex = "\n".join(
        f"{r['id']} & {_tex_esc(r['title'])} & {r['closed_form_math']} & {r['atomic_3d_structures']} & {r['high_throughput_sequence_function_gt_10k']} & {r['zero_shot_engineered_benchmark']} & \\textbf{{{r['total_score_out_of_12']}/12}} & \\texttt{{{_tex_esc(r['status_in_repo'])}}} \\\\"
        for r in m0["problems"]
    )

    pdb_md = "\n".join(
        f"| `{r['pdb']}` | {r['family']} | `{r['trap_flag']}` | `{r['d_nuc_C_P1_A']:.2f}` | `{r['burgi_dunitz_deg']:.1f}` | `{r['mean_oxyanion_O_A']:.2f}` | `{r['n_beta_P4_P1']}/{r['n_rama_P4_P1']}` | `{r['uniprot_id_pct']:.1f}%` |"
        for r in m3["pdb_geometry"]
    )
    pdb_tex = "\n".join(
        f"\\texttt{{{r['pdb']}}} & {_tex_esc(r['family'])} & {_tex_esc(r['trap_flag'])} & {r['d_nuc_C_P1_A']:.2f} & {r['burgi_dunitz_deg']:.1f} & {r['mean_oxyanion_O_A']:.2f} & {r['n_beta_P4_P1']}/{r['n_rama_P4_P1']} & {r['uniprot_id_pct']:.1f}\\% \\\\"
        for r in m3["pdb_geometry"]
    )

    motif_md = "\n".join(
        f"| `{r['motif']}` | `{r['real_hits']}` | `{r['iid_expected_hits']:.1f}` | `{r['repeat_inflation_ratio']:.2f}×` | `{r['accessible_loop_hits']}` | `{r['essential_accessible_hits']}` |"
        for r in ps["canonical_motif_scan"]
    )
    motif_tex = "\n".join(
        f"\\texttt{{{_tex_esc(r['motif'])}}} & {r['real_hits']} & {r['iid_expected_hits']:.1f} & {r['repeat_inflation_ratio']:.2f}$\\times$ & {r['accessible_loop_hits']} & {r['essential_accessible_hits']} \\\\"
        for r in ps["canonical_motif_scan"]
    )

    s8_p6 = s8["by_targeted_subsite"]["P6"]
    s8_p2 = s8["by_targeted_subsite"]["P2"]
    s8_p3 = s8["by_targeted_subsite"]["P3"]

    sa = sim["A_SingleScaffold_FullCleft_ZeroShot"]
    sb = sim["B_OxyanionShielded_K1_Q_GSA"]
    sc = sim["C_PreIndexed_K8_Basis_Distal_Exosite"]

    readme = f"""# Programmable Site-Specific Proteases: Specificity, Catalysis & Zero-Shot Design Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Target:** FutureHouse / Edison Scientific Millennium Problem #08 (*Programmable proteases*, `https://millenniumproblems.bio`)  
**Paper:** [programmable_protease_specificity_catalysis_bounds.pdf](paper/programmable_protease_specificity_catalysis_bounds.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Mathematical proofs:** [Proofs and exact checks](paper/proofs/README.md)

**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Symbolic checks test the stated identities. The revised manuscript pairs analytic proofs with exact arithmetic certificates. Neither verifies the biological assumptions. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## 1. Live 12-Problem Tractability Scout (`millenniumproblems.bio`)

All 12 FutureHouse Millennium Problems were fetched live (`fetched_live = {m0['fetched_live']}`) and ranked across four objective tractability axes (0–3 each, maximum 12). Problem #04 (*Improve Rubisco*) is already documented in [rubisco-activity-specificity-pareto-identifiability](../rubisco-activity-specificity-pareto-identifiability/README.md). Among the 11 open challenges, **#08 *Programmable proteases*** ranks first (**`12/12`**), ahead of `#11 5′ polymerases` (`8/12`) and `#09 Cell-penetrating protein binders` (`7/12`).

| # | Problem | Math | 3D PDB | >10k DMS | Zero-Shot | Total | Repo Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
{scout_md}

---

## 2. Core Findings Across Three Evidence Tiers

1. **Six conditional statements (`[CONDITIONAL MATH]`, `SymPy` residual `= 0` across `{m1['n_symbolic_checks']}` checks):**
   - **Theorem 1 (Necessary condition in the model):** Clearing `≥80%` cleavage of a single intracellular target while keeping essential-proteome off-target survival `≥95%` at `37 °C` requires median **`{t1['mc_500_37C']['ddG_min_kJ_mol_p50']:.2f} kJ/mol`** (`5–95%: [{t1['mc_500_37C']['ddG_min_kJ_mol_p05']:.2f}, {t1['mc_500_37C']['ddG_min_kJ_mol_p95']:.2f}]`), corresponding to **`{t1['mc_500_37C']['min_info_bits_p50']:.1f} bits`** (`{t1['mc_500_37C']['min_strict_subsites_p50']:.1f}` strict subsites).
   - **Theorem 2 (Partial derivative):** In the specified model `∂ ln k_cat / ∂ ln K_S,off = 0` with the other parameters fixed. It gives no universal derivative along a joint change.
   - **Theorem 3 (Stationarity):** The scalar special case has an interior maximum only if its stationary point lies in the prescribed domain. The reported model comparison gives `{t3['gain_alpha050_over_alpha100']:.1f}×`.
   - **Theorem 4 (β-strand extension gate):** The illustrative model gives a median bound of `≤ {t4['mc_500_max_tolerable_dG_ext_kJ_mol']['p50']:.1f} kJ/mol` (`[{t4['mc_500_max_tolerable_dG_ext_kJ_mol']['p05']:.1f}, {t4['mc_500_max_tolerable_dG_ext_kJ_mol']['p95']:.1f}]`) for `80%` 24-hour cleavage at `100 nM` intracellular enzyme. The inverse requires a feasible input.
   - **Theorem 5 (Epistasis regret bound):** The best additive approximation has MSE equal to the interaction variance when both conditional means are constant under the evaluation law. The uniform centered tests satisfy this condition (`0/500` numeric violations).
   - **Theorem 6 (FutureHouse `≥17/20` binomial gate):** With a fixed common probability and independent trials, the 50% and 90% pass thresholds are approximately **`{t6['p1_for_Ppass_50pct']:.8f}`** and **`{t6['p1_for_Ppass_90pct']:.8f}`** respectively.

2. **14-PDB active-site invariants & zero-refit audit of 19 prospective zero-shot TEV designs (`[OBSERVED DATA]`):**
   - Across `14` UniProt-audited crystal complexes (`1.20–3.08 Å`, separating `C->A`/`H->A` active-site traps from catalytically active states), **`{m3['rama_P4_P1_in_beta_basin']}/{m3['rama_P4_P1_total_residues']}` (`{100*m3['rama_P4_P1_beta_fraction']:.1f}%`)** of bound `P4–P1` backbone positions occupy the extended β-sheet basin (`φ ∈ [-170°, -55°]`, `ψ ∈ [85°, 180°]`).
   - Structural observations related to Theorem 3. in `1LVB`, the `P6–P1` half contributes **`α_N = {ll['empirical_alpha_N_contact_fraction']:.3f}`** of all `4.5 Å` substrate contacts; in cleaved active product complex `1LVM`, the retained N-terminal fragment keeps **`{100*ll['product_1LVM_vs_intact_ratio']:.1f}%`** of intact contacts.
   - On `19` prospectively tested zero-shot TEV designs (`Table-S8`, `0` unresolved sites on `1LVB`), success declines monotonically with proximity to the catalytic triad / oxyanion-hole strand (`T146–C151`): distal **`P6` (`mean {s8_p6['mean_d_min_oxy_A']:.2f} Å`) = `{s8_p6['n_cleaved']}/{s8_p6['n_total']}` (`{100*s8_p6['success_rate']:.1f}%`)**, intermediate **`P2` (`{s8_p2['mean_d_min_oxy_A']:.2f} Å`) = `{s8_p2['n_cleaved']}/{s8_p2['n_total']}` (`{100*s8_p2['success_rate']:.1f}%`)**, and oxyanion-strand **`P3` (`{s8_p3['mean_d_min_oxy_A']:.2f} Å`) = `{s8_p3['n_cleaved']}/{s8_p3['n_total']}` (`{100*s8_p3['success_rate']:.1f}%`)**. Zero-parameter `d_min_oxyanion` alone reaches **ROC-AUC `{s8['roc_auc_d_min_oxyanion_zero_fit']['auc']:.3f}`** versus `PGCN` **`{s8['roc_auc_pgcn_p_cleaved']['auc']:.3f}`**.

3. **Out-of-genotype zero-refit epistasis holdouts (`44,673` unique measurements, `[OBSERVED DATA]`):**
   - **HCV NS3/4A (`39,248` clean rows; `2` conflicting pairs removed):** Trained strictly on `WT + A171T + D183A` and tested zero-refit on the unseen triple mutant `R170K_A171T_D183A` (`n = {h4a['n_test_triple_mutant']:,}`): `M0_WT_PWM` **`{ms['M0_WT_PWM']['roc_auc']:.3f}`**, `M1_Additive_MutPWM` **`{ms['M1_Additive_MutPWM']['roc_auc']:.3f}`**, `M2_Linear_3DContact` **`{ms['M2_Linear_3DContact_ablation']['roc_auc']:.3f}`** (beating `200×` permuted-3D null 95th pct `{ms['Null_Permuted3D_200x']['null_p95_auc']:.3f}`, **`p = {ms['Null_Permuted3D_200x']['emp_p_m2np_vs_null']:.3f}`**), and pairwise Potts + 3D `M2_SubPotts_3DContact` **`{ms['M2_SubPotts_3DContact']['roc_auc']:.3f}`**. Non-additive residual variance accounts for **`{100*h4a['triple_mutant_shift_epistasis']['non_additive_residual_variance_ratio']:.1f}%`** of triple-mutant shift variance.
   - **TEV (`5,425` rows, `10` genotypes):** Across the variable `P6–P1'` core (removing focused `T...GT` library-rate saturation), 20-mutation PACE reprogramming drops Shannon IC from **`{bc['WT_bits']:.2f}` bits (`WT`)** to **`{bc['L2F_bits']:.2f}` bits (`L2F`)**, expanding effective sequence volume **`{bc['volume_expansion_ratio']:.2f}×`**. In strict Leave-One-Genotype-Out (LOGO), 3D pocket features improve `L2F` (`n = 3,139`) zero-refit AUC by **`+0.124`** over sequence-only (`0.708` vs `0.584`), while average LOGO stays comparable (`{h4b['mean_logo_pocket_3d_auc']:.3f}` vs `{h4b['mean_logo_seq_only_auc']:.3f}`).

4. **Human proteome off-target scan (`{ps['n_proteins_scanned']:,}` Swiss-Prot proteins, `[OBSERVED DATA]`) & 20-target blueprint (`[EXPLORATORY SIMULATION]`):**
   - Low-complexity acidic repeats inflate real human `Enteropeptidase (DDDDK)` hits **`3.06×`** (`10` vs `3.3` i.i.d.; `10/10` in accessible loops) and `Caspase-3 (DEVD[GS])` **`1.56×`** (`25` vs `16.0`; `2` in essential accessible loops), while `HRV 3C (LEVLFQGP)` has **`0` hits** and `TEV WT (ENLYFQ[GS])` has **`1` hit** (`0` essential).
   - Over `4,000` sampled human proteins (`{tn['n_7mer_windows']:,}` 7-mers), `TEV L2F` exceeds `TEV WT` in strong proteome-background-enriched hits (`≥7 nats`, `>1,097×` bg) by **`{tn['l2f_to_wt_hazard_ratio']:.2f}×`**.
   - Accessible, locally unique 6-mer target coverage: **`K = 1` (`Q|[GSA]`) = `{100*cov['strategy_B_K1_Q_GSA_cov']:.1f}%`** versus **`K = 8` orthogonal `P1` basis library = `{100*cov['strategy_C_K8_basis_cov']:.1f}%`**.
   - Simulated batch counts and pass frequencies in 1,000 trials:
     - **Strategy A (`Single-Scaffold Full-Cleft Zero-Shot`):** median `{sa['hits_of_20_p50']:.0f}/20` (`[{sa['hits_of_20_p05']:.0f}, {sa['hits_of_20_p95']:.0f}]`), `P(≥17/20) = {100*sa['prob_pass_ge_17_of_20']:.1f}%`.
     - **Strategy B (`Oxyanion-Shielded K=1 Q|[GSA]`):** median `{sb['hits_of_20_p50']:.0f}/20` (`[{sb['hits_of_20_p05']:.0f}, {sb['hits_of_20_p95']:.0f}]`), `P(≥17/20) = {100*sb['prob_pass_ge_17_of_20']:.1f}%`.
     - **Strategy C (`Pre-Indexed K=8 Basis + Distal Exosite`):** median `{sc['hits_of_20_p50']:.0f}/20` (`[{sc['hits_of_20_p05']:.0f}, {sc['hits_of_20_p95']:.0f}]`), `P(≥12/20) = {100*sc['prob_pass_ge_12_of_20']:.1f}%`, **`P(≥17/20) = {100*sc['prob_pass_ge_17_of_20']:.1f}%`**. Exact integration of the batch mixture gives 16.5484%. A median does not determine the mean or a fixed-probability threshold.

---

## 3. Canonical Human Proteome Off-Target Summary (`{ps['n_proteins_scanned']:,}` Proteins)

| Motif | Real Hits | i.i.d. Exp. | Inflation | Accessible Loops | Essential Accessible |
| :--- | ---: | ---: | ---: | ---: | ---: |
{motif_md}

## 4. 14-PDB Active-Site Audit Summary

| PDB | Family | Trap / State | Nuc–C(P1) Å | θ_BD deg | Oxyanion Å | β-Basin | UniProt ID % |
| :--- | :--- | :--- | ---: | ---: | ---: | :---: | ---: |
{pdb_md}

## 5. Figures & Reproducibility

Run the independent arithmetic checks with `python3 paper/proofs/check.py`. The [new mathematical figure](paper/bounds-figure.pdf) compares the count laws, feasible region and additive error bounds. The report generator rebuilds the paper from the saved results and checks the certificates.

- [F1: Six Symbolic Bounds](figures/F1_symbolic_protease_specificity_and_sabatier_bounds.pdf) · [F2: 14-PDB Geometry & Table-S8](figures/F2_pdb14_active_site_geometry_and_zeroshot_cliff.pdf) · [F3: 44,673-Substrate Epistasis Holdouts](figures/F3_epistasis_holdouts_and_broadening_trap.pdf) · [F4: Human Proteome & Kinetics Frontier](figures/F4_human_proteome_offtarget_and_kinetics_frontier.pdf) · [F5: 20-Target Zero-Shot Blueprint](figures/F5_futurehouse20_zeroshot_architectural_blueprint.pdf)

```bash
bash run.sh
```
"""

    design = f"""# Design Decisions and Audit Record

- **Live problem selection:** All 12 Millennium Problems on `millenniumproblems.bio` were parsed programmatically (`fetched_live = {m0['fetched_live']}`). Problem #04 (*Improve Rubisco*) was flagged as completed; #08 (*Programmable proteases*) scored `12/12`.
- **Anti-circularity & duplicate hygiene:** `2` conflicting `(Sequence, Protease)` label pairs in `HCV Table-S1A` (`39,252 -> 39,248`) were removed before splitting. Zero triple-mutant `R170K_A171T_D183A` rows entered `M0`/`M1`/`M2` fitting in Holdout 4A. Zero `Table-S8` yeast outcomes entered `d_min_oxyanion` computation in Module 3.
- **Focused-library saturation correction:** In `TEV Table-S1B`, fixed `T...GT` flanks and a high baseline WT cleavage rate (`78%`) compress `D_KL(p_pos || p_bg)`. Both raw `D_KL` and artifact-free core `P6–P1'` Shannon information content (`15.73` vs `13.34` bits, `5.25×` sequence volume expansion) are reported transparently.
- **PDB wild-type sequence audits:** Diagonal k-mer alignments automatically flagged `C151A` (`1LVB`), `C145A` (`7N89`), `H41A` (`2Q6G`), and `C184A` (`1T2W`), while exposing insertion-shifted residue numbering on `2PTC`/`1F1J`/`1EKB`.
- **Storage discipline:** Raw PDBs, FASTAs, and Excel downloads live in `.cache_raw/` (gitignored), keeping the tracked repository compact (`< 30 MB`).
- **Verification caveat:** Symbolic checks test the stated identities. The revised manuscript pairs analytic proofs with exact arithmetic certificates. Neither verifies the biological assumptions. Not experimental engineering validation, medical advice, or clinical guidance.
"""

    tex = rf"""\documentclass[11pt]{{article}}
\input{{layout}}
\title{{\textbf{{Programmable Site-Specific Proteases: Symbolic Specificity Bounds, 14-PDB Active-Site Geometry, 44,673-Substrate Epistasis Holdouts, and Human Proteome Design Architecture}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{}}
\begin{{document}}
\maintext
\makeatletter
{{\raggedright\fontsize{{25}}{{28}}\selectfont\bfseries Programmable Site-Specific Proteases\par}}
{{\raggedright\fontsize{{14}}{{17}}\selectfont\bfseries Symbolic Specificity Bounds, 14-PDB Active-Site Geometry,\\
44,673-Substrate Epistasis Holdouts, and Human Proteome Design Architecture\par}}
{{\large\color{{accent}}\@author\par}}
\makeatother

\sub{{Abstract}}
We examine what empirical comparisons and a simulated 17-of-20 threshold can establish about programmable proteases. The study covers 14 structures, 19 prospective designs, 44,673 measurements and 20,429 reviewed human proteins. We separate two mathematical issues. First, the irreducible error of an additive model equals the interaction variance only under a centering condition. We prove sharp bounds for reweighted and incomplete tables. Second, the simulation varies its success probability across batches. Exact integration gives a pass probability of $16.5484\%$, consistent with 165 passes in 1,000 batches. We derive sharp inverse bounds, describe the full region compatible with eight-wise independence under simultaneous sampling intervals, and distinguish those intervals from exact population constraints. These are conditional mathematical results. The simulations do not establish experimental success.

\sub{{1. Problem selection and assumptions}}
The project compared all twelve challenges on \texttt{{millenniumproblems.bio}}. The study of Problem~4 was already in the repository. Problem~8 received the highest score among the remaining challenges. The four scores reflect judgments about the available evidence.

\begingroup
\studycaption{{Table 1}}{{Tractability scores for the twelve challenges. Each of four ratings ranges from 0 to 3.}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{clcccccl}}
\toprule
\# & Problem & Math & 3D PDB & $>10$k DMS & Zero-Shot & Total & Repo Status \\
\midrule
{scout_tex}
\bottomrule
\end{{tabular}}%
}}
\par\endgroup

\sub{{A first sharp bound}}
For a centered interaction and a change of weights of relative range at most $K$, the best universal fraction of variance left after additive fitting is $4K/(1+K)^2$. When two uniformly weighted squares share one edge and both margins are fixed, at $K=3$ the sharp fraction rises from $3/4$ to $45/53$. The support and the sampling law matter even when the marginal frequencies are unchanged.

\smallnote{{Sections 1--4 report the study and its models. The mathematical analysis begins on page~\pageref{{pg:converses}}. Pages~\pageref{{pg:mix}}--\pageref{{pg:fullend}} develop the probability bounds. The additive approximation results start on page~\pageref{{pg:variance}}. Verification details are on page~\pageref{{pg:verification}}.}}
\newpage
\topic{{Six conditional statements}}
\lead{{Symbolic and numerical checks test specific identities. The assumptions below determine how each result can be interpreted.}}

\hiword{{Theorem 1.}} The exposure model gives a specificity floor of $\Delta\Delta G^\ddagger_{{\min}}={t1['mc_500_37C']['ddG_min_kJ_mol_p50']:.2f}$~kJ/mol ($[{t1['mc_500_37C']['ddG_min_kJ_mol_p05']:.2f}, {t1['mc_500_37C']['ddG_min_kJ_mol_p95']:.2f}]$ at $37\,^\circ$C). These percentiles describe simulations. Convexity yields only a necessary mean condition.

\hiword{{Theorem 2.}} In the rapid-equilibrium model $\partial\ln k_{{\mathrm{{cat}}}}/\partial\ln K_{{S,\mathrm{{off}}}}=0$ with the other parameters fixed. Changes along a path in several parameters need not have zero derivative.

\hiword{{Theorem 3.}} The product-inhibition model reports a ${t3['gain_alpha050_over_alpha100']:.1f}\times$ flux gain from $\alpha_N=0.50$ versus $\alpha_N=1.00$. The one-variable stationary point is a maximum only if it lies in the stated domain.

\hiword{{Theorem 4.}} The reported extension condition is $\Delta G_{{\mathrm{{fold}}\to\mathrm{{ext}}}}\le {t4['mc_500_max_tolerable_dG_ext_kJ_mol']['p50']:.1f}$~kJ/mol in the illustrative calculation. The inverse formula presumes a feasible fraction before clipping.

\hiword{{Theorem 5.}} For squared loss under a specified joint law, the best additive error equals $\operatorname{{Var}}(J)$ exactly when both row and column conditional means of $J$ equal its grand mean. This covers the uniform centered examples. Theorem E gives a smallest counterexample to an unconditional extension.

\hiword{{Theorem 6.}} For 20 independent trials sharing a fixed probability $p$, the pass function $\Pr(S\ge17)$ increases strictly. Its $50\%$ and $90\%$ levels occur at $p\simeq .81945002$ and $.90978654$. A random probability shared within a batch gives a different tail.

\par\begingroup\centering
\includegraphics[width=0.89\textwidth]{{../figures/F1_symbolic_protease_specificity_and_sabatier_bounds.pdf}}
\par\endgroup
\studycaption{{Figure 1}}{{\textbf{{Selected conditional models.}} (A) Essential-proteome survival specificity floor at $37\,^\circ$C; (B) B\"urgi--Dunitz misalignment cliff ($\pm 35\%$ MC); (C) Sabatier N-terminal product-inhibition volcano; (D) exact binomial $\ge 17/20$ pass probability.}}

\newpage
\topic{{2. Structural observations and prospective tests}}
Table~2 and Figure~2 summarize $14$ high-resolution crystal complexes against UniProt canonical sequences, explicitly flagging engineered trapping mutations (\texttt{{C151A}}, \texttt{{C145A}}, \texttt{{H41A}}, \texttt{{C184A}}). In the pooled sample, ${m3['rama_P4_P1_in_beta_basin']}/{m3['rama_P4_P1_total_residues']}$ (${100*m3['rama_P4_P1_beta_fraction']:.1f}\%$) of bound $P_4$--$P_1$ residues occupy the extended $\beta$-strand basin. In \texttt{{1LVB}}, $P_6$--$P_1$ carries $\alpha_N={ll['empirical_alpha_N_contact_fraction']:.3f}$ of substrate contacts, and cleaved N-terminal product \texttt{{1LVM}} retains ${100*ll['product_1LVM_vs_intact_ratio']:.1f}\%$ of intact contacts. On $19$ prospective zero-shot TEV designs (\texttt{{Table-S8}}), the observed success fraction decreases across three groups ordered by proximity to the oxyanion strand, with $P_6$ ${s8_p6['n_cleaved']}/{s8_p6['n_total']}$, $P_2$ ${s8_p2['n_cleaved']}/{s8_p2['n_total']}$, and $P_3$ ${s8_p3['n_cleaved']}/{s8_p3['n_total']}$ (zero-fit $d_{{\min,\mathrm{{oxy}}}}$ ROC-AUC ${s8['roc_auc_d_min_oxyanion_zero_fit']['auc']:.3f}$ vs.\ PGCN ${s8['roc_auc_pgcn_p_cleaved']['auc']:.3f}$).

\begingroup
\studycaption{{Table 2}}{{Active-site geometry and UniProt sequence audit across $14$ RCSB PDB protease complexes.}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lllrrrrr}}
\toprule
PDB & Family & Trap / State & Nuc--C($P_1$) \AA & $\theta_{{\mathrm{{BD}}}}$ deg & Oxyanion \AA & $\beta$-Basin & Identity \\
\midrule
{pdb_tex}
\bottomrule
\end{{tabular}}%
}}
\par\endgroup

\par\begingroup\centering
\includegraphics[width=0.995\textwidth]{{../figures/F2_pdb14_active_site_geometry_and_zeroshot_cliff.pdf}}
\par\endgroup
\studycaption{{Figure 2}}{{\textbf{{14-PDB Active-Site Invariants and Table-S8 Zero-Shot Audit.}} (A) Observed $P_4$--$P_1$ $\beta$-strand Ramachandran window; (B) nucleophile--carbonyl attack geometry; (C) zero-parameter oxyanion-strand distance versus PGCN confidence across $19$ prospective TEV designs.}}

\smallnote{{The table combines different states, including trapped complexes and products. The pooled proportion describes the listed observations. It does not imply a necessary conformation in every structure. The three prospective groups have only nine, seven and three observations.}}
\newpage
\begingroup\fontsize{{10.6}}{{13.1}}\selectfont
\topic{{3. Out-of-genotype holdouts}}
On HCV NS3/4A ($39{{,}}248$ deduplicated rows; $2$ conflicting pairs excluded), the ROC-AUC on the unseen triple mutant \texttt{{R170K\_A171T\_D183A}} ($n={h4a['n_test_triple_mutant']:,}$) improves from \texttt{{M0\_WT\_PWM}} (${ms['M0_WT_PWM']['roc_auc']:.3f}$) and \texttt{{M1\_Additive\_MutPWM}} (${ms['M1_Additive_MutPWM']['roc_auc']:.3f}$) to \texttt{{M2\_Linear\_3DContact}} (${ms['M2_Linear_3DContact_ablation']['roc_auc']:.3f}$, exceeding the $200\times$ permuted-3D null 95th percentile ${ms['Null_Permuted3D_200x']['null_p95_auc']:.3f}$, $p={ms['Null_Permuted3D_200x']['emp_p_m2np_vs_null']:.3f}$) and pairwise Potts + 3D \texttt{{M2\_SubPotts\_3DContact}} (${ms['M2_SubPotts_3DContact']['roc_auc']:.3f}$). The reported non-additive residual variance is ${100*h4a['triple_mutant_shift_epistasis']['non_additive_residual_variance_ratio']:.1f}\%$ of triple-mutant shift variance. On TEV (\texttt{{Table-S1B}}, $n=5{{,}}425$), core $P_6$--$P_1'$ Shannon IC drops from ${bc['WT_bits']:.2f}$ bits (WT) to ${bc['L2F_bits']:.2f}$ bits (20-mutation PACE \texttt{{L2F}}), expanding effective sequence volume ${bc['volume_expansion_ratio']:.2f}\times$ (Figure~3).

\par\begingroup\centering
\includegraphics[width=0.995\textwidth]{{../figures/F3_epistasis_holdouts_and_broadening_trap.pdf}}
\par\endgroup
\studycaption{{Figure 3}}{{\textbf{{Out-of-Genotype Epistasis Holdouts.}} (A) HCV NS3/4A unseen triple-mutant ROC-AUC versus permuted-3D null; (B) core 7-mer Shannon IC showing PACE broadening; (C) TEV 10-genotype Leave-One-Genotype-Out ROC-AUC (highlighting 20-mutation \texttt{{L2F}}).}}

\smallnote{{ROC-AUC measures ranking. The observed shift variance differs from the optimal weighted error in Theorem 5.}}
\sub{{4. Proteome scan and simulated counts}}
Scanning all ${ps['n_proteins_scanned']:,}$ reviewed human Swiss-Prot proteins (Table~3, Figure~4) shows motif count differences relative to a composition-matched i.i.d.\ null (\texttt{{DDDDK}} $3.06\times$, \texttt{{DEVD[GS]}} $1.56\times$), while \texttt{{HRV 3C}} hits $0$ sites and \texttt{{TEV WT}} hits $1$ site ($0$ essential). Across $4{{,}}000$ sampled human proteins, broadened \texttt{{TEV L2F}} yields ${tn['l2f_to_wt_hazard_ratio']:.2f}\times$ as many high-enrichment ($\ge 7$~nats) sites as WT. Accessible, locally unique 6-mer coverage spans ${100*cov['strategy_B_K1_Q_GSA_cov']:.1f}\%$ for $K=1$ (\texttt{{Q|[GSA]}}) and ${100*cov['strategy_C_K8_basis_cov']:.1f}\%$ for a pre-indexed $K=8$ orthogonal $P_1$ basis library. In $1{{,}}000$ simulated trials of the $20$-target challenge (Figure~5), the success count $S$ for Strategy~C has median ${sc['hits_of_20_p50']:.0f}$ ($\widehat P(S\ge 12)={100*sc['prob_pass_ge_12_of_20']:.1f}\%$, $\widehat P(S\ge 17)={100*sc['prob_pass_ge_17_of_20']:.1f}\%$). Strategies A and B recorded no passes in the simulation. These summaries cannot establish zero probability or a unique gap in per-trial accuracy.

\begingroup
\renewcommand{{\arraystretch}}{{.97}}\studycaption{{Table 3}}{{Empirical motif off-target scan across ${ps['n_proteins_scanned']:,}$ human Swiss-Prot proteins versus composition-matched i.i.d.\ null.}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrr}}
\toprule
Motif & Observed & i.i.d.\ Exp. & Inflation & Accessible Loops & Essential Accessible \\
\midrule
{motif_tex}
\bottomrule
\end{{tabular}}%
}}
\par\endgroup

\smallnote{{The expected counts are rounded for display. Ratios use the unrounded values, including the positive expectation displayed as 0.0.}}
\endgroup
\newpage
\topic{{Observed counts and simulated frequencies}}

\par\begingroup\centering
\includegraphics[width=0.995\textwidth]{{../figures/F4_human_proteome_offtarget_and_kinetics_frontier.pdf}}
\par\endgroup
\studycaption{{Figure 4}}{{\textbf{{Human Proteome Off-Target Scan and 16-Protease Kinetics Frontier.}} (A) Empirical hits versus i.i.d.\ null; (B) \texttt{{TEV L2F}} versus WT enriched off-target hazard; (C) subsite information content versus $k_{{\mathrm{{cat}}}}/K_M$ ($r={kin['all_pearson_r_I_vs_log10_eff']:.2f}$).}}

\par\begingroup\centering
\includegraphics[width=0.95\textwidth]{{../figures/F5_futurehouse20_zeroshot_architectural_blueprint.pdf}}
\par\endgroup
\studycaption{{Figure 5}}{{\textbf{{FutureHouse 20-Target Zero-Shot Architectural Comparison.}} (A) Median hits out of $20$ (5th--95th percentiles, $1{{,}}000$ trials); (B) observed frequency of clearing the $\ge 17/20$ ($>80\%$) gate.}}

\sub{{Research questions}}
\hiword{{Counting.}} If we know the 12-of-20 and 17-of-20 rates, how much does adding a median of 13 constrain the mean? How stable are the bounds to perturbing both rates? Which marginals permit eight-wise independence when the rates are allowed to vary within simultaneous confidence intervals?

\hiword{{Approximation.}} What remains of the variance bound when the cell weights change but the row and column totals are preserved? Which incomplete supports improve the universal constant? These questions concern the mathematical models and their observable summaries.
\newpage
\input{{analysis}}
\end{{document}}
"""

    # Check the proof certificates before publishing regenerated files.
    subprocess.run([sys.executable, "-B", str(PAPER / "proofs" / "check.py")], check=True)
    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (ROOT / "DESIGN_DECISIONS.md").write_text(design, encoding="utf-8")
    PAPER.mkdir(parents=True, exist_ok=True)
    tp = PAPER / "programmable_protease_specificity_catalysis_bounds.tex"
    tp.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "-X", "compile", tp.name], cwd=str(tp.parent), check=True)
    print(f"PDF compiled: {tp.with_suffix('.pdf')} ({tp.with_suffix('.pdf').stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
